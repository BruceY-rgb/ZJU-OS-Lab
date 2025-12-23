#include "syscall.h"
#include "proc.h"
#include "printk.h"

extern struct task_struct* current;

// 64号系统调用sys_write
/*
* fd:标准输出即1
* buf:要打印的起始地址
* count:字符串的长度
*/
uint64_t sys_write(unsigned int fd, const char *buf, size_t count){
    if(fd == 1){//stdout
        for(size_t i = 0;i < count; i++){
            printk("%c",buf[i]);
        }
        return count;
    }
    return -1; //其他文件描述符暂不支持
}

// 172号系统调用sys_getpid:从current中获取当前的pid放入a0中返回，无参数

uint64_t sys_getpid(){
    return current->pid;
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
        case SYS_CLONE:
            regs->x10 = do_fork(regs);
            break;
        default:
            printk(RED"[syscall] unknown syscall number: %d\n" RESET, syscall_num);
            break;
    } 
}