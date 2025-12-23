#ifndef __PROC_H__
#define __PROC_H__

#include "stdint.h"

// 进程管理相关函数声明
extern struct task_struct *task[];
extern struct task_struct *current;
extern struct task_struct *idle;
extern uint64_t nr_tasks;

// 页表相关函数声明
extern uint64_t get_pte(uint64_t *pgd, uint64_t va);

// 汇编标签声明
extern void __ret_from_fork(void);

/* 保存在栈上的寄存器上下文
 * 必须与 entry.S 中 _traps 保存寄存器的顺序严格一致
 * entry.S 保存顺序：x1, x3-x31, sepc (没有保存 x0 和 x2)
 *
 * 栈布局：
 * sp+0:   x1 (ra)
 * sp+8:   x3 (gp)    <- 跳过了 x2(sp)
 * sp+16:  x4 (tp)
 * ...
 * sp+120: x17 (a7)   <- 系统调用号
 * ...
 * sp+232: x31 (t6)
 * sp+240: padding
 * sp+248: sepc
 */
struct pt_regs {
    uint64_t x1;   // ra (offset 0)
    uint64_t x3;   // gp (offset 8, 跳过了 x2)
    uint64_t x4;   // tp
    uint64_t x5;   // t0
    uint64_t x6;   // t1
    uint64_t x7;   // t2
    uint64_t x8;   // s0/fp
    uint64_t x9;   // s1
    uint64_t x10;  // a0 - 系统调用参数/返回值
    uint64_t x11;  // a1 - 系统调用参数
    uint64_t x12;  // a2 - 系统调用参数
    uint64_t x13;  // a3 - 系统调用参数
    uint64_t x14;  // a4 - 系统调用参数
    uint64_t x15;  // a5 - 系统调用参数
    uint64_t x16;  // a6 - 系统调用参数
    uint64_t x17;  // a7 - 系统调用号 (offset 120)
    uint64_t x18;  // s2
    uint64_t x19;  // s3
    uint64_t x20;  // s4
    uint64_t x21;  // s5
    uint64_t x22;  // s6
    uint64_t x23;  // s7
    uint64_t x24;  // s8
    uint64_t x25;  // s9
    uint64_t x26;  // s10
    uint64_t x27;  // s11
    uint64_t x28;  // t3
    uint64_t x29;  // t4
    uint64_t x30;  // t5
    uint64_t x31;  // t6 (offset 232)
    uint64_t padding; // padding (offset 240)
    uint64_t sepc; // 异常发生时的 PC (offset 248)
};

#if TEST_SCHED
#define NR_TASKS (1 + 4)    // 测试时线程数量
#else
#define NR_TASKS (1 + 8)   // 用于控制最大线程数量（idle 线程 + 31 内核线程）
#endif

#define TASK_RUNNING 0      // 为了简化实验，所有的线程都只有一种状态

#define PRIORITY_MIN 1
#define PRIORITY_MAX 10

#define SSTATUS_SPP     (1ULL << 8)   // Previous mode: 1=S-mode, 0=U-mode
#define SSTATUS_SPIE    (1ULL << 5)   // Supervisor Previous Interrupt Enable
#define SSTATUS_SUM     (1ULL << 18)  // Permit Supervisor User Memory access

/*
| 字段      | 含义                      | 对应的寄存器                              | 作用说明                                                                 |
| ------- | ----------------------- | ----------------------------------- | -------------------------------------------------------------------- |
| `ra`    | Return Address（返回地址寄存器） | `x1 / ra`                           | 当函数调用或中断陷入时，`ra` 保存返回地址。在线程切换时必须保存它，否则恢复后无法正确返回到原执行点。                |
| `sp`    | Stack Pointer（栈指针寄存器）   | `x2 / sp`                           | 保存当前线程的栈顶位置。每个线程有独立的内核栈，在切换线程时要切换 `sp` 到新的线程栈。                       |
| `s[12]` | Saved registers（保存寄存器组） | `s0`~`s11`（即 `x8`~`x9`，`x18`~`x27`） | 这是 **callee-saved** 寄存器（调用者在函数调用间必须保持不变），所以线程切换时要保存它们。它们通常保存局部变量或指针。 |

*/

/* 线程状态段数据结构 (Thread State Segment)
 * 用于保存一个线程/任务被切换或中断时的完整CPU硬件上下文。
 * 当线程被重新调度时，这些值会被载入对应的寄存器，从而完全恢复线程的执行状态。
 */
struct thread_struct {
    uint64_t ra;        // 返回地址寄存器 (Return Address Register)
                        // 保存函数调用返回地址，在任务切换时用于返回到线程被切出的代码位置。

    uint64_t sp;        // 栈指针寄存器 (Stack Pointer)
                        // 指向当前线程内核栈的栈顶。每个线程都有自己独立的内核栈。

    uint64_t s[12];     // 被调用者保存寄存器 s0-s11 (Callee-saved Registers)
                        // 按照RISC-V调用约定，这些寄存器在函数调用中必须由被调用者保存。
                        // 在任务切换时，我们必须手动保存它们以保持线程的执行环境。

    uint64_t sepc;      // 监管者异常程序计数器 (Supervisor Exception Program Counter)
                        // 当发生异常、中断或系统调用时，硬件自动将返回地址存入此寄存器。
                        // 执行 `sret` 指令时，CPU会跳转回此地址继续执行。

    uint64_t sstatus;   // 监管者状态寄存器 (Supervisor Status Register)
                        // 控制CPU核心的全局状态，包含：
                        // - SIE: 监管者模式中断使能位
                        // - SPP: 异常发生前CPU所处的特权模式（用户态U或监管者态S）
                        // - SPIE: 异常发生前的中断使能状态
                        // 保存和恢复此寄存器是为了保持线程的特权级和中断状态。

    uint64_t sscratch;  // 监管者临时寄存器 (Supervisor Scratch Register)
                        // 在异常处理中用作临时存储。操作系统通常将其设置为当前任务的
                        // `thread_struct` 地址，以便在异常入口处快速保存上下文。
};

struct vm_area_struct {
    struct mm_struct *vm_mm;    // 所属的 mm_struct
    uint64_t vm_start;          // VMA 对应的用户态虚拟地址的开始
    uint64_t vm_end;            // VMA 对应的用户态虚拟地址的结束
    struct vm_area_struct *vm_next;
    struct vm_area_struct *vm_prev;   // 链表指针
    uint64_t vm_flags;          // VMA 对应的 flags
    // struct file *vm_file;    // 对应的文件（目前还没实现，而且我们只有一个 uapp 所以暂不需要）
    uint64_t vm_pgoff;          // 如果对应了一个文件，那么这块 VMA 起始地址对应的文件内容相对文件起始位置的偏移量
    uint64_t vm_filesz;         // 对应的文件内容的长度
};

struct mm_struct {
    struct vm_area_struct *mmap;
};

/* 线程控制块数据结构 (Task Control Block - TCB)
 * 操作系统内核用于管理和调度线程的核心数据结构。
 * 每个线程/任务对应一个 task_struct 实例，所有实例通过链表组织起来。
 */
struct task_struct {
    uint64_t state;     // 线程状态 (Thread State)
                        // 表示线程当前的生命周期状态，例如：
                        // - TASK_RUNNING:   就绪或正在运行
                        // - TASK_INTERRUPTIBLE: 可中断的睡眠
                        // - TASK_ZOMBIE:    僵尸状态（已终止但资源未回收）

    uint64_t counter;   // 运行剩余时间片 (Time Slice Counter)
                        // 在时间片轮转调度中，表示该线程在当前轮次中剩余的时钟滴答数。
                        // 当减为0时，调度器会选择另一个线程运行。

    uint64_t priority;  // 静态运行优先级 (Static Priority)
                        // 通常范围是1（最低）到10（最高）。
                        // 在有些调度算法中，此值用于初始化 `counter`（如 counter = priority）。

    uint64_t pid;       // 线程标识符 (Process/Tread ID)
                        // 操作系统内唯一的ID，用于标识和管理不同的线程。

    struct thread_struct thread; // 线程的硬件上下文 (Hardware Context)
                        // 当线程被切换出去时，其CPU寄存器的状态就保存在这里。
                        // 当线程被再次调度时，从这里恢复所有寄存器，从而无缝继续执行。

    uint64_t *pgd;      // 用户态页表基址指针 (Page Global Directory)
                        // 指向第一级页表（根页表）的物理地址。
                        // 在上下文切换时，会将此值写入 `satp` 寄存器，从而切换地址空间。
                        // 如果是内核线程，此值可能为NULL或指向内核页表。
    struct mm_struct mm;

    struct files_struct *files; //指向文件表的指针
};

/* 线程初始化，创建 NR_TASKS 个线程 */
void task_init();

/* 在时钟中断处理中被调用，用于判断是否需要进行调度 */
void do_timer();

/* 调度程序，选择出下一个运行的线程 */
void schedule();

/* 线程切换入口函数 */
void switch_to(struct task_struct *next);

void do_page_fault(struct pt_regs *regs);


/* dummy funciton: 一个循环程序，循环输出自己的 pid 以及一个自增的局部变量 */
void dummy();

/*
* @mm       : current thread's mm_struct
* @addr     : the va to look up
*
* @return   : the VMA if found or NULL if not found
*/
struct vm_area_struct *find_vma(struct mm_struct *mm, uint64_t addr);

/*
* @mm       : current thread's mm_struct
* @addr     : the va to map
* @len      : memory size to map
* @vm_pgoff : phdr->p_offset
* @vm_filesz: phdr->p_filesz
* @flags    : flags for the new VMA
*
* @return   : start va
*/
uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len, uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags);

uint64_t do_fork(struct pt_regs *regs);

extern uint64_t nr_tasks; // 当前线程数量

#endif

