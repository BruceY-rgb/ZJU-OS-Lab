// #include "sbi.h"

// void test() {
//     sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
//     __builtin_unreachable();
// }

#include "printk.h"
#include "stdint.h"
#include "defs.h"

// void decode_sstatus(uint64_t val) {
//     printk("sstatus = 0x%lx\n", val);

//     // 单个字段解析
//     uint64_t SD   = (val >> 63) & 1;
//     uint64_t UXL  = (val >> 32) & 0x3;
//     uint64_t MXR  = (val >> 19) & 1;
//     uint64_t SUM  = (val >> 18) & 1;
//     uint64_t FS   = (val >> 13) & 0x3;
//     uint64_t SPP  = (val >> 8) & 1;
//     uint64_t SPIE = (val >> 5) & 1;
//     uint64_t SIE  = (val >> 1) & 1;

//     printk("[63] SD   = %d  (%s)\n", (int)SD, SD ? "Some extension/FP state dirty" : "All clean");
//     printk("[33:32] UXL = %d  (%s)\n", (int)UXL, 
//            (UXL == 2 ? "U-mode is 64-bit" : (UXL == 1 ? "U-mode is 32-bit" : "Reserved")));
//     printk("[19] MXR  = %d  (%s)\n", (int)MXR, MXR ? "Execute pages readable" : "Execute-only pages not readable");
//     printk("[18] SUM  = %d  (%s)\n", (int)SUM, SUM ? "S-mode can access U pages" : "S-mode cannot access U pages");
//     printk("[14:13] FS  = %d  (%s)\n", (int)FS,
//            (FS == 0 ? "Off" : (FS == 1 ? "Initial" : (FS == 2 ? "Clean" : "Dirty"))));
//     printk("[8]  SPP  = %d  (%s)\n", (int)SPP, SPP ? "Previous mode: Supervisor" : "Previous mode: User");
//     printk("[5]  SPIE = %d  (SIE before trap)\n", (int)SPIE);
//     printk("[1]  SIE  = %d  (%s)\n", (int)SIE, SIE ? "Interrupts enabled" : "Interrupts disabled");
// }




void test() {
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
    while (1) {
        if ((++i) % 500000000 == 0) {
            //printk("kernel is running!\n");
            i = 0;
        }
    }
}
