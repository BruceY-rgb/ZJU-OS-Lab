#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
    // printk("2024");
    // printk(" ZJU Operating System\n");

    // OS boot 完成后立即调度 uapp 运行
    schedule();

    test();
    return 0;
}