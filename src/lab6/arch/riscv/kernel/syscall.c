#include "syscall.h"
#include "proc.h"
#include "printk.h"
#include "fs.h"
#include "string.h"

extern struct task_struct* current;

// 64号系统调用sys_write
/*
* fd:标准输出即1
* buf:要打印的起始地址
* count:字符串的长度
*/

/*
fd == 0：标准输入（stdin）
fd == 1：标准输出（stdout）
fd == 2：标准错误输出（stderr）
*/
uint64_t sys_write(unsigned int fd, const char *buf, size_t count){
    if(fd >= MAX_FILE_NUMBER){
        return -1;
    }
    struct file *file = &(current->files->fd_array[fd]);
    if(file->opened == 0){
        printk(RED"file not opened\n" RESET);
        return ERROR_FILE_NOT_OPEN;
    }else{
        if(!(file->perms & FILE_WRITABLE)){
            return -1;
        }
        if(file->write){
            return file->write(file, buf, count);
        }
    }
    return -1;
}

// 63号系统调用sys_read
uint64_t sys_read(unsigned int fd, char *buf, size_t count){
    // printk("[sys_read] fd: %d, count: %d\n", fd, (int)count);
    if(fd >= MAX_FILE_NUMBER){
        // printk("[sys_read] fd out of range\n");
        return -1;
    }
    struct file *file = &(current->files->fd_array[fd]);
    // printk("[sys_read] opened: %d, perms: %d, read: %p\n", file->opened, file->perms, file->read);
    if(file->opened == 0){
        // printk(RED"file not opened\n" RESET);
        return ERROR_FILE_NOT_OPEN;
    }else{
        if(!(file->perms & FILE_READABLE)){
            //printk("[sys_read] not readable\n");
            return -1;
        }
        if(file->read){
            // printk("[sys_read] calling file->read\n");
            return file->read(file, buf, count);
        }
        // printk("[sys_read] read function is NULL\n");
    }
    return -1;
}

// 172号系统调用sys_getpid:从current中获取当前的pid放入a0中返回，无参数
uint64_t sys_getpid(){
    return current->pid;
}

// 56号系统调用sys_openat: 打开文件
int64_t sys_openat(int dfd, const char *filename, int flags) {
    // printk("[sys_openat] filename: %s, flags: %d\n", filename, flags);
    // 寻找一个空闲的文件描述符
    int fd = -1;
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
        if (current->files->fd_array[i].opened == 0) {
            fd = i;
            break;
        }
    }

    if (fd == -1) {
        // printk(RED "[sys_openat] no free fd\n" RESET);
        return -1;
    }

    // printk("[sys_openat] found free fd: %d\n", fd);

    // 设置文件权限
    // 用户程序定义: O_RDONLY=0x0001, O_WRONLY=0x0002, O_RDWR=0x0003
    int perms = 0;
    if (flags & 0x0001) {  // O_RDONLY
        perms |= FILE_READABLE;
    }
    if (flags & 0x0002) {  // O_WRONLY
        perms |= FILE_WRITABLE;
    }
    // printk("[sys_openat] flags: 0x%x, perms: %d\n", flags, perms);

    // 调用 file_open 初始化文件描述符
    int32_t ret = file_open(&current->files->fd_array[fd], filename, perms);
    // printk("[sys_openat] file_open returned: %d\n", ret);
    if (ret < 0) {
        return -1;
    }

    // printk("[sys_openat] returning fd: %d\n", fd);
    return fd;
}

// 57号系统调用sys_close: 关闭文件
int64_t sys_close(int fd) {
    if (fd < 0 || fd >= MAX_FILE_NUMBER) {
        return -1;
    }

    struct file *file = &current->files->fd_array[fd];
    if (file->opened == 0) {
        return -1;
    }

    // 关闭文件
    file->opened = 0;
    file->perms = 0;
    file->cfo = 0;
    file->lseek = NULL;
    file->write = NULL;
    file->read = NULL;
    file->path[0] = '\0';

    return 0;
}

// 62号系统调用sys_lseek: 调整文件指针
int64_t sys_lseek(int fd, int64_t offset, int whence) {
    if (fd < 0 || fd >= MAX_FILE_NUMBER) {
        return -1;
    }

    struct file *file = &current->files->fd_array[fd];
    if (file->opened == 0) {
        printk(RED "file not opened\n" RESET);
        return ERROR_FILE_NOT_OPEN;
    }

    if (file->lseek) {
        return file->lseek(file, offset, whence);
    }

    return -1;
}

void syscall(struct pt_regs *regs)
{
    uint64_t syscall_num = regs->x17; //a7中存放系统调用号
    switch(syscall_num){
        case SYS_WRITE:
            //a0 = fd,a1 = buf,a2 = count
            regs->x10 = sys_write((unsigned int)regs->x10, (const char*)regs->x11, (size_t)regs->x12); //a0-a2中存放参数，返回值放入a0中
            break;
        case SYS_GETPID:
            regs->x10 = sys_getpid(); //无参数，返回值放入a0中
            break;
        case SYS_READ:
            regs->x10 = sys_read((unsigned int)regs->x10, (char*)regs->x11, (size_t)regs->x12);
            break;
        case SYS_CLONE:
            regs->x10 = do_fork(regs);
            break;
        case SYS_OPENAT:
            // a0 = dfd, a1 = filename, a2 = flags
            regs->x10 = sys_openat((int)regs->x10, (const char*)regs->x11, (int)regs->x12);
            break;
        case SYS_CLOSE:
            // a0 = fd
            regs->x10 = sys_close((int)regs->x10);
            break;
        case SYS_LSEEK:
            // a0 = fd, a1 = offset, a2 = whence
            regs->x10 = sys_lseek((int)regs->x10, (int64_t)regs->x11, (int)regs->x12);
            break;
        default:
            printk(RED"[syscall] unknown syscall number: %d\n" RESET, syscall_num);
            break;
    }
}