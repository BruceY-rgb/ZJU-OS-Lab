#include "mm.h"
#include "defs.h"
#include "proc.h"
#include "stdlib.h"
#include "printk.h"
#include "string.h"
#include "elf.h"

extern void __dummy();
extern void __switch_to(struct task_struct *prev, struct task_struct *next);
extern uint64_t swapper_pg_dir[];
extern char _sramdisk[];
extern char _eramdisk[];
extern void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm);

// PTE flags (需要与 vm.c 中的定义保持一致)
#define PTE_V (1UL << 0)
#define PTE_R (1UL << 1)
#define PTE_W (1UL << 2)
#define PTE_X (1UL << 3)
#define PTE_U (1UL << 4)

static inline uint64_t r_sstatus() {
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

/**
 * load_program - 加载 ELF 格式的用户程序
 * @task: 目标进程的 task_struct
 *
 * 从 _sramdisk 读取 ELF 文件，解析 Program Headers，
 * 将所有 PT_LOAD 类型的 segment 加载到用户空间
 */
void load_program(struct task_struct *task) {
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;

    // 验证 ELF magic number
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
        ehdr->e_ident[EI_MAG3] != ELFMAG3) {
        printk("[load_program] Invalid ELF file!\n");
        return;
    }

    // 获取 Program Header 数组
    Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);

    // 遍历所有 Program Headers
    for (int i = 0; i < ehdr->e_phnum; ++i) {
        Elf64_Phdr *phdr = &phdrs[i];

        // 只加载 PT_LOAD 类型的 segment
        if (phdr->p_type == PT_LOAD) {
            // 计算需要的页数（按 p_memsz，因为内存中可能比文件中大）
            // p_vaddr 可能不是页对齐的，需要向下对齐到页边界
            uint64_t va_start = phdr->p_vaddr;
            uint64_t va_end = phdr->p_vaddr + phdr->p_memsz;
            uint64_t va_start_aligned = PGROUNDDOWN(va_start);
            uint64_t va_end_aligned = PGROUNDUP(va_end);
            uint64_t segment_pages = (va_end_aligned - va_start_aligned) / PGSIZE;

            // 分配物理页
            void *segment_mem = alloc_pages(segment_pages);

            // 清零整个分配的内存
            memset(segment_mem, 0, segment_pages * PGSIZE);

            // 计算在页内的偏移
            uint64_t offset_in_page = va_start - va_start_aligned;

            // 从 ELF 文件中拷贝数据到分配的内存
            // 注意：只拷贝 p_filesz 大小的数据，剩余部分（.bss）已经被 memset 清零
            memcpy((char*)segment_mem + offset_in_page,
                   _sramdisk + phdr->p_offset,
                   phdr->p_filesz);

            // 设置权限标志
            uint64_t perm = PTE_V | PTE_U;  // Valid + User
            if (phdr->p_flags & PF_R) perm |= PTE_R;  // Readable
            if (phdr->p_flags & PF_W) perm |= PTE_W;  // Writable
            if (phdr->p_flags & PF_X) perm |= PTE_X;  // Executable

            // 建立虚拟地址到物理地址的映射
            create_mapping(task->pgd,
                          va_start_aligned,
                          (uint64_t)segment_mem - PA2VA_OFFSET,  // 物理地址
                          segment_pages * PGSIZE,
                          perm);
        }
    }

    // 设置程序入口点
    task->thread.sepc = ehdr->e_entry;
}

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
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;

        // 1. 初始化 sstatus, sscratch (sepc 将在 load_program 中设置)
        task[i]->thread.sscratch = USER_END;  // 用户态栈指针

        // 配置 sstatus: SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问User页面)
        uint64_t status = r_sstatus();
        status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
        status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
        task[i]->thread.sstatus = status;

        // 2. 创建进程独立页表
        task[i]->pgd = (uint64_t*)kalloc();
        memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表

        // 3. 加载 ELF 格式的用户程序
        // load_program 会解析 ELF 文件，加载所有 PT_LOAD segments
        // 并设置 task[i]->thread.sepc 为程序入口点
        load_program(task[i]);

        // 4. 分配并映射用户态栈
        uint64_t *user_stack = (uint64_t*)alloc_page();

        // 映射用户态栈到 USER_END - PGSIZE 处 (用户态栈从高地址向低地址增长)
        create_mapping(task[i]->pgd,
                      USER_END - PGSIZE,
                      (uint64_t)user_stack - PA2VA_OFFSET,  // 物理地址
                      PGSIZE,
                      PTE_U | PTE_R | PTE_W | PTE_V);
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
        printk("\nswitch to [PID = %d COUNTER = %d]\n", current->pid, current->counter);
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

        for(i = 1; i < NR_TASKS; i++){  // 从 1 开始，跳过 idle 进程
            if(!task[i]) continue;
            task[i]->counter = task[i]->priority;
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
        }
    }
}
