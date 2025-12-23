
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
ffffffe000200000:	0000a117          	auipc	sp,0xa
ffffffe000200004:	00010113          	mv	sp,sp
    call setup_vm
ffffffe000200008:	5e8020ef          	jal	ffffffe0002025f0 <setup_vm>
    call relocate
ffffffe00020000c:	044000ef          	jal	ffffffe000200050 <relocate>
    call mm_init
ffffffe000200010:	3b1000ef          	jal	ffffffe000200bc0 <mm_init>

    call setup_vm_final
ffffffe000200014:	0fd020ef          	jal	ffffffe000202910 <setup_vm_final>

    
    
    andi sp, sp, -16 # 栈顶对齐
ffffffe000200018:	ff017113          	andi	sp,sp,-16

    # 设置stvec = _traps
    la t0, _traps
ffffffe00020001c:	00000297          	auipc	t0,0x0
ffffffe000200020:	08c28293          	addi	t0,t0,140 # ffffffe0002000a8 <_traps>
    csrw stvec, t0
ffffffe000200024:	10529073          	csrw	stvec,t0
    # 但是stvec仍然指向物理地址->中断发生时跳转到非法地址导致整个程序都会卡在一个未知的位置
    # 所以要将stvec也映射到虚拟地址空间

    # 开启时钟中断
    # SITE是sie的第五位
    li t0, 1<<5 # 0000 0001 -> 0001 0000
ffffffe000200028:	02000293          	li	t0,32
    csrs sie, t0
ffffffe00020002c:	1042a073          	csrs	sie,t0

    # 设置第一次时钟中断
    rdtime t1 # t1 = 当前时间
ffffffe000200030:	c0102373          	rdtime	t1
    # 设置一个时间间隔
    li t0, 10000000
ffffffe000200034:	009892b7          	lui	t0,0x989
ffffffe000200038:	6802829b          	addiw	t0,t0,1664 # 989680 <OPENSBI_SIZE+0x789680>
    add t1, t1, t0
ffffffe00020003c:	00530333          	add	t1,t1,t0

    # 调用sbi_set_timer,开启时钟设置
    mv a0, t1
ffffffe000200040:	00030513          	mv	a0,t1
    call sbi_set_timer
ffffffe000200044:	7f1010ef          	jal	ffffffe000202034 <sbi_set_timer>
    # 注释掉 sstatus.SIE 设置，确保 schedule 过程不受中断影响
    # 根据 RISC-V Privileged Spec，CPU 在用户态运行时会自动接收 S 态时钟中断
    # li t0, 1<<1
    # csrs sstatus, t0 # 按位或，只修改sstatus[SIE]

    call task_init
ffffffe000200048:	659000ef          	jal	ffffffe000200ea0 <task_init>
    j start_kernel # 无条件跳转到内核启动函数start_kernel
ffffffe00020004c:	3110206f          	j	ffffffe000202b5c <start_kernel>

ffffffe000200050 <relocate>:

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    li t0, 0xffffffe000000000 // load VM_START
ffffffe000200050:	fff0029b          	addiw	t0,zero,-1
ffffffe000200054:	02529293          	slli	t0,t0,0x25
    li t1, 0x80000000 //load PHY_START
ffffffe000200058:	0010031b          	addiw	t1,zero,1
ffffffe00020005c:	01f31313          	slli	t1,t1,0x1f
    sub t0, t0, t1 //CALCULATE THE PA2VA_OFFSET(t0 = PA2VA_OFFSET)
ffffffe000200060:	406282b3          	sub	t0,t0,t1
    add sp, sp, t0
ffffffe000200064:	00510133          	add	sp,sp,t0
    add ra, ra, t0
ffffffe000200068:	005080b3          	add	ra,ra,t0

    auipc t1, 0
ffffffe00020006c:	00000317          	auipc	t1,0x0
    addi t1, t1, 32        # 跳到 label 1:（从 auipc 到 1: 有 8 条指令）
ffffffe000200070:	02030313          	addi	t1,t1,32 # ffffffe00020008c <relocate+0x3c>
    add t1, t1, t0
ffffffe000200074:	00530333          	add	t1,t1,t0
    csrw stvec, t1
ffffffe000200078:	10531073          	csrw	stvec,t1

    # need a fence to ensure the new translations are in use
    sfence.vma zero, zero
ffffffe00020007c:	12000073          	sfence.vma

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    la t2, early_pgtbl
ffffffe000200080:	0000b397          	auipc	t2,0xb
ffffffe000200084:	f8038393          	addi	t2,t2,-128 # ffffffe00020b000 <early_pgtbl>
    srli t2, t2, 12
ffffffe000200088:	00c3d393          	srli	t2,t2,0xc
    li t1, 8
ffffffe00020008c:	00800313          	li	t1,8
    slli t1, t1, 60
ffffffe000200090:	03c31313          	slli	t1,t1,0x3c
    or t2, t2, t1
ffffffe000200094:	0063e3b3          	or	t2,t2,t1

    sfence.vma zero, zero
ffffffe000200098:	12000073          	sfence.vma
    csrw satp, t2 # write to satp register
ffffffe00020009c:	18039073          	csrw	satp,t2

.align 2
1:
    sfence.vma zero, zero
ffffffe0002000a0:	12000073          	sfence.vma
    ret
ffffffe0002000a4:	00008067          	ret

ffffffe0002000a8 <_traps>:
    .globl __switch_to
_traps:
    # 检查 sscratch 是否为 0 来判断是否需要栈切换
    # 如果 sscratch != 0，说明是用户态进程，需要切换到内核栈
    # 如果 sscratch == 0，说明是内核线程，不需要切换
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
ffffffe0002000a8:	14011173          	csrrw	sp,sscratch,sp
    beqz sp, _traps_from_kernel  # 如果交换后 sp 为 0，说明原来 sscratch 为 0（内核线程）
ffffffe0002000ac:	00010463          	beqz	sp,ffffffe0002000b4 <_traps_from_kernel>

    # 从用户态进入（sp 现在是内核栈，sscratch 是用户栈）
    j _traps_save_context
ffffffe0002000b0:	0080006f          	j	ffffffe0002000b8 <_traps_save_context>

ffffffe0002000b4 <_traps_from_kernel>:

_traps_from_kernel:
    # 从内核态进入（sscratch 为 0），需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp（此时 sscratch 仍为 0）
ffffffe0002000b4:	14011173          	csrrw	sp,sscratch,sp

ffffffe0002000b8 <_traps_save_context>:

_traps_save_context:
    # 为保存寄存器预留栈空间
    addi sp, sp, -256
ffffffe0002000b8:	f0010113          	addi	sp,sp,-256 # ffffffe000209f00 <_sbss+0xf00>
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
ffffffe0002000bc:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
ffffffe0002000c0:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
ffffffe0002000c4:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
ffffffe0002000c8:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
ffffffe0002000cc:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
ffffffe0002000d0:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
ffffffe0002000d4:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
ffffffe0002000d8:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
ffffffe0002000dc:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
ffffffe0002000e0:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
ffffffe0002000e4:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
ffffffe0002000e8:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
ffffffe0002000ec:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
ffffffe0002000f0:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
ffffffe0002000f4:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
ffffffe0002000f8:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
ffffffe0002000fc:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
ffffffe000200100:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
ffffffe000200104:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
ffffffe000200108:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
ffffffe00020010c:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
ffffffe000200110:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
ffffffe000200114:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
ffffffe000200118:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
ffffffe00020011c:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
ffffffe000200120:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
ffffffe000200124:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
ffffffe000200128:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
ffffffe00020012c:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
ffffffe000200130:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
ffffffe000200134:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
ffffffe000200138:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
ffffffe00020013c:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0 # scause
ffffffe000200140:	00028513          	mv	a0,t0
    mv a1, t1 # sepc
ffffffe000200144:	00030593          	mv	a1,t1
    mv a2, sp # pt_regs指针
ffffffe000200148:	00010613          	mv	a2,sp
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
ffffffe00020014c:	368020ef          	jal	ffffffe0002024b4 <trap_handler>

ffffffe000200150 <__ret_from_fork>:
    .globl __ret_from_fork
__ret_from_fork:

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
ffffffe000200150:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
ffffffe000200154:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
ffffffe000200158:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
ffffffe00020015c:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
ffffffe000200160:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
ffffffe000200164:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
ffffffe000200168:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
ffffffe00020016c:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
ffffffe000200170:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
ffffffe000200174:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
ffffffe000200178:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
ffffffe00020017c:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
ffffffe000200180:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
ffffffe000200184:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
ffffffe000200188:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
ffffffe00020018c:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
ffffffe000200190:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
ffffffe000200194:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
ffffffe000200198:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
ffffffe00020019c:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
ffffffe0002001a0:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
ffffffe0002001a4:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
ffffffe0002001a8:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
ffffffe0002001ac:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
ffffffe0002001b0:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
ffffffe0002001b4:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
ffffffe0002001b8:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
ffffffe0002001bc:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
ffffffe0002001c0:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
ffffffe0002001c4:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
ffffffe0002001c8:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
ffffffe0002001cc:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
ffffffe0002001d0:	10010113          	addi	sp,sp,256

    # 返回前检查是否需要切换回用户栈
    # 如果 sscratch != 0，说明需要切换回用户栈
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
ffffffe0002001d4:	14011173          	csrrw	sp,sscratch,sp
    bnez sp, _traps_restore_done  # 如果交换后 sp != 0，说明已切换回用户栈
ffffffe0002001d8:	00011463          	bnez	sp,ffffffe0002001e0 <_traps_restore_done>

    # 如果 sp == 0，说明是内核线程，需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp
ffffffe0002001dc:	14011173          	csrrw	sp,sscratch,sp

ffffffe0002001e0 <_traps_restore_done>:

_traps_restore_done:
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    sret
ffffffe0002001e0:	10200073          	sret

ffffffe0002001e4 <__dummy>:
    # sp = 内核态栈指针

    # 交换 sp 和 sscratch，切换到用户态栈
    # 执行前：sp = 内核态栈, sscratch = 用户态栈
    # 执行后：sp = 用户态栈, sscratch = 内核态栈
    csrrw sp, sscratch, sp
ffffffe0002001e4:	14011173          	csrrw	sp,sscratch,sp
    # 通过 sret 返回到用户态
    # sret 会自动：
    # 1. 将 PC 设置为 sepc 的值 (USER_START)
    # 2. 将特权级设置为 sstatus.SPP 指示的模式 (U-Mode)
    # 3. 将 sstatus.SIE 设置为 sstatus.SPIE 的值
    sret
ffffffe0002001e8:	10200073          	sret

ffffffe0002001ec <__switch_to>:
    # save state to prev process
    # a0 = prev task_struct pointer
    # a1 = next task_struct pointer

    # Save callee-saved registers and other context
    sd ra, 32(a0)
ffffffe0002001ec:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
ffffffe0002001f0:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
ffffffe0002001f4:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
ffffffe0002001f8:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
ffffffe0002001fc:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
ffffffe000200200:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
ffffffe000200204:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
ffffffe000200208:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
ffffffe00020020c:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
ffffffe000200210:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
ffffffe000200214:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
ffffffe000200218:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
ffffffe00020021c:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
ffffffe000200220:	09b53423          	sd	s11,136(a0)

    # Save sepc, sstatus, sscratch
    csrr t0, sepc
ffffffe000200224:	141022f3          	csrr	t0,sepc
    sd t0, 144(a0)
ffffffe000200228:	08553823          	sd	t0,144(a0)
    csrr t0, sstatus
ffffffe00020022c:	100022f3          	csrr	t0,sstatus
    sd t0, 152(a0)
ffffffe000200230:	08553c23          	sd	t0,152(a0)
    csrr t0, sscratch
ffffffe000200234:	140022f3          	csrr	t0,sscratch
    sd t0, 160(a0)
ffffffe000200238:	0a553023          	sd	t0,160(a0)

    # restore state from next process
    ld ra, 32(a1)
ffffffe00020023c:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
ffffffe000200240:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
ffffffe000200244:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
ffffffe000200248:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
ffffffe00020024c:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
ffffffe000200250:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
ffffffe000200254:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
ffffffe000200258:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
ffffffe00020025c:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
ffffffe000200260:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
ffffffe000200264:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
ffffffe000200268:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
ffffffe00020026c:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
ffffffe000200270:	0885bd83          	ld	s11,136(a1)

    # Restore sepc, sstatus, sscratch
    ld t0, 144(a1)
ffffffe000200274:	0905b283          	ld	t0,144(a1)
    csrw sepc, t0
ffffffe000200278:	14129073          	csrw	sepc,t0
    ld t0, 152(a1)
ffffffe00020027c:	0985b283          	ld	t0,152(a1)
    csrw sstatus, t0
ffffffe000200280:	10029073          	csrw	sstatus,t0
    ld t0, 160(a1)
ffffffe000200284:	0a05b283          	ld	t0,160(a1)
    csrw sscratch, t0
ffffffe000200288:	14029073          	csrw	sscratch,t0

    # Switch page table
    # Load next->pgd (virtual address of page table)
    ld t0, 168(a1)
ffffffe00020028c:	0a85b283          	ld	t0,168(a1)

    # Convert virtual address to physical address
    # PA = VA - PA2VA_OFFSET
    li t1, 0xffffffe000000000  # VM_START
ffffffe000200290:	fff0031b          	addiw	t1,zero,-1
ffffffe000200294:	02531313          	slli	t1,t1,0x25
    li t2, 0x80000000          # PHY_START
ffffffe000200298:	0010039b          	addiw	t2,zero,1
ffffffe00020029c:	01f39393          	slli	t2,t2,0x1f
    sub t1, t1, t2             # t1 = PA2VA_OFFSET
ffffffe0002002a0:	40730333          	sub	t1,t1,t2
    sub t0, t0, t1             # t0 = pgd physical address
ffffffe0002002a4:	406282b3          	sub	t0,t0,t1

    # Calculate PPN (Physical Page Number)
    srli t0, t0, 12            # t0 = PPN
ffffffe0002002a8:	00c2d293          	srli	t0,t0,0xc

    # Set MODE field (SV39 = 8)
    li t1, 8
ffffffe0002002ac:	00800313          	li	t1,8
    slli t1, t1, 60            # t1 = MODE << 60
ffffffe0002002b0:	03c31313          	slli	t1,t1,0x3c

    # Combine MODE and PPN
    or t0, t0, t1              # t0 = satp value
ffffffe0002002b4:	0062e2b3          	or	t0,t0,t1

    # Write to satp register
    csrw satp, t0
ffffffe0002002b8:	18029073          	csrw	satp,t0

    # Flush TLB and ICache
    sfence.vma zero, zero
ffffffe0002002bc:	12000073          	sfence.vma

ffffffe0002002c0:	00008067          	ret

ffffffe0002002c4 <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles() {
ffffffe0002002c4:	fe010113          	addi	sp,sp,-32
ffffffe0002002c8:	00813c23          	sd	s0,24(sp)
ffffffe0002002cc:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
ffffffe0002002d0:	c01027f3          	rdtime	a5
ffffffe0002002d4:	fef43423          	sd	a5,-24(s0)
    return t;
ffffffe0002002d8:	fe843783          	ld	a5,-24(s0)
}
ffffffe0002002dc:	00078513          	mv	a0,a5
ffffffe0002002e0:	01813403          	ld	s0,24(sp)
ffffffe0002002e4:	02010113          	addi	sp,sp,32
ffffffe0002002e8:	00008067          	ret

ffffffe0002002ec <clock_set_next_event>:

void clock_set_next_event() {
ffffffe0002002ec:	fe010113          	addi	sp,sp,-32
ffffffe0002002f0:	00113c23          	sd	ra,24(sp)
ffffffe0002002f4:	00813823          	sd	s0,16(sp)
ffffffe0002002f8:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
ffffffe0002002fc:	fc9ff0ef          	jal	ffffffe0002002c4 <get_cycles>
ffffffe000200300:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
ffffffe000200304:	00005797          	auipc	a5,0x5
ffffffe000200308:	cfc78793          	addi	a5,a5,-772 # ffffffe000205000 <TIMECLOCK>
ffffffe00020030c:	0007b783          	ld	a5,0(a5)
ffffffe000200310:	fe843703          	ld	a4,-24(s0)
ffffffe000200314:	00f707b3          	add	a5,a4,a5
ffffffe000200318:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
ffffffe00020031c:	fe043503          	ld	a0,-32(s0)
ffffffe000200320:	515010ef          	jal	ffffffe000202034 <sbi_set_timer>
ffffffe000200324:	00000013          	nop
ffffffe000200328:	01813083          	ld	ra,24(sp)
ffffffe00020032c:	01013403          	ld	s0,16(sp)
ffffffe000200330:	02010113          	addi	sp,sp,32
ffffffe000200334:	00008067          	ret

ffffffe000200338 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
ffffffe000200338:	fe010113          	addi	sp,sp,-32
ffffffe00020033c:	00113c23          	sd	ra,24(sp)
ffffffe000200340:	00813823          	sd	s0,16(sp)
ffffffe000200344:	02010413          	addi	s0,sp,32
ffffffe000200348:	fea43423          	sd	a0,-24(s0)
ffffffe00020034c:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
ffffffe000200350:	fe043603          	ld	a2,-32(s0)
ffffffe000200354:	fe843583          	ld	a1,-24(s0)
ffffffe000200358:	00004517          	auipc	a0,0x4
ffffffe00020035c:	ca850513          	addi	a0,a0,-856 # ffffffe000204000 <_srodata>
ffffffe000200360:	700030ef          	jal	ffffffe000203a60 <printk>
}
ffffffe000200364:	00000013          	nop
ffffffe000200368:	01813083          	ld	ra,24(sp)
ffffffe00020036c:	01013403          	ld	s0,16(sp)
ffffffe000200370:	02010113          	addi	sp,sp,32
ffffffe000200374:	00008067          	ret

ffffffe000200378 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
ffffffe000200378:	fd010113          	addi	sp,sp,-48
ffffffe00020037c:	02113423          	sd	ra,40(sp)
ffffffe000200380:	02813023          	sd	s0,32(sp)
ffffffe000200384:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
ffffffe000200388:	105027f3          	csrr	a5,stvec
ffffffe00020038c:	00078093          	mv	ra,a5
ffffffe000200390:	00008793          	mv	a5,ra
ffffffe000200394:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
ffffffe000200398:	104027f3          	csrr	a5,sie
ffffffe00020039c:	00078093          	mv	ra,a5
ffffffe0002003a0:	00008793          	mv	a5,ra
ffffffe0002003a4:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
ffffffe0002003a8:	100027f3          	csrr	a5,sstatus
ffffffe0002003ac:	00078093          	mv	ra,a5
ffffffe0002003b0:	00008793          	mv	a5,ra
ffffffe0002003b4:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
ffffffe0002003b8:	fe843583          	ld	a1,-24(s0)
ffffffe0002003bc:	00004517          	auipc	a0,0x4
ffffffe0002003c0:	c5450513          	addi	a0,a0,-940 # ffffffe000204010 <_srodata+0x10>
ffffffe0002003c4:	f75ff0ef          	jal	ffffffe000200338 <print_hex64>
    print_hex64("sie", siev);
ffffffe0002003c8:	fe043583          	ld	a1,-32(s0)
ffffffe0002003cc:	00004517          	auipc	a0,0x4
ffffffe0002003d0:	c4c50513          	addi	a0,a0,-948 # ffffffe000204018 <_srodata+0x18>
ffffffe0002003d4:	f65ff0ef          	jal	ffffffe000200338 <print_hex64>
    print_hex64("sstatus", sst);
ffffffe0002003d8:	fd843583          	ld	a1,-40(s0)
ffffffe0002003dc:	00004517          	auipc	a0,0x4
ffffffe0002003e0:	c4450513          	addi	a0,a0,-956 # ffffffe000204020 <_srodata+0x20>
ffffffe0002003e4:	f55ff0ef          	jal	ffffffe000200338 <print_hex64>
}
ffffffe0002003e8:	00000013          	nop
ffffffe0002003ec:	02813083          	ld	ra,40(sp)
ffffffe0002003f0:	02013403          	ld	s0,32(sp)
ffffffe0002003f4:	03010113          	addi	sp,sp,48
ffffffe0002003f8:	00008067          	ret

ffffffe0002003fc <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
ffffffe0002003fc:	fd010113          	addi	sp,sp,-48
ffffffe000200400:	02113423          	sd	ra,40(sp)
ffffffe000200404:	02813023          	sd	s0,32(sp)
ffffffe000200408:	03010413          	addi	s0,sp,48
ffffffe00020040c:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
ffffffe000200410:	fd843783          	ld	a5,-40(s0)
ffffffe000200414:	fef43423          	sd	a5,-24(s0)
ffffffe000200418:	fe843783          	ld	a5,-24(s0)
ffffffe00020041c:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
ffffffe000200420:	140027f3          	csrr	a5,sscratch
ffffffe000200424:	00078093          	mv	ra,a5
ffffffe000200428:	00008793          	mv	a5,ra
ffffffe00020042c:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
ffffffe000200430:	fe043603          	ld	a2,-32(s0)
ffffffe000200434:	fd843583          	ld	a1,-40(s0)
ffffffe000200438:	00004517          	auipc	a0,0x4
ffffffe00020043c:	bf050513          	addi	a0,a0,-1040 # ffffffe000204028 <_srodata+0x28>
ffffffe000200440:	620030ef          	jal	ffffffe000203a60 <printk>
}
ffffffe000200444:	00000013          	nop
ffffffe000200448:	02813083          	ld	ra,40(sp)
ffffffe00020044c:	02013403          	ld	s0,32(sp)
ffffffe000200450:	03010113          	addi	sp,sp,48
ffffffe000200454:	00008067          	ret

ffffffe000200458 <fixsize>:
#define MAX(a, b) ((a) > (b) ? (a) : (b))

void *free_page_start = &_ekernel;
struct buddy buddy;

static uint64_t fixsize(uint64_t size) {
ffffffe000200458:	fe010113          	addi	sp,sp,-32
ffffffe00020045c:	00813c23          	sd	s0,24(sp)
ffffffe000200460:	02010413          	addi	s0,sp,32
ffffffe000200464:	fea43423          	sd	a0,-24(s0)
    size --;
ffffffe000200468:	fe843783          	ld	a5,-24(s0)
ffffffe00020046c:	fff78793          	addi	a5,a5,-1
ffffffe000200470:	fef43423          	sd	a5,-24(s0)
    size |= size >> 1;
ffffffe000200474:	fe843783          	ld	a5,-24(s0)
ffffffe000200478:	0017d793          	srli	a5,a5,0x1
ffffffe00020047c:	fe843703          	ld	a4,-24(s0)
ffffffe000200480:	00f767b3          	or	a5,a4,a5
ffffffe000200484:	fef43423          	sd	a5,-24(s0)
    size |= size >> 2;
ffffffe000200488:	fe843783          	ld	a5,-24(s0)
ffffffe00020048c:	0027d793          	srli	a5,a5,0x2
ffffffe000200490:	fe843703          	ld	a4,-24(s0)
ffffffe000200494:	00f767b3          	or	a5,a4,a5
ffffffe000200498:	fef43423          	sd	a5,-24(s0)
    size |= size >> 4;
ffffffe00020049c:	fe843783          	ld	a5,-24(s0)
ffffffe0002004a0:	0047d793          	srli	a5,a5,0x4
ffffffe0002004a4:	fe843703          	ld	a4,-24(s0)
ffffffe0002004a8:	00f767b3          	or	a5,a4,a5
ffffffe0002004ac:	fef43423          	sd	a5,-24(s0)
    size |= size >> 8;
ffffffe0002004b0:	fe843783          	ld	a5,-24(s0)
ffffffe0002004b4:	0087d793          	srli	a5,a5,0x8
ffffffe0002004b8:	fe843703          	ld	a4,-24(s0)
ffffffe0002004bc:	00f767b3          	or	a5,a4,a5
ffffffe0002004c0:	fef43423          	sd	a5,-24(s0)
    size |= size >> 16;
ffffffe0002004c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002004c8:	0107d793          	srli	a5,a5,0x10
ffffffe0002004cc:	fe843703          	ld	a4,-24(s0)
ffffffe0002004d0:	00f767b3          	or	a5,a4,a5
ffffffe0002004d4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 32;
ffffffe0002004d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002004dc:	0207d793          	srli	a5,a5,0x20
ffffffe0002004e0:	fe843703          	ld	a4,-24(s0)
ffffffe0002004e4:	00f767b3          	or	a5,a4,a5
ffffffe0002004e8:	fef43423          	sd	a5,-24(s0)
    return size + 1;
ffffffe0002004ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002004f0:	00178793          	addi	a5,a5,1
}
ffffffe0002004f4:	00078513          	mv	a0,a5
ffffffe0002004f8:	01813403          	ld	s0,24(sp)
ffffffe0002004fc:	02010113          	addi	sp,sp,32
ffffffe000200500:	00008067          	ret

ffffffe000200504 <buddy_init>:

void buddy_init() {
ffffffe000200504:	fd010113          	addi	sp,sp,-48
ffffffe000200508:	02113423          	sd	ra,40(sp)
ffffffe00020050c:	02813023          	sd	s0,32(sp)
ffffffe000200510:	03010413          	addi	s0,sp,48
    uint64_t buddy_size = (uint64_t)PHY_SIZE / PGSIZE;
ffffffe000200514:	000087b7          	lui	a5,0x8
ffffffe000200518:	fef43423          	sd	a5,-24(s0)

    if (!IS_POWER_OF_2(buddy_size))
ffffffe00020051c:	fe843783          	ld	a5,-24(s0)
ffffffe000200520:	fff78713          	addi	a4,a5,-1 # 7fff <PGSIZE+0x6fff>
ffffffe000200524:	fe843783          	ld	a5,-24(s0)
ffffffe000200528:	00f777b3          	and	a5,a4,a5
ffffffe00020052c:	00078863          	beqz	a5,ffffffe00020053c <buddy_init+0x38>
        buddy_size = fixsize(buddy_size);
ffffffe000200530:	fe843503          	ld	a0,-24(s0)
ffffffe000200534:	f25ff0ef          	jal	ffffffe000200458 <fixsize>
ffffffe000200538:	fea43423          	sd	a0,-24(s0)

    buddy.size = buddy_size;
ffffffe00020053c:	0000a797          	auipc	a5,0xa
ffffffe000200540:	ae478793          	addi	a5,a5,-1308 # ffffffe00020a020 <buddy>
ffffffe000200544:	fe843703          	ld	a4,-24(s0)
ffffffe000200548:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe00020054c:	00005797          	auipc	a5,0x5
ffffffe000200550:	abc78793          	addi	a5,a5,-1348 # ffffffe000205008 <free_page_start>
ffffffe000200554:	0007b703          	ld	a4,0(a5)
ffffffe000200558:	0000a797          	auipc	a5,0xa
ffffffe00020055c:	ac878793          	addi	a5,a5,-1336 # ffffffe00020a020 <buddy>
ffffffe000200560:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200564:	00005797          	auipc	a5,0x5
ffffffe000200568:	aa478793          	addi	a5,a5,-1372 # ffffffe000205008 <free_page_start>
ffffffe00020056c:	0007b703          	ld	a4,0(a5)
ffffffe000200570:	0000a797          	auipc	a5,0xa
ffffffe000200574:	ab078793          	addi	a5,a5,-1360 # ffffffe00020a020 <buddy>
ffffffe000200578:	0007b783          	ld	a5,0(a5)
ffffffe00020057c:	00479793          	slli	a5,a5,0x4
ffffffe000200580:	00f70733          	add	a4,a4,a5
ffffffe000200584:	00005797          	auipc	a5,0x5
ffffffe000200588:	a8478793          	addi	a5,a5,-1404 # ffffffe000205008 <free_page_start>
ffffffe00020058c:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe000200590:	0000a797          	auipc	a5,0xa
ffffffe000200594:	a9078793          	addi	a5,a5,-1392 # ffffffe00020a020 <buddy>
ffffffe000200598:	0087b703          	ld	a4,8(a5)
ffffffe00020059c:	0000a797          	auipc	a5,0xa
ffffffe0002005a0:	a8478793          	addi	a5,a5,-1404 # ffffffe00020a020 <buddy>
ffffffe0002005a4:	0007b783          	ld	a5,0(a5)
ffffffe0002005a8:	00479793          	slli	a5,a5,0x4
ffffffe0002005ac:	00078613          	mv	a2,a5
ffffffe0002005b0:	00000593          	li	a1,0
ffffffe0002005b4:	00070513          	mv	a0,a4
ffffffe0002005b8:	5c8030ef          	jal	ffffffe000203b80 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002005bc:	0000a797          	auipc	a5,0xa
ffffffe0002005c0:	a6478793          	addi	a5,a5,-1436 # ffffffe00020a020 <buddy>
ffffffe0002005c4:	0007b783          	ld	a5,0(a5)
ffffffe0002005c8:	00179793          	slli	a5,a5,0x1
ffffffe0002005cc:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe0002005d0:	fc043c23          	sd	zero,-40(s0)
ffffffe0002005d4:	0500006f          	j	ffffffe000200624 <buddy_init+0x120>
        if (IS_POWER_OF_2(i + 1))
ffffffe0002005d8:	fd843783          	ld	a5,-40(s0)
ffffffe0002005dc:	00178713          	addi	a4,a5,1
ffffffe0002005e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002005e4:	00f777b3          	and	a5,a4,a5
ffffffe0002005e8:	00079863          	bnez	a5,ffffffe0002005f8 <buddy_init+0xf4>
            node_size /= 2;
ffffffe0002005ec:	fe043783          	ld	a5,-32(s0)
ffffffe0002005f0:	0017d793          	srli	a5,a5,0x1
ffffffe0002005f4:	fef43023          	sd	a5,-32(s0)
        buddy.bitmap[i] = node_size;
ffffffe0002005f8:	0000a797          	auipc	a5,0xa
ffffffe0002005fc:	a2878793          	addi	a5,a5,-1496 # ffffffe00020a020 <buddy>
ffffffe000200600:	0087b703          	ld	a4,8(a5)
ffffffe000200604:	fd843783          	ld	a5,-40(s0)
ffffffe000200608:	00379793          	slli	a5,a5,0x3
ffffffe00020060c:	00f707b3          	add	a5,a4,a5
ffffffe000200610:	fe043703          	ld	a4,-32(s0)
ffffffe000200614:	00e7b023          	sd	a4,0(a5)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe000200618:	fd843783          	ld	a5,-40(s0)
ffffffe00020061c:	00178793          	addi	a5,a5,1
ffffffe000200620:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200624:	0000a797          	auipc	a5,0xa
ffffffe000200628:	9fc78793          	addi	a5,a5,-1540 # ffffffe00020a020 <buddy>
ffffffe00020062c:	0007b783          	ld	a5,0(a5)
ffffffe000200630:	00179793          	slli	a5,a5,0x1
ffffffe000200634:	fff78793          	addi	a5,a5,-1
ffffffe000200638:	fd843703          	ld	a4,-40(s0)
ffffffe00020063c:	f8f76ee3          	bltu	a4,a5,ffffffe0002005d8 <buddy_init+0xd4>
    }

    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe000200640:	fc043823          	sd	zero,-48(s0)
ffffffe000200644:	0180006f          	j	ffffffe00020065c <buddy_init+0x158>
        buddy_alloc(1);
ffffffe000200648:	00100513          	li	a0,1
ffffffe00020064c:	1fc000ef          	jal	ffffffe000200848 <buddy_alloc>
    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe000200650:	fd043783          	ld	a5,-48(s0)
ffffffe000200654:	00178793          	addi	a5,a5,1
ffffffe000200658:	fcf43823          	sd	a5,-48(s0)
ffffffe00020065c:	fd043783          	ld	a5,-48(s0)
ffffffe000200660:	00c79713          	slli	a4,a5,0xc
ffffffe000200664:	00100793          	li	a5,1
ffffffe000200668:	01f79793          	slli	a5,a5,0x1f
ffffffe00020066c:	00f70733          	add	a4,a4,a5
ffffffe000200670:	00005797          	auipc	a5,0x5
ffffffe000200674:	99878793          	addi	a5,a5,-1640 # ffffffe000205008 <free_page_start>
ffffffe000200678:	0007b783          	ld	a5,0(a5)
ffffffe00020067c:	00078693          	mv	a3,a5
ffffffe000200680:	04100793          	li	a5,65
ffffffe000200684:	01f79793          	slli	a5,a5,0x1f
ffffffe000200688:	00f687b3          	add	a5,a3,a5
ffffffe00020068c:	faf76ee3          	bltu	a4,a5,ffffffe000200648 <buddy_init+0x144>
    }

    printk("...buddy_init done!\n");
ffffffe000200690:	00004517          	auipc	a0,0x4
ffffffe000200694:	9c050513          	addi	a0,a0,-1600 # ffffffe000204050 <_srodata+0x50>
ffffffe000200698:	3c8030ef          	jal	ffffffe000203a60 <printk>
    return;
ffffffe00020069c:	00000013          	nop
}
ffffffe0002006a0:	02813083          	ld	ra,40(sp)
ffffffe0002006a4:	02013403          	ld	s0,32(sp)
ffffffe0002006a8:	03010113          	addi	sp,sp,48
ffffffe0002006ac:	00008067          	ret

ffffffe0002006b0 <buddy_free>:

void buddy_free(uint64_t pfn) {
ffffffe0002006b0:	fc010113          	addi	sp,sp,-64
ffffffe0002006b4:	02813c23          	sd	s0,56(sp)
ffffffe0002006b8:	04010413          	addi	s0,sp,64
ffffffe0002006bc:	fca43423          	sd	a0,-56(s0)
    uint64_t node_size, index = 0;
ffffffe0002006c0:	fe043023          	sd	zero,-32(s0)
    uint64_t left_longest, right_longest;

    node_size = 1;
ffffffe0002006c4:	00100793          	li	a5,1
ffffffe0002006c8:	fef43423          	sd	a5,-24(s0)
    index = pfn + buddy.size - 1;
ffffffe0002006cc:	0000a797          	auipc	a5,0xa
ffffffe0002006d0:	95478793          	addi	a5,a5,-1708 # ffffffe00020a020 <buddy>
ffffffe0002006d4:	0007b703          	ld	a4,0(a5)
ffffffe0002006d8:	fc843783          	ld	a5,-56(s0)
ffffffe0002006dc:	00f707b3          	add	a5,a4,a5
ffffffe0002006e0:	fff78793          	addi	a5,a5,-1
ffffffe0002006e4:	fef43023          	sd	a5,-32(s0)

    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe0002006e8:	02c0006f          	j	ffffffe000200714 <buddy_free+0x64>
        node_size *= 2;
ffffffe0002006ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002006f0:	00179793          	slli	a5,a5,0x1
ffffffe0002006f4:	fef43423          	sd	a5,-24(s0)
        if (index == 0)
ffffffe0002006f8:	fe043783          	ld	a5,-32(s0)
ffffffe0002006fc:	02078e63          	beqz	a5,ffffffe000200738 <buddy_free+0x88>
    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe000200700:	fe043783          	ld	a5,-32(s0)
ffffffe000200704:	00178793          	addi	a5,a5,1
ffffffe000200708:	0017d793          	srli	a5,a5,0x1
ffffffe00020070c:	fff78793          	addi	a5,a5,-1
ffffffe000200710:	fef43023          	sd	a5,-32(s0)
ffffffe000200714:	0000a797          	auipc	a5,0xa
ffffffe000200718:	90c78793          	addi	a5,a5,-1780 # ffffffe00020a020 <buddy>
ffffffe00020071c:	0087b703          	ld	a4,8(a5)
ffffffe000200720:	fe043783          	ld	a5,-32(s0)
ffffffe000200724:	00379793          	slli	a5,a5,0x3
ffffffe000200728:	00f707b3          	add	a5,a4,a5
ffffffe00020072c:	0007b783          	ld	a5,0(a5)
ffffffe000200730:	fa079ee3          	bnez	a5,ffffffe0002006ec <buddy_free+0x3c>
ffffffe000200734:	0080006f          	j	ffffffe00020073c <buddy_free+0x8c>
            break;
ffffffe000200738:	00000013          	nop
    }

    buddy.bitmap[index] = node_size;
ffffffe00020073c:	0000a797          	auipc	a5,0xa
ffffffe000200740:	8e478793          	addi	a5,a5,-1820 # ffffffe00020a020 <buddy>
ffffffe000200744:	0087b703          	ld	a4,8(a5)
ffffffe000200748:	fe043783          	ld	a5,-32(s0)
ffffffe00020074c:	00379793          	slli	a5,a5,0x3
ffffffe000200750:	00f707b3          	add	a5,a4,a5
ffffffe000200754:	fe843703          	ld	a4,-24(s0)
ffffffe000200758:	00e7b023          	sd	a4,0(a5)

    while (index) {
ffffffe00020075c:	0d00006f          	j	ffffffe00020082c <buddy_free+0x17c>
        index = PARENT(index);
ffffffe000200760:	fe043783          	ld	a5,-32(s0)
ffffffe000200764:	00178793          	addi	a5,a5,1
ffffffe000200768:	0017d793          	srli	a5,a5,0x1
ffffffe00020076c:	fff78793          	addi	a5,a5,-1
ffffffe000200770:	fef43023          	sd	a5,-32(s0)
        node_size *= 2;
ffffffe000200774:	fe843783          	ld	a5,-24(s0)
ffffffe000200778:	00179793          	slli	a5,a5,0x1
ffffffe00020077c:	fef43423          	sd	a5,-24(s0)

        left_longest = buddy.bitmap[LEFT_LEAF(index)];
ffffffe000200780:	0000a797          	auipc	a5,0xa
ffffffe000200784:	8a078793          	addi	a5,a5,-1888 # ffffffe00020a020 <buddy>
ffffffe000200788:	0087b703          	ld	a4,8(a5)
ffffffe00020078c:	fe043783          	ld	a5,-32(s0)
ffffffe000200790:	00479793          	slli	a5,a5,0x4
ffffffe000200794:	00878793          	addi	a5,a5,8
ffffffe000200798:	00f707b3          	add	a5,a4,a5
ffffffe00020079c:	0007b783          	ld	a5,0(a5)
ffffffe0002007a0:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002007a4:	0000a797          	auipc	a5,0xa
ffffffe0002007a8:	87c78793          	addi	a5,a5,-1924 # ffffffe00020a020 <buddy>
ffffffe0002007ac:	0087b703          	ld	a4,8(a5)
ffffffe0002007b0:	fe043783          	ld	a5,-32(s0)
ffffffe0002007b4:	00178793          	addi	a5,a5,1
ffffffe0002007b8:	00479793          	slli	a5,a5,0x4
ffffffe0002007bc:	00f707b3          	add	a5,a4,a5
ffffffe0002007c0:	0007b783          	ld	a5,0(a5)
ffffffe0002007c4:	fcf43823          	sd	a5,-48(s0)

        if (left_longest + right_longest == node_size) 
ffffffe0002007c8:	fd843703          	ld	a4,-40(s0)
ffffffe0002007cc:	fd043783          	ld	a5,-48(s0)
ffffffe0002007d0:	00f707b3          	add	a5,a4,a5
ffffffe0002007d4:	fe843703          	ld	a4,-24(s0)
ffffffe0002007d8:	02f71463          	bne	a4,a5,ffffffe000200800 <buddy_free+0x150>
            buddy.bitmap[index] = node_size;
ffffffe0002007dc:	0000a797          	auipc	a5,0xa
ffffffe0002007e0:	84478793          	addi	a5,a5,-1980 # ffffffe00020a020 <buddy>
ffffffe0002007e4:	0087b703          	ld	a4,8(a5)
ffffffe0002007e8:	fe043783          	ld	a5,-32(s0)
ffffffe0002007ec:	00379793          	slli	a5,a5,0x3
ffffffe0002007f0:	00f707b3          	add	a5,a4,a5
ffffffe0002007f4:	fe843703          	ld	a4,-24(s0)
ffffffe0002007f8:	00e7b023          	sd	a4,0(a5)
ffffffe0002007fc:	0300006f          	j	ffffffe00020082c <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe000200800:	0000a797          	auipc	a5,0xa
ffffffe000200804:	82078793          	addi	a5,a5,-2016 # ffffffe00020a020 <buddy>
ffffffe000200808:	0087b703          	ld	a4,8(a5)
ffffffe00020080c:	fe043783          	ld	a5,-32(s0)
ffffffe000200810:	00379793          	slli	a5,a5,0x3
ffffffe000200814:	00f706b3          	add	a3,a4,a5
ffffffe000200818:	fd843703          	ld	a4,-40(s0)
ffffffe00020081c:	fd043783          	ld	a5,-48(s0)
ffffffe000200820:	00e7f463          	bgeu	a5,a4,ffffffe000200828 <buddy_free+0x178>
ffffffe000200824:	00070793          	mv	a5,a4
ffffffe000200828:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe00020082c:	fe043783          	ld	a5,-32(s0)
ffffffe000200830:	f20798e3          	bnez	a5,ffffffe000200760 <buddy_free+0xb0>
    }
}
ffffffe000200834:	00000013          	nop
ffffffe000200838:	00000013          	nop
ffffffe00020083c:	03813403          	ld	s0,56(sp)
ffffffe000200840:	04010113          	addi	sp,sp,64
ffffffe000200844:	00008067          	ret

ffffffe000200848 <buddy_alloc>:

uint64_t buddy_alloc(uint64_t nrpages) {
ffffffe000200848:	fc010113          	addi	sp,sp,-64
ffffffe00020084c:	02113c23          	sd	ra,56(sp)
ffffffe000200850:	02813823          	sd	s0,48(sp)
ffffffe000200854:	04010413          	addi	s0,sp,64
ffffffe000200858:	fca43423          	sd	a0,-56(s0)
    uint64_t index = 0;
ffffffe00020085c:	fe043423          	sd	zero,-24(s0)
    uint64_t node_size;
    uint64_t pfn = 0;
ffffffe000200860:	fc043c23          	sd	zero,-40(s0)

    if (nrpages <= 0)
ffffffe000200864:	fc843783          	ld	a5,-56(s0)
ffffffe000200868:	00079863          	bnez	a5,ffffffe000200878 <buddy_alloc+0x30>
        nrpages = 1;
ffffffe00020086c:	00100793          	li	a5,1
ffffffe000200870:	fcf43423          	sd	a5,-56(s0)
ffffffe000200874:	0240006f          	j	ffffffe000200898 <buddy_alloc+0x50>
    else if (!IS_POWER_OF_2(nrpages))
ffffffe000200878:	fc843783          	ld	a5,-56(s0)
ffffffe00020087c:	fff78713          	addi	a4,a5,-1
ffffffe000200880:	fc843783          	ld	a5,-56(s0)
ffffffe000200884:	00f777b3          	and	a5,a4,a5
ffffffe000200888:	00078863          	beqz	a5,ffffffe000200898 <buddy_alloc+0x50>
        nrpages = fixsize(nrpages);
ffffffe00020088c:	fc843503          	ld	a0,-56(s0)
ffffffe000200890:	bc9ff0ef          	jal	ffffffe000200458 <fixsize>
ffffffe000200894:	fca43423          	sd	a0,-56(s0)

    if (buddy.bitmap[index] < nrpages)
ffffffe000200898:	00009797          	auipc	a5,0x9
ffffffe00020089c:	78878793          	addi	a5,a5,1928 # ffffffe00020a020 <buddy>
ffffffe0002008a0:	0087b703          	ld	a4,8(a5)
ffffffe0002008a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002008a8:	00379793          	slli	a5,a5,0x3
ffffffe0002008ac:	00f707b3          	add	a5,a4,a5
ffffffe0002008b0:	0007b783          	ld	a5,0(a5)
ffffffe0002008b4:	fc843703          	ld	a4,-56(s0)
ffffffe0002008b8:	00e7f663          	bgeu	a5,a4,ffffffe0002008c4 <buddy_alloc+0x7c>
        return 0;
ffffffe0002008bc:	00000793          	li	a5,0
ffffffe0002008c0:	1480006f          	j	ffffffe000200a08 <buddy_alloc+0x1c0>

    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe0002008c4:	00009797          	auipc	a5,0x9
ffffffe0002008c8:	75c78793          	addi	a5,a5,1884 # ffffffe00020a020 <buddy>
ffffffe0002008cc:	0007b783          	ld	a5,0(a5)
ffffffe0002008d0:	fef43023          	sd	a5,-32(s0)
ffffffe0002008d4:	05c0006f          	j	ffffffe000200930 <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002008d8:	00009797          	auipc	a5,0x9
ffffffe0002008dc:	74878793          	addi	a5,a5,1864 # ffffffe00020a020 <buddy>
ffffffe0002008e0:	0087b703          	ld	a4,8(a5)
ffffffe0002008e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002008e8:	00479793          	slli	a5,a5,0x4
ffffffe0002008ec:	00878793          	addi	a5,a5,8
ffffffe0002008f0:	00f707b3          	add	a5,a4,a5
ffffffe0002008f4:	0007b783          	ld	a5,0(a5)
ffffffe0002008f8:	fc843703          	ld	a4,-56(s0)
ffffffe0002008fc:	00e7ec63          	bltu	a5,a4,ffffffe000200914 <buddy_alloc+0xcc>
            index = LEFT_LEAF(index);
ffffffe000200900:	fe843783          	ld	a5,-24(s0)
ffffffe000200904:	00179793          	slli	a5,a5,0x1
ffffffe000200908:	00178793          	addi	a5,a5,1
ffffffe00020090c:	fef43423          	sd	a5,-24(s0)
ffffffe000200910:	0140006f          	j	ffffffe000200924 <buddy_alloc+0xdc>
        else
            index = RIGHT_LEAF(index);
ffffffe000200914:	fe843783          	ld	a5,-24(s0)
ffffffe000200918:	00178793          	addi	a5,a5,1
ffffffe00020091c:	00179793          	slli	a5,a5,0x1
ffffffe000200920:	fef43423          	sd	a5,-24(s0)
    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe000200924:	fe043783          	ld	a5,-32(s0)
ffffffe000200928:	0017d793          	srli	a5,a5,0x1
ffffffe00020092c:	fef43023          	sd	a5,-32(s0)
ffffffe000200930:	fe043703          	ld	a4,-32(s0)
ffffffe000200934:	fc843783          	ld	a5,-56(s0)
ffffffe000200938:	faf710e3          	bne	a4,a5,ffffffe0002008d8 <buddy_alloc+0x90>
    }

    buddy.bitmap[index] = 0;
ffffffe00020093c:	00009797          	auipc	a5,0x9
ffffffe000200940:	6e478793          	addi	a5,a5,1764 # ffffffe00020a020 <buddy>
ffffffe000200944:	0087b703          	ld	a4,8(a5)
ffffffe000200948:	fe843783          	ld	a5,-24(s0)
ffffffe00020094c:	00379793          	slli	a5,a5,0x3
ffffffe000200950:	00f707b3          	add	a5,a4,a5
ffffffe000200954:	0007b023          	sd	zero,0(a5)
    pfn = (index + 1) * node_size - buddy.size;
ffffffe000200958:	fe843783          	ld	a5,-24(s0)
ffffffe00020095c:	00178713          	addi	a4,a5,1
ffffffe000200960:	fe043783          	ld	a5,-32(s0)
ffffffe000200964:	02f70733          	mul	a4,a4,a5
ffffffe000200968:	00009797          	auipc	a5,0x9
ffffffe00020096c:	6b878793          	addi	a5,a5,1720 # ffffffe00020a020 <buddy>
ffffffe000200970:	0007b783          	ld	a5,0(a5)
ffffffe000200974:	40f707b3          	sub	a5,a4,a5
ffffffe000200978:	fcf43c23          	sd	a5,-40(s0)

    while (index) {
ffffffe00020097c:	0800006f          	j	ffffffe0002009fc <buddy_alloc+0x1b4>
        index = PARENT(index);
ffffffe000200980:	fe843783          	ld	a5,-24(s0)
ffffffe000200984:	00178793          	addi	a5,a5,1
ffffffe000200988:	0017d793          	srli	a5,a5,0x1
ffffffe00020098c:	fff78793          	addi	a5,a5,-1
ffffffe000200990:	fef43423          	sd	a5,-24(s0)
        buddy.bitmap[index] = 
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe000200994:	00009797          	auipc	a5,0x9
ffffffe000200998:	68c78793          	addi	a5,a5,1676 # ffffffe00020a020 <buddy>
ffffffe00020099c:	0087b703          	ld	a4,8(a5)
ffffffe0002009a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002009a4:	00178793          	addi	a5,a5,1
ffffffe0002009a8:	00479793          	slli	a5,a5,0x4
ffffffe0002009ac:	00f707b3          	add	a5,a4,a5
ffffffe0002009b0:	0007b603          	ld	a2,0(a5)
ffffffe0002009b4:	00009797          	auipc	a5,0x9
ffffffe0002009b8:	66c78793          	addi	a5,a5,1644 # ffffffe00020a020 <buddy>
ffffffe0002009bc:	0087b703          	ld	a4,8(a5)
ffffffe0002009c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002009c4:	00479793          	slli	a5,a5,0x4
ffffffe0002009c8:	00878793          	addi	a5,a5,8
ffffffe0002009cc:	00f707b3          	add	a5,a4,a5
ffffffe0002009d0:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002009d4:	00009797          	auipc	a5,0x9
ffffffe0002009d8:	64c78793          	addi	a5,a5,1612 # ffffffe00020a020 <buddy>
ffffffe0002009dc:	0087b683          	ld	a3,8(a5)
ffffffe0002009e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002009e4:	00379793          	slli	a5,a5,0x3
ffffffe0002009e8:	00f686b3          	add	a3,a3,a5
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe0002009ec:	00060793          	mv	a5,a2
ffffffe0002009f0:	00e7f463          	bgeu	a5,a4,ffffffe0002009f8 <buddy_alloc+0x1b0>
ffffffe0002009f4:	00070793          	mv	a5,a4
        buddy.bitmap[index] = 
ffffffe0002009f8:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe0002009fc:	fe843783          	ld	a5,-24(s0)
ffffffe000200a00:	f80790e3          	bnez	a5,ffffffe000200980 <buddy_alloc+0x138>
    }
    
    return pfn;
ffffffe000200a04:	fd843783          	ld	a5,-40(s0)
}
ffffffe000200a08:	00078513          	mv	a0,a5
ffffffe000200a0c:	03813083          	ld	ra,56(sp)
ffffffe000200a10:	03013403          	ld	s0,48(sp)
ffffffe000200a14:	04010113          	addi	sp,sp,64
ffffffe000200a18:	00008067          	ret

ffffffe000200a1c <alloc_pages>:


void *alloc_pages(uint64_t nrpages) {
ffffffe000200a1c:	fd010113          	addi	sp,sp,-48
ffffffe000200a20:	02113423          	sd	ra,40(sp)
ffffffe000200a24:	02813023          	sd	s0,32(sp)
ffffffe000200a28:	03010413          	addi	s0,sp,48
ffffffe000200a2c:	fca43c23          	sd	a0,-40(s0)
    uint64_t pfn = buddy_alloc(nrpages);
ffffffe000200a30:	fd843503          	ld	a0,-40(s0)
ffffffe000200a34:	e15ff0ef          	jal	ffffffe000200848 <buddy_alloc>
ffffffe000200a38:	fea43423          	sd	a0,-24(s0)
    if (pfn == 0)
ffffffe000200a3c:	fe843783          	ld	a5,-24(s0)
ffffffe000200a40:	00079663          	bnez	a5,ffffffe000200a4c <alloc_pages+0x30>
        return 0;
ffffffe000200a44:	00000793          	li	a5,0
ffffffe000200a48:	0180006f          	j	ffffffe000200a60 <alloc_pages+0x44>
    return (void *)(PA2VA(PFN2PHYS(pfn)));
ffffffe000200a4c:	fe843783          	ld	a5,-24(s0)
ffffffe000200a50:	00c79713          	slli	a4,a5,0xc
ffffffe000200a54:	fff00793          	li	a5,-1
ffffffe000200a58:	02579793          	slli	a5,a5,0x25
ffffffe000200a5c:	00f707b3          	add	a5,a4,a5
}
ffffffe000200a60:	00078513          	mv	a0,a5
ffffffe000200a64:	02813083          	ld	ra,40(sp)
ffffffe000200a68:	02013403          	ld	s0,32(sp)
ffffffe000200a6c:	03010113          	addi	sp,sp,48
ffffffe000200a70:	00008067          	ret

ffffffe000200a74 <alloc_page>:

void *alloc_page() {
ffffffe000200a74:	ff010113          	addi	sp,sp,-16
ffffffe000200a78:	00113423          	sd	ra,8(sp)
ffffffe000200a7c:	00813023          	sd	s0,0(sp)
ffffffe000200a80:	01010413          	addi	s0,sp,16
    return alloc_pages(1);
ffffffe000200a84:	00100513          	li	a0,1
ffffffe000200a88:	f95ff0ef          	jal	ffffffe000200a1c <alloc_pages>
ffffffe000200a8c:	00050793          	mv	a5,a0
}
ffffffe000200a90:	00078513          	mv	a0,a5
ffffffe000200a94:	00813083          	ld	ra,8(sp)
ffffffe000200a98:	00013403          	ld	s0,0(sp)
ffffffe000200a9c:	01010113          	addi	sp,sp,16
ffffffe000200aa0:	00008067          	ret

ffffffe000200aa4 <free_pages>:

void free_pages(void *va) {
ffffffe000200aa4:	fe010113          	addi	sp,sp,-32
ffffffe000200aa8:	00113c23          	sd	ra,24(sp)
ffffffe000200aac:	00813823          	sd	s0,16(sp)
ffffffe000200ab0:	02010413          	addi	s0,sp,32
ffffffe000200ab4:	fea43423          	sd	a0,-24(s0)
    buddy_free(PHYS2PFN(VA2PA((uint64_t)va)));
ffffffe000200ab8:	fe843703          	ld	a4,-24(s0)
ffffffe000200abc:	00100793          	li	a5,1
ffffffe000200ac0:	02579793          	slli	a5,a5,0x25
ffffffe000200ac4:	00f707b3          	add	a5,a4,a5
ffffffe000200ac8:	00c7d793          	srli	a5,a5,0xc
ffffffe000200acc:	00078513          	mv	a0,a5
ffffffe000200ad0:	be1ff0ef          	jal	ffffffe0002006b0 <buddy_free>
}
ffffffe000200ad4:	00000013          	nop
ffffffe000200ad8:	01813083          	ld	ra,24(sp)
ffffffe000200adc:	01013403          	ld	s0,16(sp)
ffffffe000200ae0:	02010113          	addi	sp,sp,32
ffffffe000200ae4:	00008067          	ret

ffffffe000200ae8 <kalloc>:

void *kalloc() {
ffffffe000200ae8:	ff010113          	addi	sp,sp,-16
ffffffe000200aec:	00113423          	sd	ra,8(sp)
ffffffe000200af0:	00813023          	sd	s0,0(sp)
ffffffe000200af4:	01010413          	addi	s0,sp,16
    // r = kmem.freelist;
    // kmem.freelist = r->next;
    
    // memset((void *)r, 0x0, PGSIZE);
    // return (void *)r;
    return alloc_page();
ffffffe000200af8:	f7dff0ef          	jal	ffffffe000200a74 <alloc_page>
ffffffe000200afc:	00050793          	mv	a5,a0
}
ffffffe000200b00:	00078513          	mv	a0,a5
ffffffe000200b04:	00813083          	ld	ra,8(sp)
ffffffe000200b08:	00013403          	ld	s0,0(sp)
ffffffe000200b0c:	01010113          	addi	sp,sp,16
ffffffe000200b10:	00008067          	ret

ffffffe000200b14 <kfree>:

void kfree(void *addr) {
ffffffe000200b14:	fe010113          	addi	sp,sp,-32
ffffffe000200b18:	00113c23          	sd	ra,24(sp)
ffffffe000200b1c:	00813823          	sd	s0,16(sp)
ffffffe000200b20:	02010413          	addi	s0,sp,32
ffffffe000200b24:	fea43423          	sd	a0,-24(s0)
    // memset(addr, 0x0, (uint64_t)PGSIZE);

    // r = (struct run *)addr;
    // r->next = kmem.freelist;
    // kmem.freelist = r;
    free_pages(addr);
ffffffe000200b28:	fe843503          	ld	a0,-24(s0)
ffffffe000200b2c:	f79ff0ef          	jal	ffffffe000200aa4 <free_pages>

    return;
ffffffe000200b30:	00000013          	nop
}
ffffffe000200b34:	01813083          	ld	ra,24(sp)
ffffffe000200b38:	01013403          	ld	s0,16(sp)
ffffffe000200b3c:	02010113          	addi	sp,sp,32
ffffffe000200b40:	00008067          	ret

ffffffe000200b44 <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe000200b44:	fd010113          	addi	sp,sp,-48
ffffffe000200b48:	02113423          	sd	ra,40(sp)
ffffffe000200b4c:	02813023          	sd	s0,32(sp)
ffffffe000200b50:	03010413          	addi	s0,sp,48
ffffffe000200b54:	fca43c23          	sd	a0,-40(s0)
ffffffe000200b58:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe000200b5c:	fd843703          	ld	a4,-40(s0)
ffffffe000200b60:	000017b7          	lui	a5,0x1
ffffffe000200b64:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200b68:	00f70733          	add	a4,a4,a5
ffffffe000200b6c:	fffff7b7          	lui	a5,0xfffff
ffffffe000200b70:	00f777b3          	and	a5,a4,a5
ffffffe000200b74:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200b78:	01c0006f          	j	ffffffe000200b94 <kfreerange+0x50>
        kfree((void *)addr);
ffffffe000200b7c:	fe843503          	ld	a0,-24(s0)
ffffffe000200b80:	f95ff0ef          	jal	ffffffe000200b14 <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200b84:	fe843703          	ld	a4,-24(s0)
ffffffe000200b88:	000017b7          	lui	a5,0x1
ffffffe000200b8c:	00f707b3          	add	a5,a4,a5
ffffffe000200b90:	fef43423          	sd	a5,-24(s0)
ffffffe000200b94:	fe843703          	ld	a4,-24(s0)
ffffffe000200b98:	000017b7          	lui	a5,0x1
ffffffe000200b9c:	00f70733          	add	a4,a4,a5
ffffffe000200ba0:	fd043783          	ld	a5,-48(s0)
ffffffe000200ba4:	fce7fce3          	bgeu	a5,a4,ffffffe000200b7c <kfreerange+0x38>
    }
}
ffffffe000200ba8:	00000013          	nop
ffffffe000200bac:	00000013          	nop
ffffffe000200bb0:	02813083          	ld	ra,40(sp)
ffffffe000200bb4:	02013403          	ld	s0,32(sp)
ffffffe000200bb8:	03010113          	addi	sp,sp,48
ffffffe000200bbc:	00008067          	ret

ffffffe000200bc0 <mm_init>:

void mm_init(void) {
ffffffe000200bc0:	ff010113          	addi	sp,sp,-16
ffffffe000200bc4:	00113423          	sd	ra,8(sp)
ffffffe000200bc8:	00813023          	sd	s0,0(sp)
ffffffe000200bcc:	01010413          	addi	s0,sp,16
    // kfreerange(_ekernel, (char *)PHY_END+PA2VA_OFFSET);
    buddy_init();
ffffffe000200bd0:	935ff0ef          	jal	ffffffe000200504 <buddy_init>
    printk("...mm_init done!\n");
ffffffe000200bd4:	00003517          	auipc	a0,0x3
ffffffe000200bd8:	49450513          	addi	a0,a0,1172 # ffffffe000204068 <_srodata+0x68>
ffffffe000200bdc:	685020ef          	jal	ffffffe000203a60 <printk>
}
ffffffe000200be0:	00000013          	nop
ffffffe000200be4:	00813083          	ld	ra,8(sp)
ffffffe000200be8:	00013403          	ld	s0,0(sp)
ffffffe000200bec:	01010113          	addi	sp,sp,16
ffffffe000200bf0:	00008067          	ret

ffffffe000200bf4 <r_sstatus>:
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

static inline uint64_t r_sstatus() {
ffffffe000200bf4:	fe010113          	addi	sp,sp,-32
ffffffe000200bf8:	00813c23          	sd	s0,24(sp)
ffffffe000200bfc:	02010413          	addi	s0,sp,32
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
ffffffe000200c00:	100027f3          	csrr	a5,sstatus
ffffffe000200c04:	fef43423          	sd	a5,-24(s0)
    return x;
ffffffe000200c08:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200c0c:	00078513          	mv	a0,a5
ffffffe000200c10:	01813403          	ld	s0,24(sp)
ffffffe000200c14:	02010113          	addi	sp,sp,32
ffffffe000200c18:	00008067          	ret

ffffffe000200c1c <load_program>:
 * @task: 目标进程的 task_struct
 *
 * 从 _sramdisk 读取 ELF 文件，解析 Program Headers，
 * 将所有 PT_LOAD 类型的 segment 加载到用户空间
 */
void load_program(struct task_struct *task) {
ffffffe000200c1c:	f8010113          	addi	sp,sp,-128
ffffffe000200c20:	06113c23          	sd	ra,120(sp)
ffffffe000200c24:	06813823          	sd	s0,112(sp)
ffffffe000200c28:	08010413          	addi	s0,sp,128
ffffffe000200c2c:	f8a43423          	sd	a0,-120(s0)
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200c30:	00005797          	auipc	a5,0x5
ffffffe000200c34:	3d078793          	addi	a5,a5,976 # ffffffe000206000 <_sramdisk>
ffffffe000200c38:	fcf43c23          	sd	a5,-40(s0)

    // 验证 ELF magic number
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
ffffffe000200c3c:	fd843783          	ld	a5,-40(s0)
ffffffe000200c40:	0007c783          	lbu	a5,0(a5)
ffffffe000200c44:	00078713          	mv	a4,a5
ffffffe000200c48:	07f00793          	li	a5,127
ffffffe000200c4c:	04f71063          	bne	a4,a5,ffffffe000200c8c <load_program+0x70>
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
ffffffe000200c50:	fd843783          	ld	a5,-40(s0)
ffffffe000200c54:	0017c783          	lbu	a5,1(a5)
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
ffffffe000200c58:	00078713          	mv	a4,a5
ffffffe000200c5c:	04500793          	li	a5,69
ffffffe000200c60:	02f71663          	bne	a4,a5,ffffffe000200c8c <load_program+0x70>
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
ffffffe000200c64:	fd843783          	ld	a5,-40(s0)
ffffffe000200c68:	0027c783          	lbu	a5,2(a5)
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
ffffffe000200c6c:	00078713          	mv	a4,a5
ffffffe000200c70:	04c00793          	li	a5,76
ffffffe000200c74:	00f71c63          	bne	a4,a5,ffffffe000200c8c <load_program+0x70>
        ehdr->e_ident[EI_MAG3] != ELFMAG3) {
ffffffe000200c78:	fd843783          	ld	a5,-40(s0)
ffffffe000200c7c:	0037c783          	lbu	a5,3(a5)
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
ffffffe000200c80:	00078713          	mv	a4,a5
ffffffe000200c84:	04600793          	li	a5,70
ffffffe000200c88:	00f70a63          	beq	a4,a5,ffffffe000200c9c <load_program+0x80>
        printk("[load_program] Invalid ELF file!\n");
ffffffe000200c8c:	00003517          	auipc	a0,0x3
ffffffe000200c90:	3f450513          	addi	a0,a0,1012 # ffffffe000204080 <_srodata+0x80>
ffffffe000200c94:	5cd020ef          	jal	ffffffe000203a60 <printk>
        return;
ffffffe000200c98:	1f80006f          	j	ffffffe000200e90 <load_program+0x274>
    }

    // 获取 Program Header 数组
    Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200c9c:	fd843783          	ld	a5,-40(s0)
ffffffe000200ca0:	0207b703          	ld	a4,32(a5)
ffffffe000200ca4:	00005797          	auipc	a5,0x5
ffffffe000200ca8:	35c78793          	addi	a5,a5,860 # ffffffe000206000 <_sramdisk>
ffffffe000200cac:	00f707b3          	add	a5,a4,a5
ffffffe000200cb0:	fcf43823          	sd	a5,-48(s0)

    // 遍历所有 Program Headers
    for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200cb4:	fe042623          	sw	zero,-20(s0)
ffffffe000200cb8:	1b00006f          	j	ffffffe000200e68 <load_program+0x24c>
        Elf64_Phdr *phdr = &phdrs[i];
ffffffe000200cbc:	fec42703          	lw	a4,-20(s0)
ffffffe000200cc0:	00070793          	mv	a5,a4
ffffffe000200cc4:	00379793          	slli	a5,a5,0x3
ffffffe000200cc8:	40e787b3          	sub	a5,a5,a4
ffffffe000200ccc:	00379793          	slli	a5,a5,0x3
ffffffe000200cd0:	00078713          	mv	a4,a5
ffffffe000200cd4:	fd043783          	ld	a5,-48(s0)
ffffffe000200cd8:	00e787b3          	add	a5,a5,a4
ffffffe000200cdc:	fcf43423          	sd	a5,-56(s0)

        // 只加载 PT_LOAD 类型的 segment
        if (phdr->p_type == PT_LOAD) {
ffffffe000200ce0:	fc843783          	ld	a5,-56(s0)
ffffffe000200ce4:	0007a783          	lw	a5,0(a5)
ffffffe000200ce8:	00078713          	mv	a4,a5
ffffffe000200cec:	00100793          	li	a5,1
ffffffe000200cf0:	16f71663          	bne	a4,a5,ffffffe000200e5c <load_program+0x240>
            // 计算需要的页数（按 p_memsz，因为内存中可能比文件中大）
            // p_vaddr 可能不是页对齐的，需要向下对齐到页边界
            uint64_t va_start = phdr->p_vaddr;
ffffffe000200cf4:	fc843783          	ld	a5,-56(s0)
ffffffe000200cf8:	0107b783          	ld	a5,16(a5)
ffffffe000200cfc:	fcf43023          	sd	a5,-64(s0)
            uint64_t va_end = phdr->p_vaddr + phdr->p_memsz;
ffffffe000200d00:	fc843783          	ld	a5,-56(s0)
ffffffe000200d04:	0107b703          	ld	a4,16(a5)
ffffffe000200d08:	fc843783          	ld	a5,-56(s0)
ffffffe000200d0c:	0287b783          	ld	a5,40(a5)
ffffffe000200d10:	00f707b3          	add	a5,a4,a5
ffffffe000200d14:	faf43c23          	sd	a5,-72(s0)
            uint64_t va_start_aligned = PGROUNDDOWN(va_start);
ffffffe000200d18:	fc043703          	ld	a4,-64(s0)
ffffffe000200d1c:	fffff7b7          	lui	a5,0xfffff
ffffffe000200d20:	00f777b3          	and	a5,a4,a5
ffffffe000200d24:	faf43823          	sd	a5,-80(s0)
            uint64_t va_end_aligned = PGROUNDUP(va_end);
ffffffe000200d28:	fb843703          	ld	a4,-72(s0)
ffffffe000200d2c:	000017b7          	lui	a5,0x1
ffffffe000200d30:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200d34:	00f70733          	add	a4,a4,a5
ffffffe000200d38:	fffff7b7          	lui	a5,0xfffff
ffffffe000200d3c:	00f777b3          	and	a5,a4,a5
ffffffe000200d40:	faf43423          	sd	a5,-88(s0)
            uint64_t segment_pages = (va_end_aligned - va_start_aligned) / PGSIZE;
ffffffe000200d44:	fa843703          	ld	a4,-88(s0)
ffffffe000200d48:	fb043783          	ld	a5,-80(s0)
ffffffe000200d4c:	40f707b3          	sub	a5,a4,a5
ffffffe000200d50:	00c7d793          	srli	a5,a5,0xc
ffffffe000200d54:	faf43023          	sd	a5,-96(s0)

            // 分配物理页
            void *segment_mem = alloc_pages(segment_pages);
ffffffe000200d58:	fa043503          	ld	a0,-96(s0)
ffffffe000200d5c:	cc1ff0ef          	jal	ffffffe000200a1c <alloc_pages>
ffffffe000200d60:	f8a43c23          	sd	a0,-104(s0)

            // 清零整个分配的内存
            memset(segment_mem, 0, segment_pages * PGSIZE);
ffffffe000200d64:	fa043783          	ld	a5,-96(s0)
ffffffe000200d68:	00c79793          	slli	a5,a5,0xc
ffffffe000200d6c:	00078613          	mv	a2,a5
ffffffe000200d70:	00000593          	li	a1,0
ffffffe000200d74:	f9843503          	ld	a0,-104(s0)
ffffffe000200d78:	609020ef          	jal	ffffffe000203b80 <memset>

            // 计算在页内的偏移
            uint64_t offset_in_page = va_start - va_start_aligned;
ffffffe000200d7c:	fc043703          	ld	a4,-64(s0)
ffffffe000200d80:	fb043783          	ld	a5,-80(s0)
ffffffe000200d84:	40f707b3          	sub	a5,a4,a5
ffffffe000200d88:	f8f43823          	sd	a5,-112(s0)

            // 从 ELF 文件中拷贝数据到分配的内存
            // 注意：只拷贝 p_filesz 大小的数据，剩余部分（.bss）已经被 memset 清零
            memcpy((char*)segment_mem + offset_in_page,
ffffffe000200d8c:	f9843703          	ld	a4,-104(s0)
ffffffe000200d90:	f9043783          	ld	a5,-112(s0)
ffffffe000200d94:	00f706b3          	add	a3,a4,a5
                   _sramdisk + phdr->p_offset,
ffffffe000200d98:	fc843783          	ld	a5,-56(s0)
ffffffe000200d9c:	0087b703          	ld	a4,8(a5) # fffffffffffff008 <VM_END+0xfffff008>
            memcpy((char*)segment_mem + offset_in_page,
ffffffe000200da0:	00005797          	auipc	a5,0x5
ffffffe000200da4:	26078793          	addi	a5,a5,608 # ffffffe000206000 <_sramdisk>
ffffffe000200da8:	00f70733          	add	a4,a4,a5
ffffffe000200dac:	fc843783          	ld	a5,-56(s0)
ffffffe000200db0:	0207b783          	ld	a5,32(a5)
ffffffe000200db4:	00078613          	mv	a2,a5
ffffffe000200db8:	00070593          	mv	a1,a4
ffffffe000200dbc:	00068513          	mv	a0,a3
ffffffe000200dc0:	631020ef          	jal	ffffffe000203bf0 <memcpy>
                   phdr->p_filesz);

            // 设置权限标志
            uint64_t perm = PTE_V | PTE_U;  // Valid + User
ffffffe000200dc4:	01100793          	li	a5,17
ffffffe000200dc8:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_R) perm |= PTE_R;  // Readable
ffffffe000200dcc:	fc843783          	ld	a5,-56(s0)
ffffffe000200dd0:	0047a783          	lw	a5,4(a5)
ffffffe000200dd4:	0047f793          	andi	a5,a5,4
ffffffe000200dd8:	0007879b          	sext.w	a5,a5
ffffffe000200ddc:	00078863          	beqz	a5,ffffffe000200dec <load_program+0x1d0>
ffffffe000200de0:	fe043783          	ld	a5,-32(s0)
ffffffe000200de4:	0027e793          	ori	a5,a5,2
ffffffe000200de8:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_W) perm |= PTE_W;  // Writable
ffffffe000200dec:	fc843783          	ld	a5,-56(s0)
ffffffe000200df0:	0047a783          	lw	a5,4(a5)
ffffffe000200df4:	0027f793          	andi	a5,a5,2
ffffffe000200df8:	0007879b          	sext.w	a5,a5
ffffffe000200dfc:	00078863          	beqz	a5,ffffffe000200e0c <load_program+0x1f0>
ffffffe000200e00:	fe043783          	ld	a5,-32(s0)
ffffffe000200e04:	0047e793          	ori	a5,a5,4
ffffffe000200e08:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_X) perm |= PTE_X;  // Executable
ffffffe000200e0c:	fc843783          	ld	a5,-56(s0)
ffffffe000200e10:	0047a783          	lw	a5,4(a5)
ffffffe000200e14:	0017f793          	andi	a5,a5,1
ffffffe000200e18:	0007879b          	sext.w	a5,a5
ffffffe000200e1c:	00078863          	beqz	a5,ffffffe000200e2c <load_program+0x210>
ffffffe000200e20:	fe043783          	ld	a5,-32(s0)
ffffffe000200e24:	0087e793          	ori	a5,a5,8
ffffffe000200e28:	fef43023          	sd	a5,-32(s0)

            // 建立虚拟地址到物理地址的映射
            create_mapping(task->pgd,
ffffffe000200e2c:	f8843783          	ld	a5,-120(s0)
ffffffe000200e30:	0a87b503          	ld	a0,168(a5)
                          va_start_aligned,
                          (uint64_t)segment_mem - PA2VA_OFFSET,  // 物理地址
ffffffe000200e34:	f9843703          	ld	a4,-104(s0)
            create_mapping(task->pgd,
ffffffe000200e38:	04100793          	li	a5,65
ffffffe000200e3c:	01f79793          	slli	a5,a5,0x1f
ffffffe000200e40:	00f70633          	add	a2,a4,a5
ffffffe000200e44:	fa043783          	ld	a5,-96(s0)
ffffffe000200e48:	00c79793          	slli	a5,a5,0xc
ffffffe000200e4c:	fe043703          	ld	a4,-32(s0)
ffffffe000200e50:	00078693          	mv	a3,a5
ffffffe000200e54:	fb043583          	ld	a1,-80(s0)
ffffffe000200e58:	095010ef          	jal	ffffffe0002026ec <create_mapping>
    for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200e5c:	fec42783          	lw	a5,-20(s0)
ffffffe000200e60:	0017879b          	addiw	a5,a5,1
ffffffe000200e64:	fef42623          	sw	a5,-20(s0)
ffffffe000200e68:	fd843783          	ld	a5,-40(s0)
ffffffe000200e6c:	0387d783          	lhu	a5,56(a5)
ffffffe000200e70:	0007871b          	sext.w	a4,a5
ffffffe000200e74:	fec42783          	lw	a5,-20(s0)
ffffffe000200e78:	0007879b          	sext.w	a5,a5
ffffffe000200e7c:	e4e7c0e3          	blt	a5,a4,ffffffe000200cbc <load_program+0xa0>
                          perm);
        }
    }

    // 设置程序入口点
    task->thread.sepc = ehdr->e_entry;
ffffffe000200e80:	fd843783          	ld	a5,-40(s0)
ffffffe000200e84:	0187b703          	ld	a4,24(a5)
ffffffe000200e88:	f8843783          	ld	a5,-120(s0)
ffffffe000200e8c:	08e7b823          	sd	a4,144(a5)
}
ffffffe000200e90:	07813083          	ld	ra,120(sp)
ffffffe000200e94:	07013403          	ld	s0,112(sp)
ffffffe000200e98:	08010113          	addi	sp,sp,128
ffffffe000200e9c:	00008067          	ret

ffffffe000200ea0 <task_init>:

void task_init() {
ffffffe000200ea0:	f9010113          	addi	sp,sp,-112
ffffffe000200ea4:	06113423          	sd	ra,104(sp)
ffffffe000200ea8:	06813023          	sd	s0,96(sp)
ffffffe000200eac:	04913c23          	sd	s1,88(sp)
ffffffe000200eb0:	07010413          	addi	s0,sp,112
    srand(2024);
ffffffe000200eb4:	7e800513          	li	a0,2024
ffffffe000200eb8:	429020ef          	jal	ffffffe000203ae0 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
ffffffe000200ebc:	c2dff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000200ec0:	00050713          	mv	a4,a0
ffffffe000200ec4:	00009797          	auipc	a5,0x9
ffffffe000200ec8:	14478793          	addi	a5,a5,324 # ffffffe00020a008 <idle>
ffffffe000200ecc:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
ffffffe000200ed0:	00009797          	auipc	a5,0x9
ffffffe000200ed4:	13878793          	addi	a5,a5,312 # ffffffe00020a008 <idle>
ffffffe000200ed8:	0007b783          	ld	a5,0(a5)
ffffffe000200edc:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200ee0:	00009797          	auipc	a5,0x9
ffffffe000200ee4:	12878793          	addi	a5,a5,296 # ffffffe00020a008 <idle>
ffffffe000200ee8:	0007b783          	ld	a5,0(a5)
ffffffe000200eec:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ef0:	00009797          	auipc	a5,0x9
ffffffe000200ef4:	11878793          	addi	a5,a5,280 # ffffffe00020a008 <idle>
ffffffe000200ef8:	0007b783          	ld	a5,0(a5)
ffffffe000200efc:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200f00:	00009797          	auipc	a5,0x9
ffffffe000200f04:	10878793          	addi	a5,a5,264 # ffffffe00020a008 <idle>
ffffffe000200f08:	0007b783          	ld	a5,0(a5)
ffffffe000200f0c:	0007bc23          	sd	zero,24(a5)
    current = idle;
ffffffe000200f10:	00009797          	auipc	a5,0x9
ffffffe000200f14:	0f878793          	addi	a5,a5,248 # ffffffe00020a008 <idle>
ffffffe000200f18:	0007b703          	ld	a4,0(a5)
ffffffe000200f1c:	00009797          	auipc	a5,0x9
ffffffe000200f20:	0f478793          	addi	a5,a5,244 # ffffffe00020a010 <current>
ffffffe000200f24:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200f28:	00009797          	auipc	a5,0x9
ffffffe000200f2c:	0e078793          	addi	a5,a5,224 # ffffffe00020a008 <idle>
ffffffe000200f30:	0007b703          	ld	a4,0(a5)
ffffffe000200f34:	00009797          	auipc	a5,0x9
ffffffe000200f38:	0fc78793          	addi	a5,a5,252 # ffffffe00020a030 <task>
ffffffe000200f3c:	00e7b023          	sd	a4,0(a5)

    //printk(RED"There are %d tasks now.\n" RESET, nr_tasks);

    for(int i = 1; i < nr_tasks; i++){
ffffffe000200f40:	00100793          	li	a5,1
ffffffe000200f44:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f48:	4000006f          	j	ffffffe000201348 <task_init+0x4a8>
        task[i] = (struct task_struct*)kalloc();
ffffffe000200f4c:	b9dff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000200f50:	00050693          	mv	a3,a0
ffffffe000200f54:	00009717          	auipc	a4,0x9
ffffffe000200f58:	0dc70713          	addi	a4,a4,220 # ffffffe00020a030 <task>
ffffffe000200f5c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f60:	00379793          	slli	a5,a5,0x3
ffffffe000200f64:	00f707b3          	add	a5,a4,a5
ffffffe000200f68:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe000200f6c:	00009717          	auipc	a4,0x9
ffffffe000200f70:	0c470713          	addi	a4,a4,196 # ffffffe00020a030 <task>
ffffffe000200f74:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f78:	00379793          	slli	a5,a5,0x3
ffffffe000200f7c:	00f707b3          	add	a5,a4,a5
ffffffe000200f80:	0007b783          	ld	a5,0(a5)
ffffffe000200f84:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe000200f88:	00009717          	auipc	a4,0x9
ffffffe000200f8c:	0a870713          	addi	a4,a4,168 # ffffffe00020a030 <task>
ffffffe000200f90:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f94:	00379793          	slli	a5,a5,0x3
ffffffe000200f98:	00f707b3          	add	a5,a4,a5
ffffffe000200f9c:	0007b783          	ld	a5,0(a5)
ffffffe000200fa0:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000200fa4:	381020ef          	jal	ffffffe000203b24 <rand>
ffffffe000200fa8:	00050793          	mv	a5,a0
ffffffe000200fac:	00078713          	mv	a4,a5
ffffffe000200fb0:	00a00793          	li	a5,10
ffffffe000200fb4:	02f767bb          	remw	a5,a4,a5
ffffffe000200fb8:	0007879b          	sext.w	a5,a5
ffffffe000200fbc:	0017879b          	addiw	a5,a5,1
ffffffe000200fc0:	0007869b          	sext.w	a3,a5
ffffffe000200fc4:	00009717          	auipc	a4,0x9
ffffffe000200fc8:	06c70713          	addi	a4,a4,108 # ffffffe00020a030 <task>
ffffffe000200fcc:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fd0:	00379793          	slli	a5,a5,0x3
ffffffe000200fd4:	00f707b3          	add	a5,a4,a5
ffffffe000200fd8:	0007b783          	ld	a5,0(a5)
ffffffe000200fdc:	00068713          	mv	a4,a3
ffffffe000200fe0:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe000200fe4:	00009717          	auipc	a4,0x9
ffffffe000200fe8:	04c70713          	addi	a4,a4,76 # ffffffe00020a030 <task>
ffffffe000200fec:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ff0:	00379793          	slli	a5,a5,0x3
ffffffe000200ff4:	00f707b3          	add	a5,a4,a5
ffffffe000200ff8:	0007b783          	ld	a5,0(a5)
ffffffe000200ffc:	fdc42703          	lw	a4,-36(s0)
ffffffe000201000:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
ffffffe000201004:	00009717          	auipc	a4,0x9
ffffffe000201008:	02c70713          	addi	a4,a4,44 # ffffffe00020a030 <task>
ffffffe00020100c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201010:	00379793          	slli	a5,a5,0x3
ffffffe000201014:	00f707b3          	add	a5,a4,a5
ffffffe000201018:	0007b783          	ld	a5,0(a5)
ffffffe00020101c:	fffff717          	auipc	a4,0xfffff
ffffffe000201020:	1c870713          	addi	a4,a4,456 # ffffffe0002001e4 <__dummy>
ffffffe000201024:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201028:	00009717          	auipc	a4,0x9
ffffffe00020102c:	00870713          	addi	a4,a4,8 # ffffffe00020a030 <task>
ffffffe000201030:	fdc42783          	lw	a5,-36(s0)
ffffffe000201034:	00379793          	slli	a5,a5,0x3
ffffffe000201038:	00f707b3          	add	a5,a4,a5
ffffffe00020103c:	0007b783          	ld	a5,0(a5)
ffffffe000201040:	00078693          	mv	a3,a5
ffffffe000201044:	00009717          	auipc	a4,0x9
ffffffe000201048:	fec70713          	addi	a4,a4,-20 # ffffffe00020a030 <task>
ffffffe00020104c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201050:	00379793          	slli	a5,a5,0x3
ffffffe000201054:	00f707b3          	add	a5,a4,a5
ffffffe000201058:	0007b783          	ld	a5,0(a5)
ffffffe00020105c:	00001737          	lui	a4,0x1
ffffffe000201060:	00e68733          	add	a4,a3,a4
ffffffe000201064:	02e7b423          	sd	a4,40(a5)

        // 1. 初始化 sstatus, sscratch (sepc 将在 load_program 中设置)
        task[i]->thread.sscratch = USER_END;  // 用户态栈指针
ffffffe000201068:	00009717          	auipc	a4,0x9
ffffffe00020106c:	fc870713          	addi	a4,a4,-56 # ffffffe00020a030 <task>
ffffffe000201070:	fdc42783          	lw	a5,-36(s0)
ffffffe000201074:	00379793          	slli	a5,a5,0x3
ffffffe000201078:	00f707b3          	add	a5,a4,a5
ffffffe00020107c:	0007b783          	ld	a5,0(a5)
ffffffe000201080:	00100713          	li	a4,1
ffffffe000201084:	02671713          	slli	a4,a4,0x26
ffffffe000201088:	0ae7b023          	sd	a4,160(a5)

        // 配置 sstatus: SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问User页面)
        uint64_t status = r_sstatus();
ffffffe00020108c:	b69ff0ef          	jal	ffffffe000200bf4 <r_sstatus>
ffffffe000201090:	fca43423          	sd	a0,-56(s0)
        status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
ffffffe000201094:	fc843783          	ld	a5,-56(s0)
ffffffe000201098:	eff7f793          	andi	a5,a5,-257
ffffffe00020109c:	fcf43423          	sd	a5,-56(s0)
        status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
ffffffe0002010a0:	fc843703          	ld	a4,-56(s0)
ffffffe0002010a4:	000407b7          	lui	a5,0x40
ffffffe0002010a8:	00f767b3          	or	a5,a4,a5
ffffffe0002010ac:	fcf43423          	sd	a5,-56(s0)
        task[i]->thread.sstatus = status;
ffffffe0002010b0:	00009717          	auipc	a4,0x9
ffffffe0002010b4:	f8070713          	addi	a4,a4,-128 # ffffffe00020a030 <task>
ffffffe0002010b8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010bc:	00379793          	slli	a5,a5,0x3
ffffffe0002010c0:	00f707b3          	add	a5,a4,a5
ffffffe0002010c4:	0007b783          	ld	a5,0(a5) # 40000 <PGSIZE+0x3f000>
ffffffe0002010c8:	fc843703          	ld	a4,-56(s0)
ffffffe0002010cc:	08e7bc23          	sd	a4,152(a5)

        // 2. 创建进程独立页表
        task[i]->pgd = (uint64_t*)kalloc();
ffffffe0002010d0:	00009717          	auipc	a4,0x9
ffffffe0002010d4:	f6070713          	addi	a4,a4,-160 # ffffffe00020a030 <task>
ffffffe0002010d8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010dc:	00379793          	slli	a5,a5,0x3
ffffffe0002010e0:	00f707b3          	add	a5,a4,a5
ffffffe0002010e4:	0007b483          	ld	s1,0(a5)
ffffffe0002010e8:	a01ff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe0002010ec:	00050793          	mv	a5,a0
ffffffe0002010f0:	0af4b423          	sd	a5,168(s1)
        memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表
ffffffe0002010f4:	00009717          	auipc	a4,0x9
ffffffe0002010f8:	f3c70713          	addi	a4,a4,-196 # ffffffe00020a030 <task>
ffffffe0002010fc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201100:	00379793          	slli	a5,a5,0x3
ffffffe000201104:	00f707b3          	add	a5,a4,a5
ffffffe000201108:	0007b783          	ld	a5,0(a5)
ffffffe00020110c:	0a87b783          	ld	a5,168(a5)
ffffffe000201110:	00001637          	lui	a2,0x1
ffffffe000201114:	0000b597          	auipc	a1,0xb
ffffffe000201118:	eec58593          	addi	a1,a1,-276 # ffffffe00020c000 <swapper_pg_dir>
ffffffe00020111c:	00078513          	mv	a0,a5
ffffffe000201120:	2d1020ef          	jal	ffffffe000203bf0 <memcpy>

        // 初始化mm_struct
        task[i]->mm.mmap = NULL;
ffffffe000201124:	00009717          	auipc	a4,0x9
ffffffe000201128:	f0c70713          	addi	a4,a4,-244 # ffffffe00020a030 <task>
ffffffe00020112c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201130:	00379793          	slli	a5,a5,0x3
ffffffe000201134:	00f707b3          	add	a5,a4,a5
ffffffe000201138:	0007b783          	ld	a5,0(a5)
ffffffe00020113c:	0a07b823          	sd	zero,176(a5)

        // 解析ELF,但是只建立VMA，不分配内存，不创建映射
        Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000201140:	00005797          	auipc	a5,0x5
ffffffe000201144:	ec078793          	addi	a5,a5,-320 # ffffffe000206000 <_sramdisk>
ffffffe000201148:	fcf43023          	sd	a5,-64(s0)
        Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe00020114c:	fc043783          	ld	a5,-64(s0)
ffffffe000201150:	0207b703          	ld	a4,32(a5)
ffffffe000201154:	00005797          	auipc	a5,0x5
ffffffe000201158:	eac78793          	addi	a5,a5,-340 # ffffffe000206000 <_sramdisk>
ffffffe00020115c:	00f707b3          	add	a5,a4,a5
ffffffe000201160:	faf43c23          	sd	a5,-72(s0)

        for(int j = 0; j < ehdr->e_phnum; ++j) {
ffffffe000201164:	fc042c23          	sw	zero,-40(s0)
ffffffe000201168:	15c0006f          	j	ffffffe0002012c4 <task_init+0x424>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe00020116c:	fd842703          	lw	a4,-40(s0)
ffffffe000201170:	00070793          	mv	a5,a4
ffffffe000201174:	00379793          	slli	a5,a5,0x3
ffffffe000201178:	40e787b3          	sub	a5,a5,a4
ffffffe00020117c:	00379793          	slli	a5,a5,0x3
ffffffe000201180:	00078713          	mv	a4,a5
ffffffe000201184:	fb843783          	ld	a5,-72(s0)
ffffffe000201188:	00e787b3          	add	a5,a5,a4
ffffffe00020118c:	faf43823          	sd	a5,-80(s0)

            if (phdr->p_type == PT_LOAD) {
ffffffe000201190:	fb043783          	ld	a5,-80(s0)
ffffffe000201194:	0007a783          	lw	a5,0(a5)
ffffffe000201198:	00078713          	mv	a4,a5
ffffffe00020119c:	00100793          	li	a5,1
ffffffe0002011a0:	10f71c63          	bne	a4,a5,ffffffe0002012b8 <task_init+0x418>
                //计算权限标志
                uint64_t flags = 0;
ffffffe0002011a4:	fc043823          	sd	zero,-48(s0)
                if(phdr->p_flags & PF_R) flags |= VM_READ;
ffffffe0002011a8:	fb043783          	ld	a5,-80(s0)
ffffffe0002011ac:	0047a783          	lw	a5,4(a5)
ffffffe0002011b0:	0047f793          	andi	a5,a5,4
ffffffe0002011b4:	0007879b          	sext.w	a5,a5
ffffffe0002011b8:	00078863          	beqz	a5,ffffffe0002011c8 <task_init+0x328>
ffffffe0002011bc:	fd043783          	ld	a5,-48(s0)
ffffffe0002011c0:	0027e793          	ori	a5,a5,2
ffffffe0002011c4:	fcf43823          	sd	a5,-48(s0)
                if(phdr->p_flags & PF_W) flags |= VM_WRITE;
ffffffe0002011c8:	fb043783          	ld	a5,-80(s0)
ffffffe0002011cc:	0047a783          	lw	a5,4(a5)
ffffffe0002011d0:	0027f793          	andi	a5,a5,2
ffffffe0002011d4:	0007879b          	sext.w	a5,a5
ffffffe0002011d8:	00078863          	beqz	a5,ffffffe0002011e8 <task_init+0x348>
ffffffe0002011dc:	fd043783          	ld	a5,-48(s0)
ffffffe0002011e0:	0047e793          	ori	a5,a5,4
ffffffe0002011e4:	fcf43823          	sd	a5,-48(s0)
                if(phdr->p_flags & PF_X) flags |= VM_EXEC;
ffffffe0002011e8:	fb043783          	ld	a5,-80(s0)
ffffffe0002011ec:	0047a783          	lw	a5,4(a5)
ffffffe0002011f0:	0017f793          	andi	a5,a5,1
ffffffe0002011f4:	0007879b          	sext.w	a5,a5
ffffffe0002011f8:	00078863          	beqz	a5,ffffffe000201208 <task_init+0x368>
ffffffe0002011fc:	fd043783          	ld	a5,-48(s0)
ffffffe000201200:	0087e793          	ori	a5,a5,8
ffffffe000201204:	fcf43823          	sd	a5,-48(s0)

                // 处理非页对齐的情况
                uint64_t va_start = PGROUNDDOWN(phdr->p_vaddr);
ffffffe000201208:	fb043783          	ld	a5,-80(s0)
ffffffe00020120c:	0107b703          	ld	a4,16(a5)
ffffffe000201210:	fffff7b7          	lui	a5,0xfffff
ffffffe000201214:	00f777b3          	and	a5,a4,a5
ffffffe000201218:	faf43423          	sd	a5,-88(s0)
                uint64_t va_end = PGROUNDUP(phdr->p_vaddr + phdr->p_memsz);
ffffffe00020121c:	fb043783          	ld	a5,-80(s0)
ffffffe000201220:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201224:	fb043783          	ld	a5,-80(s0)
ffffffe000201228:	0287b783          	ld	a5,40(a5)
ffffffe00020122c:	00f70733          	add	a4,a4,a5
ffffffe000201230:	000017b7          	lui	a5,0x1
ffffffe000201234:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201238:	00f70733          	add	a4,a4,a5
ffffffe00020123c:	fffff7b7          	lui	a5,0xfffff
ffffffe000201240:	00f777b3          	and	a5,a4,a5
ffffffe000201244:	faf43023          	sd	a5,-96(s0)
                uint64_t map_size = va_end - va_start;
ffffffe000201248:	fa043703          	ld	a4,-96(s0)
ffffffe00020124c:	fa843783          	ld	a5,-88(s0)
ffffffe000201250:	40f707b3          	sub	a5,a4,a5
ffffffe000201254:	f8f43c23          	sd	a5,-104(s0)

                // 计算页内偏移
                uint64_t offset_in_page = phdr->p_vaddr - va_start;
ffffffe000201258:	fb043783          	ld	a5,-80(s0)
ffffffe00020125c:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201260:	fa843783          	ld	a5,-88(s0)
ffffffe000201264:	40f707b3          	sub	a5,a4,a5
ffffffe000201268:	f8f43823          	sd	a5,-112(s0)

                // 建立VMA记录
                // vm_start 是页对齐的起始地址
                // vm_pgoff 需要减去页内偏移，这样 file_offset 计算才正确
                do_mmap(&task[i]->mm,
ffffffe00020126c:	00009717          	auipc	a4,0x9
ffffffe000201270:	dc470713          	addi	a4,a4,-572 # ffffffe00020a030 <task>
ffffffe000201274:	fdc42783          	lw	a5,-36(s0)
ffffffe000201278:	00379793          	slli	a5,a5,0x3
ffffffe00020127c:	00f707b3          	add	a5,a4,a5
ffffffe000201280:	0007b783          	ld	a5,0(a5)
ffffffe000201284:	0b078513          	addi	a0,a5,176
                        va_start,                           // 页对齐的起始虚拟地址
                        map_size,                           // 页对齐后的内存大小
                        phdr->p_offset - offset_in_page,    // 调整后的文件偏移
ffffffe000201288:	fb043783          	ld	a5,-80(s0)
ffffffe00020128c:	0087b703          	ld	a4,8(a5)
                do_mmap(&task[i]->mm,
ffffffe000201290:	f9043783          	ld	a5,-112(s0)
ffffffe000201294:	40f706b3          	sub	a3,a4,a5
                        phdr->p_filesz + offset_in_page,    // 调整后的文件大小
ffffffe000201298:	fb043783          	ld	a5,-80(s0)
ffffffe00020129c:	0207b703          	ld	a4,32(a5)
                do_mmap(&task[i]->mm,
ffffffe0002012a0:	f9043783          	ld	a5,-112(s0)
ffffffe0002012a4:	00f70733          	add	a4,a4,a5
ffffffe0002012a8:	fd043783          	ld	a5,-48(s0)
ffffffe0002012ac:	f9843603          	ld	a2,-104(s0)
ffffffe0002012b0:	fa843583          	ld	a1,-88(s0)
ffffffe0002012b4:	01d000ef          	jal	ffffffe000201ad0 <do_mmap>
        for(int j = 0; j < ehdr->e_phnum; ++j) {
ffffffe0002012b8:	fd842783          	lw	a5,-40(s0)
ffffffe0002012bc:	0017879b          	addiw	a5,a5,1
ffffffe0002012c0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002012c4:	fc043783          	ld	a5,-64(s0)
ffffffe0002012c8:	0387d783          	lhu	a5,56(a5)
ffffffe0002012cc:	0007871b          	sext.w	a4,a5
ffffffe0002012d0:	fd842783          	lw	a5,-40(s0)
ffffffe0002012d4:	0007879b          	sext.w	a5,a5
ffffffe0002012d8:	e8e7cae3          	blt	a5,a4,ffffffe00020116c <task_init+0x2cc>
                        flags);
            }
        }
        //为用户栈建立VMA记录(匿名区域)

        do_mmap(&task[i]->mm,
ffffffe0002012dc:	00009717          	auipc	a4,0x9
ffffffe0002012e0:	d5470713          	addi	a4,a4,-684 # ffffffe00020a030 <task>
ffffffe0002012e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002012e8:	00379793          	slli	a5,a5,0x3
ffffffe0002012ec:	00f707b3          	add	a5,a4,a5
ffffffe0002012f0:	0007b783          	ld	a5,0(a5)
ffffffe0002012f4:	0b078513          	addi	a0,a5,176
ffffffe0002012f8:	00700793          	li	a5,7
ffffffe0002012fc:	00000713          	li	a4,0
ffffffe000201300:	00000693          	li	a3,0
ffffffe000201304:	00001637          	lui	a2,0x1
ffffffe000201308:	040005b7          	lui	a1,0x4000
ffffffe00020130c:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe000201310:	00c59593          	slli	a1,a1,0xc
ffffffe000201314:	7bc000ef          	jal	ffffffe000201ad0 <do_mmap>
                PGSIZE,//一页大小
                0,//无文件偏移
                0,//无文件内容
                VM_READ | VM_WRITE | VM_ANON);//可读写、匿名
        //设置程序入口点
        task[i]->thread.sepc = ehdr->e_entry;
ffffffe000201318:	00009717          	auipc	a4,0x9
ffffffe00020131c:	d1870713          	addi	a4,a4,-744 # ffffffe00020a030 <task>
ffffffe000201320:	fdc42783          	lw	a5,-36(s0)
ffffffe000201324:	00379793          	slli	a5,a5,0x3
ffffffe000201328:	00f707b3          	add	a5,a4,a5
ffffffe00020132c:	0007b783          	ld	a5,0(a5)
ffffffe000201330:	fc043703          	ld	a4,-64(s0)
ffffffe000201334:	01873703          	ld	a4,24(a4)
ffffffe000201338:	08e7b823          	sd	a4,144(a5)
    for(int i = 1; i < nr_tasks; i++){
ffffffe00020133c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201340:	0017879b          	addiw	a5,a5,1
ffffffe000201344:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201348:	fdc42703          	lw	a4,-36(s0)
ffffffe00020134c:	00004797          	auipc	a5,0x4
ffffffe000201350:	cc478793          	addi	a5,a5,-828 # ffffffe000205010 <nr_tasks>
ffffffe000201354:	0007b783          	ld	a5,0(a5)
ffffffe000201358:	bef76ae3          	bltu	a4,a5,ffffffe000200f4c <task_init+0xac>
    //     task[i]->thread.sepc = ehdr->e_entry;

    //     //注意不要再调用load_program和alloc用户栈
    // }
    // printk(RED"The sizeof pt_regs is %d\n" RESET, sizeof(struct pt_regs));
    printk(PURPLE"...task_init done!\n2024 ZJU Operating System\n\n" RESET);
ffffffe00020135c:	00003517          	auipc	a0,0x3
ffffffe000201360:	d4c50513          	addi	a0,a0,-692 # ffffffe0002040a8 <_srodata+0xa8>
ffffffe000201364:	6fc020ef          	jal	ffffffe000203a60 <printk>
}
ffffffe000201368:	00000013          	nop
ffffffe00020136c:	06813083          	ld	ra,104(sp)
ffffffe000201370:	06013403          	ld	s0,96(sp)
ffffffe000201374:	05813483          	ld	s1,88(sp)
ffffffe000201378:	07010113          	addi	sp,sp,112
ffffffe00020137c:	00008067          	ret

ffffffe000201380 <do_page_fault>:

void do_page_fault(struct pt_regs *regs) {
ffffffe000201380:	f9010113          	addi	sp,sp,-112
ffffffe000201384:	06113423          	sd	ra,104(sp)
ffffffe000201388:	06813023          	sd	s0,96(sp)
ffffffe00020138c:	07010413          	addi	s0,sp,112
ffffffe000201390:	f8a43c23          	sd	a0,-104(s0)
    * 1. 通过stval获取bad address
    * 2. 通过find_vma查找是否存在合法的VMA中
    * 3. 分配物理页，根据是否匿名决定是否填充数据
    * 4. 建立映射
    */
    uint64_t scause = csr_read(scause);
ffffffe000201394:	142027f3          	csrr	a5,scause
ffffffe000201398:	00078093          	mv	ra,a5
ffffffe00020139c:	00008793          	mv	a5,ra
ffffffe0002013a0:	fcf43c23          	sd	a5,-40(s0)
    uint64_t stval = csr_read(stval); // 出错的虚拟地址
ffffffe0002013a4:	143027f3          	csrr	a5,stval
ffffffe0002013a8:	00078093          	mv	ra,a5
ffffffe0002013ac:	00008793          	mv	a5,ra
ffffffe0002013b0:	fcf43823          	sd	a5,-48(s0)
    uint64_t cause = scause & 0xfff; 
ffffffe0002013b4:	fd843703          	ld	a4,-40(s0)
ffffffe0002013b8:	000017b7          	lui	a5,0x1
ffffffe0002013bc:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002013c0:	00f777b3          	and	a5,a4,a5
ffffffe0002013c4:	fcf43423          	sd	a5,-56(s0)

    struct vm_area_struct *vma = find_vma(&current->mm, stval);
ffffffe0002013c8:	00009797          	auipc	a5,0x9
ffffffe0002013cc:	c4878793          	addi	a5,a5,-952 # ffffffe00020a010 <current>
ffffffe0002013d0:	0007b783          	ld	a5,0(a5)
ffffffe0002013d4:	0b078793          	addi	a5,a5,176
ffffffe0002013d8:	fd043583          	ld	a1,-48(s0)
ffffffe0002013dc:	00078513          	mv	a0,a5
ffffffe0002013e0:	670000ef          	jal	ffffffe000201a50 <find_vma>
ffffffe0002013e4:	fca43023          	sd	a0,-64(s0)
    if(vma == NULL){
ffffffe0002013e8:	fc043783          	ld	a5,-64(s0)
ffffffe0002013ec:	02079463          	bnez	a5,ffffffe000201414 <do_page_fault+0x94>
        printk(RED "[do_page_fault] invalid addr: %lx, sepc: %lx\n" RESET, stval, regs->sepc);
ffffffe0002013f0:	f9843783          	ld	a5,-104(s0)
ffffffe0002013f4:	0f87b783          	ld	a5,248(a5)
ffffffe0002013f8:	00078613          	mv	a2,a5
ffffffe0002013fc:	fd043583          	ld	a1,-48(s0)
ffffffe000201400:	00003517          	auipc	a0,0x3
ffffffe000201404:	ce050513          	addi	a0,a0,-800 # ffffffe0002040e0 <_srodata+0xe0>
ffffffe000201408:	658020ef          	jal	ffffffe000203a60 <printk>
        while(1);
ffffffe00020140c:	00000013          	nop
ffffffe000201410:	ffdff06f          	j	ffffffe00020140c <do_page_fault+0x8c>

    // 检查权限是否合法
    // cause 12: 指令页错误 -> 需要 VM_EXEC
    // cause 13: 读页错误   -> 需要 VM_READ
    // cause 15: 写页错误   -> 需要 VM_WRITE
    if (cause == 12 && !(vma->vm_flags & VM_EXEC)) {
ffffffe000201414:	fc843703          	ld	a4,-56(s0)
ffffffe000201418:	00c00793          	li	a5,12
ffffffe00020141c:	02f71663          	bne	a4,a5,ffffffe000201448 <do_page_fault+0xc8>
ffffffe000201420:	fc043783          	ld	a5,-64(s0)
ffffffe000201424:	0287b783          	ld	a5,40(a5)
ffffffe000201428:	0087f793          	andi	a5,a5,8
ffffffe00020142c:	00079e63          	bnez	a5,ffffffe000201448 <do_page_fault+0xc8>
        printk(RED "[do_page_fault] no exec permission at %lx\n" RESET, stval);
ffffffe000201430:	fd043583          	ld	a1,-48(s0)
ffffffe000201434:	00003517          	auipc	a0,0x3
ffffffe000201438:	ce450513          	addi	a0,a0,-796 # ffffffe000204118 <_srodata+0x118>
ffffffe00020143c:	624020ef          	jal	ffffffe000203a60 <printk>
        while(1);
ffffffe000201440:	00000013          	nop
ffffffe000201444:	ffdff06f          	j	ffffffe000201440 <do_page_fault+0xc0>
    }
    if (cause == 13 && !(vma->vm_flags & VM_READ)) {
ffffffe000201448:	fc843703          	ld	a4,-56(s0)
ffffffe00020144c:	00d00793          	li	a5,13
ffffffe000201450:	02f71663          	bne	a4,a5,ffffffe00020147c <do_page_fault+0xfc>
ffffffe000201454:	fc043783          	ld	a5,-64(s0)
ffffffe000201458:	0287b783          	ld	a5,40(a5)
ffffffe00020145c:	0027f793          	andi	a5,a5,2
ffffffe000201460:	00079e63          	bnez	a5,ffffffe00020147c <do_page_fault+0xfc>
        printk(RED "[do_page_fault] no read permission at %lx\n" RESET, stval);
ffffffe000201464:	fd043583          	ld	a1,-48(s0)
ffffffe000201468:	00003517          	auipc	a0,0x3
ffffffe00020146c:	ce850513          	addi	a0,a0,-792 # ffffffe000204150 <_srodata+0x150>
ffffffe000201470:	5f0020ef          	jal	ffffffe000203a60 <printk>
        while(1);
ffffffe000201474:	00000013          	nop
ffffffe000201478:	ffdff06f          	j	ffffffe000201474 <do_page_fault+0xf4>
    }
    if (cause == 15 && !(vma->vm_flags & VM_WRITE)) {
ffffffe00020147c:	fc843703          	ld	a4,-56(s0)
ffffffe000201480:	00f00793          	li	a5,15
ffffffe000201484:	02f71663          	bne	a4,a5,ffffffe0002014b0 <do_page_fault+0x130>
ffffffe000201488:	fc043783          	ld	a5,-64(s0)
ffffffe00020148c:	0287b783          	ld	a5,40(a5)
ffffffe000201490:	0047f793          	andi	a5,a5,4
ffffffe000201494:	00079e63          	bnez	a5,ffffffe0002014b0 <do_page_fault+0x130>
        printk(RED "[do_page_fault] no write permission at %lx\n" RESET, stval);
ffffffe000201498:	fd043583          	ld	a1,-48(s0)
ffffffe00020149c:	00003517          	auipc	a0,0x3
ffffffe0002014a0:	cec50513          	addi	a0,a0,-788 # ffffffe000204188 <_srodata+0x188>
ffffffe0002014a4:	5bc020ef          	jal	ffffffe000203a60 <printk>
        while(1);
ffffffe0002014a8:	00000013          	nop
ffffffe0002014ac:	ffdff06f          	j	ffffffe0002014a8 <do_page_fault+0x128>
    }

    // 分配物理页
    void *page = alloc_page();
ffffffe0002014b0:	dc4ff0ef          	jal	ffffffe000200a74 <alloc_page>
ffffffe0002014b4:	faa43c23          	sd	a0,-72(s0)
    memset(page, 0, PGSIZE);//清零
ffffffe0002014b8:	00001637          	lui	a2,0x1
ffffffe0002014bc:	00000593          	li	a1,0
ffffffe0002014c0:	fb843503          	ld	a0,-72(s0)
ffffffe0002014c4:	6bc020ef          	jal	ffffffe000203b80 <memset>

    //计算页对齐的虚拟地址
    uint64_t va_aligned = PGROUNDDOWN(stval);
ffffffe0002014c8:	fd043703          	ld	a4,-48(s0)
ffffffe0002014cc:	fffff7b7          	lui	a5,0xfffff
ffffffe0002014d0:	00f777b3          	and	a5,a4,a5
ffffffe0002014d4:	faf43823          	sd	a5,-80(s0)

    //判断是否为匿名区域
    if(vma->vm_flags & VM_ANON){
ffffffe0002014d8:	fc043783          	ld	a5,-64(s0)
ffffffe0002014dc:	0287b783          	ld	a5,40(a5) # fffffffffffff028 <VM_END+0xfffff028>
ffffffe0002014e0:	0017f793          	andi	a5,a5,1
ffffffe0002014e4:	08079863          	bnez	a5,ffffffe000201574 <do_page_fault+0x1f4>
        // - vma->vm_start 对应文件偏移 vma->vm_pgoff
        // - vma->vm_filesz 是文件中实际有数据的大小
        // - (vma->vm_end - vma->vm_start) 是内存大小，可能大于 filesz（.bss 段）

        // 计算当前页在 VMA 中的偏移
        uint64_t page_offset = va_aligned - vma->vm_start;
ffffffe0002014e8:	fc043783          	ld	a5,-64(s0)
ffffffe0002014ec:	0087b783          	ld	a5,8(a5)
ffffffe0002014f0:	fb043703          	ld	a4,-80(s0)
ffffffe0002014f4:	40f707b3          	sub	a5,a4,a5
ffffffe0002014f8:	faf43423          	sd	a5,-88(s0)

        // 计算文件中对应的偏移
        uint64_t file_offset = vma->vm_pgoff + page_offset;
ffffffe0002014fc:	fc043783          	ld	a5,-64(s0)
ffffffe000201500:	0307b783          	ld	a5,48(a5)
ffffffe000201504:	fa843703          	ld	a4,-88(s0)
ffffffe000201508:	00f707b3          	add	a5,a4,a5
ffffffe00020150c:	faf43023          	sd	a5,-96(s0)
        // 计算需要拷贝的数据量
        // case 1: 整页数据都在文件内容范围内
        // case 2: 只有部分数据在文件内容范围内
        // case 3: 完全超出filesz范围（.bss段，全是0，已经memset过）

        if(page_offset < vma->vm_filesz){
ffffffe000201510:	fc043783          	ld	a5,-64(s0)
ffffffe000201514:	0387b783          	ld	a5,56(a5)
ffffffe000201518:	fa843703          	ld	a4,-88(s0)
ffffffe00020151c:	04f77c63          	bgeu	a4,a5,ffffffe000201574 <do_page_fault+0x1f4>
            // 至少有部分数据需要从文件拷贝
            uint64_t copy_size = PGSIZE;
ffffffe000201520:	000017b7          	lui	a5,0x1
ffffffe000201524:	fef43423          	sd	a5,-24(s0)

            // 检查是否超出文件范围
            if(page_offset + PGSIZE > vma->vm_filesz){
ffffffe000201528:	fa843703          	ld	a4,-88(s0)
ffffffe00020152c:	000017b7          	lui	a5,0x1
ffffffe000201530:	00f70733          	add	a4,a4,a5
ffffffe000201534:	fc043783          	ld	a5,-64(s0)
ffffffe000201538:	0387b783          	ld	a5,56(a5) # 1038 <PGSIZE+0x38>
ffffffe00020153c:	00e7fc63          	bgeu	a5,a4,ffffffe000201554 <do_page_fault+0x1d4>
                copy_size = vma->vm_filesz - page_offset;
ffffffe000201540:	fc043783          	ld	a5,-64(s0)
ffffffe000201544:	0387b703          	ld	a4,56(a5)
ffffffe000201548:	fa843783          	ld	a5,-88(s0)
ffffffe00020154c:	40f707b3          	sub	a5,a4,a5
ffffffe000201550:	fef43423          	sd	a5,-24(s0)
            }

            // 从ELF文件拷贝数据
            memcpy(page, _sramdisk + file_offset, copy_size);
ffffffe000201554:	fa043703          	ld	a4,-96(s0)
ffffffe000201558:	00005797          	auipc	a5,0x5
ffffffe00020155c:	aa878793          	addi	a5,a5,-1368 # ffffffe000206000 <_sramdisk>
ffffffe000201560:	00f707b3          	add	a5,a4,a5
ffffffe000201564:	fe843603          	ld	a2,-24(s0)
ffffffe000201568:	00078593          	mv	a1,a5
ffffffe00020156c:	fb843503          	ld	a0,-72(s0)
ffffffe000201570:	680020ef          	jal	ffffffe000203bf0 <memcpy>
    }

    // 计算PTE权限（匿名和非匿名区域都需要执行）
    // 添加 A (Accessed) 和 D (Dirty) 位，避免硬件触发额外的页错误
    // uint64_t perm = PTE_V | PTE_U | PTE_A | PTE_D;
    uint64_t perm = PTE_V | PTE_U;
ffffffe000201574:	01100793          	li	a5,17
ffffffe000201578:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_READ) perm |= PTE_R;
ffffffe00020157c:	fc043783          	ld	a5,-64(s0)
ffffffe000201580:	0287b783          	ld	a5,40(a5)
ffffffe000201584:	0027f793          	andi	a5,a5,2
ffffffe000201588:	00078863          	beqz	a5,ffffffe000201598 <do_page_fault+0x218>
ffffffe00020158c:	fe043783          	ld	a5,-32(s0)
ffffffe000201590:	0027e793          	ori	a5,a5,2
ffffffe000201594:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe000201598:	fc043783          	ld	a5,-64(s0)
ffffffe00020159c:	0287b783          	ld	a5,40(a5)
ffffffe0002015a0:	0047f793          	andi	a5,a5,4
ffffffe0002015a4:	00078863          	beqz	a5,ffffffe0002015b4 <do_page_fault+0x234>
ffffffe0002015a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002015ac:	0047e793          	ori	a5,a5,4
ffffffe0002015b0:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_EXEC) perm |= PTE_X;
ffffffe0002015b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002015b8:	0287b783          	ld	a5,40(a5)
ffffffe0002015bc:	0087f793          	andi	a5,a5,8
ffffffe0002015c0:	00078863          	beqz	a5,ffffffe0002015d0 <do_page_fault+0x250>
ffffffe0002015c4:	fe043783          	ld	a5,-32(s0)
ffffffe0002015c8:	0087e793          	ori	a5,a5,8
ffffffe0002015cc:	fef43023          	sd	a5,-32(s0)

    // 建立映射（匿名和非匿名区域都需要执行）
    create_mapping(current->pgd,
ffffffe0002015d0:	00009797          	auipc	a5,0x9
ffffffe0002015d4:	a4078793          	addi	a5,a5,-1472 # ffffffe00020a010 <current>
ffffffe0002015d8:	0007b783          	ld	a5,0(a5)
ffffffe0002015dc:	0a87b503          	ld	a0,168(a5)
                   va_aligned,
                   (uint64_t)page - PA2VA_OFFSET,  // 物理地址
ffffffe0002015e0:	fb843703          	ld	a4,-72(s0)
    create_mapping(current->pgd,
ffffffe0002015e4:	04100793          	li	a5,65
ffffffe0002015e8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002015ec:	00f707b3          	add	a5,a4,a5
ffffffe0002015f0:	fe043703          	ld	a4,-32(s0)
ffffffe0002015f4:	000016b7          	lui	a3,0x1
ffffffe0002015f8:	00078613          	mv	a2,a5
ffffffe0002015fc:	fb043583          	ld	a1,-80(s0)
ffffffe000201600:	0ec010ef          	jal	ffffffe0002026ec <create_mapping>
                   PGSIZE,
                   perm);

}
ffffffe000201604:	00000013          	nop
ffffffe000201608:	06813083          	ld	ra,104(sp)
ffffffe00020160c:	06013403          	ld	s0,96(sp)
ffffffe000201610:	07010113          	addi	sp,sp,112
ffffffe000201614:	00008067          	ret

ffffffe000201618 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000201618:	fd010113          	addi	sp,sp,-48
ffffffe00020161c:	02113423          	sd	ra,40(sp)
ffffffe000201620:	02813023          	sd	s0,32(sp)
ffffffe000201624:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
ffffffe000201628:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe00020162c:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000201630:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe000201634:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe000201638:	fff00793          	li	a5,-1
ffffffe00020163c:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201640:	fe442783          	lw	a5,-28(s0)
ffffffe000201644:	0007871b          	sext.w	a4,a5
ffffffe000201648:	fff00793          	li	a5,-1
ffffffe00020164c:	00f70e63          	beq	a4,a5,ffffffe000201668 <dummy+0x50>
ffffffe000201650:	00009797          	auipc	a5,0x9
ffffffe000201654:	9c078793          	addi	a5,a5,-1600 # ffffffe00020a010 <current>
ffffffe000201658:	0007b783          	ld	a5,0(a5)
ffffffe00020165c:	0087b703          	ld	a4,8(a5)
ffffffe000201660:	fe442783          	lw	a5,-28(s0)
ffffffe000201664:	fcf70ee3          	beq	a4,a5,ffffffe000201640 <dummy+0x28>
ffffffe000201668:	00009797          	auipc	a5,0x9
ffffffe00020166c:	9a878793          	addi	a5,a5,-1624 # ffffffe00020a010 <current>
ffffffe000201670:	0007b783          	ld	a5,0(a5)
ffffffe000201674:	0087b783          	ld	a5,8(a5)
ffffffe000201678:	fc0784e3          	beqz	a5,ffffffe000201640 <dummy+0x28>
            if (current->counter == 1) {
ffffffe00020167c:	00009797          	auipc	a5,0x9
ffffffe000201680:	99478793          	addi	a5,a5,-1644 # ffffffe00020a010 <current>
ffffffe000201684:	0007b783          	ld	a5,0(a5)
ffffffe000201688:	0087b703          	ld	a4,8(a5)
ffffffe00020168c:	00100793          	li	a5,1
ffffffe000201690:	00f71e63          	bne	a4,a5,ffffffe0002016ac <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe000201694:	00009797          	auipc	a5,0x9
ffffffe000201698:	97c78793          	addi	a5,a5,-1668 # ffffffe00020a010 <current>
ffffffe00020169c:	0007b783          	ld	a5,0(a5)
ffffffe0002016a0:	0087b703          	ld	a4,8(a5)
ffffffe0002016a4:	fff70713          	addi	a4,a4,-1
ffffffe0002016a8:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            // printk("[PID = %d] is ready. counter = %d\n", current->pid, current->counter);
            last_counter = current->counter;
ffffffe0002016ac:	00009797          	auipc	a5,0x9
ffffffe0002016b0:	96478793          	addi	a5,a5,-1692 # ffffffe00020a010 <current>
ffffffe0002016b4:	0007b783          	ld	a5,0(a5)
ffffffe0002016b8:	0087b783          	ld	a5,8(a5)
ffffffe0002016bc:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe0002016c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002016c4:	00178713          	addi	a4,a5,1
ffffffe0002016c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002016cc:	02f777b3          	remu	a5,a4,a5
ffffffe0002016d0:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe0002016d4:	00009797          	auipc	a5,0x9
ffffffe0002016d8:	93c78793          	addi	a5,a5,-1732 # ffffffe00020a010 <current>
ffffffe0002016dc:	0007b783          	ld	a5,0(a5)
ffffffe0002016e0:	0187b703          	ld	a4,24(a5)
ffffffe0002016e4:	00009797          	auipc	a5,0x9
ffffffe0002016e8:	92c78793          	addi	a5,a5,-1748 # ffffffe00020a010 <current>
ffffffe0002016ec:	0007b783          	ld	a5,0(a5)
ffffffe0002016f0:	0087b783          	ld	a5,8(a5)
ffffffe0002016f4:	00078693          	mv	a3,a5
ffffffe0002016f8:	fe843603          	ld	a2,-24(s0)
ffffffe0002016fc:	00070593          	mv	a1,a4
ffffffe000201700:	00003517          	auipc	a0,0x3
ffffffe000201704:	ac050513          	addi	a0,a0,-1344 # ffffffe0002041c0 <_srodata+0x1c0>
ffffffe000201708:	358020ef          	jal	ffffffe000203a60 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe00020170c:	f35ff06f          	j	ffffffe000201640 <dummy+0x28>

ffffffe000201710 <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
ffffffe000201710:	fd010113          	addi	sp,sp,-48
ffffffe000201714:	02113423          	sd	ra,40(sp)
ffffffe000201718:	02813023          	sd	s0,32(sp)
ffffffe00020171c:	03010413          	addi	s0,sp,48
ffffffe000201720:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
ffffffe000201724:	00009797          	auipc	a5,0x9
ffffffe000201728:	8ec78793          	addi	a5,a5,-1812 # ffffffe00020a010 <current>
ffffffe00020172c:	0007b783          	ld	a5,0(a5)
ffffffe000201730:	fd843703          	ld	a4,-40(s0)
ffffffe000201734:	06f70c63          	beq	a4,a5,ffffffe0002017ac <switch_to+0x9c>
        struct task_struct *prev = current;
ffffffe000201738:	00009797          	auipc	a5,0x9
ffffffe00020173c:	8d878793          	addi	a5,a5,-1832 # ffffffe00020a010 <current>
ffffffe000201740:	0007b783          	ld	a5,0(a5)
ffffffe000201744:	fef43423          	sd	a5,-24(s0)
        current = next;
ffffffe000201748:	00009797          	auipc	a5,0x9
ffffffe00020174c:	8c878793          	addi	a5,a5,-1848 # ffffffe00020a010 <current>
ffffffe000201750:	fd843703          	ld	a4,-40(s0)
ffffffe000201754:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk(GREEN "\nswitch to [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET, current->pid, current->priority, current->counter);
ffffffe000201758:	00009797          	auipc	a5,0x9
ffffffe00020175c:	8b878793          	addi	a5,a5,-1864 # ffffffe00020a010 <current>
ffffffe000201760:	0007b783          	ld	a5,0(a5)
ffffffe000201764:	0187b703          	ld	a4,24(a5)
ffffffe000201768:	00009797          	auipc	a5,0x9
ffffffe00020176c:	8a878793          	addi	a5,a5,-1880 # ffffffe00020a010 <current>
ffffffe000201770:	0007b783          	ld	a5,0(a5)
ffffffe000201774:	0107b603          	ld	a2,16(a5)
ffffffe000201778:	00009797          	auipc	a5,0x9
ffffffe00020177c:	89878793          	addi	a5,a5,-1896 # ffffffe00020a010 <current>
ffffffe000201780:	0007b783          	ld	a5,0(a5)
ffffffe000201784:	0087b783          	ld	a5,8(a5)
ffffffe000201788:	00078693          	mv	a3,a5
ffffffe00020178c:	00070593          	mv	a1,a4
ffffffe000201790:	00003517          	auipc	a0,0x3
ffffffe000201794:	a7050513          	addi	a0,a0,-1424 # ffffffe000204200 <_srodata+0x200>
ffffffe000201798:	2c8020ef          	jal	ffffffe000203a60 <printk>
        __switch_to(prev, next);
ffffffe00020179c:	fd843583          	ld	a1,-40(s0)
ffffffe0002017a0:	fe843503          	ld	a0,-24(s0)
ffffffe0002017a4:	a49fe0ef          	jal	ffffffe0002001ec <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}
ffffffe0002017a8:	0100006f          	j	ffffffe0002017b8 <switch_to+0xa8>
        printk("switch_to: same task, no switch\n");
ffffffe0002017ac:	00003517          	auipc	a0,0x3
ffffffe0002017b0:	a9450513          	addi	a0,a0,-1388 # ffffffe000204240 <_srodata+0x240>
ffffffe0002017b4:	2ac020ef          	jal	ffffffe000203a60 <printk>
}
ffffffe0002017b8:	00000013          	nop
ffffffe0002017bc:	02813083          	ld	ra,40(sp)
ffffffe0002017c0:	02013403          	ld	s0,32(sp)
ffffffe0002017c4:	03010113          	addi	sp,sp,48
ffffffe0002017c8:	00008067          	ret

ffffffe0002017cc <do_timer>:
//     }

    
// }

void do_timer(){
ffffffe0002017cc:	ff010113          	addi	sp,sp,-16
ffffffe0002017d0:	00113423          	sd	ra,8(sp)
ffffffe0002017d4:	00813023          	sd	s0,0(sp)
ffffffe0002017d8:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
ffffffe0002017dc:	00009797          	auipc	a5,0x9
ffffffe0002017e0:	83478793          	addi	a5,a5,-1996 # ffffffe00020a010 <current>
ffffffe0002017e4:	0007b703          	ld	a4,0(a5)
ffffffe0002017e8:	00009797          	auipc	a5,0x9
ffffffe0002017ec:	82078793          	addi	a5,a5,-2016 # ffffffe00020a008 <idle>
ffffffe0002017f0:	0007b783          	ld	a5,0(a5)
ffffffe0002017f4:	00f70c63          	beq	a4,a5,ffffffe00020180c <do_timer+0x40>
ffffffe0002017f8:	00009797          	auipc	a5,0x9
ffffffe0002017fc:	81878793          	addi	a5,a5,-2024 # ffffffe00020a010 <current>
ffffffe000201800:	0007b783          	ld	a5,0(a5)
ffffffe000201804:	0087b783          	ld	a5,8(a5)
ffffffe000201808:	00079663          	bnez	a5,ffffffe000201814 <do_timer+0x48>
        //printk("1\n");
        schedule();
ffffffe00020180c:	040000ef          	jal	ffffffe00020184c <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
ffffffe000201810:	0280006f          	j	ffffffe000201838 <do_timer+0x6c>
    else if(--current->counter == 0) 
ffffffe000201814:	00008797          	auipc	a5,0x8
ffffffe000201818:	7fc78793          	addi	a5,a5,2044 # ffffffe00020a010 <current>
ffffffe00020181c:	0007b783          	ld	a5,0(a5)
ffffffe000201820:	0087b703          	ld	a4,8(a5)
ffffffe000201824:	fff70713          	addi	a4,a4,-1
ffffffe000201828:	00e7b423          	sd	a4,8(a5)
ffffffe00020182c:	0087b783          	ld	a5,8(a5)
ffffffe000201830:	00079463          	bnez	a5,ffffffe000201838 <do_timer+0x6c>
        schedule();
ffffffe000201834:	018000ef          	jal	ffffffe00020184c <schedule>
}
ffffffe000201838:	00000013          	nop
ffffffe00020183c:	00813083          	ld	ra,8(sp)
ffffffe000201840:	00013403          	ld	s0,0(sp)
ffffffe000201844:	01010113          	addi	sp,sp,16
ffffffe000201848:	00008067          	ret

ffffffe00020184c <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
ffffffe00020184c:	fe010113          	addi	sp,sp,-32
ffffffe000201850:	00113c23          	sd	ra,24(sp)
ffffffe000201854:	00813823          	sd	s0,16(sp)
ffffffe000201858:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
ffffffe00020185c:	fe042423          	sw	zero,-24(s0)
        c = 0;
ffffffe000201860:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < nr_tasks; i++){
ffffffe000201864:	fe042623          	sw	zero,-20(s0)
ffffffe000201868:	0a80006f          	j	ffffffe000201910 <schedule+0xc4>
            if(!task[i]) {
ffffffe00020186c:	00008717          	auipc	a4,0x8
ffffffe000201870:	7c470713          	addi	a4,a4,1988 # ffffffe00020a030 <task>
ffffffe000201874:	fec42783          	lw	a5,-20(s0)
ffffffe000201878:	00379793          	slli	a5,a5,0x3
ffffffe00020187c:	00f707b3          	add	a5,a4,a5
ffffffe000201880:	0007b783          	ld	a5,0(a5)
ffffffe000201884:	06078e63          	beqz	a5,ffffffe000201900 <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
ffffffe000201888:	00008717          	auipc	a4,0x8
ffffffe00020188c:	7a870713          	addi	a4,a4,1960 # ffffffe00020a030 <task>
ffffffe000201890:	fec42783          	lw	a5,-20(s0)
ffffffe000201894:	00379793          	slli	a5,a5,0x3
ffffffe000201898:	00f707b3          	add	a5,a4,a5
ffffffe00020189c:	0007b783          	ld	a5,0(a5)
ffffffe0002018a0:	0007b783          	ld	a5,0(a5)
ffffffe0002018a4:	06079063          	bnez	a5,ffffffe000201904 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
ffffffe0002018a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002018ac:	02078463          	beqz	a5,ffffffe0002018d4 <schedule+0x88>
ffffffe0002018b0:	00008717          	auipc	a4,0x8
ffffffe0002018b4:	78070713          	addi	a4,a4,1920 # ffffffe00020a030 <task>
ffffffe0002018b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002018bc:	00379793          	slli	a5,a5,0x3
ffffffe0002018c0:	00f707b3          	add	a5,a4,a5
ffffffe0002018c4:	0007b783          	ld	a5,0(a5)
ffffffe0002018c8:	0087b703          	ld	a4,8(a5)
ffffffe0002018cc:	fe043783          	ld	a5,-32(s0)
ffffffe0002018d0:	02e7fa63          	bgeu	a5,a4,ffffffe000201904 <schedule+0xb8>
                    c = task[i]->counter;
ffffffe0002018d4:	00008717          	auipc	a4,0x8
ffffffe0002018d8:	75c70713          	addi	a4,a4,1884 # ffffffe00020a030 <task>
ffffffe0002018dc:	fec42783          	lw	a5,-20(s0)
ffffffe0002018e0:	00379793          	slli	a5,a5,0x3
ffffffe0002018e4:	00f707b3          	add	a5,a4,a5
ffffffe0002018e8:	0007b783          	ld	a5,0(a5)
ffffffe0002018ec:	0087b783          	ld	a5,8(a5)
ffffffe0002018f0:	fef43023          	sd	a5,-32(s0)
                    next = i;
ffffffe0002018f4:	fec42783          	lw	a5,-20(s0)
ffffffe0002018f8:	fef42423          	sw	a5,-24(s0)
ffffffe0002018fc:	0080006f          	j	ffffffe000201904 <schedule+0xb8>
                continue;
ffffffe000201900:	00000013          	nop
        for(i = 0; i < nr_tasks; i++){
ffffffe000201904:	fec42783          	lw	a5,-20(s0)
ffffffe000201908:	0017879b          	addiw	a5,a5,1
ffffffe00020190c:	fef42623          	sw	a5,-20(s0)
ffffffe000201910:	fec42703          	lw	a4,-20(s0)
ffffffe000201914:	00003797          	auipc	a5,0x3
ffffffe000201918:	6fc78793          	addi	a5,a5,1788 # ffffffe000205010 <nr_tasks>
ffffffe00020191c:	0007b783          	ld	a5,0(a5)
ffffffe000201920:	f4f766e3          	bltu	a4,a5,ffffffe00020186c <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
ffffffe000201924:	fe043783          	ld	a5,-32(s0)
ffffffe000201928:	02f05463          	blez	a5,ffffffe000201950 <schedule+0x104>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
ffffffe00020192c:	00008717          	auipc	a4,0x8
ffffffe000201930:	70470713          	addi	a4,a4,1796 # ffffffe00020a030 <task>
ffffffe000201934:	fe842783          	lw	a5,-24(s0)
ffffffe000201938:	00379793          	slli	a5,a5,0x3
ffffffe00020193c:	00f707b3          	add	a5,a4,a5
ffffffe000201940:	0007b783          	ld	a5,0(a5)
ffffffe000201944:	00078513          	mv	a0,a5
ffffffe000201948:	dc9ff0ef          	jal	ffffffe000201710 <switch_to>
            return;
ffffffe00020194c:	0f40006f          	j	ffffffe000201a40 <schedule+0x1f4>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 1; i < nr_tasks; i++){  // 从 1 开始，跳过 idle 进程
ffffffe000201950:	00100793          	li	a5,1
ffffffe000201954:	fef42623          	sw	a5,-20(s0)
ffffffe000201958:	0d00006f          	j	ffffffe000201a28 <schedule+0x1dc>
            if(!task[i]) continue;
ffffffe00020195c:	00008717          	auipc	a4,0x8
ffffffe000201960:	6d470713          	addi	a4,a4,1748 # ffffffe00020a030 <task>
ffffffe000201964:	fec42783          	lw	a5,-20(s0)
ffffffe000201968:	00379793          	slli	a5,a5,0x3
ffffffe00020196c:	00f707b3          	add	a5,a4,a5
ffffffe000201970:	0007b783          	ld	a5,0(a5)
ffffffe000201974:	0a078263          	beqz	a5,ffffffe000201a18 <schedule+0x1cc>
            task[i]->counter = task[i]->priority;
ffffffe000201978:	00008717          	auipc	a4,0x8
ffffffe00020197c:	6b870713          	addi	a4,a4,1720 # ffffffe00020a030 <task>
ffffffe000201980:	fec42783          	lw	a5,-20(s0)
ffffffe000201984:	00379793          	slli	a5,a5,0x3
ffffffe000201988:	00f707b3          	add	a5,a4,a5
ffffffe00020198c:	0007b703          	ld	a4,0(a5)
ffffffe000201990:	00008697          	auipc	a3,0x8
ffffffe000201994:	6a068693          	addi	a3,a3,1696 # ffffffe00020a030 <task>
ffffffe000201998:	fec42783          	lw	a5,-20(s0)
ffffffe00020199c:	00379793          	slli	a5,a5,0x3
ffffffe0002019a0:	00f687b3          	add	a5,a3,a5
ffffffe0002019a4:	0007b783          	ld	a5,0(a5)
ffffffe0002019a8:	01073703          	ld	a4,16(a4)
ffffffe0002019ac:	00e7b423          	sd	a4,8(a5)
            printk(YELLOW"SET [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET,task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe0002019b0:	00008717          	auipc	a4,0x8
ffffffe0002019b4:	68070713          	addi	a4,a4,1664 # ffffffe00020a030 <task>
ffffffe0002019b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002019bc:	00379793          	slli	a5,a5,0x3
ffffffe0002019c0:	00f707b3          	add	a5,a4,a5
ffffffe0002019c4:	0007b783          	ld	a5,0(a5)
ffffffe0002019c8:	0187b583          	ld	a1,24(a5)
ffffffe0002019cc:	00008717          	auipc	a4,0x8
ffffffe0002019d0:	66470713          	addi	a4,a4,1636 # ffffffe00020a030 <task>
ffffffe0002019d4:	fec42783          	lw	a5,-20(s0)
ffffffe0002019d8:	00379793          	slli	a5,a5,0x3
ffffffe0002019dc:	00f707b3          	add	a5,a4,a5
ffffffe0002019e0:	0007b783          	ld	a5,0(a5)
ffffffe0002019e4:	0107b603          	ld	a2,16(a5)
ffffffe0002019e8:	00008717          	auipc	a4,0x8
ffffffe0002019ec:	64870713          	addi	a4,a4,1608 # ffffffe00020a030 <task>
ffffffe0002019f0:	fec42783          	lw	a5,-20(s0)
ffffffe0002019f4:	00379793          	slli	a5,a5,0x3
ffffffe0002019f8:	00f707b3          	add	a5,a4,a5
ffffffe0002019fc:	0007b783          	ld	a5,0(a5)
ffffffe000201a00:	0087b783          	ld	a5,8(a5)
ffffffe000201a04:	00078693          	mv	a3,a5
ffffffe000201a08:	00003517          	auipc	a0,0x3
ffffffe000201a0c:	86050513          	addi	a0,a0,-1952 # ffffffe000204268 <_srodata+0x268>
ffffffe000201a10:	050020ef          	jal	ffffffe000203a60 <printk>
ffffffe000201a14:	0080006f          	j	ffffffe000201a1c <schedule+0x1d0>
            if(!task[i]) continue;
ffffffe000201a18:	00000013          	nop
        for(i = 1; i < nr_tasks; i++){  // 从 1 开始，跳过 idle 进程
ffffffe000201a1c:	fec42783          	lw	a5,-20(s0)
ffffffe000201a20:	0017879b          	addiw	a5,a5,1
ffffffe000201a24:	fef42623          	sw	a5,-20(s0)
ffffffe000201a28:	fec42703          	lw	a4,-20(s0)
ffffffe000201a2c:	00003797          	auipc	a5,0x3
ffffffe000201a30:	5e478793          	addi	a5,a5,1508 # ffffffe000205010 <nr_tasks>
ffffffe000201a34:	0007b783          	ld	a5,0(a5)
ffffffe000201a38:	f2f762e3          	bltu	a4,a5,ffffffe00020195c <schedule+0x110>
        next = 0;
ffffffe000201a3c:	e21ff06f          	j	ffffffe00020185c <schedule+0x10>
        }
    }
}
ffffffe000201a40:	01813083          	ld	ra,24(sp)
ffffffe000201a44:	01013403          	ld	s0,16(sp)
ffffffe000201a48:	02010113          	addi	sp,sp,32
ffffffe000201a4c:	00008067          	ret

ffffffe000201a50 <find_vma>:


struct vm_area_struct* find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe000201a50:	fd010113          	addi	sp,sp,-48
ffffffe000201a54:	02813423          	sd	s0,40(sp)
ffffffe000201a58:	03010413          	addi	s0,sp,48
ffffffe000201a5c:	fca43c23          	sd	a0,-40(s0)
ffffffe000201a60:	fcb43823          	sd	a1,-48(s0)
    struct vm_area_struct *vma = mm->mmap;
ffffffe000201a64:	fd843783          	ld	a5,-40(s0)
ffffffe000201a68:	0007b783          	ld	a5,0(a5)
ffffffe000201a6c:	fef43423          	sd	a5,-24(s0)
    if(!vma) {
ffffffe000201a70:	fe843783          	ld	a5,-24(s0)
ffffffe000201a74:	04079063          	bnez	a5,ffffffe000201ab4 <find_vma+0x64>
        return NULL;
ffffffe000201a78:	00000793          	li	a5,0
ffffffe000201a7c:	0440006f          	j	ffffffe000201ac0 <find_vma+0x70>
    }
    while (vma) {
        if(addr >= vma->vm_start && addr < vma->vm_end) {
ffffffe000201a80:	fe843783          	ld	a5,-24(s0)
ffffffe000201a84:	0087b783          	ld	a5,8(a5)
ffffffe000201a88:	fd043703          	ld	a4,-48(s0)
ffffffe000201a8c:	00f76e63          	bltu	a4,a5,ffffffe000201aa8 <find_vma+0x58>
ffffffe000201a90:	fe843783          	ld	a5,-24(s0)
ffffffe000201a94:	0107b783          	ld	a5,16(a5)
ffffffe000201a98:	fd043703          	ld	a4,-48(s0)
ffffffe000201a9c:	00f77663          	bgeu	a4,a5,ffffffe000201aa8 <find_vma+0x58>
            return vma;
ffffffe000201aa0:	fe843783          	ld	a5,-24(s0)
ffffffe000201aa4:	01c0006f          	j	ffffffe000201ac0 <find_vma+0x70>
        }
        vma = vma->vm_next;
ffffffe000201aa8:	fe843783          	ld	a5,-24(s0)
ffffffe000201aac:	0187b783          	ld	a5,24(a5)
ffffffe000201ab0:	fef43423          	sd	a5,-24(s0)
    while (vma) {
ffffffe000201ab4:	fe843783          	ld	a5,-24(s0)
ffffffe000201ab8:	fc0794e3          	bnez	a5,ffffffe000201a80 <find_vma+0x30>
    }
    return NULL;
ffffffe000201abc:	00000793          	li	a5,0
}
ffffffe000201ac0:	00078513          	mv	a0,a5
ffffffe000201ac4:	02813403          	ld	s0,40(sp)
ffffffe000201ac8:	03010113          	addi	sp,sp,48
ffffffe000201acc:	00008067          	ret

ffffffe000201ad0 <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len, uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags) {
ffffffe000201ad0:	fb010113          	addi	sp,sp,-80
ffffffe000201ad4:	04113423          	sd	ra,72(sp)
ffffffe000201ad8:	04813023          	sd	s0,64(sp)
ffffffe000201adc:	05010413          	addi	s0,sp,80
ffffffe000201ae0:	fca43c23          	sd	a0,-40(s0)
ffffffe000201ae4:	fcb43823          	sd	a1,-48(s0)
ffffffe000201ae8:	fcc43423          	sd	a2,-56(s0)
ffffffe000201aec:	fcd43023          	sd	a3,-64(s0)
ffffffe000201af0:	fae43c23          	sd	a4,-72(s0)
ffffffe000201af4:	faf43823          	sd	a5,-80(s0)
    struct vm_area_struct *vma = (struct vm_area_struct*) kalloc();
ffffffe000201af8:	ff1fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201afc:	fea43023          	sd	a0,-32(s0)
    
    // 检查内存分配是否成功
    if (!vma) {
ffffffe000201b00:	fe043783          	ld	a5,-32(s0)
ffffffe000201b04:	00079c63          	bnez	a5,ffffffe000201b1c <do_mmap+0x4c>
        printk("[do_mmap] failed to allocate vma\n");
ffffffe000201b08:	00002517          	auipc	a0,0x2
ffffffe000201b0c:	79850513          	addi	a0,a0,1944 # ffffffe0002042a0 <_srodata+0x2a0>
ffffffe000201b10:	751010ef          	jal	ffffffe000203a60 <printk>
        return 0;
ffffffe000201b14:	00000793          	li	a5,0
ffffffe000201b18:	0c40006f          	j	ffffffe000201bdc <do_mmap+0x10c>
    }
    
    vma->vm_mm = mm;
ffffffe000201b1c:	fe043783          	ld	a5,-32(s0)
ffffffe000201b20:	fd843703          	ld	a4,-40(s0)
ffffffe000201b24:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe000201b28:	fe043783          	ld	a5,-32(s0)
ffffffe000201b2c:	fd043703          	ld	a4,-48(s0)
ffffffe000201b30:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe000201b34:	fd043703          	ld	a4,-48(s0)
ffffffe000201b38:	fc843783          	ld	a5,-56(s0)
ffffffe000201b3c:	00f70733          	add	a4,a4,a5
ffffffe000201b40:	fe043783          	ld	a5,-32(s0)
ffffffe000201b44:	00e7b823          	sd	a4,16(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe000201b48:	fe043783          	ld	a5,-32(s0)
ffffffe000201b4c:	fc043703          	ld	a4,-64(s0)
ffffffe000201b50:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe000201b54:	fe043783          	ld	a5,-32(s0)
ffffffe000201b58:	fb843703          	ld	a4,-72(s0)
ffffffe000201b5c:	02e7bc23          	sd	a4,56(a5)
    vma->vm_flags = flags;
ffffffe000201b60:	fe043783          	ld	a5,-32(s0)
ffffffe000201b64:	fb043703          	ld	a4,-80(s0)
ffffffe000201b68:	02e7b423          	sd	a4,40(a5)
    vma->vm_next = NULL;
ffffffe000201b6c:	fe043783          	ld	a5,-32(s0)
ffffffe000201b70:	0007bc23          	sd	zero,24(a5)
    vma->vm_prev = NULL;  
ffffffe000201b74:	fe043783          	ld	a5,-32(s0)
ffffffe000201b78:	0207b023          	sd	zero,32(a5)

    // 插入链表（处理空链表的情况）
    if (mm->mmap == NULL) {
ffffffe000201b7c:	fd843783          	ld	a5,-40(s0)
ffffffe000201b80:	0007b783          	ld	a5,0(a5)
ffffffe000201b84:	00079a63          	bnez	a5,ffffffe000201b98 <do_mmap+0xc8>
        mm->mmap = vma;
ffffffe000201b88:	fd843783          	ld	a5,-40(s0)
ffffffe000201b8c:	fe043703          	ld	a4,-32(s0)
ffffffe000201b90:	00e7b023          	sd	a4,0(a5)
ffffffe000201b94:	0440006f          	j	ffffffe000201bd8 <do_mmap+0x108>
    } else {
        struct vm_area_struct* tail = mm->mmap;
ffffffe000201b98:	fd843783          	ld	a5,-40(s0)
ffffffe000201b9c:	0007b783          	ld	a5,0(a5)
ffffffe000201ba0:	fef43423          	sd	a5,-24(s0)
        while (tail->vm_next) {
ffffffe000201ba4:	0100006f          	j	ffffffe000201bb4 <do_mmap+0xe4>
            tail = tail->vm_next;
ffffffe000201ba8:	fe843783          	ld	a5,-24(s0)
ffffffe000201bac:	0187b783          	ld	a5,24(a5)
ffffffe000201bb0:	fef43423          	sd	a5,-24(s0)
        while (tail->vm_next) {
ffffffe000201bb4:	fe843783          	ld	a5,-24(s0)
ffffffe000201bb8:	0187b783          	ld	a5,24(a5)
ffffffe000201bbc:	fe0796e3          	bnez	a5,ffffffe000201ba8 <do_mmap+0xd8>
        }
        tail->vm_next = vma;
ffffffe000201bc0:	fe843783          	ld	a5,-24(s0)
ffffffe000201bc4:	fe043703          	ld	a4,-32(s0)
ffffffe000201bc8:	00e7bc23          	sd	a4,24(a5)
        vma->vm_prev = tail;
ffffffe000201bcc:	fe043783          	ld	a5,-32(s0)
ffffffe000201bd0:	fe843703          	ld	a4,-24(s0)
ffffffe000201bd4:	02e7b023          	sd	a4,32(a5)
    }

    return addr;
ffffffe000201bd8:	fd043783          	ld	a5,-48(s0)
}
ffffffe000201bdc:	00078513          	mv	a0,a5
ffffffe000201be0:	04813083          	ld	ra,72(sp)
ffffffe000201be4:	04013403          	ld	s0,64(sp)
ffffffe000201be8:	05010113          	addi	sp,sp,80
ffffffe000201bec:	00008067          	ret

ffffffe000201bf0 <do_fork>:

uint64_t do_fork(struct pt_regs* regs){
ffffffe000201bf0:	f7010113          	addi	sp,sp,-144
ffffffe000201bf4:	08113423          	sd	ra,136(sp)
ffffffe000201bf8:	08813023          	sd	s0,128(sp)
ffffffe000201bfc:	09010413          	addi	s0,sp,144
ffffffe000201c00:	f6a43c23          	sd	a0,-136(s0)
    //     printk(RED"[do_fork] reached max task limit\n" RESET);
    //     return -1;
    // }

    // 2.深拷贝task_struct
    struct task_struct* child = (struct task_struct*)kalloc();
ffffffe000201c04:	ee5fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201c08:	fca43423          	sd	a0,-56(s0)
    if(!child){
ffffffe000201c0c:	fc843783          	ld	a5,-56(s0)
ffffffe000201c10:	00079c63          	bnez	a5,ffffffe000201c28 <do_fork+0x38>
        printk(RED"[do_fork] failed to allocate new task_struct\n" RESET);
ffffffe000201c14:	00002517          	auipc	a0,0x2
ffffffe000201c18:	6b450513          	addi	a0,a0,1716 # ffffffe0002042c8 <_srodata+0x2c8>
ffffffe000201c1c:	645010ef          	jal	ffffffe000203a60 <printk>
        return -1;
ffffffe000201c20:	fff00793          	li	a5,-1
ffffffe000201c24:	3380006f          	j	ffffffe000201f5c <do_fork+0x36c>
    }
    memcpy(child, current, sizeof(struct task_struct));
ffffffe000201c28:	00008797          	auipc	a5,0x8
ffffffe000201c2c:	3e878793          	addi	a5,a5,1000 # ffffffe00020a010 <current>
ffffffe000201c30:	0007b783          	ld	a5,0(a5)
ffffffe000201c34:	0b800613          	li	a2,184
ffffffe000201c38:	00078593          	mv	a1,a5
ffffffe000201c3c:	fc843503          	ld	a0,-56(s0)
ffffffe000201c40:	7b1010ef          	jal	ffffffe000203bf0 <memcpy>

    // 3.修改子进程的基本信息
    child->pid = nr_tasks;
ffffffe000201c44:	00003797          	auipc	a5,0x3
ffffffe000201c48:	3cc78793          	addi	a5,a5,972 # ffffffe000205010 <nr_tasks>
ffffffe000201c4c:	0007b703          	ld	a4,0(a5)
ffffffe000201c50:	fc843783          	ld	a5,-56(s0)
ffffffe000201c54:	00e7bc23          	sd	a4,24(a5)
    child->state = TASK_RUNNING;
ffffffe000201c58:	fc843783          	ld	a5,-56(s0)
ffffffe000201c5c:	0007b023          	sd	zero,0(a5)
    child->counter = child->priority;
ffffffe000201c60:	fc843783          	ld	a5,-56(s0)
ffffffe000201c64:	0107b703          	ld	a4,16(a5)
ffffffe000201c68:	fc843783          	ld	a5,-56(s0)
ffffffe000201c6c:	00e7b423          	sd	a4,8(a5)

    // 4. 创建新的页表并复制内核页表
    child->pgd = (uint64_t*)kalloc();
ffffffe000201c70:	e79fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201c74:	00050713          	mv	a4,a0
ffffffe000201c78:	fc843783          	ld	a5,-56(s0)
ffffffe000201c7c:	0ae7b423          	sd	a4,168(a5)
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201c80:	fc843783          	ld	a5,-56(s0)
ffffffe000201c84:	0a87b783          	ld	a5,168(a5)
ffffffe000201c88:	00001637          	lui	a2,0x1
ffffffe000201c8c:	0000a597          	auipc	a1,0xa
ffffffe000201c90:	37458593          	addi	a1,a1,884 # ffffffe00020c000 <swapper_pg_dir>
ffffffe000201c94:	00078513          	mv	a0,a5
ffffffe000201c98:	759010ef          	jal	ffffffe000203bf0 <memcpy>

    // 5. 遍历父进程VMA，并遍历父进程页表
    struct vm_area_struct* parent_vma = current->mm.mmap;
ffffffe000201c9c:	00008797          	auipc	a5,0x8
ffffffe000201ca0:	37478793          	addi	a5,a5,884 # ffffffe00020a010 <current>
ffffffe000201ca4:	0007b783          	ld	a5,0(a5)
ffffffe000201ca8:	0b07b783          	ld	a5,176(a5)
ffffffe000201cac:	fef43423          	sd	a5,-24(s0)
    struct vm_area_struct* prev_vma = NULL;
ffffffe000201cb0:	fe043023          	sd	zero,-32(s0)
    while(parent_vma){
ffffffe000201cb4:	0940006f          	j	ffffffe000201d48 <do_fork+0x158>
        struct vm_area_struct* new_vma = (struct vm_area_struct*)kalloc();
ffffffe000201cb8:	e31fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201cbc:	f8a43023          	sd	a0,-128(s0)
        if(!new_vma){
ffffffe000201cc0:	f8043783          	ld	a5,-128(s0)
ffffffe000201cc4:	00079c63          	bnez	a5,ffffffe000201cdc <do_fork+0xec>
            printk(RED"[do_fork] failed to allocate new vma\n" RESET);
ffffffe000201cc8:	00002517          	auipc	a0,0x2
ffffffe000201ccc:	63850513          	addi	a0,a0,1592 # ffffffe000204300 <_srodata+0x300>
ffffffe000201cd0:	591010ef          	jal	ffffffe000203a60 <printk>
            return -1;
ffffffe000201cd4:	fff00793          	li	a5,-1
ffffffe000201cd8:	2840006f          	j	ffffffe000201f5c <do_fork+0x36c>
        }
        memcpy(new_vma, parent_vma, sizeof(struct vm_area_struct));
ffffffe000201cdc:	04000613          	li	a2,64
ffffffe000201ce0:	fe843583          	ld	a1,-24(s0)
ffffffe000201ce4:	f8043503          	ld	a0,-128(s0)
ffffffe000201ce8:	709010ef          	jal	ffffffe000203bf0 <memcpy>
        new_vma->vm_mm = &child->mm;
ffffffe000201cec:	fc843783          	ld	a5,-56(s0)
ffffffe000201cf0:	0b078713          	addi	a4,a5,176
ffffffe000201cf4:	f8043783          	ld	a5,-128(s0)
ffffffe000201cf8:	00e7b023          	sd	a4,0(a5)
        new_vma->vm_next = NULL;
ffffffe000201cfc:	f8043783          	ld	a5,-128(s0)
ffffffe000201d00:	0007bc23          	sd	zero,24(a5)
        new_vma->vm_prev = prev_vma;
ffffffe000201d04:	f8043783          	ld	a5,-128(s0)
ffffffe000201d08:	fe043703          	ld	a4,-32(s0)
ffffffe000201d0c:	02e7b023          	sd	a4,32(a5)

        if(prev_vma){
ffffffe000201d10:	fe043783          	ld	a5,-32(s0)
ffffffe000201d14:	00078a63          	beqz	a5,ffffffe000201d28 <do_fork+0x138>
            prev_vma->vm_next = new_vma;
ffffffe000201d18:	fe043783          	ld	a5,-32(s0)
ffffffe000201d1c:	f8043703          	ld	a4,-128(s0)
ffffffe000201d20:	00e7bc23          	sd	a4,24(a5)
ffffffe000201d24:	0100006f          	j	ffffffe000201d34 <do_fork+0x144>
        } else {
            child->mm.mmap = new_vma;
ffffffe000201d28:	fc843783          	ld	a5,-56(s0)
ffffffe000201d2c:	f8043703          	ld	a4,-128(s0)
ffffffe000201d30:	0ae7b823          	sd	a4,176(a5)
        }

        prev_vma = new_vma;
ffffffe000201d34:	f8043783          	ld	a5,-128(s0)
ffffffe000201d38:	fef43023          	sd	a5,-32(s0)
        parent_vma = parent_vma->vm_next;
ffffffe000201d3c:	fe843783          	ld	a5,-24(s0)
ffffffe000201d40:	0187b783          	ld	a5,24(a5)
ffffffe000201d44:	fef43423          	sd	a5,-24(s0)
    while(parent_vma){
ffffffe000201d48:	fe843783          	ld	a5,-24(s0)
ffffffe000201d4c:	f60796e3          	bnez	a5,ffffffe000201cb8 <do_fork+0xc8>
    }

    // 6. Copy-on-write
    parent_vma = current->mm.mmap;
ffffffe000201d50:	00008797          	auipc	a5,0x8
ffffffe000201d54:	2c078793          	addi	a5,a5,704 # ffffffe00020a010 <current>
ffffffe000201d58:	0007b783          	ld	a5,0(a5)
ffffffe000201d5c:	0b07b783          	ld	a5,176(a5)
ffffffe000201d60:	fef43423          	sd	a5,-24(s0)
    struct vm_area_struct* child_vma = child->mm.mmap;
ffffffe000201d64:	fc843783          	ld	a5,-56(s0)
ffffffe000201d68:	0b07b783          	ld	a5,176(a5)
ffffffe000201d6c:	fcf43c23          	sd	a5,-40(s0)
    while(parent_vma && child_vma){
ffffffe000201d70:	1040006f          	j	ffffffe000201e74 <do_fork+0x284>
        uint64_t va_start = parent_vma->vm_start;
ffffffe000201d74:	fe843783          	ld	a5,-24(s0)
ffffffe000201d78:	0087b783          	ld	a5,8(a5)
ffffffe000201d7c:	fcf43023          	sd	a5,-64(s0)
        uint64_t va_end = parent_vma->vm_end;
ffffffe000201d80:	fe843783          	ld	a5,-24(s0)
ffffffe000201d84:	0107b783          	ld	a5,16(a5)
ffffffe000201d88:	faf43c23          	sd	a5,-72(s0)

        for(uint64_t va = va_start; va < va_end; va+=PGSIZE){
ffffffe000201d8c:	fc043783          	ld	a5,-64(s0)
ffffffe000201d90:	fcf43823          	sd	a5,-48(s0)
ffffffe000201d94:	0bc0006f          	j	ffffffe000201e50 <do_fork+0x260>
            uint64_t parent_pte = get_pte(current->pgd, va);
ffffffe000201d98:	00008797          	auipc	a5,0x8
ffffffe000201d9c:	27878793          	addi	a5,a5,632 # ffffffe00020a010 <current>
ffffffe000201da0:	0007b783          	ld	a5,0(a5)
ffffffe000201da4:	0a87b783          	ld	a5,168(a5)
ffffffe000201da8:	fd043583          	ld	a1,-48(s0)
ffffffe000201dac:	00078513          	mv	a0,a5
ffffffe000201db0:	4a5000ef          	jal	ffffffe000202a54 <get_pte>
ffffffe000201db4:	faa43823          	sd	a0,-80(s0)
            if(parent_pte & PTE_V){//valid页表项有效
ffffffe000201db8:	fb043783          	ld	a5,-80(s0)
ffffffe000201dbc:	0017f793          	andi	a5,a5,1
ffffffe000201dc0:	08078063          	beqz	a5,ffffffe000201e40 <do_fork+0x250>
                uint64_t pa = (parent_pte >> 10) << 12; //提取物理地址(>>10去除标志位,<<12页面大小是4KB)
ffffffe000201dc4:	fb043783          	ld	a5,-80(s0)
ffffffe000201dc8:	00a7d793          	srli	a5,a5,0xa
ffffffe000201dcc:	00c79793          	slli	a5,a5,0xc
ffffffe000201dd0:	faf43423          	sd	a5,-88(s0)

                // 拷贝内容(使用虚拟地址)
                uint64_t* new_page = (uint64_t*)alloc_page();
ffffffe000201dd4:	ca1fe0ef          	jal	ffffffe000200a74 <alloc_page>
ffffffe000201dd8:	faa43023          	sd	a0,-96(s0)
                memcpy((void*)new_page,(void*)pa + PA2VA_OFFSET, PGSIZE);
ffffffe000201ddc:	fa843703          	ld	a4,-88(s0)
ffffffe000201de0:	fbf00793          	li	a5,-65
ffffffe000201de4:	01f79793          	slli	a5,a5,0x1f
ffffffe000201de8:	00f707b3          	add	a5,a4,a5
ffffffe000201dec:	00001637          	lui	a2,0x1
ffffffe000201df0:	00078593          	mv	a1,a5
ffffffe000201df4:	fa043503          	ld	a0,-96(s0)
ffffffe000201df8:	5f9010ef          	jal	ffffffe000203bf0 <memcpy>

                // 在子进程页表中建立映射
                uint64_t perm = parent_pte & 0x3FF; //保留权限位(低10位)
ffffffe000201dfc:	fb043783          	ld	a5,-80(s0)
ffffffe000201e00:	3ff7f793          	andi	a5,a5,1023
ffffffe000201e04:	f8f43c23          	sd	a5,-104(s0)
                create_mapping(child->pgd, va, (uint64_t)new_page - PA2VA_OFFSET, PGSIZE, perm);
ffffffe000201e08:	fc843783          	ld	a5,-56(s0)
ffffffe000201e0c:	0a87b503          	ld	a0,168(a5)
ffffffe000201e10:	fa043703          	ld	a4,-96(s0)
ffffffe000201e14:	04100793          	li	a5,65
ffffffe000201e18:	01f79793          	slli	a5,a5,0x1f
ffffffe000201e1c:	00f707b3          	add	a5,a4,a5
ffffffe000201e20:	f9843703          	ld	a4,-104(s0)
ffffffe000201e24:	000016b7          	lui	a3,0x1
ffffffe000201e28:	00078613          	mv	a2,a5
ffffffe000201e2c:	fd043583          	ld	a1,-48(s0)
ffffffe000201e30:	0bd000ef          	jal	ffffffe0002026ec <create_mapping>
                printk("copy one page");
ffffffe000201e34:	00002517          	auipc	a0,0x2
ffffffe000201e38:	4fc50513          	addi	a0,a0,1276 # ffffffe000204330 <_srodata+0x330>
ffffffe000201e3c:	425010ef          	jal	ffffffe000203a60 <printk>
        for(uint64_t va = va_start; va < va_end; va+=PGSIZE){
ffffffe000201e40:	fd043703          	ld	a4,-48(s0)
ffffffe000201e44:	000017b7          	lui	a5,0x1
ffffffe000201e48:	00f707b3          	add	a5,a4,a5
ffffffe000201e4c:	fcf43823          	sd	a5,-48(s0)
ffffffe000201e50:	fd043703          	ld	a4,-48(s0)
ffffffe000201e54:	fb843783          	ld	a5,-72(s0)
ffffffe000201e58:	f4f760e3          	bltu	a4,a5,ffffffe000201d98 <do_fork+0x1a8>
            }
        }
        parent_vma = parent_vma->vm_next;
ffffffe000201e5c:	fe843783          	ld	a5,-24(s0)
ffffffe000201e60:	0187b783          	ld	a5,24(a5) # 1018 <PGSIZE+0x18>
ffffffe000201e64:	fef43423          	sd	a5,-24(s0)
        child_vma = child_vma->vm_next;
ffffffe000201e68:	fd843783          	ld	a5,-40(s0)
ffffffe000201e6c:	0187b783          	ld	a5,24(a5)
ffffffe000201e70:	fcf43c23          	sd	a5,-40(s0)
    while(parent_vma && child_vma){
ffffffe000201e74:	fe843783          	ld	a5,-24(s0)
ffffffe000201e78:	00078663          	beqz	a5,ffffffe000201e84 <do_fork+0x294>
ffffffe000201e7c:	fd843783          	ld	a5,-40(s0)
ffffffe000201e80:	ee079ae3          	bnez	a5,ffffffe000201d74 <do_fork+0x184>
    }

    // 7. 设置子进程返回的上下文
    child->thread.ra = (uint64_t)__ret_from_fork;
ffffffe000201e84:	ffffe717          	auipc	a4,0xffffe
ffffffe000201e88:	2cc70713          	addi	a4,a4,716 # ffffffe000200150 <__ret_from_fork>
ffffffe000201e8c:	fc843783          	ld	a5,-56(s0)
ffffffe000201e90:	02e7b023          	sd	a4,32(a5)

    // 设置子进程的内核栈指针
    //struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - sizeof(struct pt_regs));
    struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - 256);
ffffffe000201e94:	fc843703          	ld	a4,-56(s0)
ffffffe000201e98:	000017b7          	lui	a5,0x1
ffffffe000201e9c:	f0078793          	addi	a5,a5,-256 # f00 <PGSIZE-0x100>
ffffffe000201ea0:	00f707b3          	add	a5,a4,a5
ffffffe000201ea4:	f8f43823          	sd	a5,-112(s0)
    
    child->thread.sp = (uint64_t)child_regs;
ffffffe000201ea8:	f9043703          	ld	a4,-112(s0)
ffffffe000201eac:	fc843783          	ld	a5,-56(s0)
ffffffe000201eb0:	02e7b423          	sd	a4,40(a5)
    //child->thread.sscratch = current->thread.sscratch; //父进程和子进程使用相同的trap处理方法，进程共享

    uint64_t user_sp;
    asm volatile("csrr %0, sscratch" : "=r" (user_sp)); //获取用户栈指针
ffffffe000201eb4:	140027f3          	csrr	a5,sscratch
ffffffe000201eb8:	f8f43423          	sd	a5,-120(s0)
    child->thread.sscratch = user_sp; //设置子进程的用户栈指针
ffffffe000201ebc:	fc843783          	ld	a5,-56(s0)
ffffffe000201ec0:	f8843703          	ld	a4,-120(s0)
ffffffe000201ec4:	0ae7b023          	sd	a4,160(a5)

    // 设置子进程的pt_regs
    memcpy(child_regs, regs, sizeof(struct pt_regs));
ffffffe000201ec8:	10000613          	li	a2,256
ffffffe000201ecc:	f7843583          	ld	a1,-136(s0)
ffffffe000201ed0:	f9043503          	ld	a0,-112(s0)
ffffffe000201ed4:	51d010ef          	jal	ffffffe000203bf0 <memcpy>
    child_regs->x10 = 0; //子进程返回值为0
ffffffe000201ed8:	f9043783          	ld	a5,-112(s0)
ffffffe000201edc:	0407b023          	sd	zero,64(a5)
    child_regs->sepc += 4;//跳过ecall指令，防止卡死
ffffffe000201ee0:	f9043783          	ld	a5,-112(s0)
ffffffe000201ee4:	0f87b783          	ld	a5,248(a5)
ffffffe000201ee8:	00478713          	addi	a4,a5,4
ffffffe000201eec:	f9043783          	ld	a5,-112(s0)
ffffffe000201ef0:	0ee7bc23          	sd	a4,248(a5)

    // 8. 将子进程放入任务数组
    task[nr_tasks++] = child;
ffffffe000201ef4:	00003797          	auipc	a5,0x3
ffffffe000201ef8:	11c78793          	addi	a5,a5,284 # ffffffe000205010 <nr_tasks>
ffffffe000201efc:	0007b783          	ld	a5,0(a5)
ffffffe000201f00:	00178693          	addi	a3,a5,1
ffffffe000201f04:	00003717          	auipc	a4,0x3
ffffffe000201f08:	10c70713          	addi	a4,a4,268 # ffffffe000205010 <nr_tasks>
ffffffe000201f0c:	00d73023          	sd	a3,0(a4)
ffffffe000201f10:	00008717          	auipc	a4,0x8
ffffffe000201f14:	12070713          	addi	a4,a4,288 # ffffffe00020a030 <task>
ffffffe000201f18:	00379793          	slli	a5,a5,0x3
ffffffe000201f1c:	00f707b3          	add	a5,a4,a5
ffffffe000201f20:	fc843703          	ld	a4,-56(s0)
ffffffe000201f24:	00e7b023          	sd	a4,0(a5)

    printk(GREEN "\n[PID = %d] forked from [PID = %d]\n\n" RESET, child->pid, current->pid);
ffffffe000201f28:	fc843783          	ld	a5,-56(s0)
ffffffe000201f2c:	0187b703          	ld	a4,24(a5)
ffffffe000201f30:	00008797          	auipc	a5,0x8
ffffffe000201f34:	0e078793          	addi	a5,a5,224 # ffffffe00020a010 <current>
ffffffe000201f38:	0007b783          	ld	a5,0(a5)
ffffffe000201f3c:	0187b783          	ld	a5,24(a5)
ffffffe000201f40:	00078613          	mv	a2,a5
ffffffe000201f44:	00070593          	mv	a1,a4
ffffffe000201f48:	00002517          	auipc	a0,0x2
ffffffe000201f4c:	3f850513          	addi	a0,a0,1016 # ffffffe000204340 <_srodata+0x340>
ffffffe000201f50:	311010ef          	jal	ffffffe000203a60 <printk>
    return child->pid; // 父进程返回子进程的 PID
ffffffe000201f54:	fc843783          	ld	a5,-56(s0)
ffffffe000201f58:	0187b783          	ld	a5,24(a5)
ffffffe000201f5c:	00078513          	mv	a0,a5
ffffffe000201f60:	08813083          	ld	ra,136(sp)
ffffffe000201f64:	08013403          	ld	s0,128(sp)
ffffffe000201f68:	09010113          	addi	sp,sp,144
ffffffe000201f6c:	00008067          	ret

ffffffe000201f70 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000201f70:	f9010113          	addi	sp,sp,-112
ffffffe000201f74:	06813423          	sd	s0,104(sp)
ffffffe000201f78:	07010413          	addi	s0,sp,112
ffffffe000201f7c:	fca43423          	sd	a0,-56(s0)
ffffffe000201f80:	fcb43023          	sd	a1,-64(s0)
ffffffe000201f84:	fac43c23          	sd	a2,-72(s0)
ffffffe000201f88:	fad43823          	sd	a3,-80(s0)
ffffffe000201f8c:	fae43423          	sd	a4,-88(s0)
ffffffe000201f90:	faf43023          	sd	a5,-96(s0)
ffffffe000201f94:	f9043c23          	sd	a6,-104(s0)
ffffffe000201f98:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
ffffffe000201f9c:	fc843783          	ld	a5,-56(s0)
ffffffe000201fa0:	fc043703          	ld	a4,-64(s0)
ffffffe000201fa4:	fb843683          	ld	a3,-72(s0)
ffffffe000201fa8:	fb043603          	ld	a2,-80(s0)
ffffffe000201fac:	fa843583          	ld	a1,-88(s0)
ffffffe000201fb0:	fa043503          	ld	a0,-96(s0)
ffffffe000201fb4:	f9843803          	ld	a6,-104(s0)
ffffffe000201fb8:	f9043883          	ld	a7,-112(s0)
ffffffe000201fbc:	00078893          	mv	a7,a5
ffffffe000201fc0:	00070813          	mv	a6,a4
ffffffe000201fc4:	00068513          	mv	a0,a3
ffffffe000201fc8:	00060593          	mv	a1,a2
ffffffe000201fcc:	00058613          	mv	a2,a1
ffffffe000201fd0:	00050693          	mv	a3,a0
ffffffe000201fd4:	00080713          	mv	a4,a6
ffffffe000201fd8:	00088793          	mv	a5,a7
ffffffe000201fdc:	00000073          	ecall
ffffffe000201fe0:	00050513          	mv	a0,a0
ffffffe000201fe4:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
ffffffe000201fe8:	00050793          	mv	a5,a0
ffffffe000201fec:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
ffffffe000201ff0:	00058793          	mv	a5,a1
ffffffe000201ff4:	fcf43c23          	sd	a5,-40(s0)
    return ret;
ffffffe000201ff8:	fd043783          	ld	a5,-48(s0)
ffffffe000201ffc:	fef43023          	sd	a5,-32(s0)
ffffffe000202000:	fd843783          	ld	a5,-40(s0)
ffffffe000202004:	fef43423          	sd	a5,-24(s0)
ffffffe000202008:	fe043703          	ld	a4,-32(s0)
ffffffe00020200c:	fe843783          	ld	a5,-24(s0)
ffffffe000202010:	00070313          	mv	t1,a4
ffffffe000202014:	00078393          	mv	t2,a5
ffffffe000202018:	00030713          	mv	a4,t1
ffffffe00020201c:	00038793          	mv	a5,t2
}
ffffffe000202020:	00070513          	mv	a0,a4
ffffffe000202024:	00078593          	mv	a1,a5
ffffffe000202028:	06813403          	ld	s0,104(sp)
ffffffe00020202c:	07010113          	addi	sp,sp,112
ffffffe000202030:	00008067          	ret

ffffffe000202034 <sbi_set_timer>:
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct sbiret sbi_set_timer(uint64_t stime_value){
ffffffe000202034:	fc010113          	addi	sp,sp,-64
ffffffe000202038:	02113c23          	sd	ra,56(sp)
ffffffe00020203c:	02813823          	sd	s0,48(sp)
ffffffe000202040:	03213423          	sd	s2,40(sp)
ffffffe000202044:	03313023          	sd	s3,32(sp)
ffffffe000202048:	04010413          	addi	s0,sp,64
ffffffe00020204c:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000202050:	00000893          	li	a7,0
ffffffe000202054:	00000813          	li	a6,0
ffffffe000202058:	00000793          	li	a5,0
ffffffe00020205c:	00000713          	li	a4,0
ffffffe000202060:	00000693          	li	a3,0
ffffffe000202064:	fc843603          	ld	a2,-56(s0)
ffffffe000202068:	00000593          	li	a1,0
ffffffe00020206c:	54495537          	lui	a0,0x54495
ffffffe000202070:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000202074:	efdff0ef          	jal	ffffffe000201f70 <sbi_ecall>
ffffffe000202078:	00050713          	mv	a4,a0
ffffffe00020207c:	00058793          	mv	a5,a1
ffffffe000202080:	fce43823          	sd	a4,-48(s0)
ffffffe000202084:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202088:	fd043703          	ld	a4,-48(s0)
ffffffe00020208c:	fd843783          	ld	a5,-40(s0)
ffffffe000202090:	00070913          	mv	s2,a4
ffffffe000202094:	00078993          	mv	s3,a5
ffffffe000202098:	00090713          	mv	a4,s2
ffffffe00020209c:	00098793          	mv	a5,s3
}
ffffffe0002020a0:	00070513          	mv	a0,a4
ffffffe0002020a4:	00078593          	mv	a1,a5
ffffffe0002020a8:	03813083          	ld	ra,56(sp)
ffffffe0002020ac:	03013403          	ld	s0,48(sp)
ffffffe0002020b0:	02813903          	ld	s2,40(sp)
ffffffe0002020b4:	02013983          	ld	s3,32(sp)
ffffffe0002020b8:	04010113          	addi	sp,sp,64
ffffffe0002020bc:	00008067          	ret

ffffffe0002020c0 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe0002020c0:	fc010113          	addi	sp,sp,-64
ffffffe0002020c4:	02113c23          	sd	ra,56(sp)
ffffffe0002020c8:	02813823          	sd	s0,48(sp)
ffffffe0002020cc:	03213423          	sd	s2,40(sp)
ffffffe0002020d0:	03313023          	sd	s3,32(sp)
ffffffe0002020d4:	04010413          	addi	s0,sp,64
ffffffe0002020d8:	00050793          	mv	a5,a0
ffffffe0002020dc:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
ffffffe0002020e0:	fcf44603          	lbu	a2,-49(s0)
ffffffe0002020e4:	00000893          	li	a7,0
ffffffe0002020e8:	00000813          	li	a6,0
ffffffe0002020ec:	00000793          	li	a5,0
ffffffe0002020f0:	00000713          	li	a4,0
ffffffe0002020f4:	00000693          	li	a3,0
ffffffe0002020f8:	00200593          	li	a1,2
ffffffe0002020fc:	44424537          	lui	a0,0x44424
ffffffe000202100:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000202104:	e6dff0ef          	jal	ffffffe000201f70 <sbi_ecall>
ffffffe000202108:	00050713          	mv	a4,a0
ffffffe00020210c:	00058793          	mv	a5,a1
ffffffe000202110:	fce43823          	sd	a4,-48(s0)
ffffffe000202114:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202118:	fd043703          	ld	a4,-48(s0)
ffffffe00020211c:	fd843783          	ld	a5,-40(s0)
ffffffe000202120:	00070913          	mv	s2,a4
ffffffe000202124:	00078993          	mv	s3,a5
ffffffe000202128:	00090713          	mv	a4,s2
ffffffe00020212c:	00098793          	mv	a5,s3
}
ffffffe000202130:	00070513          	mv	a0,a4
ffffffe000202134:	00078593          	mv	a1,a5
ffffffe000202138:	03813083          	ld	ra,56(sp)
ffffffe00020213c:	03013403          	ld	s0,48(sp)
ffffffe000202140:	02813903          	ld	s2,40(sp)
ffffffe000202144:	02013983          	ld	s3,32(sp)
ffffffe000202148:	04010113          	addi	sp,sp,64
ffffffe00020214c:	00008067          	ret

ffffffe000202150 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
ffffffe000202150:	fc010113          	addi	sp,sp,-64
ffffffe000202154:	02113c23          	sd	ra,56(sp)
ffffffe000202158:	02813823          	sd	s0,48(sp)
ffffffe00020215c:	03213423          	sd	s2,40(sp)
ffffffe000202160:	03313023          	sd	s3,32(sp)
ffffffe000202164:	04010413          	addi	s0,sp,64
ffffffe000202168:	fca43423          	sd	a0,-56(s0)
ffffffe00020216c:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
ffffffe000202170:	fc843603          	ld	a2,-56(s0)
ffffffe000202174:	00000893          	li	a7,0
ffffffe000202178:	00000813          	li	a6,0
ffffffe00020217c:	00000793          	li	a5,0
ffffffe000202180:	00000713          	li	a4,0
ffffffe000202184:	fc043683          	ld	a3,-64(s0)
ffffffe000202188:	00000593          	li	a1,0
ffffffe00020218c:	44424537          	lui	a0,0x44424
ffffffe000202190:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000202194:	dddff0ef          	jal	ffffffe000201f70 <sbi_ecall>
ffffffe000202198:	00050713          	mv	a4,a0
ffffffe00020219c:	00058793          	mv	a5,a1
ffffffe0002021a0:	fce43823          	sd	a4,-48(s0)
ffffffe0002021a4:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002021a8:	fd043703          	ld	a4,-48(s0)
ffffffe0002021ac:	fd843783          	ld	a5,-40(s0)
ffffffe0002021b0:	00070913          	mv	s2,a4
ffffffe0002021b4:	00078993          	mv	s3,a5
ffffffe0002021b8:	00090713          	mv	a4,s2
ffffffe0002021bc:	00098793          	mv	a5,s3
}
ffffffe0002021c0:	00070513          	mv	a0,a4
ffffffe0002021c4:	00078593          	mv	a1,a5
ffffffe0002021c8:	03813083          	ld	ra,56(sp)
ffffffe0002021cc:	03013403          	ld	s0,48(sp)
ffffffe0002021d0:	02813903          	ld	s2,40(sp)
ffffffe0002021d4:	02013983          	ld	s3,32(sp)
ffffffe0002021d8:	04010113          	addi	sp,sp,64
ffffffe0002021dc:	00008067          	ret

ffffffe0002021e0 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
ffffffe0002021e0:	fc010113          	addi	sp,sp,-64
ffffffe0002021e4:	02113c23          	sd	ra,56(sp)
ffffffe0002021e8:	02813823          	sd	s0,48(sp)
ffffffe0002021ec:	03213423          	sd	s2,40(sp)
ffffffe0002021f0:	03313023          	sd	s3,32(sp)
ffffffe0002021f4:	04010413          	addi	s0,sp,64
ffffffe0002021f8:	fca43423          	sd	a0,-56(s0)
ffffffe0002021fc:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
ffffffe000202200:	fc843603          	ld	a2,-56(s0)
ffffffe000202204:	00000893          	li	a7,0
ffffffe000202208:	00000813          	li	a6,0
ffffffe00020220c:	00000793          	li	a5,0
ffffffe000202210:	00000713          	li	a4,0
ffffffe000202214:	fc043683          	ld	a3,-64(s0)
ffffffe000202218:	00100593          	li	a1,1
ffffffe00020221c:	44424537          	lui	a0,0x44424
ffffffe000202220:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000202224:	d4dff0ef          	jal	ffffffe000201f70 <sbi_ecall>
ffffffe000202228:	00050713          	mv	a4,a0
ffffffe00020222c:	00058793          	mv	a5,a1
ffffffe000202230:	fce43823          	sd	a4,-48(s0)
ffffffe000202234:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202238:	fd043703          	ld	a4,-48(s0)
ffffffe00020223c:	fd843783          	ld	a5,-40(s0)
ffffffe000202240:	00070913          	mv	s2,a4
ffffffe000202244:	00078993          	mv	s3,a5
ffffffe000202248:	00090713          	mv	a4,s2
ffffffe00020224c:	00098793          	mv	a5,s3
}
ffffffe000202250:	00070513          	mv	a0,a4
ffffffe000202254:	00078593          	mv	a1,a5
ffffffe000202258:	03813083          	ld	ra,56(sp)
ffffffe00020225c:	03013403          	ld	s0,48(sp)
ffffffe000202260:	02813903          	ld	s2,40(sp)
ffffffe000202264:	02013983          	ld	s3,32(sp)
ffffffe000202268:	04010113          	addi	sp,sp,64
ffffffe00020226c:	00008067          	ret

ffffffe000202270 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe000202270:	fc010113          	addi	sp,sp,-64
ffffffe000202274:	02113c23          	sd	ra,56(sp)
ffffffe000202278:	02813823          	sd	s0,48(sp)
ffffffe00020227c:	03213423          	sd	s2,40(sp)
ffffffe000202280:	03313023          	sd	s3,32(sp)
ffffffe000202284:	04010413          	addi	s0,sp,64
ffffffe000202288:	00050793          	mv	a5,a0
ffffffe00020228c:	00058713          	mv	a4,a1
ffffffe000202290:	fcf42623          	sw	a5,-52(s0)
ffffffe000202294:	00070793          	mv	a5,a4
ffffffe000202298:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe00020229c:	fcc46603          	lwu	a2,-52(s0)
ffffffe0002022a0:	fc846683          	lwu	a3,-56(s0)
ffffffe0002022a4:	00000893          	li	a7,0
ffffffe0002022a8:	00000813          	li	a6,0
ffffffe0002022ac:	00000793          	li	a5,0
ffffffe0002022b0:	00000713          	li	a4,0
ffffffe0002022b4:	00000593          	li	a1,0
ffffffe0002022b8:	53525537          	lui	a0,0x53525
ffffffe0002022bc:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe0002022c0:	cb1ff0ef          	jal	ffffffe000201f70 <sbi_ecall>
ffffffe0002022c4:	00050713          	mv	a4,a0
ffffffe0002022c8:	00058793          	mv	a5,a1
ffffffe0002022cc:	fce43823          	sd	a4,-48(s0)
ffffffe0002022d0:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002022d4:	fd043703          	ld	a4,-48(s0)
ffffffe0002022d8:	fd843783          	ld	a5,-40(s0)
ffffffe0002022dc:	00070913          	mv	s2,a4
ffffffe0002022e0:	00078993          	mv	s3,a5
ffffffe0002022e4:	00090713          	mv	a4,s2
ffffffe0002022e8:	00098793          	mv	a5,s3
ffffffe0002022ec:	00070513          	mv	a0,a4
ffffffe0002022f0:	00078593          	mv	a1,a5
ffffffe0002022f4:	03813083          	ld	ra,56(sp)
ffffffe0002022f8:	03013403          	ld	s0,48(sp)
ffffffe0002022fc:	02813903          	ld	s2,40(sp)
ffffffe000202300:	02013983          	ld	s3,32(sp)
ffffffe000202304:	04010113          	addi	sp,sp,64
ffffffe000202308:	00008067          	ret

ffffffe00020230c <sys_write>:
/*
* fd:标准输出即1
* buf:要打印的起始地址
* count:字符串的长度
*/
uint64_t sys_write(unsigned int fd, const char *buf, size_t count){
ffffffe00020230c:	fc010113          	addi	sp,sp,-64
ffffffe000202310:	02113c23          	sd	ra,56(sp)
ffffffe000202314:	02813823          	sd	s0,48(sp)
ffffffe000202318:	04010413          	addi	s0,sp,64
ffffffe00020231c:	00050793          	mv	a5,a0
ffffffe000202320:	fcb43823          	sd	a1,-48(s0)
ffffffe000202324:	fcc43423          	sd	a2,-56(s0)
ffffffe000202328:	fcf42e23          	sw	a5,-36(s0)
    if(fd == 1){//stdout
ffffffe00020232c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202330:	0007871b          	sext.w	a4,a5
ffffffe000202334:	00100793          	li	a5,1
ffffffe000202338:	04f71863          	bne	a4,a5,ffffffe000202388 <sys_write+0x7c>
        for(size_t i = 0;i < count; i++){
ffffffe00020233c:	fe043423          	sd	zero,-24(s0)
ffffffe000202340:	0340006f          	j	ffffffe000202374 <sys_write+0x68>
            printk("%c",buf[i]);
ffffffe000202344:	fd043703          	ld	a4,-48(s0)
ffffffe000202348:	fe843783          	ld	a5,-24(s0)
ffffffe00020234c:	00f707b3          	add	a5,a4,a5
ffffffe000202350:	0007c783          	lbu	a5,0(a5)
ffffffe000202354:	0007879b          	sext.w	a5,a5
ffffffe000202358:	00078593          	mv	a1,a5
ffffffe00020235c:	00002517          	auipc	a0,0x2
ffffffe000202360:	01450513          	addi	a0,a0,20 # ffffffe000204370 <_srodata+0x370>
ffffffe000202364:	6fc010ef          	jal	ffffffe000203a60 <printk>
        for(size_t i = 0;i < count; i++){
ffffffe000202368:	fe843783          	ld	a5,-24(s0)
ffffffe00020236c:	00178793          	addi	a5,a5,1
ffffffe000202370:	fef43423          	sd	a5,-24(s0)
ffffffe000202374:	fe843703          	ld	a4,-24(s0)
ffffffe000202378:	fc843783          	ld	a5,-56(s0)
ffffffe00020237c:	fcf764e3          	bltu	a4,a5,ffffffe000202344 <sys_write+0x38>
        }
        return count;
ffffffe000202380:	fc843783          	ld	a5,-56(s0)
ffffffe000202384:	0080006f          	j	ffffffe00020238c <sys_write+0x80>
    }
    return -1; //其他文件描述符暂不支持
ffffffe000202388:	fff00793          	li	a5,-1
}
ffffffe00020238c:	00078513          	mv	a0,a5
ffffffe000202390:	03813083          	ld	ra,56(sp)
ffffffe000202394:	03013403          	ld	s0,48(sp)
ffffffe000202398:	04010113          	addi	sp,sp,64
ffffffe00020239c:	00008067          	ret

ffffffe0002023a0 <sys_getpid>:

// 172号系统调用sys_getpid:从current中获取当前的pid放入a0中返回，无参数

uint64_t sys_getpid(){
ffffffe0002023a0:	ff010113          	addi	sp,sp,-16
ffffffe0002023a4:	00813423          	sd	s0,8(sp)
ffffffe0002023a8:	01010413          	addi	s0,sp,16
    return current->pid;
ffffffe0002023ac:	00008797          	auipc	a5,0x8
ffffffe0002023b0:	c6478793          	addi	a5,a5,-924 # ffffffe00020a010 <current>
ffffffe0002023b4:	0007b783          	ld	a5,0(a5)
ffffffe0002023b8:	0187b783          	ld	a5,24(a5)
}
ffffffe0002023bc:	00078513          	mv	a0,a5
ffffffe0002023c0:	00813403          	ld	s0,8(sp)
ffffffe0002023c4:	01010113          	addi	sp,sp,16
ffffffe0002023c8:	00008067          	ret

ffffffe0002023cc <syscall>:

void syscall(struct pt_regs *regs)
{
ffffffe0002023cc:	fd010113          	addi	sp,sp,-48
ffffffe0002023d0:	02113423          	sd	ra,40(sp)
ffffffe0002023d4:	02813023          	sd	s0,32(sp)
ffffffe0002023d8:	03010413          	addi	s0,sp,48
ffffffe0002023dc:	fca43c23          	sd	a0,-40(s0)
    uint64_t syscall_num = regs->x17; //a7中存放系统调用号
ffffffe0002023e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002023e4:	0787b783          	ld	a5,120(a5)
ffffffe0002023e8:	fef43423          	sd	a5,-24(s0)
    switch(syscall_num){
ffffffe0002023ec:	fe843703          	ld	a4,-24(s0)
ffffffe0002023f0:	0dc00793          	li	a5,220
ffffffe0002023f4:	08f70063          	beq	a4,a5,ffffffe000202474 <syscall+0xa8>
ffffffe0002023f8:	fe843703          	ld	a4,-24(s0)
ffffffe0002023fc:	0dc00793          	li	a5,220
ffffffe000202400:	08e7e663          	bltu	a5,a4,ffffffe00020248c <syscall+0xc0>
ffffffe000202404:	fe843703          	ld	a4,-24(s0)
ffffffe000202408:	04000793          	li	a5,64
ffffffe00020240c:	00f70a63          	beq	a4,a5,ffffffe000202420 <syscall+0x54>
ffffffe000202410:	fe843703          	ld	a4,-24(s0)
ffffffe000202414:	0ac00793          	li	a5,172
ffffffe000202418:	04f70463          	beq	a4,a5,ffffffe000202460 <syscall+0x94>
ffffffe00020241c:	0700006f          	j	ffffffe00020248c <syscall+0xc0>
        case SYS_WRITE:
            //a0 = fd,a1 = buf,a2 = count
            regs->x10 = sys_write((unsigned int)regs->x10, (const char*)regs->x11, (size_t)regs->x12); //a0-a2中存放参数，返回值放入a0中
ffffffe000202420:	fd843783          	ld	a5,-40(s0)
ffffffe000202424:	0407b783          	ld	a5,64(a5)
ffffffe000202428:	0007871b          	sext.w	a4,a5
ffffffe00020242c:	fd843783          	ld	a5,-40(s0)
ffffffe000202430:	0487b783          	ld	a5,72(a5)
ffffffe000202434:	00078693          	mv	a3,a5
ffffffe000202438:	fd843783          	ld	a5,-40(s0)
ffffffe00020243c:	0507b783          	ld	a5,80(a5)
ffffffe000202440:	00078613          	mv	a2,a5
ffffffe000202444:	00068593          	mv	a1,a3
ffffffe000202448:	00070513          	mv	a0,a4
ffffffe00020244c:	ec1ff0ef          	jal	ffffffe00020230c <sys_write>
ffffffe000202450:	00050713          	mv	a4,a0
ffffffe000202454:	fd843783          	ld	a5,-40(s0)
ffffffe000202458:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe00020245c:	0440006f          	j	ffffffe0002024a0 <syscall+0xd4>
        case SYS_GETPID:
            regs->x10 = sys_getpid(); //无参数，返回值放入a0中
ffffffe000202460:	f41ff0ef          	jal	ffffffe0002023a0 <sys_getpid>
ffffffe000202464:	00050713          	mv	a4,a0
ffffffe000202468:	fd843783          	ld	a5,-40(s0)
ffffffe00020246c:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202470:	0300006f          	j	ffffffe0002024a0 <syscall+0xd4>
        case SYS_CLONE:
            regs->x10 = do_fork(regs);
ffffffe000202474:	fd843503          	ld	a0,-40(s0)
ffffffe000202478:	f78ff0ef          	jal	ffffffe000201bf0 <do_fork>
ffffffe00020247c:	00050713          	mv	a4,a0
ffffffe000202480:	fd843783          	ld	a5,-40(s0)
ffffffe000202484:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202488:	0180006f          	j	ffffffe0002024a0 <syscall+0xd4>
        default:
            printk(RED"[syscall] unknown syscall number: %d\n" RESET, syscall_num);
ffffffe00020248c:	fe843583          	ld	a1,-24(s0)
ffffffe000202490:	00002517          	auipc	a0,0x2
ffffffe000202494:	ee850513          	addi	a0,a0,-280 # ffffffe000204378 <_srodata+0x378>
ffffffe000202498:	5c8010ef          	jal	ffffffe000203a60 <printk>
            break;
ffffffe00020249c:	00000013          	nop
    } 
ffffffe0002024a0:	00000013          	nop
ffffffe0002024a4:	02813083          	ld	ra,40(sp)
ffffffe0002024a8:	02013403          	ld	s0,32(sp)
ffffffe0002024ac:	03010113          	addi	sp,sp,48
ffffffe0002024b0:	00008067          	ret

ffffffe0002024b4 <trap_handler>:
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe0002024b4:	fc010113          	addi	sp,sp,-64
ffffffe0002024b8:	02113c23          	sd	ra,56(sp)
ffffffe0002024bc:	02813823          	sd	s0,48(sp)
ffffffe0002024c0:	04010413          	addi	s0,sp,64
ffffffe0002024c4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002024c8:	fcb43823          	sd	a1,-48(s0)
ffffffe0002024cc:	fcc43423          	sd	a2,-56(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
ffffffe0002024d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002024d4:	03f7d793          	srli	a5,a5,0x3f
ffffffe0002024d8:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
ffffffe0002024dc:	fd843703          	ld	a4,-40(s0)
ffffffe0002024e0:	000017b7          	lui	a5,0x1
ffffffe0002024e4:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002024e8:	00f777b3          	and	a5,a4,a5
ffffffe0002024ec:	fef43023          	sd	a5,-32(s0)

    if(is_interrupt){
ffffffe0002024f0:	fe843783          	ld	a5,-24(s0)
ffffffe0002024f4:	02078a63          	beqz	a5,ffffffe000202528 <trap_handler+0x74>
        // 处理中断
        if (cause == 5) {
ffffffe0002024f8:	fe043703          	ld	a4,-32(s0)
ffffffe0002024fc:	00500793          	li	a5,5
ffffffe000202500:	00f71863          	bne	a4,a5,ffffffe000202510 <trap_handler+0x5c>
            // 时钟中断
            clock_set_next_event();
ffffffe000202504:	de9fd0ef          	jal	ffffffe0002002ec <clock_set_next_event>
            do_timer();
ffffffe000202508:	ac4ff0ef          	jal	ffffffe0002017cc <do_timer>
            // 未知异常 - 用红色显示
            printk(RED "[trap] unknown exception: scause = %lx, sepc = %lx, stval = %lx\n" RESET,
                   scause, sepc, csr_read(stval));
        }
    }
ffffffe00020250c:	0d00006f          	j	ffffffe0002025dc <trap_handler+0x128>
            printk(RED "[trap] unhandled interrupt: scause = %lx, sepc = %lx\n" RESET, scause, sepc);
ffffffe000202510:	fd043603          	ld	a2,-48(s0)
ffffffe000202514:	fd843583          	ld	a1,-40(s0)
ffffffe000202518:	00002517          	auipc	a0,0x2
ffffffe00020251c:	e9050513          	addi	a0,a0,-368 # ffffffe0002043a8 <_srodata+0x3a8>
ffffffe000202520:	540010ef          	jal	ffffffe000203a60 <printk>
ffffffe000202524:	0b80006f          	j	ffffffe0002025dc <trap_handler+0x128>
        if(cause == 8){
ffffffe000202528:	fe043703          	ld	a4,-32(s0)
ffffffe00020252c:	00800793          	li	a5,8
ffffffe000202530:	02f71263          	bne	a4,a5,ffffffe000202554 <trap_handler+0xa0>
            syscall(regs);
ffffffe000202534:	fc843503          	ld	a0,-56(s0)
ffffffe000202538:	e95ff0ef          	jal	ffffffe0002023cc <syscall>
            regs->sepc += 4;
ffffffe00020253c:	fc843783          	ld	a5,-56(s0)
ffffffe000202540:	0f87b783          	ld	a5,248(a5)
ffffffe000202544:	00478713          	addi	a4,a5,4
ffffffe000202548:	fc843783          	ld	a5,-56(s0)
ffffffe00020254c:	0ee7bc23          	sd	a4,248(a5)
ffffffe000202550:	08c0006f          	j	ffffffe0002025dc <trap_handler+0x128>
        else if(cause == 12 || cause == 13 || cause == 15) {
ffffffe000202554:	fe043703          	ld	a4,-32(s0)
ffffffe000202558:	00c00793          	li	a5,12
ffffffe00020255c:	00f70e63          	beq	a4,a5,ffffffe000202578 <trap_handler+0xc4>
ffffffe000202560:	fe043703          	ld	a4,-32(s0)
ffffffe000202564:	00d00793          	li	a5,13
ffffffe000202568:	00f70863          	beq	a4,a5,ffffffe000202578 <trap_handler+0xc4>
ffffffe00020256c:	fe043703          	ld	a4,-32(s0)
ffffffe000202570:	00f00793          	li	a5,15
ffffffe000202574:	04f71263          	bne	a4,a5,ffffffe0002025b8 <trap_handler+0x104>
                   current->pid, sepc, csr_read(stval), cause);
ffffffe000202578:	00008797          	auipc	a5,0x8
ffffffe00020257c:	a9878793          	addi	a5,a5,-1384 # ffffffe00020a010 <current>
ffffffe000202580:	0007b783          	ld	a5,0(a5)
            printk(CYAN "[trap.c,bindao,do_page_fault] [PID = %d PC = 0x%lx] valid page fault at " RESET YELLOW "`0x%lx`" RESET " with cause %ld\n",
ffffffe000202584:	0187b783          	ld	a5,24(a5)
                   current->pid, sepc, csr_read(stval), cause);
ffffffe000202588:	14302773          	csrr	a4,stval
ffffffe00020258c:	00070093          	mv	ra,a4
ffffffe000202590:	00008693          	mv	a3,ra
            printk(CYAN "[trap.c,bindao,do_page_fault] [PID = %d PC = 0x%lx] valid page fault at " RESET YELLOW "`0x%lx`" RESET " with cause %ld\n",
ffffffe000202594:	fe043703          	ld	a4,-32(s0)
ffffffe000202598:	fd043603          	ld	a2,-48(s0)
ffffffe00020259c:	00078593          	mv	a1,a5
ffffffe0002025a0:	00002517          	auipc	a0,0x2
ffffffe0002025a4:	e4850513          	addi	a0,a0,-440 # ffffffe0002043e8 <_srodata+0x3e8>
ffffffe0002025a8:	4b8010ef          	jal	ffffffe000203a60 <printk>
            do_page_fault(regs);
ffffffe0002025ac:	fc843503          	ld	a0,-56(s0)
ffffffe0002025b0:	dd1fe0ef          	jal	ffffffe000201380 <do_page_fault>
ffffffe0002025b4:	0280006f          	j	ffffffe0002025dc <trap_handler+0x128>
                   scause, sepc, csr_read(stval));
ffffffe0002025b8:	143027f3          	csrr	a5,stval
ffffffe0002025bc:	00078093          	mv	ra,a5
ffffffe0002025c0:	00008793          	mv	a5,ra
            printk(RED "[trap] unknown exception: scause = %lx, sepc = %lx, stval = %lx\n" RESET,
ffffffe0002025c4:	00078693          	mv	a3,a5
ffffffe0002025c8:	fd043603          	ld	a2,-48(s0)
ffffffe0002025cc:	fd843583          	ld	a1,-40(s0)
ffffffe0002025d0:	00002517          	auipc	a0,0x2
ffffffe0002025d4:	e9050513          	addi	a0,a0,-368 # ffffffe000204460 <_srodata+0x460>
ffffffe0002025d8:	488010ef          	jal	ffffffe000203a60 <printk>
ffffffe0002025dc:	00000013          	nop
ffffffe0002025e0:	03813083          	ld	ra,56(sp)
ffffffe0002025e4:	03013403          	ld	s0,48(sp)
ffffffe0002025e8:	04010113          	addi	sp,sp,64
ffffffe0002025ec:	00008067          	ret

ffffffe0002025f0 <setup_vm>:
// static inline uint64_t pg_round_up(uint64_t addr) {
//     return (addr + PGSIZE - 1) & ~(PGSIZE - 1);
// }

/* setup_vm: 建立 early 1GiB 映射（根页表的每项对应 1GiB） */
void setup_vm() {
ffffffe0002025f0:	fb010113          	addi	sp,sp,-80
ffffffe0002025f4:	04813423          	sd	s0,72(sp)
ffffffe0002025f8:	05010413          	addi	s0,sp,80

    /* 清零根页表 */
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;
ffffffe0002025fc:	fe042623          	sw	zero,-20(s0)
ffffffe000202600:	0280006f          	j	ffffffe000202628 <setup_vm+0x38>
ffffffe000202604:	00009717          	auipc	a4,0x9
ffffffe000202608:	9fc70713          	addi	a4,a4,-1540 # ffffffe00020b000 <early_pgtbl>
ffffffe00020260c:	fec42783          	lw	a5,-20(s0)
ffffffe000202610:	00379793          	slli	a5,a5,0x3
ffffffe000202614:	00f707b3          	add	a5,a4,a5
ffffffe000202618:	0007b023          	sd	zero,0(a5)
ffffffe00020261c:	fec42783          	lw	a5,-20(s0)
ffffffe000202620:	0017879b          	addiw	a5,a5,1
ffffffe000202624:	fef42623          	sw	a5,-20(s0)
ffffffe000202628:	fec42783          	lw	a5,-20(s0)
ffffffe00020262c:	0007871b          	sext.w	a4,a5
ffffffe000202630:	1ff00793          	li	a5,511
ffffffe000202634:	fce7d8e3          	bge	a5,a4,ffffffe000202604 <setup_vm+0x14>

    /* 注意：使用 0x80000000 而不是十进制 */
    uint64_t pa_base = 0x80000000UL; /* PHY_START */
ffffffe000202638:	00100793          	li	a5,1
ffffffe00020263c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202640:	fef43023          	sd	a5,-32(s0)

    /* identity mapping: VA == PA for the kernel physical region (one 1GiB slot) */
    {
        uint64_t va = PHY_START;
ffffffe000202644:	00100793          	li	a5,1
ffffffe000202648:	01f79793          	slli	a5,a5,0x1f
ffffffe00020264c:	fcf43c23          	sd	a5,-40(s0)
        uint64_t idx = (va >> 30) & 0x1FF; /* 9 bits */
ffffffe000202650:	fd843783          	ld	a5,-40(s0)
ffffffe000202654:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202658:	1ff7f793          	andi	a5,a5,511
ffffffe00020265c:	fcf43823          	sd	a5,-48(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000202660:	fe043783          	ld	a5,-32(s0)
ffffffe000202664:	00c7d793          	srli	a5,a5,0xc
ffffffe000202668:	fcf43423          	sd	a5,-56(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe00020266c:	fc843783          	ld	a5,-56(s0)
ffffffe000202670:	00a79793          	slli	a5,a5,0xa
ffffffe000202674:	00f7e713          	ori	a4,a5,15
ffffffe000202678:	00009697          	auipc	a3,0x9
ffffffe00020267c:	98868693          	addi	a3,a3,-1656 # ffffffe00020b000 <early_pgtbl>
ffffffe000202680:	fd043783          	ld	a5,-48(s0)
ffffffe000202684:	00379793          	slli	a5,a5,0x3
ffffffe000202688:	00f687b3          	add	a5,a3,a5
ffffffe00020268c:	00e7b023          	sd	a4,0(a5)
    }

    /* direct mapping at VM_START: VA = VM_START -> PA = PHY_START */
    {
        uint64_t va = PHY_START+PA2VA_OFFSET;
ffffffe000202690:	fff00793          	li	a5,-1
ffffffe000202694:	02579793          	slli	a5,a5,0x25
ffffffe000202698:	fcf43023          	sd	a5,-64(s0)
        uint64_t idx = (va >> 30) & 0x1FF;
ffffffe00020269c:	fc043783          	ld	a5,-64(s0)
ffffffe0002026a0:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002026a4:	1ff7f793          	andi	a5,a5,511
ffffffe0002026a8:	faf43c23          	sd	a5,-72(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe0002026ac:	fe043783          	ld	a5,-32(s0)
ffffffe0002026b0:	00c7d793          	srli	a5,a5,0xc
ffffffe0002026b4:	faf43823          	sd	a5,-80(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe0002026b8:	fb043783          	ld	a5,-80(s0)
ffffffe0002026bc:	00a79793          	slli	a5,a5,0xa
ffffffe0002026c0:	00f7e713          	ori	a4,a5,15
ffffffe0002026c4:	00009697          	auipc	a3,0x9
ffffffe0002026c8:	93c68693          	addi	a3,a3,-1732 # ffffffe00020b000 <early_pgtbl>
ffffffe0002026cc:	fb843783          	ld	a5,-72(s0)
ffffffe0002026d0:	00379793          	slli	a5,a5,0x3
ffffffe0002026d4:	00f687b3          	add	a5,a3,a5
ffffffe0002026d8:	00e7b023          	sd	a4,0(a5)
    }
}
ffffffe0002026dc:	00000013          	nop
ffffffe0002026e0:	04813403          	ld	s0,72(sp)
ffffffe0002026e4:	05010113          	addi	sp,sp,80
ffffffe0002026e8:	00008067          	ret

ffffffe0002026ec <create_mapping>:
 * 若遍历发现中间页表项无效（V=0），则分配一页作为下一级页表（使用 kalloc）
 * 注意：写入页表项时需要写物理 PPN（physical >> 12）
 */

/* create_mapping: 将 [va, va+sz) 映射到 [pa, pa+sz), 使用 4KiB 叶子页 */
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe0002026ec:	f7010113          	addi	sp,sp,-144
ffffffe0002026f0:	08113423          	sd	ra,136(sp)
ffffffe0002026f4:	08813023          	sd	s0,128(sp)
ffffffe0002026f8:	09010413          	addi	s0,sp,144
ffffffe0002026fc:	f8a43c23          	sd	a0,-104(s0)
ffffffe000202700:	f8b43823          	sd	a1,-112(s0)
ffffffe000202704:	f8c43423          	sd	a2,-120(s0)
ffffffe000202708:	f8d43023          	sd	a3,-128(s0)
ffffffe00020270c:	f6e43c23          	sd	a4,-136(s0)
     * perm 为映射的权限（即页表项的低 8 位）
     *
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
    printk("[vm.c,52,create_mapping] root: %lx, [%lx, %lx) -> [%lx, %lx), perm: %lx\n",
ffffffe000202710:	f9843583          	ld	a1,-104(s0)
ffffffe000202714:	f8843703          	ld	a4,-120(s0)
ffffffe000202718:	f8043783          	ld	a5,-128(s0)
ffffffe00020271c:	00f706b3          	add	a3,a4,a5
ffffffe000202720:	f9043703          	ld	a4,-112(s0)
ffffffe000202724:	f8043783          	ld	a5,-128(s0)
ffffffe000202728:	00f707b3          	add	a5,a4,a5
ffffffe00020272c:	f7843803          	ld	a6,-136(s0)
ffffffe000202730:	f9043703          	ld	a4,-112(s0)
ffffffe000202734:	f8843603          	ld	a2,-120(s0)
ffffffe000202738:	00002517          	auipc	a0,0x2
ffffffe00020273c:	d7850513          	addi	a0,a0,-648 # ffffffe0002044b0 <_srodata+0x4b0>
ffffffe000202740:	320010ef          	jal	ffffffe000203a60 <printk>
           (uint64_t)pgtbl, pa, pa + sz, va, va + sz, perm);

    uint64_t start  = PGROUNDDOWN(va);
ffffffe000202744:	f9043703          	ld	a4,-112(s0)
ffffffe000202748:	fffff7b7          	lui	a5,0xfffff
ffffffe00020274c:	00f777b3          	and	a5,a4,a5
ffffffe000202750:	fef43423          	sd	a5,-24(s0)
    uint64_t last   = PGROUNDDOWN(va + sz - 1);
ffffffe000202754:	f9043703          	ld	a4,-112(s0)
ffffffe000202758:	f8043783          	ld	a5,-128(s0)
ffffffe00020275c:	00f707b3          	add	a5,a4,a5
ffffffe000202760:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <VM_END+0xffffefff>
ffffffe000202764:	fffff7b7          	lui	a5,0xfffff
ffffffe000202768:	00f777b3          	and	a5,a4,a5
ffffffe00020276c:	fef43023          	sd	a5,-32(s0)

    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000202770:	17c0006f          	j	ffffffe0002028ec <create_mapping+0x200>
        //为每一页建立页表项
        uint64_t vpn2 = (start >> 30) & 0x1FF;
ffffffe000202774:	fe843783          	ld	a5,-24(s0)
ffffffe000202778:	01e7d793          	srli	a5,a5,0x1e
ffffffe00020277c:	1ff7f793          	andi	a5,a5,511
ffffffe000202780:	fcf43c23          	sd	a5,-40(s0)
        uint64_t vpn1 = (start >> 21) & 0x1FF;
ffffffe000202784:	fe843783          	ld	a5,-24(s0)
ffffffe000202788:	0157d793          	srli	a5,a5,0x15
ffffffe00020278c:	1ff7f793          	andi	a5,a5,511
ffffffe000202790:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn0 = (start >> 12) & 0x1FF;
ffffffe000202794:	fe843783          	ld	a5,-24(s0)
ffffffe000202798:	00c7d793          	srli	a5,a5,0xc
ffffffe00020279c:	1ff7f793          	andi	a5,a5,511
ffffffe0002027a0:	fcf43423          	sd	a5,-56(s0)

        if(!(pgtbl[vpn2] & 0x1)){
ffffffe0002027a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002027a8:	00379793          	slli	a5,a5,0x3
ffffffe0002027ac:	f9843703          	ld	a4,-104(s0)
ffffffe0002027b0:	00f707b3          	add	a5,a4,a5
ffffffe0002027b4:	0007b783          	ld	a5,0(a5) # fffffffffffff000 <VM_END+0xfffff000>
ffffffe0002027b8:	0017f793          	andi	a5,a5,1
ffffffe0002027bc:	02079e63          	bnez	a5,ffffffe0002027f8 <create_mapping+0x10c>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe0002027c0:	b28fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe0002027c4:	fca43023          	sd	a0,-64(s0)
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe0002027c8:	fc043703          	ld	a4,-64(s0)
ffffffe0002027cc:	04100793          	li	a5,65
ffffffe0002027d0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002027d4:	00f707b3          	add	a5,a4,a5
ffffffe0002027d8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002027dc:	00a79713          	slli	a4,a5,0xa
ffffffe0002027e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002027e4:	00379793          	slli	a5,a5,0x3
ffffffe0002027e8:	f9843683          	ld	a3,-104(s0)
ffffffe0002027ec:	00f687b3          	add	a5,a3,a5
ffffffe0002027f0:	00176713          	ori	a4,a4,1
ffffffe0002027f4:	00e7b023          	sd	a4,0(a5)
        }

        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
ffffffe0002027f8:	fd843783          	ld	a5,-40(s0)
ffffffe0002027fc:	00379793          	slli	a5,a5,0x3
ffffffe000202800:	f9843703          	ld	a4,-104(s0)
ffffffe000202804:	00f707b3          	add	a5,a4,a5
ffffffe000202808:	0007b783          	ld	a5,0(a5)
ffffffe00020280c:	00a7d793          	srli	a5,a5,0xa
ffffffe000202810:	00c79713          	slli	a4,a5,0xc
ffffffe000202814:	fbf00793          	li	a5,-65
ffffffe000202818:	01f79793          	slli	a5,a5,0x1f
ffffffe00020281c:	00f707b3          	add	a5,a4,a5
ffffffe000202820:	faf43c23          	sd	a5,-72(s0)
        if(!(table1[vpn1] & 0x1)){
ffffffe000202824:	fd043783          	ld	a5,-48(s0)
ffffffe000202828:	00379793          	slli	a5,a5,0x3
ffffffe00020282c:	fb843703          	ld	a4,-72(s0)
ffffffe000202830:	00f707b3          	add	a5,a4,a5
ffffffe000202834:	0007b783          	ld	a5,0(a5)
ffffffe000202838:	0017f793          	andi	a5,a5,1
ffffffe00020283c:	02079e63          	bnez	a5,ffffffe000202878 <create_mapping+0x18c>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000202840:	aa8fe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000202844:	faa43823          	sd	a0,-80(s0)
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000202848:	fb043703          	ld	a4,-80(s0)
ffffffe00020284c:	04100793          	li	a5,65
ffffffe000202850:	01f79793          	slli	a5,a5,0x1f
ffffffe000202854:	00f707b3          	add	a5,a4,a5
ffffffe000202858:	00c7d793          	srli	a5,a5,0xc
ffffffe00020285c:	00a79713          	slli	a4,a5,0xa
ffffffe000202860:	fd043783          	ld	a5,-48(s0)
ffffffe000202864:	00379793          	slli	a5,a5,0x3
ffffffe000202868:	fb843683          	ld	a3,-72(s0)
ffffffe00020286c:	00f687b3          	add	a5,a3,a5
ffffffe000202870:	00176713          	ori	a4,a4,1
ffffffe000202874:	00e7b023          	sd	a4,0(a5)
        }
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);
ffffffe000202878:	fd043783          	ld	a5,-48(s0)
ffffffe00020287c:	00379793          	slli	a5,a5,0x3
ffffffe000202880:	fb843703          	ld	a4,-72(s0)
ffffffe000202884:	00f707b3          	add	a5,a4,a5
ffffffe000202888:	0007b783          	ld	a5,0(a5)
ffffffe00020288c:	00a7d793          	srli	a5,a5,0xa
ffffffe000202890:	00c79713          	slli	a4,a5,0xc
ffffffe000202894:	fbf00793          	li	a5,-65
ffffffe000202898:	01f79793          	slli	a5,a5,0x1f
ffffffe00020289c:	00f707b3          	add	a5,a4,a5
ffffffe0002028a0:	faf43423          	sd	a5,-88(s0)

        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
ffffffe0002028a4:	f8843783          	ld	a5,-120(s0)
ffffffe0002028a8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002028ac:	00a79693          	slli	a3,a5,0xa
ffffffe0002028b0:	fc843783          	ld	a5,-56(s0)
ffffffe0002028b4:	00379793          	slli	a5,a5,0x3
ffffffe0002028b8:	fa843703          	ld	a4,-88(s0)
ffffffe0002028bc:	00f707b3          	add	a5,a4,a5
ffffffe0002028c0:	f7843703          	ld	a4,-136(s0)
ffffffe0002028c4:	00e6e733          	or	a4,a3,a4
ffffffe0002028c8:	00e7b023          	sd	a4,0(a5)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe0002028cc:	fe843703          	ld	a4,-24(s0)
ffffffe0002028d0:	000017b7          	lui	a5,0x1
ffffffe0002028d4:	00f707b3          	add	a5,a4,a5
ffffffe0002028d8:	fef43423          	sd	a5,-24(s0)
ffffffe0002028dc:	f8843703          	ld	a4,-120(s0)
ffffffe0002028e0:	000017b7          	lui	a5,0x1
ffffffe0002028e4:	00f707b3          	add	a5,a4,a5
ffffffe0002028e8:	f8f43423          	sd	a5,-120(s0)
ffffffe0002028ec:	fe843703          	ld	a4,-24(s0)
ffffffe0002028f0:	fe043783          	ld	a5,-32(s0)
ffffffe0002028f4:	e8e7f0e3          	bgeu	a5,a4,ffffffe000202774 <create_mapping+0x88>
    }
}
ffffffe0002028f8:	00000013          	nop
ffffffe0002028fc:	00000013          	nop
ffffffe000202900:	08813083          	ld	ra,136(sp)
ffffffe000202904:	08013403          	ld	s0,128(sp)
ffffffe000202908:	09010113          	addi	sp,sp,144
ffffffe00020290c:	00008067          	ret

ffffffe000202910 <setup_vm_final>:

void setup_vm_final() {
ffffffe000202910:	fd010113          	addi	sp,sp,-48
ffffffe000202914:	02113423          	sd	ra,40(sp)
ffffffe000202918:	02813023          	sd	s0,32(sp)
ffffffe00020291c:	03010413          	addi	s0,sp,48
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000202920:	00001637          	lui	a2,0x1
ffffffe000202924:	00000593          	li	a1,0
ffffffe000202928:	00009517          	auipc	a0,0x9
ffffffe00020292c:	6d850513          	addi	a0,a0,1752 # ffffffe00020c000 <swapper_pg_dir>
ffffffe000202930:	250010ef          	jal	ffffffe000203b80 <memset>
    // mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
ffffffe000202934:	ffffd597          	auipc	a1,0xffffd
ffffffe000202938:	6cc58593          	addi	a1,a1,1740 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
ffffffe00020293c:	ffffd717          	auipc	a4,0xffffd
ffffffe000202940:	6c470713          	addi	a4,a4,1732 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202944:	04100793          	li	a5,65
ffffffe000202948:	01f79793          	slli	a5,a5,0x1f
ffffffe00020294c:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000202950:	00001717          	auipc	a4,0x1
ffffffe000202954:	31c70713          	addi	a4,a4,796 # ffffffe000203c6c <_etext>
ffffffe000202958:	ffffd797          	auipc	a5,0xffffd
ffffffe00020295c:	6a878793          	addi	a5,a5,1704 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202960:	40f707b3          	sub	a5,a4,a5
ffffffe000202964:	00b00713          	li	a4,11
ffffffe000202968:	00078693          	mv	a3,a5
ffffffe00020296c:	00009517          	auipc	a0,0x9
ffffffe000202970:	69450513          	addi	a0,a0,1684 # ffffffe00020c000 <swapper_pg_dir>
ffffffe000202974:	d79ff0ef          	jal	ffffffe0002026ec <create_mapping>
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
ffffffe000202978:	00001597          	auipc	a1,0x1
ffffffe00020297c:	68858593          	addi	a1,a1,1672 # ffffffe000204000 <_srodata>
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
ffffffe000202980:	00001717          	auipc	a4,0x1
ffffffe000202984:	68070713          	addi	a4,a4,1664 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202988:	04100793          	li	a5,65
ffffffe00020298c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202990:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000202994:	00002717          	auipc	a4,0x2
ffffffe000202998:	bc470713          	addi	a4,a4,-1084 # ffffffe000204558 <_erodata>
ffffffe00020299c:	00001797          	auipc	a5,0x1
ffffffe0002029a0:	66478793          	addi	a5,a5,1636 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe0002029a4:	40f707b3          	sub	a5,a4,a5
ffffffe0002029a8:	00300713          	li	a4,3
ffffffe0002029ac:	00078693          	mv	a3,a5
ffffffe0002029b0:	00009517          	auipc	a0,0x9
ffffffe0002029b4:	65050513          	addi	a0,a0,1616 # ffffffe00020c000 <swapper_pg_dir>
ffffffe0002029b8:	d35ff0ef          	jal	ffffffe0002026ec <create_mapping>
                    (uint64_t)_sdata,
                    pa_sdata,
                    PHY_END - pa_sdata,  // 正确大小
                    PTE_W | PTE_R | PTE_V);
    */
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
ffffffe0002029bc:	00002717          	auipc	a4,0x2
ffffffe0002029c0:	64470713          	addi	a4,a4,1604 # ffffffe000205000 <TIMECLOCK>
ffffffe0002029c4:	04100793          	li	a5,65
ffffffe0002029c8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002029cc:	00f707b3          	add	a5,a4,a5
ffffffe0002029d0:	fef43423          	sd	a5,-24(s0)
    create_mapping(swapper_pg_dir,
ffffffe0002029d4:	00002597          	auipc	a1,0x2
ffffffe0002029d8:	62c58593          	addi	a1,a1,1580 # ffffffe000205000 <TIMECLOCK>
ffffffe0002029dc:	fe843603          	ld	a2,-24(s0)
                   (uint64_t)_sdata,
                   pa_sdata,
                   PHY_END - pa_sdata,
ffffffe0002029e0:	01100793          	li	a5,17
ffffffe0002029e4:	01b79713          	slli	a4,a5,0x1b
ffffffe0002029e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002029ec:	40f707b3          	sub	a5,a4,a5
    create_mapping(swapper_pg_dir,
ffffffe0002029f0:	00700713          	li	a4,7
ffffffe0002029f4:	00078693          	mv	a3,a5
ffffffe0002029f8:	00009517          	auipc	a0,0x9
ffffffe0002029fc:	60850513          	addi	a0,a0,1544 # ffffffe00020c000 <swapper_pg_dir>
ffffffe000202a00:	cedff0ef          	jal	ffffffe0002026ec <create_mapping>
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
ffffffe000202a04:	00009717          	auipc	a4,0x9
ffffffe000202a08:	5fc70713          	addi	a4,a4,1532 # ffffffe00020c000 <swapper_pg_dir>
ffffffe000202a0c:	04100793          	li	a5,65
ffffffe000202a10:	01f79793          	slli	a5,a5,0x1f
ffffffe000202a14:	00f707b3          	add	a5,a4,a5
ffffffe000202a18:	00c7d793          	srli	a5,a5,0xc
ffffffe000202a1c:	fef43023          	sd	a5,-32(s0)
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
ffffffe000202a20:	fe043703          	ld	a4,-32(s0)
ffffffe000202a24:	fff00793          	li	a5,-1
ffffffe000202a28:	03f79793          	slli	a5,a5,0x3f
ffffffe000202a2c:	00f767b3          	or	a5,a4,a5
ffffffe000202a30:	fcf43c23          	sd	a5,-40(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_val));
ffffffe000202a34:	fd843783          	ld	a5,-40(s0)
ffffffe000202a38:	18079073          	csrw	satp,a5
    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe000202a3c:	12000073          	sfence.vma
    return;
ffffffe000202a40:	00000013          	nop
}
ffffffe000202a44:	02813083          	ld	ra,40(sp)
ffffffe000202a48:	02013403          	ld	s0,32(sp)
ffffffe000202a4c:	03010113          	addi	sp,sp,48
ffffffe000202a50:	00008067          	ret

ffffffe000202a54 <get_pte>:
   * @va: 虚拟地址
   *
   * 返回指定虚拟地址对应的页表项(PTE)
   * 如果页表项不存在，返回0
   */
  uint64_t get_pte(uint64_t *pgd, uint64_t va) {
ffffffe000202a54:	fb010113          	addi	sp,sp,-80
ffffffe000202a58:	04813423          	sd	s0,72(sp)
ffffffe000202a5c:	05010413          	addi	s0,sp,80
ffffffe000202a60:	faa43c23          	sd	a0,-72(s0)
ffffffe000202a64:	fab43823          	sd	a1,-80(s0)
      uint64_t vpn2 = (va >> 30) & 0x1FF;  // 第39-31位
ffffffe000202a68:	fb043783          	ld	a5,-80(s0)
ffffffe000202a6c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202a70:	1ff7f793          	andi	a5,a5,511
ffffffe000202a74:	fef43423          	sd	a5,-24(s0)
      uint64_t vpn1 = (va >> 21) & 0x1FF;  // 第30-22位
ffffffe000202a78:	fb043783          	ld	a5,-80(s0)
ffffffe000202a7c:	0157d793          	srli	a5,a5,0x15
ffffffe000202a80:	1ff7f793          	andi	a5,a5,511
ffffffe000202a84:	fef43023          	sd	a5,-32(s0)
      uint64_t vpn0 = (va >> 12) & 0x1FF;  // 第21-12位
ffffffe000202a88:	fb043783          	ld	a5,-80(s0)
ffffffe000202a8c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202a90:	1ff7f793          	andi	a5,a5,511
ffffffe000202a94:	fcf43c23          	sd	a5,-40(s0)

      // 检查二级页表是否存在
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
ffffffe000202a98:	fe843783          	ld	a5,-24(s0)
ffffffe000202a9c:	00379793          	slli	a5,a5,0x3
ffffffe000202aa0:	fb843703          	ld	a4,-72(s0)
ffffffe000202aa4:	00f707b3          	add	a5,a4,a5
ffffffe000202aa8:	0007b783          	ld	a5,0(a5)
ffffffe000202aac:	00a7d793          	srli	a5,a5,0xa
ffffffe000202ab0:	00c79713          	slli	a4,a5,0xc
   + PA2VA_OFFSET);
ffffffe000202ab4:	fbf00793          	li	a5,-65
ffffffe000202ab8:	01f79793          	slli	a5,a5,0x1f
ffffffe000202abc:	00f707b3          	add	a5,a4,a5
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
ffffffe000202ac0:	fcf43823          	sd	a5,-48(s0)
      if (!(pgd[vpn2] & PTE_V)) {
ffffffe000202ac4:	fe843783          	ld	a5,-24(s0)
ffffffe000202ac8:	00379793          	slli	a5,a5,0x3
ffffffe000202acc:	fb843703          	ld	a4,-72(s0)
ffffffe000202ad0:	00f707b3          	add	a5,a4,a5
ffffffe000202ad4:	0007b783          	ld	a5,0(a5)
ffffffe000202ad8:	0017f793          	andi	a5,a5,1
ffffffe000202adc:	00079663          	bnez	a5,ffffffe000202ae8 <get_pte+0x94>
          return 0;  // 页表不存在
ffffffe000202ae0:	00000793          	li	a5,0
ffffffe000202ae4:	0680006f          	j	ffffffe000202b4c <get_pte+0xf8>
      }

      // 检查一级页表是否存在
      uint64_t *table0 = (uint64_t*)(((table1[vpn1] >> 10) <<
ffffffe000202ae8:	fe043783          	ld	a5,-32(s0)
ffffffe000202aec:	00379793          	slli	a5,a5,0x3
ffffffe000202af0:	fd043703          	ld	a4,-48(s0)
ffffffe000202af4:	00f707b3          	add	a5,a4,a5
ffffffe000202af8:	0007b783          	ld	a5,0(a5)
ffffffe000202afc:	00a7d793          	srli	a5,a5,0xa
ffffffe000202b00:	00c79713          	slli	a4,a5,0xc
  12) + PA2VA_OFFSET);
ffffffe000202b04:	fbf00793          	li	a5,-65
ffffffe000202b08:	01f79793          	slli	a5,a5,0x1f
ffffffe000202b0c:	00f707b3          	add	a5,a4,a5
      uint64_t *table0 = (uint64_t*)(((table1[vpn1] >> 10) <<
ffffffe000202b10:	fcf43423          	sd	a5,-56(s0)
      if (!(table1[vpn1] & PTE_V)) {
ffffffe000202b14:	fe043783          	ld	a5,-32(s0)
ffffffe000202b18:	00379793          	slli	a5,a5,0x3
ffffffe000202b1c:	fd043703          	ld	a4,-48(s0)
ffffffe000202b20:	00f707b3          	add	a5,a4,a5
ffffffe000202b24:	0007b783          	ld	a5,0(a5)
ffffffe000202b28:	0017f793          	andi	a5,a5,1
ffffffe000202b2c:	00079663          	bnez	a5,ffffffe000202b38 <get_pte+0xe4>
          return 0;  // 页表不存在
ffffffe000202b30:	00000793          	li	a5,0
ffffffe000202b34:	0180006f          	j	ffffffe000202b4c <get_pte+0xf8>
      }

      // 返回PTE
      return table0[vpn0];
ffffffe000202b38:	fd843783          	ld	a5,-40(s0)
ffffffe000202b3c:	00379793          	slli	a5,a5,0x3
ffffffe000202b40:	fc843703          	ld	a4,-56(s0)
ffffffe000202b44:	00f707b3          	add	a5,a4,a5
ffffffe000202b48:	0007b783          	ld	a5,0(a5)
ffffffe000202b4c:	00078513          	mv	a0,a5
ffffffe000202b50:	04813403          	ld	s0,72(sp)
ffffffe000202b54:	05010113          	addi	sp,sp,80
ffffffe000202b58:	00008067          	ret

ffffffe000202b5c <start_kernel>:
#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
ffffffe000202b5c:	ff010113          	addi	sp,sp,-16
ffffffe000202b60:	00113423          	sd	ra,8(sp)
ffffffe000202b64:	00813023          	sd	s0,0(sp)
ffffffe000202b68:	01010413          	addi	s0,sp,16
    // printk("2024");
    // printk(" ZJU Operating System\n");

    // OS boot 完成后立即调度 uapp 运行
    schedule();
ffffffe000202b6c:	ce1fe0ef          	jal	ffffffe00020184c <schedule>

    test();
ffffffe000202b70:	01c000ef          	jal	ffffffe000202b8c <test>
    return 0;
ffffffe000202b74:	00000793          	li	a5,0
ffffffe000202b78:	00078513          	mv	a0,a5
ffffffe000202b7c:	00813083          	ld	ra,8(sp)
ffffffe000202b80:	00013403          	ld	s0,0(sp)
ffffffe000202b84:	01010113          	addi	sp,sp,16
ffffffe000202b88:	00008067          	ret

ffffffe000202b8c <test>:
// }




void test() {
ffffffe000202b8c:	fe010113          	addi	sp,sp,-32
ffffffe000202b90:	00813c23          	sd	s0,24(sp)
ffffffe000202b94:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
ffffffe000202b98:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
ffffffe000202b9c:	fec42783          	lw	a5,-20(s0)
ffffffe000202ba0:	0017879b          	addiw	a5,a5,1
ffffffe000202ba4:	fef42623          	sw	a5,-20(s0)
ffffffe000202ba8:	fec42783          	lw	a5,-20(s0)
ffffffe000202bac:	00078713          	mv	a4,a5
ffffffe000202bb0:	1dcd67b7          	lui	a5,0x1dcd6
ffffffe000202bb4:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <PHY_SIZE+0x15cd6500>
ffffffe000202bb8:	02f767bb          	remw	a5,a4,a5
ffffffe000202bbc:	0007879b          	sext.w	a5,a5
ffffffe000202bc0:	fc079ee3          	bnez	a5,ffffffe000202b9c <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
ffffffe000202bc4:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
ffffffe000202bc8:	fd5ff06f          	j	ffffffe000202b9c <test+0x10>

ffffffe000202bcc <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000202bcc:	fe010113          	addi	sp,sp,-32
ffffffe000202bd0:	00113c23          	sd	ra,24(sp)
ffffffe000202bd4:	00813823          	sd	s0,16(sp)
ffffffe000202bd8:	02010413          	addi	s0,sp,32
ffffffe000202bdc:	00050793          	mv	a5,a0
ffffffe000202be0:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202be4:	fec42783          	lw	a5,-20(s0)
ffffffe000202be8:	0ff7f793          	zext.b	a5,a5
ffffffe000202bec:	00078513          	mv	a0,a5
ffffffe000202bf0:	cd0ff0ef          	jal	ffffffe0002020c0 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202bf4:	fec42783          	lw	a5,-20(s0)
ffffffe000202bf8:	0ff7f793          	zext.b	a5,a5
ffffffe000202bfc:	0007879b          	sext.w	a5,a5
}
ffffffe000202c00:	00078513          	mv	a0,a5
ffffffe000202c04:	01813083          	ld	ra,24(sp)
ffffffe000202c08:	01013403          	ld	s0,16(sp)
ffffffe000202c0c:	02010113          	addi	sp,sp,32
ffffffe000202c10:	00008067          	ret

ffffffe000202c14 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000202c14:	fe010113          	addi	sp,sp,-32
ffffffe000202c18:	00813c23          	sd	s0,24(sp)
ffffffe000202c1c:	02010413          	addi	s0,sp,32
ffffffe000202c20:	00050793          	mv	a5,a0
ffffffe000202c24:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000202c28:	fec42783          	lw	a5,-20(s0)
ffffffe000202c2c:	0007871b          	sext.w	a4,a5
ffffffe000202c30:	02000793          	li	a5,32
ffffffe000202c34:	02f70263          	beq	a4,a5,ffffffe000202c58 <isspace+0x44>
ffffffe000202c38:	fec42783          	lw	a5,-20(s0)
ffffffe000202c3c:	0007871b          	sext.w	a4,a5
ffffffe000202c40:	00800793          	li	a5,8
ffffffe000202c44:	00e7de63          	bge	a5,a4,ffffffe000202c60 <isspace+0x4c>
ffffffe000202c48:	fec42783          	lw	a5,-20(s0)
ffffffe000202c4c:	0007871b          	sext.w	a4,a5
ffffffe000202c50:	00d00793          	li	a5,13
ffffffe000202c54:	00e7c663          	blt	a5,a4,ffffffe000202c60 <isspace+0x4c>
ffffffe000202c58:	00100793          	li	a5,1
ffffffe000202c5c:	0080006f          	j	ffffffe000202c64 <isspace+0x50>
ffffffe000202c60:	00000793          	li	a5,0
}
ffffffe000202c64:	00078513          	mv	a0,a5
ffffffe000202c68:	01813403          	ld	s0,24(sp)
ffffffe000202c6c:	02010113          	addi	sp,sp,32
ffffffe000202c70:	00008067          	ret

ffffffe000202c74 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202c74:	fb010113          	addi	sp,sp,-80
ffffffe000202c78:	04113423          	sd	ra,72(sp)
ffffffe000202c7c:	04813023          	sd	s0,64(sp)
ffffffe000202c80:	05010413          	addi	s0,sp,80
ffffffe000202c84:	fca43423          	sd	a0,-56(s0)
ffffffe000202c88:	fcb43023          	sd	a1,-64(s0)
ffffffe000202c8c:	00060793          	mv	a5,a2
ffffffe000202c90:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202c94:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000202c98:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000202c9c:	fc843783          	ld	a5,-56(s0)
ffffffe000202ca0:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202ca4:	0100006f          	j	ffffffe000202cb4 <strtol+0x40>
        p++;
ffffffe000202ca8:	fd843783          	ld	a5,-40(s0)
ffffffe000202cac:	00178793          	addi	a5,a5,1
ffffffe000202cb0:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202cb4:	fd843783          	ld	a5,-40(s0)
ffffffe000202cb8:	0007c783          	lbu	a5,0(a5)
ffffffe000202cbc:	0007879b          	sext.w	a5,a5
ffffffe000202cc0:	00078513          	mv	a0,a5
ffffffe000202cc4:	f51ff0ef          	jal	ffffffe000202c14 <isspace>
ffffffe000202cc8:	00050793          	mv	a5,a0
ffffffe000202ccc:	fc079ee3          	bnez	a5,ffffffe000202ca8 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202cd0:	fd843783          	ld	a5,-40(s0)
ffffffe000202cd4:	0007c783          	lbu	a5,0(a5)
ffffffe000202cd8:	00078713          	mv	a4,a5
ffffffe000202cdc:	02d00793          	li	a5,45
ffffffe000202ce0:	00f71e63          	bne	a4,a5,ffffffe000202cfc <strtol+0x88>
        neg = true;
ffffffe000202ce4:	00100793          	li	a5,1
ffffffe000202ce8:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000202cec:	fd843783          	ld	a5,-40(s0)
ffffffe000202cf0:	00178793          	addi	a5,a5,1
ffffffe000202cf4:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202cf8:	0240006f          	j	ffffffe000202d1c <strtol+0xa8>
    } else if (*p == '+') {
ffffffe000202cfc:	fd843783          	ld	a5,-40(s0)
ffffffe000202d00:	0007c783          	lbu	a5,0(a5)
ffffffe000202d04:	00078713          	mv	a4,a5
ffffffe000202d08:	02b00793          	li	a5,43
ffffffe000202d0c:	00f71863          	bne	a4,a5,ffffffe000202d1c <strtol+0xa8>
        p++;
ffffffe000202d10:	fd843783          	ld	a5,-40(s0)
ffffffe000202d14:	00178793          	addi	a5,a5,1
ffffffe000202d18:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000202d1c:	fbc42783          	lw	a5,-68(s0)
ffffffe000202d20:	0007879b          	sext.w	a5,a5
ffffffe000202d24:	06079c63          	bnez	a5,ffffffe000202d9c <strtol+0x128>
        if (*p == '0') {
ffffffe000202d28:	fd843783          	ld	a5,-40(s0)
ffffffe000202d2c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d30:	00078713          	mv	a4,a5
ffffffe000202d34:	03000793          	li	a5,48
ffffffe000202d38:	04f71e63          	bne	a4,a5,ffffffe000202d94 <strtol+0x120>
            p++;
ffffffe000202d3c:	fd843783          	ld	a5,-40(s0)
ffffffe000202d40:	00178793          	addi	a5,a5,1
ffffffe000202d44:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000202d48:	fd843783          	ld	a5,-40(s0)
ffffffe000202d4c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d50:	00078713          	mv	a4,a5
ffffffe000202d54:	07800793          	li	a5,120
ffffffe000202d58:	00f70c63          	beq	a4,a5,ffffffe000202d70 <strtol+0xfc>
ffffffe000202d5c:	fd843783          	ld	a5,-40(s0)
ffffffe000202d60:	0007c783          	lbu	a5,0(a5)
ffffffe000202d64:	00078713          	mv	a4,a5
ffffffe000202d68:	05800793          	li	a5,88
ffffffe000202d6c:	00f71e63          	bne	a4,a5,ffffffe000202d88 <strtol+0x114>
                base = 16;
ffffffe000202d70:	01000793          	li	a5,16
ffffffe000202d74:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000202d78:	fd843783          	ld	a5,-40(s0)
ffffffe000202d7c:	00178793          	addi	a5,a5,1
ffffffe000202d80:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202d84:	0180006f          	j	ffffffe000202d9c <strtol+0x128>
            } else {
                base = 8;
ffffffe000202d88:	00800793          	li	a5,8
ffffffe000202d8c:	faf42e23          	sw	a5,-68(s0)
ffffffe000202d90:	00c0006f          	j	ffffffe000202d9c <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202d94:	00a00793          	li	a5,10
ffffffe000202d98:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000202d9c:	fd843783          	ld	a5,-40(s0)
ffffffe000202da0:	0007c783          	lbu	a5,0(a5)
ffffffe000202da4:	00078713          	mv	a4,a5
ffffffe000202da8:	02f00793          	li	a5,47
ffffffe000202dac:	02e7f863          	bgeu	a5,a4,ffffffe000202ddc <strtol+0x168>
ffffffe000202db0:	fd843783          	ld	a5,-40(s0)
ffffffe000202db4:	0007c783          	lbu	a5,0(a5)
ffffffe000202db8:	00078713          	mv	a4,a5
ffffffe000202dbc:	03900793          	li	a5,57
ffffffe000202dc0:	00e7ee63          	bltu	a5,a4,ffffffe000202ddc <strtol+0x168>
            digit = *p - '0';
ffffffe000202dc4:	fd843783          	ld	a5,-40(s0)
ffffffe000202dc8:	0007c783          	lbu	a5,0(a5)
ffffffe000202dcc:	0007879b          	sext.w	a5,a5
ffffffe000202dd0:	fd07879b          	addiw	a5,a5,-48
ffffffe000202dd4:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202dd8:	0800006f          	j	ffffffe000202e58 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000202ddc:	fd843783          	ld	a5,-40(s0)
ffffffe000202de0:	0007c783          	lbu	a5,0(a5)
ffffffe000202de4:	00078713          	mv	a4,a5
ffffffe000202de8:	06000793          	li	a5,96
ffffffe000202dec:	02e7f863          	bgeu	a5,a4,ffffffe000202e1c <strtol+0x1a8>
ffffffe000202df0:	fd843783          	ld	a5,-40(s0)
ffffffe000202df4:	0007c783          	lbu	a5,0(a5)
ffffffe000202df8:	00078713          	mv	a4,a5
ffffffe000202dfc:	07a00793          	li	a5,122
ffffffe000202e00:	00e7ee63          	bltu	a5,a4,ffffffe000202e1c <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000202e04:	fd843783          	ld	a5,-40(s0)
ffffffe000202e08:	0007c783          	lbu	a5,0(a5)
ffffffe000202e0c:	0007879b          	sext.w	a5,a5
ffffffe000202e10:	fa97879b          	addiw	a5,a5,-87
ffffffe000202e14:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202e18:	0400006f          	j	ffffffe000202e58 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000202e1c:	fd843783          	ld	a5,-40(s0)
ffffffe000202e20:	0007c783          	lbu	a5,0(a5)
ffffffe000202e24:	00078713          	mv	a4,a5
ffffffe000202e28:	04000793          	li	a5,64
ffffffe000202e2c:	06e7f863          	bgeu	a5,a4,ffffffe000202e9c <strtol+0x228>
ffffffe000202e30:	fd843783          	ld	a5,-40(s0)
ffffffe000202e34:	0007c783          	lbu	a5,0(a5)
ffffffe000202e38:	00078713          	mv	a4,a5
ffffffe000202e3c:	05a00793          	li	a5,90
ffffffe000202e40:	04e7ee63          	bltu	a5,a4,ffffffe000202e9c <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000202e44:	fd843783          	ld	a5,-40(s0)
ffffffe000202e48:	0007c783          	lbu	a5,0(a5)
ffffffe000202e4c:	0007879b          	sext.w	a5,a5
ffffffe000202e50:	fc97879b          	addiw	a5,a5,-55
ffffffe000202e54:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000202e58:	fd442783          	lw	a5,-44(s0)
ffffffe000202e5c:	00078713          	mv	a4,a5
ffffffe000202e60:	fbc42783          	lw	a5,-68(s0)
ffffffe000202e64:	0007071b          	sext.w	a4,a4
ffffffe000202e68:	0007879b          	sext.w	a5,a5
ffffffe000202e6c:	02f75663          	bge	a4,a5,ffffffe000202e98 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202e70:	fbc42703          	lw	a4,-68(s0)
ffffffe000202e74:	fe843783          	ld	a5,-24(s0)
ffffffe000202e78:	02f70733          	mul	a4,a4,a5
ffffffe000202e7c:	fd442783          	lw	a5,-44(s0)
ffffffe000202e80:	00f707b3          	add	a5,a4,a5
ffffffe000202e84:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000202e88:	fd843783          	ld	a5,-40(s0)
ffffffe000202e8c:	00178793          	addi	a5,a5,1
ffffffe000202e90:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202e94:	f09ff06f          	j	ffffffe000202d9c <strtol+0x128>
            break;
ffffffe000202e98:	00000013          	nop
    }

    if (endptr) {
ffffffe000202e9c:	fc043783          	ld	a5,-64(s0)
ffffffe000202ea0:	00078863          	beqz	a5,ffffffe000202eb0 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202ea4:	fc043783          	ld	a5,-64(s0)
ffffffe000202ea8:	fd843703          	ld	a4,-40(s0)
ffffffe000202eac:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202eb0:	fe744783          	lbu	a5,-25(s0)
ffffffe000202eb4:	0ff7f793          	zext.b	a5,a5
ffffffe000202eb8:	00078863          	beqz	a5,ffffffe000202ec8 <strtol+0x254>
ffffffe000202ebc:	fe843783          	ld	a5,-24(s0)
ffffffe000202ec0:	40f007b3          	neg	a5,a5
ffffffe000202ec4:	0080006f          	j	ffffffe000202ecc <strtol+0x258>
ffffffe000202ec8:	fe843783          	ld	a5,-24(s0)
}
ffffffe000202ecc:	00078513          	mv	a0,a5
ffffffe000202ed0:	04813083          	ld	ra,72(sp)
ffffffe000202ed4:	04013403          	ld	s0,64(sp)
ffffffe000202ed8:	05010113          	addi	sp,sp,80
ffffffe000202edc:	00008067          	ret

ffffffe000202ee0 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202ee0:	fd010113          	addi	sp,sp,-48
ffffffe000202ee4:	02113423          	sd	ra,40(sp)
ffffffe000202ee8:	02813023          	sd	s0,32(sp)
ffffffe000202eec:	03010413          	addi	s0,sp,48
ffffffe000202ef0:	fca43c23          	sd	a0,-40(s0)
ffffffe000202ef4:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000202ef8:	fd043783          	ld	a5,-48(s0)
ffffffe000202efc:	00079863          	bnez	a5,ffffffe000202f0c <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000202f00:	00001797          	auipc	a5,0x1
ffffffe000202f04:	60078793          	addi	a5,a5,1536 # ffffffe000204500 <_srodata+0x500>
ffffffe000202f08:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000202f0c:	fd043783          	ld	a5,-48(s0)
ffffffe000202f10:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000202f14:	0240006f          	j	ffffffe000202f38 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000202f18:	fe843783          	ld	a5,-24(s0)
ffffffe000202f1c:	00178713          	addi	a4,a5,1
ffffffe000202f20:	fee43423          	sd	a4,-24(s0)
ffffffe000202f24:	0007c783          	lbu	a5,0(a5)
ffffffe000202f28:	0007871b          	sext.w	a4,a5
ffffffe000202f2c:	fd843783          	ld	a5,-40(s0)
ffffffe000202f30:	00070513          	mv	a0,a4
ffffffe000202f34:	000780e7          	jalr	a5
    while (*p) {
ffffffe000202f38:	fe843783          	ld	a5,-24(s0)
ffffffe000202f3c:	0007c783          	lbu	a5,0(a5)
ffffffe000202f40:	fc079ce3          	bnez	a5,ffffffe000202f18 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000202f44:	fe843703          	ld	a4,-24(s0)
ffffffe000202f48:	fd043783          	ld	a5,-48(s0)
ffffffe000202f4c:	40f707b3          	sub	a5,a4,a5
ffffffe000202f50:	0007879b          	sext.w	a5,a5
}
ffffffe000202f54:	00078513          	mv	a0,a5
ffffffe000202f58:	02813083          	ld	ra,40(sp)
ffffffe000202f5c:	02013403          	ld	s0,32(sp)
ffffffe000202f60:	03010113          	addi	sp,sp,48
ffffffe000202f64:	00008067          	ret

ffffffe000202f68 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000202f68:	f9010113          	addi	sp,sp,-112
ffffffe000202f6c:	06113423          	sd	ra,104(sp)
ffffffe000202f70:	06813023          	sd	s0,96(sp)
ffffffe000202f74:	07010413          	addi	s0,sp,112
ffffffe000202f78:	faa43423          	sd	a0,-88(s0)
ffffffe000202f7c:	fab43023          	sd	a1,-96(s0)
ffffffe000202f80:	00060793          	mv	a5,a2
ffffffe000202f84:	f8d43823          	sd	a3,-112(s0)
ffffffe000202f88:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000202f8c:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202f90:	0ff7f793          	zext.b	a5,a5
ffffffe000202f94:	02078663          	beqz	a5,ffffffe000202fc0 <print_dec_int+0x58>
ffffffe000202f98:	fa043703          	ld	a4,-96(s0)
ffffffe000202f9c:	fff00793          	li	a5,-1
ffffffe000202fa0:	03f79793          	slli	a5,a5,0x3f
ffffffe000202fa4:	00f71e63          	bne	a4,a5,ffffffe000202fc0 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000202fa8:	00001597          	auipc	a1,0x1
ffffffe000202fac:	56058593          	addi	a1,a1,1376 # ffffffe000204508 <_srodata+0x508>
ffffffe000202fb0:	fa843503          	ld	a0,-88(s0)
ffffffe000202fb4:	f2dff0ef          	jal	ffffffe000202ee0 <puts_wo_nl>
ffffffe000202fb8:	00050793          	mv	a5,a0
ffffffe000202fbc:	2a00006f          	j	ffffffe00020325c <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202fc0:	f9043783          	ld	a5,-112(s0)
ffffffe000202fc4:	00c7a783          	lw	a5,12(a5)
ffffffe000202fc8:	00079a63          	bnez	a5,ffffffe000202fdc <print_dec_int+0x74>
ffffffe000202fcc:	fa043783          	ld	a5,-96(s0)
ffffffe000202fd0:	00079663          	bnez	a5,ffffffe000202fdc <print_dec_int+0x74>
        return 0;
ffffffe000202fd4:	00000793          	li	a5,0
ffffffe000202fd8:	2840006f          	j	ffffffe00020325c <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000202fdc:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202fe0:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202fe4:	0ff7f793          	zext.b	a5,a5
ffffffe000202fe8:	02078063          	beqz	a5,ffffffe000203008 <print_dec_int+0xa0>
ffffffe000202fec:	fa043783          	ld	a5,-96(s0)
ffffffe000202ff0:	0007dc63          	bgez	a5,ffffffe000203008 <print_dec_int+0xa0>
        neg = true;
ffffffe000202ff4:	00100793          	li	a5,1
ffffffe000202ff8:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000202ffc:	fa043783          	ld	a5,-96(s0)
ffffffe000203000:	40f007b3          	neg	a5,a5
ffffffe000203004:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000203008:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe00020300c:	f9f44783          	lbu	a5,-97(s0)
ffffffe000203010:	0ff7f793          	zext.b	a5,a5
ffffffe000203014:	02078863          	beqz	a5,ffffffe000203044 <print_dec_int+0xdc>
ffffffe000203018:	fef44783          	lbu	a5,-17(s0)
ffffffe00020301c:	0ff7f793          	zext.b	a5,a5
ffffffe000203020:	00079e63          	bnez	a5,ffffffe00020303c <print_dec_int+0xd4>
ffffffe000203024:	f9043783          	ld	a5,-112(s0)
ffffffe000203028:	0057c783          	lbu	a5,5(a5)
ffffffe00020302c:	00079863          	bnez	a5,ffffffe00020303c <print_dec_int+0xd4>
ffffffe000203030:	f9043783          	ld	a5,-112(s0)
ffffffe000203034:	0047c783          	lbu	a5,4(a5)
ffffffe000203038:	00078663          	beqz	a5,ffffffe000203044 <print_dec_int+0xdc>
ffffffe00020303c:	00100793          	li	a5,1
ffffffe000203040:	0080006f          	j	ffffffe000203048 <print_dec_int+0xe0>
ffffffe000203044:	00000793          	li	a5,0
ffffffe000203048:	fcf40ba3          	sb	a5,-41(s0)
ffffffe00020304c:	fd744783          	lbu	a5,-41(s0)
ffffffe000203050:	0017f793          	andi	a5,a5,1
ffffffe000203054:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000203058:	fa043703          	ld	a4,-96(s0)
ffffffe00020305c:	00a00793          	li	a5,10
ffffffe000203060:	02f777b3          	remu	a5,a4,a5
ffffffe000203064:	0ff7f713          	zext.b	a4,a5
ffffffe000203068:	fe842783          	lw	a5,-24(s0)
ffffffe00020306c:	0017869b          	addiw	a3,a5,1
ffffffe000203070:	fed42423          	sw	a3,-24(s0)
ffffffe000203074:	0307071b          	addiw	a4,a4,48
ffffffe000203078:	0ff77713          	zext.b	a4,a4
ffffffe00020307c:	ff078793          	addi	a5,a5,-16
ffffffe000203080:	008787b3          	add	a5,a5,s0
ffffffe000203084:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000203088:	fa043703          	ld	a4,-96(s0)
ffffffe00020308c:	00a00793          	li	a5,10
ffffffe000203090:	02f757b3          	divu	a5,a4,a5
ffffffe000203094:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000203098:	fa043783          	ld	a5,-96(s0)
ffffffe00020309c:	fa079ee3          	bnez	a5,ffffffe000203058 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe0002030a0:	f9043783          	ld	a5,-112(s0)
ffffffe0002030a4:	00c7a783          	lw	a5,12(a5)
ffffffe0002030a8:	00078713          	mv	a4,a5
ffffffe0002030ac:	fff00793          	li	a5,-1
ffffffe0002030b0:	02f71063          	bne	a4,a5,ffffffe0002030d0 <print_dec_int+0x168>
ffffffe0002030b4:	f9043783          	ld	a5,-112(s0)
ffffffe0002030b8:	0037c783          	lbu	a5,3(a5)
ffffffe0002030bc:	00078a63          	beqz	a5,ffffffe0002030d0 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe0002030c0:	f9043783          	ld	a5,-112(s0)
ffffffe0002030c4:	0087a703          	lw	a4,8(a5)
ffffffe0002030c8:	f9043783          	ld	a5,-112(s0)
ffffffe0002030cc:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe0002030d0:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002030d4:	f9043783          	ld	a5,-112(s0)
ffffffe0002030d8:	0087a703          	lw	a4,8(a5)
ffffffe0002030dc:	fe842783          	lw	a5,-24(s0)
ffffffe0002030e0:	fcf42823          	sw	a5,-48(s0)
ffffffe0002030e4:	f9043783          	ld	a5,-112(s0)
ffffffe0002030e8:	00c7a783          	lw	a5,12(a5)
ffffffe0002030ec:	fcf42623          	sw	a5,-52(s0)
ffffffe0002030f0:	fd042783          	lw	a5,-48(s0)
ffffffe0002030f4:	00078593          	mv	a1,a5
ffffffe0002030f8:	fcc42783          	lw	a5,-52(s0)
ffffffe0002030fc:	00078613          	mv	a2,a5
ffffffe000203100:	0006069b          	sext.w	a3,a2
ffffffe000203104:	0005879b          	sext.w	a5,a1
ffffffe000203108:	00f6d463          	bge	a3,a5,ffffffe000203110 <print_dec_int+0x1a8>
ffffffe00020310c:	00058613          	mv	a2,a1
ffffffe000203110:	0006079b          	sext.w	a5,a2
ffffffe000203114:	40f707bb          	subw	a5,a4,a5
ffffffe000203118:	0007871b          	sext.w	a4,a5
ffffffe00020311c:	fd744783          	lbu	a5,-41(s0)
ffffffe000203120:	0007879b          	sext.w	a5,a5
ffffffe000203124:	40f707bb          	subw	a5,a4,a5
ffffffe000203128:	fef42023          	sw	a5,-32(s0)
ffffffe00020312c:	0280006f          	j	ffffffe000203154 <print_dec_int+0x1ec>
        putch(' ');
ffffffe000203130:	fa843783          	ld	a5,-88(s0)
ffffffe000203134:	02000513          	li	a0,32
ffffffe000203138:	000780e7          	jalr	a5
        ++written;
ffffffe00020313c:	fe442783          	lw	a5,-28(s0)
ffffffe000203140:	0017879b          	addiw	a5,a5,1
ffffffe000203144:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000203148:	fe042783          	lw	a5,-32(s0)
ffffffe00020314c:	fff7879b          	addiw	a5,a5,-1
ffffffe000203150:	fef42023          	sw	a5,-32(s0)
ffffffe000203154:	fe042783          	lw	a5,-32(s0)
ffffffe000203158:	0007879b          	sext.w	a5,a5
ffffffe00020315c:	fcf04ae3          	bgtz	a5,ffffffe000203130 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000203160:	fd744783          	lbu	a5,-41(s0)
ffffffe000203164:	0ff7f793          	zext.b	a5,a5
ffffffe000203168:	04078463          	beqz	a5,ffffffe0002031b0 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe00020316c:	fef44783          	lbu	a5,-17(s0)
ffffffe000203170:	0ff7f793          	zext.b	a5,a5
ffffffe000203174:	00078663          	beqz	a5,ffffffe000203180 <print_dec_int+0x218>
ffffffe000203178:	02d00793          	li	a5,45
ffffffe00020317c:	01c0006f          	j	ffffffe000203198 <print_dec_int+0x230>
ffffffe000203180:	f9043783          	ld	a5,-112(s0)
ffffffe000203184:	0057c783          	lbu	a5,5(a5)
ffffffe000203188:	00078663          	beqz	a5,ffffffe000203194 <print_dec_int+0x22c>
ffffffe00020318c:	02b00793          	li	a5,43
ffffffe000203190:	0080006f          	j	ffffffe000203198 <print_dec_int+0x230>
ffffffe000203194:	02000793          	li	a5,32
ffffffe000203198:	fa843703          	ld	a4,-88(s0)
ffffffe00020319c:	00078513          	mv	a0,a5
ffffffe0002031a0:	000700e7          	jalr	a4
        ++written;
ffffffe0002031a4:	fe442783          	lw	a5,-28(s0)
ffffffe0002031a8:	0017879b          	addiw	a5,a5,1
ffffffe0002031ac:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002031b0:	fe842783          	lw	a5,-24(s0)
ffffffe0002031b4:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002031b8:	0280006f          	j	ffffffe0002031e0 <print_dec_int+0x278>
        putch('0');
ffffffe0002031bc:	fa843783          	ld	a5,-88(s0)
ffffffe0002031c0:	03000513          	li	a0,48
ffffffe0002031c4:	000780e7          	jalr	a5
        ++written;
ffffffe0002031c8:	fe442783          	lw	a5,-28(s0)
ffffffe0002031cc:	0017879b          	addiw	a5,a5,1
ffffffe0002031d0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002031d4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002031d8:	0017879b          	addiw	a5,a5,1
ffffffe0002031dc:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002031e0:	f9043783          	ld	a5,-112(s0)
ffffffe0002031e4:	00c7a703          	lw	a4,12(a5)
ffffffe0002031e8:	fd744783          	lbu	a5,-41(s0)
ffffffe0002031ec:	0007879b          	sext.w	a5,a5
ffffffe0002031f0:	40f707bb          	subw	a5,a4,a5
ffffffe0002031f4:	0007871b          	sext.w	a4,a5
ffffffe0002031f8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002031fc:	0007879b          	sext.w	a5,a5
ffffffe000203200:	fae7cee3          	blt	a5,a4,ffffffe0002031bc <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000203204:	fe842783          	lw	a5,-24(s0)
ffffffe000203208:	fff7879b          	addiw	a5,a5,-1
ffffffe00020320c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203210:	03c0006f          	j	ffffffe00020324c <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000203214:	fd842783          	lw	a5,-40(s0)
ffffffe000203218:	ff078793          	addi	a5,a5,-16
ffffffe00020321c:	008787b3          	add	a5,a5,s0
ffffffe000203220:	fc87c783          	lbu	a5,-56(a5)
ffffffe000203224:	0007871b          	sext.w	a4,a5
ffffffe000203228:	fa843783          	ld	a5,-88(s0)
ffffffe00020322c:	00070513          	mv	a0,a4
ffffffe000203230:	000780e7          	jalr	a5
        ++written;
ffffffe000203234:	fe442783          	lw	a5,-28(s0)
ffffffe000203238:	0017879b          	addiw	a5,a5,1
ffffffe00020323c:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000203240:	fd842783          	lw	a5,-40(s0)
ffffffe000203244:	fff7879b          	addiw	a5,a5,-1
ffffffe000203248:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020324c:	fd842783          	lw	a5,-40(s0)
ffffffe000203250:	0007879b          	sext.w	a5,a5
ffffffe000203254:	fc07d0e3          	bgez	a5,ffffffe000203214 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000203258:	fe442783          	lw	a5,-28(s0)
}
ffffffe00020325c:	00078513          	mv	a0,a5
ffffffe000203260:	06813083          	ld	ra,104(sp)
ffffffe000203264:	06013403          	ld	s0,96(sp)
ffffffe000203268:	07010113          	addi	sp,sp,112
ffffffe00020326c:	00008067          	ret

ffffffe000203270 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000203270:	f4010113          	addi	sp,sp,-192
ffffffe000203274:	0a113c23          	sd	ra,184(sp)
ffffffe000203278:	0a813823          	sd	s0,176(sp)
ffffffe00020327c:	0c010413          	addi	s0,sp,192
ffffffe000203280:	f4a43c23          	sd	a0,-168(s0)
ffffffe000203284:	f4b43823          	sd	a1,-176(s0)
ffffffe000203288:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe00020328c:	f8043023          	sd	zero,-128(s0)
ffffffe000203290:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000203294:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000203298:	7a40006f          	j	ffffffe000203a3c <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe00020329c:	f8044783          	lbu	a5,-128(s0)
ffffffe0002032a0:	72078e63          	beqz	a5,ffffffe0002039dc <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe0002032a4:	f5043783          	ld	a5,-176(s0)
ffffffe0002032a8:	0007c783          	lbu	a5,0(a5)
ffffffe0002032ac:	00078713          	mv	a4,a5
ffffffe0002032b0:	02300793          	li	a5,35
ffffffe0002032b4:	00f71863          	bne	a4,a5,ffffffe0002032c4 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe0002032b8:	00100793          	li	a5,1
ffffffe0002032bc:	f8f40123          	sb	a5,-126(s0)
ffffffe0002032c0:	7700006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe0002032c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002032c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002032cc:	00078713          	mv	a4,a5
ffffffe0002032d0:	03000793          	li	a5,48
ffffffe0002032d4:	00f71863          	bne	a4,a5,ffffffe0002032e4 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe0002032d8:	00100793          	li	a5,1
ffffffe0002032dc:	f8f401a3          	sb	a5,-125(s0)
ffffffe0002032e0:	7500006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe0002032e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002032e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002032ec:	00078713          	mv	a4,a5
ffffffe0002032f0:	06c00793          	li	a5,108
ffffffe0002032f4:	04f70063          	beq	a4,a5,ffffffe000203334 <vprintfmt+0xc4>
ffffffe0002032f8:	f5043783          	ld	a5,-176(s0)
ffffffe0002032fc:	0007c783          	lbu	a5,0(a5)
ffffffe000203300:	00078713          	mv	a4,a5
ffffffe000203304:	07a00793          	li	a5,122
ffffffe000203308:	02f70663          	beq	a4,a5,ffffffe000203334 <vprintfmt+0xc4>
ffffffe00020330c:	f5043783          	ld	a5,-176(s0)
ffffffe000203310:	0007c783          	lbu	a5,0(a5)
ffffffe000203314:	00078713          	mv	a4,a5
ffffffe000203318:	07400793          	li	a5,116
ffffffe00020331c:	00f70c63          	beq	a4,a5,ffffffe000203334 <vprintfmt+0xc4>
ffffffe000203320:	f5043783          	ld	a5,-176(s0)
ffffffe000203324:	0007c783          	lbu	a5,0(a5)
ffffffe000203328:	00078713          	mv	a4,a5
ffffffe00020332c:	06a00793          	li	a5,106
ffffffe000203330:	00f71863          	bne	a4,a5,ffffffe000203340 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000203334:	00100793          	li	a5,1
ffffffe000203338:	f8f400a3          	sb	a5,-127(s0)
ffffffe00020333c:	6f40006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000203340:	f5043783          	ld	a5,-176(s0)
ffffffe000203344:	0007c783          	lbu	a5,0(a5)
ffffffe000203348:	00078713          	mv	a4,a5
ffffffe00020334c:	02b00793          	li	a5,43
ffffffe000203350:	00f71863          	bne	a4,a5,ffffffe000203360 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000203354:	00100793          	li	a5,1
ffffffe000203358:	f8f402a3          	sb	a5,-123(s0)
ffffffe00020335c:	6d40006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000203360:	f5043783          	ld	a5,-176(s0)
ffffffe000203364:	0007c783          	lbu	a5,0(a5)
ffffffe000203368:	00078713          	mv	a4,a5
ffffffe00020336c:	02000793          	li	a5,32
ffffffe000203370:	00f71863          	bne	a4,a5,ffffffe000203380 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000203374:	00100793          	li	a5,1
ffffffe000203378:	f8f40223          	sb	a5,-124(s0)
ffffffe00020337c:	6b40006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000203380:	f5043783          	ld	a5,-176(s0)
ffffffe000203384:	0007c783          	lbu	a5,0(a5)
ffffffe000203388:	00078713          	mv	a4,a5
ffffffe00020338c:	02a00793          	li	a5,42
ffffffe000203390:	00f71e63          	bne	a4,a5,ffffffe0002033ac <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000203394:	f4843783          	ld	a5,-184(s0)
ffffffe000203398:	00878713          	addi	a4,a5,8
ffffffe00020339c:	f4e43423          	sd	a4,-184(s0)
ffffffe0002033a0:	0007a783          	lw	a5,0(a5)
ffffffe0002033a4:	f8f42423          	sw	a5,-120(s0)
ffffffe0002033a8:	6880006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe0002033ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002033b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002033b4:	00078713          	mv	a4,a5
ffffffe0002033b8:	03000793          	li	a5,48
ffffffe0002033bc:	04e7f663          	bgeu	a5,a4,ffffffe000203408 <vprintfmt+0x198>
ffffffe0002033c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002033c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002033c8:	00078713          	mv	a4,a5
ffffffe0002033cc:	03900793          	li	a5,57
ffffffe0002033d0:	02e7ec63          	bltu	a5,a4,ffffffe000203408 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe0002033d4:	f5043783          	ld	a5,-176(s0)
ffffffe0002033d8:	f5040713          	addi	a4,s0,-176
ffffffe0002033dc:	00a00613          	li	a2,10
ffffffe0002033e0:	00070593          	mv	a1,a4
ffffffe0002033e4:	00078513          	mv	a0,a5
ffffffe0002033e8:	88dff0ef          	jal	ffffffe000202c74 <strtol>
ffffffe0002033ec:	00050793          	mv	a5,a0
ffffffe0002033f0:	0007879b          	sext.w	a5,a5
ffffffe0002033f4:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe0002033f8:	f5043783          	ld	a5,-176(s0)
ffffffe0002033fc:	fff78793          	addi	a5,a5,-1
ffffffe000203400:	f4f43823          	sd	a5,-176(s0)
ffffffe000203404:	62c0006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000203408:	f5043783          	ld	a5,-176(s0)
ffffffe00020340c:	0007c783          	lbu	a5,0(a5)
ffffffe000203410:	00078713          	mv	a4,a5
ffffffe000203414:	02e00793          	li	a5,46
ffffffe000203418:	06f71863          	bne	a4,a5,ffffffe000203488 <vprintfmt+0x218>
                fmt++;
ffffffe00020341c:	f5043783          	ld	a5,-176(s0)
ffffffe000203420:	00178793          	addi	a5,a5,1
ffffffe000203424:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000203428:	f5043783          	ld	a5,-176(s0)
ffffffe00020342c:	0007c783          	lbu	a5,0(a5)
ffffffe000203430:	00078713          	mv	a4,a5
ffffffe000203434:	02a00793          	li	a5,42
ffffffe000203438:	00f71e63          	bne	a4,a5,ffffffe000203454 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe00020343c:	f4843783          	ld	a5,-184(s0)
ffffffe000203440:	00878713          	addi	a4,a5,8
ffffffe000203444:	f4e43423          	sd	a4,-184(s0)
ffffffe000203448:	0007a783          	lw	a5,0(a5)
ffffffe00020344c:	f8f42623          	sw	a5,-116(s0)
ffffffe000203450:	5e00006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000203454:	f5043783          	ld	a5,-176(s0)
ffffffe000203458:	f5040713          	addi	a4,s0,-176
ffffffe00020345c:	00a00613          	li	a2,10
ffffffe000203460:	00070593          	mv	a1,a4
ffffffe000203464:	00078513          	mv	a0,a5
ffffffe000203468:	80dff0ef          	jal	ffffffe000202c74 <strtol>
ffffffe00020346c:	00050793          	mv	a5,a0
ffffffe000203470:	0007879b          	sext.w	a5,a5
ffffffe000203474:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000203478:	f5043783          	ld	a5,-176(s0)
ffffffe00020347c:	fff78793          	addi	a5,a5,-1
ffffffe000203480:	f4f43823          	sd	a5,-176(s0)
ffffffe000203484:	5ac0006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203488:	f5043783          	ld	a5,-176(s0)
ffffffe00020348c:	0007c783          	lbu	a5,0(a5)
ffffffe000203490:	00078713          	mv	a4,a5
ffffffe000203494:	07800793          	li	a5,120
ffffffe000203498:	02f70663          	beq	a4,a5,ffffffe0002034c4 <vprintfmt+0x254>
ffffffe00020349c:	f5043783          	ld	a5,-176(s0)
ffffffe0002034a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002034a4:	00078713          	mv	a4,a5
ffffffe0002034a8:	05800793          	li	a5,88
ffffffe0002034ac:	00f70c63          	beq	a4,a5,ffffffe0002034c4 <vprintfmt+0x254>
ffffffe0002034b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002034b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002034b8:	00078713          	mv	a4,a5
ffffffe0002034bc:	07000793          	li	a5,112
ffffffe0002034c0:	30f71263          	bne	a4,a5,ffffffe0002037c4 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe0002034c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002034c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002034cc:	00078713          	mv	a4,a5
ffffffe0002034d0:	07000793          	li	a5,112
ffffffe0002034d4:	00f70663          	beq	a4,a5,ffffffe0002034e0 <vprintfmt+0x270>
ffffffe0002034d8:	f8144783          	lbu	a5,-127(s0)
ffffffe0002034dc:	00078663          	beqz	a5,ffffffe0002034e8 <vprintfmt+0x278>
ffffffe0002034e0:	00100793          	li	a5,1
ffffffe0002034e4:	0080006f          	j	ffffffe0002034ec <vprintfmt+0x27c>
ffffffe0002034e8:	00000793          	li	a5,0
ffffffe0002034ec:	faf403a3          	sb	a5,-89(s0)
ffffffe0002034f0:	fa744783          	lbu	a5,-89(s0)
ffffffe0002034f4:	0017f793          	andi	a5,a5,1
ffffffe0002034f8:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002034fc:	fa744783          	lbu	a5,-89(s0)
ffffffe000203500:	0ff7f793          	zext.b	a5,a5
ffffffe000203504:	00078c63          	beqz	a5,ffffffe00020351c <vprintfmt+0x2ac>
ffffffe000203508:	f4843783          	ld	a5,-184(s0)
ffffffe00020350c:	00878713          	addi	a4,a5,8
ffffffe000203510:	f4e43423          	sd	a4,-184(s0)
ffffffe000203514:	0007b783          	ld	a5,0(a5)
ffffffe000203518:	01c0006f          	j	ffffffe000203534 <vprintfmt+0x2c4>
ffffffe00020351c:	f4843783          	ld	a5,-184(s0)
ffffffe000203520:	00878713          	addi	a4,a5,8
ffffffe000203524:	f4e43423          	sd	a4,-184(s0)
ffffffe000203528:	0007a783          	lw	a5,0(a5)
ffffffe00020352c:	02079793          	slli	a5,a5,0x20
ffffffe000203530:	0207d793          	srli	a5,a5,0x20
ffffffe000203534:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000203538:	f8c42783          	lw	a5,-116(s0)
ffffffe00020353c:	02079463          	bnez	a5,ffffffe000203564 <vprintfmt+0x2f4>
ffffffe000203540:	fe043783          	ld	a5,-32(s0)
ffffffe000203544:	02079063          	bnez	a5,ffffffe000203564 <vprintfmt+0x2f4>
ffffffe000203548:	f5043783          	ld	a5,-176(s0)
ffffffe00020354c:	0007c783          	lbu	a5,0(a5)
ffffffe000203550:	00078713          	mv	a4,a5
ffffffe000203554:	07000793          	li	a5,112
ffffffe000203558:	00f70663          	beq	a4,a5,ffffffe000203564 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe00020355c:	f8040023          	sb	zero,-128(s0)
ffffffe000203560:	4d00006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000203564:	f5043783          	ld	a5,-176(s0)
ffffffe000203568:	0007c783          	lbu	a5,0(a5)
ffffffe00020356c:	00078713          	mv	a4,a5
ffffffe000203570:	07000793          	li	a5,112
ffffffe000203574:	00f70a63          	beq	a4,a5,ffffffe000203588 <vprintfmt+0x318>
ffffffe000203578:	f8244783          	lbu	a5,-126(s0)
ffffffe00020357c:	00078a63          	beqz	a5,ffffffe000203590 <vprintfmt+0x320>
ffffffe000203580:	fe043783          	ld	a5,-32(s0)
ffffffe000203584:	00078663          	beqz	a5,ffffffe000203590 <vprintfmt+0x320>
ffffffe000203588:	00100793          	li	a5,1
ffffffe00020358c:	0080006f          	j	ffffffe000203594 <vprintfmt+0x324>
ffffffe000203590:	00000793          	li	a5,0
ffffffe000203594:	faf40323          	sb	a5,-90(s0)
ffffffe000203598:	fa644783          	lbu	a5,-90(s0)
ffffffe00020359c:	0017f793          	andi	a5,a5,1
ffffffe0002035a0:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe0002035a4:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe0002035a8:	f5043783          	ld	a5,-176(s0)
ffffffe0002035ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002035b0:	00078713          	mv	a4,a5
ffffffe0002035b4:	05800793          	li	a5,88
ffffffe0002035b8:	00f71863          	bne	a4,a5,ffffffe0002035c8 <vprintfmt+0x358>
ffffffe0002035bc:	00001797          	auipc	a5,0x1
ffffffe0002035c0:	f6478793          	addi	a5,a5,-156 # ffffffe000204520 <upperxdigits.1>
ffffffe0002035c4:	00c0006f          	j	ffffffe0002035d0 <vprintfmt+0x360>
ffffffe0002035c8:	00001797          	auipc	a5,0x1
ffffffe0002035cc:	f7078793          	addi	a5,a5,-144 # ffffffe000204538 <lowerxdigits.0>
ffffffe0002035d0:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe0002035d4:	fe043783          	ld	a5,-32(s0)
ffffffe0002035d8:	00f7f793          	andi	a5,a5,15
ffffffe0002035dc:	f9843703          	ld	a4,-104(s0)
ffffffe0002035e0:	00f70733          	add	a4,a4,a5
ffffffe0002035e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002035e8:	0017869b          	addiw	a3,a5,1
ffffffe0002035ec:	fcd42e23          	sw	a3,-36(s0)
ffffffe0002035f0:	00074703          	lbu	a4,0(a4)
ffffffe0002035f4:	ff078793          	addi	a5,a5,-16
ffffffe0002035f8:	008787b3          	add	a5,a5,s0
ffffffe0002035fc:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000203600:	fe043783          	ld	a5,-32(s0)
ffffffe000203604:	0047d793          	srli	a5,a5,0x4
ffffffe000203608:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe00020360c:	fe043783          	ld	a5,-32(s0)
ffffffe000203610:	fc0792e3          	bnez	a5,ffffffe0002035d4 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000203614:	f8c42783          	lw	a5,-116(s0)
ffffffe000203618:	00078713          	mv	a4,a5
ffffffe00020361c:	fff00793          	li	a5,-1
ffffffe000203620:	02f71663          	bne	a4,a5,ffffffe00020364c <vprintfmt+0x3dc>
ffffffe000203624:	f8344783          	lbu	a5,-125(s0)
ffffffe000203628:	02078263          	beqz	a5,ffffffe00020364c <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe00020362c:	f8842703          	lw	a4,-120(s0)
ffffffe000203630:	fa644783          	lbu	a5,-90(s0)
ffffffe000203634:	0007879b          	sext.w	a5,a5
ffffffe000203638:	0017979b          	slliw	a5,a5,0x1
ffffffe00020363c:	0007879b          	sext.w	a5,a5
ffffffe000203640:	40f707bb          	subw	a5,a4,a5
ffffffe000203644:	0007879b          	sext.w	a5,a5
ffffffe000203648:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe00020364c:	f8842703          	lw	a4,-120(s0)
ffffffe000203650:	fa644783          	lbu	a5,-90(s0)
ffffffe000203654:	0007879b          	sext.w	a5,a5
ffffffe000203658:	0017979b          	slliw	a5,a5,0x1
ffffffe00020365c:	0007879b          	sext.w	a5,a5
ffffffe000203660:	40f707bb          	subw	a5,a4,a5
ffffffe000203664:	0007871b          	sext.w	a4,a5
ffffffe000203668:	fdc42783          	lw	a5,-36(s0)
ffffffe00020366c:	f8f42a23          	sw	a5,-108(s0)
ffffffe000203670:	f8c42783          	lw	a5,-116(s0)
ffffffe000203674:	f8f42823          	sw	a5,-112(s0)
ffffffe000203678:	f9442783          	lw	a5,-108(s0)
ffffffe00020367c:	00078593          	mv	a1,a5
ffffffe000203680:	f9042783          	lw	a5,-112(s0)
ffffffe000203684:	00078613          	mv	a2,a5
ffffffe000203688:	0006069b          	sext.w	a3,a2
ffffffe00020368c:	0005879b          	sext.w	a5,a1
ffffffe000203690:	00f6d463          	bge	a3,a5,ffffffe000203698 <vprintfmt+0x428>
ffffffe000203694:	00058613          	mv	a2,a1
ffffffe000203698:	0006079b          	sext.w	a5,a2
ffffffe00020369c:	40f707bb          	subw	a5,a4,a5
ffffffe0002036a0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002036a4:	0280006f          	j	ffffffe0002036cc <vprintfmt+0x45c>
                    putch(' ');
ffffffe0002036a8:	f5843783          	ld	a5,-168(s0)
ffffffe0002036ac:	02000513          	li	a0,32
ffffffe0002036b0:	000780e7          	jalr	a5
                    ++written;
ffffffe0002036b4:	fec42783          	lw	a5,-20(s0)
ffffffe0002036b8:	0017879b          	addiw	a5,a5,1
ffffffe0002036bc:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002036c0:	fd842783          	lw	a5,-40(s0)
ffffffe0002036c4:	fff7879b          	addiw	a5,a5,-1
ffffffe0002036c8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002036cc:	fd842783          	lw	a5,-40(s0)
ffffffe0002036d0:	0007879b          	sext.w	a5,a5
ffffffe0002036d4:	fcf04ae3          	bgtz	a5,ffffffe0002036a8 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe0002036d8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002036dc:	0ff7f793          	zext.b	a5,a5
ffffffe0002036e0:	04078463          	beqz	a5,ffffffe000203728 <vprintfmt+0x4b8>
                    putch('0');
ffffffe0002036e4:	f5843783          	ld	a5,-168(s0)
ffffffe0002036e8:	03000513          	li	a0,48
ffffffe0002036ec:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe0002036f0:	f5043783          	ld	a5,-176(s0)
ffffffe0002036f4:	0007c783          	lbu	a5,0(a5)
ffffffe0002036f8:	00078713          	mv	a4,a5
ffffffe0002036fc:	05800793          	li	a5,88
ffffffe000203700:	00f71663          	bne	a4,a5,ffffffe00020370c <vprintfmt+0x49c>
ffffffe000203704:	05800793          	li	a5,88
ffffffe000203708:	0080006f          	j	ffffffe000203710 <vprintfmt+0x4a0>
ffffffe00020370c:	07800793          	li	a5,120
ffffffe000203710:	f5843703          	ld	a4,-168(s0)
ffffffe000203714:	00078513          	mv	a0,a5
ffffffe000203718:	000700e7          	jalr	a4
                    written += 2;
ffffffe00020371c:	fec42783          	lw	a5,-20(s0)
ffffffe000203720:	0027879b          	addiw	a5,a5,2
ffffffe000203724:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000203728:	fdc42783          	lw	a5,-36(s0)
ffffffe00020372c:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203730:	0280006f          	j	ffffffe000203758 <vprintfmt+0x4e8>
                    putch('0');
ffffffe000203734:	f5843783          	ld	a5,-168(s0)
ffffffe000203738:	03000513          	li	a0,48
ffffffe00020373c:	000780e7          	jalr	a5
                    ++written;
ffffffe000203740:	fec42783          	lw	a5,-20(s0)
ffffffe000203744:	0017879b          	addiw	a5,a5,1
ffffffe000203748:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe00020374c:	fd442783          	lw	a5,-44(s0)
ffffffe000203750:	0017879b          	addiw	a5,a5,1
ffffffe000203754:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203758:	f8c42703          	lw	a4,-116(s0)
ffffffe00020375c:	fd442783          	lw	a5,-44(s0)
ffffffe000203760:	0007879b          	sext.w	a5,a5
ffffffe000203764:	fce7c8e3          	blt	a5,a4,ffffffe000203734 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000203768:	fdc42783          	lw	a5,-36(s0)
ffffffe00020376c:	fff7879b          	addiw	a5,a5,-1
ffffffe000203770:	fcf42823          	sw	a5,-48(s0)
ffffffe000203774:	03c0006f          	j	ffffffe0002037b0 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000203778:	fd042783          	lw	a5,-48(s0)
ffffffe00020377c:	ff078793          	addi	a5,a5,-16
ffffffe000203780:	008787b3          	add	a5,a5,s0
ffffffe000203784:	f807c783          	lbu	a5,-128(a5)
ffffffe000203788:	0007871b          	sext.w	a4,a5
ffffffe00020378c:	f5843783          	ld	a5,-168(s0)
ffffffe000203790:	00070513          	mv	a0,a4
ffffffe000203794:	000780e7          	jalr	a5
                    ++written;
ffffffe000203798:	fec42783          	lw	a5,-20(s0)
ffffffe00020379c:	0017879b          	addiw	a5,a5,1
ffffffe0002037a0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe0002037a4:	fd042783          	lw	a5,-48(s0)
ffffffe0002037a8:	fff7879b          	addiw	a5,a5,-1
ffffffe0002037ac:	fcf42823          	sw	a5,-48(s0)
ffffffe0002037b0:	fd042783          	lw	a5,-48(s0)
ffffffe0002037b4:	0007879b          	sext.w	a5,a5
ffffffe0002037b8:	fc07d0e3          	bgez	a5,ffffffe000203778 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe0002037bc:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe0002037c0:	2700006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe0002037c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002037c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002037cc:	00078713          	mv	a4,a5
ffffffe0002037d0:	06400793          	li	a5,100
ffffffe0002037d4:	02f70663          	beq	a4,a5,ffffffe000203800 <vprintfmt+0x590>
ffffffe0002037d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002037dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002037e0:	00078713          	mv	a4,a5
ffffffe0002037e4:	06900793          	li	a5,105
ffffffe0002037e8:	00f70c63          	beq	a4,a5,ffffffe000203800 <vprintfmt+0x590>
ffffffe0002037ec:	f5043783          	ld	a5,-176(s0)
ffffffe0002037f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002037f4:	00078713          	mv	a4,a5
ffffffe0002037f8:	07500793          	li	a5,117
ffffffe0002037fc:	08f71063          	bne	a4,a5,ffffffe00020387c <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000203800:	f8144783          	lbu	a5,-127(s0)
ffffffe000203804:	00078c63          	beqz	a5,ffffffe00020381c <vprintfmt+0x5ac>
ffffffe000203808:	f4843783          	ld	a5,-184(s0)
ffffffe00020380c:	00878713          	addi	a4,a5,8
ffffffe000203810:	f4e43423          	sd	a4,-184(s0)
ffffffe000203814:	0007b783          	ld	a5,0(a5)
ffffffe000203818:	0140006f          	j	ffffffe00020382c <vprintfmt+0x5bc>
ffffffe00020381c:	f4843783          	ld	a5,-184(s0)
ffffffe000203820:	00878713          	addi	a4,a5,8
ffffffe000203824:	f4e43423          	sd	a4,-184(s0)
ffffffe000203828:	0007a783          	lw	a5,0(a5)
ffffffe00020382c:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000203830:	fa843583          	ld	a1,-88(s0)
ffffffe000203834:	f5043783          	ld	a5,-176(s0)
ffffffe000203838:	0007c783          	lbu	a5,0(a5)
ffffffe00020383c:	0007871b          	sext.w	a4,a5
ffffffe000203840:	07500793          	li	a5,117
ffffffe000203844:	40f707b3          	sub	a5,a4,a5
ffffffe000203848:	00f037b3          	snez	a5,a5
ffffffe00020384c:	0ff7f793          	zext.b	a5,a5
ffffffe000203850:	f8040713          	addi	a4,s0,-128
ffffffe000203854:	00070693          	mv	a3,a4
ffffffe000203858:	00078613          	mv	a2,a5
ffffffe00020385c:	f5843503          	ld	a0,-168(s0)
ffffffe000203860:	f08ff0ef          	jal	ffffffe000202f68 <print_dec_int>
ffffffe000203864:	00050793          	mv	a5,a0
ffffffe000203868:	fec42703          	lw	a4,-20(s0)
ffffffe00020386c:	00f707bb          	addw	a5,a4,a5
ffffffe000203870:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203874:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203878:	1b80006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe00020387c:	f5043783          	ld	a5,-176(s0)
ffffffe000203880:	0007c783          	lbu	a5,0(a5)
ffffffe000203884:	00078713          	mv	a4,a5
ffffffe000203888:	06e00793          	li	a5,110
ffffffe00020388c:	04f71c63          	bne	a4,a5,ffffffe0002038e4 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000203890:	f8144783          	lbu	a5,-127(s0)
ffffffe000203894:	02078463          	beqz	a5,ffffffe0002038bc <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000203898:	f4843783          	ld	a5,-184(s0)
ffffffe00020389c:	00878713          	addi	a4,a5,8
ffffffe0002038a0:	f4e43423          	sd	a4,-184(s0)
ffffffe0002038a4:	0007b783          	ld	a5,0(a5)
ffffffe0002038a8:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe0002038ac:	fec42703          	lw	a4,-20(s0)
ffffffe0002038b0:	fb043783          	ld	a5,-80(s0)
ffffffe0002038b4:	00e7b023          	sd	a4,0(a5)
ffffffe0002038b8:	0240006f          	j	ffffffe0002038dc <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe0002038bc:	f4843783          	ld	a5,-184(s0)
ffffffe0002038c0:	00878713          	addi	a4,a5,8
ffffffe0002038c4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002038c8:	0007b783          	ld	a5,0(a5)
ffffffe0002038cc:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe0002038d0:	fb843783          	ld	a5,-72(s0)
ffffffe0002038d4:	fec42703          	lw	a4,-20(s0)
ffffffe0002038d8:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe0002038dc:	f8040023          	sb	zero,-128(s0)
ffffffe0002038e0:	1500006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe0002038e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002038e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002038ec:	00078713          	mv	a4,a5
ffffffe0002038f0:	07300793          	li	a5,115
ffffffe0002038f4:	02f71e63          	bne	a4,a5,ffffffe000203930 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe0002038f8:	f4843783          	ld	a5,-184(s0)
ffffffe0002038fc:	00878713          	addi	a4,a5,8
ffffffe000203900:	f4e43423          	sd	a4,-184(s0)
ffffffe000203904:	0007b783          	ld	a5,0(a5)
ffffffe000203908:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe00020390c:	fc043583          	ld	a1,-64(s0)
ffffffe000203910:	f5843503          	ld	a0,-168(s0)
ffffffe000203914:	dccff0ef          	jal	ffffffe000202ee0 <puts_wo_nl>
ffffffe000203918:	00050793          	mv	a5,a0
ffffffe00020391c:	fec42703          	lw	a4,-20(s0)
ffffffe000203920:	00f707bb          	addw	a5,a4,a5
ffffffe000203924:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203928:	f8040023          	sb	zero,-128(s0)
ffffffe00020392c:	1040006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe000203930:	f5043783          	ld	a5,-176(s0)
ffffffe000203934:	0007c783          	lbu	a5,0(a5)
ffffffe000203938:	00078713          	mv	a4,a5
ffffffe00020393c:	06300793          	li	a5,99
ffffffe000203940:	02f71e63          	bne	a4,a5,ffffffe00020397c <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe000203944:	f4843783          	ld	a5,-184(s0)
ffffffe000203948:	00878713          	addi	a4,a5,8
ffffffe00020394c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203950:	0007a783          	lw	a5,0(a5)
ffffffe000203954:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000203958:	fcc42703          	lw	a4,-52(s0)
ffffffe00020395c:	f5843783          	ld	a5,-168(s0)
ffffffe000203960:	00070513          	mv	a0,a4
ffffffe000203964:	000780e7          	jalr	a5
                ++written;
ffffffe000203968:	fec42783          	lw	a5,-20(s0)
ffffffe00020396c:	0017879b          	addiw	a5,a5,1
ffffffe000203970:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203974:	f8040023          	sb	zero,-128(s0)
ffffffe000203978:	0b80006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe00020397c:	f5043783          	ld	a5,-176(s0)
ffffffe000203980:	0007c783          	lbu	a5,0(a5)
ffffffe000203984:	00078713          	mv	a4,a5
ffffffe000203988:	02500793          	li	a5,37
ffffffe00020398c:	02f71263          	bne	a4,a5,ffffffe0002039b0 <vprintfmt+0x740>
                putch('%');
ffffffe000203990:	f5843783          	ld	a5,-168(s0)
ffffffe000203994:	02500513          	li	a0,37
ffffffe000203998:	000780e7          	jalr	a5
                ++written;
ffffffe00020399c:	fec42783          	lw	a5,-20(s0)
ffffffe0002039a0:	0017879b          	addiw	a5,a5,1
ffffffe0002039a4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002039a8:	f8040023          	sb	zero,-128(s0)
ffffffe0002039ac:	0840006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe0002039b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002039b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002039b8:	0007871b          	sext.w	a4,a5
ffffffe0002039bc:	f5843783          	ld	a5,-168(s0)
ffffffe0002039c0:	00070513          	mv	a0,a4
ffffffe0002039c4:	000780e7          	jalr	a5
                ++written;
ffffffe0002039c8:	fec42783          	lw	a5,-20(s0)
ffffffe0002039cc:	0017879b          	addiw	a5,a5,1
ffffffe0002039d0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002039d4:	f8040023          	sb	zero,-128(s0)
ffffffe0002039d8:	0580006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe0002039dc:	f5043783          	ld	a5,-176(s0)
ffffffe0002039e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002039e4:	00078713          	mv	a4,a5
ffffffe0002039e8:	02500793          	li	a5,37
ffffffe0002039ec:	02f71063          	bne	a4,a5,ffffffe000203a0c <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe0002039f0:	f8043023          	sd	zero,-128(s0)
ffffffe0002039f4:	f8043423          	sd	zero,-120(s0)
ffffffe0002039f8:	00100793          	li	a5,1
ffffffe0002039fc:	f8f40023          	sb	a5,-128(s0)
ffffffe000203a00:	fff00793          	li	a5,-1
ffffffe000203a04:	f8f42623          	sw	a5,-116(s0)
ffffffe000203a08:	0280006f          	j	ffffffe000203a30 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000203a0c:	f5043783          	ld	a5,-176(s0)
ffffffe000203a10:	0007c783          	lbu	a5,0(a5)
ffffffe000203a14:	0007871b          	sext.w	a4,a5
ffffffe000203a18:	f5843783          	ld	a5,-168(s0)
ffffffe000203a1c:	00070513          	mv	a0,a4
ffffffe000203a20:	000780e7          	jalr	a5
            ++written;
ffffffe000203a24:	fec42783          	lw	a5,-20(s0)
ffffffe000203a28:	0017879b          	addiw	a5,a5,1
ffffffe000203a2c:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000203a30:	f5043783          	ld	a5,-176(s0)
ffffffe000203a34:	00178793          	addi	a5,a5,1
ffffffe000203a38:	f4f43823          	sd	a5,-176(s0)
ffffffe000203a3c:	f5043783          	ld	a5,-176(s0)
ffffffe000203a40:	0007c783          	lbu	a5,0(a5)
ffffffe000203a44:	84079ce3          	bnez	a5,ffffffe00020329c <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe000203a48:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203a4c:	00078513          	mv	a0,a5
ffffffe000203a50:	0b813083          	ld	ra,184(sp)
ffffffe000203a54:	0b013403          	ld	s0,176(sp)
ffffffe000203a58:	0c010113          	addi	sp,sp,192
ffffffe000203a5c:	00008067          	ret

ffffffe000203a60 <printk>:

int printk(const char* s, ...) {
ffffffe000203a60:	f9010113          	addi	sp,sp,-112
ffffffe000203a64:	02113423          	sd	ra,40(sp)
ffffffe000203a68:	02813023          	sd	s0,32(sp)
ffffffe000203a6c:	03010413          	addi	s0,sp,48
ffffffe000203a70:	fca43c23          	sd	a0,-40(s0)
ffffffe000203a74:	00b43423          	sd	a1,8(s0)
ffffffe000203a78:	00c43823          	sd	a2,16(s0)
ffffffe000203a7c:	00d43c23          	sd	a3,24(s0)
ffffffe000203a80:	02e43023          	sd	a4,32(s0)
ffffffe000203a84:	02f43423          	sd	a5,40(s0)
ffffffe000203a88:	03043823          	sd	a6,48(s0)
ffffffe000203a8c:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000203a90:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000203a94:	04040793          	addi	a5,s0,64
ffffffe000203a98:	fcf43823          	sd	a5,-48(s0)
ffffffe000203a9c:	fd043783          	ld	a5,-48(s0)
ffffffe000203aa0:	fc878793          	addi	a5,a5,-56
ffffffe000203aa4:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000203aa8:	fe043783          	ld	a5,-32(s0)
ffffffe000203aac:	00078613          	mv	a2,a5
ffffffe000203ab0:	fd843583          	ld	a1,-40(s0)
ffffffe000203ab4:	fffff517          	auipc	a0,0xfffff
ffffffe000203ab8:	11850513          	addi	a0,a0,280 # ffffffe000202bcc <putc>
ffffffe000203abc:	fb4ff0ef          	jal	ffffffe000203270 <vprintfmt>
ffffffe000203ac0:	00050793          	mv	a5,a0
ffffffe000203ac4:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000203ac8:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203acc:	00078513          	mv	a0,a5
ffffffe000203ad0:	02813083          	ld	ra,40(sp)
ffffffe000203ad4:	02013403          	ld	s0,32(sp)
ffffffe000203ad8:	07010113          	addi	sp,sp,112
ffffffe000203adc:	00008067          	ret

ffffffe000203ae0 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203ae0:	fe010113          	addi	sp,sp,-32
ffffffe000203ae4:	00813c23          	sd	s0,24(sp)
ffffffe000203ae8:	02010413          	addi	s0,sp,32
ffffffe000203aec:	00050793          	mv	a5,a0
ffffffe000203af0:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203af4:	fec42783          	lw	a5,-20(s0)
ffffffe000203af8:	fff7879b          	addiw	a5,a5,-1
ffffffe000203afc:	0007879b          	sext.w	a5,a5
ffffffe000203b00:	02079713          	slli	a4,a5,0x20
ffffffe000203b04:	02075713          	srli	a4,a4,0x20
ffffffe000203b08:	00006797          	auipc	a5,0x6
ffffffe000203b0c:	51078793          	addi	a5,a5,1296 # ffffffe00020a018 <seed>
ffffffe000203b10:	00e7b023          	sd	a4,0(a5)
}
ffffffe000203b14:	00000013          	nop
ffffffe000203b18:	01813403          	ld	s0,24(sp)
ffffffe000203b1c:	02010113          	addi	sp,sp,32
ffffffe000203b20:	00008067          	ret

ffffffe000203b24 <rand>:

int rand(void) {
ffffffe000203b24:	ff010113          	addi	sp,sp,-16
ffffffe000203b28:	00813423          	sd	s0,8(sp)
ffffffe000203b2c:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000203b30:	00006797          	auipc	a5,0x6
ffffffe000203b34:	4e878793          	addi	a5,a5,1256 # ffffffe00020a018 <seed>
ffffffe000203b38:	0007b703          	ld	a4,0(a5)
ffffffe000203b3c:	00001797          	auipc	a5,0x1
ffffffe000203b40:	a1478793          	addi	a5,a5,-1516 # ffffffe000204550 <lowerxdigits.0+0x18>
ffffffe000203b44:	0007b783          	ld	a5,0(a5)
ffffffe000203b48:	02f707b3          	mul	a5,a4,a5
ffffffe000203b4c:	00178713          	addi	a4,a5,1
ffffffe000203b50:	00006797          	auipc	a5,0x6
ffffffe000203b54:	4c878793          	addi	a5,a5,1224 # ffffffe00020a018 <seed>
ffffffe000203b58:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000203b5c:	00006797          	auipc	a5,0x6
ffffffe000203b60:	4bc78793          	addi	a5,a5,1212 # ffffffe00020a018 <seed>
ffffffe000203b64:	0007b783          	ld	a5,0(a5)
ffffffe000203b68:	0217d793          	srli	a5,a5,0x21
ffffffe000203b6c:	0007879b          	sext.w	a5,a5
}
ffffffe000203b70:	00078513          	mv	a0,a5
ffffffe000203b74:	00813403          	ld	s0,8(sp)
ffffffe000203b78:	01010113          	addi	sp,sp,16
ffffffe000203b7c:	00008067          	ret

ffffffe000203b80 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203b80:	fc010113          	addi	sp,sp,-64
ffffffe000203b84:	02813c23          	sd	s0,56(sp)
ffffffe000203b88:	04010413          	addi	s0,sp,64
ffffffe000203b8c:	fca43c23          	sd	a0,-40(s0)
ffffffe000203b90:	00058793          	mv	a5,a1
ffffffe000203b94:	fcc43423          	sd	a2,-56(s0)
ffffffe000203b98:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000203b9c:	fd843783          	ld	a5,-40(s0)
ffffffe000203ba0:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203ba4:	fe043423          	sd	zero,-24(s0)
ffffffe000203ba8:	0280006f          	j	ffffffe000203bd0 <memset+0x50>
        s[i] = c;
ffffffe000203bac:	fe043703          	ld	a4,-32(s0)
ffffffe000203bb0:	fe843783          	ld	a5,-24(s0)
ffffffe000203bb4:	00f707b3          	add	a5,a4,a5
ffffffe000203bb8:	fd442703          	lw	a4,-44(s0)
ffffffe000203bbc:	0ff77713          	zext.b	a4,a4
ffffffe000203bc0:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203bc4:	fe843783          	ld	a5,-24(s0)
ffffffe000203bc8:	00178793          	addi	a5,a5,1
ffffffe000203bcc:	fef43423          	sd	a5,-24(s0)
ffffffe000203bd0:	fe843703          	ld	a4,-24(s0)
ffffffe000203bd4:	fc843783          	ld	a5,-56(s0)
ffffffe000203bd8:	fcf76ae3          	bltu	a4,a5,ffffffe000203bac <memset+0x2c>
    }
    return dest;
ffffffe000203bdc:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203be0:	00078513          	mv	a0,a5
ffffffe000203be4:	03813403          	ld	s0,56(sp)
ffffffe000203be8:	04010113          	addi	sp,sp,64
ffffffe000203bec:	00008067          	ret

ffffffe000203bf0 <memcpy>:

void *memcpy(void *dest, const void *src, uint64_t n) {
ffffffe000203bf0:	fb010113          	addi	sp,sp,-80
ffffffe000203bf4:	04813423          	sd	s0,72(sp)
ffffffe000203bf8:	05010413          	addi	s0,sp,80
ffffffe000203bfc:	fca43423          	sd	a0,-56(s0)
ffffffe000203c00:	fcb43023          	sd	a1,-64(s0)
ffffffe000203c04:	fac43c23          	sd	a2,-72(s0)
    char *d = (char *)dest;
ffffffe000203c08:	fc843783          	ld	a5,-56(s0)
ffffffe000203c0c:	fef43023          	sd	a5,-32(s0)
    const char *s = (const char *)src;
ffffffe000203c10:	fc043783          	ld	a5,-64(s0)
ffffffe000203c14:	fcf43c23          	sd	a5,-40(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203c18:	fe043423          	sd	zero,-24(s0)
ffffffe000203c1c:	0300006f          	j	ffffffe000203c4c <memcpy+0x5c>
        d[i] = s[i];
ffffffe000203c20:	fd843703          	ld	a4,-40(s0)
ffffffe000203c24:	fe843783          	ld	a5,-24(s0)
ffffffe000203c28:	00f70733          	add	a4,a4,a5
ffffffe000203c2c:	fe043683          	ld	a3,-32(s0)
ffffffe000203c30:	fe843783          	ld	a5,-24(s0)
ffffffe000203c34:	00f687b3          	add	a5,a3,a5
ffffffe000203c38:	00074703          	lbu	a4,0(a4)
ffffffe000203c3c:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203c40:	fe843783          	ld	a5,-24(s0)
ffffffe000203c44:	00178793          	addi	a5,a5,1
ffffffe000203c48:	fef43423          	sd	a5,-24(s0)
ffffffe000203c4c:	fe843703          	ld	a4,-24(s0)
ffffffe000203c50:	fb843783          	ld	a5,-72(s0)
ffffffe000203c54:	fcf766e3          	bltu	a4,a5,ffffffe000203c20 <memcpy+0x30>
    }
    return dest;
ffffffe000203c58:	fc843783          	ld	a5,-56(s0)
}
ffffffe000203c5c:	00078513          	mv	a0,a5
ffffffe000203c60:	04813403          	ld	s0,72(sp)
ffffffe000203c64:	05010113          	addi	sp,sp,80
ffffffe000203c68:	00008067          	ret
