#ifndef __PROC_H__
#define __PROC_H__

#include "stdint.h"

#if TEST_SCHED
#define NR_TASKS (1 + 4)    // 测试时线程数量
#else
#define NR_TASKS (1 + 31)   // 用于控制最大线程数量（idle 线程 + 31 内核线程）
#endif

#define TASK_RUNNING 0      // 为了简化实验，所有的线程都只有一种状态

#define PRIORITY_MIN 1
#define PRIORITY_MAX 10

/*
| 字段      | 含义                      | 对应的寄存器                              | 作用说明                                                                 |
| ------- | ----------------------- | ----------------------------------- | -------------------------------------------------------------------- |
| `ra`    | Return Address（返回地址寄存器） | `x1 / ra`                           | 当函数调用或中断陷入时，`ra` 保存返回地址。在线程切换时必须保存它，否则恢复后无法正确返回到原执行点。                |
| `sp`    | Stack Pointer（栈指针寄存器）   | `x2 / sp`                           | 保存当前线程的栈顶位置。每个线程有独立的内核栈，在切换线程时要切换 `sp` 到新的线程栈。                       |
| `s[12]` | Saved registers（保存寄存器组） | `s0`~`s11`（即 `x8`~`x9`，`x18`~`x27`） | 这是 **callee-saved** 寄存器（调用者在函数调用间必须保持不变），所以线程切换时要保存它们。它们通常保存局部变量或指针。 |

*/

/* 线程状态段数据结构 */
struct thread_struct {
    uint64_t ra; //返回地址寄存器，保存中断结束后恢复的位置
    uint64_t sp; //
    uint64_t s[12];
};

/* 线程数据结构 */
struct task_struct {
    uint64_t state;     // 线程状态
    uint64_t counter;   // 运行剩余时间
    uint64_t priority;  // 运行优先级 1 最低 10 最高
    uint64_t pid;       // 线程 id

    struct thread_struct thread;
};

/* 线程初始化，创建 NR_TASKS 个线程 */
void task_init();

/* 在时钟中断处理中被调用，用于判断是否需要进行调度 */
void do_timer();

/* 调度程序，选择出下一个运行的线程 */
void schedule();

/* 线程切换入口函数 */
void switch_to(struct task_struct *next);

/* dummy funciton: 一个循环程序，循环输出自己的 pid 以及一个自增的局部变量 */
void dummy();

#endif
