#include "mm.h"
#include "defs.h"
#include "proc.h"
#include "stdlib.h"
#include "printk.h"
#include "string.h"
#include "elf.h"
#include "fs.h"

extern void __dummy();
extern void __switch_to(struct task_struct *prev, struct task_struct *next);
extern void __ret_from_fork();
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
// #define PTE_A (1UL << 6)
// #define PTE_D (1UL << 7)

// // ANSI 颜色定义
// //#define RED     "\033[1;31m"
// #define GREEN   "\033[1;32m"
// #define YELLOW  "\033[1;33m"
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

static inline uint64_t r_sstatus() {
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

uint64_t nr_tasks = 2;              // 当前线程数量，初始时仅有 idle 线程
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

    //printk(RED"There are %d tasks now.\n" RESET, nr_tasks);

    for(int i = 1; i < nr_tasks; i++){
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

        // 初始化mm_struct
        task[i]->mm.mmap = NULL;

        // 解析ELF,但是只建立VMA，不分配内存，不创建映射
        Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
        Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);

        for(int j = 0; j < ehdr->e_phnum; ++j) {
            Elf64_Phdr *phdr = &phdrs[j];

            if (phdr->p_type == PT_LOAD) {
                //计算权限标志
                uint64_t flags = 0;
                if(phdr->p_flags & PF_R) flags |= VM_READ;
                if(phdr->p_flags & PF_W) flags |= VM_WRITE;
                if(phdr->p_flags & PF_X) flags |= VM_EXEC;

                // 处理非页对齐的情况
                uint64_t va_start = PGROUNDDOWN(phdr->p_vaddr);
                uint64_t va_end = PGROUNDUP(phdr->p_vaddr + phdr->p_memsz);
                uint64_t map_size = va_end - va_start;

                // 计算页内偏移
                uint64_t offset_in_page = phdr->p_vaddr - va_start;

                // 建立VMA记录
                // vm_start 是页对齐的起始地址
                // vm_pgoff 需要减去页内偏移，这样 file_offset 计算才正确
                do_mmap(&task[i]->mm,
                        va_start,                           // 页对齐的起始虚拟地址
                        map_size,                           // 页对齐后的内存大小
                        phdr->p_offset - offset_in_page,    // 调整后的文件偏移
                        phdr->p_filesz + offset_in_page,    // 调整后的文件大小
                        flags);
            }
        }

        task[i]->files = file_init();
        //为用户栈建立VMA记录(匿名区域)

        do_mmap(&task[i]->mm,
                USER_END - PGSIZE, //用户栈起始位置
                PGSIZE,//一页大小
                0,//无文件偏移
                0,//无文件内容
                VM_READ | VM_WRITE | VM_ANON);//可读写、匿名
        //设置程序入口点
        task[i]->thread.sepc = ehdr->e_entry;

        //注意不要再调用load_program和alloc用户栈
    }
         // 1. 初始化 sstatus, sscratch (sepc 将在 load_program 中设置)
         //task[i]->thread.sscratch = USER_END;  // 用户态栈指针

         // 配置 sstatus: SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问User页面)
    //     uint64_t status = r_sstatus();
    //     status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
    //     status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
    //     task[i]->thread.sstatus = status;

    //     // 2. 创建进程独立页表
    //     task[i]->pgd = (uint64_t*)kalloc();
    //     memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表

    //     // // 3. 加载 ELF 格式的用户程序
    //     // // load_program 会解析 ELF 文件，加载所有 PT_LOAD segments
    //     // // 并设置 task[i]->thread.sepc 为程序入口点
    //     // load_program(task[i]);

    //     // // 4. 分配并映射用户态栈
    //     // uint64_t *user_stack = (uint64_t*)alloc_page();

    //     // // 映射用户态栈到 USER_END - PGSIZE 处 (用户态栈从高地址向低地址增长)
    //     // create_mapping(task[i]->pgd,
    //     //               USER_END - PGSIZE,
    //     //               (uint64_t)user_stack - PA2VA_OFFSET,  // 物理地址
    //     //               PGSIZE,
    //     //               PTE_U | PTE_R | PTE_W | PTE_V);
    //     // 初始化mm_struct
    //     task[i]->mm.mmap = NULL;

    //     // 解析ELF,但是只建立VMA，不分配内存，不创建映射
    //     Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
    //     Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);

    //     for(int j = 0; j < ehdr->e_phnum; ++j) {
    //         Elf64_Phdr *phdr = &phdrs[j];

    //         if (phdr->p_type == PT_LOAD) {
    //             //计算权限标志
    //             uint64_t flags = 0;
    //             if(phdr->p_flags & PF_R) flags |= VM_READ;
    //             if(phdr->p_flags & PF_W) flags |= VM_WRITE;
    //             if(phdr->p_flags & PF_X) flags |= VM_EXEC;
    //             // 不是匿名区域(有文件内容)

    //             // 处理非页对齐的情况
    //             uint64_t va_start = PGROUNDDOWN(phdr->p_vaddr);
    //             uint64_t va_end = PGROUNDUP(phdr->p_vaddr + phdr->p_memsz);
    //             uint64_t map_size = va_end - va_start;

    //             // 计算页内偏移
    //             uint64_t offset_in_page = phdr->p_vaddr - va_start;

    //             // 建立VMA记录
    //             // vm_start 是页对齐的起始地址
    //             // vm_pgoff 需要减去页内偏移，这样 file_offset 计算才正确
    //             do_mmap(&task[i]->mm,
    //                     va_start,                           // 页对齐的起始虚拟地址
    //                     map_size,                           // 页对齐后的内存大小
    //                     phdr->p_offset - offset_in_page,    // 调整后的文件偏移
    //                     phdr->p_filesz + offset_in_page,    // 调整后的文件大小
    //                     flags);
    //         }
    //     }
    //     //为用户栈建立VMA记录(匿名区域)

    //     do_mmap(&task[i]->mm,
    //             USER_END - PGSIZE, //用户栈起始位置
    //             PGSIZE,//一页大小
    //             0,//无文件偏移
    //             0,//无文件内容
    //             VM_READ | VM_WRITE | VM_ANON);//可读写、匿名
    //     //设置程序入口点
    //     task[i]->thread.sepc = ehdr->e_entry;

    //     //注意不要再调用load_program和alloc用户栈
    // }
    // printk(RED"The sizeof pt_regs is %d\n" RESET, sizeof(struct pt_regs));
    printk(PURPLE"...task_init done!\n2024 ZJU Operating System\n\n" RESET);
}

void do_page_fault(struct pt_regs *regs) {
    /*
    * 1. 通过stval获取bad address
    * 2. 通过find_vma查找是否存在合法的VMA中
    * 3. 分配物理页，根据是否匿名决定是否填充数据
    * 4. 建立映射
    */
    uint64_t scause = csr_read(scause);
    uint64_t stval = csr_read(stval); // 出错的虚拟地址
    uint64_t cause = scause & 0xfff; 

    struct vm_area_struct *vma = find_vma(&current->mm, stval);
    if(vma == NULL){
        printk(RED "[do_page_fault] invalid addr: %lx, sepc: %lx\n" RESET, stval, regs->sepc);
        while(1);
    }

    // 检查权限是否合法
    // cause 12: 指令页错误 -> 需要 VM_EXEC
    // cause 13: 读页错误   -> 需要 VM_READ
    // cause 15: 写页错误   -> 需要 VM_WRITE
    if (cause == 12 && !(vma->vm_flags & VM_EXEC)) {
        printk(RED "[do_page_fault] no exec permission at %lx\n" RESET, stval);
        while(1);
    }
    if (cause == 13 && !(vma->vm_flags & VM_READ)) {
        printk(RED "[do_page_fault] no read permission at %lx\n" RESET, stval);
        while(1);
    }
    if (cause == 15 && !(vma->vm_flags & VM_WRITE)) {
        printk(RED "[do_page_fault] no write permission at %lx\n" RESET, stval);
        while(1);
    }

    // 分配物理页
    void *page = alloc_page();
    memset(page, 0, PGSIZE);//清零

    //计算页对齐的虚拟地址
    uint64_t va_aligned = PGROUNDDOWN(stval);

    //判断是否为匿名区域
    if(vma->vm_flags & VM_ANON){
        // 匿名区域，不需要从文件加载数据，页面已经被 memset 清零
    }
    else{
        // 非匿名区域，需要从ramdisk加载数据
        // 文件映射区域：需要从 ELF 拷贝数据
        //
        // 关键理解：
        // - vma->vm_start 对应文件偏移 vma->vm_pgoff
        // - vma->vm_filesz 是文件中实际有数据的大小
        // - (vma->vm_end - vma->vm_start) 是内存大小，可能大于 filesz（.bss 段）

        // 计算当前页在 VMA 中的偏移
        uint64_t page_offset = va_aligned - vma->vm_start;

        // 计算文件中对应的偏移
        uint64_t file_offset = vma->vm_pgoff + page_offset;

        // 计算需要拷贝的数据量
        // case 1: 整页数据都在文件内容范围内
        // case 2: 只有部分数据在文件内容范围内
        // case 3: 完全超出filesz范围（.bss段，全是0，已经memset过）

        if(page_offset < vma->vm_filesz){
            // 至少有部分数据需要从文件拷贝
            uint64_t copy_size = PGSIZE;

            // 检查是否超出文件范围
            if(page_offset + PGSIZE > vma->vm_filesz){
                copy_size = vma->vm_filesz - page_offset;
            }

            // 从ELF文件拷贝数据
            memcpy(page, _sramdisk + file_offset, copy_size);
        }
        // 如果 page_offset >= vma->vm_filesz，则表示整个页面都在.bss段，无需拷贝
    }

    // 计算PTE权限（匿名和非匿名区域都需要执行）
    // 添加 A (Accessed) 和 D (Dirty) 位，避免硬件触发额外的页错误
    // uint64_t perm = PTE_V | PTE_U | PTE_A | PTE_D;
    uint64_t perm = PTE_V | PTE_U;
    if(vma->vm_flags & VM_READ) perm |= PTE_R;
    if(vma->vm_flags & VM_WRITE) perm |= PTE_W;
    if(vma->vm_flags & VM_EXEC) perm |= PTE_X;

    // 建立映射（匿名和非匿名区域都需要执行）
    create_mapping(current->pgd,
                   va_aligned,
                   (uint64_t)page - PA2VA_OFFSET,  // 物理地址
                   PGSIZE,
                   perm);

}

// 注意：do_page_fault 的调试输出已经移动到 trap.c 中的 trap_handler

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
            // printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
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
        // printk(GREEN "\nswitch to [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET, current->pid, current->priority, current->counter);
        __switch_to(prev, next);
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        // printk("switch_to: same task, no switch\n");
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

        for(i = 0; i < nr_tasks; i++){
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

        for(i = 1; i < nr_tasks; i++){  // 从 1 开始，跳过 idle 进程
            if(!task[i]) continue;
            task[i]->counter = task[i]->priority;
            // printk(YELLOW"SET [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET,task[i]->pid, task[i]->priority, task[i]->counter);
        }
    }
}


struct vm_area_struct* find_vma(struct mm_struct *mm, uint64_t addr) {
    struct vm_area_struct *vma = mm->mmap;
    if(!vma) {
        return NULL;
    }
    while (vma) {
        if(addr >= vma->vm_start && addr < vma->vm_end) {
            return vma;
        }
        vma = vma->vm_next;
    }
    return NULL;
}

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len, uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags) {
    struct vm_area_struct *vma = (struct vm_area_struct*) kalloc();
    
    // 检查内存分配是否成功
    if (!vma) {
        printk("[do_mmap] failed to allocate vma\n");
        return 0;
    }
    
    vma->vm_mm = mm;
    vma->vm_start = addr;
    vma->vm_end = addr + len;
    vma->vm_pgoff = vm_pgoff;
    vma->vm_filesz = vm_filesz;
    vma->vm_flags = flags;
    vma->vm_next = NULL;
    vma->vm_prev = NULL;  

    // 插入链表（处理空链表的情况）
    if (mm->mmap == NULL) {
        mm->mmap = vma;
    } else {
        struct vm_area_struct* tail = mm->mmap;
        while (tail->vm_next) {
            tail = tail->vm_next;
        }
        tail->vm_next = vma;
        vma->vm_prev = tail;
    }

    return addr;
}

uint64_t do_fork(struct pt_regs* regs){
    // // 1.检查当前进程数量
    // if(nr_tasks >= NR_TASKS){
    //     printk(RED"[do_fork] reached max task limit\n" RESET);
    //     return -1;
    // }

    // 2.深拷贝task_struct
    struct task_struct* child = (struct task_struct*)kalloc();
    if(!child){
        printk(RED"[do_fork] failed to allocate new task_struct\n" RESET);
        return -1;
    }
    memcpy(child, current, sizeof(struct task_struct));

    // 3.修改子进程的基本信息
    child->pid = nr_tasks;
    child->state = TASK_RUNNING;
    child->counter = child->priority;

    // 4. 创建新的页表并复制内核页表
    child->pgd = (uint64_t*)kalloc();
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);

    // 5. 遍历父进程VMA，并遍历父进程页表
    struct vm_area_struct* parent_vma = current->mm.mmap;
    struct vm_area_struct* prev_vma = NULL;
    while(parent_vma){
        struct vm_area_struct* new_vma = (struct vm_area_struct*)kalloc();
        if(!new_vma){
            printk(RED"[do_fork] failed to allocate new vma\n" RESET);
            return -1;
        }
        memcpy(new_vma, parent_vma, sizeof(struct vm_area_struct));
        new_vma->vm_mm = &child->mm;
        new_vma->vm_next = NULL;
        new_vma->vm_prev = prev_vma;

        if(prev_vma){
            prev_vma->vm_next = new_vma;
        } else {
            child->mm.mmap = new_vma;
        }

        prev_vma = new_vma;
        parent_vma = parent_vma->vm_next;
    }

    // 6. Copy-on-write
    parent_vma = current->mm.mmap;
    struct vm_area_struct* child_vma = child->mm.mmap;
    while(parent_vma && child_vma){
        uint64_t va_start = parent_vma->vm_start;
        uint64_t va_end = parent_vma->vm_end;

        for(uint64_t va = va_start; va < va_end; va+=PGSIZE){
            uint64_t parent_pte = get_pte(current->pgd, va);
            if(parent_pte & PTE_V){//valid页表项有效
                uint64_t pa = (parent_pte >> 10) << 12; //提取物理地址(>>10去除标志位,<<12页面大小是4KB)

                // 拷贝内容(使用虚拟地址)
                uint64_t* new_page = (uint64_t*)alloc_page();
                memcpy((void*)new_page,(void*)pa + PA2VA_OFFSET, PGSIZE);

                // 在子进程页表中建立映射
                uint64_t perm = parent_pte & 0x3FF; //保留权限位(低10位)
                create_mapping(child->pgd, va, (uint64_t)new_page - PA2VA_OFFSET, PGSIZE, perm);
                printk("copy one page");
            }
        }
        parent_vma = parent_vma->vm_next;
        child_vma = child_vma->vm_next;
    }

    // 7. 设置子进程返回的上下文
    child->thread.ra = (uint64_t)__ret_from_fork;

    // 设置子进程的内核栈指针
    //struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - sizeof(struct pt_regs));
    struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - 256);
    
    child->thread.sp = (uint64_t)child_regs;
    //child->thread.sscratch = current->thread.sscratch; //父进程和子进程使用相同的trap处理方法，进程共享

    uint64_t user_sp;
    asm volatile("csrr %0, sscratch" : "=r" (user_sp)); //获取用户栈指针
    child->thread.sscratch = user_sp; //设置子进程的用户栈指针

    // 设置子进程的pt_regs
    memcpy(child_regs, regs, sizeof(struct pt_regs));
    child_regs->x10 = 0; //子进程返回值为0
    child_regs->sepc += 4;//跳过ecall指令，防止卡死

    // 8. 将子进程放入任务数组
    task[nr_tasks++] = child;

    // printk(GREEN "\n[PID = %d] forked from [PID = %d]\n\n" RESET, child->pid, current->pid);
    return child->pid; // 父进程返回子进程的 PID
}