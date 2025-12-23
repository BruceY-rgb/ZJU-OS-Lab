#include "fs.h"
#include "vfs.h"
#include "mm.h"
#include "string.h"
#include "printk.h"
#include "fat32.h"

struct files_struct *file_init() {
    // todo: alloc pages for files_struct, and initialize stdin, stdout, stderr
    struct files_struct *ret = (struct files_struct *)alloc_pages(1);
    
    // 文件初始化为未打开
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
        ret->fd_array[i].opened = 0;
        ret->fd_array[i].perms = 0;
        ret->fd_array[i].cfo = 0;
        ret->fd_array[i].fs_type = 0;
        ret->fd_array[i].lseek = NULL;
        ret->fd_array[i].write = NULL;
        ret->fd_array[i].read = NULL;
        ret->fd_array[i].path[0] = '\0';
    }

    // Initialize stdin (fd = 0)
    ret->fd_array[0].opened = 1;
    ret->fd_array[0].perms = FILE_READABLE;
    ret->fd_array[0].cfo = 0;
    ret->fd_array[0].fs_type = 0;
    ret->fd_array[0].lseek = NULL;
    ret->fd_array[0].write = NULL;
    ret->fd_array[0].read = stdin_read; // 读指针指向读取函数
    strcpy(ret->fd_array[0].path, "stdin");

    // Initialize stdout (fd = 1)
    ret->fd_array[1].opened = 1;
    ret->fd_array[1].perms = FILE_WRITABLE;
    ret->fd_array[1].cfo = 0;
    ret->fd_array[1].fs_type = 0;
    ret->fd_array[1].lseek = NULL;
    ret->fd_array[1].write = stdout_write; // 写指针指向写入函数(正确信息的显示)
    ret->fd_array[1].read = NULL;
    strcpy(ret->fd_array[1].path, "stdout");

    // Initialize stderr (fd = 2)
    ret->fd_array[2].opened = 1;
    ret->fd_array[2].perms = FILE_WRITABLE;
    ret->fd_array[2].cfo = 0;
    ret->fd_array[2].fs_type = 0;
    ret->fd_array[2].lseek = NULL;
    ret->fd_array[2].write = stderr_write; // 写指针指向写入函数(错误信息的显示)
    ret->fd_array[2].read = NULL;
    strcpy(ret->fd_array[2].path, "stderr");

    return ret;
}

uint32_t get_fs_type(const char *filename) {
    uint32_t ret;
    if (memcmp(filename, "/fat32/", 7) == 0) {
        ret = FS_TYPE_FAT32;
    } else if (memcmp(filename, "/ext2/", 6) == 0) {
        ret = FS_TYPE_EXT2;
    } else {
        ret = -1;
    }
    return ret;
}

int32_t file_open(struct file* file, const char* path, int flags) {
    file->opened = 1;
    file->perms = flags;
    file->cfo = 0;
    file->fs_type = get_fs_type(path);
    memcpy(file->path, path, strlen(path) + 1);

    if (file->fs_type == FS_TYPE_FAT32) {
        file->lseek = fat32_lseek;
        file->write = fat32_write;
        file->read = fat32_read;
        file->fat32_file = fat32_open_file(path);
        // 检查 fat32_file 是否有效（cluster 为 0 表示未找到文件）
        if (file->fat32_file.cluster == 0) {
            file->opened = 0;
            printk(RED "File not found: %s\n" CLEAR, path);
            return -1;
        }
        return 0;
    } else if (file->fs_type == FS_TYPE_EXT2) {
        printk(RED "Unsupport ext2\n" CLEAR);
        return -1;
    } else {
        printk(RED "Unknown fs type: %s\n" CLEAR, path);
        return -1;
    }
}