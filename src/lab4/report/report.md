# 一、实验目的和要求

## 1. 实验目的

- 创建用户态进程，并完成内核态与用户态的转换
- 正确设置用户进程的**用户态栈**和**内核态栈**，并在异常处理时正确切换
- 补充异常处理逻辑，完成指定的**系统调用**(SYSTEM_WRITE,SYS_GETPID)
- 实现用户态`ELF`程序的解析和加载

## 2. 实验要求

- 处理器根据处理器上运行的代码类型在用户态和内核态之间切换，应用程序以用户态运行，操作系统组件以内核态运行
- 当启动用户态应用程序时，内核态将为该应用程序创建一个进程，并提供了专用虚拟地址空间等资源  
  - 每个应用程序的虚拟地址空间是**私有的**，一个应用程序无法更改属于另一个应用程序的数据
  - 每个应用程序都是**独立运行的**，一个应用程序崩溃，其他应用程序和操作系统将不会 收到影响
- 用户态程序可访问的虚拟地址空间是**受限的**
  - 在用户态下，应用程序无法访问内核的虚拟地址，防止其修改关键操作系统数据
  - 当用户程序需要访问关键资源的时候，可以通过**系统调用**来完成用户态程序与操作系统之间的互动
- 使用静态链接的程序，不涉及链接动态链接库的内容
- 使用`ecall`指令进行系统调用，当执行这条指令时，处理器会**提升特权模式**，跳转到异常处理函数，处理这条系统调用



# 二、实验步骤

## 1. 准备工程

修改`vmlinux.lds`，将用户态程序`uapp`加载至`.data`段

```bash
.data : ALIGN(0x1000) {
    _sdata = .;

    *(.sdata .sdata*)
    *(.data .data.*)

    _edata = .;

    . = ALIGN(0x1000);
    _sramdisk = .;
    *(.uapp .uapp*)
    _eramdisk = .;
    . = ALIGN(0x1000);
} >ramv AT>ram
```

- 修改`defs.h`，在`defs.h`中添加用户态程序`uapp`的入口地址和结束地址、
  
```c
#define USER_START (0x0000000000000000) // user space start virtual address
#define USER_END (0x0000004000000000) // user space end virtual address
```

- 从仓库同步源码

```bash
.
├── arch
│   └── riscv
│       ├── Makefile    # 添加了链接 uapp 的部分
│       ├── include
│       │   └── mm.h    # 修改为了 buddy system
│       └── kernel
│           └── mm.c    # 修改为了 buddy system
├── include
│   └── elf.h           # 来自 musl libc
└── user
    ├── Makefile
    ├── getpid.c        # 用户态程序
    ├── link.lds
    ├── printf.c        # 类似 printk
    ├── start.S         # 用户态程序入口
    ├── stddef.h
    ├── stdio.h
    ├── syscall.h
    └── uapp.S          # 提取二进制内容
```

- 修改根目录下的`Makefile`，将`user`文件夹下的内容纳入工程

![alt text](image.png)

## 2. 创建用户态进程

### 2.1 结构体更新

- 本次实验只需要创建4个用户态进程

```c
#if TEST_SCHED
#define NR_TASKS (1 + 4)    // 测试时线程数量
#else
#define NR_TASKS (1 + 4)   // 用于控制最大线程数量（idle 线程 + 31 内核线程）
#endif
```

- 由于创建用户态要对`sepc`,`sstatus`,`sscratch`做设置，我们需要将其加入`thread_struct`
- 由于多个用户态进程需要保证相对隔离，因此不可以公用页表，我们需要为每个用户态进程都创建一个页表并记录在`task_struct`中

```c
struct thread_struct {
    uint64_t ra; //返回地址寄存器，保存中断结束后恢复的位置
    uint64_t sp; //
    uint64_t s[12];
    uint64_t sepc, sstatus, sscratch;
};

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
};
```

> `sepc`: 保存发生异常或中断时的*返回地址*
> `sstatus`: （Supervisor Status Register）中存在一个 SIE（Supervisor Interrupt Enable）比特位，当该比特位设置为 1 时，会响应所有的 S 态 trap，否则将会禁用所有 S 态 trap。
> `sscratch`: 被操作系统用作一个指针，指向当前任务的上下文控制块。可以实现原子性切换

### 2.2 修改`task_init()`

> 由于我们对结构体进行了修改，所以初始化过程中需要修改`task_init()`函数

- 首先我们要对已经修改过的数据结构进行初始化逻辑的添加
  - `sepc`设置为`USER_START`
  - 配置`sstatus`中的`SSP`和`SUM`
     - PP=0 (返回U-Mode)
     - SUM=1 (S-Mode可访问User页面)
   - `sscratch`设置为`U-mode`的sp,值为`USER_END`

```c
// 1. 初始化 sepc, sstatus, sscratch
task[i]->thread.sepc = USER_START;
task[i]->thread.sscratch = USER_END;  // 用户态栈指针

// 配置 sstatus: SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问User页面)
uint64_t status = r_sstatus();
status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
task[i]->thread.sstatus = status;
```

- 接下来我们要对每个进程创建属于自己的页表
  - 为了避免U-Mode和S-Mode切换的时候切换页表，我们将内核页表`swapper_pg_dir`复制到每个进程的页表中
  - 给每一个进程分配一块新的内存地址,将`uapp`二进制文件内容拷贝过去，之后再将其所在的页面映射到对应进程的页表中

- 创建独立页表
  - 因为内核已经建好了所有内核空间映射，复制一份后用户锦城湖仍然能访问内核(这是四s-mode下的特权)，但是用户空间从此独立

```c
// 2. 创建进程独立页表
task[i]->pgd = (uint64_t*)kalloc();
memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表
```

- 计算uapp实际大小和需要的页数
  - `_sramdisk`和`_eramdisk`是链接器脚本定义的符号，标记用户程序二进制在内核镜像中的其实和结束位置

```c
// 3. 拷贝 uapp 到私有内存并映射
uint64_t uapp_size = (uint64_t)_eramdisk - (uint64_t)_sramdisk;
uint64_t uapp_pages = (uapp_size + PGSIZE - 1) / PGSIZE;  // 向上取整
```

- 为每个进程拷贝一份独立的`uapp`
  - `uapp`里面有**全局变量**(`int counter = 0`)，如果所有进程映射到同一个物理地址，那么所有进程将会共享这个`counter`，进程之间数据会相互污染

```c
alloc_pages(uapp_pages)   → 给这个进程分配独占的物理内存
memcpy(...)               → 把 uapp 二进制完整复制进去
```

```text
进程1的私有内存         进程2的私有内存
┌─────────────────┐   ┌─────────────────┐
│ uapp 副本1       │   │ uapp 副本2       │
│ counter = 0      │   │ counter = 0      │ ← 互不影响！
│ main()           │   │ main()           │
└─────────────────┘   └─────────────────┘
```


- 把私有`uapp`映射到用户虚拟地址`USER_START`

```c
create_mapping(task[i]->pgd,
              USER_START,
              (uint64_t)uapp_mem - PA2VA_OFFSET,
              uapp_pages * PGSIZE,
              PTE_U | PTE_R | PTE_W | PTE_X | PTE_V);
```


- 创建用户栈(向下增长)
  - `USER_END`为用户栈的起始地址
  - 用户栈从`USER_END-PGSIZE`开始，向下增长
  - `sscratch = USER_END`可以保证`trap`时会自动交换`sp`和`sscratch`

## 2.3 修改`switch_to`

由于我们在进程的数据结构中增加了`sepc`,`sstatus`和`sscratch`三个新的寄存器，需要将这些变量在切换进程时保存在栈上，因此需要更新`__switch_to`的逻辑，同时需要增加切换页表的逻辑

- 保存/恢复新增的寄存器

```asm
# Save sepc, sstatus, sscratch
csrr t0, sepc
sd t0, 144(a0)
csrr t0, sstatus
sd t0, 152(a0)
csrr t0, sscratch
sd t0, 160(a0)
 # Restore sepc, sstatus, sscratch
ld t0, 144(a1)
csrw sepc, t0
ld t0, 152(a1)
csrw sstatus, t0
ld t0, 160(a1)
csrw sscratch, t0
```

- 切换页表逻辑
  - 读取页表基址：从`next->thread.pgd`中读取页表虚拟地址
  - 虚拟地址转换为物理地址：`PA = VA - PA2VA_OFFSET` 
  - 计算PPN(Physical Page Number)：`PPN = PA >> 12`
  - 构造`satp`寄存器值：`satp = (MODE<<60) | PPN`，其中`MODE`为`SATP_SV39`三级页表模式
  - 写入`satp`并刷新`TLB`

## 2.4 更新中断处理逻辑

> 由于用户态运行在`U-mode`下，使用的运行栈也是用户栈，因此当触发异常时，我们首先要对栈进行切换(**从用户态切换到内核态**)。同理，当我们完成了异常处理，要从`S-mode`返回至`U-mode`，也需要进行栈切换

### 2.4.1 修改__dummy

```asm
__dummy:
    # __dummy 用于第一次调度到用户态进程时的入口
    # 此时 sepc, sstatus, sscratch 已在 task_init() 中设置并通过 __switch_to 恢复
    # sepc = USER_START (用户程序入口地址)
    # sstatus 已配置 SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问用户页)
    # sscratch = USER_END (用户态栈指针)
    # sp = 内核态栈指针

    # 交换 sp 和 sscratch，切换到用户态栈
    # 执行前：sp = 内核态栈, sscratch = 用户态栈
    # 执行后：sp = 用户态栈, sscratch = 内核态栈
    csrrw sp, sscratch, sp

    # 通过 sret 返回到用户态
    # sret 会自动：
    # 1. 将 PC 设置为 sepc 的值 (USER_START)
    # 2. 将特权级设置为 sstatus.SPP 指示的模式 (U-Mode)
    # 3. 将 sstatus.SIE 设置为 sstatus.SPIE 的值
    sret
```

- 之前我们`__dummy`需要设置sepc为`dummy()`函数地址，这时要执行的是内核线程
- 而在本次实验中，`sepc`已经在`task_int`函数中被设置为`USER_START`也就是用户程序入口，`_switch_to`会保存和恢复`sepc`，因此`__dummy`中不需要设置`sepc`

### 2.4.2 修改_traps

  进入 trap 时的栈切换

```asm
_traps:
    # 检查 sscratch 是否为 0 来判断是否需要栈切换
    # 如果 sscratch != 0，说明是用户态进程，需要切换到内核栈
    # 如果 sscratch == 0，说明是内核线程，不需要切换
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
    beqz sp, _traps_from_kernel  # 如果交换后 sp 为 0，说明原来 sscratch 为 0（内核线程）

    # 从用户态进入（sp 现在是内核栈，sscratch 是用户栈）
    j _traps_save_context

_traps_from_kernel:
    # 从内核态进入（sscratch 为 0），需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp（此时 sscratch 仍为 0）
```


- 使用 csrrw sp, sscratch, sp 交换 sp 和 sscratch
  - 通过 beqz 判断是否是内核线程(sscratch == 0)
  - 如果是用户态进程(sscratch != 0),交换后 sp
  指向内核栈,sscratch 指向用户栈
  - 如果是内核线程(sscratch == 0),再次交换恢复 sp

  返回前的栈切换 :

```asm
# 返回前检查是否需要切换回用户栈
    # 如果 sscratch != 0，说明需要切换回用户栈
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
    bnez sp, _traps_restore_done  # 如果交换后 sp != 0，说明已切换回用户栈

    # 如果 sp == 0，说明是内核线程，需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp

_traps_restore_done:
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    sret
```


  - 恢复栈指针后,再次使用 csrrw sp, sscratch, sp 交换
  - 通过 bnez 判断是否需要切换回用户栈
  - 如果是用户态进程,交换后 sp 指向用户栈,sscratch 指向内核栈
  - 如果是内核线程,再次交换恢复 sp


## 2.4.3 修改`trap_handler`

在`_traps`中我们将寄存器的内容连续保存在内核栈上，因此我们可以将这一段看做一个叫做`pt_regs`的结构体。我们可以从这个结构体中取到相应的寄存器的值。这个结构体中的值也可以按需添加，同时需要在`_traps`中存入对应的寄存器的值以供使用。

栈上寄存器布局：

```c
    High Addr ───►  ┌─────────────┐
                    │   sstatus   │  ← sp + 248 (padding后)
                    │             │
                    │     sepc    │  ← sp + 240
                    │             │
                    │     x31     │  ← sp + 232
                    │             │
                    │      .      │
                    │      .      │
                    │      .      │
                    │             │
                    │     x1      │  ← sp + 0
                    │             │
 sp (pt_regs)  ──►  ├─────────────┤
                    │             │
                    │             │
                    │             │
    Low  Addr ───►  └─────────────┘
```

**定义 pt_regs 结构体**

在 `proc.h` 中添加 `pt_regs` 结构体定义：

```c
/* 保存在栈上的寄存器上下文
 * 这个结构体的布局必须与 entry.S 中 _traps 保存寄存器的顺序一致
 * entry.S 保存顺序：x1, x3-x31, sepc (没有保存 x0 和 x2)
 */
struct pt_regs {
    uint64_t x1;   // ra (offset 0)
    uint64_t x3;   // gp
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
    uint64_t x17;  // a7 - 系统调用号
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
    uint64_t x31;  // t6
    uint64_t padding; // 对齐填充
    uint64_t sepc; // 异常发生时的 PC (offset 248)
};
```

**修改 entry.S 传递 pt_regs 参数**

在 `entry.S` 中的 `trap_handler` 调用处，需要添加第三个参数 `sp`（指向 `pt_regs` 结构体）：

```asm
# 将scause/sepc/pt_regs传入trap_handler
mv a0, t0      # scause
mv a1, t1      # sepc
mv a2, sp      # pt_regs 指针
call trap_handler
```

**修改 trap_handler 函数签名**

修改 `trap.c` 中的 `trap_handler` 函数，添加 `pt_regs *regs` 参数：

```c
void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    uint64_t cause = scause & 0xfffUL;

    if(is_interrupt){
        if (cause == 5) {
            // 时钟中断
            clock_set_next_event();
            do_timer();
        } else {
            printk("[trap] unhandled interrupt: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    } else {
        // 处理异常
        if (cause == 8) {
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
```

- **pt_regs 结构体**：必须与 entry.S 中保存寄存器的顺序完全一致
- **传递 sp 指针**：将栈指针作为第三个参数传递给 `trap_handler`，这样可以访问所有保存的寄存器
- **系统调用处理**：
   - 检测到 `cause == 8` 表示是从 U-mode 的 ecall 指令（系统调用）
   - 调用 `syscall(regs)` 处理具体的系统调用
   - **重要**：必须将 `sepc + 4`，否则 `sret` 返回后会再次执行 `ecall` 指令，导致死循环

## 2.5 添加系统调用

- **64 号系统调用**：`sys_write(unsigned int fd, const char* buf, size_t count)`
  - 功能：将用户态传递的字符串打印到屏幕上
  - 参数：
    - `fd`：文件描述符，标准输出为 1
    - `buf`：用户需要打印的字符串起始地址
    - `count`：字符串长度
  - 返回值：打印的字符数

- **172 号系统调用**：`sys_getpid()`
  - 功能：从 `current` 中获取当前进程的 pid
  - 返回值：当前进程的 pid

### 2.5.1 创建 syscall.h

在 `arch/riscv/include/` 目录下创建 `syscall.h` 头文件：

```c
#ifndef __SYSCALL_H__
#define __SYSCALL_H__

#include "stdint.h"
#include "proc.h"

// 系统调用号定义
#define SYS_WRITE 64
#define SYS_GETPID 172

// 系统调用处理函数
void syscall(struct pt_regs *regs);

#endif
```

### 2.5.2 创建 syscall.c

在 `arch/riscv/kernel/` 目录下创建 `syscall.c` 实现文件：

```c
#include "syscall.h"
#include "printk.h"
#include "proc.h"

extern struct task_struct *current;

/**
 * sys_write - 64 号系统调用
 * @fd: 文件描述符，1 表示标准输出
 * @buf: 用户空间字符串地址
 * @count: 字符串长度
 *
 * 将用户态传递的字符串打印到屏幕
 * 返回：打印的字符数，失败返回 -1
 */
uint64_t sys_write(unsigned int fd, const char* buf, size_t count) {
    if (fd == 1) { // stdout
        for (size_t i = 0; i < count; i++) {
            printk("%c", buf[i]);
        }
        return count;
    }
    return -1;
}

/**
 * sys_getpid - 172 号系统调用
 *
 * 获取当前进程的 pid
 * 返回：当前进程的 pid
 */
uint64_t sys_getpid() {
    return current->pid;
}

/**
 * syscall - 系统调用分发函数
 * @regs: 保存的寄存器上下文
 *
 * 根据系统调用号（a7 寄存器）分发到具体的系统调用处理函数
 * 系统调用参数通过 a0-a6 传递，返回值放入 a0
 */
void syscall(struct pt_regs *regs) {
    uint64_t syscall_num = regs->x17; // a7 存放系统调用号
    uint64_t ret;

    switch (syscall_num) {
        case SYS_WRITE:
            // a0 = fd, a1 = buf, a2 = count
            ret = sys_write(regs->x10, (const char*)regs->x11, regs->x12);
            break;
        case SYS_GETPID:
            ret = sys_getpid();
            break;
        default:
            printk("[syscall] unknown syscall number: %ld\n", syscall_num);
            ret = -1;
            break;
    }

    // 将返回值放入 a0 寄存器
    regs->x10 = ret;
}
```

### 2.5.3 系统调用流程总结

完整的系统调用流程如下：

1. **用户态程序调用 ecall 指令**：
   - 系统调用号存放在 `a7` 寄存器（x17）
   - 参数依次存放在 `a0-a6` 寄存器（x10-x16）

2. **CPU 陷入内核态**：
   - `ecall` 触发 Environment Call from U-mode 异常（cause = 8）
   - PC 跳转到 `_traps` 入口
   - 特权级从 U-Mode 切换到 S-Mode

3. **_traps 保存上下文并切换栈**：
   - 通过 `csrrw sp, sscratch, sp` 从用户栈切换到内核栈
   - 保存所有寄存器到内核栈上（pt_regs 结构体）

4. **trap_handler 识别系统调用**：
   - 检查 `cause == 8`，确认是系统调用
   - 调用 `syscall(regs)` 进行处理

5. **syscall 分发并执行**：
   - 根据 `regs->x17`（a7）中的系统调用号分发
   - 从 `regs->x10-x16` 中取出参数
   - 执行对应的系统调用函数（如 `sys_write` 或 `sys_getpid`）
   - 将返回值写入 `regs->x10`（a0）

6. **sepc + 4 跳过 ecall 指令**：
   - 在 `trap_handler` 中执行 `regs->sepc += 4`
   - 确保返回后不会重复执行 `ecall`

7. **_traps 恢复上下文并返回**：
   - 从内核栈恢复所有寄存器
   - 通过 `csrrw sp, sscratch, sp` 切换回用户栈
   - 执行 `sret` 返回用户态

8. **用户程序继续执行**：
   - 从 `a0` 寄存器中获取系统调用返回值

## 2.6 调整时钟中断

为了让用户态程序能够立即运行，需要做以下两个修改：

### 2.6.1 修改 head.S

将 `head.S` 中设置 `sstatus.SIE` 的逻辑注释掉，确保 schedule 过程不受中断影响：

```asm
# 开启S态下的中断响应
# 注释掉 sstatus.SIE 设置，确保 schedule 过程不受中断影响
# 根据 RISC-V Privileged Spec，CPU 在用户态运行时会自动接收 S 态时钟中断
# li t0, 1<<1
# csrs sstatus, t0 # 按位或，只修改sstatus[SIE]

call task_init
j start_kernel
```

根据 [RISC-V Privileged Spec](https://github.com/riscv/riscv-isa-manual/releases/download/20240411/priv-isa-asciidoc.pdf) 第 3.1.6.1 节：

> When a hart is executing in privilege mode *x*, interrupts are globally enabled when *x*IE=1 and globally disabled when *x*IE=0. ... Interrupts for higher-privilege modes, *y*>*x*, are always globally enabled regardless of the setting of the global *y*IE bit for the higher-privilege mode.

这意味着：
- 保持 `sstatus.SIE = 0` 可以在 S 态禁用中断，防止调度过程被时钟中断打断
- 当 CPU 在用户态（U-Mode）运行时，无论 `sstatus.SIE` 如何设置，都会始终接收到 S 态的时钟中断
- 因此不需要显式设置 `sstatus.SIE`，用户态进程仍然可以正常接收时钟中断

### 2.6.2 修改 start_kernel

在 `start_kernel()` 函数中，在 `test()` 之前调用 `schedule()`，使 OS boot 完成后立即调度 uapp 运行：

```c
#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
    // printk("2024");
    // printk(" ZJU Operating System\n");

    // OS boot 完成后立即调度 uapp 运行
    schedule();

    test();
    return 0;
}
```

- 之前OS boot 后需要等待一个时间片才会进行调度
- 现在OS boot 完成后立即调用 `schedule()`，直接切换到优先级最高的用户态进程
- 这样可以让用户态程序更快地开始执行，而不需要等待时钟中断触发

## 2.7 测试纯二进制文件

![alt text](image-1.png)

> 由于第一次时钟中断间隔和后续时钟中断间隔两个参数的调整问题，并没有达到输出的结果与样例完全相同的效果

## 2.8 添加ELF解析与加载

### 2.8.1 ELF格式

ELF文件包含了将程序加载到内存所需要的信息，当我们通过`readelf`来查看一个ELF可执行文件的时候，我们可以读到被包含在ELF Header中的信息

```bash
$ riscv64-linux-gnu-readelf -a -W user/uapp
ELF Header:
  Magic:   7f 45 4c 46 02 01 01 00 00 00 00 00 00 00 00 00 
  Class:                             ELF64
  Data:                              2's complement, little endian
  Version:                           1 (current)
  OS/ABI:                            UNIX - System V
  ABI Version:                       0
  Type:                              EXEC (Executable file)
  Machine:                           RISC-V
  Version:                           0x1
  Entry point address:               0x100e8
  Start of program headers:          64 (bytes into file)
  Start of section headers:          6472 (bytes into file)
  Flags:                             0x0
  Size of this header:               64 (bytes)
  Size of program headers:           56 (bytes)
  Number of program headers:         3
  Size of section headers:           64 (bytes)
  Number of section headers:         10
  Section header string table index: 9

Section Headers:
  [Nr] Name              Type            Address          Off    Size   ES Flg Lk Inf Al
  [ 0]                   NULL            0000000000000000 000000 000000 00      0   0  0
  [ 1] .text             PROGBITS        00000000000100e8 0000e8 001090 00  AX  0   0  4
  [ 2] .rodata           PROGBITS        0000000000011178 001178 000081 00   A  0   0  8
  [ 3] .eh_frame         PROGBITS        0000000000011200 001200 000178 00   A  0   0  8
  [ 4] .bss              NOBITS          0000000000012000 001378 0003f0 00  WA  0   0  8
  [ 5] .comment          PROGBITS        0000000000000000 001378 00002b 01  MS  0   0  1
  [ 6] .riscv.attributes RISCV_ATTRIBUTES 0000000000000000 0013a3 000042 00      0   0  1
  [ 7] .symtab           SYMTAB          0000000000000000 0013e8 0003f0 18      8  25  8
  [ 8] .strtab           STRTAB          0000000000000000 0017d8 00011d 00      0   0  1
  [ 9] .shstrtab         STRTAB          0000000000000000 0018f5 000053 00      0   0  1
Key to Flags:
  W (write), A (alloc), X (execute), M (merge), S (strings), I (info),
  L (link order), O (extra OS processing required), G (group), T (TLS),
  C (compressed), x (unknown), o (OS specific), E (exclude),
  D (mbind), p (processor specific)

There are no section groups in this file.

Program Headers:
  Type           Offset   VirtAddr           PhysAddr           FileSiz  MemSiz   Flg Align
  RISCV_ATTRIBUT 0x0013a3 0x0000000000000000 0x0000000000000000 0x000042 0x000000 R   0x1
  LOAD           0x0000e8 0x00000000000100e8 0x00000000000100e8 0x001290 0x002308 RWE 0x8
  GNU_STACK      0x000000 0x0000000000000000 0x0000000000000000 0x000000 0x000000 RW  0x10

 Section to Segment mapping:
  Segment Sections...
   00     .riscv.attributes 
   01     .text .rodata .eh_frame .bss 
   02     

There is no dynamic section in this file.

There are no relocations in this file.

The decoding of unwind sections for machine type RISC-V is not currently supported.

Symbol table '.symtab' contains 42 entries:
   Num:    Value          Size Type    Bind   Vis      Ndx Name
     0: 0000000000000000     0 NOTYPE  LOCAL  DEFAULT  UND 
     1: 00000000000100e8     0 SECTION LOCAL  DEFAULT    1 .text
     2: 0000000000011178     0 SECTION LOCAL  DEFAULT    2 .rodata
     3: 0000000000011200     0 SECTION LOCAL  DEFAULT    3 .eh_frame
     4: 0000000000012000     0 SECTION LOCAL  DEFAULT    4 .bss
     5: 0000000000000000     0 SECTION LOCAL  DEFAULT    5 .comment
     6: 0000000000000000     0 SECTION LOCAL  DEFAULT    6 .riscv.attributes
     7: 0000000000000000     0 FILE    LOCAL  DEFAULT  ABS start.o
     8: 00000000000100e8     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
     9: 0000000000000000     0 FILE    LOCAL  DEFAULT  ABS getpid.c
    10: 00000000000100ec    52 FUNC    LOCAL  DEFAULT    1 getpid
    11: 00000000000100ec     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    12: 0000000000010120     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    13: 0000000000000000     0 FILE    LOCAL  DEFAULT  ABS printf.c
    14: 00000000000101ac     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    15: 0000000000010214     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    16: 0000000000010274     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    17: 00000000000104e4   136 FUNC    LOCAL  DEFAULT    1 puts_wo_nl
    18: 00000000000104e4     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    19: 000000000001056c   780 FUNC    LOCAL  DEFAULT    1 print_dec_int
    20: 000000000001056c     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    21: 0000000000010878     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    22: 00000000000111d0    17 OBJECT  LOCAL  DEFAULT    2 upperxdigits.1
    23: 00000000000111e8    17 OBJECT  LOCAL  DEFAULT    2 lowerxdigits.0
    24: 0000000000011078     0 NOTYPE  LOCAL  DEFAULT    1 $xrv64i2p1_m2p0_a2p1_f2p2_d2p2_zicsr2p0_zmmul1p0
    25: 0000000000011078   256 FUNC    GLOBAL DEFAULT    1 printf
    26: 0000000000012800     0 NOTYPE  GLOBAL DEFAULT  ABS __global_pointer$
    27: 0000000000010878  2048 FUNC    GLOBAL DEFAULT    1 vprintfmt
    28: 0000000000012000     0 NOTYPE  GLOBAL DEFAULT    3 __SDATA_BEGIN__
    29: 0000000000010214    96 FUNC    GLOBAL DEFAULT    1 isspace
    30: 0000000000010274   624 FUNC    GLOBAL DEFAULT    1 strtol
    31: 0000000000012004     4 OBJECT  GLOBAL DEFAULT    4 tail
    32: 00000000000100e8     0 NOTYPE  GLOBAL DEFAULT    1 _start
    33: 0000000000012008  1000 OBJECT  GLOBAL DEFAULT    4 buffer
    34: 00000000000123f0     0 NOTYPE  GLOBAL DEFAULT    4 __BSS_END__
    35: 0000000000012000     4 OBJECT  GLOBAL DEFAULT    4 counter
    36: 0000000000012000     0 NOTYPE  GLOBAL DEFAULT    4 __bss_start
    37: 0000000000010120   140 FUNC    GLOBAL DEFAULT    1 main
    38: 00000000000101ac   104 FUNC    GLOBAL DEFAULT    1 putc
    39: 0000000000012000     0 NOTYPE  GLOBAL DEFAULT    3 __DATA_BEGIN__
    40: 0000000000012000     0 NOTYPE  GLOBAL DEFAULT    3 _edata
    41: 00000000000123f0     0 NOTYPE  GLOBAL DEFAULT    4 _end
```

**关键结构**

- ELF header
   - `e_ident`: Magic number，用于识别 ELF 文件（固定为 `7f 45 4c 46...`）
   - `e_entry`: 程序入口地址（第一条指令的虚拟地址）
   - `e_phoff`: Program Header 数组的偏移量
   - `e_phnum`: Program Header 的数量
- Program Header
   - `p_type`: Segment 类型（我们关注 `PT_LOAD` 类型）
   - `p_offset`: Segment 在 ELF 文件中的偏移量
   - `p_vaddr`: Segment 应被加载到的虚拟地址
   - `p_filesz`: Segment 在文件中的大小
   - `p_memsz`: Segment 在内存中的大小（通常 ≥ `p_filesz`，因为包含 .bss 段）
   - `p_flags`: 权限标志（`PF_R`/`PF_W`/`PF_X`）

### 2.8.2 ELF文件解析

修改`uapp.S`的payload换成我们的ELF文件

![alt text](image-2.png)

这时候从`_sramddisk`开始的数据就变成了名为`uapp`的ELF文件，保证了我们需要执行的第一条指令位`ELF Header`开始

### 2.8.3 实现load_program函数

- `_sramddisk`中存放着用户态程序`uapp`的二进制内容
- 现在我们需要将ELF文件加载到内存中，并执行其中的第一条指令

```c
#include "elf.h"

void load_program(struct task_struct* task) {

  Elf64_hdr *elf = (Elf64_hdr *)_sramddisk;

 // 1. 验证 ELF magic number
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
        ehdr->e_ident[EI_MAG3] != ELFMAG3) {
        printk("[load_program] Invalid ELF file!\n");
        return;
    }
  
  // 2. 获取 Program Header 数组
    Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);

  // 3. 遍历所有 Program Headers
    for (int i = 0; i < ehdr->e_phnum; ++i) {
        Elf64_Phdr *phdr = &phdrs[i];

        // 只加载 PT_LOAD 类型的 segment
        if (phdr->p_type == PT_LOAD) {
            // 计算页对齐的虚拟地址范围
            uint64_t va_start = phdr->p_vaddr;
            uint64_t va_end = phdr->p_vaddr + phdr->p_memsz;
            uint64_t va_start_aligned = PGROUNDDOWN(va_start);// 页对齐,用于计算页数目(向上取整)，相当于获取了base address
            uint64_t va_end_aligned = PGROUNDUP(va_end);//页对齐，用于计算页数目(向上取整)
            uint64_t segment_pages = (va_end_aligned - va_start_aligned) / PGSIZE;

            // 分配物理页并清零
            void *segment_mem = alloc_pages(segment_pages);
            memset(segment_mem, 0, segment_pages * PGSIZE);

            // 计算在页内的偏移
            uint64_t offset_in_page = va_start - va_start_aligned;

            // 从 ELF 文件拷贝数据（只拷贝 p_filesz 字节，.bss 段已被清零）
            memcpy((char*)segment_mem + offset_in_page,
                   _sramdisk + phdr->p_offset,
                   phdr->p_filesz);

            // 设置权限标志
            uint64_t perm = PTE_V | PTE_U;
            if (phdr->p_flags & PF_R) perm |= PTE_R;
            if (phdr->p_flags & PF_W) perm |= PTE_W;
            if (phdr->p_flags & PF_X) perm |= PTE_X;

            // 建立虚拟地址到物理地址的映射
            create_mapping(task->pgd,
                          va_start_aligned,
                          (uint64_t)segment_mem - PA2VA_OFFSET,
                          segment_pages * PGSIZE,
                          perm);
        }
    }

    // 4. 设置程序入口点
    task->thread.sepc = ehdr->e_entry;
}
```

### 2.8.4 修改 task_init

由于我们将`sepc`寄存器的初始化放在了`load_program`函数中，所以在`task_init`中无需简单拷贝，只需要调用`load_program`函数

```c
// 2. 创建进程独立页表
task[i]->pgd = (uint64_t*)kalloc();
memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);

// 3. 加载 ELF 格式的用户程序
load_program(task[i]);

// 4. 分配并映射用户态栈
uint64_t *user_stack = (uint64_t*)alloc_page();
create_mapping(task[i]->pgd,
              USER_END - PGSIZE,
              (uint64_t)user_stack - PA2VA_OFFSET,
              PGSIZE,
              PTE_U | PTE_R | PTE_W | PTE_V);
```

加载过程：
1. 读取 ELF Header，获取 `e_entry` 和 Program Headers 位置
2. 遍历每个 `PT_LOAD` segment
3. 为每个 segment 分配物理页（按 `p_memsz` 对齐到页）
4. 拷贝数据（只拷贝 `p_filesz` 字节）
5. 建立虚拟地址映射（从 `p_vaddr` 对齐到的页边界开始）
6. 设置 `sepc` 为 `e_entry`

# 三、讨论和心得

在测试纯二进制文件我遇见了死循环输出`printk("[syscall] unknown syscall number: %d\n", syscall_num);`语句的问题，在进入gdb调试之后，我发现`a7`寄存器的值始终为0，所以导致系统调用失败。

在经过研究之后，我发现这是由`pt_regs`结构体定义与`entry.S`中保存寄存器的顺序不匹配造成的。

在`entry.S`中没有保存`x0`(始终为0)和`x2`(sp正在使用)，但是最初版本的`pt_regs`结构体中定义了`x0`和`x2`。

这会导致所有寄存器在保存值时偏移量都会发生错误，从而导致存储调用号的`a7`寄存器的值始终是错误的。

我对`pt_regs`结构体进行了重新定义

```c
struct pt_regs {
    uint64_t x1;   // ra (offset 0)
    uint64_t x3;   // gp (offset 8, 跳过了 x2)
    uint64_t x4;   // tp
    ...
    uint64_t x17;  // a7 - 系统调用号 (offset 120)
    ...
    uint64_t x31;  // t6 (offset 232)
    uint64_t padding; // padding (offset 240)
    uint64_t sepc; // sepc (offset 248)
};
```

更改之后程序可以正常输出跳转至用户态的提示信息。


# 四、思考题

## 1、我们在实验中使用的用户态线程和内核态线程的对应关系是怎样的？

**一对一**

在本次实验中，每个用户态进程都对应一个专属的内核态线程，每个用户进程都拥有独立的`task_struct`结构体、独立的内核态栈(`thread.sp`指向内核栈)、每个进程拥有独立的页表`task->pgd`

```c
for(int i = 1; i < NR_TASKS; i++){
    task[i] = (struct task_struct*)kalloc();  // 为每个用户进程分配独立的内核态资源
    task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;  // 独立的内核态栈
    task[i]->thread.sscratch = USER_END;               // 独立的用户态栈
    task[i]->pgd = (uint64_t*)kalloc();                // 独立的页表
}
```

- 每次切换进程时，会切换内核态栈、用户态栈和页表，实现完整的进程隔离

## 2、系统调用返回为什么不能直接修改寄存器？

因为系统调用处理函数运行在C语言环境中，无法直接访问用户态进程的寄存器。

当用户态执行`ecall`陷入内核时，`_traps`会将所有寄存器保存到内核态栈上，形成`gt_regs`结构体

系统调用处理函数`syscall()`是C函数，运行在内核态。此时用户态的寄存器值已经保存到栈上，真正的硬件寄存器被内核态使用，C函数无法直接访问硬件寄存器

## 3、针对系统调用，为什么要手动将 sepc + 4？

因为`ecall`指令不会自动更新`sepc`，如果不手动`+4`跳过`ecall`，`sret`返回后会重复执行`ecall`指令，导致无限循环调用`syscall`

> `riscv`指令长度为4字节

## 4、为什么 Phdr 中，`p_filesz` 和 `p_memsz` 是不一样大的，它们分别表示什么？

- `p_filesz`表示`segment`在ELF文件中的实际大小
- `p_memsz`表示`segment`在物理内存中的实际大小
- 两者不同是因为`.bss`段(未初始化的全局变量)在文件中不占空间，但是在内存中需要分配空间并清零

## 5、为什么多个进程的栈虚拟地址可以是相同的？用户有没有常规的方法知道自己栈所在的物理地址?

### (1) 为什么多个进程的虚拟地址可以是相同的

因为每个进程都拥有独立的页表，相同的虚拟地址在内存中对应不同的基地址，在重定位时会被映射到不同的物理地址

### (2) 用户有没有常规的方法知道自己栈所在的物理地址

没有常规方法，因为用户态程序无法直接获取物理地址，这是操作系统设计的安全机制，放置用户程序直接访问物理内存，破坏其他进程的数据或内核数据