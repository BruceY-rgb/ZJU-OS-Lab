    .extern start_kernel
    # 声明一个外部符号start_kernel
    # 告诉汇编器：这个符号是在别的文件(.c文件)中定义的
    # 这个函数是内核启动后第一个执行的函数C函数
    .extern mm_init
    .extern task_init
    .section .text.init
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

    call mm_init

    call task_init
    
    andi sp, sp, -16 # 栈顶对齐

    # 设置stvec = _traps
    la t0, _traps
    csrw stvec, t0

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
    li t0, 1<<1
    csrs sstatus, t0 # 按位或，只修改sstatus[SIE]


    j start_kernel # 无条件跳转到内核启动函数start_kernel
    # ------------------


    .section .bss.stack
    # 切换到.bss.stack段，该段用于放置未初始化的全局变量或内存区
    .p2align 4
    .globl boot_stack 
    # 作为栈底的标识符

    # boot_stack = 栈底地址(低地质) 标记当前地址为栈的起始位置
    # boot_stack_top = 栈顶地址(高地址)
boot_stack:
    .space 4096 # <-- 用于在bss段中保留指定的字节数，4KiB = 4096B
    .globl boot_stack_top # 该符号会自动位于，它会自动位于这4096字节的末尾(高地址位置)
boot_stack_top: