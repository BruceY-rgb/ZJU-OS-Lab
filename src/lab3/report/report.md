# 一、实验目的和要求

## 1. 实验目的

- 学习物理内存的相关知识，实现物理地址到细腻地址的切换
- 了解RISC-V架构中SV39分页模式，实现虚拟地址到物理地址的映射，并对不同的段进行相应的权限设置

## 2. 实验要求

- 关注内核如何开启虚拟地址以及通过设置页表来实现地址映射和权限控制

# 二、实验步骤

## 1.准备工程

- 在`defs.h`中添加如下内容

```c
#define OPENSBI_SIZE (0x200000)

#define VM_START (0xffffffe000000000)
#define VM_END (0xffffffff00000000)
#define VM_SIZE (VM_END - VM_START)

#define PA2VA_OFFSET (VM_START - PHY_START)
```

- 从实验仓库中同步`vmlinux.lds`代码，并将其放在正确的路径

```text
.
└── arch
    └── riscv
        └── kernel
            └── vmlinux.lds
```

## 2. 关于PIE

> PIE（Position Independent Executable）是一种程序设计技术，它可以使程序在运行时，能够正确定位自身在程序中的位置，简称为位置无关可执行文件。

为了避免每一次在GOT表中取出的都是错误的地址必须手动给得到的地址减去`PA2VA-OFFSET`才能得到正确的物理地址的情况，我们在`Makefile`的`CF`中加一个`-fno-pie`就可以强制不编译出`PIE`的代码

```makefile
# 修改前
CF := -march=$(ISA) -mabi=$(ABI) -mcmodel=medany -fno-builtin -ffunction-sections -fdata-sections -nostartfiles -nostdlib -nostdinc -static -lgcc -Wl,--nmagic -Wl,--gc-sections -g

# 修改后
CF := -march=$(ISA) -mabi=$(ABI) -mcmodel=medany -fno-builtin -ffunction-sections -fdata-sections -nostartfiles -nostdlib -nostdinc -static -lgcc -Wl,--nmagic -Wl,--gc-sections -g -fno-pie
```

在这种情况下第一句的汇编代码会被编译成

```assembly
    la sp, boot_stack_top
    80200000:   00005117            auipc   sp,0x5
    80200004:   00010113            mv  sp,sp
```

## 3. 开启虚拟内存映射

在RISC-V中开启虚拟地址被分为了两部：`setup_vm`以及`setup_vm_final`

- 将`0x80000000`开始的1GB区域进行两次映射，其中一次是等值映射(PA==VA)，另一次是将其映射到`direct mapping area`(使得`PA+PV2VA_OFSET == VA`)，如下图所示：

```text
Physical Address
-------------------------------------------
                     | OpenSBI | Kernel |
-------------------------------------------
                     ↑
                0x80000000
                     ├───────────────────────────────────────────────────┐
                     |                                                   |
Virtual Address      ↓                                                   ↓
-----------------------------------------------------------------------------------------------
                     | OpenSBI | Kernel |                                | OpenSBI | Kernel |
-----------------------------------------------------------------------------------------------
                     ↑                                                   ↑
                0x80000000                                       0xffffffe000000000
```

- 完成上述应设置后，通过`relocate`函数，完成对`satp`设置以及跳转到对应的虚拟地址
- 至此我们已经完成了虚拟地址的开启，之后我们运行的代码页都将在虚拟地址上运行

**setup_vm`实现**

一些常用位的含义如下

- `V` = 有效位，当V=0时，访问对应的PTE会出现`PageFault`错误
- `R`:R=1该页可读
- `W`:W=1该页可写
- `X`:X=1该页可执行
- U，G，A，D，RSW 本次实验中设置为 0 即可

```c
//vm.c
#include "defs.h"

/* Sv39 PTE flags (位位置与 Privileged Spec 对应：低 10 位) */
#define PTE_V (1UL << 0)
#define PTE_R (1UL << 1)
#define PTE_W (1UL << 2)
#define PTE_X (1UL << 3)
#define PTE_U (1UL << 4)
#define PTE_G (1UL << 5)
#define PTE_A (1UL << 6)
#define PTE_D (1UL << 7)


/* early_pgtbl: 用于 setup_vm 进行 1GiB 的映射 */
uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));
extern  
void setup_vm() {
    /* 
     * 1. 由于是进行 1GiB 的映射，这里不需要使用多级页表 
     * 2. 将 va 的 64bit 作为如下划分： | high bit | 9 bit | 30 bit |
     *     high bit 可以忽略
     *     中间 9 bit 作为 early_pgtbl 的 index
     *     低 30 bit 作为页内偏移，这里注意到 30 = 9 + 9 + 12，即我们只使用根页表，根页表的每个 entry 都对应 1GiB 的区域
     * 3. Page Table Entry 的权限 V | R | W | X 位设置为 1
    **/
    uint64_t flags = PTE_V | PTE_R | PTE_W | PTE_X | PTE_A |PTE_D;

    for (int i = 0; i < 512; i++) {
        early_pgtbl[i] = 0;
    }

    uint64_t pa_base = 80000000UL; //物理基址

    // 等值映射 0x80000000 -> 0x800000000 (PA == va)
    
    uint64_t va = pa_base;
    uint64_t idx = (va >> 30)&0x1FFF;//root_index
    uint64_t ppn = (pa_base >> 12);
    early_pgtbl[idx] = (ppn<<10) | flags;

    //direct mapping at VM_START:VA = VM_START -> PA = PHY_START
    uint64_t va = VM_START;
    uint64_t idx = (va >> 30)&0x1FFF;
    uint64_t ppn = (pa_base >> 12);
    early_pgtbl[idx] = (ppn<<10) | flags;

}
```

- `early_gdtbl`wei 512entry的根页表(每项映射1GB)，每项若为叶子并带有R/W/X/V即实现超级页映射
- `setup_vm()`会把物理上`PHY_START`开始的1GiB作做两份映射
    - 等值映射：`0x80000000` -> `0x800000000`(PA == VA)
    - 直接映射：PA + PA2VA_OFFSET == VA，VA位于`VM_START`的直接映射区

**head.S实现**

```asm
relocate:
    // 1. ra = ra + PA2VA_OFFSET
    li t0, (PA2VA_OFFSET)
    add ra,ra, t0
    // 2. sp = sp + PA2VA_OFFSET(若在调用set_up vm前已经设置sp)
    add sp,sp, t0

    //确保心得映射对于取指操作是有效的
    sfence.vma zero, zero 

    // 3. set satup
    
    //satp = MODE(=8 for SV39)<<60 | PPN_of_root-page_table
    //root page table physical address = &early_pgtbl

    la t0, early_pgtbl 
    srli t0, t0, 12 //t0 = PPN(physical >> 12)

    //构建satp的值
    li t1, 8 //MODE=8(SV39分页方式)
    slli t1, t1, 60 //MODE << 60
    or t0, t0, t1 //t0 = satp value

    csrw satp, t0

    ret
```

- 把`ra`,`sp`(如果已经设置)加上`PA2VA_OFFSET`(使用`li`装入常数，再加)
- 设置`satp`并写入（SV39模式：mode = 8）
- `li/la`在汇编器会展开成若干条`aupic/addi`指令以加载常数/地址，能处理32/64位整数
- 在 early boot 环境这些展开出来的指令使用的都是当前地址计算，不依赖 GOT（因为我们已经在链接时关闭 PIE 或使用 -fno-pie），这正是你在说明中建议做的（Makefile 加 -fno-pie）。如果仍用 PIE，la 会引用 GOT，可能在虚拟映射切换前得到错误的值 — 这也是你说明中要关闭 PIE 的原因。


**将mm.c中的`mm_init`函数修改为**

```c
void mm_init(void) {
    kfreerange(_ekernel, (char *)VM_END);
    printk("...mm_init done!\n");
}
```

- 经过 setup_vm 设置了一级页表之后，整个 kernel 启动后应该可以直接运行在虚拟地址上了，不过在 task_init 中 kalloc 的时候可能会出现错误，因为 mm_init 中我们释放的内存是 _ekernel ~ PHY_END，在进入虚拟地址后 PHY_END 还是物理地址，会导致实际上没有内存被释放，kalloc 没有可用的空间。因此需要修改 arch/riscv/kernel/mm.c 的 mm_init 函数，将结束地址调整为虚拟地址，才能正常运行。

**setup_vm_final的实现**

该函数主要用于构建完整内核页表映射，并切换内核到高虚拟地址空间。该函数将内核的各个段，包括`text`,`rodata`,`data`,`bss`映射到对应虚拟地址，内核的几个段的作用如下：

| 段名                      | 含义                            | 典型访问权限               | 作用和内容举例                                                |
| ----------------------- | ----------------------------- | -------------------- | ------------------------------------------------------ |
| `.text`                 | 代码段（Text segment）             | **X + R** （可执行 + 只读） | 内核所有可执行机器指令（函数、初始化代码、汇编入口 `_start` 等）                  |
| `.rodata`               | 只读数据段（Read-only data segment） | **R**（只读）            | 常量字符串、`const` 全局变量、函数名字符串表、调试信息、跳转表等                   |
| `.data`                 | 已初始化的全局/静态数据段                 | **R + W**（可读写）       | 定义了初始值的全局变量，如 `int counter = 1;`                       |
| `.bss`                  | 未初始化的全局/静态数据段                 | **R + W**（可读写）       | 定义但未初始化的全局变量，如 `int counter;` 或 `static int buf[100];` |
| `.stack` 或 `.bss.stack` | 栈区                            | **R + W**（可读写）       | 内核启动时的栈，如 `boot_stack`                                 |
| `.init` / `.entry`      | 初始化代码段                        | **X + R**（可执行）       | 启动时执行、初始化页表、设置栈后可能会被丢弃的启动代码                            |


- `satp`，全称 Supervisor Address Translation and Protection，属于S模式(Supervisor Mode)的控制状态寄存器（CSR），用来告诉CPU从哪里开始查页表、页表是几级的、MMU是否开启以及是哪个地址空间。CPU每次进行地址转换都要查找`satp`

```mathematica
| 63        60 | 59                 44 | 43                         0 |
| Mode (4 bits) | ASID (16 bits)       | PPN (Physical Page Number)   |
```


```c
void setup_vm_final() {
    memset(swapper_pg_dir, 0x0, PGSIZE);

    mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
                   (uint64_t)_etext - (uint64_t)_stext,
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
                   (uint64_t)_erodata - (uint64_t)_srodata,
                   PTE_R | PTE_V);

    // kernel data + bss: W | R | V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_sdata,
                   (uint64_t)_sdata - PA2VA_OFFSET,
                   PHY_END - ((uint64_t)_sdata - PA2VA_OFFSET),
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
    asm volatile("csrw satp, %0" :: "r"(satp_val));
    // flush TLB
    asm volatile("sfence.vma zero, zero");
    return;
}
```

## 4. 编译及测试

```bash
make TEST_SCHED=1 run
```

![alt text](image.png)
![alt text](image-1.png)


# 三、讨论和心得

在实验过程中，我的代码在进行测试时发生了多次无法运行(看起来像是程序运行卡住的状况)，经过调试我发现了多个bug才将这个问题解决

### 1. mm.c

第一个错误位于`mm.c`文件，我在用以内存进行初始化的函数`mm_init`中没有将`PHY_END`调整为虚拟地址，导致在进入虚拟地址后`PHY_END`还是物理地址，会导致实际上没有内存被释放，`kalloc`没有可用的空间，始终不会有内存初始化成功的相关信息在终端被打印

### 2. vm.c

在`setupvm_final`函数中将数据段的虚拟起始地址`_sdata`转化为对物理地址时，我在向`creat_mapping`方法时错误地在计算段的大小时错误地表示成`PHY_END - ((uint64_t)_sdata - PA2VA_OFFSET)`，导致其映射大小出现错误

### 3. head.S

这是出现的最为严重的问题，在编写代码的过程中，我误将设置切换数据段的伪代码放在了`relocate`前，导致`relocate`的代码被放在了数据段中，编译器无法找到该`label`。这是在GDB调试设置断点时发现`relocate`是一个未定义的符号时推断出的

# 四、思考题

## 1. 验证 .text，.rodata 段的属性是否成功设置，给出截图

找到ELF文件`vmlinux`,并使用q`readelf -S vmlinux`查看段信息

![alt text](image-2.png)

## 2. 为什么我们在 setup_vm 中需要做等值映射？在 Linux 中，是不需要做等值映射的，请探索一下不在 setup_vm 中做等值映射的方法。你需要回答以下问题：

### 本次实验中如果不做等值映射，会出现什么问题，原因是什么；

实验现象：开启之后立即卡死，程序不会进入入口函数进行执行。

原因：CPU一旦开启分页，就会使用VA查找页表，如果当前正在执行的`_start`.`relocate`,`setupvm_final`这些地址没有映射到相同的物理内存，取指失败


### 简要分析 Linux v5.2.21 或之后的版本中的内核启动部分（直至 init/main.c 中 start_kernel 开始之前），特别是设置 satp 切换页表附近的逻辑；

- 早期汇编初始化：从 arch/riscv/kernel/head.S 开始执行
- MMU准备：通过`setup_vm`函数建立临时页表
- 地址空间切换：通过`relocate`函数从物理地址切换到虚拟地址
- 跳转到c语言代码：执行`start_kernel`函数

**sato切换页表附近逻辑**

> S模式下控制分页机制的关键控制寄存器，用于通知CPOU当前正在使用哪个页表(跟页表的物理地址+分页模式+地址空间号)

- 调整返回地址：将返回地址(ra寄存器中存储的值)从物理地址调整为虚拟地址(通过加上`PA2VA_OFFSET`)
- 设置`stvec`:更新中断向量基址寄存器为虚拟地址
- 构建satp寄存器值：

```asm
# 构建satp值：MODE(8<<60) | PPN(root_page_table)
li t0, 8          # SV39模式
slli t0, t0, 60   # 移到MODE位
la t1, swapper_pg_dir  # 获取根页表物理地址
srli t1, t1, 12   # 转换为PPN
or t0, t0, t1     # 组合satp值
```

- 执行TLB刷新：通过`sfence.vma zero, zero`指令刷新TLB，确保新的页表生效而且旧的地址被清楚
- 更新satp寄存器：将构建好的satp值写入satp寄存器，启用新的页表
- 跳转确认：执行相对跳转指令确保在虚拟地址空间中继续执行

### 回答 Linux 为什么可以不进行等值映射，它是如何在无等值映射的情况下让 pc 从物理地址跳到虚拟地址；

Linux的核心技巧是，使用一个临时`trampoline`（跳板）页表，让CPU在切换satp后自动跳到虚拟地址空间执行

我们假设该机制使用的页表为`trampoline_pg_dir`,该页表映射了两个区域

- 低地址：`Bootloader`所在区域，用于当前指令执行
- 高地址(`PAGE_OFFSET + phy_base`):内核虚拟地址空间

Linux在启用分页时，PC**立即跳转到虚拟地址的镜像区域**，在切换CPU时自动命中对应的虚拟地址，因此不需要等值映射；而原有的映射方式是只映射`VA`，因此在切换页表后需要进行等值映射才能正常执行，保证代码不会中断

### Linux v5.2.21 中的 trampoline_pg_dir 和 swapper_pg_dir 有什么区别，它们分别是在哪里通过 satp 设为所使用的页表的；

- `trampoline_pg_dir`:构建的是临时页表，属于过渡的页表，用于初始化分页机制和切换到内核虚拟地址空间，启动初期使用
- `swapper_pg_dir`:是Linux内核的真正的内核页表，用于映射内核虚拟地址空间到物理内存，长期使用
  
### 尝试修改你的 kernel，使得其可以像 Linux 一样不需要等值映射。

- `head.S`

```asm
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

    la t3, 1f
    add t3, t3, t0
    csrw stvec, t3

    # need a fence to ensure the new translations are in use
    sfence.vma zero, zero

    # set satp with early_pgtbl

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    la t1, early_pgtbl
    srli t1, t1, 12
    li t2, 8 # sv39 寄存器
    slli t2, t2, 60 # 移到模式位位置
    or t2, t2, t1 # 组合模式位和页表PPN

    # 写入satp寄存器
    csrw satp, t2 # write to satp register
    sfence.vma zero, zero
1:
    ret
```

- `relocate`的主要思路由原来的先进行等值映射保证整个进程不中断然后映射到对应的虚拟地址的方式，变为了现在的通过中断的方式在中断之后直接跳转到指定的虚拟地址而后继续执行

**vm.c**

将vm.c的代码直接删去等值映射的部分即可

> 对应的代码位于lab3_improve文件夹中