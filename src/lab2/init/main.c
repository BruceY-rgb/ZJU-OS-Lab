#include "printk.h"

extern void test();

int start_kernel() {
    //printk("Before test():\n");
    //print_csrs_all();   // 打印当前 CSR 值（初始化后）

    test();             // 在 test() 中会修改 sscratch 并循环打印

    //printk("After test():\n");
    //print_csrs_all();   // 如果 test() 期间有改动，也会显示变化
    return 0;
}
