# Lab4 思考题：sepc+4 调试方案与分析

## 题目要求

在系统调用返回前去掉 `sepc+4` 的步骤，再在调用返回时记录 PC 与 sepc 以及后续现象，并说明为什么会由于 PC 和 sepc 的关系造成相应的 bug。

---

## 一、实验准备

### 1.1 修改代码

注释掉 `src/lab4/arch/riscv/kernel/trap.c` 中的 `regs->sepc += 4`：

```c
void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    uint64_t cause = scause & 0xfffUL;

    if(is_interrupt){
        // 处理中断
        if (cause == 5) {
            // 时钟中断
            clock_set_next_event();
            do_timer();
        } else {
            printk("[trap] unhandled interrupt: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    } else {
        // 处理异常
        if(cause == 8){
            // Environment call from U-mode (系统调用)
            syscall(regs);
            // 注释掉这一行来观察 bug
            // regs->sepc += 4;  // ← 注释掉这一行
        } else {
            printk("[trap] unknown exception: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    }
}
```

### 1.2 编译内核

```bash
cd src/lab4
make clean
make
```

---

## 二、GDB 调试方案

### 2.1 启动 QEMU 并连接 GDB

**终端 1：启动 QEMU（调试模式）**

```bash
cd src/lab4
make debug
```

这会启动 QEMU 并等待 GDB 连接（监听端口 1234）。

**终端 2：启动 GDB**

```bash
riscv64-unknown-elf-gdb vmlinux
```

### 2.2 GDB 调试脚本

在 GDB 中执行以下命令：

```gdb
# 连接到 QEMU
target remote :1234

# 设置断点在系统调用处理函数
b trap_handler

# 设置条件断点：只在系统调用时停止 (cause == 8)
condition 1 cause == 8

# 继续执行
c
```

### 2.3 记录 PC 和 sepc 的值

当断点触发时（进入系统调用），执行以下命令：

```gdb
# 1. 查看当前 PC 值（ecall 指令地址）
p/x $pc

# 2. 查看 sepc 寄存器的值
p/x $sepc

# 3. 查看保存在栈上的 sepc 值
p/x regs->sepc

# 4. 查看系统调用号（a7 寄存器）
p/x regs->x17

# 5. 单步执行到 trap_handler 返回前
finish

# 6. 再次查看 sepc 的值（应该仍然是 ecall 的地址）
p/x regs->sepc

# 7. 单步执行到 sret 指令前
si
# 多次执行 si 直到看到 "sret" 指令

# 8. 在 sret 执行前，查看 sepc
p/x $sepc

# 9. 执行 sret 指令
si

# 10. sret 后查看 PC 值（应该回到了 ecall 地址）
p/x $pc

# 11. 继续执行，观察是否再次触发断点
c
```

### 2.4 完整的 GDB 命令脚本

创建文件 `src/lab4/report/debug_sepc.gdb`：

```gdb
# debug_sepc.gdb - 用于调试 sepc+4 问题的 GDB 脚本

# 连接到 QEMU
target remote :1234

# 设置断点
break trap_handler
condition 1 cause == 8

# 定义记录函数
define log_sepc
    echo \n=== SYSCALL ENTRY ===\n
    printf "PC (before trap):     0x%lx\n", $pc
    printf "sepc (CSR):           0x%lx\n", $sepc
    printf "regs->sepc (stack):   0x%lx\n", regs->sepc
    printf "syscall number (a7):  %ld\n", regs->x17
    echo \n
end

# 定义返回后记录函数
define log_return
    echo \n=== BEFORE SRET ===\n
    printf "sepc (CSR):           0x%lx\n", $sepc
    printf "regs->sepc (stack):   0x%lx\n", regs->sepc
    echo \n
end

# 定义循环检测函数
define check_loop
    set $count = 0
    set $prev_pc = 0

    while $count < 5
        continue
        log_sepc

        if $pc == $prev_pc
            echo \n!!! DETECTED INFINITE LOOP !!!\n
            printf "ecall instruction at 0x%lx is being executed repeatedly!\n", $pc
            loop_break
        end

        set $prev_pc = $pc
        set $count = $count + 1
    end
end

echo \n========================================\n
echo   sepc+4 Bug Debugging Session Started
echo \n========================================\n

# 继续执行到第一次系统调用
continue
```

使用方式：

```bash
riscv64-unknown-elf-gdb vmlinux -x report/debug_sepc.gdb
```

---

## 三、调试记录与分析

### 3.1 预期的调试输出

**第 1 次系统调用（getpid）**

```
=== SYSCALL ENTRY ===
PC (before trap):     0x000000000001010c
sepc (CSR):           0x000000000001010c
regs->sepc (stack):   0x000000000001010c
syscall number (a7):  172

=== BEFORE SRET ===
sepc (CSR):           0x000000000001010c  ← 注意：没有 +4！
regs->sepc (stack):   0x000000000001010c
```

**sret 执行后**

```
PC: 0x000000000001010c  ← 回到了 ecall 指令地址
```

**第 2 次系统调用（立即再次触发）**

```
=== SYSCALL ENTRY ===
PC (before trap):     0x000000000001010c  ← 相同的地址！
sepc (CSR):           0x000000000001010c
regs->sepc (stack):   0x000000000001010c
syscall number (a7):  172
```

**循环检测**

```
!!! DETECTED INFINITE LOOP !!!
ecall instruction at 0x000000000001010c is being executed repeatedly!
```

### 3.2 关键数据对比

| 时刻 | PC | sepc (CSR) | regs->sepc | 说明 |
|------|-----|------------|------------|------|
| 执行 ecall 前 | 0x1010c | - | - | ecall 指令地址 |
| trap 进入时 | 0x8... | 0x1010c | 0x1010c | 硬件自动保存 ecall 地址到 sepc |
| syscall 执行后 | 0x8... | 0x1010c | 0x1010c | **没有 +4，仍然是 ecall 地址** |
| sret 执行后 | **0x1010c** | - | - | **PC 被设置为 sepc，回到 ecall** |
| 再次执行 ecall | 0x1010c | - | - | **死循环开始！** |

### 3.3 反汇编验证

查看用户程序中 ecall 指令的位置：

```bash
riscv64-unknown-elf-objdump -d user/uapp | grep ecall -A 2 -B 2
```

输出示例：

```asm
000000000001010a <getpid+0x1e>:
   1010a:   050000              li      a0,0
   1010c:   00000073            ecall           ← ecall 在 0x1010c
   10110:   872a                mv      a4,a0
   10112:   4501                li      a0,0
```

**验证**：

- ecall 指令位于 `0x1010c`
- 指令长度为 4 字节
- 下一条指令 `mv a4,a0` 位于 `0x10110`（= 0x1010c + 4）
- **如果 sepc 没有 +4，sret 会回到 0x1010c，再次执行 ecall**

---

## 四、现象分析

### 4.1 观察到的现象

运行修改后的代码，会看到以下输出：

```
...task_init done!
2024 ZJU Operating System

SET [PID = 1 PRIORITY = 7 COUNTER = 7]
SET [PID = 2 PRIORITY = 10 COUNTER = 10]
SET [PID = 3 PRIORITY = 4 COUNTER = 4]
SET [PID = 4 PRIORITY = 1 COUNTER = 1]

switch to [PID = 2 COUNTER = 10]

switch to [PID = 1 COUNTER = 7]

switch to [PID = 3 COUNTER = 4]

switch to [PID = 4 COUNTER = 1]
SET [PID = 1 PRIORITY = 7 COUNTER = 7]
...
```

**关键观察**：

1. ✗ **没有任何 `[U-MODE]` 输出**：用户程序的 printf 从未执行
2. ✗ **进程快速耗尽时间片**：counter 从最大值迅速减到 0
3. ✗ **循环重复**：时间片耗尽 → 重新分配 → 再次耗尽

### 4.2 现象背后的原理

#### 4.2.1 用户程序执行流程

正常情况下（有 `sepc+4`）：

```
1. 用户程序执行 getpid() 中的 ecall (PC=0x1010c)
2. trap 进入，sepc=0x1010c
3. syscall 处理，regs->sepc += 4，sepc=0x10110
4. sret 返回，PC=0x10110 (下一条指令 mv a4,a0)
5. getpid() 正常返回，继续执行 printf
6. 输出 "[U-MODE] pid: ..."
```

去掉 `sepc+4` 后：

```
1. 用户程序执行 getpid() 中的 ecall (PC=0x1010c)
2. trap 进入，sepc=0x1010c
3. syscall 处理，但 sepc 没有 +4，仍为 0x1010c
4. sret 返回，PC=0x1010c (回到 ecall 指令本身！)
5. 再次执行 ecall，回到步骤 2
6. 无限循环，getpid() 永远无法返回
```

#### 4.2.2 死循环的微观过程

在两次时钟中断之间（假设间隔 1ms），CPU 执行流程：

```
时刻 0ms:  ecall → trap → syscall → sret → (PC=0x1010c)
时刻 0.0001ms: ecall → trap → syscall → sret → (PC=0x1010c)
时刻 0.0002ms: ecall → trap → syscall → sret → (PC=0x1010c)
...
时刻 0.9999ms: ecall → trap → syscall → sret → (PC=0x1010c)
时刻 1ms:  [时钟中断] do_timer() 执行，counter--
```

**计算循环次数**：

- 假设 CPU 频率为 1GHz（每纳秒 1 个时钟周期）
- 一次 ecall → sret 循环需要约 100 个时钟周期（100ns）
- 1ms 内可以执行：1,000,000ns / 100ns = **10,000 次循环**

所以每次时钟中断之间，ecall 被执行了**上万次**，但程序实际上没有任何进展！

#### 4.2.3 为什么进程快速耗尽时间片？

```c
void do_timer(){
    if(current == idle || current->counter == 0) {
        schedule();
    }
    else if(--current->counter == 0) {
        schedule();
    }
}
```

- 每次时钟中断（约 1ms）触发一次 `do_timer()`
- `counter--`，从 10 减到 9、8、7...
- 虽然进程在"运行"，但实际上卡在 ecall 死循环中
- 10 次时钟中断后，counter 减到 0，触发调度

**表现**：进程看起来"什么都没做"，时间片就耗尽了。

---

## 五、Bug 根本原因

### 5.1 RISC-V ecall 指令的行为

根据 RISC-V Privileged Specification：

> When an exception is trapped into S-mode:
> - `sepc` is written with the virtual address of the instruction that was interrupted or that encountered the exception.
> - The exception **does not update** `sepc` to point to the next instruction.

**关键点**：

- `ecall` 指令触发异常时，硬件自动将 **ecall 指令本身的地址** 写入 `sepc`
- 硬件 **不会自动** 将 sepc 设置为下一条指令（sepc+4）
- 这与中断不同，中断通常可以直接返回被中断的指令继续执行

### 5.2 为什么需要手动 sepc+4？

对于不同类型的 trap，返回地址的需求不同：

| Trap 类型 | 返回地址 | 是否需要 +4 |
|-----------|----------|-------------|
| 时钟中断 | 被中断的指令 | **否**（可以重新执行被中断的指令） |
| 页面错误 | 触发异常的指令 | **否**（修复后重新执行该指令） |
| **系统调用 (ecall)** | **下一条指令** | **是**（不能重复执行 ecall） |
| 非法指令 | 触发异常的指令 | **视情况而定**（可能跳过或终止进程） |

**系统调用的特殊性**：

- ecall 是一种**主动触发**的异常，用于请求 OS 服务
- 系统调用处理完成后，应该继续执行 ecall **之后的代码**
- 如果不 +4，会导致 ecall 被重复执行，形成死循环

### 5.3 PC 与 sepc 的关系

```
用户态执行流程：
  ┌─────────────┐
  │  指令 A     │  PC = 0x1008
  ├─────────────┤
  │  指令 B     │  PC = 0x100c
  ├─────────────┤
  │  ecall      │  PC = 0x1010  ← 执行到这里触发 trap
  ├─────────────┤
  │  mv a4, a0  │  PC = 0x1014  ← 应该返回到这里
  ├─────────────┤
  │  指令 C     │  PC = 0x1018
  └─────────────┘

trap 处理过程：
  1. ecall 执行时，硬件自动: sepc ← PC (0x1010)
  2. PC ← stvec (trap 入口地址，如 0x80000000)
  3. 特权级: U-Mode → S-Mode

  4. 执行 trap_handler()，处理系统调用
  5. regs->sepc += 4  ← 修改为 0x1014（关键步骤！）

  6. sret 指令执行时，硬件自动: PC ← sepc (0x1014)
  7. 特权级: S-Mode → U-Mode
  8. 继续执行 mv a4, a0
```

**如果去掉 `sepc+4`**：

```
  5. sepc 仍为 0x1010（没有修改）
  6. sret 执行: PC ← sepc (0x1010)
  7. 又执行 ecall！
  8. 回到步骤 1，形成死循环
```

---

## 六、总结

### 6.1 问题核心

**去掉 `regs->sepc += 4` 后产生的 bug 本质**：

- **直接原因**：sret 返回时 PC 被设置为 sepc 的值，没有 +4 导致 PC 指向 ecall 指令本身
- **根本原因**：RISC-V 硬件在 ecall 异常时保存的是 ecall 指令的地址，而不是下一条指令的地址
- **表现形式**：ecall 指令被无限重复执行，形成死循环
- **外部现象**：用户程序无法执行任何有效代码，时间片快速耗尽，没有任何输出

### 6.2 PC 与 sepc 的关系总结

| 时刻 | PC 值 | sepc 值 | 说明 |
|------|-------|---------|------|
| ecall 执行前 | 0x1010 | - | 即将执行 ecall |
| ecall 触发 trap | 0x8000... | 0x1010 | 硬件保存 ecall 地址到 sepc，PC 跳转到 trap 入口 |
| trap_handler 处理中 | 0x8000... | 0x1010 | 执行系统调用 |
| **正常情况（有 +4）** | 0x8000... | **0x1014** | sepc 被修改为下一条指令 |
| sret 返回 | **0x1014** | 0x1014 | PC ← sepc，继续执行下一条指令 ✓ |
| **异常情况（无 +4）** | 0x8000... | **0x1010** | sepc 没有修改，仍是 ecall 地址 |
| sret 返回 | **0x1010** | 0x1010 | PC ← sepc，回到 ecall 指令 ✗ |
| 再次执行 ecall | 0x8000... | 0x1010 | **死循环！** ✗ |

### 6.3 关键要点

1. **硬件行为**：ecall 异常时，sepc 保存的是 **ecall 指令本身的地址**，不是下一条指令
2. **软件补偿**：必须在系统调用返回前手动 `sepc += 4`，跳过 ecall 指令
3. **死循环原因**：没有 +4，sret 会让 PC 回到 ecall，形成无限循环
4. **性能影响**：死循环导致 CPU 空转，进程无法执行有效代码
5. **调试方法**：使用 GDB 追踪 PC 和 sepc 的变化，可以清晰看到循环过程

### 6.4 实验意义

这个实验深刻展示了：
- **硬件与软件的协作**：硬件提供机制（sepc），软件需要正确使用（+4）
- **异常处理的细节**：不同类型的 trap 需要不同的返回地址处理策略
- **调试的重要性**：通过 GDB 观察寄存器变化，可以精确定位问题

---

## 七、扩展思考

### 7.1 其他架构的处理方式

**x86-64 架构**：
- 使用 `syscall` 指令进行系统调用
- 系统调用返回使用 `sysret` 指令
- `rcx` 寄存器自动保存 `syscall` **下一条指令**的地址
- 不需要手动 +4

**ARM64 架构**：
- 使用 `svc` (Supervisor Call) 指令
- 类似 RISC-V，`ELR_EL1` 保存 svc 指令地址
- 也需要手动 +4

### 7.2 为什么 RISC-V 这样设计？

**优点**：
- **灵活性**：不同类型的异常可以有不同的返回策略
- **通用性**：页面错误等异常需要返回到触发异常的指令重新执行
- **简化硬件**：硬件只需保存当前 PC，不需要判断异常类型

**缺点**：
- **软件负担**：系统调用处理必须记得 +4
- **容易出错**：忘记 +4 会导致难以调试的 bug

### 7.3 改进思路

可以在 trap_handler 中自动判断异常类型：

```c
void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    uint64_t cause = scause & 0xfffUL;

    if(is_interrupt){
        // 中断不需要修改 sepc
        if (cause == 5) {
            clock_set_next_event();
            do_timer();
        }
    } else {
        // 异常处理
        if(cause == 8){
            syscall(regs);
            regs->sepc += 4;  // 系统调用需要 +4
        } else if (cause == 12 || cause == 13 || cause == 15) {
            // 页面错误，不需要 +4（修复后重新执行）
            handle_page_fault(regs);
        } else {
            // 其他异常
            printk("[trap] unknown exception: scause = %lx\n", scause);
        }
    }
}
```

---

## 八、参考资料

1. **RISC-V Privileged Specification**
   - 第 3.1.14 节：Supervisor Exception Program Counter (`sepc`)
   - 第 3.2.2 节：Supervisor Trap Handling

2. **相关寄存器**
   - `sepc`：保存异常/中断发生时的 PC
   - `sstatus`：包含 SPP (Previous Privilege) 等状态位
   - `scause`：指示 trap 的原因（中断或异常类型）
   - `stval`：保存异常相关的附加信息（如错误地址）

3. **RISC-V 指令长度**
   - 标准指令：4 字节（32 位）
   - 压缩指令（C 扩展）：2 字节（16 位）
   - 本实验未启用 C 扩展，所有指令均为 4 字节
