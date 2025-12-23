    .extern trap_handler
    .section .text.entry
    .align 2
    .global _traps 
    .extern dummy
    .globl __switch_to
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

_traps_save_context:
    # 为保存寄存器预留栈空间
    addi sp, sp, -256
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
    sd x3, 8(sp)
    sd x4, 16(sp)
    sd x5, 24(sp)
    sd x6, 32(sp)
    sd x7, 40(sp)
    sd x8, 48(sp)
    sd x9, 56(sp)
    sd x10, 64(sp)
    sd x11, 72(sp)
    sd x12, 80(sp)
    sd x13, 88(sp)
    sd x14, 96(sp)
    sd x15, 104(sp)
    sd x16, 112(sp)
    sd x17, 120(sp)
    sd x18, 128(sp)
    sd x19, 136(sp)
    sd x20, 144(sp)
    sd x21, 152(sp)
    sd x22, 160(sp)
    sd x23, 168(sp)
    sd x24, 176(sp)
    sd x25, 184(sp)
    sd x26, 192(sp)
    sd x27, 200(sp)
    sd x28, 208(sp)
    sd x29, 216(sp)
    sd x30, 224(sp)
    sd x31, 232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)

    
    # 将scause/sepc的之存入a0/a1(用于传递参数)中
    # 跳转至trap_handler
    

    
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0 # scause
    mv a1, t1 # sepc
    mv a2, sp # pt_regs指针
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
    .globl __ret_from_fork
__ret_from_fork:

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
    csrw sepc, t1

    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
    ld x30, 224(sp)
    ld x29, 216(sp)
    ld x28, 208(sp)
    ld x27, 200(sp)
    ld x26, 192(sp)
    ld x25, 184(sp)
    ld x24, 176(sp)
    ld x23, 168(sp)
    ld x22, 160(sp)
    ld x21, 152(sp)
    ld x20, 144(sp)
    ld x19, 136(sp)
    ld x18, 128(sp)
    ld x17, 120(sp)
    ld x16, 112(sp)
    ld x15, 104(sp)
    ld x14, 96(sp)
    ld x13, 88(sp)
    ld x12, 80(sp)
    ld x11, 72(sp)
    ld x10, 64(sp)
    ld x9, 56(sp)
    ld x8, 48(sp)
    ld x7, 40(sp)
    ld x6, 32(sp)
    ld x5, 24(sp)
    ld x4, 16(sp)
    ld x3, 8(sp)
    ld x1, 0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256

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

    .global __dummy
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

# __switch_to:

#     # a0 = prev
#     # a1 = next 

#     sd ra, 0(a0) # 保存ra到prev->thread.ra
#     sd sp, 8(a0) # 保存sp到prev->thread.sp

#     # 保存s0~s11寄存器

#     sd s0, 16(a0)
#     sd s1, 24(a0)
#     sd s2, 32(a0)
#    sd s3, 40(a0)
#    sd s4, 48(a0)
#    sd s5, 56(a0)
#    sd s6, 64(a0)
#    sd s7, 72(a0)
#    sd s8, 80(a0)
#    sd s9, 88(a0)
#    sd s10, 96(a0)
#    sd s11, 104(a0)

#    ld ra, 0(a1) # 恢复next线程的返回地址
#    ld sp, 8(a1) # 恢复next线程的栈指针

#    # 恢复s0~s11寄存器

#    ld s0, 16(a1)
#    ld s1, 24(a1)
#    ld s2, 32(a1)
#    ld s3, 40(a1)
#    ld s4, 48(a1)
#    ld s5, 56(a1)
#    ld s6, 64(a1)
#    ld s7, 72(a1)
#    ld s8, 80(a1)
#    ld s9, 88(a1)
#    ld s10, 96(a1)
#    ld s11, 104(a1)

#    ret # 跳转到ra指向的地址

__switch_to:
    # save state to prev process
    # a0 = prev task_struct pointer
    # a1 = next task_struct pointer

    # Save callee-saved registers and other context
    sd ra, 32(a0)
    sd sp, 40(a0)
    sd s0, 48(a0)
    sd s1, 56(a0)
    sd s2, 64(a0)
    sd s3, 72(a0)
    sd s4, 80(a0)
    sd s5, 88(a0)
    sd s6, 96(a0)
    sd s7, 104(a0)
    sd s8, 112(a0)
    sd s9, 120(a0)
    sd s10, 128(a0)
    sd s11, 136(a0)

    # Save sepc, sstatus, sscratch
    csrr t0, sepc
    sd t0, 144(a0)
    csrr t0, sstatus
    sd t0, 152(a0)
    csrr t0, sscratch
    sd t0, 160(a0)

    # restore state from next process
    ld ra, 32(a1)
    ld sp, 40(a1)
    ld s0, 48(a1)
    ld s1, 56(a1)
    ld s2, 64(a1)
    ld s3, 72(a1)
    ld s4, 80(a1)
    ld s5, 88(a1)
    ld s6, 96(a1)
    ld s7, 104(a1)
    ld s8, 112(a1)
    ld s9, 120(a1)
    ld s10, 128(a1)
    ld s11, 136(a1)

    # Restore sepc, sstatus, sscratch
    ld t0, 144(a1)
    csrw sepc, t0
    ld t0, 152(a1)
    csrw sstatus, t0
    ld t0, 160(a1)
    csrw sscratch, t0

    # Switch page table
    # Load next->pgd (virtual address of page table)
    ld t0, 168(a1)

    # Convert virtual address to physical address
    # PA = VA - PA2VA_OFFSET
    li t1, 0xffffffe000000000  # VM_START
    li t2, 0x80000000          # PHY_START
    sub t1, t1, t2             # t1 = PA2VA_OFFSET
    sub t0, t0, t1             # t0 = pgd physical address

    # Calculate PPN (Physical Page Number)
    srli t0, t0, 12            # t0 = PPN

    # Set MODE field (SV39 = 8)
    li t1, 8
    slli t1, t1, 60            # t1 = MODE << 60

    # Combine MODE and PPN
    or t0, t0, t1              # t0 = satp value

    # Write to satp register
    csrw satp, t0

    # Flush TLB and ICache
    sfence.vma zero, zero

    ret