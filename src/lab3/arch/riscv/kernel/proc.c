#include "mm.h"
#include "defs.h"
#include "proc.h"
#include "stdlib.h"
#include "printk.h"

extern void __dummy();
extern void __switch_to(struct task_struct *prev, struct task_struct *next);

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init() {
    srand(2024);

    // 1. 调用 kalloc() 为 idle 分配一个物理页
    // 2. 设置 state 为 TASK_RUNNING;
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
    idle->state = TASK_RUNNING;
    idle->counter = 0;
    idle->priority = 0;
    idle->pid = 0;
    current = idle;
    task[0] = idle;

    // 1. 参考 idle 的设置，为 task[1] ~ task[NR_TASKS - 1] 进行初始化
    // 2. 其中每个线程的 state 为 TASK_RUNNING, 此外，counter 和 priority 进行如下赋值：
    //     - counter  = 0;
    //     - priority = rand() 产生的随机数（控制范围在 [PRIORITY_MIN, PRIORITY_MAX] 之间）
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
    for(int i = 1; i < NR_TASKS; i++){
        task[i] = (struct task_struct*)kalloc();
        task[i]->state = TASK_RUNNING;
        task[i]->counter = 0;
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
        task[i]->pid = i;
        task[i]->thread.ra = (uint64_t)__dummy;
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;//Problem solving

        //printk("the initial ra is %p\n", task[i]->thread.ra);
    }

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
}

#if TEST_SCHED
#define MAX_OUTPUT ((NR_TASKS - 1) * 10)
char tasks_output[MAX_OUTPUT];
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
    uint64_t auto_inc_local_var = 0;
    int last_counter = -1;
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
            if (current->counter == 1) {
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
            }                           // in case that the new counter is also 1, leading the information not printed.
            // printk("[PID = %d] is ready. counter = %d\n", current->pid, current->counter);
            last_counter = current->counter;
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
            #if TEST_SCHED
            tasks_output[tasks_output_index++] = current->pid + '0';
            if (tasks_output_index == MAX_OUTPUT) {
                for (int i = 0; i < MAX_OUTPUT; ++i) {
                    if (tasks_output[i] != expected_output[i]) {
                        printk("\033[31mTest failed!\033[0m\n");
                        printk("\033[31m    Expected: %s\033[0m\n", expected_output);
                        printk("\033[31m    Got:      %s\033[0m\n", tasks_output);
                        sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
                    }
                }
                printk("\033[32mTest passed!\033[0m\n");
                printk("\033[32m    Output: %s\033[0m\n", expected_output);
                sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
            }
            #endif
        }
    }
}

// void switch_to(struct task_struct *next) { 
//     //printk("switch_to: %d\n", next->pid);
//     if(current != next){
//         struct task_struct *prev = current;
//         current = next;
//         // printk("the current ra is %p\n", prev->thread.ra);
//         // printk("the current is euqal to idle? %d\n", prev == idle);
//         // printk("the next ra is %p\n", next->thread.ra);
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
        struct task_struct *prev = current;
        current = next;
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk("\n");
        printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
        __switch_to(prev, next);
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}

// void do_timer() {
    
//     if(current == idle || current->counter <= 0 ){
//         schedule();
//     }
//     else{
//         current->counter--;
//         if(current->counter > 0){
//             return ;
//         }
//         else {
//             schedule();
//         }
//     }

    
// }

void do_timer(){
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
        //printk("1\n");
        schedule();
    }
    else if(--current->counter == 0) 
    {
        //printk("2\n");
        schedule();
    }

    //else return;
}

//使用递归的形式，存在性能问题

// void schedule() {
//     int i, next = 0;
//     long c = -1;

//     // 选择counter最大的就绪任务
//     for (i = 0; i < NR_TASKS; i++) {
//         if (!task[i]) continue;
//         if (task[i]->state == TASK_RUNNING && task[i]->counter > c) {
//             c = task[i]->counter;
//             next = i;
//         }
//     }

//     // 如果找到counter>0的任务，立即调度
//     if (c > 0) {
//         switch_to(task[next]);
//         return;
//     }

//     // 所有任务counter用尽，重新分配
//     for (i = 0; i < NR_TASKS; i++) {
//         if (!task[i]) continue;
//         // counter = counter/2 + priority (多级反馈)
//         task[i]->counter = (task[i]->counter >> 1) + task[i]->priority;
//     }

//     // 重新调度
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
        c = 0;

        for(i = 0; i < NR_TASKS; i++){
            if(!task[i]) {
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
                if(c == 0 || task[i]->counter > c){
                    c = task[i]->counter;
                    next = i;
                }
                
            } 
        }
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
            return;
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 0; i < NR_TASKS; i++){
            if(!task[i]) continue;
            task[i]->counter = task[i]->priority;
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
        }
    }
}
