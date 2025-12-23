#include "stdint.h"
#include "clock.h"
#include "printk.h" //提供pritnk()用于调试输出
#include "proc.h"
#include "syscall.h"
#include "defs.h"

extern struct task_struct *current;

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



// ANSI 颜色定义
// #define RED     "\033[1;31m"
// #define GREEN   "\033[1;32m"
// #define YELLOW  "\033[1;33m"
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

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
            printk(RED "[trap] unhandled interrupt: scause = %lx, sepc = %lx\n" RESET, scause, sepc);
        }
    } else {
        // 处理异常
        if(cause == 8){
            // Environment call from U-mode (系统调用)
            syscall(regs);
            regs->sepc += 4;
        }
        else if(cause == 12 || cause == 13 || cause == 15) {
            // Page fault - 用青色显示
            // printk(CYAN "[trap.c,bindao,do_page_fault] [PID = %d PC = 0x%lx] valid page fault at " RESET YELLOW "`0x%lx`" RESET " with cause %ld\n",
            //        current->pid, sepc, csr_read(stval), cause);
            do_page_fault(regs);
        }
        else {
            // 未知异常 - 用红色显示
            printk(RED "[trap] unknown exception: scause = %lx, sepc = %lx, stval = %lx\n" RESET,
                   scause, sepc, csr_read(stval));
        }
    }
}