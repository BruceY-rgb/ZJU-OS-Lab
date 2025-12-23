.extern start_kernel
    # 声明一个外部符号start_kernel
    # 告诉汇编器：这个符号是在别的文件(.c文件)中定义的
    # 这个函数是内核启动后第一个执行的函数C函数
    .extern mm_init
    .extern task_init
    .extern virtio_dev_init
    .extern mbr_init
    .section .text.init
    .extern setup_vm
    .extern setup_vm_final
    .globl relocate
    # 指定接下来的占领应该放在名为.text.entry的段中
    # 自定义代码段，通常用来存放程序入口代码
    # 这里的代码是CPU加电或者跳转进内核时执行的第一段指令
    .globl _start
    # 声明一个全局符号_start
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
    call setup_vm
    call relocate
    call mm_init

    call setup_vm_final

    
    
    andi sp, sp, -16 # 栈顶对齐

    # 设置stvec = _traps
    la t0, _traps
    csrw stvec, t0

    # 开启分页后（csrw satp），CPU所有指令取值都走虚拟地址
    # 但是stvec仍然指向物理地址->中断发生时跳转到非法地址导致整个程序都会卡在一个未知的位置
    # 所以要将stvec也映射到虚拟地址空间

    # 开启时钟中断
    # SITE是sie的第五位
    li t0, 1<<5 # 0000 0001 -> 0001 0000
    csrs sie, t0

    # 设置第一次时钟中断
    rdtime t1 # t1 = 当前时间
    # 设置一个时间间隔
    li t0, 10000000
    add t1, t1, t0

    # 调用sbi_set_timer,开启时钟设置
    mv a0, t1
    call sbi_set_timer

    # 开启S态下的中断响应
    # 注释掉 sstatus.SIE 设置，确保 schedule 过程不受中断影响
    # 根据 RISC-V Privileged Spec，CPU 在用户态运行时会自动接收 S 态时钟中断
    # li t0, 1<<1
    # csrs sstatus, t0 # 按位或，只修改sstatus[SIE]

    call task_init
    call virtio_dev_init
    call mbr_init
    j start_kernel # 无条件跳转到内核启动函数start_kernel
    # ------------------


    

    # boot_stack = 栈底地址(低地质) 标记当前地址为栈的起始位置
    # boot_stack_top = 栈顶地址(高地址)

relocate:
    # set ra = ra + PA2VA_OFFSET
    # set sp = sp + PA2VA_OFFSET (If you have set the sp before)

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    li t0, 0xffffffe000000000 // load VM_START
    li t1, 0x80000000 //load PHY_START
    sub t0, t0, t1 //CALCULATE THE PA2VA_OFFSET(t0 = PA2VA_OFFSET)
    add sp, sp, t0
    add ra, ra, t0

    auipc t1, 0
    addi t1, t1, 32        # 跳到 label 1:（从 auipc 到 1: 有 8 条指令）
    add t1, t1, t0
    csrw stvec, t1

    # need a fence to ensure the new translations are in use
    sfence.vma zero, zero

    # set satp with early_pgtbl

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    la t2, early_pgtbl
    srli t2, t2, 12
    li t1, 8
    slli t1, t1, 60
    or t2, t2, t1

    sfence.vma zero, zero
    csrw satp, t2 # write to satp register

.align 2
1:
    sfence.vma zero, zero
    ret

    .section .bss.stack
    # 切换到.bss.stack段，该段用于放置未初始化的全局变量或内存区
    .p2align 4
    .globl boot_stack 
    # 作为栈底的标识符
    # 该段放在relocate之前会导致一些问题
    # .bss.stack是一个数据段（用以存放未初始化的数据，如栈空间）
    # 而relocate是一个函数，本来应该放在可执行的代码段中，而如果放在前面会导致relocate函数被放在数据段中，在调试时甚至找不到该符号

boot_stack:
    .space 4096 # <-- 用于在bss段中保留指定的字节数，4KiB = 4096B
    .globl boot_stack_top # 该符号会自动位于，它会自动位于这4096字节的末尾(高地址位置)
boot_stack_top: