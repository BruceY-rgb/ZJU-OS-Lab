#include "fat32.h"
#include "printk.h"
#include "virtio.h"
#include "string.h"
#include "mbr.h"
#include "mm.h"

struct fat32_bpb fat32_header;
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
}

uint32_t next_cluster(uint64_t cluster) {
    // 每个 FAT 条目是 4 字节
    uint64_t fat_offset = cluster * 4;
    // 计算 FAT 条目所在的扇区
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
    // 计算在扇区内的字节偏移
    uint64_t offset_in_sector = fat_offset % VIRTIO_BLK_SECTOR_SIZE;
    // 返回下一个簇号（低 28 位有效）
    return (*(uint32_t*)(fat32_table_buf + offset_in_sector)) & 0x0FFFFFFF;
}

void fat32_init(uint64_t lba, uint64_t size) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);

    // FAT32 分区结构：BPB -> 保留扇区 -> FAT1 -> FAT2 -> 数据区
    // lba 是分区的起始扇区（BPB所在位置）

    // 每个簇的扇区数
    fat32_volume.sec_per_cluster = fat32_header.sec_per_clus;

    // 每个 FAT 表占用的扇区数
    fat32_volume.fat_sz = fat32_header.fat_sz32;

    // 第一个 FAT 表所在的扇区号 = lba + 保留扇区数
    fat32_volume.first_fat_sec = lba + fat32_header.rsvd_sec_cnt;

    // 第一个数据簇所在的扇区号 = first_fat_sec + FAT表数量 * 每个FAT表的扇区数
    // FAT32 通常有 2 个 FAT 表（num_fats = 2）
    fat32_volume.first_data_sec = fat32_volume.first_fat_sec +
                                   fat32_header.num_fats * fat32_header.fat_sz32;
}

int is_fat32(uint64_t lba) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);
    if (fat32_header.boot_sector_signature != 0xaa55) {
        return 0;
    }
    return 1;
}

int next_slash(const char* path) {  // util function to be used in fat32_open_file
    int i = 0;
    while (path[i] != '\0' && path[i] != '/') {
        i++;
    }
    if (path[i] == '\0') {
        return -1;
    }
    return i;
}

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
    for (int i = 0; str[i] != '\0'; i++) {
        if (str[i] >= 'a' && str[i] <= 'z') {
            str[i] -= 32;
        }
    }
}

// 辅助函数：获取文件大小
static uint32_t get_file_size(struct fat32_file *fat32_file) {
    // 读取目录项所在的扇区
    uint64_t dir_sector = cluster_to_sector(fat32_file->dir.cluster);
    virtio_blk_read_sector(dir_sector, fat32_buf);

    // 获取目录项
    struct fat32_dir_entry *entries = (struct fat32_dir_entry *)fat32_buf;
    return entries[fat32_file->dir.index].size;
}

struct fat32_file fat32_open_file(const char *path) {
    struct fat32_file file;
    file.cluster = 0;  // 初始化为无效值

    // printk("[fat32_open_file] path: %s\n", path);

    // 跳过 "/fat32/" 前缀，获取文件名
    const char *filename = path;
    if (memcmp(path, "/fat32/", 7) == 0) {
        filename = path + 7;
    }

    // printk("[fat32_open_file] filename: %s\n", filename);

    // 将文件名转换为大写并补齐到 8 字符（FAT32 短文件名格式）
    char name_upper[9];  // 多一个字节用于打印
    int name_len = 0;
    for (int i = 0; filename[i] != '\0' && i < 8; i++) {
        if (filename[i] >= 'a' && filename[i] <= 'z') {
            name_upper[i] = filename[i] - 32;  // 转换为大写
        } else {
            name_upper[i] = filename[i];
        }
        name_len++;
    }
    // 用空格填充剩余部分（FAT32 文件名规范）
    for (int i = name_len; i < 8; i++) {
        name_upper[i] = ' ';
    }
    name_upper[8] = '\0';  // 用于打印
    // printk("[fat32_open_file] name_upper: '%s', len: %d\n", name_upper, name_len);

    // 根目录在簇号 2（root_clus 通常是 2）
    uint32_t root_cluster = fat32_header.root_clus;
    uint64_t root_sector = cluster_to_sector(root_cluster);

    // printk("[fat32_open_file] root_cluster: %d, root_sector: %d\n", root_cluster, root_sector);

    // 读取根目录扇区
    virtio_blk_read_sector(root_sector, fat32_buf);

    // 遍历目录项寻找匹配的文件
    struct fat32_dir_entry *entries = (struct fat32_dir_entry *)fat32_buf;
    for (int i = 0; i < FAT32_ENTRY_PER_SECTOR; i++) {
        // 检查目录项是否有效（第一个字节为 0 表示目录结束，0xE5 表示已删除）
        if (entries[i].name[0] == 0x00) {
            // printk("[fat32_open_file] end of directory at entry %d\n", i);
            break;  // 目录结束
        }
        if (entries[i].name[0] == 0xE5) {
            continue;  // 已删除的条目
        }
        // 跳过长文件名条目 (LFN)，其 attr 为 0x0F
        if (entries[i].attr == 0x0F) {
            continue;
        }

        // 打印目录项名称用于调试
        char entry_name[9];
        for (int j = 0; j < 8; j++) entry_name[j] = entries[i].name[j];
        entry_name[8] = '\0';
        // printk("[fat32_open_file] entry[%d]: '%s', cluster: %d\n", i, entry_name,
            //    ((uint32_t)entries[i].starthi << 16) | entries[i].startlow);

        // 比较文件名（8 字节）
        if (memcmp(entries[i].name, name_upper, 8) == 0) {
            // 找到匹配的文件
            // 计算文件起始簇号（由 starthi 和 startlow 组合）
            file.cluster = ((uint32_t)entries[i].starthi << 16) | entries[i].startlow;
            file.dir.cluster = root_cluster;
            file.dir.index = i;
            // printk("[fat32_open_file] found! cluster: %d, size: %d\n", file.cluster, entries[i].size);
            return file;
        }
    }

    // 未找到文件，返回无效的 file 结构
    // printk("[fat32_open_file] file not found\n");
    file.cluster = 0;
    return file;
}

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
    // 获取文件大小
    uint32_t file_size = get_file_size(&file->fat32_file);

    if (whence == SEEK_SET) {
        // 从文件开头开始偏移
        file->cfo = offset;
    } else if (whence == SEEK_CUR) {
        // 从当前位置开始偏移
        file->cfo = file->cfo + offset;
    } else if (whence == SEEK_END) {
        // 从文件末尾开始偏移
        file->cfo = file_size + offset;
    } else {
        // printk("fat32_lseek: whence not implemented\n");
        while (1);
    }

    // 确保文件偏移不为负
    if (file->cfo < 0) {
        file->cfo = 0;
    }

    return file->cfo;
}

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
}

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
    // 获取文件大小
    uint32_t file_size = get_file_size(&file->fat32_file);

    // printk("[fat32_read] file_size: %d, cfo: %d, len: %d\n", file_size, (int)file->cfo, (int)len);

    // 检查文件指针是否已经到达或超过文件末尾
    if (file->cfo >= file_size) {
        // printk("[fat32_read] EOF reached\n");
        return 0;  // 已到达文件末尾
    }

    // 计算实际可读取的长度
    uint64_t remaining = file_size - file->cfo;
    if (len > remaining) {
        len = remaining;
    }

    uint64_t bytes_read = 0;
    uint32_t cluster = file->fat32_file.cluster;
    int64_t offset = file->cfo;
    uint64_t cluster_size = fat32_volume.sec_per_cluster * VIRTIO_BLK_SECTOR_SIZE;

    // printk("[fat32_read] start cluster: %d, cluster_size: %d\n", cluster, (int)cluster_size);

    // 跳过 offset 之前的簇
    while (offset >= cluster_size) {
        cluster = next_cluster(cluster);
        if (cluster >= 0x0FFFFFF8) {
            return bytes_read;  // 到达文件末尾
        }
        offset -= cluster_size;
    }

    // 读取数据
    while (bytes_read < len) {
        if (cluster >= 0x0FFFFFF8) {
            break;  // 到达文件末尾
        }

        // 读取当前簇的扇区
        uint64_t sector = cluster_to_sector(cluster);

        // 计算在当前簇内的扇区偏移
        uint64_t sector_offset = offset / VIRTIO_BLK_SECTOR_SIZE;
        uint64_t byte_offset = offset % VIRTIO_BLK_SECTOR_SIZE;

        // 读取扇区
        virtio_blk_read_sector(sector + sector_offset, fat32_buf);

        // 计算本次可以读取的字节数
        uint64_t bytes_to_read = VIRTIO_BLK_SECTOR_SIZE - byte_offset;
        if (bytes_to_read > len - bytes_read) {
            bytes_to_read = len - bytes_read;
        }

        // 复制数据到 buf
        memcpy((char*)buf + bytes_read, fat32_buf + byte_offset, bytes_to_read);
        bytes_read += bytes_to_read;
        offset += bytes_to_read;

        // 检查是否需要移动到下一个扇区或簇
        if (offset >= cluster_size) {
            cluster = next_cluster(cluster);
            offset = 0;
        }
    }

    // 更新文件偏移
    file->cfo += bytes_read;
    // printk("[fat32_read] bytes_read: %d, new cfo: %d\n", (int)bytes_read, (int)file->cfo);
    return bytes_read;
}

int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
    // 获取文件大小（本实验不涉及文件大小修改）
    uint32_t file_size = get_file_size(&file->fat32_file);

    // 检查写入是否会超出文件大小
    if (file->cfo + len > file_size) {
        len = file_size - file->cfo;
    }

    if (len == 0) {
        return 0;
    }

    uint64_t bytes_written = 0;
    uint32_t cluster = file->fat32_file.cluster;
    int64_t offset = file->cfo;
    uint64_t cluster_size = fat32_volume.sec_per_cluster * VIRTIO_BLK_SECTOR_SIZE;

    // 跳过 offset 之前的簇
    while (offset >= cluster_size) {
        cluster = next_cluster(cluster);
        if (cluster >= 0x0FFFFFF8) {
            return bytes_written;
        }
        offset -= cluster_size;
    }

    // 写入数据
    while (bytes_written < len) {
        if (cluster >= 0x0FFFFFF8) {
            break;
        }

        // 计算当前簇的扇区
        uint64_t sector = cluster_to_sector(cluster);

        // 计算在当前簇内的扇区偏移
        uint64_t sector_offset = offset / VIRTIO_BLK_SECTOR_SIZE;
        uint64_t byte_offset = offset % VIRTIO_BLK_SECTOR_SIZE;

        // 先读取扇区内容
        virtio_blk_read_sector(sector + sector_offset, fat32_buf);

        // 计算本次可以写入的字节数
        uint64_t bytes_to_write = VIRTIO_BLK_SECTOR_SIZE - byte_offset;
        if (bytes_to_write > len - bytes_written) {
            bytes_to_write = len - bytes_written;
        }

        // 复制数据到缓冲区
        memcpy(fat32_buf + byte_offset, (const char*)buf + bytes_written, bytes_to_write);

        // 写回扇区
        virtio_blk_write_sector(sector + sector_offset, fat32_buf);

        bytes_written += bytes_to_write;
        offset += bytes_to_write;

        // 检查是否需要移动到下一个扇区或簇
        if (offset >= cluster_size) {
            cluster = next_cluster(cluster);
            offset = 0;
        }
    }

    // 更新文件偏移
    file->cfo += bytes_written;
    return bytes_written;
}