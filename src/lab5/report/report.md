<img src="cover.jpg" alt="cover" style="zoom:43%;" />

<div align="left">
  <font face="楷体" size = 5>
      &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp课程名称：</font><font face="楷体" size = 5><u>&nbsp&nbsp&nbsp操作系统&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
      &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp实验名称：<u>&nbsp&nbsp&nbspLab 5: RV64 缺页异常处理与 fork 机制&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
      &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp姓&nbsp&nbsp&nbsp&nbsp名：</font><font face="楷体" size = 5><u>&nbsp&nbsp&nbsp 杨思行&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
      &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp学&nbsp&nbsp&nbsp&nbsp院：</font><font face="楷体" size = 5><u>&nbsp&nbsp&nbsp计算机科学与技术学院&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
     &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp系：</font><font face="楷体" size = 5><u>&nbsp&nbsp&nbsp计算机科学与技术系&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
     &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp专&nbsp&nbsp&nbsp&nbsp业：<u>&nbsp&nbsp&nbsp计算机科学与技术&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
      &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp学&nbsp&nbsp&nbsp&nbsp号：<u>&nbsp&nbsp&nbsp3230104703&nbsp&nbsp&nbsp</u>
  </font><br/><br/>
    <font face="楷体" size = 5>
     &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp指导教师：<u>&nbsp&nbsp&nbsp张治坤&nbsp&nbsp&nbsp</u>
  </font><br/><br/><br/>
    <center><font face="黑体" size = 5>
    报告日期: 2025年月日
  </font>
    </center>
</div>
<div STYLE="page-break-after: always;"></div>

<center>
    <font face="黑体" size=5>
        <b>浙江大学实验报告</b>
    </font><br/><br/><br/>
</center>
<div align="left">
    <font face="黑体" size=4>
         &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp课程名称：<u>&nbsp&nbsp&nbsp&nbsp操作系统&nbsp&nbsp&nbsp</u>实验类型:<u>&nbsp&nbsp&nbsp&nbsp综合&nbsp&nbsp&nbsp</u>
        </font><br/><br/>
    <font face="黑体" size=4>
         &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp实验项目名称:<u>&nbsp&nbsp&nbsp&nbsp Lab 5: RV64 缺页异常处理与 fork 机制
 &nbsp&nbsp&nbsp</u>
        </font><br/><br/><font face="黑体" size=4>
         &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp学生姓名:<u>&nbsp杨思行&nbsp  &nbsp</u>专业: <u>&nbsp&nbsp 计算机科学与技术&nbsp&nbsp</u>学号: <u>&nbsp&nbsp 3230104703&nbsp&nbsp</u>
        </font><br/><br/><font face="黑体" size=4>
         &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp同组学生姓名:<u>&nbsp&nbsp&nbsp&nbsp  &nbsp&nbsp&nbsp</u>指导老师: <u>&nbsp&nbsp&nbsp&nbsp张治坤&nbsp&nbsp&nbsp&nbsp</u>
        </font><br/><br/><font face="黑体" size=4>
         &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp实验地点:<u>&nbsp&nbsp&nbsp曹光彪西-504 &nbsp&nbsp&nbsp</u>实验日期: <u>&nbsp&nbsp 2025年12月10日&nbsp&nbsp</u>
    </font><br/>
</div>


# 一、实验目的和要求

## 1. 实验目的

- 通过`vm_area_struct`数据结构体实现对进程多区域虚拟内存的管理
- 在Lab4实现用户态程序的基础上，添加缺页异常处理`page fault handler`
- 为进程添加fork机制，能够支持通过fork创建新的用户态进程

## 2. 实验要求

**RISCV Page Faults**

有三种不同的`Page Fault`

![alt text](image.png)

处理缺页异常时可能需要用到以下信息

- 触发page fault时访问的虚拟内存地址,`stval`寄存器被硬件自动设置为该出错VA地址
- 导致page fault的类型保存在`scause`寄存器中
- 发生page fault的指令执行位置，保存在`sepc`中
- 当前进程合法的VMA映射关系，保存在`vm_area_struct`链表中
- 发生异常的虚拟地址对应的PTE(page table entry)中记录的异常信息

**Fork系统调用**

- 作用：将进行了该系统调用的task完整复制一份，并加入ready queue。这样在下一次调度发生时，调度器就能多发现一个task。之后新的task就可以被调度到`RUNNING`从而开始执行。`Fork`特点如下
  - Fork通过复制当前进程创建一个新的进程，新进程被称为子进程
  - 子进程和父进程在 **不同的内存空间上运行**
  - Fork成功时，父进程返回子进程的PID，子进程返回`0`；失败时，父进程返回`-1`
  - 创建的子task需要深拷贝`task_struct`  ，调整自己的页表、栈和CSR寄存器等信息，复制一份在用户态会用到的内存信息(用户态的栈、程序的代码和数据等)，并且将自己伪装成是一个因为调度而加入了Ready Queue的普通程序来等待调度。在调度发生时，这个新task就像是原本就在等待调度一样，被调度器选择并调度

# 二、实验步骤

## 1. 缺页异常处理

### 1.1 实现虚拟内存管理功能

- 每个vma块都有自己的flag来定义权限以及分类，需要添加以下宏

```c
#define VM_ANON 0x1
#define VM_READ 0x2
#define VM_WRITE 0x4
#define VM_EXEC 0x8
```

- `vm_area_struct`
  - 是Linux中的虚拟内存管理的基本单元
  - 保存了有关连续虚拟内存区域(简称vma)的信息
  - 每一个`vm_area_struct`都对应于task地址空间的唯一连续区间

```c
struct vm_area_struct {
    struct mm_struct *vm_mm;    // 所属的 mm_struct
    uint64_t vm_start;          // VMA 对应的用户态虚拟地址的开始
    uint64_t vm_end;            // VMA 对应的用户态虚拟地址的结束
    struct vm_area_struct *vm_next, *vm_prev;   // 链表指针
    uint64_t vm_flags;          // VMA 对应的 flags
    // struct file *vm_file;    // 对应的文件（目前还没实现，而且我们只有一个 uapp 所以暂不需要）
    uint64_t vm_pgoff;          // 如果对应了一个文件，那么这块 VMA 起始地址对应的文件内容相对文件起始位置的偏移量
    uint64_t vm_filesz;         // 对应的文件内容的长度
};

struct mm_struct {
    struct vm_area_struct *mmap;
};

struct task_struct {
    uint64_t state;    
    uint64_t counter; 
    uint64_t priority; 
    uint64_t pid;    

    struct thread_struct thread;
    uint64_t *pgd;
    struct mm_struct mm;
};
```

### 1.2 实现find_vm函数

- 用于找到我们期望地址上的`vm_area_struct`
- 如果链表上没有找到该`vm_area_struct`那么返回NULL

```c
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
```

### 1.3 实现do_mmap函数

- 实现添加我们需要的`vm_area_struct`
- 根据传入的参数构建结构体并添加到`mm`指向的VMA链表中

```c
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
```

!!! warning
    这里一个很重要的地方我认为在于新节点的前后指针一定要在插入链表操作之前初始化为NULL。否则在插入后指针的值可能会出问题

### 1.4 修改task_init()

- 根据`vm_area_struct`中的`vm_flags`来确定当前发生的错误类型和处理方案
- 在初始化task时我们不进行内存分配和建立页表映射
- 回退到用户态进行程序执行的时候就会因为没有映射而发生page fault，进入page fault handler函数之后再分配空间(根据需要拷贝的内容大小)进行映射

```c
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

        // // 3. 加载 ELF 格式的用户程序
        // // load_program 会解析 ELF 文件，加载所有 PT_LOAD segments
        // // 并设置 task[i]->thread.sepc 为程序入口点
        // load_program(task[i]);

        // // 4. 分配并映射用户态栈
        // uint64_t *user_stack = (uint64_t*)alloc_page();

        // // 映射用户态栈到 USER_END - PGSIZE 处 (用户态栈从高地址向低地址增长)
        // create_mapping(task[i]->pgd,
        //               USER_END - PGSIZE,
        //               (uint64_t)user_stack - PA2VA_OFFSET,  // 物理地址
        //               PGSIZE,
        //               PTE_U | PTE_R | PTE_W | PTE_V);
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
                // 不是匿名区域(有文件内容)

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

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
}
```

### 1.5 实现page_fault_handler函数

```c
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
```

**测试缺页处理**

![alt text](image-1.png)

## 2. 实现fork系统调用

### 2.1 修改数据结构定义

- 将`NT_TASKS`从(1+4)改为(1+8)
- 添加全局变量声明`extern uint64_t nr_tasks;`

### 2.2 深拷贝task_struct

```c
struct task_struct* child = (struct task_struct*)kalloc();
    if(!child){
        printk(RED"[do_fork] failed to allocate new task_struct\n" RESET);
        return -1;
    }
    memcpy(child, current, sizeof(struct task_struct));
```

### 2.3 修改子进程的基本信息

```c
child->pid = nr_tasks;
child->state = TASK_RUNNING;
child->counter = child->priority;
```

### 2.4 创建子进程的页表并复制内核页表

```c
child->pgd = (uint64_t*)kalloc();
memcpy(child->pgd, swapper_pg_dir, PGSIZE);
```

### 2.5 遍历父进程VMA，并遍历父进程页表

```c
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
```

### 2.6 Copy-on-Write

```c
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
```

### 2.7 设置子进程返回上下文

```c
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
```

### 2.8 将子进程放入任务数组

```c
task[nr_tasks++] = child;
```

# 三、讨论与心得

## 3.1 Page Fault的地址对齐问题

我在最初的代码中会出现这样的情况，代码反复输出`[trap] unknown exception: scause = 2, sepc = 100e8`.其中`scause = 2`的表示非法指令，说明Page Fault并没有正确执行，或者映射建立后内存中的内容不对。于是我使用下面的方案进行gdb调试

```gdb
(gdb) target remote: 1234
Remote debugging using : 1234
0x0000000000001000 in ?? ()
(gdb) b trap_handler
Breakpoint 1 at 0xffffffe0002020ac: file trap.c, line 34.
(gdb) b do_page_fault
Breakpoint 2 at 0xffffffe000201324: file proc.c, line 218.
(gdb) b create_mapping
Breakpoint 3 at 0xffffffe0002022a8: file vm.c, line 84.
(gdb) b switch_to
Breakpoint 4 at 0xffffffe0002016e4: file proc.c, line 370.
(gdb) c
Continuing.
```

调试输出之后我发现，第一次的`scause`存储内容是正常的，其值为`12`,同时，调度程序、内存映射在初始阶段也都是正常的。

```gdb
(gdb) c
Continuing.

Breakpoint 3, create_mapping (
    pgtbl=0xffffffe00020b000 <swapper_pg_dir>,
    va=18446743936272695296, pa=2149580800, sz=14024,
    perm=11) at vm.c:84
84	    uint64_t start  = PGROUNDDOWN(va);
(gdb) c
Continuing.

Breakpoint 3, create_mapping (
    pgtbl=0xffffffe00020b000 <swapper_pg_dir>,
    va=18446743936272711680, pa=2149597184, sz=920,
    perm=3) at vm.c:84
84	    uint64_t start  = PGROUNDDOWN(va);
(gdb) c
Continuing.

Breakpoint 3, create_mapping (
    pgtbl=0xffffffe00020b000 <swapper_pg_dir>,
    va=18446743936272715776, pa=2149601280,
    sz=132100096, perm=7) at vm.c:84
84	    uint64_t start  = PGROUNDDOWN(va);
(gdb) c
Continuing.

Breakpoint 4, switch_to (next=0xffffffe0002d1000)
    at proc.c:370
370	    if(current != next){
(gdb) c
Continuing.

Breakpoint 1, trap_handler (scause=12, sepc=65768,
    regs=0xffffffe0002d1f00) at trap.c:34
warning: Source file is more recent than executable.
34	void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) 
```

但是第一次缺页异常发生之后`create_mapping`被调用之后紧接着`scause = 2`，同时`sepc`的地址和第一次缺页异常发生时的地址相同均为`sepc = 65768`，这说明 **映射建立了，但是映射到的内存内容是错误的**

```gdb
Breakpoint 3, create_mapping (pgtbl=0xffffffe0002d2000,
    va=65536, pa=2150486016, sz=4096, perm=31)
    at vm.c:84
84	    uint64_t start  = PGROUNDDOWN(va);
(gdb) c
Continuing.

Breakpoint 1, trap_handler (scause=2, sepc=65768,
    regs=0xffffffe0002d1f00) at trap.c:34
34	void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) 
```

经过检查问题在于`p_vaddr`可能不是页对齐的，但是我们在`Page Fault`处理时是按页映射的。原来的建立VMA的方式如下

```c
do_mmap(&task[i]->mm,
        phdr->p_vaddr,
        phdr->p_memsz,
        phdr->p_offset,
        phdr->p_filesz,
        flags
);
```

这种情况下当Page Fault发生时，计算的`page_offset = va_aligned - vma->vm_start`很有可能是一个负数，从而导致拷贝错误信息。正确的做法是在`do_mmap`时也要实现对`va_start`和`va_end`的对齐，分别向下和向上对齐

## 3.2 子进程的sscratch寄存器值问题

最开始我的sscratch寄存器赋值方案是直接令`child->thread.sscratch = current->thread.sscratch`，但是在输出时我遇见了这种情况

![alt text](image-2.png)

在对page fault进行处理之后，在demand page时拿到了一个非法的地址，导致程序被中断。出错地址是`0x4000000018`,而`USER_END = 0x40000000`，这个地址超出了用户空间

如果使用原有的赋值方式，在`__traps`的入口处

```asm
csrw sp, sscratch, sp # 交换sp和sscratch的值
```

这意味着

- 进入trap时:sscratch变成用户栈的sp指针，也就是父进程在ecall时的实际栈指针
- trap处理期间:sscratch保存着用户sp

但是在`do_fork`中，`current->thread.sp`是`__switch_to`保存的值而不是当前trap frame中的用户`sp`

而正常来说子进程的`sscratch`应该是父进程在ecall时的用户栈指针，而这个值的实际保存位置应该是sscratch CSR寄存器，而不是`current->thread.sp`

# 四、思考题

## 4.1 Page Fault 时拷贝 ELF 程序内容的逻辑

- 从 stval 获取出错地址，通过 find_vma 查找对应 VMA
- 分配物理页并清零
- 对于非匿名区域，计算 page_offset 和 file_offset，从
_sramdisk + file_offset 拷贝数据
- 建立页表映射

## 4.2 do_fork 中的栈指针问题

### 4.2.1 父进程的内核栈和用户栈指针

- **父进程内核栈指针**：在 `do_fork` 被调用时，父进程正处于内核态（处理 `SYS_CLONE` 系统调用），此时的内核栈指针就是 `regs` 参数指向的位置（即 trap frame 所在的栈位置）
- **父进程用户栈指针**：保存在 `sscratch` CSR 寄存器中。在 `_traps` 入口处通过 `csrrw sp, sscratch, sp` 交换后，用户态 sp 被保存到了 sscratch 中

### 4.2.2 子进程的内核栈和用户栈指针的值

- **子进程内核栈指针**：应该指向子进程 task_struct 页的高地址处，具体为 `(uint64_t)child + PGSIZE - 256`，即子进程内核栈顶部预留 256 字节用于存放 `pt_regs`
- **子进程用户栈指针**：应该与父进程相同，即从 `sscratch` CSR 寄存器读取的值。因为 fork 后子进程和父进程共享相同的用户栈位置（虽然物理页已经被拷贝）

### 4.2.3 子进程的内核栈和用户栈指针应该赋值给谁

- **内核栈指针** → `child->thread.sp`：用于 `__switch_to` 恢复子进程上下文时使用
- **用户栈指针** → `child->thread.sscratch`：当子进程从内核态返回用户态时，通过 `__switch_to` 恢复到 `sscratch` CSR，然后在 `_traps` 返回时通过 `csrrw sp, sscratch, sp` 交换回用户态 sp

代码实现：
```c
child->thread.sp = (uint64_t)child_regs;          // 内核栈指针
uint64_t user_sp;
asm volatile("csrr %0, sscratch" : "=r" (user_sp));
child->thread.sscratch = user_sp;                 // 用户栈指针
```

## 4.3 为什么要为子进程 pt_regs 的 sepc 手动加四？

```c
child_regs->sepc += 4;
```

原因：
1. `sepc` 保存的是触发异常（ecall）时的 PC 值，即 `ecall` 指令的地址
2. 如果不加 4，子进程通过 `sret` 返回用户态后会再次执行 `ecall` 指令，导致无限循环的系统调用
3. RISC-V 中 `ecall` 是 4 字节指令，所以 `sepc + 4` 指向 `ecall` 的下一条指令
4. 父进程的 `sepc` 也会在 `trap_handler` 返回前被加 4（在 syscall 处理逻辑中），但子进程的 `pt_regs` 是从父进程拷贝的，此时父进程的 sepc 还未被修改，所以需要手动为子进程加 4

## 4.4 FORK2 中 "ZJU OS Lab5" 的位置和 Page Fault

### 4.4.1 内存位置分析

在 FORK2 测试中：
```c
char placeholder[8192];  // 8KB 的全局数组
placeholder[4096] = 'Z'; // 从偏移 4096 开始写入 "ZJU OS Lab5"
...
```

`placeholder` 是一个全局变量，位于 `.bss` 段（未初始化数据段）。由于是 8KB 大小，至少跨越 2 个物理页：
- `placeholder[0..4095]` 在第一个页
- `placeholder[4096..8191]`（包含 "ZJU OS Lab5"）在第二个页

### 4.4.2 是否产生 Page Fault

**是的，会产生 Page Fault**。原因：
1. 采用 demand paging 机制，初始化时只建立 VMA 记录，不实际分配物理页
2. 当执行 `placeholder[4096] = 'Z'` 时，由于该虚拟地址没有对应的页表映射，会触发 Store Page Fault（scause = 15）
3. Page Fault Handler 会为该页分配物理页，由于 `.bss` 段是匿名区域（VM_ANON），只需清零即可，不需要从 ELF 文件拷贝数据
4. 建立映射后，写入 "ZJU OS Lab5" 成功

![alt text](image-3.png)

## 4.5 FORK3 进程 fork 过程分析

### 4.5.1 进程树分析

```
初始状态：PID=1 进程运行，global_variable=0

第1行: printf → 输出 global_variable=0，然后 global_variable++，变为1
第2行: fork() #1 → 创建 PID=2
       此时: PID=1 (global=1), PID=2 (global=1)
第3行: fork() #2 → PID=1 创建 PID=3, PID=2 创建 PID=4
       此时: PID=1(global=1), PID=2(global=1), PID=3(global=1), PID=4(global=1)
第4行: printf → 4个进程各输出 global_variable=1，然后各自++，变为2
第5行: fork() #3 → 每个进程再 fork 一次
       PID=1→PID=5, PID=2→PID=6, PID=3→PID=7, PID=4→PID=8
       此时8个进程，每个 global=2
```

进程树：
```
        PID=1 (初始进程)
       /    
    PID=2   PID=3
    /   \   /   \
  PID=4 PID=6 PID=5 PID=7
         (fork #3 产生的：PID=5,6,7,8)
```

### 4.5.2 各进程 global_variable 输出起始值

| PID | fork 时继承的 global | 第一次 printf 输出值 |
|-----|---------------------|---------------------|
| 1   | 0 (初始)            | 0, 1, 2, 3, ...     |
| 2   | 1 (fork#1后)        | 1, 2, 3, ...        |
| 3   | 1 (fork#2后)        | 1, 2, 3, ...        |
| 4   | 1 (fork#2后)        | 1, 2, 3, ...        |
| 5   | 2 (fork#3后)        | 2, 3, 4, ...        |
| 6   | 2 (fork#3后)        | 2, 3, 4, ...        |
| 7   | 2 (fork#3后)        | 2, 3, 4, ...        |
| 8   | 2 (fork#3后)        | 2, 3, 4, ...        |

注意：
- PID=1 会输出 0（第一个 printf），然后输出 1（第二个 printf），然后从 2 开始循环输出

![alt text](image-4.png)

- PID=2,3,4 在第一个 fork 或第二个 fork 时被创建，继承 global=1，所以从 1 开始输出

![alt text](image-5.png)

- PID=5,6,7 在第三个 fork 时被创建，继承 global=2，所以从 2 开始输出

![alt text](image-6.png)
![alt text](image-7.png)
