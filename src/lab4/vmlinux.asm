
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
ffffffe000200000:	00009117          	auipc	sp,0x9
ffffffe000200004:	00010113          	mv	sp,sp
    call setup_vm
ffffffe000200008:	3c9010ef          	jal	ffffffe000201bd0 <setup_vm>
    call relocate
ffffffe00020000c:	044000ef          	jal	ffffffe000200050 <relocate>
    call mm_init
ffffffe000200010:	3b1000ef          	jal	ffffffe000200bc0 <mm_init>

    call setup_vm_final
ffffffe000200014:	6a9010ef          	jal	ffffffe000201ebc <setup_vm_final>

    
    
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
ffffffe000200044:	674010ef          	jal	ffffffe0002016b8 <sbi_set_timer>
    # 注释掉 sstatus.SIE 设置，确保 schedule 过程不受中断影响
    # 根据 RISC-V Privileged Spec，CPU 在用户态运行时会自动接收 S 态时钟中断
    # li t0, 1<<1
    # csrs sstatus, t0 # 按位或，只修改sstatus[SIE]

    call task_init
ffffffe000200048:	659000ef          	jal	ffffffe000200ea0 <task_init>
    j start_kernel # 无条件跳转到内核启动函数start_kernel
ffffffe00020004c:	7b50106f          	j	ffffffe000202000 <start_kernel>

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
ffffffe000200080:	0000a397          	auipc	t2,0xa
ffffffe000200084:	f8038393          	addi	t2,t2,-128 # ffffffe00020a000 <early_pgtbl>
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
ffffffe0002000b8:	f0010113          	addi	sp,sp,-256 # ffffffe000208f00 <_sbss+0xf00>
 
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
ffffffe00020014c:	1bd010ef          	jal	ffffffe000201b08 <trap_handler>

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
ffffffe000200320:	398010ef          	jal	ffffffe0002016b8 <sbi_set_timer>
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
ffffffe000200360:	3a5020ef          	jal	ffffffe000202f04 <printk>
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
ffffffe000200440:	2c5020ef          	jal	ffffffe000202f04 <printk>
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
ffffffe00020053c:	00009797          	auipc	a5,0x9
ffffffe000200540:	ae478793          	addi	a5,a5,-1308 # ffffffe000209020 <buddy>
ffffffe000200544:	fe843703          	ld	a4,-24(s0)
ffffffe000200548:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe00020054c:	00005797          	auipc	a5,0x5
ffffffe000200550:	abc78793          	addi	a5,a5,-1348 # ffffffe000205008 <free_page_start>
ffffffe000200554:	0007b703          	ld	a4,0(a5)
ffffffe000200558:	00009797          	auipc	a5,0x9
ffffffe00020055c:	ac878793          	addi	a5,a5,-1336 # ffffffe000209020 <buddy>
ffffffe000200560:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200564:	00005797          	auipc	a5,0x5
ffffffe000200568:	aa478793          	addi	a5,a5,-1372 # ffffffe000205008 <free_page_start>
ffffffe00020056c:	0007b703          	ld	a4,0(a5)
ffffffe000200570:	00009797          	auipc	a5,0x9
ffffffe000200574:	ab078793          	addi	a5,a5,-1360 # ffffffe000209020 <buddy>
ffffffe000200578:	0007b783          	ld	a5,0(a5)
ffffffe00020057c:	00479793          	slli	a5,a5,0x4
ffffffe000200580:	00f70733          	add	a4,a4,a5
ffffffe000200584:	00005797          	auipc	a5,0x5
ffffffe000200588:	a8478793          	addi	a5,a5,-1404 # ffffffe000205008 <free_page_start>
ffffffe00020058c:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe000200590:	00009797          	auipc	a5,0x9
ffffffe000200594:	a9078793          	addi	a5,a5,-1392 # ffffffe000209020 <buddy>
ffffffe000200598:	0087b703          	ld	a4,8(a5)
ffffffe00020059c:	00009797          	auipc	a5,0x9
ffffffe0002005a0:	a8478793          	addi	a5,a5,-1404 # ffffffe000209020 <buddy>
ffffffe0002005a4:	0007b783          	ld	a5,0(a5)
ffffffe0002005a8:	00479793          	slli	a5,a5,0x4
ffffffe0002005ac:	00078613          	mv	a2,a5
ffffffe0002005b0:	00000593          	li	a1,0
ffffffe0002005b4:	00070513          	mv	a0,a4
ffffffe0002005b8:	26d020ef          	jal	ffffffe000203024 <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002005bc:	00009797          	auipc	a5,0x9
ffffffe0002005c0:	a6478793          	addi	a5,a5,-1436 # ffffffe000209020 <buddy>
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
ffffffe0002005f8:	00009797          	auipc	a5,0x9
ffffffe0002005fc:	a2878793          	addi	a5,a5,-1496 # ffffffe000209020 <buddy>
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
ffffffe000200624:	00009797          	auipc	a5,0x9
ffffffe000200628:	9fc78793          	addi	a5,a5,-1540 # ffffffe000209020 <buddy>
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
ffffffe000200698:	06d020ef          	jal	ffffffe000202f04 <printk>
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
ffffffe0002006cc:	00009797          	auipc	a5,0x9
ffffffe0002006d0:	95478793          	addi	a5,a5,-1708 # ffffffe000209020 <buddy>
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
ffffffe000200714:	00009797          	auipc	a5,0x9
ffffffe000200718:	90c78793          	addi	a5,a5,-1780 # ffffffe000209020 <buddy>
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
ffffffe00020073c:	00009797          	auipc	a5,0x9
ffffffe000200740:	8e478793          	addi	a5,a5,-1820 # ffffffe000209020 <buddy>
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
ffffffe000200780:	00009797          	auipc	a5,0x9
ffffffe000200784:	8a078793          	addi	a5,a5,-1888 # ffffffe000209020 <buddy>
ffffffe000200788:	0087b703          	ld	a4,8(a5)
ffffffe00020078c:	fe043783          	ld	a5,-32(s0)
ffffffe000200790:	00479793          	slli	a5,a5,0x4
ffffffe000200794:	00878793          	addi	a5,a5,8
ffffffe000200798:	00f707b3          	add	a5,a4,a5
ffffffe00020079c:	0007b783          	ld	a5,0(a5)
ffffffe0002007a0:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002007a4:	00009797          	auipc	a5,0x9
ffffffe0002007a8:	87c78793          	addi	a5,a5,-1924 # ffffffe000209020 <buddy>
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
ffffffe0002007dc:	00009797          	auipc	a5,0x9
ffffffe0002007e0:	84478793          	addi	a5,a5,-1980 # ffffffe000209020 <buddy>
ffffffe0002007e4:	0087b703          	ld	a4,8(a5)
ffffffe0002007e8:	fe043783          	ld	a5,-32(s0)
ffffffe0002007ec:	00379793          	slli	a5,a5,0x3
ffffffe0002007f0:	00f707b3          	add	a5,a4,a5
ffffffe0002007f4:	fe843703          	ld	a4,-24(s0)
ffffffe0002007f8:	00e7b023          	sd	a4,0(a5)
ffffffe0002007fc:	0300006f          	j	ffffffe00020082c <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe000200800:	00009797          	auipc	a5,0x9
ffffffe000200804:	82078793          	addi	a5,a5,-2016 # ffffffe000209020 <buddy>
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
ffffffe000200898:	00008797          	auipc	a5,0x8
ffffffe00020089c:	78878793          	addi	a5,a5,1928 # ffffffe000209020 <buddy>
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
ffffffe0002008c4:	00008797          	auipc	a5,0x8
ffffffe0002008c8:	75c78793          	addi	a5,a5,1884 # ffffffe000209020 <buddy>
ffffffe0002008cc:	0007b783          	ld	a5,0(a5)
ffffffe0002008d0:	fef43023          	sd	a5,-32(s0)
ffffffe0002008d4:	05c0006f          	j	ffffffe000200930 <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002008d8:	00008797          	auipc	a5,0x8
ffffffe0002008dc:	74878793          	addi	a5,a5,1864 # ffffffe000209020 <buddy>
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
ffffffe00020093c:	00008797          	auipc	a5,0x8
ffffffe000200940:	6e478793          	addi	a5,a5,1764 # ffffffe000209020 <buddy>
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
ffffffe000200968:	00008797          	auipc	a5,0x8
ffffffe00020096c:	6b878793          	addi	a5,a5,1720 # ffffffe000209020 <buddy>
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
ffffffe000200994:	00008797          	auipc	a5,0x8
ffffffe000200998:	68c78793          	addi	a5,a5,1676 # ffffffe000209020 <buddy>
ffffffe00020099c:	0087b703          	ld	a4,8(a5)
ffffffe0002009a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002009a4:	00178793          	addi	a5,a5,1
ffffffe0002009a8:	00479793          	slli	a5,a5,0x4
ffffffe0002009ac:	00f707b3          	add	a5,a4,a5
ffffffe0002009b0:	0007b603          	ld	a2,0(a5)
ffffffe0002009b4:	00008797          	auipc	a5,0x8
ffffffe0002009b8:	66c78793          	addi	a5,a5,1644 # ffffffe000209020 <buddy>
ffffffe0002009bc:	0087b703          	ld	a4,8(a5)
ffffffe0002009c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002009c4:	00479793          	slli	a5,a5,0x4
ffffffe0002009c8:	00878793          	addi	a5,a5,8
ffffffe0002009cc:	00f707b3          	add	a5,a4,a5
ffffffe0002009d0:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002009d4:	00008797          	auipc	a5,0x8
ffffffe0002009d8:	64c78793          	addi	a5,a5,1612 # ffffffe000209020 <buddy>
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
ffffffe000200bdc:	328020ef          	jal	ffffffe000202f04 <printk>
}
ffffffe000200be0:	00000013          	nop
ffffffe000200be4:	00813083          	ld	ra,8(sp)
ffffffe000200be8:	00013403          	ld	s0,0(sp)
ffffffe000200bec:	01010113          	addi	sp,sp,16
ffffffe000200bf0:	00008067          	ret

ffffffe000200bf4 <r_sstatus>:
#define PTE_R (1UL << 1)
#define PTE_W (1UL << 2)
#define PTE_X (1UL << 3)
#define PTE_U (1UL << 4)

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
ffffffe000200c94:	270020ef          	jal	ffffffe000202f04 <printk>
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
ffffffe000200d78:	2ac020ef          	jal	ffffffe000203024 <memset>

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
ffffffe000200dc0:	2d4020ef          	jal	ffffffe000203094 <memcpy>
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
ffffffe000200e58:	675000ef          	jal	ffffffe000201ccc <create_mapping>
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
ffffffe000200ea0:	fc010113          	addi	sp,sp,-64
ffffffe000200ea4:	02113c23          	sd	ra,56(sp)
ffffffe000200ea8:	02813823          	sd	s0,48(sp)
ffffffe000200eac:	02913423          	sd	s1,40(sp)
ffffffe000200eb0:	04010413          	addi	s0,sp,64
    srand(2024);
ffffffe000200eb4:	7e800513          	li	a0,2024
ffffffe000200eb8:	0cc020ef          	jal	ffffffe000202f84 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
ffffffe000200ebc:	c2dff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000200ec0:	00050713          	mv	a4,a0
ffffffe000200ec4:	00008797          	auipc	a5,0x8
ffffffe000200ec8:	14478793          	addi	a5,a5,324 # ffffffe000209008 <idle>
ffffffe000200ecc:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
ffffffe000200ed0:	00008797          	auipc	a5,0x8
ffffffe000200ed4:	13878793          	addi	a5,a5,312 # ffffffe000209008 <idle>
ffffffe000200ed8:	0007b783          	ld	a5,0(a5)
ffffffe000200edc:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200ee0:	00008797          	auipc	a5,0x8
ffffffe000200ee4:	12878793          	addi	a5,a5,296 # ffffffe000209008 <idle>
ffffffe000200ee8:	0007b783          	ld	a5,0(a5)
ffffffe000200eec:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ef0:	00008797          	auipc	a5,0x8
ffffffe000200ef4:	11878793          	addi	a5,a5,280 # ffffffe000209008 <idle>
ffffffe000200ef8:	0007b783          	ld	a5,0(a5)
ffffffe000200efc:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200f00:	00008797          	auipc	a5,0x8
ffffffe000200f04:	10878793          	addi	a5,a5,264 # ffffffe000209008 <idle>
ffffffe000200f08:	0007b783          	ld	a5,0(a5)
ffffffe000200f0c:	0007bc23          	sd	zero,24(a5)
    current = idle;
ffffffe000200f10:	00008797          	auipc	a5,0x8
ffffffe000200f14:	0f878793          	addi	a5,a5,248 # ffffffe000209008 <idle>
ffffffe000200f18:	0007b703          	ld	a4,0(a5)
ffffffe000200f1c:	00008797          	auipc	a5,0x8
ffffffe000200f20:	0f478793          	addi	a5,a5,244 # ffffffe000209010 <current>
ffffffe000200f24:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200f28:	00008797          	auipc	a5,0x8
ffffffe000200f2c:	0e078793          	addi	a5,a5,224 # ffffffe000209008 <idle>
ffffffe000200f30:	0007b703          	ld	a4,0(a5)
ffffffe000200f34:	00008797          	auipc	a5,0x8
ffffffe000200f38:	0fc78793          	addi	a5,a5,252 # ffffffe000209030 <task>
ffffffe000200f3c:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
    for(int i = 1; i < NR_TASKS; i++){
ffffffe000200f40:	00100793          	li	a5,1
ffffffe000200f44:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f48:	2580006f          	j	ffffffe0002011a0 <task_init+0x300>
        task[i] = (struct task_struct*)kalloc();
ffffffe000200f4c:	b9dff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000200f50:	00050693          	mv	a3,a0
ffffffe000200f54:	00008717          	auipc	a4,0x8
ffffffe000200f58:	0dc70713          	addi	a4,a4,220 # ffffffe000209030 <task>
ffffffe000200f5c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f60:	00379793          	slli	a5,a5,0x3
ffffffe000200f64:	00f707b3          	add	a5,a4,a5
ffffffe000200f68:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe000200f6c:	00008717          	auipc	a4,0x8
ffffffe000200f70:	0c470713          	addi	a4,a4,196 # ffffffe000209030 <task>
ffffffe000200f74:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f78:	00379793          	slli	a5,a5,0x3
ffffffe000200f7c:	00f707b3          	add	a5,a4,a5
ffffffe000200f80:	0007b783          	ld	a5,0(a5)
ffffffe000200f84:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe000200f88:	00008717          	auipc	a4,0x8
ffffffe000200f8c:	0a870713          	addi	a4,a4,168 # ffffffe000209030 <task>
ffffffe000200f90:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f94:	00379793          	slli	a5,a5,0x3
ffffffe000200f98:	00f707b3          	add	a5,a4,a5
ffffffe000200f9c:	0007b783          	ld	a5,0(a5)
ffffffe000200fa0:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000200fa4:	024020ef          	jal	ffffffe000202fc8 <rand>
ffffffe000200fa8:	00050793          	mv	a5,a0
ffffffe000200fac:	00078713          	mv	a4,a5
ffffffe000200fb0:	00a00793          	li	a5,10
ffffffe000200fb4:	02f767bb          	remw	a5,a4,a5
ffffffe000200fb8:	0007879b          	sext.w	a5,a5
ffffffe000200fbc:	0017879b          	addiw	a5,a5,1
ffffffe000200fc0:	0007869b          	sext.w	a3,a5
ffffffe000200fc4:	00008717          	auipc	a4,0x8
ffffffe000200fc8:	06c70713          	addi	a4,a4,108 # ffffffe000209030 <task>
ffffffe000200fcc:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fd0:	00379793          	slli	a5,a5,0x3
ffffffe000200fd4:	00f707b3          	add	a5,a4,a5
ffffffe000200fd8:	0007b783          	ld	a5,0(a5)
ffffffe000200fdc:	00068713          	mv	a4,a3
ffffffe000200fe0:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe000200fe4:	00008717          	auipc	a4,0x8
ffffffe000200fe8:	04c70713          	addi	a4,a4,76 # ffffffe000209030 <task>
ffffffe000200fec:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ff0:	00379793          	slli	a5,a5,0x3
ffffffe000200ff4:	00f707b3          	add	a5,a4,a5
ffffffe000200ff8:	0007b783          	ld	a5,0(a5)
ffffffe000200ffc:	fdc42703          	lw	a4,-36(s0)
ffffffe000201000:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
ffffffe000201004:	00008717          	auipc	a4,0x8
ffffffe000201008:	02c70713          	addi	a4,a4,44 # ffffffe000209030 <task>
ffffffe00020100c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201010:	00379793          	slli	a5,a5,0x3
ffffffe000201014:	00f707b3          	add	a5,a4,a5
ffffffe000201018:	0007b783          	ld	a5,0(a5)
ffffffe00020101c:	fffff717          	auipc	a4,0xfffff
ffffffe000201020:	1c870713          	addi	a4,a4,456 # ffffffe0002001e4 <__dummy>
ffffffe000201024:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201028:	00008717          	auipc	a4,0x8
ffffffe00020102c:	00870713          	addi	a4,a4,8 # ffffffe000209030 <task>
ffffffe000201030:	fdc42783          	lw	a5,-36(s0)
ffffffe000201034:	00379793          	slli	a5,a5,0x3
ffffffe000201038:	00f707b3          	add	a5,a4,a5
ffffffe00020103c:	0007b783          	ld	a5,0(a5)
ffffffe000201040:	00078693          	mv	a3,a5
ffffffe000201044:	00008717          	auipc	a4,0x8
ffffffe000201048:	fec70713          	addi	a4,a4,-20 # ffffffe000209030 <task>
ffffffe00020104c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201050:	00379793          	slli	a5,a5,0x3
ffffffe000201054:	00f707b3          	add	a5,a4,a5
ffffffe000201058:	0007b783          	ld	a5,0(a5)
ffffffe00020105c:	00001737          	lui	a4,0x1
ffffffe000201060:	00e68733          	add	a4,a3,a4
ffffffe000201064:	02e7b423          	sd	a4,40(a5)

        // 1. 初始化 sstatus, sscratch (sepc 将在 load_program 中设置)
        task[i]->thread.sscratch = USER_END;  // 用户态栈指针
ffffffe000201068:	00008717          	auipc	a4,0x8
ffffffe00020106c:	fc870713          	addi	a4,a4,-56 # ffffffe000209030 <task>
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
ffffffe000201090:	fca43823          	sd	a0,-48(s0)
        status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
ffffffe000201094:	fd043783          	ld	a5,-48(s0)
ffffffe000201098:	eff7f793          	andi	a5,a5,-257
ffffffe00020109c:	fcf43823          	sd	a5,-48(s0)
        status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
ffffffe0002010a0:	fd043703          	ld	a4,-48(s0)
ffffffe0002010a4:	000407b7          	lui	a5,0x40
ffffffe0002010a8:	00f767b3          	or	a5,a4,a5
ffffffe0002010ac:	fcf43823          	sd	a5,-48(s0)
        task[i]->thread.sstatus = status;
ffffffe0002010b0:	00008717          	auipc	a4,0x8
ffffffe0002010b4:	f8070713          	addi	a4,a4,-128 # ffffffe000209030 <task>
ffffffe0002010b8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010bc:	00379793          	slli	a5,a5,0x3
ffffffe0002010c0:	00f707b3          	add	a5,a4,a5
ffffffe0002010c4:	0007b783          	ld	a5,0(a5) # 40000 <PGSIZE+0x3f000>
ffffffe0002010c8:	fd043703          	ld	a4,-48(s0)
ffffffe0002010cc:	08e7bc23          	sd	a4,152(a5)

        // 2. 创建进程独立页表
        task[i]->pgd = (uint64_t*)kalloc();
ffffffe0002010d0:	00008717          	auipc	a4,0x8
ffffffe0002010d4:	f6070713          	addi	a4,a4,-160 # ffffffe000209030 <task>
ffffffe0002010d8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010dc:	00379793          	slli	a5,a5,0x3
ffffffe0002010e0:	00f707b3          	add	a5,a4,a5
ffffffe0002010e4:	0007b483          	ld	s1,0(a5)
ffffffe0002010e8:	a01ff0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe0002010ec:	00050793          	mv	a5,a0
ffffffe0002010f0:	0af4b423          	sd	a5,168(s1)
        memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表
ffffffe0002010f4:	00008717          	auipc	a4,0x8
ffffffe0002010f8:	f3c70713          	addi	a4,a4,-196 # ffffffe000209030 <task>
ffffffe0002010fc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201100:	00379793          	slli	a5,a5,0x3
ffffffe000201104:	00f707b3          	add	a5,a4,a5
ffffffe000201108:	0007b783          	ld	a5,0(a5)
ffffffe00020110c:	0a87b783          	ld	a5,168(a5)
ffffffe000201110:	00001637          	lui	a2,0x1
ffffffe000201114:	0000a597          	auipc	a1,0xa
ffffffe000201118:	eec58593          	addi	a1,a1,-276 # ffffffe00020b000 <swapper_pg_dir>
ffffffe00020111c:	00078513          	mv	a0,a5
ffffffe000201120:	775010ef          	jal	ffffffe000203094 <memcpy>

        // 3. 加载 ELF 格式的用户程序
        // load_program 会解析 ELF 文件，加载所有 PT_LOAD segments
        // 并设置 task[i]->thread.sepc 为程序入口点
        load_program(task[i]);
ffffffe000201124:	00008717          	auipc	a4,0x8
ffffffe000201128:	f0c70713          	addi	a4,a4,-244 # ffffffe000209030 <task>
ffffffe00020112c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201130:	00379793          	slli	a5,a5,0x3
ffffffe000201134:	00f707b3          	add	a5,a4,a5
ffffffe000201138:	0007b783          	ld	a5,0(a5)
ffffffe00020113c:	00078513          	mv	a0,a5
ffffffe000201140:	addff0ef          	jal	ffffffe000200c1c <load_program>

        // 4. 分配并映射用户态栈
        uint64_t *user_stack = (uint64_t*)alloc_page();
ffffffe000201144:	931ff0ef          	jal	ffffffe000200a74 <alloc_page>
ffffffe000201148:	fca43423          	sd	a0,-56(s0)

        // 映射用户态栈到 USER_END - PGSIZE 处 (用户态栈从高地址向低地址增长)
        create_mapping(task[i]->pgd,
ffffffe00020114c:	00008717          	auipc	a4,0x8
ffffffe000201150:	ee470713          	addi	a4,a4,-284 # ffffffe000209030 <task>
ffffffe000201154:	fdc42783          	lw	a5,-36(s0)
ffffffe000201158:	00379793          	slli	a5,a5,0x3
ffffffe00020115c:	00f707b3          	add	a5,a4,a5
ffffffe000201160:	0007b783          	ld	a5,0(a5)
ffffffe000201164:	0a87b503          	ld	a0,168(a5)
                      USER_END - PGSIZE,
                      (uint64_t)user_stack - PA2VA_OFFSET,  // 物理地址
ffffffe000201168:	fc843703          	ld	a4,-56(s0)
        create_mapping(task[i]->pgd,
ffffffe00020116c:	04100793          	li	a5,65
ffffffe000201170:	01f79793          	slli	a5,a5,0x1f
ffffffe000201174:	00f707b3          	add	a5,a4,a5
ffffffe000201178:	01700713          	li	a4,23
ffffffe00020117c:	000016b7          	lui	a3,0x1
ffffffe000201180:	00078613          	mv	a2,a5
ffffffe000201184:	040007b7          	lui	a5,0x4000
ffffffe000201188:	fff78793          	addi	a5,a5,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe00020118c:	00c79593          	slli	a1,a5,0xc
ffffffe000201190:	33d000ef          	jal	ffffffe000201ccc <create_mapping>
    for(int i = 1; i < NR_TASKS; i++){
ffffffe000201194:	fdc42783          	lw	a5,-36(s0)
ffffffe000201198:	0017879b          	addiw	a5,a5,1
ffffffe00020119c:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002011a0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002011a4:	0007871b          	sext.w	a4,a5
ffffffe0002011a8:	00400793          	li	a5,4
ffffffe0002011ac:	dae7d0e3          	bge	a5,a4,ffffffe000200f4c <task_init+0xac>
                      PGSIZE,
                      PTE_U | PTE_R | PTE_W | PTE_V);
    }

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
ffffffe0002011b0:	00003517          	auipc	a0,0x3
ffffffe0002011b4:	ef850513          	addi	a0,a0,-264 # ffffffe0002040a8 <_srodata+0xa8>
ffffffe0002011b8:	54d010ef          	jal	ffffffe000202f04 <printk>
}
ffffffe0002011bc:	00000013          	nop
ffffffe0002011c0:	03813083          	ld	ra,56(sp)
ffffffe0002011c4:	03013403          	ld	s0,48(sp)
ffffffe0002011c8:	02813483          	ld	s1,40(sp)
ffffffe0002011cc:	04010113          	addi	sp,sp,64
ffffffe0002011d0:	00008067          	ret

ffffffe0002011d4 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe0002011d4:	fd010113          	addi	sp,sp,-48
ffffffe0002011d8:	02113423          	sd	ra,40(sp)
ffffffe0002011dc:	02813023          	sd	s0,32(sp)
ffffffe0002011e0:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
ffffffe0002011e4:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe0002011e8:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe0002011ec:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe0002011f0:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe0002011f4:	fff00793          	li	a5,-1
ffffffe0002011f8:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002011fc:	fe442783          	lw	a5,-28(s0)
ffffffe000201200:	0007871b          	sext.w	a4,a5
ffffffe000201204:	fff00793          	li	a5,-1
ffffffe000201208:	00f70e63          	beq	a4,a5,ffffffe000201224 <dummy+0x50>
ffffffe00020120c:	00008797          	auipc	a5,0x8
ffffffe000201210:	e0478793          	addi	a5,a5,-508 # ffffffe000209010 <current>
ffffffe000201214:	0007b783          	ld	a5,0(a5)
ffffffe000201218:	0087b703          	ld	a4,8(a5)
ffffffe00020121c:	fe442783          	lw	a5,-28(s0)
ffffffe000201220:	fcf70ee3          	beq	a4,a5,ffffffe0002011fc <dummy+0x28>
ffffffe000201224:	00008797          	auipc	a5,0x8
ffffffe000201228:	dec78793          	addi	a5,a5,-532 # ffffffe000209010 <current>
ffffffe00020122c:	0007b783          	ld	a5,0(a5)
ffffffe000201230:	0087b783          	ld	a5,8(a5)
ffffffe000201234:	fc0784e3          	beqz	a5,ffffffe0002011fc <dummy+0x28>
            if (current->counter == 1) {
ffffffe000201238:	00008797          	auipc	a5,0x8
ffffffe00020123c:	dd878793          	addi	a5,a5,-552 # ffffffe000209010 <current>
ffffffe000201240:	0007b783          	ld	a5,0(a5)
ffffffe000201244:	0087b703          	ld	a4,8(a5)
ffffffe000201248:	00100793          	li	a5,1
ffffffe00020124c:	00f71e63          	bne	a4,a5,ffffffe000201268 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe000201250:	00008797          	auipc	a5,0x8
ffffffe000201254:	dc078793          	addi	a5,a5,-576 # ffffffe000209010 <current>
ffffffe000201258:	0007b783          	ld	a5,0(a5)
ffffffe00020125c:	0087b703          	ld	a4,8(a5)
ffffffe000201260:	fff70713          	addi	a4,a4,-1
ffffffe000201264:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            // printk("[PID = %d] is ready. counter = %d\n", current->pid, current->counter);
            last_counter = current->counter;
ffffffe000201268:	00008797          	auipc	a5,0x8
ffffffe00020126c:	da878793          	addi	a5,a5,-600 # ffffffe000209010 <current>
ffffffe000201270:	0007b783          	ld	a5,0(a5)
ffffffe000201274:	0087b783          	ld	a5,8(a5)
ffffffe000201278:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe00020127c:	fe843783          	ld	a5,-24(s0)
ffffffe000201280:	00178713          	addi	a4,a5,1
ffffffe000201284:	fd843783          	ld	a5,-40(s0)
ffffffe000201288:	02f777b3          	remu	a5,a4,a5
ffffffe00020128c:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe000201290:	00008797          	auipc	a5,0x8
ffffffe000201294:	d8078793          	addi	a5,a5,-640 # ffffffe000209010 <current>
ffffffe000201298:	0007b783          	ld	a5,0(a5)
ffffffe00020129c:	0187b703          	ld	a4,24(a5)
ffffffe0002012a0:	00008797          	auipc	a5,0x8
ffffffe0002012a4:	d7078793          	addi	a5,a5,-656 # ffffffe000209010 <current>
ffffffe0002012a8:	0007b783          	ld	a5,0(a5)
ffffffe0002012ac:	0087b783          	ld	a5,8(a5)
ffffffe0002012b0:	00078693          	mv	a3,a5
ffffffe0002012b4:	fe843603          	ld	a2,-24(s0)
ffffffe0002012b8:	00070593          	mv	a1,a4
ffffffe0002012bc:	00003517          	auipc	a0,0x3
ffffffe0002012c0:	e1c50513          	addi	a0,a0,-484 # ffffffe0002040d8 <_srodata+0xd8>
ffffffe0002012c4:	441010ef          	jal	ffffffe000202f04 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002012c8:	f35ff06f          	j	ffffffe0002011fc <dummy+0x28>

ffffffe0002012cc <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
ffffffe0002012cc:	fd010113          	addi	sp,sp,-48
ffffffe0002012d0:	02113423          	sd	ra,40(sp)
ffffffe0002012d4:	02813023          	sd	s0,32(sp)
ffffffe0002012d8:	03010413          	addi	s0,sp,48
ffffffe0002012dc:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
ffffffe0002012e0:	00008797          	auipc	a5,0x8
ffffffe0002012e4:	d3078793          	addi	a5,a5,-720 # ffffffe000209010 <current>
ffffffe0002012e8:	0007b783          	ld	a5,0(a5)
ffffffe0002012ec:	fd843703          	ld	a4,-40(s0)
ffffffe0002012f0:	06f70463          	beq	a4,a5,ffffffe000201358 <switch_to+0x8c>
        struct task_struct *prev = current;
ffffffe0002012f4:	00008797          	auipc	a5,0x8
ffffffe0002012f8:	d1c78793          	addi	a5,a5,-740 # ffffffe000209010 <current>
ffffffe0002012fc:	0007b783          	ld	a5,0(a5)
ffffffe000201300:	fef43423          	sd	a5,-24(s0)
        current = next;
ffffffe000201304:	00008797          	auipc	a5,0x8
ffffffe000201308:	d0c78793          	addi	a5,a5,-756 # ffffffe000209010 <current>
ffffffe00020130c:	fd843703          	ld	a4,-40(s0)
ffffffe000201310:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk("\nswitch to [PID = %d COUNTER = %d]\n", current->pid, current->counter);
ffffffe000201314:	00008797          	auipc	a5,0x8
ffffffe000201318:	cfc78793          	addi	a5,a5,-772 # ffffffe000209010 <current>
ffffffe00020131c:	0007b783          	ld	a5,0(a5)
ffffffe000201320:	0187b703          	ld	a4,24(a5)
ffffffe000201324:	00008797          	auipc	a5,0x8
ffffffe000201328:	cec78793          	addi	a5,a5,-788 # ffffffe000209010 <current>
ffffffe00020132c:	0007b783          	ld	a5,0(a5)
ffffffe000201330:	0087b783          	ld	a5,8(a5)
ffffffe000201334:	00078613          	mv	a2,a5
ffffffe000201338:	00070593          	mv	a1,a4
ffffffe00020133c:	00003517          	auipc	a0,0x3
ffffffe000201340:	ddc50513          	addi	a0,a0,-548 # ffffffe000204118 <_srodata+0x118>
ffffffe000201344:	3c1010ef          	jal	ffffffe000202f04 <printk>
        __switch_to(prev, next);
ffffffe000201348:	fd843583          	ld	a1,-40(s0)
ffffffe00020134c:	fe843503          	ld	a0,-24(s0)
ffffffe000201350:	e9dfe0ef          	jal	ffffffe0002001ec <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}
ffffffe000201354:	0100006f          	j	ffffffe000201364 <switch_to+0x98>
        printk("switch_to: same task, no switch\n");
ffffffe000201358:	00003517          	auipc	a0,0x3
ffffffe00020135c:	de850513          	addi	a0,a0,-536 # ffffffe000204140 <_srodata+0x140>
ffffffe000201360:	3a5010ef          	jal	ffffffe000202f04 <printk>
}
ffffffe000201364:	00000013          	nop
ffffffe000201368:	02813083          	ld	ra,40(sp)
ffffffe00020136c:	02013403          	ld	s0,32(sp)
ffffffe000201370:	03010113          	addi	sp,sp,48
ffffffe000201374:	00008067          	ret

ffffffe000201378 <do_timer>:
//     }

    
// }

void do_timer(){
ffffffe000201378:	ff010113          	addi	sp,sp,-16
ffffffe00020137c:	00113423          	sd	ra,8(sp)
ffffffe000201380:	00813023          	sd	s0,0(sp)
ffffffe000201384:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
ffffffe000201388:	00008797          	auipc	a5,0x8
ffffffe00020138c:	c8878793          	addi	a5,a5,-888 # ffffffe000209010 <current>
ffffffe000201390:	0007b703          	ld	a4,0(a5)
ffffffe000201394:	00008797          	auipc	a5,0x8
ffffffe000201398:	c7478793          	addi	a5,a5,-908 # ffffffe000209008 <idle>
ffffffe00020139c:	0007b783          	ld	a5,0(a5)
ffffffe0002013a0:	00f70c63          	beq	a4,a5,ffffffe0002013b8 <do_timer+0x40>
ffffffe0002013a4:	00008797          	auipc	a5,0x8
ffffffe0002013a8:	c6c78793          	addi	a5,a5,-916 # ffffffe000209010 <current>
ffffffe0002013ac:	0007b783          	ld	a5,0(a5)
ffffffe0002013b0:	0087b783          	ld	a5,8(a5)
ffffffe0002013b4:	00079663          	bnez	a5,ffffffe0002013c0 <do_timer+0x48>
        //printk("1\n");
        schedule();
ffffffe0002013b8:	040000ef          	jal	ffffffe0002013f8 <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
ffffffe0002013bc:	0280006f          	j	ffffffe0002013e4 <do_timer+0x6c>
    else if(--current->counter == 0) 
ffffffe0002013c0:	00008797          	auipc	a5,0x8
ffffffe0002013c4:	c5078793          	addi	a5,a5,-944 # ffffffe000209010 <current>
ffffffe0002013c8:	0007b783          	ld	a5,0(a5)
ffffffe0002013cc:	0087b703          	ld	a4,8(a5)
ffffffe0002013d0:	fff70713          	addi	a4,a4,-1
ffffffe0002013d4:	00e7b423          	sd	a4,8(a5)
ffffffe0002013d8:	0087b783          	ld	a5,8(a5)
ffffffe0002013dc:	00079463          	bnez	a5,ffffffe0002013e4 <do_timer+0x6c>
        schedule();
ffffffe0002013e0:	018000ef          	jal	ffffffe0002013f8 <schedule>
}
ffffffe0002013e4:	00000013          	nop
ffffffe0002013e8:	00813083          	ld	ra,8(sp)
ffffffe0002013ec:	00013403          	ld	s0,0(sp)
ffffffe0002013f0:	01010113          	addi	sp,sp,16
ffffffe0002013f4:	00008067          	ret

ffffffe0002013f8 <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
ffffffe0002013f8:	fe010113          	addi	sp,sp,-32
ffffffe0002013fc:	00113c23          	sd	ra,24(sp)
ffffffe000201400:	00813823          	sd	s0,16(sp)
ffffffe000201404:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
ffffffe000201408:	fe042423          	sw	zero,-24(s0)
        c = 0;
ffffffe00020140c:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < NR_TASKS; i++){
ffffffe000201410:	fe042623          	sw	zero,-20(s0)
ffffffe000201414:	0a80006f          	j	ffffffe0002014bc <schedule+0xc4>
            if(!task[i]) {
ffffffe000201418:	00008717          	auipc	a4,0x8
ffffffe00020141c:	c1870713          	addi	a4,a4,-1000 # ffffffe000209030 <task>
ffffffe000201420:	fec42783          	lw	a5,-20(s0)
ffffffe000201424:	00379793          	slli	a5,a5,0x3
ffffffe000201428:	00f707b3          	add	a5,a4,a5
ffffffe00020142c:	0007b783          	ld	a5,0(a5)
ffffffe000201430:	06078e63          	beqz	a5,ffffffe0002014ac <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
ffffffe000201434:	00008717          	auipc	a4,0x8
ffffffe000201438:	bfc70713          	addi	a4,a4,-1028 # ffffffe000209030 <task>
ffffffe00020143c:	fec42783          	lw	a5,-20(s0)
ffffffe000201440:	00379793          	slli	a5,a5,0x3
ffffffe000201444:	00f707b3          	add	a5,a4,a5
ffffffe000201448:	0007b783          	ld	a5,0(a5)
ffffffe00020144c:	0007b783          	ld	a5,0(a5)
ffffffe000201450:	06079063          	bnez	a5,ffffffe0002014b0 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
ffffffe000201454:	fe043783          	ld	a5,-32(s0)
ffffffe000201458:	02078463          	beqz	a5,ffffffe000201480 <schedule+0x88>
ffffffe00020145c:	00008717          	auipc	a4,0x8
ffffffe000201460:	bd470713          	addi	a4,a4,-1068 # ffffffe000209030 <task>
ffffffe000201464:	fec42783          	lw	a5,-20(s0)
ffffffe000201468:	00379793          	slli	a5,a5,0x3
ffffffe00020146c:	00f707b3          	add	a5,a4,a5
ffffffe000201470:	0007b783          	ld	a5,0(a5)
ffffffe000201474:	0087b703          	ld	a4,8(a5)
ffffffe000201478:	fe043783          	ld	a5,-32(s0)
ffffffe00020147c:	02e7fa63          	bgeu	a5,a4,ffffffe0002014b0 <schedule+0xb8>
                    c = task[i]->counter;
ffffffe000201480:	00008717          	auipc	a4,0x8
ffffffe000201484:	bb070713          	addi	a4,a4,-1104 # ffffffe000209030 <task>
ffffffe000201488:	fec42783          	lw	a5,-20(s0)
ffffffe00020148c:	00379793          	slli	a5,a5,0x3
ffffffe000201490:	00f707b3          	add	a5,a4,a5
ffffffe000201494:	0007b783          	ld	a5,0(a5)
ffffffe000201498:	0087b783          	ld	a5,8(a5)
ffffffe00020149c:	fef43023          	sd	a5,-32(s0)
                    next = i;
ffffffe0002014a0:	fec42783          	lw	a5,-20(s0)
ffffffe0002014a4:	fef42423          	sw	a5,-24(s0)
ffffffe0002014a8:	0080006f          	j	ffffffe0002014b0 <schedule+0xb8>
                continue;
ffffffe0002014ac:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
ffffffe0002014b0:	fec42783          	lw	a5,-20(s0)
ffffffe0002014b4:	0017879b          	addiw	a5,a5,1
ffffffe0002014b8:	fef42623          	sw	a5,-20(s0)
ffffffe0002014bc:	fec42783          	lw	a5,-20(s0)
ffffffe0002014c0:	0007871b          	sext.w	a4,a5
ffffffe0002014c4:	00400793          	li	a5,4
ffffffe0002014c8:	f4e7d8e3          	bge	a5,a4,ffffffe000201418 <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
ffffffe0002014cc:	fe043783          	ld	a5,-32(s0)
ffffffe0002014d0:	02f05463          	blez	a5,ffffffe0002014f8 <schedule+0x100>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
ffffffe0002014d4:	00008717          	auipc	a4,0x8
ffffffe0002014d8:	b5c70713          	addi	a4,a4,-1188 # ffffffe000209030 <task>
ffffffe0002014dc:	fe842783          	lw	a5,-24(s0)
ffffffe0002014e0:	00379793          	slli	a5,a5,0x3
ffffffe0002014e4:	00f707b3          	add	a5,a4,a5
ffffffe0002014e8:	0007b783          	ld	a5,0(a5)
ffffffe0002014ec:	00078513          	mv	a0,a5
ffffffe0002014f0:	dddff0ef          	jal	ffffffe0002012cc <switch_to>
            return;
ffffffe0002014f4:	0f00006f          	j	ffffffe0002015e4 <schedule+0x1ec>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 1; i < NR_TASKS; i++){  // 从 1 开始，跳过 idle 进程
ffffffe0002014f8:	00100793          	li	a5,1
ffffffe0002014fc:	fef42623          	sw	a5,-20(s0)
ffffffe000201500:	0d00006f          	j	ffffffe0002015d0 <schedule+0x1d8>
            if(!task[i]) continue;
ffffffe000201504:	00008717          	auipc	a4,0x8
ffffffe000201508:	b2c70713          	addi	a4,a4,-1236 # ffffffe000209030 <task>
ffffffe00020150c:	fec42783          	lw	a5,-20(s0)
ffffffe000201510:	00379793          	slli	a5,a5,0x3
ffffffe000201514:	00f707b3          	add	a5,a4,a5
ffffffe000201518:	0007b783          	ld	a5,0(a5)
ffffffe00020151c:	0a078263          	beqz	a5,ffffffe0002015c0 <schedule+0x1c8>
            task[i]->counter = task[i]->priority;
ffffffe000201520:	00008717          	auipc	a4,0x8
ffffffe000201524:	b1070713          	addi	a4,a4,-1264 # ffffffe000209030 <task>
ffffffe000201528:	fec42783          	lw	a5,-20(s0)
ffffffe00020152c:	00379793          	slli	a5,a5,0x3
ffffffe000201530:	00f707b3          	add	a5,a4,a5
ffffffe000201534:	0007b703          	ld	a4,0(a5)
ffffffe000201538:	00008697          	auipc	a3,0x8
ffffffe00020153c:	af868693          	addi	a3,a3,-1288 # ffffffe000209030 <task>
ffffffe000201540:	fec42783          	lw	a5,-20(s0)
ffffffe000201544:	00379793          	slli	a5,a5,0x3
ffffffe000201548:	00f687b3          	add	a5,a3,a5
ffffffe00020154c:	0007b783          	ld	a5,0(a5)
ffffffe000201550:	01073703          	ld	a4,16(a4)
ffffffe000201554:	00e7b423          	sd	a4,8(a5)
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe000201558:	00008717          	auipc	a4,0x8
ffffffe00020155c:	ad870713          	addi	a4,a4,-1320 # ffffffe000209030 <task>
ffffffe000201560:	fec42783          	lw	a5,-20(s0)
ffffffe000201564:	00379793          	slli	a5,a5,0x3
ffffffe000201568:	00f707b3          	add	a5,a4,a5
ffffffe00020156c:	0007b783          	ld	a5,0(a5)
ffffffe000201570:	0187b583          	ld	a1,24(a5)
ffffffe000201574:	00008717          	auipc	a4,0x8
ffffffe000201578:	abc70713          	addi	a4,a4,-1348 # ffffffe000209030 <task>
ffffffe00020157c:	fec42783          	lw	a5,-20(s0)
ffffffe000201580:	00379793          	slli	a5,a5,0x3
ffffffe000201584:	00f707b3          	add	a5,a4,a5
ffffffe000201588:	0007b783          	ld	a5,0(a5)
ffffffe00020158c:	0107b603          	ld	a2,16(a5)
ffffffe000201590:	00008717          	auipc	a4,0x8
ffffffe000201594:	aa070713          	addi	a4,a4,-1376 # ffffffe000209030 <task>
ffffffe000201598:	fec42783          	lw	a5,-20(s0)
ffffffe00020159c:	00379793          	slli	a5,a5,0x3
ffffffe0002015a0:	00f707b3          	add	a5,a4,a5
ffffffe0002015a4:	0007b783          	ld	a5,0(a5)
ffffffe0002015a8:	0087b783          	ld	a5,8(a5)
ffffffe0002015ac:	00078693          	mv	a3,a5
ffffffe0002015b0:	00003517          	auipc	a0,0x3
ffffffe0002015b4:	bb850513          	addi	a0,a0,-1096 # ffffffe000204168 <_srodata+0x168>
ffffffe0002015b8:	14d010ef          	jal	ffffffe000202f04 <printk>
ffffffe0002015bc:	0080006f          	j	ffffffe0002015c4 <schedule+0x1cc>
            if(!task[i]) continue;
ffffffe0002015c0:	00000013          	nop
        for(i = 1; i < NR_TASKS; i++){  // 从 1 开始，跳过 idle 进程
ffffffe0002015c4:	fec42783          	lw	a5,-20(s0)
ffffffe0002015c8:	0017879b          	addiw	a5,a5,1
ffffffe0002015cc:	fef42623          	sw	a5,-20(s0)
ffffffe0002015d0:	fec42783          	lw	a5,-20(s0)
ffffffe0002015d4:	0007871b          	sext.w	a4,a5
ffffffe0002015d8:	00400793          	li	a5,4
ffffffe0002015dc:	f2e7d4e3          	bge	a5,a4,ffffffe000201504 <schedule+0x10c>
        next = 0;
ffffffe0002015e0:	e29ff06f          	j	ffffffe000201408 <schedule+0x10>
        }
    }
}
ffffffe0002015e4:	01813083          	ld	ra,24(sp)
ffffffe0002015e8:	01013403          	ld	s0,16(sp)
ffffffe0002015ec:	02010113          	addi	sp,sp,32
ffffffe0002015f0:	00008067          	ret

ffffffe0002015f4 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe0002015f4:	f9010113          	addi	sp,sp,-112
ffffffe0002015f8:	06813423          	sd	s0,104(sp)
ffffffe0002015fc:	07010413          	addi	s0,sp,112
ffffffe000201600:	fca43423          	sd	a0,-56(s0)
ffffffe000201604:	fcb43023          	sd	a1,-64(s0)
ffffffe000201608:	fac43c23          	sd	a2,-72(s0)
ffffffe00020160c:	fad43823          	sd	a3,-80(s0)
ffffffe000201610:	fae43423          	sd	a4,-88(s0)
ffffffe000201614:	faf43023          	sd	a5,-96(s0)
ffffffe000201618:	f9043c23          	sd	a6,-104(s0)
ffffffe00020161c:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
ffffffe000201620:	fc843783          	ld	a5,-56(s0)
ffffffe000201624:	fc043703          	ld	a4,-64(s0)
ffffffe000201628:	fb843683          	ld	a3,-72(s0)
ffffffe00020162c:	fb043603          	ld	a2,-80(s0)
ffffffe000201630:	fa843583          	ld	a1,-88(s0)
ffffffe000201634:	fa043503          	ld	a0,-96(s0)
ffffffe000201638:	f9843803          	ld	a6,-104(s0)
ffffffe00020163c:	f9043883          	ld	a7,-112(s0)
ffffffe000201640:	00078893          	mv	a7,a5
ffffffe000201644:	00070813          	mv	a6,a4
ffffffe000201648:	00068513          	mv	a0,a3
ffffffe00020164c:	00060593          	mv	a1,a2
ffffffe000201650:	00058613          	mv	a2,a1
ffffffe000201654:	00050693          	mv	a3,a0
ffffffe000201658:	00080713          	mv	a4,a6
ffffffe00020165c:	00088793          	mv	a5,a7
ffffffe000201660:	00000073          	ecall
ffffffe000201664:	00050513          	mv	a0,a0
ffffffe000201668:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
ffffffe00020166c:	00050793          	mv	a5,a0
ffffffe000201670:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
ffffffe000201674:	00058793          	mv	a5,a1
ffffffe000201678:	fcf43c23          	sd	a5,-40(s0)
    return ret;
ffffffe00020167c:	fd043783          	ld	a5,-48(s0)
ffffffe000201680:	fef43023          	sd	a5,-32(s0)
ffffffe000201684:	fd843783          	ld	a5,-40(s0)
ffffffe000201688:	fef43423          	sd	a5,-24(s0)
ffffffe00020168c:	fe043703          	ld	a4,-32(s0)
ffffffe000201690:	fe843783          	ld	a5,-24(s0)
ffffffe000201694:	00070313          	mv	t1,a4
ffffffe000201698:	00078393          	mv	t2,a5
ffffffe00020169c:	00030713          	mv	a4,t1
ffffffe0002016a0:	00038793          	mv	a5,t2
}
ffffffe0002016a4:	00070513          	mv	a0,a4
ffffffe0002016a8:	00078593          	mv	a1,a5
ffffffe0002016ac:	06813403          	ld	s0,104(sp)
ffffffe0002016b0:	07010113          	addi	sp,sp,112
ffffffe0002016b4:	00008067          	ret

ffffffe0002016b8 <sbi_set_timer>:
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct sbiret sbi_set_timer(uint64_t stime_value){
ffffffe0002016b8:	fc010113          	addi	sp,sp,-64
ffffffe0002016bc:	02113c23          	sd	ra,56(sp)
ffffffe0002016c0:	02813823          	sd	s0,48(sp)
ffffffe0002016c4:	03213423          	sd	s2,40(sp)
ffffffe0002016c8:	03313023          	sd	s3,32(sp)
ffffffe0002016cc:	04010413          	addi	s0,sp,64
ffffffe0002016d0:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe0002016d4:	00000893          	li	a7,0
ffffffe0002016d8:	00000813          	li	a6,0
ffffffe0002016dc:	00000793          	li	a5,0
ffffffe0002016e0:	00000713          	li	a4,0
ffffffe0002016e4:	00000693          	li	a3,0
ffffffe0002016e8:	fc843603          	ld	a2,-56(s0)
ffffffe0002016ec:	00000593          	li	a1,0
ffffffe0002016f0:	54495537          	lui	a0,0x54495
ffffffe0002016f4:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe0002016f8:	efdff0ef          	jal	ffffffe0002015f4 <sbi_ecall>
ffffffe0002016fc:	00050713          	mv	a4,a0
ffffffe000201700:	00058793          	mv	a5,a1
ffffffe000201704:	fce43823          	sd	a4,-48(s0)
ffffffe000201708:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020170c:	fd043703          	ld	a4,-48(s0)
ffffffe000201710:	fd843783          	ld	a5,-40(s0)
ffffffe000201714:	00070913          	mv	s2,a4
ffffffe000201718:	00078993          	mv	s3,a5
ffffffe00020171c:	00090713          	mv	a4,s2
ffffffe000201720:	00098793          	mv	a5,s3
}
ffffffe000201724:	00070513          	mv	a0,a4
ffffffe000201728:	00078593          	mv	a1,a5
ffffffe00020172c:	03813083          	ld	ra,56(sp)
ffffffe000201730:	03013403          	ld	s0,48(sp)
ffffffe000201734:	02813903          	ld	s2,40(sp)
ffffffe000201738:	02013983          	ld	s3,32(sp)
ffffffe00020173c:	04010113          	addi	sp,sp,64
ffffffe000201740:	00008067          	ret

ffffffe000201744 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000201744:	fc010113          	addi	sp,sp,-64
ffffffe000201748:	02113c23          	sd	ra,56(sp)
ffffffe00020174c:	02813823          	sd	s0,48(sp)
ffffffe000201750:	03213423          	sd	s2,40(sp)
ffffffe000201754:	03313023          	sd	s3,32(sp)
ffffffe000201758:	04010413          	addi	s0,sp,64
ffffffe00020175c:	00050793          	mv	a5,a0
ffffffe000201760:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
ffffffe000201764:	fcf44603          	lbu	a2,-49(s0)
ffffffe000201768:	00000893          	li	a7,0
ffffffe00020176c:	00000813          	li	a6,0
ffffffe000201770:	00000793          	li	a5,0
ffffffe000201774:	00000713          	li	a4,0
ffffffe000201778:	00000693          	li	a3,0
ffffffe00020177c:	00200593          	li	a1,2
ffffffe000201780:	44424537          	lui	a0,0x44424
ffffffe000201784:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201788:	e6dff0ef          	jal	ffffffe0002015f4 <sbi_ecall>
ffffffe00020178c:	00050713          	mv	a4,a0
ffffffe000201790:	00058793          	mv	a5,a1
ffffffe000201794:	fce43823          	sd	a4,-48(s0)
ffffffe000201798:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020179c:	fd043703          	ld	a4,-48(s0)
ffffffe0002017a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002017a4:	00070913          	mv	s2,a4
ffffffe0002017a8:	00078993          	mv	s3,a5
ffffffe0002017ac:	00090713          	mv	a4,s2
ffffffe0002017b0:	00098793          	mv	a5,s3
}
ffffffe0002017b4:	00070513          	mv	a0,a4
ffffffe0002017b8:	00078593          	mv	a1,a5
ffffffe0002017bc:	03813083          	ld	ra,56(sp)
ffffffe0002017c0:	03013403          	ld	s0,48(sp)
ffffffe0002017c4:	02813903          	ld	s2,40(sp)
ffffffe0002017c8:	02013983          	ld	s3,32(sp)
ffffffe0002017cc:	04010113          	addi	sp,sp,64
ffffffe0002017d0:	00008067          	ret

ffffffe0002017d4 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
ffffffe0002017d4:	fc010113          	addi	sp,sp,-64
ffffffe0002017d8:	02113c23          	sd	ra,56(sp)
ffffffe0002017dc:	02813823          	sd	s0,48(sp)
ffffffe0002017e0:	03213423          	sd	s2,40(sp)
ffffffe0002017e4:	03313023          	sd	s3,32(sp)
ffffffe0002017e8:	04010413          	addi	s0,sp,64
ffffffe0002017ec:	fca43423          	sd	a0,-56(s0)
ffffffe0002017f0:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
ffffffe0002017f4:	fc843603          	ld	a2,-56(s0)
ffffffe0002017f8:	00000893          	li	a7,0
ffffffe0002017fc:	00000813          	li	a6,0
ffffffe000201800:	00000793          	li	a5,0
ffffffe000201804:	00000713          	li	a4,0
ffffffe000201808:	fc043683          	ld	a3,-64(s0)
ffffffe00020180c:	00000593          	li	a1,0
ffffffe000201810:	44424537          	lui	a0,0x44424
ffffffe000201814:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201818:	dddff0ef          	jal	ffffffe0002015f4 <sbi_ecall>
ffffffe00020181c:	00050713          	mv	a4,a0
ffffffe000201820:	00058793          	mv	a5,a1
ffffffe000201824:	fce43823          	sd	a4,-48(s0)
ffffffe000201828:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020182c:	fd043703          	ld	a4,-48(s0)
ffffffe000201830:	fd843783          	ld	a5,-40(s0)
ffffffe000201834:	00070913          	mv	s2,a4
ffffffe000201838:	00078993          	mv	s3,a5
ffffffe00020183c:	00090713          	mv	a4,s2
ffffffe000201840:	00098793          	mv	a5,s3
}
ffffffe000201844:	00070513          	mv	a0,a4
ffffffe000201848:	00078593          	mv	a1,a5
ffffffe00020184c:	03813083          	ld	ra,56(sp)
ffffffe000201850:	03013403          	ld	s0,48(sp)
ffffffe000201854:	02813903          	ld	s2,40(sp)
ffffffe000201858:	02013983          	ld	s3,32(sp)
ffffffe00020185c:	04010113          	addi	sp,sp,64
ffffffe000201860:	00008067          	ret

ffffffe000201864 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
ffffffe000201864:	fc010113          	addi	sp,sp,-64
ffffffe000201868:	02113c23          	sd	ra,56(sp)
ffffffe00020186c:	02813823          	sd	s0,48(sp)
ffffffe000201870:	03213423          	sd	s2,40(sp)
ffffffe000201874:	03313023          	sd	s3,32(sp)
ffffffe000201878:	04010413          	addi	s0,sp,64
ffffffe00020187c:	fca43423          	sd	a0,-56(s0)
ffffffe000201880:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
ffffffe000201884:	fc843603          	ld	a2,-56(s0)
ffffffe000201888:	00000893          	li	a7,0
ffffffe00020188c:	00000813          	li	a6,0
ffffffe000201890:	00000793          	li	a5,0
ffffffe000201894:	00000713          	li	a4,0
ffffffe000201898:	fc043683          	ld	a3,-64(s0)
ffffffe00020189c:	00100593          	li	a1,1
ffffffe0002018a0:	44424537          	lui	a0,0x44424
ffffffe0002018a4:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002018a8:	d4dff0ef          	jal	ffffffe0002015f4 <sbi_ecall>
ffffffe0002018ac:	00050713          	mv	a4,a0
ffffffe0002018b0:	00058793          	mv	a5,a1
ffffffe0002018b4:	fce43823          	sd	a4,-48(s0)
ffffffe0002018b8:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002018bc:	fd043703          	ld	a4,-48(s0)
ffffffe0002018c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002018c4:	00070913          	mv	s2,a4
ffffffe0002018c8:	00078993          	mv	s3,a5
ffffffe0002018cc:	00090713          	mv	a4,s2
ffffffe0002018d0:	00098793          	mv	a5,s3
}
ffffffe0002018d4:	00070513          	mv	a0,a4
ffffffe0002018d8:	00078593          	mv	a1,a5
ffffffe0002018dc:	03813083          	ld	ra,56(sp)
ffffffe0002018e0:	03013403          	ld	s0,48(sp)
ffffffe0002018e4:	02813903          	ld	s2,40(sp)
ffffffe0002018e8:	02013983          	ld	s3,32(sp)
ffffffe0002018ec:	04010113          	addi	sp,sp,64
ffffffe0002018f0:	00008067          	ret

ffffffe0002018f4 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe0002018f4:	fc010113          	addi	sp,sp,-64
ffffffe0002018f8:	02113c23          	sd	ra,56(sp)
ffffffe0002018fc:	02813823          	sd	s0,48(sp)
ffffffe000201900:	03213423          	sd	s2,40(sp)
ffffffe000201904:	03313023          	sd	s3,32(sp)
ffffffe000201908:	04010413          	addi	s0,sp,64
ffffffe00020190c:	00050793          	mv	a5,a0
ffffffe000201910:	00058713          	mv	a4,a1
ffffffe000201914:	fcf42623          	sw	a5,-52(s0)
ffffffe000201918:	00070793          	mv	a5,a4
ffffffe00020191c:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe000201920:	fcc46603          	lwu	a2,-52(s0)
ffffffe000201924:	fc846683          	lwu	a3,-56(s0)
ffffffe000201928:	00000893          	li	a7,0
ffffffe00020192c:	00000813          	li	a6,0
ffffffe000201930:	00000793          	li	a5,0
ffffffe000201934:	00000713          	li	a4,0
ffffffe000201938:	00000593          	li	a1,0
ffffffe00020193c:	53525537          	lui	a0,0x53525
ffffffe000201940:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000201944:	cb1ff0ef          	jal	ffffffe0002015f4 <sbi_ecall>
ffffffe000201948:	00050713          	mv	a4,a0
ffffffe00020194c:	00058793          	mv	a5,a1
ffffffe000201950:	fce43823          	sd	a4,-48(s0)
ffffffe000201954:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201958:	fd043703          	ld	a4,-48(s0)
ffffffe00020195c:	fd843783          	ld	a5,-40(s0)
ffffffe000201960:	00070913          	mv	s2,a4
ffffffe000201964:	00078993          	mv	s3,a5
ffffffe000201968:	00090713          	mv	a4,s2
ffffffe00020196c:	00098793          	mv	a5,s3
ffffffe000201970:	00070513          	mv	a0,a4
ffffffe000201974:	00078593          	mv	a1,a5
ffffffe000201978:	03813083          	ld	ra,56(sp)
ffffffe00020197c:	03013403          	ld	s0,48(sp)
ffffffe000201980:	02813903          	ld	s2,40(sp)
ffffffe000201984:	02013983          	ld	s3,32(sp)
ffffffe000201988:	04010113          	addi	sp,sp,64
ffffffe00020198c:	00008067          	ret

ffffffe000201990 <sys_write>:
/*
* fd:标准输出即1
* buf:要打印的起始地址
* count:字符串的长度
*/
uint64_t sys_write(unsigned int fd, const char *buf, size_t count){
ffffffe000201990:	fc010113          	addi	sp,sp,-64
ffffffe000201994:	02113c23          	sd	ra,56(sp)
ffffffe000201998:	02813823          	sd	s0,48(sp)
ffffffe00020199c:	04010413          	addi	s0,sp,64
ffffffe0002019a0:	00050793          	mv	a5,a0
ffffffe0002019a4:	fcb43823          	sd	a1,-48(s0)
ffffffe0002019a8:	fcc43423          	sd	a2,-56(s0)
ffffffe0002019ac:	fcf42e23          	sw	a5,-36(s0)
    if(fd == 1){//stdout
ffffffe0002019b0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002019b4:	0007871b          	sext.w	a4,a5
ffffffe0002019b8:	00100793          	li	a5,1
ffffffe0002019bc:	04f71863          	bne	a4,a5,ffffffe000201a0c <sys_write+0x7c>
        for(size_t i = 0;i < count; i++){
ffffffe0002019c0:	fe043423          	sd	zero,-24(s0)
ffffffe0002019c4:	0340006f          	j	ffffffe0002019f8 <sys_write+0x68>
            printk("%c",buf[i]);
ffffffe0002019c8:	fd043703          	ld	a4,-48(s0)
ffffffe0002019cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002019d0:	00f707b3          	add	a5,a4,a5
ffffffe0002019d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002019d8:	0007879b          	sext.w	a5,a5
ffffffe0002019dc:	00078593          	mv	a1,a5
ffffffe0002019e0:	00002517          	auipc	a0,0x2
ffffffe0002019e4:	7b850513          	addi	a0,a0,1976 # ffffffe000204198 <_srodata+0x198>
ffffffe0002019e8:	51c010ef          	jal	ffffffe000202f04 <printk>
        for(size_t i = 0;i < count; i++){
ffffffe0002019ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002019f0:	00178793          	addi	a5,a5,1
ffffffe0002019f4:	fef43423          	sd	a5,-24(s0)
ffffffe0002019f8:	fe843703          	ld	a4,-24(s0)
ffffffe0002019fc:	fc843783          	ld	a5,-56(s0)
ffffffe000201a00:	fcf764e3          	bltu	a4,a5,ffffffe0002019c8 <sys_write+0x38>
        }
        return count;
ffffffe000201a04:	fc843783          	ld	a5,-56(s0)
ffffffe000201a08:	0080006f          	j	ffffffe000201a10 <sys_write+0x80>
    }
    return -1; //其他文件描述符暂不支持
ffffffe000201a0c:	fff00793          	li	a5,-1
}
ffffffe000201a10:	00078513          	mv	a0,a5
ffffffe000201a14:	03813083          	ld	ra,56(sp)
ffffffe000201a18:	03013403          	ld	s0,48(sp)
ffffffe000201a1c:	04010113          	addi	sp,sp,64
ffffffe000201a20:	00008067          	ret

ffffffe000201a24 <sys_getpid>:

// 172号系统调用sys_getpid:从current中获取当前的pid放入a0中返回，无参数

uint64_t sys_getpid(){
ffffffe000201a24:	ff010113          	addi	sp,sp,-16
ffffffe000201a28:	00813423          	sd	s0,8(sp)
ffffffe000201a2c:	01010413          	addi	s0,sp,16
    return current->pid;
ffffffe000201a30:	00007797          	auipc	a5,0x7
ffffffe000201a34:	5e078793          	addi	a5,a5,1504 # ffffffe000209010 <current>
ffffffe000201a38:	0007b783          	ld	a5,0(a5)
ffffffe000201a3c:	0187b783          	ld	a5,24(a5)
}
ffffffe000201a40:	00078513          	mv	a0,a5
ffffffe000201a44:	00813403          	ld	s0,8(sp)
ffffffe000201a48:	01010113          	addi	sp,sp,16
ffffffe000201a4c:	00008067          	ret

ffffffe000201a50 <syscall>:

void syscall(struct pt_regs *regs)
{
ffffffe000201a50:	fd010113          	addi	sp,sp,-48
ffffffe000201a54:	02113423          	sd	ra,40(sp)
ffffffe000201a58:	02813023          	sd	s0,32(sp)
ffffffe000201a5c:	03010413          	addi	s0,sp,48
ffffffe000201a60:	fca43c23          	sd	a0,-40(s0)
    uint64_t syscall_num = regs->x17; //a7中存放系统调用号
ffffffe000201a64:	fd843783          	ld	a5,-40(s0)
ffffffe000201a68:	0787b783          	ld	a5,120(a5)
ffffffe000201a6c:	fef43423          	sd	a5,-24(s0)
    switch(syscall_num){
ffffffe000201a70:	fe843703          	ld	a4,-24(s0)
ffffffe000201a74:	04000793          	li	a5,64
ffffffe000201a78:	00f70a63          	beq	a4,a5,ffffffe000201a8c <syscall+0x3c>
ffffffe000201a7c:	fe843703          	ld	a4,-24(s0)
ffffffe000201a80:	0ac00793          	li	a5,172
ffffffe000201a84:	04f70463          	beq	a4,a5,ffffffe000201acc <syscall+0x7c>
ffffffe000201a88:	0580006f          	j	ffffffe000201ae0 <syscall+0x90>
        case SYS_WRITE:
            //a0 = fd,a1 = buf,a2 = count
            regs->x10 = sys_write((unsigned int)regs->x10, (const char*)regs->x11, (size_t)regs->x12); //a0-a2中存放参数，返回值放入a0中
ffffffe000201a8c:	fd843783          	ld	a5,-40(s0)
ffffffe000201a90:	0407b783          	ld	a5,64(a5)
ffffffe000201a94:	0007871b          	sext.w	a4,a5
ffffffe000201a98:	fd843783          	ld	a5,-40(s0)
ffffffe000201a9c:	0487b783          	ld	a5,72(a5)
ffffffe000201aa0:	00078693          	mv	a3,a5
ffffffe000201aa4:	fd843783          	ld	a5,-40(s0)
ffffffe000201aa8:	0507b783          	ld	a5,80(a5)
ffffffe000201aac:	00078613          	mv	a2,a5
ffffffe000201ab0:	00068593          	mv	a1,a3
ffffffe000201ab4:	00070513          	mv	a0,a4
ffffffe000201ab8:	ed9ff0ef          	jal	ffffffe000201990 <sys_write>
ffffffe000201abc:	00050713          	mv	a4,a0
ffffffe000201ac0:	fd843783          	ld	a5,-40(s0)
ffffffe000201ac4:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000201ac8:	02c0006f          	j	ffffffe000201af4 <syscall+0xa4>
        case SYS_GETPID:
            regs->x10 = sys_getpid(); //无参数，返回值放入a0中
ffffffe000201acc:	f59ff0ef          	jal	ffffffe000201a24 <sys_getpid>
ffffffe000201ad0:	00050713          	mv	a4,a0
ffffffe000201ad4:	fd843783          	ld	a5,-40(s0)
ffffffe000201ad8:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000201adc:	0180006f          	j	ffffffe000201af4 <syscall+0xa4>
        default:
            printk("[syscall] unknown syscall number: %d\n", syscall_num);
ffffffe000201ae0:	fe843583          	ld	a1,-24(s0)
ffffffe000201ae4:	00002517          	auipc	a0,0x2
ffffffe000201ae8:	6bc50513          	addi	a0,a0,1724 # ffffffe0002041a0 <_srodata+0x1a0>
ffffffe000201aec:	418010ef          	jal	ffffffe000202f04 <printk>
            break;
ffffffe000201af0:	00000013          	nop
    } 
ffffffe000201af4:	00000013          	nop
ffffffe000201af8:	02813083          	ld	ra,40(sp)
ffffffe000201afc:	02013403          	ld	s0,32(sp)
ffffffe000201b00:	03010113          	addi	sp,sp,48
ffffffe000201b04:	00008067          	ret

ffffffe000201b08 <trap_handler>:
//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000201b08:	fc010113          	addi	sp,sp,-64
ffffffe000201b0c:	02113c23          	sd	ra,56(sp)
ffffffe000201b10:	02813823          	sd	s0,48(sp)
ffffffe000201b14:	04010413          	addi	s0,sp,64
ffffffe000201b18:	fca43c23          	sd	a0,-40(s0)
ffffffe000201b1c:	fcb43823          	sd	a1,-48(s0)
ffffffe000201b20:	fcc43423          	sd	a2,-56(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
ffffffe000201b24:	fd843783          	ld	a5,-40(s0)
ffffffe000201b28:	03f7d793          	srli	a5,a5,0x3f
ffffffe000201b2c:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
ffffffe000201b30:	fd843703          	ld	a4,-40(s0)
ffffffe000201b34:	000017b7          	lui	a5,0x1
ffffffe000201b38:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201b3c:	00f777b3          	and	a5,a4,a5
ffffffe000201b40:	fef43023          	sd	a5,-32(s0)

    if(is_interrupt){
ffffffe000201b44:	fe843783          	ld	a5,-24(s0)
ffffffe000201b48:	02078a63          	beqz	a5,ffffffe000201b7c <trap_handler+0x74>
        // 处理中断
        if (cause == 5) {
ffffffe000201b4c:	fe043703          	ld	a4,-32(s0)
ffffffe000201b50:	00500793          	li	a5,5
ffffffe000201b54:	00f71863          	bne	a4,a5,ffffffe000201b64 <trap_handler+0x5c>
            // 时钟中断
            clock_set_next_event();
ffffffe000201b58:	f94fe0ef          	jal	ffffffe0002002ec <clock_set_next_event>
            do_timer();
ffffffe000201b5c:	81dff0ef          	jal	ffffffe000201378 <do_timer>
            regs->sepc += 4;
        } else {
            printk("[trap] unknown exception: scause = %lx, sepc = %lx\n", scause, sepc);
        }
    }
ffffffe000201b60:	05c0006f          	j	ffffffe000201bbc <trap_handler+0xb4>
            printk("[trap] unhandled interrupt: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000201b64:	fd043603          	ld	a2,-48(s0)
ffffffe000201b68:	fd843583          	ld	a1,-40(s0)
ffffffe000201b6c:	00002517          	auipc	a0,0x2
ffffffe000201b70:	65c50513          	addi	a0,a0,1628 # ffffffe0002041c8 <_srodata+0x1c8>
ffffffe000201b74:	390010ef          	jal	ffffffe000202f04 <printk>
ffffffe000201b78:	0440006f          	j	ffffffe000201bbc <trap_handler+0xb4>
        if(cause == 8){
ffffffe000201b7c:	fe043703          	ld	a4,-32(s0)
ffffffe000201b80:	00800793          	li	a5,8
ffffffe000201b84:	02f71263          	bne	a4,a5,ffffffe000201ba8 <trap_handler+0xa0>
            syscall(regs);
ffffffe000201b88:	fc843503          	ld	a0,-56(s0)
ffffffe000201b8c:	ec5ff0ef          	jal	ffffffe000201a50 <syscall>
            regs->sepc += 4;
ffffffe000201b90:	fc843783          	ld	a5,-56(s0)
ffffffe000201b94:	0f87b783          	ld	a5,248(a5)
ffffffe000201b98:	00478713          	addi	a4,a5,4
ffffffe000201b9c:	fc843783          	ld	a5,-56(s0)
ffffffe000201ba0:	0ee7bc23          	sd	a4,248(a5)
ffffffe000201ba4:	0180006f          	j	ffffffe000201bbc <trap_handler+0xb4>
            printk("[trap] unknown exception: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000201ba8:	fd043603          	ld	a2,-48(s0)
ffffffe000201bac:	fd843583          	ld	a1,-40(s0)
ffffffe000201bb0:	00002517          	auipc	a0,0x2
ffffffe000201bb4:	65050513          	addi	a0,a0,1616 # ffffffe000204200 <_srodata+0x200>
ffffffe000201bb8:	34c010ef          	jal	ffffffe000202f04 <printk>
ffffffe000201bbc:	00000013          	nop
ffffffe000201bc0:	03813083          	ld	ra,56(sp)
ffffffe000201bc4:	03013403          	ld	s0,48(sp)
ffffffe000201bc8:	04010113          	addi	sp,sp,64
ffffffe000201bcc:	00008067          	ret

ffffffe000201bd0 <setup_vm>:
// static inline uint64_t pg_round_up(uint64_t addr) {
//     return (addr + PGSIZE - 1) & ~(PGSIZE - 1);
// }

/* setup_vm: 建立 early 1GiB 映射（根页表的每项对应 1GiB） */
void setup_vm() {
ffffffe000201bd0:	fb010113          	addi	sp,sp,-80
ffffffe000201bd4:	04813423          	sd	s0,72(sp)
ffffffe000201bd8:	05010413          	addi	s0,sp,80

    /* 清零根页表 */
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;
ffffffe000201bdc:	fe042623          	sw	zero,-20(s0)
ffffffe000201be0:	0280006f          	j	ffffffe000201c08 <setup_vm+0x38>
ffffffe000201be4:	00008717          	auipc	a4,0x8
ffffffe000201be8:	41c70713          	addi	a4,a4,1052 # ffffffe00020a000 <early_pgtbl>
ffffffe000201bec:	fec42783          	lw	a5,-20(s0)
ffffffe000201bf0:	00379793          	slli	a5,a5,0x3
ffffffe000201bf4:	00f707b3          	add	a5,a4,a5
ffffffe000201bf8:	0007b023          	sd	zero,0(a5)
ffffffe000201bfc:	fec42783          	lw	a5,-20(s0)
ffffffe000201c00:	0017879b          	addiw	a5,a5,1
ffffffe000201c04:	fef42623          	sw	a5,-20(s0)
ffffffe000201c08:	fec42783          	lw	a5,-20(s0)
ffffffe000201c0c:	0007871b          	sext.w	a4,a5
ffffffe000201c10:	1ff00793          	li	a5,511
ffffffe000201c14:	fce7d8e3          	bge	a5,a4,ffffffe000201be4 <setup_vm+0x14>

    /* 注意：使用 0x80000000 而不是十进制 */
    uint64_t pa_base = 0x80000000UL; /* PHY_START */
ffffffe000201c18:	00100793          	li	a5,1
ffffffe000201c1c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201c20:	fef43023          	sd	a5,-32(s0)

    /* identity mapping: VA == PA for the kernel physical region (one 1GiB slot) */
    {
        uint64_t va = PHY_START;
ffffffe000201c24:	00100793          	li	a5,1
ffffffe000201c28:	01f79793          	slli	a5,a5,0x1f
ffffffe000201c2c:	fcf43c23          	sd	a5,-40(s0)
        uint64_t idx = (va >> 30) & 0x1FF; /* 9 bits */
ffffffe000201c30:	fd843783          	ld	a5,-40(s0)
ffffffe000201c34:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201c38:	1ff7f793          	andi	a5,a5,511
ffffffe000201c3c:	fcf43823          	sd	a5,-48(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000201c40:	fe043783          	ld	a5,-32(s0)
ffffffe000201c44:	00c7d793          	srli	a5,a5,0xc
ffffffe000201c48:	fcf43423          	sd	a5,-56(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe000201c4c:	fc843783          	ld	a5,-56(s0)
ffffffe000201c50:	00a79793          	slli	a5,a5,0xa
ffffffe000201c54:	00f7e713          	ori	a4,a5,15
ffffffe000201c58:	00008697          	auipc	a3,0x8
ffffffe000201c5c:	3a868693          	addi	a3,a3,936 # ffffffe00020a000 <early_pgtbl>
ffffffe000201c60:	fd043783          	ld	a5,-48(s0)
ffffffe000201c64:	00379793          	slli	a5,a5,0x3
ffffffe000201c68:	00f687b3          	add	a5,a3,a5
ffffffe000201c6c:	00e7b023          	sd	a4,0(a5)
    }

    /* direct mapping at VM_START: VA = VM_START -> PA = PHY_START */
    {
        uint64_t va = PHY_START+PA2VA_OFFSET;
ffffffe000201c70:	fff00793          	li	a5,-1
ffffffe000201c74:	02579793          	slli	a5,a5,0x25
ffffffe000201c78:	fcf43023          	sd	a5,-64(s0)
        uint64_t idx = (va >> 30) & 0x1FF;
ffffffe000201c7c:	fc043783          	ld	a5,-64(s0)
ffffffe000201c80:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201c84:	1ff7f793          	andi	a5,a5,511
ffffffe000201c88:	faf43c23          	sd	a5,-72(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000201c8c:	fe043783          	ld	a5,-32(s0)
ffffffe000201c90:	00c7d793          	srli	a5,a5,0xc
ffffffe000201c94:	faf43823          	sd	a5,-80(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe000201c98:	fb043783          	ld	a5,-80(s0)
ffffffe000201c9c:	00a79793          	slli	a5,a5,0xa
ffffffe000201ca0:	00f7e713          	ori	a4,a5,15
ffffffe000201ca4:	00008697          	auipc	a3,0x8
ffffffe000201ca8:	35c68693          	addi	a3,a3,860 # ffffffe00020a000 <early_pgtbl>
ffffffe000201cac:	fb843783          	ld	a5,-72(s0)
ffffffe000201cb0:	00379793          	slli	a5,a5,0x3
ffffffe000201cb4:	00f687b3          	add	a5,a3,a5
ffffffe000201cb8:	00e7b023          	sd	a4,0(a5)
    }
}
ffffffe000201cbc:	00000013          	nop
ffffffe000201cc0:	04813403          	ld	s0,72(sp)
ffffffe000201cc4:	05010113          	addi	sp,sp,80
ffffffe000201cc8:	00008067          	ret

ffffffe000201ccc <create_mapping>:
 * 若遍历发现中间页表项无效（V=0），则分配一页作为下一级页表（使用 kalloc）
 * 注意：写入页表项时需要写物理 PPN（physical >> 12）
 */

/* create_mapping: 将 [va, va+sz) 映射到 [pa, pa+sz), 使用 4KiB 叶子页 */
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000201ccc:	f7010113          	addi	sp,sp,-144
ffffffe000201cd0:	08113423          	sd	ra,136(sp)
ffffffe000201cd4:	08813023          	sd	s0,128(sp)
ffffffe000201cd8:	09010413          	addi	s0,sp,144
ffffffe000201cdc:	f8a43c23          	sd	a0,-104(s0)
ffffffe000201ce0:	f8b43823          	sd	a1,-112(s0)
ffffffe000201ce4:	f8c43423          	sd	a2,-120(s0)
ffffffe000201ce8:	f8d43023          	sd	a3,-128(s0)
ffffffe000201cec:	f6e43c23          	sd	a4,-136(s0)
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
    
    uint64_t start  = PGROUNDDOWN(va);
ffffffe000201cf0:	f9043703          	ld	a4,-112(s0)
ffffffe000201cf4:	fffff7b7          	lui	a5,0xfffff
ffffffe000201cf8:	00f777b3          	and	a5,a4,a5
ffffffe000201cfc:	fef43423          	sd	a5,-24(s0)
    uint64_t last   = PGROUNDDOWN(va + sz - 1);
ffffffe000201d00:	f9043703          	ld	a4,-112(s0)
ffffffe000201d04:	f8043783          	ld	a5,-128(s0)
ffffffe000201d08:	00f707b3          	add	a5,a4,a5
ffffffe000201d0c:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <VM_END+0xffffefff>
ffffffe000201d10:	fffff7b7          	lui	a5,0xfffff
ffffffe000201d14:	00f777b3          	and	a5,a4,a5
ffffffe000201d18:	fef43023          	sd	a5,-32(s0)

    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000201d1c:	17c0006f          	j	ffffffe000201e98 <create_mapping+0x1cc>
        //为每一页建立页表项
        uint64_t vpn2 = (start >> 30) & 0x1FF;
ffffffe000201d20:	fe843783          	ld	a5,-24(s0)
ffffffe000201d24:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201d28:	1ff7f793          	andi	a5,a5,511
ffffffe000201d2c:	fcf43c23          	sd	a5,-40(s0)
        uint64_t vpn1 = (start >> 21) & 0x1FF;
ffffffe000201d30:	fe843783          	ld	a5,-24(s0)
ffffffe000201d34:	0157d793          	srli	a5,a5,0x15
ffffffe000201d38:	1ff7f793          	andi	a5,a5,511
ffffffe000201d3c:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn0 = (start >> 12) & 0x1FF;
ffffffe000201d40:	fe843783          	ld	a5,-24(s0)
ffffffe000201d44:	00c7d793          	srli	a5,a5,0xc
ffffffe000201d48:	1ff7f793          	andi	a5,a5,511
ffffffe000201d4c:	fcf43423          	sd	a5,-56(s0)

        if(!(pgtbl[vpn2] & 0x1)){
ffffffe000201d50:	fd843783          	ld	a5,-40(s0)
ffffffe000201d54:	00379793          	slli	a5,a5,0x3
ffffffe000201d58:	f9843703          	ld	a4,-104(s0)
ffffffe000201d5c:	00f707b3          	add	a5,a4,a5
ffffffe000201d60:	0007b783          	ld	a5,0(a5) # fffffffffffff000 <VM_END+0xfffff000>
ffffffe000201d64:	0017f793          	andi	a5,a5,1
ffffffe000201d68:	02079e63          	bnez	a5,ffffffe000201da4 <create_mapping+0xd8>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000201d6c:	d7dfe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201d70:	fca43023          	sd	a0,-64(s0)
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000201d74:	fc043703          	ld	a4,-64(s0)
ffffffe000201d78:	04100793          	li	a5,65
ffffffe000201d7c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201d80:	00f707b3          	add	a5,a4,a5
ffffffe000201d84:	00c7d793          	srli	a5,a5,0xc
ffffffe000201d88:	00a79713          	slli	a4,a5,0xa
ffffffe000201d8c:	fd843783          	ld	a5,-40(s0)
ffffffe000201d90:	00379793          	slli	a5,a5,0x3
ffffffe000201d94:	f9843683          	ld	a3,-104(s0)
ffffffe000201d98:	00f687b3          	add	a5,a3,a5
ffffffe000201d9c:	00176713          	ori	a4,a4,1
ffffffe000201da0:	00e7b023          	sd	a4,0(a5)
        }

        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
ffffffe000201da4:	fd843783          	ld	a5,-40(s0)
ffffffe000201da8:	00379793          	slli	a5,a5,0x3
ffffffe000201dac:	f9843703          	ld	a4,-104(s0)
ffffffe000201db0:	00f707b3          	add	a5,a4,a5
ffffffe000201db4:	0007b783          	ld	a5,0(a5)
ffffffe000201db8:	00a7d793          	srli	a5,a5,0xa
ffffffe000201dbc:	00c79713          	slli	a4,a5,0xc
ffffffe000201dc0:	fbf00793          	li	a5,-65
ffffffe000201dc4:	01f79793          	slli	a5,a5,0x1f
ffffffe000201dc8:	00f707b3          	add	a5,a4,a5
ffffffe000201dcc:	faf43c23          	sd	a5,-72(s0)
        if(!(table1[vpn1] & 0x1)){
ffffffe000201dd0:	fd043783          	ld	a5,-48(s0)
ffffffe000201dd4:	00379793          	slli	a5,a5,0x3
ffffffe000201dd8:	fb843703          	ld	a4,-72(s0)
ffffffe000201ddc:	00f707b3          	add	a5,a4,a5
ffffffe000201de0:	0007b783          	ld	a5,0(a5)
ffffffe000201de4:	0017f793          	andi	a5,a5,1
ffffffe000201de8:	02079e63          	bnez	a5,ffffffe000201e24 <create_mapping+0x158>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000201dec:	cfdfe0ef          	jal	ffffffe000200ae8 <kalloc>
ffffffe000201df0:	faa43823          	sd	a0,-80(s0)
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000201df4:	fb043703          	ld	a4,-80(s0)
ffffffe000201df8:	04100793          	li	a5,65
ffffffe000201dfc:	01f79793          	slli	a5,a5,0x1f
ffffffe000201e00:	00f707b3          	add	a5,a4,a5
ffffffe000201e04:	00c7d793          	srli	a5,a5,0xc
ffffffe000201e08:	00a79713          	slli	a4,a5,0xa
ffffffe000201e0c:	fd043783          	ld	a5,-48(s0)
ffffffe000201e10:	00379793          	slli	a5,a5,0x3
ffffffe000201e14:	fb843683          	ld	a3,-72(s0)
ffffffe000201e18:	00f687b3          	add	a5,a3,a5
ffffffe000201e1c:	00176713          	ori	a4,a4,1
ffffffe000201e20:	00e7b023          	sd	a4,0(a5)
        }
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);
ffffffe000201e24:	fd043783          	ld	a5,-48(s0)
ffffffe000201e28:	00379793          	slli	a5,a5,0x3
ffffffe000201e2c:	fb843703          	ld	a4,-72(s0)
ffffffe000201e30:	00f707b3          	add	a5,a4,a5
ffffffe000201e34:	0007b783          	ld	a5,0(a5)
ffffffe000201e38:	00a7d793          	srli	a5,a5,0xa
ffffffe000201e3c:	00c79713          	slli	a4,a5,0xc
ffffffe000201e40:	fbf00793          	li	a5,-65
ffffffe000201e44:	01f79793          	slli	a5,a5,0x1f
ffffffe000201e48:	00f707b3          	add	a5,a4,a5
ffffffe000201e4c:	faf43423          	sd	a5,-88(s0)

        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
ffffffe000201e50:	f8843783          	ld	a5,-120(s0)
ffffffe000201e54:	00c7d793          	srli	a5,a5,0xc
ffffffe000201e58:	00a79693          	slli	a3,a5,0xa
ffffffe000201e5c:	fc843783          	ld	a5,-56(s0)
ffffffe000201e60:	00379793          	slli	a5,a5,0x3
ffffffe000201e64:	fa843703          	ld	a4,-88(s0)
ffffffe000201e68:	00f707b3          	add	a5,a4,a5
ffffffe000201e6c:	f7843703          	ld	a4,-136(s0)
ffffffe000201e70:	00e6e733          	or	a4,a3,a4
ffffffe000201e74:	00e7b023          	sd	a4,0(a5)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000201e78:	fe843703          	ld	a4,-24(s0)
ffffffe000201e7c:	000017b7          	lui	a5,0x1
ffffffe000201e80:	00f707b3          	add	a5,a4,a5
ffffffe000201e84:	fef43423          	sd	a5,-24(s0)
ffffffe000201e88:	f8843703          	ld	a4,-120(s0)
ffffffe000201e8c:	000017b7          	lui	a5,0x1
ffffffe000201e90:	00f707b3          	add	a5,a4,a5
ffffffe000201e94:	f8f43423          	sd	a5,-120(s0)
ffffffe000201e98:	fe843703          	ld	a4,-24(s0)
ffffffe000201e9c:	fe043783          	ld	a5,-32(s0)
ffffffe000201ea0:	e8e7f0e3          	bgeu	a5,a4,ffffffe000201d20 <create_mapping+0x54>
    }
}
ffffffe000201ea4:	00000013          	nop
ffffffe000201ea8:	00000013          	nop
ffffffe000201eac:	08813083          	ld	ra,136(sp)
ffffffe000201eb0:	08013403          	ld	s0,128(sp)
ffffffe000201eb4:	09010113          	addi	sp,sp,144
ffffffe000201eb8:	00008067          	ret

ffffffe000201ebc <setup_vm_final>:

void setup_vm_final() {
ffffffe000201ebc:	fd010113          	addi	sp,sp,-48
ffffffe000201ec0:	02113423          	sd	ra,40(sp)
ffffffe000201ec4:	02813023          	sd	s0,32(sp)
ffffffe000201ec8:	03010413          	addi	s0,sp,48
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000201ecc:	00001637          	lui	a2,0x1
ffffffe000201ed0:	00000593          	li	a1,0
ffffffe000201ed4:	00009517          	auipc	a0,0x9
ffffffe000201ed8:	12c50513          	addi	a0,a0,300 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201edc:	148010ef          	jal	ffffffe000203024 <memset>
    // mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
ffffffe000201ee0:	ffffe597          	auipc	a1,0xffffe
ffffffe000201ee4:	12058593          	addi	a1,a1,288 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
ffffffe000201ee8:	ffffe717          	auipc	a4,0xffffe
ffffffe000201eec:	11870713          	addi	a4,a4,280 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201ef0:	04100793          	li	a5,65
ffffffe000201ef4:	01f79793          	slli	a5,a5,0x1f
ffffffe000201ef8:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000201efc:	00001717          	auipc	a4,0x1
ffffffe000201f00:	21470713          	addi	a4,a4,532 # ffffffe000203110 <_etext>
ffffffe000201f04:	ffffe797          	auipc	a5,0xffffe
ffffffe000201f08:	0fc78793          	addi	a5,a5,252 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201f0c:	40f707b3          	sub	a5,a4,a5
ffffffe000201f10:	00b00713          	li	a4,11
ffffffe000201f14:	00078693          	mv	a3,a5
ffffffe000201f18:	00009517          	auipc	a0,0x9
ffffffe000201f1c:	0e850513          	addi	a0,a0,232 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201f20:	dadff0ef          	jal	ffffffe000201ccc <create_mapping>
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
ffffffe000201f24:	00002597          	auipc	a1,0x2
ffffffe000201f28:	0dc58593          	addi	a1,a1,220 # ffffffe000204000 <_srodata>
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
ffffffe000201f2c:	00002717          	auipc	a4,0x2
ffffffe000201f30:	0d470713          	addi	a4,a4,212 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201f34:	04100793          	li	a5,65
ffffffe000201f38:	01f79793          	slli	a5,a5,0x1f
ffffffe000201f3c:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000201f40:	00002717          	auipc	a4,0x2
ffffffe000201f44:	35070713          	addi	a4,a4,848 # ffffffe000204290 <_erodata>
ffffffe000201f48:	00002797          	auipc	a5,0x2
ffffffe000201f4c:	0b878793          	addi	a5,a5,184 # ffffffe000204000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201f50:	40f707b3          	sub	a5,a4,a5
ffffffe000201f54:	00300713          	li	a4,3
ffffffe000201f58:	00078693          	mv	a3,a5
ffffffe000201f5c:	00009517          	auipc	a0,0x9
ffffffe000201f60:	0a450513          	addi	a0,a0,164 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201f64:	d69ff0ef          	jal	ffffffe000201ccc <create_mapping>
                    (uint64_t)_sdata,
                    pa_sdata,
                    PHY_END - pa_sdata,  // 正确大小
                    PTE_W | PTE_R | PTE_V);
    */
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
ffffffe000201f68:	00003717          	auipc	a4,0x3
ffffffe000201f6c:	09870713          	addi	a4,a4,152 # ffffffe000205000 <TIMECLOCK>
ffffffe000201f70:	04100793          	li	a5,65
ffffffe000201f74:	01f79793          	slli	a5,a5,0x1f
ffffffe000201f78:	00f707b3          	add	a5,a4,a5
ffffffe000201f7c:	fef43423          	sd	a5,-24(s0)
    create_mapping(swapper_pg_dir,
ffffffe000201f80:	00003597          	auipc	a1,0x3
ffffffe000201f84:	08058593          	addi	a1,a1,128 # ffffffe000205000 <TIMECLOCK>
ffffffe000201f88:	fe843603          	ld	a2,-24(s0)
                   (uint64_t)_sdata,
                   pa_sdata,
                   PHY_END - pa_sdata,
ffffffe000201f8c:	01100793          	li	a5,17
ffffffe000201f90:	01b79713          	slli	a4,a5,0x1b
ffffffe000201f94:	fe843783          	ld	a5,-24(s0)
ffffffe000201f98:	40f707b3          	sub	a5,a4,a5
    create_mapping(swapper_pg_dir,
ffffffe000201f9c:	00700713          	li	a4,7
ffffffe000201fa0:	00078693          	mv	a3,a5
ffffffe000201fa4:	00009517          	auipc	a0,0x9
ffffffe000201fa8:	05c50513          	addi	a0,a0,92 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201fac:	d21ff0ef          	jal	ffffffe000201ccc <create_mapping>
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
ffffffe000201fb0:	00009717          	auipc	a4,0x9
ffffffe000201fb4:	05070713          	addi	a4,a4,80 # ffffffe00020b000 <swapper_pg_dir>
ffffffe000201fb8:	04100793          	li	a5,65
ffffffe000201fbc:	01f79793          	slli	a5,a5,0x1f
ffffffe000201fc0:	00f707b3          	add	a5,a4,a5
ffffffe000201fc4:	00c7d793          	srli	a5,a5,0xc
ffffffe000201fc8:	fef43023          	sd	a5,-32(s0)
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
ffffffe000201fcc:	fe043703          	ld	a4,-32(s0)
ffffffe000201fd0:	fff00793          	li	a5,-1
ffffffe000201fd4:	03f79793          	slli	a5,a5,0x3f
ffffffe000201fd8:	00f767b3          	or	a5,a4,a5
ffffffe000201fdc:	fcf43c23          	sd	a5,-40(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_val));
ffffffe000201fe0:	fd843783          	ld	a5,-40(s0)
ffffffe000201fe4:	18079073          	csrw	satp,a5
    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe000201fe8:	12000073          	sfence.vma
    return;
ffffffe000201fec:	00000013          	nop
ffffffe000201ff0:	02813083          	ld	ra,40(sp)
ffffffe000201ff4:	02013403          	ld	s0,32(sp)
ffffffe000201ff8:	03010113          	addi	sp,sp,48
ffffffe000201ffc:	00008067          	ret

ffffffe000202000 <start_kernel>:
#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
ffffffe000202000:	ff010113          	addi	sp,sp,-16
ffffffe000202004:	00113423          	sd	ra,8(sp)
ffffffe000202008:	00813023          	sd	s0,0(sp)
ffffffe00020200c:	01010413          	addi	s0,sp,16
    // printk("2024");
    // printk(" ZJU Operating System\n");

    // OS boot 完成后立即调度 uapp 运行
    schedule();
ffffffe000202010:	be8ff0ef          	jal	ffffffe0002013f8 <schedule>

    test();
ffffffe000202014:	01c000ef          	jal	ffffffe000202030 <test>
    return 0;
ffffffe000202018:	00000793          	li	a5,0
ffffffe00020201c:	00078513          	mv	a0,a5
ffffffe000202020:	00813083          	ld	ra,8(sp)
ffffffe000202024:	00013403          	ld	s0,0(sp)
ffffffe000202028:	01010113          	addi	sp,sp,16
ffffffe00020202c:	00008067          	ret

ffffffe000202030 <test>:
// }




void test() {
ffffffe000202030:	fe010113          	addi	sp,sp,-32
ffffffe000202034:	00813c23          	sd	s0,24(sp)
ffffffe000202038:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
ffffffe00020203c:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
ffffffe000202040:	fec42783          	lw	a5,-20(s0)
ffffffe000202044:	0017879b          	addiw	a5,a5,1
ffffffe000202048:	fef42623          	sw	a5,-20(s0)
ffffffe00020204c:	fec42783          	lw	a5,-20(s0)
ffffffe000202050:	00078713          	mv	a4,a5
ffffffe000202054:	1dcd67b7          	lui	a5,0x1dcd6
ffffffe000202058:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <PHY_SIZE+0x15cd6500>
ffffffe00020205c:	02f767bb          	remw	a5,a4,a5
ffffffe000202060:	0007879b          	sext.w	a5,a5
ffffffe000202064:	fc079ee3          	bnez	a5,ffffffe000202040 <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
ffffffe000202068:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
ffffffe00020206c:	fd5ff06f          	j	ffffffe000202040 <test+0x10>

ffffffe000202070 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000202070:	fe010113          	addi	sp,sp,-32
ffffffe000202074:	00113c23          	sd	ra,24(sp)
ffffffe000202078:	00813823          	sd	s0,16(sp)
ffffffe00020207c:	02010413          	addi	s0,sp,32
ffffffe000202080:	00050793          	mv	a5,a0
ffffffe000202084:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000202088:	fec42783          	lw	a5,-20(s0)
ffffffe00020208c:	0ff7f793          	zext.b	a5,a5
ffffffe000202090:	00078513          	mv	a0,a5
ffffffe000202094:	eb0ff0ef          	jal	ffffffe000201744 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000202098:	fec42783          	lw	a5,-20(s0)
ffffffe00020209c:	0ff7f793          	zext.b	a5,a5
ffffffe0002020a0:	0007879b          	sext.w	a5,a5
}
ffffffe0002020a4:	00078513          	mv	a0,a5
ffffffe0002020a8:	01813083          	ld	ra,24(sp)
ffffffe0002020ac:	01013403          	ld	s0,16(sp)
ffffffe0002020b0:	02010113          	addi	sp,sp,32
ffffffe0002020b4:	00008067          	ret

ffffffe0002020b8 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe0002020b8:	fe010113          	addi	sp,sp,-32
ffffffe0002020bc:	00813c23          	sd	s0,24(sp)
ffffffe0002020c0:	02010413          	addi	s0,sp,32
ffffffe0002020c4:	00050793          	mv	a5,a0
ffffffe0002020c8:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe0002020cc:	fec42783          	lw	a5,-20(s0)
ffffffe0002020d0:	0007871b          	sext.w	a4,a5
ffffffe0002020d4:	02000793          	li	a5,32
ffffffe0002020d8:	02f70263          	beq	a4,a5,ffffffe0002020fc <isspace+0x44>
ffffffe0002020dc:	fec42783          	lw	a5,-20(s0)
ffffffe0002020e0:	0007871b          	sext.w	a4,a5
ffffffe0002020e4:	00800793          	li	a5,8
ffffffe0002020e8:	00e7de63          	bge	a5,a4,ffffffe000202104 <isspace+0x4c>
ffffffe0002020ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002020f0:	0007871b          	sext.w	a4,a5
ffffffe0002020f4:	00d00793          	li	a5,13
ffffffe0002020f8:	00e7c663          	blt	a5,a4,ffffffe000202104 <isspace+0x4c>
ffffffe0002020fc:	00100793          	li	a5,1
ffffffe000202100:	0080006f          	j	ffffffe000202108 <isspace+0x50>
ffffffe000202104:	00000793          	li	a5,0
}
ffffffe000202108:	00078513          	mv	a0,a5
ffffffe00020210c:	01813403          	ld	s0,24(sp)
ffffffe000202110:	02010113          	addi	sp,sp,32
ffffffe000202114:	00008067          	ret

ffffffe000202118 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000202118:	fb010113          	addi	sp,sp,-80
ffffffe00020211c:	04113423          	sd	ra,72(sp)
ffffffe000202120:	04813023          	sd	s0,64(sp)
ffffffe000202124:	05010413          	addi	s0,sp,80
ffffffe000202128:	fca43423          	sd	a0,-56(s0)
ffffffe00020212c:	fcb43023          	sd	a1,-64(s0)
ffffffe000202130:	00060793          	mv	a5,a2
ffffffe000202134:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000202138:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe00020213c:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000202140:	fc843783          	ld	a5,-56(s0)
ffffffe000202144:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000202148:	0100006f          	j	ffffffe000202158 <strtol+0x40>
        p++;
ffffffe00020214c:	fd843783          	ld	a5,-40(s0)
ffffffe000202150:	00178793          	addi	a5,a5,1
ffffffe000202154:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000202158:	fd843783          	ld	a5,-40(s0)
ffffffe00020215c:	0007c783          	lbu	a5,0(a5)
ffffffe000202160:	0007879b          	sext.w	a5,a5
ffffffe000202164:	00078513          	mv	a0,a5
ffffffe000202168:	f51ff0ef          	jal	ffffffe0002020b8 <isspace>
ffffffe00020216c:	00050793          	mv	a5,a0
ffffffe000202170:	fc079ee3          	bnez	a5,ffffffe00020214c <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000202174:	fd843783          	ld	a5,-40(s0)
ffffffe000202178:	0007c783          	lbu	a5,0(a5)
ffffffe00020217c:	00078713          	mv	a4,a5
ffffffe000202180:	02d00793          	li	a5,45
ffffffe000202184:	00f71e63          	bne	a4,a5,ffffffe0002021a0 <strtol+0x88>
        neg = true;
ffffffe000202188:	00100793          	li	a5,1
ffffffe00020218c:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000202190:	fd843783          	ld	a5,-40(s0)
ffffffe000202194:	00178793          	addi	a5,a5,1
ffffffe000202198:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020219c:	0240006f          	j	ffffffe0002021c0 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe0002021a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002021a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002021a8:	00078713          	mv	a4,a5
ffffffe0002021ac:	02b00793          	li	a5,43
ffffffe0002021b0:	00f71863          	bne	a4,a5,ffffffe0002021c0 <strtol+0xa8>
        p++;
ffffffe0002021b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002021b8:	00178793          	addi	a5,a5,1
ffffffe0002021bc:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe0002021c0:	fbc42783          	lw	a5,-68(s0)
ffffffe0002021c4:	0007879b          	sext.w	a5,a5
ffffffe0002021c8:	06079c63          	bnez	a5,ffffffe000202240 <strtol+0x128>
        if (*p == '0') {
ffffffe0002021cc:	fd843783          	ld	a5,-40(s0)
ffffffe0002021d0:	0007c783          	lbu	a5,0(a5)
ffffffe0002021d4:	00078713          	mv	a4,a5
ffffffe0002021d8:	03000793          	li	a5,48
ffffffe0002021dc:	04f71e63          	bne	a4,a5,ffffffe000202238 <strtol+0x120>
            p++;
ffffffe0002021e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002021e4:	00178793          	addi	a5,a5,1
ffffffe0002021e8:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe0002021ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002021f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002021f4:	00078713          	mv	a4,a5
ffffffe0002021f8:	07800793          	li	a5,120
ffffffe0002021fc:	00f70c63          	beq	a4,a5,ffffffe000202214 <strtol+0xfc>
ffffffe000202200:	fd843783          	ld	a5,-40(s0)
ffffffe000202204:	0007c783          	lbu	a5,0(a5)
ffffffe000202208:	00078713          	mv	a4,a5
ffffffe00020220c:	05800793          	li	a5,88
ffffffe000202210:	00f71e63          	bne	a4,a5,ffffffe00020222c <strtol+0x114>
                base = 16;
ffffffe000202214:	01000793          	li	a5,16
ffffffe000202218:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe00020221c:	fd843783          	ld	a5,-40(s0)
ffffffe000202220:	00178793          	addi	a5,a5,1
ffffffe000202224:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202228:	0180006f          	j	ffffffe000202240 <strtol+0x128>
            } else {
                base = 8;
ffffffe00020222c:	00800793          	li	a5,8
ffffffe000202230:	faf42e23          	sw	a5,-68(s0)
ffffffe000202234:	00c0006f          	j	ffffffe000202240 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000202238:	00a00793          	li	a5,10
ffffffe00020223c:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000202240:	fd843783          	ld	a5,-40(s0)
ffffffe000202244:	0007c783          	lbu	a5,0(a5)
ffffffe000202248:	00078713          	mv	a4,a5
ffffffe00020224c:	02f00793          	li	a5,47
ffffffe000202250:	02e7f863          	bgeu	a5,a4,ffffffe000202280 <strtol+0x168>
ffffffe000202254:	fd843783          	ld	a5,-40(s0)
ffffffe000202258:	0007c783          	lbu	a5,0(a5)
ffffffe00020225c:	00078713          	mv	a4,a5
ffffffe000202260:	03900793          	li	a5,57
ffffffe000202264:	00e7ee63          	bltu	a5,a4,ffffffe000202280 <strtol+0x168>
            digit = *p - '0';
ffffffe000202268:	fd843783          	ld	a5,-40(s0)
ffffffe00020226c:	0007c783          	lbu	a5,0(a5)
ffffffe000202270:	0007879b          	sext.w	a5,a5
ffffffe000202274:	fd07879b          	addiw	a5,a5,-48
ffffffe000202278:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020227c:	0800006f          	j	ffffffe0002022fc <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000202280:	fd843783          	ld	a5,-40(s0)
ffffffe000202284:	0007c783          	lbu	a5,0(a5)
ffffffe000202288:	00078713          	mv	a4,a5
ffffffe00020228c:	06000793          	li	a5,96
ffffffe000202290:	02e7f863          	bgeu	a5,a4,ffffffe0002022c0 <strtol+0x1a8>
ffffffe000202294:	fd843783          	ld	a5,-40(s0)
ffffffe000202298:	0007c783          	lbu	a5,0(a5)
ffffffe00020229c:	00078713          	mv	a4,a5
ffffffe0002022a0:	07a00793          	li	a5,122
ffffffe0002022a4:	00e7ee63          	bltu	a5,a4,ffffffe0002022c0 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe0002022a8:	fd843783          	ld	a5,-40(s0)
ffffffe0002022ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002022b0:	0007879b          	sext.w	a5,a5
ffffffe0002022b4:	fa97879b          	addiw	a5,a5,-87
ffffffe0002022b8:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002022bc:	0400006f          	j	ffffffe0002022fc <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe0002022c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002022c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002022c8:	00078713          	mv	a4,a5
ffffffe0002022cc:	04000793          	li	a5,64
ffffffe0002022d0:	06e7f863          	bgeu	a5,a4,ffffffe000202340 <strtol+0x228>
ffffffe0002022d4:	fd843783          	ld	a5,-40(s0)
ffffffe0002022d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002022dc:	00078713          	mv	a4,a5
ffffffe0002022e0:	05a00793          	li	a5,90
ffffffe0002022e4:	04e7ee63          	bltu	a5,a4,ffffffe000202340 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe0002022e8:	fd843783          	ld	a5,-40(s0)
ffffffe0002022ec:	0007c783          	lbu	a5,0(a5)
ffffffe0002022f0:	0007879b          	sext.w	a5,a5
ffffffe0002022f4:	fc97879b          	addiw	a5,a5,-55
ffffffe0002022f8:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe0002022fc:	fd442783          	lw	a5,-44(s0)
ffffffe000202300:	00078713          	mv	a4,a5
ffffffe000202304:	fbc42783          	lw	a5,-68(s0)
ffffffe000202308:	0007071b          	sext.w	a4,a4
ffffffe00020230c:	0007879b          	sext.w	a5,a5
ffffffe000202310:	02f75663          	bge	a4,a5,ffffffe00020233c <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000202314:	fbc42703          	lw	a4,-68(s0)
ffffffe000202318:	fe843783          	ld	a5,-24(s0)
ffffffe00020231c:	02f70733          	mul	a4,a4,a5
ffffffe000202320:	fd442783          	lw	a5,-44(s0)
ffffffe000202324:	00f707b3          	add	a5,a4,a5
ffffffe000202328:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe00020232c:	fd843783          	ld	a5,-40(s0)
ffffffe000202330:	00178793          	addi	a5,a5,1
ffffffe000202334:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000202338:	f09ff06f          	j	ffffffe000202240 <strtol+0x128>
            break;
ffffffe00020233c:	00000013          	nop
    }

    if (endptr) {
ffffffe000202340:	fc043783          	ld	a5,-64(s0)
ffffffe000202344:	00078863          	beqz	a5,ffffffe000202354 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000202348:	fc043783          	ld	a5,-64(s0)
ffffffe00020234c:	fd843703          	ld	a4,-40(s0)
ffffffe000202350:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000202354:	fe744783          	lbu	a5,-25(s0)
ffffffe000202358:	0ff7f793          	zext.b	a5,a5
ffffffe00020235c:	00078863          	beqz	a5,ffffffe00020236c <strtol+0x254>
ffffffe000202360:	fe843783          	ld	a5,-24(s0)
ffffffe000202364:	40f007b3          	neg	a5,a5
ffffffe000202368:	0080006f          	j	ffffffe000202370 <strtol+0x258>
ffffffe00020236c:	fe843783          	ld	a5,-24(s0)
}
ffffffe000202370:	00078513          	mv	a0,a5
ffffffe000202374:	04813083          	ld	ra,72(sp)
ffffffe000202378:	04013403          	ld	s0,64(sp)
ffffffe00020237c:	05010113          	addi	sp,sp,80
ffffffe000202380:	00008067          	ret

ffffffe000202384 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000202384:	fd010113          	addi	sp,sp,-48
ffffffe000202388:	02113423          	sd	ra,40(sp)
ffffffe00020238c:	02813023          	sd	s0,32(sp)
ffffffe000202390:	03010413          	addi	s0,sp,48
ffffffe000202394:	fca43c23          	sd	a0,-40(s0)
ffffffe000202398:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe00020239c:	fd043783          	ld	a5,-48(s0)
ffffffe0002023a0:	00079863          	bnez	a5,ffffffe0002023b0 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe0002023a4:	00002797          	auipc	a5,0x2
ffffffe0002023a8:	e9478793          	addi	a5,a5,-364 # ffffffe000204238 <_srodata+0x238>
ffffffe0002023ac:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe0002023b0:	fd043783          	ld	a5,-48(s0)
ffffffe0002023b4:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe0002023b8:	0240006f          	j	ffffffe0002023dc <puts_wo_nl+0x58>
        putch(*p++);
ffffffe0002023bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002023c0:	00178713          	addi	a4,a5,1
ffffffe0002023c4:	fee43423          	sd	a4,-24(s0)
ffffffe0002023c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002023cc:	0007871b          	sext.w	a4,a5
ffffffe0002023d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002023d4:	00070513          	mv	a0,a4
ffffffe0002023d8:	000780e7          	jalr	a5
    while (*p) {
ffffffe0002023dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002023e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002023e4:	fc079ce3          	bnez	a5,ffffffe0002023bc <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe0002023e8:	fe843703          	ld	a4,-24(s0)
ffffffe0002023ec:	fd043783          	ld	a5,-48(s0)
ffffffe0002023f0:	40f707b3          	sub	a5,a4,a5
ffffffe0002023f4:	0007879b          	sext.w	a5,a5
}
ffffffe0002023f8:	00078513          	mv	a0,a5
ffffffe0002023fc:	02813083          	ld	ra,40(sp)
ffffffe000202400:	02013403          	ld	s0,32(sp)
ffffffe000202404:	03010113          	addi	sp,sp,48
ffffffe000202408:	00008067          	ret

ffffffe00020240c <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe00020240c:	f9010113          	addi	sp,sp,-112
ffffffe000202410:	06113423          	sd	ra,104(sp)
ffffffe000202414:	06813023          	sd	s0,96(sp)
ffffffe000202418:	07010413          	addi	s0,sp,112
ffffffe00020241c:	faa43423          	sd	a0,-88(s0)
ffffffe000202420:	fab43023          	sd	a1,-96(s0)
ffffffe000202424:	00060793          	mv	a5,a2
ffffffe000202428:	f8d43823          	sd	a3,-112(s0)
ffffffe00020242c:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000202430:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202434:	0ff7f793          	zext.b	a5,a5
ffffffe000202438:	02078663          	beqz	a5,ffffffe000202464 <print_dec_int+0x58>
ffffffe00020243c:	fa043703          	ld	a4,-96(s0)
ffffffe000202440:	fff00793          	li	a5,-1
ffffffe000202444:	03f79793          	slli	a5,a5,0x3f
ffffffe000202448:	00f71e63          	bne	a4,a5,ffffffe000202464 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe00020244c:	00002597          	auipc	a1,0x2
ffffffe000202450:	df458593          	addi	a1,a1,-524 # ffffffe000204240 <_srodata+0x240>
ffffffe000202454:	fa843503          	ld	a0,-88(s0)
ffffffe000202458:	f2dff0ef          	jal	ffffffe000202384 <puts_wo_nl>
ffffffe00020245c:	00050793          	mv	a5,a0
ffffffe000202460:	2a00006f          	j	ffffffe000202700 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000202464:	f9043783          	ld	a5,-112(s0)
ffffffe000202468:	00c7a783          	lw	a5,12(a5)
ffffffe00020246c:	00079a63          	bnez	a5,ffffffe000202480 <print_dec_int+0x74>
ffffffe000202470:	fa043783          	ld	a5,-96(s0)
ffffffe000202474:	00079663          	bnez	a5,ffffffe000202480 <print_dec_int+0x74>
        return 0;
ffffffe000202478:	00000793          	li	a5,0
ffffffe00020247c:	2840006f          	j	ffffffe000202700 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000202480:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000202484:	f9f44783          	lbu	a5,-97(s0)
ffffffe000202488:	0ff7f793          	zext.b	a5,a5
ffffffe00020248c:	02078063          	beqz	a5,ffffffe0002024ac <print_dec_int+0xa0>
ffffffe000202490:	fa043783          	ld	a5,-96(s0)
ffffffe000202494:	0007dc63          	bgez	a5,ffffffe0002024ac <print_dec_int+0xa0>
        neg = true;
ffffffe000202498:	00100793          	li	a5,1
ffffffe00020249c:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe0002024a0:	fa043783          	ld	a5,-96(s0)
ffffffe0002024a4:	40f007b3          	neg	a5,a5
ffffffe0002024a8:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe0002024ac:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe0002024b0:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002024b4:	0ff7f793          	zext.b	a5,a5
ffffffe0002024b8:	02078863          	beqz	a5,ffffffe0002024e8 <print_dec_int+0xdc>
ffffffe0002024bc:	fef44783          	lbu	a5,-17(s0)
ffffffe0002024c0:	0ff7f793          	zext.b	a5,a5
ffffffe0002024c4:	00079e63          	bnez	a5,ffffffe0002024e0 <print_dec_int+0xd4>
ffffffe0002024c8:	f9043783          	ld	a5,-112(s0)
ffffffe0002024cc:	0057c783          	lbu	a5,5(a5)
ffffffe0002024d0:	00079863          	bnez	a5,ffffffe0002024e0 <print_dec_int+0xd4>
ffffffe0002024d4:	f9043783          	ld	a5,-112(s0)
ffffffe0002024d8:	0047c783          	lbu	a5,4(a5)
ffffffe0002024dc:	00078663          	beqz	a5,ffffffe0002024e8 <print_dec_int+0xdc>
ffffffe0002024e0:	00100793          	li	a5,1
ffffffe0002024e4:	0080006f          	j	ffffffe0002024ec <print_dec_int+0xe0>
ffffffe0002024e8:	00000793          	li	a5,0
ffffffe0002024ec:	fcf40ba3          	sb	a5,-41(s0)
ffffffe0002024f0:	fd744783          	lbu	a5,-41(s0)
ffffffe0002024f4:	0017f793          	andi	a5,a5,1
ffffffe0002024f8:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe0002024fc:	fa043703          	ld	a4,-96(s0)
ffffffe000202500:	00a00793          	li	a5,10
ffffffe000202504:	02f777b3          	remu	a5,a4,a5
ffffffe000202508:	0ff7f713          	zext.b	a4,a5
ffffffe00020250c:	fe842783          	lw	a5,-24(s0)
ffffffe000202510:	0017869b          	addiw	a3,a5,1
ffffffe000202514:	fed42423          	sw	a3,-24(s0)
ffffffe000202518:	0307071b          	addiw	a4,a4,48
ffffffe00020251c:	0ff77713          	zext.b	a4,a4
ffffffe000202520:	ff078793          	addi	a5,a5,-16
ffffffe000202524:	008787b3          	add	a5,a5,s0
ffffffe000202528:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe00020252c:	fa043703          	ld	a4,-96(s0)
ffffffe000202530:	00a00793          	li	a5,10
ffffffe000202534:	02f757b3          	divu	a5,a4,a5
ffffffe000202538:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe00020253c:	fa043783          	ld	a5,-96(s0)
ffffffe000202540:	fa079ee3          	bnez	a5,ffffffe0002024fc <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000202544:	f9043783          	ld	a5,-112(s0)
ffffffe000202548:	00c7a783          	lw	a5,12(a5)
ffffffe00020254c:	00078713          	mv	a4,a5
ffffffe000202550:	fff00793          	li	a5,-1
ffffffe000202554:	02f71063          	bne	a4,a5,ffffffe000202574 <print_dec_int+0x168>
ffffffe000202558:	f9043783          	ld	a5,-112(s0)
ffffffe00020255c:	0037c783          	lbu	a5,3(a5)
ffffffe000202560:	00078a63          	beqz	a5,ffffffe000202574 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000202564:	f9043783          	ld	a5,-112(s0)
ffffffe000202568:	0087a703          	lw	a4,8(a5)
ffffffe00020256c:	f9043783          	ld	a5,-112(s0)
ffffffe000202570:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000202574:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000202578:	f9043783          	ld	a5,-112(s0)
ffffffe00020257c:	0087a703          	lw	a4,8(a5)
ffffffe000202580:	fe842783          	lw	a5,-24(s0)
ffffffe000202584:	fcf42823          	sw	a5,-48(s0)
ffffffe000202588:	f9043783          	ld	a5,-112(s0)
ffffffe00020258c:	00c7a783          	lw	a5,12(a5)
ffffffe000202590:	fcf42623          	sw	a5,-52(s0)
ffffffe000202594:	fd042783          	lw	a5,-48(s0)
ffffffe000202598:	00078593          	mv	a1,a5
ffffffe00020259c:	fcc42783          	lw	a5,-52(s0)
ffffffe0002025a0:	00078613          	mv	a2,a5
ffffffe0002025a4:	0006069b          	sext.w	a3,a2
ffffffe0002025a8:	0005879b          	sext.w	a5,a1
ffffffe0002025ac:	00f6d463          	bge	a3,a5,ffffffe0002025b4 <print_dec_int+0x1a8>
ffffffe0002025b0:	00058613          	mv	a2,a1
ffffffe0002025b4:	0006079b          	sext.w	a5,a2
ffffffe0002025b8:	40f707bb          	subw	a5,a4,a5
ffffffe0002025bc:	0007871b          	sext.w	a4,a5
ffffffe0002025c0:	fd744783          	lbu	a5,-41(s0)
ffffffe0002025c4:	0007879b          	sext.w	a5,a5
ffffffe0002025c8:	40f707bb          	subw	a5,a4,a5
ffffffe0002025cc:	fef42023          	sw	a5,-32(s0)
ffffffe0002025d0:	0280006f          	j	ffffffe0002025f8 <print_dec_int+0x1ec>
        putch(' ');
ffffffe0002025d4:	fa843783          	ld	a5,-88(s0)
ffffffe0002025d8:	02000513          	li	a0,32
ffffffe0002025dc:	000780e7          	jalr	a5
        ++written;
ffffffe0002025e0:	fe442783          	lw	a5,-28(s0)
ffffffe0002025e4:	0017879b          	addiw	a5,a5,1
ffffffe0002025e8:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002025ec:	fe042783          	lw	a5,-32(s0)
ffffffe0002025f0:	fff7879b          	addiw	a5,a5,-1
ffffffe0002025f4:	fef42023          	sw	a5,-32(s0)
ffffffe0002025f8:	fe042783          	lw	a5,-32(s0)
ffffffe0002025fc:	0007879b          	sext.w	a5,a5
ffffffe000202600:	fcf04ae3          	bgtz	a5,ffffffe0002025d4 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000202604:	fd744783          	lbu	a5,-41(s0)
ffffffe000202608:	0ff7f793          	zext.b	a5,a5
ffffffe00020260c:	04078463          	beqz	a5,ffffffe000202654 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000202610:	fef44783          	lbu	a5,-17(s0)
ffffffe000202614:	0ff7f793          	zext.b	a5,a5
ffffffe000202618:	00078663          	beqz	a5,ffffffe000202624 <print_dec_int+0x218>
ffffffe00020261c:	02d00793          	li	a5,45
ffffffe000202620:	01c0006f          	j	ffffffe00020263c <print_dec_int+0x230>
ffffffe000202624:	f9043783          	ld	a5,-112(s0)
ffffffe000202628:	0057c783          	lbu	a5,5(a5)
ffffffe00020262c:	00078663          	beqz	a5,ffffffe000202638 <print_dec_int+0x22c>
ffffffe000202630:	02b00793          	li	a5,43
ffffffe000202634:	0080006f          	j	ffffffe00020263c <print_dec_int+0x230>
ffffffe000202638:	02000793          	li	a5,32
ffffffe00020263c:	fa843703          	ld	a4,-88(s0)
ffffffe000202640:	00078513          	mv	a0,a5
ffffffe000202644:	000700e7          	jalr	a4
        ++written;
ffffffe000202648:	fe442783          	lw	a5,-28(s0)
ffffffe00020264c:	0017879b          	addiw	a5,a5,1
ffffffe000202650:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202654:	fe842783          	lw	a5,-24(s0)
ffffffe000202658:	fcf42e23          	sw	a5,-36(s0)
ffffffe00020265c:	0280006f          	j	ffffffe000202684 <print_dec_int+0x278>
        putch('0');
ffffffe000202660:	fa843783          	ld	a5,-88(s0)
ffffffe000202664:	03000513          	li	a0,48
ffffffe000202668:	000780e7          	jalr	a5
        ++written;
ffffffe00020266c:	fe442783          	lw	a5,-28(s0)
ffffffe000202670:	0017879b          	addiw	a5,a5,1
ffffffe000202674:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000202678:	fdc42783          	lw	a5,-36(s0)
ffffffe00020267c:	0017879b          	addiw	a5,a5,1
ffffffe000202680:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202684:	f9043783          	ld	a5,-112(s0)
ffffffe000202688:	00c7a703          	lw	a4,12(a5)
ffffffe00020268c:	fd744783          	lbu	a5,-41(s0)
ffffffe000202690:	0007879b          	sext.w	a5,a5
ffffffe000202694:	40f707bb          	subw	a5,a4,a5
ffffffe000202698:	0007871b          	sext.w	a4,a5
ffffffe00020269c:	fdc42783          	lw	a5,-36(s0)
ffffffe0002026a0:	0007879b          	sext.w	a5,a5
ffffffe0002026a4:	fae7cee3          	blt	a5,a4,ffffffe000202660 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002026a8:	fe842783          	lw	a5,-24(s0)
ffffffe0002026ac:	fff7879b          	addiw	a5,a5,-1
ffffffe0002026b0:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002026b4:	03c0006f          	j	ffffffe0002026f0 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe0002026b8:	fd842783          	lw	a5,-40(s0)
ffffffe0002026bc:	ff078793          	addi	a5,a5,-16
ffffffe0002026c0:	008787b3          	add	a5,a5,s0
ffffffe0002026c4:	fc87c783          	lbu	a5,-56(a5)
ffffffe0002026c8:	0007871b          	sext.w	a4,a5
ffffffe0002026cc:	fa843783          	ld	a5,-88(s0)
ffffffe0002026d0:	00070513          	mv	a0,a4
ffffffe0002026d4:	000780e7          	jalr	a5
        ++written;
ffffffe0002026d8:	fe442783          	lw	a5,-28(s0)
ffffffe0002026dc:	0017879b          	addiw	a5,a5,1
ffffffe0002026e0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002026e4:	fd842783          	lw	a5,-40(s0)
ffffffe0002026e8:	fff7879b          	addiw	a5,a5,-1
ffffffe0002026ec:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002026f0:	fd842783          	lw	a5,-40(s0)
ffffffe0002026f4:	0007879b          	sext.w	a5,a5
ffffffe0002026f8:	fc07d0e3          	bgez	a5,ffffffe0002026b8 <print_dec_int+0x2ac>
    }

    return written;
ffffffe0002026fc:	fe442783          	lw	a5,-28(s0)
}
ffffffe000202700:	00078513          	mv	a0,a5
ffffffe000202704:	06813083          	ld	ra,104(sp)
ffffffe000202708:	06013403          	ld	s0,96(sp)
ffffffe00020270c:	07010113          	addi	sp,sp,112
ffffffe000202710:	00008067          	ret

ffffffe000202714 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000202714:	f4010113          	addi	sp,sp,-192
ffffffe000202718:	0a113c23          	sd	ra,184(sp)
ffffffe00020271c:	0a813823          	sd	s0,176(sp)
ffffffe000202720:	0c010413          	addi	s0,sp,192
ffffffe000202724:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202728:	f4b43823          	sd	a1,-176(s0)
ffffffe00020272c:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000202730:	f8043023          	sd	zero,-128(s0)
ffffffe000202734:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000202738:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe00020273c:	7a40006f          	j	ffffffe000202ee0 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000202740:	f8044783          	lbu	a5,-128(s0)
ffffffe000202744:	72078e63          	beqz	a5,ffffffe000202e80 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe000202748:	f5043783          	ld	a5,-176(s0)
ffffffe00020274c:	0007c783          	lbu	a5,0(a5)
ffffffe000202750:	00078713          	mv	a4,a5
ffffffe000202754:	02300793          	li	a5,35
ffffffe000202758:	00f71863          	bne	a4,a5,ffffffe000202768 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe00020275c:	00100793          	li	a5,1
ffffffe000202760:	f8f40123          	sb	a5,-126(s0)
ffffffe000202764:	7700006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe000202768:	f5043783          	ld	a5,-176(s0)
ffffffe00020276c:	0007c783          	lbu	a5,0(a5)
ffffffe000202770:	00078713          	mv	a4,a5
ffffffe000202774:	03000793          	li	a5,48
ffffffe000202778:	00f71863          	bne	a4,a5,ffffffe000202788 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe00020277c:	00100793          	li	a5,1
ffffffe000202780:	f8f401a3          	sb	a5,-125(s0)
ffffffe000202784:	7500006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe000202788:	f5043783          	ld	a5,-176(s0)
ffffffe00020278c:	0007c783          	lbu	a5,0(a5)
ffffffe000202790:	00078713          	mv	a4,a5
ffffffe000202794:	06c00793          	li	a5,108
ffffffe000202798:	04f70063          	beq	a4,a5,ffffffe0002027d8 <vprintfmt+0xc4>
ffffffe00020279c:	f5043783          	ld	a5,-176(s0)
ffffffe0002027a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002027a4:	00078713          	mv	a4,a5
ffffffe0002027a8:	07a00793          	li	a5,122
ffffffe0002027ac:	02f70663          	beq	a4,a5,ffffffe0002027d8 <vprintfmt+0xc4>
ffffffe0002027b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002027b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002027b8:	00078713          	mv	a4,a5
ffffffe0002027bc:	07400793          	li	a5,116
ffffffe0002027c0:	00f70c63          	beq	a4,a5,ffffffe0002027d8 <vprintfmt+0xc4>
ffffffe0002027c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002027c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002027cc:	00078713          	mv	a4,a5
ffffffe0002027d0:	06a00793          	li	a5,106
ffffffe0002027d4:	00f71863          	bne	a4,a5,ffffffe0002027e4 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe0002027d8:	00100793          	li	a5,1
ffffffe0002027dc:	f8f400a3          	sb	a5,-127(s0)
ffffffe0002027e0:	6f40006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe0002027e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002027e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002027ec:	00078713          	mv	a4,a5
ffffffe0002027f0:	02b00793          	li	a5,43
ffffffe0002027f4:	00f71863          	bne	a4,a5,ffffffe000202804 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe0002027f8:	00100793          	li	a5,1
ffffffe0002027fc:	f8f402a3          	sb	a5,-123(s0)
ffffffe000202800:	6d40006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000202804:	f5043783          	ld	a5,-176(s0)
ffffffe000202808:	0007c783          	lbu	a5,0(a5)
ffffffe00020280c:	00078713          	mv	a4,a5
ffffffe000202810:	02000793          	li	a5,32
ffffffe000202814:	00f71863          	bne	a4,a5,ffffffe000202824 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000202818:	00100793          	li	a5,1
ffffffe00020281c:	f8f40223          	sb	a5,-124(s0)
ffffffe000202820:	6b40006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000202824:	f5043783          	ld	a5,-176(s0)
ffffffe000202828:	0007c783          	lbu	a5,0(a5)
ffffffe00020282c:	00078713          	mv	a4,a5
ffffffe000202830:	02a00793          	li	a5,42
ffffffe000202834:	00f71e63          	bne	a4,a5,ffffffe000202850 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000202838:	f4843783          	ld	a5,-184(s0)
ffffffe00020283c:	00878713          	addi	a4,a5,8
ffffffe000202840:	f4e43423          	sd	a4,-184(s0)
ffffffe000202844:	0007a783          	lw	a5,0(a5)
ffffffe000202848:	f8f42423          	sw	a5,-120(s0)
ffffffe00020284c:	6880006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000202850:	f5043783          	ld	a5,-176(s0)
ffffffe000202854:	0007c783          	lbu	a5,0(a5)
ffffffe000202858:	00078713          	mv	a4,a5
ffffffe00020285c:	03000793          	li	a5,48
ffffffe000202860:	04e7f663          	bgeu	a5,a4,ffffffe0002028ac <vprintfmt+0x198>
ffffffe000202864:	f5043783          	ld	a5,-176(s0)
ffffffe000202868:	0007c783          	lbu	a5,0(a5)
ffffffe00020286c:	00078713          	mv	a4,a5
ffffffe000202870:	03900793          	li	a5,57
ffffffe000202874:	02e7ec63          	bltu	a5,a4,ffffffe0002028ac <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000202878:	f5043783          	ld	a5,-176(s0)
ffffffe00020287c:	f5040713          	addi	a4,s0,-176
ffffffe000202880:	00a00613          	li	a2,10
ffffffe000202884:	00070593          	mv	a1,a4
ffffffe000202888:	00078513          	mv	a0,a5
ffffffe00020288c:	88dff0ef          	jal	ffffffe000202118 <strtol>
ffffffe000202890:	00050793          	mv	a5,a0
ffffffe000202894:	0007879b          	sext.w	a5,a5
ffffffe000202898:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe00020289c:	f5043783          	ld	a5,-176(s0)
ffffffe0002028a0:	fff78793          	addi	a5,a5,-1
ffffffe0002028a4:	f4f43823          	sd	a5,-176(s0)
ffffffe0002028a8:	62c0006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe0002028ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002028b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002028b4:	00078713          	mv	a4,a5
ffffffe0002028b8:	02e00793          	li	a5,46
ffffffe0002028bc:	06f71863          	bne	a4,a5,ffffffe00020292c <vprintfmt+0x218>
                fmt++;
ffffffe0002028c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002028c4:	00178793          	addi	a5,a5,1
ffffffe0002028c8:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe0002028cc:	f5043783          	ld	a5,-176(s0)
ffffffe0002028d0:	0007c783          	lbu	a5,0(a5)
ffffffe0002028d4:	00078713          	mv	a4,a5
ffffffe0002028d8:	02a00793          	li	a5,42
ffffffe0002028dc:	00f71e63          	bne	a4,a5,ffffffe0002028f8 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe0002028e0:	f4843783          	ld	a5,-184(s0)
ffffffe0002028e4:	00878713          	addi	a4,a5,8
ffffffe0002028e8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002028ec:	0007a783          	lw	a5,0(a5)
ffffffe0002028f0:	f8f42623          	sw	a5,-116(s0)
ffffffe0002028f4:	5e00006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe0002028f8:	f5043783          	ld	a5,-176(s0)
ffffffe0002028fc:	f5040713          	addi	a4,s0,-176
ffffffe000202900:	00a00613          	li	a2,10
ffffffe000202904:	00070593          	mv	a1,a4
ffffffe000202908:	00078513          	mv	a0,a5
ffffffe00020290c:	80dff0ef          	jal	ffffffe000202118 <strtol>
ffffffe000202910:	00050793          	mv	a5,a0
ffffffe000202914:	0007879b          	sext.w	a5,a5
ffffffe000202918:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe00020291c:	f5043783          	ld	a5,-176(s0)
ffffffe000202920:	fff78793          	addi	a5,a5,-1
ffffffe000202924:	f4f43823          	sd	a5,-176(s0)
ffffffe000202928:	5ac0006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe00020292c:	f5043783          	ld	a5,-176(s0)
ffffffe000202930:	0007c783          	lbu	a5,0(a5)
ffffffe000202934:	00078713          	mv	a4,a5
ffffffe000202938:	07800793          	li	a5,120
ffffffe00020293c:	02f70663          	beq	a4,a5,ffffffe000202968 <vprintfmt+0x254>
ffffffe000202940:	f5043783          	ld	a5,-176(s0)
ffffffe000202944:	0007c783          	lbu	a5,0(a5)
ffffffe000202948:	00078713          	mv	a4,a5
ffffffe00020294c:	05800793          	li	a5,88
ffffffe000202950:	00f70c63          	beq	a4,a5,ffffffe000202968 <vprintfmt+0x254>
ffffffe000202954:	f5043783          	ld	a5,-176(s0)
ffffffe000202958:	0007c783          	lbu	a5,0(a5)
ffffffe00020295c:	00078713          	mv	a4,a5
ffffffe000202960:	07000793          	li	a5,112
ffffffe000202964:	30f71263          	bne	a4,a5,ffffffe000202c68 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000202968:	f5043783          	ld	a5,-176(s0)
ffffffe00020296c:	0007c783          	lbu	a5,0(a5)
ffffffe000202970:	00078713          	mv	a4,a5
ffffffe000202974:	07000793          	li	a5,112
ffffffe000202978:	00f70663          	beq	a4,a5,ffffffe000202984 <vprintfmt+0x270>
ffffffe00020297c:	f8144783          	lbu	a5,-127(s0)
ffffffe000202980:	00078663          	beqz	a5,ffffffe00020298c <vprintfmt+0x278>
ffffffe000202984:	00100793          	li	a5,1
ffffffe000202988:	0080006f          	j	ffffffe000202990 <vprintfmt+0x27c>
ffffffe00020298c:	00000793          	li	a5,0
ffffffe000202990:	faf403a3          	sb	a5,-89(s0)
ffffffe000202994:	fa744783          	lbu	a5,-89(s0)
ffffffe000202998:	0017f793          	andi	a5,a5,1
ffffffe00020299c:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002029a0:	fa744783          	lbu	a5,-89(s0)
ffffffe0002029a4:	0ff7f793          	zext.b	a5,a5
ffffffe0002029a8:	00078c63          	beqz	a5,ffffffe0002029c0 <vprintfmt+0x2ac>
ffffffe0002029ac:	f4843783          	ld	a5,-184(s0)
ffffffe0002029b0:	00878713          	addi	a4,a5,8
ffffffe0002029b4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002029b8:	0007b783          	ld	a5,0(a5)
ffffffe0002029bc:	01c0006f          	j	ffffffe0002029d8 <vprintfmt+0x2c4>
ffffffe0002029c0:	f4843783          	ld	a5,-184(s0)
ffffffe0002029c4:	00878713          	addi	a4,a5,8
ffffffe0002029c8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002029cc:	0007a783          	lw	a5,0(a5)
ffffffe0002029d0:	02079793          	slli	a5,a5,0x20
ffffffe0002029d4:	0207d793          	srli	a5,a5,0x20
ffffffe0002029d8:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe0002029dc:	f8c42783          	lw	a5,-116(s0)
ffffffe0002029e0:	02079463          	bnez	a5,ffffffe000202a08 <vprintfmt+0x2f4>
ffffffe0002029e4:	fe043783          	ld	a5,-32(s0)
ffffffe0002029e8:	02079063          	bnez	a5,ffffffe000202a08 <vprintfmt+0x2f4>
ffffffe0002029ec:	f5043783          	ld	a5,-176(s0)
ffffffe0002029f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002029f4:	00078713          	mv	a4,a5
ffffffe0002029f8:	07000793          	li	a5,112
ffffffe0002029fc:	00f70663          	beq	a4,a5,ffffffe000202a08 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000202a00:	f8040023          	sb	zero,-128(s0)
ffffffe000202a04:	4d00006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000202a08:	f5043783          	ld	a5,-176(s0)
ffffffe000202a0c:	0007c783          	lbu	a5,0(a5)
ffffffe000202a10:	00078713          	mv	a4,a5
ffffffe000202a14:	07000793          	li	a5,112
ffffffe000202a18:	00f70a63          	beq	a4,a5,ffffffe000202a2c <vprintfmt+0x318>
ffffffe000202a1c:	f8244783          	lbu	a5,-126(s0)
ffffffe000202a20:	00078a63          	beqz	a5,ffffffe000202a34 <vprintfmt+0x320>
ffffffe000202a24:	fe043783          	ld	a5,-32(s0)
ffffffe000202a28:	00078663          	beqz	a5,ffffffe000202a34 <vprintfmt+0x320>
ffffffe000202a2c:	00100793          	li	a5,1
ffffffe000202a30:	0080006f          	j	ffffffe000202a38 <vprintfmt+0x324>
ffffffe000202a34:	00000793          	li	a5,0
ffffffe000202a38:	faf40323          	sb	a5,-90(s0)
ffffffe000202a3c:	fa644783          	lbu	a5,-90(s0)
ffffffe000202a40:	0017f793          	andi	a5,a5,1
ffffffe000202a44:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000202a48:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000202a4c:	f5043783          	ld	a5,-176(s0)
ffffffe000202a50:	0007c783          	lbu	a5,0(a5)
ffffffe000202a54:	00078713          	mv	a4,a5
ffffffe000202a58:	05800793          	li	a5,88
ffffffe000202a5c:	00f71863          	bne	a4,a5,ffffffe000202a6c <vprintfmt+0x358>
ffffffe000202a60:	00001797          	auipc	a5,0x1
ffffffe000202a64:	7f878793          	addi	a5,a5,2040 # ffffffe000204258 <upperxdigits.1>
ffffffe000202a68:	00c0006f          	j	ffffffe000202a74 <vprintfmt+0x360>
ffffffe000202a6c:	00002797          	auipc	a5,0x2
ffffffe000202a70:	80478793          	addi	a5,a5,-2044 # ffffffe000204270 <lowerxdigits.0>
ffffffe000202a74:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000202a78:	fe043783          	ld	a5,-32(s0)
ffffffe000202a7c:	00f7f793          	andi	a5,a5,15
ffffffe000202a80:	f9843703          	ld	a4,-104(s0)
ffffffe000202a84:	00f70733          	add	a4,a4,a5
ffffffe000202a88:	fdc42783          	lw	a5,-36(s0)
ffffffe000202a8c:	0017869b          	addiw	a3,a5,1
ffffffe000202a90:	fcd42e23          	sw	a3,-36(s0)
ffffffe000202a94:	00074703          	lbu	a4,0(a4)
ffffffe000202a98:	ff078793          	addi	a5,a5,-16
ffffffe000202a9c:	008787b3          	add	a5,a5,s0
ffffffe000202aa0:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000202aa4:	fe043783          	ld	a5,-32(s0)
ffffffe000202aa8:	0047d793          	srli	a5,a5,0x4
ffffffe000202aac:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000202ab0:	fe043783          	ld	a5,-32(s0)
ffffffe000202ab4:	fc0792e3          	bnez	a5,ffffffe000202a78 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000202ab8:	f8c42783          	lw	a5,-116(s0)
ffffffe000202abc:	00078713          	mv	a4,a5
ffffffe000202ac0:	fff00793          	li	a5,-1
ffffffe000202ac4:	02f71663          	bne	a4,a5,ffffffe000202af0 <vprintfmt+0x3dc>
ffffffe000202ac8:	f8344783          	lbu	a5,-125(s0)
ffffffe000202acc:	02078263          	beqz	a5,ffffffe000202af0 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000202ad0:	f8842703          	lw	a4,-120(s0)
ffffffe000202ad4:	fa644783          	lbu	a5,-90(s0)
ffffffe000202ad8:	0007879b          	sext.w	a5,a5
ffffffe000202adc:	0017979b          	slliw	a5,a5,0x1
ffffffe000202ae0:	0007879b          	sext.w	a5,a5
ffffffe000202ae4:	40f707bb          	subw	a5,a4,a5
ffffffe000202ae8:	0007879b          	sext.w	a5,a5
ffffffe000202aec:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000202af0:	f8842703          	lw	a4,-120(s0)
ffffffe000202af4:	fa644783          	lbu	a5,-90(s0)
ffffffe000202af8:	0007879b          	sext.w	a5,a5
ffffffe000202afc:	0017979b          	slliw	a5,a5,0x1
ffffffe000202b00:	0007879b          	sext.w	a5,a5
ffffffe000202b04:	40f707bb          	subw	a5,a4,a5
ffffffe000202b08:	0007871b          	sext.w	a4,a5
ffffffe000202b0c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202b10:	f8f42a23          	sw	a5,-108(s0)
ffffffe000202b14:	f8c42783          	lw	a5,-116(s0)
ffffffe000202b18:	f8f42823          	sw	a5,-112(s0)
ffffffe000202b1c:	f9442783          	lw	a5,-108(s0)
ffffffe000202b20:	00078593          	mv	a1,a5
ffffffe000202b24:	f9042783          	lw	a5,-112(s0)
ffffffe000202b28:	00078613          	mv	a2,a5
ffffffe000202b2c:	0006069b          	sext.w	a3,a2
ffffffe000202b30:	0005879b          	sext.w	a5,a1
ffffffe000202b34:	00f6d463          	bge	a3,a5,ffffffe000202b3c <vprintfmt+0x428>
ffffffe000202b38:	00058613          	mv	a2,a1
ffffffe000202b3c:	0006079b          	sext.w	a5,a2
ffffffe000202b40:	40f707bb          	subw	a5,a4,a5
ffffffe000202b44:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202b48:	0280006f          	j	ffffffe000202b70 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000202b4c:	f5843783          	ld	a5,-168(s0)
ffffffe000202b50:	02000513          	li	a0,32
ffffffe000202b54:	000780e7          	jalr	a5
                    ++written;
ffffffe000202b58:	fec42783          	lw	a5,-20(s0)
ffffffe000202b5c:	0017879b          	addiw	a5,a5,1
ffffffe000202b60:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000202b64:	fd842783          	lw	a5,-40(s0)
ffffffe000202b68:	fff7879b          	addiw	a5,a5,-1
ffffffe000202b6c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202b70:	fd842783          	lw	a5,-40(s0)
ffffffe000202b74:	0007879b          	sext.w	a5,a5
ffffffe000202b78:	fcf04ae3          	bgtz	a5,ffffffe000202b4c <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000202b7c:	fa644783          	lbu	a5,-90(s0)
ffffffe000202b80:	0ff7f793          	zext.b	a5,a5
ffffffe000202b84:	04078463          	beqz	a5,ffffffe000202bcc <vprintfmt+0x4b8>
                    putch('0');
ffffffe000202b88:	f5843783          	ld	a5,-168(s0)
ffffffe000202b8c:	03000513          	li	a0,48
ffffffe000202b90:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000202b94:	f5043783          	ld	a5,-176(s0)
ffffffe000202b98:	0007c783          	lbu	a5,0(a5)
ffffffe000202b9c:	00078713          	mv	a4,a5
ffffffe000202ba0:	05800793          	li	a5,88
ffffffe000202ba4:	00f71663          	bne	a4,a5,ffffffe000202bb0 <vprintfmt+0x49c>
ffffffe000202ba8:	05800793          	li	a5,88
ffffffe000202bac:	0080006f          	j	ffffffe000202bb4 <vprintfmt+0x4a0>
ffffffe000202bb0:	07800793          	li	a5,120
ffffffe000202bb4:	f5843703          	ld	a4,-168(s0)
ffffffe000202bb8:	00078513          	mv	a0,a5
ffffffe000202bbc:	000700e7          	jalr	a4
                    written += 2;
ffffffe000202bc0:	fec42783          	lw	a5,-20(s0)
ffffffe000202bc4:	0027879b          	addiw	a5,a5,2
ffffffe000202bc8:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202bcc:	fdc42783          	lw	a5,-36(s0)
ffffffe000202bd0:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202bd4:	0280006f          	j	ffffffe000202bfc <vprintfmt+0x4e8>
                    putch('0');
ffffffe000202bd8:	f5843783          	ld	a5,-168(s0)
ffffffe000202bdc:	03000513          	li	a0,48
ffffffe000202be0:	000780e7          	jalr	a5
                    ++written;
ffffffe000202be4:	fec42783          	lw	a5,-20(s0)
ffffffe000202be8:	0017879b          	addiw	a5,a5,1
ffffffe000202bec:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202bf0:	fd442783          	lw	a5,-44(s0)
ffffffe000202bf4:	0017879b          	addiw	a5,a5,1
ffffffe000202bf8:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202bfc:	f8c42703          	lw	a4,-116(s0)
ffffffe000202c00:	fd442783          	lw	a5,-44(s0)
ffffffe000202c04:	0007879b          	sext.w	a5,a5
ffffffe000202c08:	fce7c8e3          	blt	a5,a4,ffffffe000202bd8 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202c0c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202c10:	fff7879b          	addiw	a5,a5,-1
ffffffe000202c14:	fcf42823          	sw	a5,-48(s0)
ffffffe000202c18:	03c0006f          	j	ffffffe000202c54 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000202c1c:	fd042783          	lw	a5,-48(s0)
ffffffe000202c20:	ff078793          	addi	a5,a5,-16
ffffffe000202c24:	008787b3          	add	a5,a5,s0
ffffffe000202c28:	f807c783          	lbu	a5,-128(a5)
ffffffe000202c2c:	0007871b          	sext.w	a4,a5
ffffffe000202c30:	f5843783          	ld	a5,-168(s0)
ffffffe000202c34:	00070513          	mv	a0,a4
ffffffe000202c38:	000780e7          	jalr	a5
                    ++written;
ffffffe000202c3c:	fec42783          	lw	a5,-20(s0)
ffffffe000202c40:	0017879b          	addiw	a5,a5,1
ffffffe000202c44:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202c48:	fd042783          	lw	a5,-48(s0)
ffffffe000202c4c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202c50:	fcf42823          	sw	a5,-48(s0)
ffffffe000202c54:	fd042783          	lw	a5,-48(s0)
ffffffe000202c58:	0007879b          	sext.w	a5,a5
ffffffe000202c5c:	fc07d0e3          	bgez	a5,ffffffe000202c1c <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000202c60:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202c64:	2700006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202c68:	f5043783          	ld	a5,-176(s0)
ffffffe000202c6c:	0007c783          	lbu	a5,0(a5)
ffffffe000202c70:	00078713          	mv	a4,a5
ffffffe000202c74:	06400793          	li	a5,100
ffffffe000202c78:	02f70663          	beq	a4,a5,ffffffe000202ca4 <vprintfmt+0x590>
ffffffe000202c7c:	f5043783          	ld	a5,-176(s0)
ffffffe000202c80:	0007c783          	lbu	a5,0(a5)
ffffffe000202c84:	00078713          	mv	a4,a5
ffffffe000202c88:	06900793          	li	a5,105
ffffffe000202c8c:	00f70c63          	beq	a4,a5,ffffffe000202ca4 <vprintfmt+0x590>
ffffffe000202c90:	f5043783          	ld	a5,-176(s0)
ffffffe000202c94:	0007c783          	lbu	a5,0(a5)
ffffffe000202c98:	00078713          	mv	a4,a5
ffffffe000202c9c:	07500793          	li	a5,117
ffffffe000202ca0:	08f71063          	bne	a4,a5,ffffffe000202d20 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000202ca4:	f8144783          	lbu	a5,-127(s0)
ffffffe000202ca8:	00078c63          	beqz	a5,ffffffe000202cc0 <vprintfmt+0x5ac>
ffffffe000202cac:	f4843783          	ld	a5,-184(s0)
ffffffe000202cb0:	00878713          	addi	a4,a5,8
ffffffe000202cb4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202cb8:	0007b783          	ld	a5,0(a5)
ffffffe000202cbc:	0140006f          	j	ffffffe000202cd0 <vprintfmt+0x5bc>
ffffffe000202cc0:	f4843783          	ld	a5,-184(s0)
ffffffe000202cc4:	00878713          	addi	a4,a5,8
ffffffe000202cc8:	f4e43423          	sd	a4,-184(s0)
ffffffe000202ccc:	0007a783          	lw	a5,0(a5)
ffffffe000202cd0:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000202cd4:	fa843583          	ld	a1,-88(s0)
ffffffe000202cd8:	f5043783          	ld	a5,-176(s0)
ffffffe000202cdc:	0007c783          	lbu	a5,0(a5)
ffffffe000202ce0:	0007871b          	sext.w	a4,a5
ffffffe000202ce4:	07500793          	li	a5,117
ffffffe000202ce8:	40f707b3          	sub	a5,a4,a5
ffffffe000202cec:	00f037b3          	snez	a5,a5
ffffffe000202cf0:	0ff7f793          	zext.b	a5,a5
ffffffe000202cf4:	f8040713          	addi	a4,s0,-128
ffffffe000202cf8:	00070693          	mv	a3,a4
ffffffe000202cfc:	00078613          	mv	a2,a5
ffffffe000202d00:	f5843503          	ld	a0,-168(s0)
ffffffe000202d04:	f08ff0ef          	jal	ffffffe00020240c <print_dec_int>
ffffffe000202d08:	00050793          	mv	a5,a0
ffffffe000202d0c:	fec42703          	lw	a4,-20(s0)
ffffffe000202d10:	00f707bb          	addw	a5,a4,a5
ffffffe000202d14:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202d18:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202d1c:	1b80006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000202d20:	f5043783          	ld	a5,-176(s0)
ffffffe000202d24:	0007c783          	lbu	a5,0(a5)
ffffffe000202d28:	00078713          	mv	a4,a5
ffffffe000202d2c:	06e00793          	li	a5,110
ffffffe000202d30:	04f71c63          	bne	a4,a5,ffffffe000202d88 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000202d34:	f8144783          	lbu	a5,-127(s0)
ffffffe000202d38:	02078463          	beqz	a5,ffffffe000202d60 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000202d3c:	f4843783          	ld	a5,-184(s0)
ffffffe000202d40:	00878713          	addi	a4,a5,8
ffffffe000202d44:	f4e43423          	sd	a4,-184(s0)
ffffffe000202d48:	0007b783          	ld	a5,0(a5)
ffffffe000202d4c:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000202d50:	fec42703          	lw	a4,-20(s0)
ffffffe000202d54:	fb043783          	ld	a5,-80(s0)
ffffffe000202d58:	00e7b023          	sd	a4,0(a5)
ffffffe000202d5c:	0240006f          	j	ffffffe000202d80 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000202d60:	f4843783          	ld	a5,-184(s0)
ffffffe000202d64:	00878713          	addi	a4,a5,8
ffffffe000202d68:	f4e43423          	sd	a4,-184(s0)
ffffffe000202d6c:	0007b783          	ld	a5,0(a5)
ffffffe000202d70:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000202d74:	fb843783          	ld	a5,-72(s0)
ffffffe000202d78:	fec42703          	lw	a4,-20(s0)
ffffffe000202d7c:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000202d80:	f8040023          	sb	zero,-128(s0)
ffffffe000202d84:	1500006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000202d88:	f5043783          	ld	a5,-176(s0)
ffffffe000202d8c:	0007c783          	lbu	a5,0(a5)
ffffffe000202d90:	00078713          	mv	a4,a5
ffffffe000202d94:	07300793          	li	a5,115
ffffffe000202d98:	02f71e63          	bne	a4,a5,ffffffe000202dd4 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe000202d9c:	f4843783          	ld	a5,-184(s0)
ffffffe000202da0:	00878713          	addi	a4,a5,8
ffffffe000202da4:	f4e43423          	sd	a4,-184(s0)
ffffffe000202da8:	0007b783          	ld	a5,0(a5)
ffffffe000202dac:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000202db0:	fc043583          	ld	a1,-64(s0)
ffffffe000202db4:	f5843503          	ld	a0,-168(s0)
ffffffe000202db8:	dccff0ef          	jal	ffffffe000202384 <puts_wo_nl>
ffffffe000202dbc:	00050793          	mv	a5,a0
ffffffe000202dc0:	fec42703          	lw	a4,-20(s0)
ffffffe000202dc4:	00f707bb          	addw	a5,a4,a5
ffffffe000202dc8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202dcc:	f8040023          	sb	zero,-128(s0)
ffffffe000202dd0:	1040006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe000202dd4:	f5043783          	ld	a5,-176(s0)
ffffffe000202dd8:	0007c783          	lbu	a5,0(a5)
ffffffe000202ddc:	00078713          	mv	a4,a5
ffffffe000202de0:	06300793          	li	a5,99
ffffffe000202de4:	02f71e63          	bne	a4,a5,ffffffe000202e20 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe000202de8:	f4843783          	ld	a5,-184(s0)
ffffffe000202dec:	00878713          	addi	a4,a5,8
ffffffe000202df0:	f4e43423          	sd	a4,-184(s0)
ffffffe000202df4:	0007a783          	lw	a5,0(a5)
ffffffe000202df8:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000202dfc:	fcc42703          	lw	a4,-52(s0)
ffffffe000202e00:	f5843783          	ld	a5,-168(s0)
ffffffe000202e04:	00070513          	mv	a0,a4
ffffffe000202e08:	000780e7          	jalr	a5
                ++written;
ffffffe000202e0c:	fec42783          	lw	a5,-20(s0)
ffffffe000202e10:	0017879b          	addiw	a5,a5,1
ffffffe000202e14:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202e18:	f8040023          	sb	zero,-128(s0)
ffffffe000202e1c:	0b80006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000202e20:	f5043783          	ld	a5,-176(s0)
ffffffe000202e24:	0007c783          	lbu	a5,0(a5)
ffffffe000202e28:	00078713          	mv	a4,a5
ffffffe000202e2c:	02500793          	li	a5,37
ffffffe000202e30:	02f71263          	bne	a4,a5,ffffffe000202e54 <vprintfmt+0x740>
                putch('%');
ffffffe000202e34:	f5843783          	ld	a5,-168(s0)
ffffffe000202e38:	02500513          	li	a0,37
ffffffe000202e3c:	000780e7          	jalr	a5
                ++written;
ffffffe000202e40:	fec42783          	lw	a5,-20(s0)
ffffffe000202e44:	0017879b          	addiw	a5,a5,1
ffffffe000202e48:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202e4c:	f8040023          	sb	zero,-128(s0)
ffffffe000202e50:	0840006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000202e54:	f5043783          	ld	a5,-176(s0)
ffffffe000202e58:	0007c783          	lbu	a5,0(a5)
ffffffe000202e5c:	0007871b          	sext.w	a4,a5
ffffffe000202e60:	f5843783          	ld	a5,-168(s0)
ffffffe000202e64:	00070513          	mv	a0,a4
ffffffe000202e68:	000780e7          	jalr	a5
                ++written;
ffffffe000202e6c:	fec42783          	lw	a5,-20(s0)
ffffffe000202e70:	0017879b          	addiw	a5,a5,1
ffffffe000202e74:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202e78:	f8040023          	sb	zero,-128(s0)
ffffffe000202e7c:	0580006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000202e80:	f5043783          	ld	a5,-176(s0)
ffffffe000202e84:	0007c783          	lbu	a5,0(a5)
ffffffe000202e88:	00078713          	mv	a4,a5
ffffffe000202e8c:	02500793          	li	a5,37
ffffffe000202e90:	02f71063          	bne	a4,a5,ffffffe000202eb0 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000202e94:	f8043023          	sd	zero,-128(s0)
ffffffe000202e98:	f8043423          	sd	zero,-120(s0)
ffffffe000202e9c:	00100793          	li	a5,1
ffffffe000202ea0:	f8f40023          	sb	a5,-128(s0)
ffffffe000202ea4:	fff00793          	li	a5,-1
ffffffe000202ea8:	f8f42623          	sw	a5,-116(s0)
ffffffe000202eac:	0280006f          	j	ffffffe000202ed4 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000202eb0:	f5043783          	ld	a5,-176(s0)
ffffffe000202eb4:	0007c783          	lbu	a5,0(a5)
ffffffe000202eb8:	0007871b          	sext.w	a4,a5
ffffffe000202ebc:	f5843783          	ld	a5,-168(s0)
ffffffe000202ec0:	00070513          	mv	a0,a4
ffffffe000202ec4:	000780e7          	jalr	a5
            ++written;
ffffffe000202ec8:	fec42783          	lw	a5,-20(s0)
ffffffe000202ecc:	0017879b          	addiw	a5,a5,1
ffffffe000202ed0:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000202ed4:	f5043783          	ld	a5,-176(s0)
ffffffe000202ed8:	00178793          	addi	a5,a5,1
ffffffe000202edc:	f4f43823          	sd	a5,-176(s0)
ffffffe000202ee0:	f5043783          	ld	a5,-176(s0)
ffffffe000202ee4:	0007c783          	lbu	a5,0(a5)
ffffffe000202ee8:	84079ce3          	bnez	a5,ffffffe000202740 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe000202eec:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202ef0:	00078513          	mv	a0,a5
ffffffe000202ef4:	0b813083          	ld	ra,184(sp)
ffffffe000202ef8:	0b013403          	ld	s0,176(sp)
ffffffe000202efc:	0c010113          	addi	sp,sp,192
ffffffe000202f00:	00008067          	ret

ffffffe000202f04 <printk>:

int printk(const char* s, ...) {
ffffffe000202f04:	f9010113          	addi	sp,sp,-112
ffffffe000202f08:	02113423          	sd	ra,40(sp)
ffffffe000202f0c:	02813023          	sd	s0,32(sp)
ffffffe000202f10:	03010413          	addi	s0,sp,48
ffffffe000202f14:	fca43c23          	sd	a0,-40(s0)
ffffffe000202f18:	00b43423          	sd	a1,8(s0)
ffffffe000202f1c:	00c43823          	sd	a2,16(s0)
ffffffe000202f20:	00d43c23          	sd	a3,24(s0)
ffffffe000202f24:	02e43023          	sd	a4,32(s0)
ffffffe000202f28:	02f43423          	sd	a5,40(s0)
ffffffe000202f2c:	03043823          	sd	a6,48(s0)
ffffffe000202f30:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000202f34:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000202f38:	04040793          	addi	a5,s0,64
ffffffe000202f3c:	fcf43823          	sd	a5,-48(s0)
ffffffe000202f40:	fd043783          	ld	a5,-48(s0)
ffffffe000202f44:	fc878793          	addi	a5,a5,-56
ffffffe000202f48:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000202f4c:	fe043783          	ld	a5,-32(s0)
ffffffe000202f50:	00078613          	mv	a2,a5
ffffffe000202f54:	fd843583          	ld	a1,-40(s0)
ffffffe000202f58:	fffff517          	auipc	a0,0xfffff
ffffffe000202f5c:	11850513          	addi	a0,a0,280 # ffffffe000202070 <putc>
ffffffe000202f60:	fb4ff0ef          	jal	ffffffe000202714 <vprintfmt>
ffffffe000202f64:	00050793          	mv	a5,a0
ffffffe000202f68:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000202f6c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202f70:	00078513          	mv	a0,a5
ffffffe000202f74:	02813083          	ld	ra,40(sp)
ffffffe000202f78:	02013403          	ld	s0,32(sp)
ffffffe000202f7c:	07010113          	addi	sp,sp,112
ffffffe000202f80:	00008067          	ret

ffffffe000202f84 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000202f84:	fe010113          	addi	sp,sp,-32
ffffffe000202f88:	00813c23          	sd	s0,24(sp)
ffffffe000202f8c:	02010413          	addi	s0,sp,32
ffffffe000202f90:	00050793          	mv	a5,a0
ffffffe000202f94:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000202f98:	fec42783          	lw	a5,-20(s0)
ffffffe000202f9c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202fa0:	0007879b          	sext.w	a5,a5
ffffffe000202fa4:	02079713          	slli	a4,a5,0x20
ffffffe000202fa8:	02075713          	srli	a4,a4,0x20
ffffffe000202fac:	00006797          	auipc	a5,0x6
ffffffe000202fb0:	06c78793          	addi	a5,a5,108 # ffffffe000209018 <seed>
ffffffe000202fb4:	00e7b023          	sd	a4,0(a5)
}
ffffffe000202fb8:	00000013          	nop
ffffffe000202fbc:	01813403          	ld	s0,24(sp)
ffffffe000202fc0:	02010113          	addi	sp,sp,32
ffffffe000202fc4:	00008067          	ret

ffffffe000202fc8 <rand>:

int rand(void) {
ffffffe000202fc8:	ff010113          	addi	sp,sp,-16
ffffffe000202fcc:	00813423          	sd	s0,8(sp)
ffffffe000202fd0:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000202fd4:	00006797          	auipc	a5,0x6
ffffffe000202fd8:	04478793          	addi	a5,a5,68 # ffffffe000209018 <seed>
ffffffe000202fdc:	0007b703          	ld	a4,0(a5)
ffffffe000202fe0:	00001797          	auipc	a5,0x1
ffffffe000202fe4:	2a878793          	addi	a5,a5,680 # ffffffe000204288 <lowerxdigits.0+0x18>
ffffffe000202fe8:	0007b783          	ld	a5,0(a5)
ffffffe000202fec:	02f707b3          	mul	a5,a4,a5
ffffffe000202ff0:	00178713          	addi	a4,a5,1
ffffffe000202ff4:	00006797          	auipc	a5,0x6
ffffffe000202ff8:	02478793          	addi	a5,a5,36 # ffffffe000209018 <seed>
ffffffe000202ffc:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000203000:	00006797          	auipc	a5,0x6
ffffffe000203004:	01878793          	addi	a5,a5,24 # ffffffe000209018 <seed>
ffffffe000203008:	0007b783          	ld	a5,0(a5)
ffffffe00020300c:	0217d793          	srli	a5,a5,0x21
ffffffe000203010:	0007879b          	sext.w	a5,a5
}
ffffffe000203014:	00078513          	mv	a0,a5
ffffffe000203018:	00813403          	ld	s0,8(sp)
ffffffe00020301c:	01010113          	addi	sp,sp,16
ffffffe000203020:	00008067          	ret

ffffffe000203024 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000203024:	fc010113          	addi	sp,sp,-64
ffffffe000203028:	02813c23          	sd	s0,56(sp)
ffffffe00020302c:	04010413          	addi	s0,sp,64
ffffffe000203030:	fca43c23          	sd	a0,-40(s0)
ffffffe000203034:	00058793          	mv	a5,a1
ffffffe000203038:	fcc43423          	sd	a2,-56(s0)
ffffffe00020303c:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000203040:	fd843783          	ld	a5,-40(s0)
ffffffe000203044:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203048:	fe043423          	sd	zero,-24(s0)
ffffffe00020304c:	0280006f          	j	ffffffe000203074 <memset+0x50>
        s[i] = c;
ffffffe000203050:	fe043703          	ld	a4,-32(s0)
ffffffe000203054:	fe843783          	ld	a5,-24(s0)
ffffffe000203058:	00f707b3          	add	a5,a4,a5
ffffffe00020305c:	fd442703          	lw	a4,-44(s0)
ffffffe000203060:	0ff77713          	zext.b	a4,a4
ffffffe000203064:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000203068:	fe843783          	ld	a5,-24(s0)
ffffffe00020306c:	00178793          	addi	a5,a5,1
ffffffe000203070:	fef43423          	sd	a5,-24(s0)
ffffffe000203074:	fe843703          	ld	a4,-24(s0)
ffffffe000203078:	fc843783          	ld	a5,-56(s0)
ffffffe00020307c:	fcf76ae3          	bltu	a4,a5,ffffffe000203050 <memset+0x2c>
    }
    return dest;
ffffffe000203080:	fd843783          	ld	a5,-40(s0)
}
ffffffe000203084:	00078513          	mv	a0,a5
ffffffe000203088:	03813403          	ld	s0,56(sp)
ffffffe00020308c:	04010113          	addi	sp,sp,64
ffffffe000203090:	00008067          	ret

ffffffe000203094 <memcpy>:

void *memcpy(void *dest, const void *src, uint64_t n) {
ffffffe000203094:	fb010113          	addi	sp,sp,-80
ffffffe000203098:	04813423          	sd	s0,72(sp)
ffffffe00020309c:	05010413          	addi	s0,sp,80
ffffffe0002030a0:	fca43423          	sd	a0,-56(s0)
ffffffe0002030a4:	fcb43023          	sd	a1,-64(s0)
ffffffe0002030a8:	fac43c23          	sd	a2,-72(s0)
    char *d = (char *)dest;
ffffffe0002030ac:	fc843783          	ld	a5,-56(s0)
ffffffe0002030b0:	fef43023          	sd	a5,-32(s0)
    const char *s = (const char *)src;
ffffffe0002030b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002030b8:	fcf43c23          	sd	a5,-40(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe0002030bc:	fe043423          	sd	zero,-24(s0)
ffffffe0002030c0:	0300006f          	j	ffffffe0002030f0 <memcpy+0x5c>
        d[i] = s[i];
ffffffe0002030c4:	fd843703          	ld	a4,-40(s0)
ffffffe0002030c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002030cc:	00f70733          	add	a4,a4,a5
ffffffe0002030d0:	fe043683          	ld	a3,-32(s0)
ffffffe0002030d4:	fe843783          	ld	a5,-24(s0)
ffffffe0002030d8:	00f687b3          	add	a5,a3,a5
ffffffe0002030dc:	00074703          	lbu	a4,0(a4)
ffffffe0002030e0:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe0002030e4:	fe843783          	ld	a5,-24(s0)
ffffffe0002030e8:	00178793          	addi	a5,a5,1
ffffffe0002030ec:	fef43423          	sd	a5,-24(s0)
ffffffe0002030f0:	fe843703          	ld	a4,-24(s0)
ffffffe0002030f4:	fb843783          	ld	a5,-72(s0)
ffffffe0002030f8:	fcf766e3          	bltu	a4,a5,ffffffe0002030c4 <memcpy+0x30>
    }
    return dest;
ffffffe0002030fc:	fc843783          	ld	a5,-56(s0)
}
ffffffe000203100:	00078513          	mv	a0,a5
ffffffe000203104:	04813403          	ld	s0,72(sp)
ffffffe000203108:	05010113          	addi	sp,sp,80
ffffffe00020310c:	00008067          	ret
