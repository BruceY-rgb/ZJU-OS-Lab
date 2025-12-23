#include "stdint.h"
#include "clock.h"
#include "printk.h" //提供pritnk()用于调试输出
#include "proc.h"
#include "syscall.h"

/* C 层 trap 处理函数
 * 参数：
 *   scause - trap 的原因寄存器（包含 interrupt 标志与 cause 编号）
 *   sepc   - trap 发生时的返回 PC（saved PC）
 *
 * 这里我们仅重点处理 Supervisor Timer Interrupt（scause 中为 interrupt && cause==5）
 * 其他 interrupt/exception 仅打印以便调试。
 */



// void trap_handler(uint64_t scause, uint64_t sepc, uint64_t saved_sp) {
//     printk("[trap_pass] scause=0x%lx sepc=0x%lx saved_sp=0x%lx\n", scause, sepc, saved_sp);

//     // 打印保存的寄存器
//     uint64_t *stack = (uint64_t*)saved_sp;
//     for (int i = 0; i < 32; ++i) {
//         // 注意：根据 entry.S 的存储顺序调整偏移
//         printk("stack[%02d] @ %p = 0x%016lx\n", i, &stack[i], (unsigned long)stack[i]);
//     }

//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    uint64_t cause = scause & 0xfffUL;

    if(is_interrupt){
        // 处理中断
        if (cause == 5) {
            // 时钟中断
            clock_set_next_event();
            do_timer();
        } else {
            printk("[trap] unhandled interrupt: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    } else {
        // 处理异常
        if(cause == 8){
            // Environment call from U-mode (系统调用)
            // 系统调用号在 a7 (x17) 中，参数在 a0-a6 中
            syscall(regs);
            // 系统调用返回后，需要将 sepc + 4，跳过 ecall 指令
            regs->sepc += 4;
        } else {
            printk("[trap] unknown exception: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    }
}