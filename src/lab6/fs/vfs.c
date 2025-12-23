#include "fs.h"
#include "vfs.h"
#include "sbi.h"
#include "defs.h"
#include "printk.h"
#include "string.h"

/*
* 用于实现标准输入（键盘输入），把用户输入的字符逐个存入缓冲区
*/
 char uart_getchar() {
      char ret;
      // 在内核态栈上定义缓冲区，避免地址转换问题
      while (1) {
          // 使用物理地址直接传递
          uint64_t phys_addr = (uint64_t)&ret - PA2VA_OFFSET;
          struct sbiret sbi_result = sbi_debug_console_read(1, phys_addr, 0);
          if (sbi_result.error == 0 && sbi_result.value == 1) {
              break;
          }
      }
      return ret;
  }

int64_t stdin_read(struct file *file, void *buf, uint64_t len) {
    // todo: use uart_getchar() to get `len` chars
    for(int i = 0;i < len;i++){
        ((char*)buf)[i] = uart_getchar(); // 把从串口读取到的一个字符存入buf的第i个字节
    }
    return len;
}

int64_t stdout_write(struct file *file, const void *buf, uint64_t len) {
    char to_print[len + 1];
    for (int i = 0; i < len; i++) {
        to_print[i] = ((const char *)buf)[i];
    }
    to_print[len] = 0;
    return printk(to_print);
}

int64_t stderr_write(struct file *file, const void *buf, uint64_t len) {
    char to_print[len+1];
    for(int i = 0;i < len;i++){
        to_print[i] = ((const char*)buf)[i];
    }
    to_print[len] = 0;
    return printk(to_print);
}
