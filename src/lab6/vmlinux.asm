
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
ffffffe000200000:	0000e117          	auipc	sp,0xe
ffffffe000200004:	00010113          	mv	sp,sp
    call setup_vm
ffffffe000200008:	2f1020ef          	jal	ffffffe000202af8 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>
    call mm_init
ffffffe000200010:	3b9000ef          	jal	ffffffe000200bc8 <mm_init>

    call setup_vm_final
ffffffe000200014:	5d1020ef          	jal	ffffffe000202de4 <setup_vm_final>

    
    
    andi sp, sp, -16 # 栈顶对齐
ffffffe000200018:	ff017113          	andi	sp,sp,-16

    # 设置stvec = _traps
    la t0, _traps
ffffffe00020001c:	00000297          	auipc	t0,0x0
ffffffe000200020:	09428293          	addi	t0,t0,148 # ffffffe0002000b0 <_traps>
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
ffffffe000200044:	70d010ef          	jal	ffffffe000201f50 <sbi_set_timer>
    # 注释掉 sstatus.SIE 设置，确保 schedule 过程不受中断影响
    # 根据 RISC-V Privileged Spec，CPU 在用户态运行时会自动接收 S 态时钟中断
    # li t0, 1<<1
    # csrs sstatus, t0 # 按位或，只修改sstatus[SIE]

    call task_init
ffffffe000200048:	661000ef          	jal	ffffffe000200ea8 <task_init>
    call virtio_dev_init
ffffffe00020004c:	1f4060ef          	jal	ffffffe000206240 <virtio_dev_init>
    call mbr_init
ffffffe000200050:	45c050ef          	jal	ffffffe0002054ac <mbr_init>
    j start_kernel # 无条件跳转到内核启动函数start_kernel
ffffffe000200054:	0040306f          	j	ffffffe000203058 <start_kernel>

ffffffe000200058 <relocate>:

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    li t0, 0xffffffe000000000 // load VM_START
ffffffe000200058:	fff0029b          	addiw	t0,zero,-1
ffffffe00020005c:	02529293          	slli	t0,t0,0x25
    li t1, 0x80000000 //load PHY_START
ffffffe000200060:	0010031b          	addiw	t1,zero,1
ffffffe000200064:	01f31313          	slli	t1,t1,0x1f
    sub t0, t0, t1 //CALCULATE THE PA2VA_OFFSET(t0 = PA2VA_OFFSET)
ffffffe000200068:	406282b3          	sub	t0,t0,t1
    add sp, sp, t0
ffffffe00020006c:	00510133          	add	sp,sp,t0
    add ra, ra, t0
ffffffe000200070:	005080b3          	add	ra,ra,t0

    auipc t1, 0
ffffffe000200074:	00000317          	auipc	t1,0x0
    addi t1, t1, 32        # 跳到 label 1:（从 auipc 到 1: 有 8 条指令）
ffffffe000200078:	02030313          	addi	t1,t1,32 # ffffffe000200094 <relocate+0x3c>
    add t1, t1, t0
ffffffe00020007c:	00530333          	add	t1,t1,t0
    csrw stvec, t1
ffffffe000200080:	10531073          	csrw	stvec,t1

    # need a fence to ensure the new translations are in use
    sfence.vma zero, zero
ffffffe000200084:	12000073          	sfence.vma

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    la t2, early_pgtbl
ffffffe000200088:	0000f397          	auipc	t2,0xf
ffffffe00020008c:	f7838393          	addi	t2,t2,-136 # ffffffe00020f000 <early_pgtbl>
    srli t2, t2, 12
ffffffe000200090:	00c3d393          	srli	t2,t2,0xc
    li t1, 8
ffffffe000200094:	00800313          	li	t1,8
    slli t1, t1, 60
ffffffe000200098:	03c31313          	slli	t1,t1,0x3c
    or t2, t2, t1
ffffffe00020009c:	0063e3b3          	or	t2,t2,t1

    sfence.vma zero, zero
ffffffe0002000a0:	12000073          	sfence.vma
    csrw satp, t2 # write to satp register
ffffffe0002000a4:	18039073          	csrw	satp,t2

.align 2
1:
    sfence.vma zero, zero
ffffffe0002000a8:	12000073          	sfence.vma
    ret
ffffffe0002000ac:	00008067          	ret

ffffffe0002000b0 <_traps>:
    .globl __switch_to
_traps:
    # 检查 sscratch 是否为 0 来判断是否需要栈切换
    # 如果 sscratch != 0，说明是用户态进程，需要切换到内核栈
    # 如果 sscratch == 0，说明是内核线程，不需要切换
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
ffffffe0002000b0:	14011173          	csrrw	sp,sscratch,sp
    beqz sp, _traps_from_kernel  # 如果交换后 sp 为 0，说明原来 sscratch 为 0（内核线程）
ffffffe0002000b4:	00010463          	beqz	sp,ffffffe0002000bc <_traps_from_kernel>

    # 从用户态进入（sp 现在是内核栈，sscratch 是用户栈）
    j _traps_save_context
ffffffe0002000b8:	0080006f          	j	ffffffe0002000c0 <_traps_save_context>

ffffffe0002000bc <_traps_from_kernel>:

_traps_from_kernel:
    # 从内核态进入（sscratch 为 0），需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp（此时 sscratch 仍为 0）
ffffffe0002000bc:	14011173          	csrrw	sp,sscratch,sp

ffffffe0002000c0 <_traps_save_context>:

_traps_save_context:
    # 为保存寄存器预留栈空间
    addi sp, sp, -256
ffffffe0002000c0:	f0010113          	addi	sp,sp,-256 # ffffffe00020df00 <_sbss+0xf00>
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
ffffffe0002000c4:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
ffffffe0002000c8:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
ffffffe0002000cc:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
ffffffe0002000d0:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
ffffffe0002000d4:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
ffffffe0002000d8:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
ffffffe0002000dc:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
ffffffe0002000e0:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
ffffffe0002000e4:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
ffffffe0002000e8:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
ffffffe0002000ec:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
ffffffe0002000f0:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
ffffffe0002000f4:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
ffffffe0002000f8:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
ffffffe0002000fc:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
ffffffe000200100:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
ffffffe000200104:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
ffffffe000200108:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
ffffffe00020010c:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
ffffffe000200110:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
ffffffe000200114:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
ffffffe000200118:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
ffffffe00020011c:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
ffffffe000200120:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
ffffffe000200124:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
ffffffe000200128:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
ffffffe00020012c:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
ffffffe000200130:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
ffffffe000200134:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
ffffffe000200138:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
ffffffe00020013c:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
ffffffe000200140:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
ffffffe000200144:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0 # scause
ffffffe000200148:	00028513          	mv	a0,t0
    mv a1, t1 # sepc
ffffffe00020014c:	00030593          	mv	a1,t1
    mv a2, sp # pt_regs指针
ffffffe000200150:	00010613          	mv	a2,sp
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
ffffffe000200154:	06d020ef          	jal	ffffffe0002029c0 <trap_handler>

ffffffe000200158 <__ret_from_fork>:
    .globl __ret_from_fork
__ret_from_fork:

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
ffffffe000200158:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
ffffffe00020015c:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
ffffffe000200160:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
ffffffe000200164:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
ffffffe000200168:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
ffffffe00020016c:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
ffffffe000200170:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
ffffffe000200174:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
ffffffe000200178:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
ffffffe00020017c:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
ffffffe000200180:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
ffffffe000200184:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
ffffffe000200188:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
ffffffe00020018c:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
ffffffe000200190:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
ffffffe000200194:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
ffffffe000200198:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
ffffffe00020019c:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
ffffffe0002001a0:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
ffffffe0002001a4:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
ffffffe0002001a8:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
ffffffe0002001ac:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
ffffffe0002001b0:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
ffffffe0002001b4:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
ffffffe0002001b8:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
ffffffe0002001bc:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
ffffffe0002001c0:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
ffffffe0002001c4:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
ffffffe0002001c8:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
ffffffe0002001cc:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
ffffffe0002001d0:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
ffffffe0002001d4:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
ffffffe0002001d8:	10010113          	addi	sp,sp,256

    # 返回前检查是否需要切换回用户栈
    # 如果 sscratch != 0，说明需要切换回用户栈
    csrrw sp, sscratch, sp  # 交换 sp 和 sscratch
ffffffe0002001dc:	14011173          	csrrw	sp,sscratch,sp
    bnez sp, _traps_restore_done  # 如果交换后 sp != 0，说明已切换回用户栈
ffffffe0002001e0:	00011463          	bnez	sp,ffffffe0002001e8 <_traps_restore_done>

    # 如果 sp == 0，说明是内核线程，需要恢复 sp
    csrrw sp, sscratch, sp  # 再次交换，恢复 sp
ffffffe0002001e4:	14011173          	csrrw	sp,sscratch,sp

ffffffe0002001e8 <_traps_restore_done>:

_traps_restore_done:
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    sret
ffffffe0002001e8:	10200073          	sret

ffffffe0002001ec <__dummy>:
    # sp = 内核态栈指针

    # 交换 sp 和 sscratch，切换到用户态栈
    # 执行前：sp = 内核态栈, sscratch = 用户态栈
    # 执行后：sp = 用户态栈, sscratch = 内核态栈
    csrrw sp, sscratch, sp
ffffffe0002001ec:	14011173          	csrrw	sp,sscratch,sp
    # 通过 sret 返回到用户态
    # sret 会自动：
    # 1. 将 PC 设置为 sepc 的值 (USER_START)
    # 2. 将特权级设置为 sstatus.SPP 指示的模式 (U-Mode)
    # 3. 将 sstatus.SIE 设置为 sstatus.SPIE 的值
    sret
ffffffe0002001f0:	10200073          	sret

ffffffe0002001f4 <__switch_to>:
    # save state to prev process
    # a0 = prev task_struct pointer
    # a1 = next task_struct pointer

    # Save callee-saved registers and other context
    sd ra, 32(a0)
ffffffe0002001f4:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
ffffffe0002001f8:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
ffffffe0002001fc:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
ffffffe000200200:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
ffffffe000200204:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
ffffffe000200208:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
ffffffe00020020c:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
ffffffe000200210:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
ffffffe000200214:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
ffffffe000200218:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
ffffffe00020021c:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
ffffffe000200220:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
ffffffe000200224:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
ffffffe000200228:	09b53423          	sd	s11,136(a0)

    # Save sepc, sstatus, sscratch
    csrr t0, sepc
ffffffe00020022c:	141022f3          	csrr	t0,sepc
    sd t0, 144(a0)
ffffffe000200230:	08553823          	sd	t0,144(a0)
    csrr t0, sstatus
ffffffe000200234:	100022f3          	csrr	t0,sstatus
    sd t0, 152(a0)
ffffffe000200238:	08553c23          	sd	t0,152(a0)
    csrr t0, sscratch
ffffffe00020023c:	140022f3          	csrr	t0,sscratch
    sd t0, 160(a0)
ffffffe000200240:	0a553023          	sd	t0,160(a0)

    # restore state from next process
    ld ra, 32(a1)
ffffffe000200244:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
ffffffe000200248:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
ffffffe00020024c:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
ffffffe000200250:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
ffffffe000200254:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
ffffffe000200258:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
ffffffe00020025c:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
ffffffe000200260:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
ffffffe000200264:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
ffffffe000200268:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
ffffffe00020026c:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
ffffffe000200270:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
ffffffe000200274:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
ffffffe000200278:	0885bd83          	ld	s11,136(a1)

    # Restore sepc, sstatus, sscratch
    ld t0, 144(a1)
ffffffe00020027c:	0905b283          	ld	t0,144(a1)
    csrw sepc, t0
ffffffe000200280:	14129073          	csrw	sepc,t0
    ld t0, 152(a1)
ffffffe000200284:	0985b283          	ld	t0,152(a1)
    csrw sstatus, t0
ffffffe000200288:	10029073          	csrw	sstatus,t0
    ld t0, 160(a1)
ffffffe00020028c:	0a05b283          	ld	t0,160(a1)
    csrw sscratch, t0
ffffffe000200290:	14029073          	csrw	sscratch,t0

    # Switch page table
    # Load next->pgd (virtual address of page table)
    ld t0, 168(a1)
ffffffe000200294:	0a85b283          	ld	t0,168(a1)

    # Convert virtual address to physical address
    # PA = VA - PA2VA_OFFSET
    li t1, 0xffffffe000000000  # VM_START
ffffffe000200298:	fff0031b          	addiw	t1,zero,-1
ffffffe00020029c:	02531313          	slli	t1,t1,0x25
    li t2, 0x80000000          # PHY_START
ffffffe0002002a0:	0010039b          	addiw	t2,zero,1
ffffffe0002002a4:	01f39393          	slli	t2,t2,0x1f
    sub t1, t1, t2             # t1 = PA2VA_OFFSET
ffffffe0002002a8:	40730333          	sub	t1,t1,t2
    sub t0, t0, t1             # t0 = pgd physical address
ffffffe0002002ac:	406282b3          	sub	t0,t0,t1

    # Calculate PPN (Physical Page Number)
    srli t0, t0, 12            # t0 = PPN
ffffffe0002002b0:	00c2d293          	srli	t0,t0,0xc

    # Set MODE field (SV39 = 8)
    li t1, 8
ffffffe0002002b4:	00800313          	li	t1,8
    slli t1, t1, 60            # t1 = MODE << 60
ffffffe0002002b8:	03c31313          	slli	t1,t1,0x3c

    # Combine MODE and PPN
    or t0, t0, t1              # t0 = satp value
ffffffe0002002bc:	0062e2b3          	or	t0,t0,t1

    # Write to satp register
    csrw satp, t0
ffffffe0002002c0:	18029073          	csrw	satp,t0

    # Flush TLB and ICache
    sfence.vma zero, zero
ffffffe0002002c4:	12000073          	sfence.vma

ffffffe0002002c8:	00008067          	ret

ffffffe0002002cc <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles() {
ffffffe0002002cc:	fe010113          	addi	sp,sp,-32
ffffffe0002002d0:	00813c23          	sd	s0,24(sp)
ffffffe0002002d4:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
ffffffe0002002d8:	c01027f3          	rdtime	a5
ffffffe0002002dc:	fef43423          	sd	a5,-24(s0)
    return t;
ffffffe0002002e0:	fe843783          	ld	a5,-24(s0)
}
ffffffe0002002e4:	00078513          	mv	a0,a5
ffffffe0002002e8:	01813403          	ld	s0,24(sp)
ffffffe0002002ec:	02010113          	addi	sp,sp,32
ffffffe0002002f0:	00008067          	ret

ffffffe0002002f4 <clock_set_next_event>:

void clock_set_next_event() {
ffffffe0002002f4:	fe010113          	addi	sp,sp,-32
ffffffe0002002f8:	00113c23          	sd	ra,24(sp)
ffffffe0002002fc:	00813823          	sd	s0,16(sp)
ffffffe000200300:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
ffffffe000200304:	fc9ff0ef          	jal	ffffffe0002002cc <get_cycles>
ffffffe000200308:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
ffffffe00020030c:	00009797          	auipc	a5,0x9
ffffffe000200310:	cf478793          	addi	a5,a5,-780 # ffffffe000209000 <TIMECLOCK>
ffffffe000200314:	0007b783          	ld	a5,0(a5)
ffffffe000200318:	fe843703          	ld	a4,-24(s0)
ffffffe00020031c:	00f707b3          	add	a5,a4,a5
ffffffe000200320:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
ffffffe000200324:	fe043503          	ld	a0,-32(s0)
ffffffe000200328:	429010ef          	jal	ffffffe000201f50 <sbi_set_timer>
ffffffe00020032c:	00000013          	nop
ffffffe000200330:	01813083          	ld	ra,24(sp)
ffffffe000200334:	01013403          	ld	s0,16(sp)
ffffffe000200338:	02010113          	addi	sp,sp,32
ffffffe00020033c:	00008067          	ret

ffffffe000200340 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
ffffffe000200340:	fe010113          	addi	sp,sp,-32
ffffffe000200344:	00113c23          	sd	ra,24(sp)
ffffffe000200348:	00813823          	sd	s0,16(sp)
ffffffe00020034c:	02010413          	addi	s0,sp,32
ffffffe000200350:	fea43423          	sd	a0,-24(s0)
ffffffe000200354:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
ffffffe000200358:	fe043603          	ld	a2,-32(s0)
ffffffe00020035c:	fe843583          	ld	a1,-24(s0)
ffffffe000200360:	00007517          	auipc	a0,0x7
ffffffe000200364:	ca050513          	addi	a0,a0,-864 # ffffffe000207000 <_srodata>
ffffffe000200368:	3f5030ef          	jal	ffffffe000203f5c <printk>
}
ffffffe00020036c:	00000013          	nop
ffffffe000200370:	01813083          	ld	ra,24(sp)
ffffffe000200374:	01013403          	ld	s0,16(sp)
ffffffe000200378:	02010113          	addi	sp,sp,32
ffffffe00020037c:	00008067          	ret

ffffffe000200380 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
ffffffe000200380:	fd010113          	addi	sp,sp,-48
ffffffe000200384:	02113423          	sd	ra,40(sp)
ffffffe000200388:	02813023          	sd	s0,32(sp)
ffffffe00020038c:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
ffffffe000200390:	105027f3          	csrr	a5,stvec
ffffffe000200394:	00078093          	mv	ra,a5
ffffffe000200398:	00008793          	mv	a5,ra
ffffffe00020039c:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
ffffffe0002003a0:	104027f3          	csrr	a5,sie
ffffffe0002003a4:	00078093          	mv	ra,a5
ffffffe0002003a8:	00008793          	mv	a5,ra
ffffffe0002003ac:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
ffffffe0002003b0:	100027f3          	csrr	a5,sstatus
ffffffe0002003b4:	00078093          	mv	ra,a5
ffffffe0002003b8:	00008793          	mv	a5,ra
ffffffe0002003bc:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
ffffffe0002003c0:	fe843583          	ld	a1,-24(s0)
ffffffe0002003c4:	00007517          	auipc	a0,0x7
ffffffe0002003c8:	c4c50513          	addi	a0,a0,-948 # ffffffe000207010 <_srodata+0x10>
ffffffe0002003cc:	f75ff0ef          	jal	ffffffe000200340 <print_hex64>
    print_hex64("sie", siev);
ffffffe0002003d0:	fe043583          	ld	a1,-32(s0)
ffffffe0002003d4:	00007517          	auipc	a0,0x7
ffffffe0002003d8:	c4450513          	addi	a0,a0,-956 # ffffffe000207018 <_srodata+0x18>
ffffffe0002003dc:	f65ff0ef          	jal	ffffffe000200340 <print_hex64>
    print_hex64("sstatus", sst);
ffffffe0002003e0:	fd843583          	ld	a1,-40(s0)
ffffffe0002003e4:	00007517          	auipc	a0,0x7
ffffffe0002003e8:	c3c50513          	addi	a0,a0,-964 # ffffffe000207020 <_srodata+0x20>
ffffffe0002003ec:	f55ff0ef          	jal	ffffffe000200340 <print_hex64>
}
ffffffe0002003f0:	00000013          	nop
ffffffe0002003f4:	02813083          	ld	ra,40(sp)
ffffffe0002003f8:	02013403          	ld	s0,32(sp)
ffffffe0002003fc:	03010113          	addi	sp,sp,48
ffffffe000200400:	00008067          	ret

ffffffe000200404 <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
ffffffe000200404:	fd010113          	addi	sp,sp,-48
ffffffe000200408:	02113423          	sd	ra,40(sp)
ffffffe00020040c:	02813023          	sd	s0,32(sp)
ffffffe000200410:	03010413          	addi	s0,sp,48
ffffffe000200414:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
ffffffe000200418:	fd843783          	ld	a5,-40(s0)
ffffffe00020041c:	fef43423          	sd	a5,-24(s0)
ffffffe000200420:	fe843783          	ld	a5,-24(s0)
ffffffe000200424:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
ffffffe000200428:	140027f3          	csrr	a5,sscratch
ffffffe00020042c:	00078093          	mv	ra,a5
ffffffe000200430:	00008793          	mv	a5,ra
ffffffe000200434:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
ffffffe000200438:	fe043603          	ld	a2,-32(s0)
ffffffe00020043c:	fd843583          	ld	a1,-40(s0)
ffffffe000200440:	00007517          	auipc	a0,0x7
ffffffe000200444:	be850513          	addi	a0,a0,-1048 # ffffffe000207028 <_srodata+0x28>
ffffffe000200448:	315030ef          	jal	ffffffe000203f5c <printk>
}
ffffffe00020044c:	00000013          	nop
ffffffe000200450:	02813083          	ld	ra,40(sp)
ffffffe000200454:	02013403          	ld	s0,32(sp)
ffffffe000200458:	03010113          	addi	sp,sp,48
ffffffe00020045c:	00008067          	ret

ffffffe000200460 <fixsize>:
#define MAX(a, b) ((a) > (b) ? (a) : (b))

void *free_page_start = &_ekernel;
struct buddy buddy;

static uint64_t fixsize(uint64_t size) {
ffffffe000200460:	fe010113          	addi	sp,sp,-32
ffffffe000200464:	00813c23          	sd	s0,24(sp)
ffffffe000200468:	02010413          	addi	s0,sp,32
ffffffe00020046c:	fea43423          	sd	a0,-24(s0)
    size --;
ffffffe000200470:	fe843783          	ld	a5,-24(s0)
ffffffe000200474:	fff78793          	addi	a5,a5,-1
ffffffe000200478:	fef43423          	sd	a5,-24(s0)
    size |= size >> 1;
ffffffe00020047c:	fe843783          	ld	a5,-24(s0)
ffffffe000200480:	0017d793          	srli	a5,a5,0x1
ffffffe000200484:	fe843703          	ld	a4,-24(s0)
ffffffe000200488:	00f767b3          	or	a5,a4,a5
ffffffe00020048c:	fef43423          	sd	a5,-24(s0)
    size |= size >> 2;
ffffffe000200490:	fe843783          	ld	a5,-24(s0)
ffffffe000200494:	0027d793          	srli	a5,a5,0x2
ffffffe000200498:	fe843703          	ld	a4,-24(s0)
ffffffe00020049c:	00f767b3          	or	a5,a4,a5
ffffffe0002004a0:	fef43423          	sd	a5,-24(s0)
    size |= size >> 4;
ffffffe0002004a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002004a8:	0047d793          	srli	a5,a5,0x4
ffffffe0002004ac:	fe843703          	ld	a4,-24(s0)
ffffffe0002004b0:	00f767b3          	or	a5,a4,a5
ffffffe0002004b4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 8;
ffffffe0002004b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002004bc:	0087d793          	srli	a5,a5,0x8
ffffffe0002004c0:	fe843703          	ld	a4,-24(s0)
ffffffe0002004c4:	00f767b3          	or	a5,a4,a5
ffffffe0002004c8:	fef43423          	sd	a5,-24(s0)
    size |= size >> 16;
ffffffe0002004cc:	fe843783          	ld	a5,-24(s0)
ffffffe0002004d0:	0107d793          	srli	a5,a5,0x10
ffffffe0002004d4:	fe843703          	ld	a4,-24(s0)
ffffffe0002004d8:	00f767b3          	or	a5,a4,a5
ffffffe0002004dc:	fef43423          	sd	a5,-24(s0)
    size |= size >> 32;
ffffffe0002004e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002004e4:	0207d793          	srli	a5,a5,0x20
ffffffe0002004e8:	fe843703          	ld	a4,-24(s0)
ffffffe0002004ec:	00f767b3          	or	a5,a4,a5
ffffffe0002004f0:	fef43423          	sd	a5,-24(s0)
    return size + 1;
ffffffe0002004f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002004f8:	00178793          	addi	a5,a5,1
}
ffffffe0002004fc:	00078513          	mv	a0,a5
ffffffe000200500:	01813403          	ld	s0,24(sp)
ffffffe000200504:	02010113          	addi	sp,sp,32
ffffffe000200508:	00008067          	ret

ffffffe00020050c <buddy_init>:

void buddy_init() {
ffffffe00020050c:	fd010113          	addi	sp,sp,-48
ffffffe000200510:	02113423          	sd	ra,40(sp)
ffffffe000200514:	02813023          	sd	s0,32(sp)
ffffffe000200518:	03010413          	addi	s0,sp,48
    uint64_t buddy_size = (uint64_t)PHY_SIZE / PGSIZE;
ffffffe00020051c:	000087b7          	lui	a5,0x8
ffffffe000200520:	fef43423          	sd	a5,-24(s0)

    if (!IS_POWER_OF_2(buddy_size))
ffffffe000200524:	fe843783          	ld	a5,-24(s0)
ffffffe000200528:	fff78713          	addi	a4,a5,-1 # 7fff <PGSIZE+0x6fff>
ffffffe00020052c:	fe843783          	ld	a5,-24(s0)
ffffffe000200530:	00f777b3          	and	a5,a4,a5
ffffffe000200534:	00078863          	beqz	a5,ffffffe000200544 <buddy_init+0x38>
        buddy_size = fixsize(buddy_size);
ffffffe000200538:	fe843503          	ld	a0,-24(s0)
ffffffe00020053c:	f25ff0ef          	jal	ffffffe000200460 <fixsize>
ffffffe000200540:	fea43423          	sd	a0,-24(s0)

    buddy.size = buddy_size;
ffffffe000200544:	0000e797          	auipc	a5,0xe
ffffffe000200548:	af478793          	addi	a5,a5,-1292 # ffffffe00020e038 <buddy>
ffffffe00020054c:	fe843703          	ld	a4,-24(s0)
ffffffe000200550:	00e7b023          	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe000200554:	00009797          	auipc	a5,0x9
ffffffe000200558:	ab478793          	addi	a5,a5,-1356 # ffffffe000209008 <free_page_start>
ffffffe00020055c:	0007b703          	ld	a4,0(a5)
ffffffe000200560:	0000e797          	auipc	a5,0xe
ffffffe000200564:	ad878793          	addi	a5,a5,-1320 # ffffffe00020e038 <buddy>
ffffffe000200568:	00e7b423          	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe00020056c:	00009797          	auipc	a5,0x9
ffffffe000200570:	a9c78793          	addi	a5,a5,-1380 # ffffffe000209008 <free_page_start>
ffffffe000200574:	0007b703          	ld	a4,0(a5)
ffffffe000200578:	0000e797          	auipc	a5,0xe
ffffffe00020057c:	ac078793          	addi	a5,a5,-1344 # ffffffe00020e038 <buddy>
ffffffe000200580:	0007b783          	ld	a5,0(a5)
ffffffe000200584:	00479793          	slli	a5,a5,0x4
ffffffe000200588:	00f70733          	add	a4,a4,a5
ffffffe00020058c:	00009797          	auipc	a5,0x9
ffffffe000200590:	a7c78793          	addi	a5,a5,-1412 # ffffffe000209008 <free_page_start>
ffffffe000200594:	00e7b023          	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe000200598:	0000e797          	auipc	a5,0xe
ffffffe00020059c:	aa078793          	addi	a5,a5,-1376 # ffffffe00020e038 <buddy>
ffffffe0002005a0:	0087b703          	ld	a4,8(a5)
ffffffe0002005a4:	0000e797          	auipc	a5,0xe
ffffffe0002005a8:	a9478793          	addi	a5,a5,-1388 # ffffffe00020e038 <buddy>
ffffffe0002005ac:	0007b783          	ld	a5,0(a5)
ffffffe0002005b0:	00479793          	slli	a5,a5,0x4
ffffffe0002005b4:	00078613          	mv	a2,a5
ffffffe0002005b8:	00000593          	li	a1,0
ffffffe0002005bc:	00070513          	mv	a0,a4
ffffffe0002005c0:	2bd030ef          	jal	ffffffe00020407c <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe0002005c4:	0000e797          	auipc	a5,0xe
ffffffe0002005c8:	a7478793          	addi	a5,a5,-1420 # ffffffe00020e038 <buddy>
ffffffe0002005cc:	0007b783          	ld	a5,0(a5)
ffffffe0002005d0:	00179793          	slli	a5,a5,0x1
ffffffe0002005d4:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe0002005d8:	fc043c23          	sd	zero,-40(s0)
ffffffe0002005dc:	0500006f          	j	ffffffe00020062c <buddy_init+0x120>
        if (IS_POWER_OF_2(i + 1))
ffffffe0002005e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002005e4:	00178713          	addi	a4,a5,1
ffffffe0002005e8:	fd843783          	ld	a5,-40(s0)
ffffffe0002005ec:	00f777b3          	and	a5,a4,a5
ffffffe0002005f0:	00079863          	bnez	a5,ffffffe000200600 <buddy_init+0xf4>
            node_size /= 2;
ffffffe0002005f4:	fe043783          	ld	a5,-32(s0)
ffffffe0002005f8:	0017d793          	srli	a5,a5,0x1
ffffffe0002005fc:	fef43023          	sd	a5,-32(s0)
        buddy.bitmap[i] = node_size;
ffffffe000200600:	0000e797          	auipc	a5,0xe
ffffffe000200604:	a3878793          	addi	a5,a5,-1480 # ffffffe00020e038 <buddy>
ffffffe000200608:	0087b703          	ld	a4,8(a5)
ffffffe00020060c:	fd843783          	ld	a5,-40(s0)
ffffffe000200610:	00379793          	slli	a5,a5,0x3
ffffffe000200614:	00f707b3          	add	a5,a4,a5
ffffffe000200618:	fe043703          	ld	a4,-32(s0)
ffffffe00020061c:	00e7b023          	sd	a4,0(a5)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe000200620:	fd843783          	ld	a5,-40(s0)
ffffffe000200624:	00178793          	addi	a5,a5,1
ffffffe000200628:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020062c:	0000e797          	auipc	a5,0xe
ffffffe000200630:	a0c78793          	addi	a5,a5,-1524 # ffffffe00020e038 <buddy>
ffffffe000200634:	0007b783          	ld	a5,0(a5)
ffffffe000200638:	00179793          	slli	a5,a5,0x1
ffffffe00020063c:	fff78793          	addi	a5,a5,-1
ffffffe000200640:	fd843703          	ld	a4,-40(s0)
ffffffe000200644:	f8f76ee3          	bltu	a4,a5,ffffffe0002005e0 <buddy_init+0xd4>
    }

    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe000200648:	fc043823          	sd	zero,-48(s0)
ffffffe00020064c:	0180006f          	j	ffffffe000200664 <buddy_init+0x158>
        buddy_alloc(1);
ffffffe000200650:	00100513          	li	a0,1
ffffffe000200654:	1fc000ef          	jal	ffffffe000200850 <buddy_alloc>
    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe000200658:	fd043783          	ld	a5,-48(s0)
ffffffe00020065c:	00178793          	addi	a5,a5,1
ffffffe000200660:	fcf43823          	sd	a5,-48(s0)
ffffffe000200664:	fd043783          	ld	a5,-48(s0)
ffffffe000200668:	00c79713          	slli	a4,a5,0xc
ffffffe00020066c:	00100793          	li	a5,1
ffffffe000200670:	01f79793          	slli	a5,a5,0x1f
ffffffe000200674:	00f70733          	add	a4,a4,a5
ffffffe000200678:	00009797          	auipc	a5,0x9
ffffffe00020067c:	99078793          	addi	a5,a5,-1648 # ffffffe000209008 <free_page_start>
ffffffe000200680:	0007b783          	ld	a5,0(a5)
ffffffe000200684:	00078693          	mv	a3,a5
ffffffe000200688:	04100793          	li	a5,65
ffffffe00020068c:	01f79793          	slli	a5,a5,0x1f
ffffffe000200690:	00f687b3          	add	a5,a3,a5
ffffffe000200694:	faf76ee3          	bltu	a4,a5,ffffffe000200650 <buddy_init+0x144>
    }

    printk("...buddy_init done!\n");
ffffffe000200698:	00007517          	auipc	a0,0x7
ffffffe00020069c:	9b850513          	addi	a0,a0,-1608 # ffffffe000207050 <_srodata+0x50>
ffffffe0002006a0:	0bd030ef          	jal	ffffffe000203f5c <printk>
    return;
ffffffe0002006a4:	00000013          	nop
}
ffffffe0002006a8:	02813083          	ld	ra,40(sp)
ffffffe0002006ac:	02013403          	ld	s0,32(sp)
ffffffe0002006b0:	03010113          	addi	sp,sp,48
ffffffe0002006b4:	00008067          	ret

ffffffe0002006b8 <buddy_free>:

void buddy_free(uint64_t pfn) {
ffffffe0002006b8:	fc010113          	addi	sp,sp,-64
ffffffe0002006bc:	02813c23          	sd	s0,56(sp)
ffffffe0002006c0:	04010413          	addi	s0,sp,64
ffffffe0002006c4:	fca43423          	sd	a0,-56(s0)
    uint64_t node_size, index = 0;
ffffffe0002006c8:	fe043023          	sd	zero,-32(s0)
    uint64_t left_longest, right_longest;

    node_size = 1;
ffffffe0002006cc:	00100793          	li	a5,1
ffffffe0002006d0:	fef43423          	sd	a5,-24(s0)
    index = pfn + buddy.size - 1;
ffffffe0002006d4:	0000e797          	auipc	a5,0xe
ffffffe0002006d8:	96478793          	addi	a5,a5,-1692 # ffffffe00020e038 <buddy>
ffffffe0002006dc:	0007b703          	ld	a4,0(a5)
ffffffe0002006e0:	fc843783          	ld	a5,-56(s0)
ffffffe0002006e4:	00f707b3          	add	a5,a4,a5
ffffffe0002006e8:	fff78793          	addi	a5,a5,-1
ffffffe0002006ec:	fef43023          	sd	a5,-32(s0)

    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe0002006f0:	02c0006f          	j	ffffffe00020071c <buddy_free+0x64>
        node_size *= 2;
ffffffe0002006f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002006f8:	00179793          	slli	a5,a5,0x1
ffffffe0002006fc:	fef43423          	sd	a5,-24(s0)
        if (index == 0)
ffffffe000200700:	fe043783          	ld	a5,-32(s0)
ffffffe000200704:	02078e63          	beqz	a5,ffffffe000200740 <buddy_free+0x88>
    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe000200708:	fe043783          	ld	a5,-32(s0)
ffffffe00020070c:	00178793          	addi	a5,a5,1
ffffffe000200710:	0017d793          	srli	a5,a5,0x1
ffffffe000200714:	fff78793          	addi	a5,a5,-1
ffffffe000200718:	fef43023          	sd	a5,-32(s0)
ffffffe00020071c:	0000e797          	auipc	a5,0xe
ffffffe000200720:	91c78793          	addi	a5,a5,-1764 # ffffffe00020e038 <buddy>
ffffffe000200724:	0087b703          	ld	a4,8(a5)
ffffffe000200728:	fe043783          	ld	a5,-32(s0)
ffffffe00020072c:	00379793          	slli	a5,a5,0x3
ffffffe000200730:	00f707b3          	add	a5,a4,a5
ffffffe000200734:	0007b783          	ld	a5,0(a5)
ffffffe000200738:	fa079ee3          	bnez	a5,ffffffe0002006f4 <buddy_free+0x3c>
ffffffe00020073c:	0080006f          	j	ffffffe000200744 <buddy_free+0x8c>
            break;
ffffffe000200740:	00000013          	nop
    }

    buddy.bitmap[index] = node_size;
ffffffe000200744:	0000e797          	auipc	a5,0xe
ffffffe000200748:	8f478793          	addi	a5,a5,-1804 # ffffffe00020e038 <buddy>
ffffffe00020074c:	0087b703          	ld	a4,8(a5)
ffffffe000200750:	fe043783          	ld	a5,-32(s0)
ffffffe000200754:	00379793          	slli	a5,a5,0x3
ffffffe000200758:	00f707b3          	add	a5,a4,a5
ffffffe00020075c:	fe843703          	ld	a4,-24(s0)
ffffffe000200760:	00e7b023          	sd	a4,0(a5)

    while (index) {
ffffffe000200764:	0d00006f          	j	ffffffe000200834 <buddy_free+0x17c>
        index = PARENT(index);
ffffffe000200768:	fe043783          	ld	a5,-32(s0)
ffffffe00020076c:	00178793          	addi	a5,a5,1
ffffffe000200770:	0017d793          	srli	a5,a5,0x1
ffffffe000200774:	fff78793          	addi	a5,a5,-1
ffffffe000200778:	fef43023          	sd	a5,-32(s0)
        node_size *= 2;
ffffffe00020077c:	fe843783          	ld	a5,-24(s0)
ffffffe000200780:	00179793          	slli	a5,a5,0x1
ffffffe000200784:	fef43423          	sd	a5,-24(s0)

        left_longest = buddy.bitmap[LEFT_LEAF(index)];
ffffffe000200788:	0000e797          	auipc	a5,0xe
ffffffe00020078c:	8b078793          	addi	a5,a5,-1872 # ffffffe00020e038 <buddy>
ffffffe000200790:	0087b703          	ld	a4,8(a5)
ffffffe000200794:	fe043783          	ld	a5,-32(s0)
ffffffe000200798:	00479793          	slli	a5,a5,0x4
ffffffe00020079c:	00878793          	addi	a5,a5,8
ffffffe0002007a0:	00f707b3          	add	a5,a4,a5
ffffffe0002007a4:	0007b783          	ld	a5,0(a5)
ffffffe0002007a8:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002007ac:	0000e797          	auipc	a5,0xe
ffffffe0002007b0:	88c78793          	addi	a5,a5,-1908 # ffffffe00020e038 <buddy>
ffffffe0002007b4:	0087b703          	ld	a4,8(a5)
ffffffe0002007b8:	fe043783          	ld	a5,-32(s0)
ffffffe0002007bc:	00178793          	addi	a5,a5,1
ffffffe0002007c0:	00479793          	slli	a5,a5,0x4
ffffffe0002007c4:	00f707b3          	add	a5,a4,a5
ffffffe0002007c8:	0007b783          	ld	a5,0(a5)
ffffffe0002007cc:	fcf43823          	sd	a5,-48(s0)

        if (left_longest + right_longest == node_size) 
ffffffe0002007d0:	fd843703          	ld	a4,-40(s0)
ffffffe0002007d4:	fd043783          	ld	a5,-48(s0)
ffffffe0002007d8:	00f707b3          	add	a5,a4,a5
ffffffe0002007dc:	fe843703          	ld	a4,-24(s0)
ffffffe0002007e0:	02f71463          	bne	a4,a5,ffffffe000200808 <buddy_free+0x150>
            buddy.bitmap[index] = node_size;
ffffffe0002007e4:	0000e797          	auipc	a5,0xe
ffffffe0002007e8:	85478793          	addi	a5,a5,-1964 # ffffffe00020e038 <buddy>
ffffffe0002007ec:	0087b703          	ld	a4,8(a5)
ffffffe0002007f0:	fe043783          	ld	a5,-32(s0)
ffffffe0002007f4:	00379793          	slli	a5,a5,0x3
ffffffe0002007f8:	00f707b3          	add	a5,a4,a5
ffffffe0002007fc:	fe843703          	ld	a4,-24(s0)
ffffffe000200800:	00e7b023          	sd	a4,0(a5)
ffffffe000200804:	0300006f          	j	ffffffe000200834 <buddy_free+0x17c>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe000200808:	0000e797          	auipc	a5,0xe
ffffffe00020080c:	83078793          	addi	a5,a5,-2000 # ffffffe00020e038 <buddy>
ffffffe000200810:	0087b703          	ld	a4,8(a5)
ffffffe000200814:	fe043783          	ld	a5,-32(s0)
ffffffe000200818:	00379793          	slli	a5,a5,0x3
ffffffe00020081c:	00f706b3          	add	a3,a4,a5
ffffffe000200820:	fd843703          	ld	a4,-40(s0)
ffffffe000200824:	fd043783          	ld	a5,-48(s0)
ffffffe000200828:	00e7f463          	bgeu	a5,a4,ffffffe000200830 <buddy_free+0x178>
ffffffe00020082c:	00070793          	mv	a5,a4
ffffffe000200830:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe000200834:	fe043783          	ld	a5,-32(s0)
ffffffe000200838:	f20798e3          	bnez	a5,ffffffe000200768 <buddy_free+0xb0>
    }
}
ffffffe00020083c:	00000013          	nop
ffffffe000200840:	00000013          	nop
ffffffe000200844:	03813403          	ld	s0,56(sp)
ffffffe000200848:	04010113          	addi	sp,sp,64
ffffffe00020084c:	00008067          	ret

ffffffe000200850 <buddy_alloc>:

uint64_t buddy_alloc(uint64_t nrpages) {
ffffffe000200850:	fc010113          	addi	sp,sp,-64
ffffffe000200854:	02113c23          	sd	ra,56(sp)
ffffffe000200858:	02813823          	sd	s0,48(sp)
ffffffe00020085c:	04010413          	addi	s0,sp,64
ffffffe000200860:	fca43423          	sd	a0,-56(s0)
    uint64_t index = 0;
ffffffe000200864:	fe043423          	sd	zero,-24(s0)
    uint64_t node_size;
    uint64_t pfn = 0;
ffffffe000200868:	fc043c23          	sd	zero,-40(s0)

    if (nrpages <= 0)
ffffffe00020086c:	fc843783          	ld	a5,-56(s0)
ffffffe000200870:	00079863          	bnez	a5,ffffffe000200880 <buddy_alloc+0x30>
        nrpages = 1;
ffffffe000200874:	00100793          	li	a5,1
ffffffe000200878:	fcf43423          	sd	a5,-56(s0)
ffffffe00020087c:	0240006f          	j	ffffffe0002008a0 <buddy_alloc+0x50>
    else if (!IS_POWER_OF_2(nrpages))
ffffffe000200880:	fc843783          	ld	a5,-56(s0)
ffffffe000200884:	fff78713          	addi	a4,a5,-1
ffffffe000200888:	fc843783          	ld	a5,-56(s0)
ffffffe00020088c:	00f777b3          	and	a5,a4,a5
ffffffe000200890:	00078863          	beqz	a5,ffffffe0002008a0 <buddy_alloc+0x50>
        nrpages = fixsize(nrpages);
ffffffe000200894:	fc843503          	ld	a0,-56(s0)
ffffffe000200898:	bc9ff0ef          	jal	ffffffe000200460 <fixsize>
ffffffe00020089c:	fca43423          	sd	a0,-56(s0)

    if (buddy.bitmap[index] < nrpages)
ffffffe0002008a0:	0000d797          	auipc	a5,0xd
ffffffe0002008a4:	79878793          	addi	a5,a5,1944 # ffffffe00020e038 <buddy>
ffffffe0002008a8:	0087b703          	ld	a4,8(a5)
ffffffe0002008ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002008b0:	00379793          	slli	a5,a5,0x3
ffffffe0002008b4:	00f707b3          	add	a5,a4,a5
ffffffe0002008b8:	0007b783          	ld	a5,0(a5)
ffffffe0002008bc:	fc843703          	ld	a4,-56(s0)
ffffffe0002008c0:	00e7f663          	bgeu	a5,a4,ffffffe0002008cc <buddy_alloc+0x7c>
        return 0;
ffffffe0002008c4:	00000793          	li	a5,0
ffffffe0002008c8:	1480006f          	j	ffffffe000200a10 <buddy_alloc+0x1c0>

    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe0002008cc:	0000d797          	auipc	a5,0xd
ffffffe0002008d0:	76c78793          	addi	a5,a5,1900 # ffffffe00020e038 <buddy>
ffffffe0002008d4:	0007b783          	ld	a5,0(a5)
ffffffe0002008d8:	fef43023          	sd	a5,-32(s0)
ffffffe0002008dc:	05c0006f          	j	ffffffe000200938 <buddy_alloc+0xe8>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002008e0:	0000d797          	auipc	a5,0xd
ffffffe0002008e4:	75878793          	addi	a5,a5,1880 # ffffffe00020e038 <buddy>
ffffffe0002008e8:	0087b703          	ld	a4,8(a5)
ffffffe0002008ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002008f0:	00479793          	slli	a5,a5,0x4
ffffffe0002008f4:	00878793          	addi	a5,a5,8
ffffffe0002008f8:	00f707b3          	add	a5,a4,a5
ffffffe0002008fc:	0007b783          	ld	a5,0(a5)
ffffffe000200900:	fc843703          	ld	a4,-56(s0)
ffffffe000200904:	00e7ec63          	bltu	a5,a4,ffffffe00020091c <buddy_alloc+0xcc>
            index = LEFT_LEAF(index);
ffffffe000200908:	fe843783          	ld	a5,-24(s0)
ffffffe00020090c:	00179793          	slli	a5,a5,0x1
ffffffe000200910:	00178793          	addi	a5,a5,1
ffffffe000200914:	fef43423          	sd	a5,-24(s0)
ffffffe000200918:	0140006f          	j	ffffffe00020092c <buddy_alloc+0xdc>
        else
            index = RIGHT_LEAF(index);
ffffffe00020091c:	fe843783          	ld	a5,-24(s0)
ffffffe000200920:	00178793          	addi	a5,a5,1
ffffffe000200924:	00179793          	slli	a5,a5,0x1
ffffffe000200928:	fef43423          	sd	a5,-24(s0)
    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe00020092c:	fe043783          	ld	a5,-32(s0)
ffffffe000200930:	0017d793          	srli	a5,a5,0x1
ffffffe000200934:	fef43023          	sd	a5,-32(s0)
ffffffe000200938:	fe043703          	ld	a4,-32(s0)
ffffffe00020093c:	fc843783          	ld	a5,-56(s0)
ffffffe000200940:	faf710e3          	bne	a4,a5,ffffffe0002008e0 <buddy_alloc+0x90>
    }

    buddy.bitmap[index] = 0;
ffffffe000200944:	0000d797          	auipc	a5,0xd
ffffffe000200948:	6f478793          	addi	a5,a5,1780 # ffffffe00020e038 <buddy>
ffffffe00020094c:	0087b703          	ld	a4,8(a5)
ffffffe000200950:	fe843783          	ld	a5,-24(s0)
ffffffe000200954:	00379793          	slli	a5,a5,0x3
ffffffe000200958:	00f707b3          	add	a5,a4,a5
ffffffe00020095c:	0007b023          	sd	zero,0(a5)
    pfn = (index + 1) * node_size - buddy.size;
ffffffe000200960:	fe843783          	ld	a5,-24(s0)
ffffffe000200964:	00178713          	addi	a4,a5,1
ffffffe000200968:	fe043783          	ld	a5,-32(s0)
ffffffe00020096c:	02f70733          	mul	a4,a4,a5
ffffffe000200970:	0000d797          	auipc	a5,0xd
ffffffe000200974:	6c878793          	addi	a5,a5,1736 # ffffffe00020e038 <buddy>
ffffffe000200978:	0007b783          	ld	a5,0(a5)
ffffffe00020097c:	40f707b3          	sub	a5,a4,a5
ffffffe000200980:	fcf43c23          	sd	a5,-40(s0)

    while (index) {
ffffffe000200984:	0800006f          	j	ffffffe000200a04 <buddy_alloc+0x1b4>
        index = PARENT(index);
ffffffe000200988:	fe843783          	ld	a5,-24(s0)
ffffffe00020098c:	00178793          	addi	a5,a5,1
ffffffe000200990:	0017d793          	srli	a5,a5,0x1
ffffffe000200994:	fff78793          	addi	a5,a5,-1
ffffffe000200998:	fef43423          	sd	a5,-24(s0)
        buddy.bitmap[index] = 
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe00020099c:	0000d797          	auipc	a5,0xd
ffffffe0002009a0:	69c78793          	addi	a5,a5,1692 # ffffffe00020e038 <buddy>
ffffffe0002009a4:	0087b703          	ld	a4,8(a5)
ffffffe0002009a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002009ac:	00178793          	addi	a5,a5,1
ffffffe0002009b0:	00479793          	slli	a5,a5,0x4
ffffffe0002009b4:	00f707b3          	add	a5,a4,a5
ffffffe0002009b8:	0007b603          	ld	a2,0(a5)
ffffffe0002009bc:	0000d797          	auipc	a5,0xd
ffffffe0002009c0:	67c78793          	addi	a5,a5,1660 # ffffffe00020e038 <buddy>
ffffffe0002009c4:	0087b703          	ld	a4,8(a5)
ffffffe0002009c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002009cc:	00479793          	slli	a5,a5,0x4
ffffffe0002009d0:	00878793          	addi	a5,a5,8
ffffffe0002009d4:	00f707b3          	add	a5,a4,a5
ffffffe0002009d8:	0007b703          	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe0002009dc:	0000d797          	auipc	a5,0xd
ffffffe0002009e0:	65c78793          	addi	a5,a5,1628 # ffffffe00020e038 <buddy>
ffffffe0002009e4:	0087b683          	ld	a3,8(a5)
ffffffe0002009e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002009ec:	00379793          	slli	a5,a5,0x3
ffffffe0002009f0:	00f686b3          	add	a3,a3,a5
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe0002009f4:	00060793          	mv	a5,a2
ffffffe0002009f8:	00e7f463          	bgeu	a5,a4,ffffffe000200a00 <buddy_alloc+0x1b0>
ffffffe0002009fc:	00070793          	mv	a5,a4
        buddy.bitmap[index] = 
ffffffe000200a00:	00f6b023          	sd	a5,0(a3)
    while (index) {
ffffffe000200a04:	fe843783          	ld	a5,-24(s0)
ffffffe000200a08:	f80790e3          	bnez	a5,ffffffe000200988 <buddy_alloc+0x138>
    }
    
    return pfn;
ffffffe000200a0c:	fd843783          	ld	a5,-40(s0)
}
ffffffe000200a10:	00078513          	mv	a0,a5
ffffffe000200a14:	03813083          	ld	ra,56(sp)
ffffffe000200a18:	03013403          	ld	s0,48(sp)
ffffffe000200a1c:	04010113          	addi	sp,sp,64
ffffffe000200a20:	00008067          	ret

ffffffe000200a24 <alloc_pages>:


void *alloc_pages(uint64_t nrpages) {
ffffffe000200a24:	fd010113          	addi	sp,sp,-48
ffffffe000200a28:	02113423          	sd	ra,40(sp)
ffffffe000200a2c:	02813023          	sd	s0,32(sp)
ffffffe000200a30:	03010413          	addi	s0,sp,48
ffffffe000200a34:	fca43c23          	sd	a0,-40(s0)
    uint64_t pfn = buddy_alloc(nrpages);
ffffffe000200a38:	fd843503          	ld	a0,-40(s0)
ffffffe000200a3c:	e15ff0ef          	jal	ffffffe000200850 <buddy_alloc>
ffffffe000200a40:	fea43423          	sd	a0,-24(s0)
    if (pfn == 0)
ffffffe000200a44:	fe843783          	ld	a5,-24(s0)
ffffffe000200a48:	00079663          	bnez	a5,ffffffe000200a54 <alloc_pages+0x30>
        return 0;
ffffffe000200a4c:	00000793          	li	a5,0
ffffffe000200a50:	0180006f          	j	ffffffe000200a68 <alloc_pages+0x44>
    return (void *)(PA2VA(PFN2PHYS(pfn)));
ffffffe000200a54:	fe843783          	ld	a5,-24(s0)
ffffffe000200a58:	00c79713          	slli	a4,a5,0xc
ffffffe000200a5c:	fff00793          	li	a5,-1
ffffffe000200a60:	02579793          	slli	a5,a5,0x25
ffffffe000200a64:	00f707b3          	add	a5,a4,a5
}
ffffffe000200a68:	00078513          	mv	a0,a5
ffffffe000200a6c:	02813083          	ld	ra,40(sp)
ffffffe000200a70:	02013403          	ld	s0,32(sp)
ffffffe000200a74:	03010113          	addi	sp,sp,48
ffffffe000200a78:	00008067          	ret

ffffffe000200a7c <alloc_page>:

void *alloc_page() {
ffffffe000200a7c:	ff010113          	addi	sp,sp,-16
ffffffe000200a80:	00113423          	sd	ra,8(sp)
ffffffe000200a84:	00813023          	sd	s0,0(sp)
ffffffe000200a88:	01010413          	addi	s0,sp,16
    return alloc_pages(1);
ffffffe000200a8c:	00100513          	li	a0,1
ffffffe000200a90:	f95ff0ef          	jal	ffffffe000200a24 <alloc_pages>
ffffffe000200a94:	00050793          	mv	a5,a0
}
ffffffe000200a98:	00078513          	mv	a0,a5
ffffffe000200a9c:	00813083          	ld	ra,8(sp)
ffffffe000200aa0:	00013403          	ld	s0,0(sp)
ffffffe000200aa4:	01010113          	addi	sp,sp,16
ffffffe000200aa8:	00008067          	ret

ffffffe000200aac <free_pages>:

void free_pages(void *va) {
ffffffe000200aac:	fe010113          	addi	sp,sp,-32
ffffffe000200ab0:	00113c23          	sd	ra,24(sp)
ffffffe000200ab4:	00813823          	sd	s0,16(sp)
ffffffe000200ab8:	02010413          	addi	s0,sp,32
ffffffe000200abc:	fea43423          	sd	a0,-24(s0)
    buddy_free(PHYS2PFN(VA2PA((uint64_t)va)));
ffffffe000200ac0:	fe843703          	ld	a4,-24(s0)
ffffffe000200ac4:	00100793          	li	a5,1
ffffffe000200ac8:	02579793          	slli	a5,a5,0x25
ffffffe000200acc:	00f707b3          	add	a5,a4,a5
ffffffe000200ad0:	00c7d793          	srli	a5,a5,0xc
ffffffe000200ad4:	00078513          	mv	a0,a5
ffffffe000200ad8:	be1ff0ef          	jal	ffffffe0002006b8 <buddy_free>
}
ffffffe000200adc:	00000013          	nop
ffffffe000200ae0:	01813083          	ld	ra,24(sp)
ffffffe000200ae4:	01013403          	ld	s0,16(sp)
ffffffe000200ae8:	02010113          	addi	sp,sp,32
ffffffe000200aec:	00008067          	ret

ffffffe000200af0 <kalloc>:

void *kalloc() {
ffffffe000200af0:	ff010113          	addi	sp,sp,-16
ffffffe000200af4:	00113423          	sd	ra,8(sp)
ffffffe000200af8:	00813023          	sd	s0,0(sp)
ffffffe000200afc:	01010413          	addi	s0,sp,16
    // r = kmem.freelist;
    // kmem.freelist = r->next;
    
    // memset((void *)r, 0x0, PGSIZE);
    // return (void *)r;
    return alloc_page();
ffffffe000200b00:	f7dff0ef          	jal	ffffffe000200a7c <alloc_page>
ffffffe000200b04:	00050793          	mv	a5,a0
}
ffffffe000200b08:	00078513          	mv	a0,a5
ffffffe000200b0c:	00813083          	ld	ra,8(sp)
ffffffe000200b10:	00013403          	ld	s0,0(sp)
ffffffe000200b14:	01010113          	addi	sp,sp,16
ffffffe000200b18:	00008067          	ret

ffffffe000200b1c <kfree>:

void kfree(void *addr) {
ffffffe000200b1c:	fe010113          	addi	sp,sp,-32
ffffffe000200b20:	00113c23          	sd	ra,24(sp)
ffffffe000200b24:	00813823          	sd	s0,16(sp)
ffffffe000200b28:	02010413          	addi	s0,sp,32
ffffffe000200b2c:	fea43423          	sd	a0,-24(s0)
    // memset(addr, 0x0, (uint64_t)PGSIZE);

    // r = (struct run *)addr;
    // r->next = kmem.freelist;
    // kmem.freelist = r;
    free_pages(addr);
ffffffe000200b30:	fe843503          	ld	a0,-24(s0)
ffffffe000200b34:	f79ff0ef          	jal	ffffffe000200aac <free_pages>

    return;
ffffffe000200b38:	00000013          	nop
}
ffffffe000200b3c:	01813083          	ld	ra,24(sp)
ffffffe000200b40:	01013403          	ld	s0,16(sp)
ffffffe000200b44:	02010113          	addi	sp,sp,32
ffffffe000200b48:	00008067          	ret

ffffffe000200b4c <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe000200b4c:	fd010113          	addi	sp,sp,-48
ffffffe000200b50:	02113423          	sd	ra,40(sp)
ffffffe000200b54:	02813023          	sd	s0,32(sp)
ffffffe000200b58:	03010413          	addi	s0,sp,48
ffffffe000200b5c:	fca43c23          	sd	a0,-40(s0)
ffffffe000200b60:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe000200b64:	fd843703          	ld	a4,-40(s0)
ffffffe000200b68:	000017b7          	lui	a5,0x1
ffffffe000200b6c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200b70:	00f70733          	add	a4,a4,a5
ffffffe000200b74:	fffff7b7          	lui	a5,0xfffff
ffffffe000200b78:	00f777b3          	and	a5,a4,a5
ffffffe000200b7c:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200b80:	01c0006f          	j	ffffffe000200b9c <kfreerange+0x50>
        kfree((void *)addr);
ffffffe000200b84:	fe843503          	ld	a0,-24(s0)
ffffffe000200b88:	f95ff0ef          	jal	ffffffe000200b1c <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200b8c:	fe843703          	ld	a4,-24(s0)
ffffffe000200b90:	000017b7          	lui	a5,0x1
ffffffe000200b94:	00f707b3          	add	a5,a4,a5
ffffffe000200b98:	fef43423          	sd	a5,-24(s0)
ffffffe000200b9c:	fe843703          	ld	a4,-24(s0)
ffffffe000200ba0:	000017b7          	lui	a5,0x1
ffffffe000200ba4:	00f70733          	add	a4,a4,a5
ffffffe000200ba8:	fd043783          	ld	a5,-48(s0)
ffffffe000200bac:	fce7fce3          	bgeu	a5,a4,ffffffe000200b84 <kfreerange+0x38>
    }
}
ffffffe000200bb0:	00000013          	nop
ffffffe000200bb4:	00000013          	nop
ffffffe000200bb8:	02813083          	ld	ra,40(sp)
ffffffe000200bbc:	02013403          	ld	s0,32(sp)
ffffffe000200bc0:	03010113          	addi	sp,sp,48
ffffffe000200bc4:	00008067          	ret

ffffffe000200bc8 <mm_init>:

void mm_init(void) {
ffffffe000200bc8:	ff010113          	addi	sp,sp,-16
ffffffe000200bcc:	00113423          	sd	ra,8(sp)
ffffffe000200bd0:	00813023          	sd	s0,0(sp)
ffffffe000200bd4:	01010413          	addi	s0,sp,16
    // kfreerange(_ekernel, (char *)PHY_END+PA2VA_OFFSET);
    buddy_init();
ffffffe000200bd8:	935ff0ef          	jal	ffffffe00020050c <buddy_init>
    printk("...mm_init done!\n");
ffffffe000200bdc:	00006517          	auipc	a0,0x6
ffffffe000200be0:	48c50513          	addi	a0,a0,1164 # ffffffe000207068 <_srodata+0x68>
ffffffe000200be4:	378030ef          	jal	ffffffe000203f5c <printk>
}
ffffffe000200be8:	00000013          	nop
ffffffe000200bec:	00813083          	ld	ra,8(sp)
ffffffe000200bf0:	00013403          	ld	s0,0(sp)
ffffffe000200bf4:	01010113          	addi	sp,sp,16
ffffffe000200bf8:	00008067          	ret

ffffffe000200bfc <r_sstatus>:
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

static inline uint64_t r_sstatus() {
ffffffe000200bfc:	fe010113          	addi	sp,sp,-32
ffffffe000200c00:	00813c23          	sd	s0,24(sp)
ffffffe000200c04:	02010413          	addi	s0,sp,32
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
ffffffe000200c08:	100027f3          	csrr	a5,sstatus
ffffffe000200c0c:	fef43423          	sd	a5,-24(s0)
    return x;
ffffffe000200c10:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200c14:	00078513          	mv	a0,a5
ffffffe000200c18:	01813403          	ld	s0,24(sp)
ffffffe000200c1c:	02010113          	addi	sp,sp,32
ffffffe000200c20:	00008067          	ret

ffffffe000200c24 <load_program>:
 * @task: 目标进程的 task_struct
 *
 * 从 _sramdisk 读取 ELF 文件，解析 Program Headers，
 * 将所有 PT_LOAD 类型的 segment 加载到用户空间
 */
void load_program(struct task_struct *task) {
ffffffe000200c24:	f8010113          	addi	sp,sp,-128
ffffffe000200c28:	06113c23          	sd	ra,120(sp)
ffffffe000200c2c:	06813823          	sd	s0,112(sp)
ffffffe000200c30:	08010413          	addi	s0,sp,128
ffffffe000200c34:	f8a43423          	sd	a0,-120(s0)
    Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200c38:	00009797          	auipc	a5,0x9
ffffffe000200c3c:	3c878793          	addi	a5,a5,968 # ffffffe00020a000 <_sramdisk>
ffffffe000200c40:	fcf43c23          	sd	a5,-40(s0)

    // 验证 ELF magic number
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
ffffffe000200c44:	fd843783          	ld	a5,-40(s0)
ffffffe000200c48:	0007c783          	lbu	a5,0(a5)
ffffffe000200c4c:	00078713          	mv	a4,a5
ffffffe000200c50:	07f00793          	li	a5,127
ffffffe000200c54:	04f71063          	bne	a4,a5,ffffffe000200c94 <load_program+0x70>
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
ffffffe000200c58:	fd843783          	ld	a5,-40(s0)
ffffffe000200c5c:	0017c783          	lbu	a5,1(a5)
    if (ehdr->e_ident[EI_MAG0] != ELFMAG0 ||
ffffffe000200c60:	00078713          	mv	a4,a5
ffffffe000200c64:	04500793          	li	a5,69
ffffffe000200c68:	02f71663          	bne	a4,a5,ffffffe000200c94 <load_program+0x70>
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
ffffffe000200c6c:	fd843783          	ld	a5,-40(s0)
ffffffe000200c70:	0027c783          	lbu	a5,2(a5)
        ehdr->e_ident[EI_MAG1] != ELFMAG1 ||
ffffffe000200c74:	00078713          	mv	a4,a5
ffffffe000200c78:	04c00793          	li	a5,76
ffffffe000200c7c:	00f71c63          	bne	a4,a5,ffffffe000200c94 <load_program+0x70>
        ehdr->e_ident[EI_MAG3] != ELFMAG3) {
ffffffe000200c80:	fd843783          	ld	a5,-40(s0)
ffffffe000200c84:	0037c783          	lbu	a5,3(a5)
        ehdr->e_ident[EI_MAG2] != ELFMAG2 ||
ffffffe000200c88:	00078713          	mv	a4,a5
ffffffe000200c8c:	04600793          	li	a5,70
ffffffe000200c90:	00f70a63          	beq	a4,a5,ffffffe000200ca4 <load_program+0x80>
        printk("[load_program] Invalid ELF file!\n");
ffffffe000200c94:	00006517          	auipc	a0,0x6
ffffffe000200c98:	3ec50513          	addi	a0,a0,1004 # ffffffe000207080 <_srodata+0x80>
ffffffe000200c9c:	2c0030ef          	jal	ffffffe000203f5c <printk>
        return;
ffffffe000200ca0:	1f80006f          	j	ffffffe000200e98 <load_program+0x274>
    }

    // 获取 Program Header 数组
    Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200ca4:	fd843783          	ld	a5,-40(s0)
ffffffe000200ca8:	0207b703          	ld	a4,32(a5)
ffffffe000200cac:	00009797          	auipc	a5,0x9
ffffffe000200cb0:	35478793          	addi	a5,a5,852 # ffffffe00020a000 <_sramdisk>
ffffffe000200cb4:	00f707b3          	add	a5,a4,a5
ffffffe000200cb8:	fcf43823          	sd	a5,-48(s0)

    // 遍历所有 Program Headers
    for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200cbc:	fe042623          	sw	zero,-20(s0)
ffffffe000200cc0:	1b00006f          	j	ffffffe000200e70 <load_program+0x24c>
        Elf64_Phdr *phdr = &phdrs[i];
ffffffe000200cc4:	fec42703          	lw	a4,-20(s0)
ffffffe000200cc8:	00070793          	mv	a5,a4
ffffffe000200ccc:	00379793          	slli	a5,a5,0x3
ffffffe000200cd0:	40e787b3          	sub	a5,a5,a4
ffffffe000200cd4:	00379793          	slli	a5,a5,0x3
ffffffe000200cd8:	00078713          	mv	a4,a5
ffffffe000200cdc:	fd043783          	ld	a5,-48(s0)
ffffffe000200ce0:	00e787b3          	add	a5,a5,a4
ffffffe000200ce4:	fcf43423          	sd	a5,-56(s0)

        // 只加载 PT_LOAD 类型的 segment
        if (phdr->p_type == PT_LOAD) {
ffffffe000200ce8:	fc843783          	ld	a5,-56(s0)
ffffffe000200cec:	0007a783          	lw	a5,0(a5)
ffffffe000200cf0:	00078713          	mv	a4,a5
ffffffe000200cf4:	00100793          	li	a5,1
ffffffe000200cf8:	16f71663          	bne	a4,a5,ffffffe000200e64 <load_program+0x240>
            // 计算需要的页数（按 p_memsz，因为内存中可能比文件中大）
            // p_vaddr 可能不是页对齐的，需要向下对齐到页边界
            uint64_t va_start = phdr->p_vaddr;
ffffffe000200cfc:	fc843783          	ld	a5,-56(s0)
ffffffe000200d00:	0107b783          	ld	a5,16(a5)
ffffffe000200d04:	fcf43023          	sd	a5,-64(s0)
            uint64_t va_end = phdr->p_vaddr + phdr->p_memsz;
ffffffe000200d08:	fc843783          	ld	a5,-56(s0)
ffffffe000200d0c:	0107b703          	ld	a4,16(a5)
ffffffe000200d10:	fc843783          	ld	a5,-56(s0)
ffffffe000200d14:	0287b783          	ld	a5,40(a5)
ffffffe000200d18:	00f707b3          	add	a5,a4,a5
ffffffe000200d1c:	faf43c23          	sd	a5,-72(s0)
            uint64_t va_start_aligned = PGROUNDDOWN(va_start);
ffffffe000200d20:	fc043703          	ld	a4,-64(s0)
ffffffe000200d24:	fffff7b7          	lui	a5,0xfffff
ffffffe000200d28:	00f777b3          	and	a5,a4,a5
ffffffe000200d2c:	faf43823          	sd	a5,-80(s0)
            uint64_t va_end_aligned = PGROUNDUP(va_end);
ffffffe000200d30:	fb843703          	ld	a4,-72(s0)
ffffffe000200d34:	000017b7          	lui	a5,0x1
ffffffe000200d38:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200d3c:	00f70733          	add	a4,a4,a5
ffffffe000200d40:	fffff7b7          	lui	a5,0xfffff
ffffffe000200d44:	00f777b3          	and	a5,a4,a5
ffffffe000200d48:	faf43423          	sd	a5,-88(s0)
            uint64_t segment_pages = (va_end_aligned - va_start_aligned) / PGSIZE;
ffffffe000200d4c:	fa843703          	ld	a4,-88(s0)
ffffffe000200d50:	fb043783          	ld	a5,-80(s0)
ffffffe000200d54:	40f707b3          	sub	a5,a4,a5
ffffffe000200d58:	00c7d793          	srli	a5,a5,0xc
ffffffe000200d5c:	faf43023          	sd	a5,-96(s0)

            // 分配物理页
            void *segment_mem = alloc_pages(segment_pages);
ffffffe000200d60:	fa043503          	ld	a0,-96(s0)
ffffffe000200d64:	cc1ff0ef          	jal	ffffffe000200a24 <alloc_pages>
ffffffe000200d68:	f8a43c23          	sd	a0,-104(s0)

            // 清零整个分配的内存
            memset(segment_mem, 0, segment_pages * PGSIZE);
ffffffe000200d6c:	fa043783          	ld	a5,-96(s0)
ffffffe000200d70:	00c79793          	slli	a5,a5,0xc
ffffffe000200d74:	00078613          	mv	a2,a5
ffffffe000200d78:	00000593          	li	a1,0
ffffffe000200d7c:	f9843503          	ld	a0,-104(s0)
ffffffe000200d80:	2fc030ef          	jal	ffffffe00020407c <memset>

            // 计算在页内的偏移
            uint64_t offset_in_page = va_start - va_start_aligned;
ffffffe000200d84:	fc043703          	ld	a4,-64(s0)
ffffffe000200d88:	fb043783          	ld	a5,-80(s0)
ffffffe000200d8c:	40f707b3          	sub	a5,a4,a5
ffffffe000200d90:	f8f43823          	sd	a5,-112(s0)

            // 从 ELF 文件中拷贝数据到分配的内存
            // 注意：只拷贝 p_filesz 大小的数据，剩余部分（.bss）已经被 memset 清零
            memcpy((char*)segment_mem + offset_in_page,
ffffffe000200d94:	f9843703          	ld	a4,-104(s0)
ffffffe000200d98:	f9043783          	ld	a5,-112(s0)
ffffffe000200d9c:	00f706b3          	add	a3,a4,a5
                   _sramdisk + phdr->p_offset,
ffffffe000200da0:	fc843783          	ld	a5,-56(s0)
ffffffe000200da4:	0087b703          	ld	a4,8(a5) # fffffffffffff008 <VM_END+0xfffff008>
            memcpy((char*)segment_mem + offset_in_page,
ffffffe000200da8:	00009797          	auipc	a5,0x9
ffffffe000200dac:	25878793          	addi	a5,a5,600 # ffffffe00020a000 <_sramdisk>
ffffffe000200db0:	00f70733          	add	a4,a4,a5
ffffffe000200db4:	fc843783          	ld	a5,-56(s0)
ffffffe000200db8:	0207b783          	ld	a5,32(a5)
ffffffe000200dbc:	00078613          	mv	a2,a5
ffffffe000200dc0:	00070593          	mv	a1,a4
ffffffe000200dc4:	00068513          	mv	a0,a3
ffffffe000200dc8:	324030ef          	jal	ffffffe0002040ec <memcpy>
                   phdr->p_filesz);

            // 设置权限标志
            uint64_t perm = PTE_V | PTE_U;  // Valid + User
ffffffe000200dcc:	01100793          	li	a5,17
ffffffe000200dd0:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_R) perm |= PTE_R;  // Readable
ffffffe000200dd4:	fc843783          	ld	a5,-56(s0)
ffffffe000200dd8:	0047a783          	lw	a5,4(a5)
ffffffe000200ddc:	0047f793          	andi	a5,a5,4
ffffffe000200de0:	0007879b          	sext.w	a5,a5
ffffffe000200de4:	00078863          	beqz	a5,ffffffe000200df4 <load_program+0x1d0>
ffffffe000200de8:	fe043783          	ld	a5,-32(s0)
ffffffe000200dec:	0027e793          	ori	a5,a5,2
ffffffe000200df0:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_W) perm |= PTE_W;  // Writable
ffffffe000200df4:	fc843783          	ld	a5,-56(s0)
ffffffe000200df8:	0047a783          	lw	a5,4(a5)
ffffffe000200dfc:	0027f793          	andi	a5,a5,2
ffffffe000200e00:	0007879b          	sext.w	a5,a5
ffffffe000200e04:	00078863          	beqz	a5,ffffffe000200e14 <load_program+0x1f0>
ffffffe000200e08:	fe043783          	ld	a5,-32(s0)
ffffffe000200e0c:	0047e793          	ori	a5,a5,4
ffffffe000200e10:	fef43023          	sd	a5,-32(s0)
            if (phdr->p_flags & PF_X) perm |= PTE_X;  // Executable
ffffffe000200e14:	fc843783          	ld	a5,-56(s0)
ffffffe000200e18:	0047a783          	lw	a5,4(a5)
ffffffe000200e1c:	0017f793          	andi	a5,a5,1
ffffffe000200e20:	0007879b          	sext.w	a5,a5
ffffffe000200e24:	00078863          	beqz	a5,ffffffe000200e34 <load_program+0x210>
ffffffe000200e28:	fe043783          	ld	a5,-32(s0)
ffffffe000200e2c:	0087e793          	ori	a5,a5,8
ffffffe000200e30:	fef43023          	sd	a5,-32(s0)

            // 建立虚拟地址到物理地址的映射
            create_mapping(task->pgd,
ffffffe000200e34:	f8843783          	ld	a5,-120(s0)
ffffffe000200e38:	0a87b503          	ld	a0,168(a5)
                          va_start_aligned,
                          (uint64_t)segment_mem - PA2VA_OFFSET,  // 物理地址
ffffffe000200e3c:	f9843703          	ld	a4,-104(s0)
            create_mapping(task->pgd,
ffffffe000200e40:	04100793          	li	a5,65
ffffffe000200e44:	01f79793          	slli	a5,a5,0x1f
ffffffe000200e48:	00f70633          	add	a2,a4,a5
ffffffe000200e4c:	fa043783          	ld	a5,-96(s0)
ffffffe000200e50:	00c79793          	slli	a5,a5,0xc
ffffffe000200e54:	fe043703          	ld	a4,-32(s0)
ffffffe000200e58:	00078693          	mv	a3,a5
ffffffe000200e5c:	fb043583          	ld	a1,-80(s0)
ffffffe000200e60:	595010ef          	jal	ffffffe000202bf4 <create_mapping>
    for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200e64:	fec42783          	lw	a5,-20(s0)
ffffffe000200e68:	0017879b          	addiw	a5,a5,1
ffffffe000200e6c:	fef42623          	sw	a5,-20(s0)
ffffffe000200e70:	fd843783          	ld	a5,-40(s0)
ffffffe000200e74:	0387d783          	lhu	a5,56(a5)
ffffffe000200e78:	0007871b          	sext.w	a4,a5
ffffffe000200e7c:	fec42783          	lw	a5,-20(s0)
ffffffe000200e80:	0007879b          	sext.w	a5,a5
ffffffe000200e84:	e4e7c0e3          	blt	a5,a4,ffffffe000200cc4 <load_program+0xa0>
                          perm);
        }
    }

    // 设置程序入口点
    task->thread.sepc = ehdr->e_entry;
ffffffe000200e88:	fd843783          	ld	a5,-40(s0)
ffffffe000200e8c:	0187b703          	ld	a4,24(a5)
ffffffe000200e90:	f8843783          	ld	a5,-120(s0)
ffffffe000200e94:	08e7b823          	sd	a4,144(a5)
}
ffffffe000200e98:	07813083          	ld	ra,120(sp)
ffffffe000200e9c:	07013403          	ld	s0,112(sp)
ffffffe000200ea0:	08010113          	addi	sp,sp,128
ffffffe000200ea4:	00008067          	ret

ffffffe000200ea8 <task_init>:

void task_init() {
ffffffe000200ea8:	f9010113          	addi	sp,sp,-112
ffffffe000200eac:	06113423          	sd	ra,104(sp)
ffffffe000200eb0:	06813023          	sd	s0,96(sp)
ffffffe000200eb4:	04913c23          	sd	s1,88(sp)
ffffffe000200eb8:	07010413          	addi	s0,sp,112
    srand(2024);
ffffffe000200ebc:	7e800513          	li	a0,2024
ffffffe000200ec0:	11c030ef          	jal	ffffffe000203fdc <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
ffffffe000200ec4:	c2dff0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000200ec8:	00050713          	mv	a4,a0
ffffffe000200ecc:	0000d797          	auipc	a5,0xd
ffffffe000200ed0:	13c78793          	addi	a5,a5,316 # ffffffe00020e008 <idle>
ffffffe000200ed4:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
ffffffe000200ed8:	0000d797          	auipc	a5,0xd
ffffffe000200edc:	13078793          	addi	a5,a5,304 # ffffffe00020e008 <idle>
ffffffe000200ee0:	0007b783          	ld	a5,0(a5)
ffffffe000200ee4:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe000200ee8:	0000d797          	auipc	a5,0xd
ffffffe000200eec:	12078793          	addi	a5,a5,288 # ffffffe00020e008 <idle>
ffffffe000200ef0:	0007b783          	ld	a5,0(a5)
ffffffe000200ef4:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200ef8:	0000d797          	auipc	a5,0xd
ffffffe000200efc:	11078793          	addi	a5,a5,272 # ffffffe00020e008 <idle>
ffffffe000200f00:	0007b783          	ld	a5,0(a5)
ffffffe000200f04:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe000200f08:	0000d797          	auipc	a5,0xd
ffffffe000200f0c:	10078793          	addi	a5,a5,256 # ffffffe00020e008 <idle>
ffffffe000200f10:	0007b783          	ld	a5,0(a5)
ffffffe000200f14:	0007bc23          	sd	zero,24(a5)
    current = idle;
ffffffe000200f18:	0000d797          	auipc	a5,0xd
ffffffe000200f1c:	0f078793          	addi	a5,a5,240 # ffffffe00020e008 <idle>
ffffffe000200f20:	0007b703          	ld	a4,0(a5)
ffffffe000200f24:	0000d797          	auipc	a5,0xd
ffffffe000200f28:	0ec78793          	addi	a5,a5,236 # ffffffe00020e010 <current>
ffffffe000200f2c:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200f30:	0000d797          	auipc	a5,0xd
ffffffe000200f34:	0d878793          	addi	a5,a5,216 # ffffffe00020e008 <idle>
ffffffe000200f38:	0007b703          	ld	a4,0(a5)
ffffffe000200f3c:	0000d797          	auipc	a5,0xd
ffffffe000200f40:	10c78793          	addi	a5,a5,268 # ffffffe00020e048 <task>
ffffffe000200f44:	00e7b023          	sd	a4,0(a5)

    //printk(RED"There are %d tasks now.\n" RESET, nr_tasks);

    for(int i = 1; i < nr_tasks; i++){
ffffffe000200f48:	00100793          	li	a5,1
ffffffe000200f4c:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200f50:	4240006f          	j	ffffffe000201374 <task_init+0x4cc>
        task[i] = (struct task_struct*)kalloc();
ffffffe000200f54:	b9dff0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000200f58:	00050693          	mv	a3,a0
ffffffe000200f5c:	0000d717          	auipc	a4,0xd
ffffffe000200f60:	0ec70713          	addi	a4,a4,236 # ffffffe00020e048 <task>
ffffffe000200f64:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f68:	00379793          	slli	a5,a5,0x3
ffffffe000200f6c:	00f707b3          	add	a5,a4,a5
ffffffe000200f70:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe000200f74:	0000d717          	auipc	a4,0xd
ffffffe000200f78:	0d470713          	addi	a4,a4,212 # ffffffe00020e048 <task>
ffffffe000200f7c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f80:	00379793          	slli	a5,a5,0x3
ffffffe000200f84:	00f707b3          	add	a5,a4,a5
ffffffe000200f88:	0007b783          	ld	a5,0(a5)
ffffffe000200f8c:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe000200f90:	0000d717          	auipc	a4,0xd
ffffffe000200f94:	0b870713          	addi	a4,a4,184 # ffffffe00020e048 <task>
ffffffe000200f98:	fdc42783          	lw	a5,-36(s0)
ffffffe000200f9c:	00379793          	slli	a5,a5,0x3
ffffffe000200fa0:	00f707b3          	add	a5,a4,a5
ffffffe000200fa4:	0007b783          	ld	a5,0(a5)
ffffffe000200fa8:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000200fac:	074030ef          	jal	ffffffe000204020 <rand>
ffffffe000200fb0:	00050793          	mv	a5,a0
ffffffe000200fb4:	00078713          	mv	a4,a5
ffffffe000200fb8:	00a00793          	li	a5,10
ffffffe000200fbc:	02f767bb          	remw	a5,a4,a5
ffffffe000200fc0:	0007879b          	sext.w	a5,a5
ffffffe000200fc4:	0017879b          	addiw	a5,a5,1
ffffffe000200fc8:	0007869b          	sext.w	a3,a5
ffffffe000200fcc:	0000d717          	auipc	a4,0xd
ffffffe000200fd0:	07c70713          	addi	a4,a4,124 # ffffffe00020e048 <task>
ffffffe000200fd4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200fd8:	00379793          	slli	a5,a5,0x3
ffffffe000200fdc:	00f707b3          	add	a5,a4,a5
ffffffe000200fe0:	0007b783          	ld	a5,0(a5)
ffffffe000200fe4:	00068713          	mv	a4,a3
ffffffe000200fe8:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe000200fec:	0000d717          	auipc	a4,0xd
ffffffe000200ff0:	05c70713          	addi	a4,a4,92 # ffffffe00020e048 <task>
ffffffe000200ff4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200ff8:	00379793          	slli	a5,a5,0x3
ffffffe000200ffc:	00f707b3          	add	a5,a4,a5
ffffffe000201000:	0007b783          	ld	a5,0(a5)
ffffffe000201004:	fdc42703          	lw	a4,-36(s0)
ffffffe000201008:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
ffffffe00020100c:	0000d717          	auipc	a4,0xd
ffffffe000201010:	03c70713          	addi	a4,a4,60 # ffffffe00020e048 <task>
ffffffe000201014:	fdc42783          	lw	a5,-36(s0)
ffffffe000201018:	00379793          	slli	a5,a5,0x3
ffffffe00020101c:	00f707b3          	add	a5,a4,a5
ffffffe000201020:	0007b783          	ld	a5,0(a5)
ffffffe000201024:	fffff717          	auipc	a4,0xfffff
ffffffe000201028:	1c870713          	addi	a4,a4,456 # ffffffe0002001ec <__dummy>
ffffffe00020102c:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000201030:	0000d717          	auipc	a4,0xd
ffffffe000201034:	01870713          	addi	a4,a4,24 # ffffffe00020e048 <task>
ffffffe000201038:	fdc42783          	lw	a5,-36(s0)
ffffffe00020103c:	00379793          	slli	a5,a5,0x3
ffffffe000201040:	00f707b3          	add	a5,a4,a5
ffffffe000201044:	0007b783          	ld	a5,0(a5)
ffffffe000201048:	00078693          	mv	a3,a5
ffffffe00020104c:	0000d717          	auipc	a4,0xd
ffffffe000201050:	ffc70713          	addi	a4,a4,-4 # ffffffe00020e048 <task>
ffffffe000201054:	fdc42783          	lw	a5,-36(s0)
ffffffe000201058:	00379793          	slli	a5,a5,0x3
ffffffe00020105c:	00f707b3          	add	a5,a4,a5
ffffffe000201060:	0007b783          	ld	a5,0(a5)
ffffffe000201064:	00001737          	lui	a4,0x1
ffffffe000201068:	00e68733          	add	a4,a3,a4
ffffffe00020106c:	02e7b423          	sd	a4,40(a5)

        // 1. 初始化 sstatus, sscratch (sepc 将在 load_program 中设置)
        task[i]->thread.sscratch = USER_END;  // 用户态栈指针
ffffffe000201070:	0000d717          	auipc	a4,0xd
ffffffe000201074:	fd870713          	addi	a4,a4,-40 # ffffffe00020e048 <task>
ffffffe000201078:	fdc42783          	lw	a5,-36(s0)
ffffffe00020107c:	00379793          	slli	a5,a5,0x3
ffffffe000201080:	00f707b3          	add	a5,a4,a5
ffffffe000201084:	0007b783          	ld	a5,0(a5)
ffffffe000201088:	00100713          	li	a4,1
ffffffe00020108c:	02671713          	slli	a4,a4,0x26
ffffffe000201090:	0ae7b023          	sd	a4,160(a5)

        // 配置 sstatus: SPP=0 (返回U-Mode), SUM=1 (S-Mode可访问User页面)
        uint64_t status = r_sstatus();
ffffffe000201094:	b69ff0ef          	jal	ffffffe000200bfc <r_sstatus>
ffffffe000201098:	fca43423          	sd	a0,-56(s0)
        status = status & ~SSTATUS_SPP;  // SPP = 0，sret 返回 U-Mode
ffffffe00020109c:	fc843783          	ld	a5,-56(s0)
ffffffe0002010a0:	eff7f793          	andi	a5,a5,-257
ffffffe0002010a4:	fcf43423          	sd	a5,-56(s0)
        status = status | SSTATUS_SUM;   // SUM = 1，允许 S-Mode 访问用户页面
ffffffe0002010a8:	fc843703          	ld	a4,-56(s0)
ffffffe0002010ac:	000407b7          	lui	a5,0x40
ffffffe0002010b0:	00f767b3          	or	a5,a4,a5
ffffffe0002010b4:	fcf43423          	sd	a5,-56(s0)
        task[i]->thread.sstatus = status;
ffffffe0002010b8:	0000d717          	auipc	a4,0xd
ffffffe0002010bc:	f9070713          	addi	a4,a4,-112 # ffffffe00020e048 <task>
ffffffe0002010c0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010c4:	00379793          	slli	a5,a5,0x3
ffffffe0002010c8:	00f707b3          	add	a5,a4,a5
ffffffe0002010cc:	0007b783          	ld	a5,0(a5) # 40000 <PGSIZE+0x3f000>
ffffffe0002010d0:	fc843703          	ld	a4,-56(s0)
ffffffe0002010d4:	08e7bc23          	sd	a4,152(a5)

        // 2. 创建进程独立页表
        task[i]->pgd = (uint64_t*)kalloc();
ffffffe0002010d8:	0000d717          	auipc	a4,0xd
ffffffe0002010dc:	f7070713          	addi	a4,a4,-144 # ffffffe00020e048 <task>
ffffffe0002010e0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002010e4:	00379793          	slli	a5,a5,0x3
ffffffe0002010e8:	00f707b3          	add	a5,a4,a5
ffffffe0002010ec:	0007b483          	ld	s1,0(a5)
ffffffe0002010f0:	a01ff0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe0002010f4:	00050793          	mv	a5,a0
ffffffe0002010f8:	0af4b423          	sd	a5,168(s1)
        memcpy(task[i]->pgd, swapper_pg_dir, PGSIZE);  // 复制内核页表
ffffffe0002010fc:	0000d717          	auipc	a4,0xd
ffffffe000201100:	f4c70713          	addi	a4,a4,-180 # ffffffe00020e048 <task>
ffffffe000201104:	fdc42783          	lw	a5,-36(s0)
ffffffe000201108:	00379793          	slli	a5,a5,0x3
ffffffe00020110c:	00f707b3          	add	a5,a4,a5
ffffffe000201110:	0007b783          	ld	a5,0(a5)
ffffffe000201114:	0a87b783          	ld	a5,168(a5)
ffffffe000201118:	00001637          	lui	a2,0x1
ffffffe00020111c:	0000f597          	auipc	a1,0xf
ffffffe000201120:	ee458593          	addi	a1,a1,-284 # ffffffe000210000 <swapper_pg_dir>
ffffffe000201124:	00078513          	mv	a0,a5
ffffffe000201128:	7c5020ef          	jal	ffffffe0002040ec <memcpy>

        // 初始化mm_struct
        task[i]->mm.mmap = NULL;
ffffffe00020112c:	0000d717          	auipc	a4,0xd
ffffffe000201130:	f1c70713          	addi	a4,a4,-228 # ffffffe00020e048 <task>
ffffffe000201134:	fdc42783          	lw	a5,-36(s0)
ffffffe000201138:	00379793          	slli	a5,a5,0x3
ffffffe00020113c:	00f707b3          	add	a5,a4,a5
ffffffe000201140:	0007b783          	ld	a5,0(a5)
ffffffe000201144:	0a07b823          	sd	zero,176(a5)

        // 解析ELF,但是只建立VMA，不分配内存，不创建映射
        Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000201148:	00009797          	auipc	a5,0x9
ffffffe00020114c:	eb878793          	addi	a5,a5,-328 # ffffffe00020a000 <_sramdisk>
ffffffe000201150:	fcf43023          	sd	a5,-64(s0)
        Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000201154:	fc043783          	ld	a5,-64(s0)
ffffffe000201158:	0207b703          	ld	a4,32(a5)
ffffffe00020115c:	00009797          	auipc	a5,0x9
ffffffe000201160:	ea478793          	addi	a5,a5,-348 # ffffffe00020a000 <_sramdisk>
ffffffe000201164:	00f707b3          	add	a5,a4,a5
ffffffe000201168:	faf43c23          	sd	a5,-72(s0)

        for(int j = 0; j < ehdr->e_phnum; ++j) {
ffffffe00020116c:	fc042c23          	sw	zero,-40(s0)
ffffffe000201170:	15c0006f          	j	ffffffe0002012cc <task_init+0x424>
            Elf64_Phdr *phdr = &phdrs[j];
ffffffe000201174:	fd842703          	lw	a4,-40(s0)
ffffffe000201178:	00070793          	mv	a5,a4
ffffffe00020117c:	00379793          	slli	a5,a5,0x3
ffffffe000201180:	40e787b3          	sub	a5,a5,a4
ffffffe000201184:	00379793          	slli	a5,a5,0x3
ffffffe000201188:	00078713          	mv	a4,a5
ffffffe00020118c:	fb843783          	ld	a5,-72(s0)
ffffffe000201190:	00e787b3          	add	a5,a5,a4
ffffffe000201194:	faf43823          	sd	a5,-80(s0)

            if (phdr->p_type == PT_LOAD) {
ffffffe000201198:	fb043783          	ld	a5,-80(s0)
ffffffe00020119c:	0007a783          	lw	a5,0(a5)
ffffffe0002011a0:	00078713          	mv	a4,a5
ffffffe0002011a4:	00100793          	li	a5,1
ffffffe0002011a8:	10f71c63          	bne	a4,a5,ffffffe0002012c0 <task_init+0x418>
                //计算权限标志
                uint64_t flags = 0;
ffffffe0002011ac:	fc043823          	sd	zero,-48(s0)
                if(phdr->p_flags & PF_R) flags |= VM_READ;
ffffffe0002011b0:	fb043783          	ld	a5,-80(s0)
ffffffe0002011b4:	0047a783          	lw	a5,4(a5)
ffffffe0002011b8:	0047f793          	andi	a5,a5,4
ffffffe0002011bc:	0007879b          	sext.w	a5,a5
ffffffe0002011c0:	00078863          	beqz	a5,ffffffe0002011d0 <task_init+0x328>
ffffffe0002011c4:	fd043783          	ld	a5,-48(s0)
ffffffe0002011c8:	0027e793          	ori	a5,a5,2
ffffffe0002011cc:	fcf43823          	sd	a5,-48(s0)
                if(phdr->p_flags & PF_W) flags |= VM_WRITE;
ffffffe0002011d0:	fb043783          	ld	a5,-80(s0)
ffffffe0002011d4:	0047a783          	lw	a5,4(a5)
ffffffe0002011d8:	0027f793          	andi	a5,a5,2
ffffffe0002011dc:	0007879b          	sext.w	a5,a5
ffffffe0002011e0:	00078863          	beqz	a5,ffffffe0002011f0 <task_init+0x348>
ffffffe0002011e4:	fd043783          	ld	a5,-48(s0)
ffffffe0002011e8:	0047e793          	ori	a5,a5,4
ffffffe0002011ec:	fcf43823          	sd	a5,-48(s0)
                if(phdr->p_flags & PF_X) flags |= VM_EXEC;
ffffffe0002011f0:	fb043783          	ld	a5,-80(s0)
ffffffe0002011f4:	0047a783          	lw	a5,4(a5)
ffffffe0002011f8:	0017f793          	andi	a5,a5,1
ffffffe0002011fc:	0007879b          	sext.w	a5,a5
ffffffe000201200:	00078863          	beqz	a5,ffffffe000201210 <task_init+0x368>
ffffffe000201204:	fd043783          	ld	a5,-48(s0)
ffffffe000201208:	0087e793          	ori	a5,a5,8
ffffffe00020120c:	fcf43823          	sd	a5,-48(s0)

                // 处理非页对齐的情况
                uint64_t va_start = PGROUNDDOWN(phdr->p_vaddr);
ffffffe000201210:	fb043783          	ld	a5,-80(s0)
ffffffe000201214:	0107b703          	ld	a4,16(a5)
ffffffe000201218:	fffff7b7          	lui	a5,0xfffff
ffffffe00020121c:	00f777b3          	and	a5,a4,a5
ffffffe000201220:	faf43423          	sd	a5,-88(s0)
                uint64_t va_end = PGROUNDUP(phdr->p_vaddr + phdr->p_memsz);
ffffffe000201224:	fb043783          	ld	a5,-80(s0)
ffffffe000201228:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe00020122c:	fb043783          	ld	a5,-80(s0)
ffffffe000201230:	0287b783          	ld	a5,40(a5)
ffffffe000201234:	00f70733          	add	a4,a4,a5
ffffffe000201238:	000017b7          	lui	a5,0x1
ffffffe00020123c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000201240:	00f70733          	add	a4,a4,a5
ffffffe000201244:	fffff7b7          	lui	a5,0xfffff
ffffffe000201248:	00f777b3          	and	a5,a4,a5
ffffffe00020124c:	faf43023          	sd	a5,-96(s0)
                uint64_t map_size = va_end - va_start;
ffffffe000201250:	fa043703          	ld	a4,-96(s0)
ffffffe000201254:	fa843783          	ld	a5,-88(s0)
ffffffe000201258:	40f707b3          	sub	a5,a4,a5
ffffffe00020125c:	f8f43c23          	sd	a5,-104(s0)

                // 计算页内偏移
                uint64_t offset_in_page = phdr->p_vaddr - va_start;
ffffffe000201260:	fb043783          	ld	a5,-80(s0)
ffffffe000201264:	0107b703          	ld	a4,16(a5) # fffffffffffff010 <VM_END+0xfffff010>
ffffffe000201268:	fa843783          	ld	a5,-88(s0)
ffffffe00020126c:	40f707b3          	sub	a5,a4,a5
ffffffe000201270:	f8f43823          	sd	a5,-112(s0)

                // 建立VMA记录
                // vm_start 是页对齐的起始地址
                // vm_pgoff 需要减去页内偏移，这样 file_offset 计算才正确
                do_mmap(&task[i]->mm,
ffffffe000201274:	0000d717          	auipc	a4,0xd
ffffffe000201278:	dd470713          	addi	a4,a4,-556 # ffffffe00020e048 <task>
ffffffe00020127c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201280:	00379793          	slli	a5,a5,0x3
ffffffe000201284:	00f707b3          	add	a5,a4,a5
ffffffe000201288:	0007b783          	ld	a5,0(a5)
ffffffe00020128c:	0b078513          	addi	a0,a5,176
                        va_start,                           // 页对齐的起始虚拟地址
                        map_size,                           // 页对齐后的内存大小
                        phdr->p_offset - offset_in_page,    // 调整后的文件偏移
ffffffe000201290:	fb043783          	ld	a5,-80(s0)
ffffffe000201294:	0087b703          	ld	a4,8(a5)
                do_mmap(&task[i]->mm,
ffffffe000201298:	f9043783          	ld	a5,-112(s0)
ffffffe00020129c:	40f706b3          	sub	a3,a4,a5
                        phdr->p_filesz + offset_in_page,    // 调整后的文件大小
ffffffe0002012a0:	fb043783          	ld	a5,-80(s0)
ffffffe0002012a4:	0207b703          	ld	a4,32(a5)
                do_mmap(&task[i]->mm,
ffffffe0002012a8:	f9043783          	ld	a5,-112(s0)
ffffffe0002012ac:	00f70733          	add	a4,a4,a5
ffffffe0002012b0:	fd043783          	ld	a5,-48(s0)
ffffffe0002012b4:	f9843603          	ld	a2,-104(s0)
ffffffe0002012b8:	fa843583          	ld	a1,-88(s0)
ffffffe0002012bc:	74c000ef          	jal	ffffffe000201a08 <do_mmap>
        for(int j = 0; j < ehdr->e_phnum; ++j) {
ffffffe0002012c0:	fd842783          	lw	a5,-40(s0)
ffffffe0002012c4:	0017879b          	addiw	a5,a5,1
ffffffe0002012c8:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002012cc:	fc043783          	ld	a5,-64(s0)
ffffffe0002012d0:	0387d783          	lhu	a5,56(a5)
ffffffe0002012d4:	0007871b          	sext.w	a4,a5
ffffffe0002012d8:	fd842783          	lw	a5,-40(s0)
ffffffe0002012dc:	0007879b          	sext.w	a5,a5
ffffffe0002012e0:	e8e7cae3          	blt	a5,a4,ffffffe000201174 <task_init+0x2cc>
                        flags);
            }
        }

        task[i]->files = file_init();
ffffffe0002012e4:	0000d717          	auipc	a4,0xd
ffffffe0002012e8:	d6470713          	addi	a4,a4,-668 # ffffffe00020e048 <task>
ffffffe0002012ec:	fdc42783          	lw	a5,-36(s0)
ffffffe0002012f0:	00379793          	slli	a5,a5,0x3
ffffffe0002012f4:	00f707b3          	add	a5,a4,a5
ffffffe0002012f8:	0007b483          	ld	s1,0(a5)
ffffffe0002012fc:	541030ef          	jal	ffffffe00020503c <file_init>
ffffffe000201300:	00050793          	mv	a5,a0
ffffffe000201304:	0af4bc23          	sd	a5,184(s1)
        //为用户栈建立VMA记录(匿名区域)

        do_mmap(&task[i]->mm,
ffffffe000201308:	0000d717          	auipc	a4,0xd
ffffffe00020130c:	d4070713          	addi	a4,a4,-704 # ffffffe00020e048 <task>
ffffffe000201310:	fdc42783          	lw	a5,-36(s0)
ffffffe000201314:	00379793          	slli	a5,a5,0x3
ffffffe000201318:	00f707b3          	add	a5,a4,a5
ffffffe00020131c:	0007b783          	ld	a5,0(a5)
ffffffe000201320:	0b078513          	addi	a0,a5,176
ffffffe000201324:	00700793          	li	a5,7
ffffffe000201328:	00000713          	li	a4,0
ffffffe00020132c:	00000693          	li	a3,0
ffffffe000201330:	00001637          	lui	a2,0x1
ffffffe000201334:	040005b7          	lui	a1,0x4000
ffffffe000201338:	fff58593          	addi	a1,a1,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe00020133c:	00c59593          	slli	a1,a1,0xc
ffffffe000201340:	6c8000ef          	jal	ffffffe000201a08 <do_mmap>
                PGSIZE,//一页大小
                0,//无文件偏移
                0,//无文件内容
                VM_READ | VM_WRITE | VM_ANON);//可读写、匿名
        //设置程序入口点
        task[i]->thread.sepc = ehdr->e_entry;
ffffffe000201344:	0000d717          	auipc	a4,0xd
ffffffe000201348:	d0470713          	addi	a4,a4,-764 # ffffffe00020e048 <task>
ffffffe00020134c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201350:	00379793          	slli	a5,a5,0x3
ffffffe000201354:	00f707b3          	add	a5,a4,a5
ffffffe000201358:	0007b783          	ld	a5,0(a5)
ffffffe00020135c:	fc043703          	ld	a4,-64(s0)
ffffffe000201360:	01873703          	ld	a4,24(a4)
ffffffe000201364:	08e7b823          	sd	a4,144(a5)
    for(int i = 1; i < nr_tasks; i++){
ffffffe000201368:	fdc42783          	lw	a5,-36(s0)
ffffffe00020136c:	0017879b          	addiw	a5,a5,1
ffffffe000201370:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201374:	fdc42703          	lw	a4,-36(s0)
ffffffe000201378:	00008797          	auipc	a5,0x8
ffffffe00020137c:	c9878793          	addi	a5,a5,-872 # ffffffe000209010 <nr_tasks>
ffffffe000201380:	0007b783          	ld	a5,0(a5)
ffffffe000201384:	bcf768e3          	bltu	a4,a5,ffffffe000200f54 <task_init+0xac>
    //     task[i]->thread.sepc = ehdr->e_entry;

    //     //注意不要再调用load_program和alloc用户栈
    // }
    // printk(RED"The sizeof pt_regs is %d\n" RESET, sizeof(struct pt_regs));
    printk(PURPLE"...task_init done!\n2024 ZJU Operating System\n\n" RESET);
ffffffe000201388:	00006517          	auipc	a0,0x6
ffffffe00020138c:	d2050513          	addi	a0,a0,-736 # ffffffe0002070a8 <_srodata+0xa8>
ffffffe000201390:	3cd020ef          	jal	ffffffe000203f5c <printk>
}
ffffffe000201394:	00000013          	nop
ffffffe000201398:	06813083          	ld	ra,104(sp)
ffffffe00020139c:	06013403          	ld	s0,96(sp)
ffffffe0002013a0:	05813483          	ld	s1,88(sp)
ffffffe0002013a4:	07010113          	addi	sp,sp,112
ffffffe0002013a8:	00008067          	ret

ffffffe0002013ac <do_page_fault>:

void do_page_fault(struct pt_regs *regs) {
ffffffe0002013ac:	f9010113          	addi	sp,sp,-112
ffffffe0002013b0:	06113423          	sd	ra,104(sp)
ffffffe0002013b4:	06813023          	sd	s0,96(sp)
ffffffe0002013b8:	07010413          	addi	s0,sp,112
ffffffe0002013bc:	f8a43c23          	sd	a0,-104(s0)
    * 1. 通过stval获取bad address
    * 2. 通过find_vma查找是否存在合法的VMA中
    * 3. 分配物理页，根据是否匿名决定是否填充数据
    * 4. 建立映射
    */
    uint64_t scause = csr_read(scause);
ffffffe0002013c0:	142027f3          	csrr	a5,scause
ffffffe0002013c4:	00078093          	mv	ra,a5
ffffffe0002013c8:	00008793          	mv	a5,ra
ffffffe0002013cc:	fcf43c23          	sd	a5,-40(s0)
    uint64_t stval = csr_read(stval); // 出错的虚拟地址
ffffffe0002013d0:	143027f3          	csrr	a5,stval
ffffffe0002013d4:	00078093          	mv	ra,a5
ffffffe0002013d8:	00008793          	mv	a5,ra
ffffffe0002013dc:	fcf43823          	sd	a5,-48(s0)
    uint64_t cause = scause & 0xfff; 
ffffffe0002013e0:	fd843703          	ld	a4,-40(s0)
ffffffe0002013e4:	000017b7          	lui	a5,0x1
ffffffe0002013e8:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002013ec:	00f777b3          	and	a5,a4,a5
ffffffe0002013f0:	fcf43423          	sd	a5,-56(s0)

    struct vm_area_struct *vma = find_vma(&current->mm, stval);
ffffffe0002013f4:	0000d797          	auipc	a5,0xd
ffffffe0002013f8:	c1c78793          	addi	a5,a5,-996 # ffffffe00020e010 <current>
ffffffe0002013fc:	0007b783          	ld	a5,0(a5)
ffffffe000201400:	0b078793          	addi	a5,a5,176
ffffffe000201404:	fd043583          	ld	a1,-48(s0)
ffffffe000201408:	00078513          	mv	a0,a5
ffffffe00020140c:	57c000ef          	jal	ffffffe000201988 <find_vma>
ffffffe000201410:	fca43023          	sd	a0,-64(s0)
    if(vma == NULL){
ffffffe000201414:	fc043783          	ld	a5,-64(s0)
ffffffe000201418:	02079463          	bnez	a5,ffffffe000201440 <do_page_fault+0x94>
        printk(RED "[do_page_fault] invalid addr: %lx, sepc: %lx\n" RESET, stval, regs->sepc);
ffffffe00020141c:	f9843783          	ld	a5,-104(s0)
ffffffe000201420:	0f87b783          	ld	a5,248(a5)
ffffffe000201424:	00078613          	mv	a2,a5
ffffffe000201428:	fd043583          	ld	a1,-48(s0)
ffffffe00020142c:	00006517          	auipc	a0,0x6
ffffffe000201430:	cb450513          	addi	a0,a0,-844 # ffffffe0002070e0 <_srodata+0xe0>
ffffffe000201434:	329020ef          	jal	ffffffe000203f5c <printk>
        while(1);
ffffffe000201438:	00000013          	nop
ffffffe00020143c:	ffdff06f          	j	ffffffe000201438 <do_page_fault+0x8c>

    // 检查权限是否合法
    // cause 12: 指令页错误 -> 需要 VM_EXEC
    // cause 13: 读页错误   -> 需要 VM_READ
    // cause 15: 写页错误   -> 需要 VM_WRITE
    if (cause == 12 && !(vma->vm_flags & VM_EXEC)) {
ffffffe000201440:	fc843703          	ld	a4,-56(s0)
ffffffe000201444:	00c00793          	li	a5,12
ffffffe000201448:	02f71663          	bne	a4,a5,ffffffe000201474 <do_page_fault+0xc8>
ffffffe00020144c:	fc043783          	ld	a5,-64(s0)
ffffffe000201450:	0287b783          	ld	a5,40(a5)
ffffffe000201454:	0087f793          	andi	a5,a5,8
ffffffe000201458:	00079e63          	bnez	a5,ffffffe000201474 <do_page_fault+0xc8>
        printk(RED "[do_page_fault] no exec permission at %lx\n" RESET, stval);
ffffffe00020145c:	fd043583          	ld	a1,-48(s0)
ffffffe000201460:	00006517          	auipc	a0,0x6
ffffffe000201464:	cb850513          	addi	a0,a0,-840 # ffffffe000207118 <_srodata+0x118>
ffffffe000201468:	2f5020ef          	jal	ffffffe000203f5c <printk>
        while(1);
ffffffe00020146c:	00000013          	nop
ffffffe000201470:	ffdff06f          	j	ffffffe00020146c <do_page_fault+0xc0>
    }
    if (cause == 13 && !(vma->vm_flags & VM_READ)) {
ffffffe000201474:	fc843703          	ld	a4,-56(s0)
ffffffe000201478:	00d00793          	li	a5,13
ffffffe00020147c:	02f71663          	bne	a4,a5,ffffffe0002014a8 <do_page_fault+0xfc>
ffffffe000201480:	fc043783          	ld	a5,-64(s0)
ffffffe000201484:	0287b783          	ld	a5,40(a5)
ffffffe000201488:	0027f793          	andi	a5,a5,2
ffffffe00020148c:	00079e63          	bnez	a5,ffffffe0002014a8 <do_page_fault+0xfc>
        printk(RED "[do_page_fault] no read permission at %lx\n" RESET, stval);
ffffffe000201490:	fd043583          	ld	a1,-48(s0)
ffffffe000201494:	00006517          	auipc	a0,0x6
ffffffe000201498:	cbc50513          	addi	a0,a0,-836 # ffffffe000207150 <_srodata+0x150>
ffffffe00020149c:	2c1020ef          	jal	ffffffe000203f5c <printk>
        while(1);
ffffffe0002014a0:	00000013          	nop
ffffffe0002014a4:	ffdff06f          	j	ffffffe0002014a0 <do_page_fault+0xf4>
    }
    if (cause == 15 && !(vma->vm_flags & VM_WRITE)) {
ffffffe0002014a8:	fc843703          	ld	a4,-56(s0)
ffffffe0002014ac:	00f00793          	li	a5,15
ffffffe0002014b0:	02f71663          	bne	a4,a5,ffffffe0002014dc <do_page_fault+0x130>
ffffffe0002014b4:	fc043783          	ld	a5,-64(s0)
ffffffe0002014b8:	0287b783          	ld	a5,40(a5)
ffffffe0002014bc:	0047f793          	andi	a5,a5,4
ffffffe0002014c0:	00079e63          	bnez	a5,ffffffe0002014dc <do_page_fault+0x130>
        printk(RED "[do_page_fault] no write permission at %lx\n" RESET, stval);
ffffffe0002014c4:	fd043583          	ld	a1,-48(s0)
ffffffe0002014c8:	00006517          	auipc	a0,0x6
ffffffe0002014cc:	cc050513          	addi	a0,a0,-832 # ffffffe000207188 <_srodata+0x188>
ffffffe0002014d0:	28d020ef          	jal	ffffffe000203f5c <printk>
        while(1);
ffffffe0002014d4:	00000013          	nop
ffffffe0002014d8:	ffdff06f          	j	ffffffe0002014d4 <do_page_fault+0x128>
    }

    // 分配物理页
    void *page = alloc_page();
ffffffe0002014dc:	da0ff0ef          	jal	ffffffe000200a7c <alloc_page>
ffffffe0002014e0:	faa43c23          	sd	a0,-72(s0)
    memset(page, 0, PGSIZE);//清零
ffffffe0002014e4:	00001637          	lui	a2,0x1
ffffffe0002014e8:	00000593          	li	a1,0
ffffffe0002014ec:	fb843503          	ld	a0,-72(s0)
ffffffe0002014f0:	38d020ef          	jal	ffffffe00020407c <memset>

    //计算页对齐的虚拟地址
    uint64_t va_aligned = PGROUNDDOWN(stval);
ffffffe0002014f4:	fd043703          	ld	a4,-48(s0)
ffffffe0002014f8:	fffff7b7          	lui	a5,0xfffff
ffffffe0002014fc:	00f777b3          	and	a5,a4,a5
ffffffe000201500:	faf43823          	sd	a5,-80(s0)

    //判断是否为匿名区域
    if(vma->vm_flags & VM_ANON){
ffffffe000201504:	fc043783          	ld	a5,-64(s0)
ffffffe000201508:	0287b783          	ld	a5,40(a5) # fffffffffffff028 <VM_END+0xfffff028>
ffffffe00020150c:	0017f793          	andi	a5,a5,1
ffffffe000201510:	08079863          	bnez	a5,ffffffe0002015a0 <do_page_fault+0x1f4>
        // - vma->vm_start 对应文件偏移 vma->vm_pgoff
        // - vma->vm_filesz 是文件中实际有数据的大小
        // - (vma->vm_end - vma->vm_start) 是内存大小，可能大于 filesz（.bss 段）

        // 计算当前页在 VMA 中的偏移
        uint64_t page_offset = va_aligned - vma->vm_start;
ffffffe000201514:	fc043783          	ld	a5,-64(s0)
ffffffe000201518:	0087b783          	ld	a5,8(a5)
ffffffe00020151c:	fb043703          	ld	a4,-80(s0)
ffffffe000201520:	40f707b3          	sub	a5,a4,a5
ffffffe000201524:	faf43423          	sd	a5,-88(s0)

        // 计算文件中对应的偏移
        uint64_t file_offset = vma->vm_pgoff + page_offset;
ffffffe000201528:	fc043783          	ld	a5,-64(s0)
ffffffe00020152c:	0307b783          	ld	a5,48(a5)
ffffffe000201530:	fa843703          	ld	a4,-88(s0)
ffffffe000201534:	00f707b3          	add	a5,a4,a5
ffffffe000201538:	faf43023          	sd	a5,-96(s0)
        // 计算需要拷贝的数据量
        // case 1: 整页数据都在文件内容范围内
        // case 2: 只有部分数据在文件内容范围内
        // case 3: 完全超出filesz范围（.bss段，全是0，已经memset过）

        if(page_offset < vma->vm_filesz){
ffffffe00020153c:	fc043783          	ld	a5,-64(s0)
ffffffe000201540:	0387b783          	ld	a5,56(a5)
ffffffe000201544:	fa843703          	ld	a4,-88(s0)
ffffffe000201548:	04f77c63          	bgeu	a4,a5,ffffffe0002015a0 <do_page_fault+0x1f4>
            // 至少有部分数据需要从文件拷贝
            uint64_t copy_size = PGSIZE;
ffffffe00020154c:	000017b7          	lui	a5,0x1
ffffffe000201550:	fef43423          	sd	a5,-24(s0)

            // 检查是否超出文件范围
            if(page_offset + PGSIZE > vma->vm_filesz){
ffffffe000201554:	fa843703          	ld	a4,-88(s0)
ffffffe000201558:	000017b7          	lui	a5,0x1
ffffffe00020155c:	00f70733          	add	a4,a4,a5
ffffffe000201560:	fc043783          	ld	a5,-64(s0)
ffffffe000201564:	0387b783          	ld	a5,56(a5) # 1038 <PGSIZE+0x38>
ffffffe000201568:	00e7fc63          	bgeu	a5,a4,ffffffe000201580 <do_page_fault+0x1d4>
                copy_size = vma->vm_filesz - page_offset;
ffffffe00020156c:	fc043783          	ld	a5,-64(s0)
ffffffe000201570:	0387b703          	ld	a4,56(a5)
ffffffe000201574:	fa843783          	ld	a5,-88(s0)
ffffffe000201578:	40f707b3          	sub	a5,a4,a5
ffffffe00020157c:	fef43423          	sd	a5,-24(s0)
            }

            // 从ELF文件拷贝数据
            memcpy(page, _sramdisk + file_offset, copy_size);
ffffffe000201580:	fa043703          	ld	a4,-96(s0)
ffffffe000201584:	00009797          	auipc	a5,0x9
ffffffe000201588:	a7c78793          	addi	a5,a5,-1412 # ffffffe00020a000 <_sramdisk>
ffffffe00020158c:	00f707b3          	add	a5,a4,a5
ffffffe000201590:	fe843603          	ld	a2,-24(s0)
ffffffe000201594:	00078593          	mv	a1,a5
ffffffe000201598:	fb843503          	ld	a0,-72(s0)
ffffffe00020159c:	351020ef          	jal	ffffffe0002040ec <memcpy>
    }

    // 计算PTE权限（匿名和非匿名区域都需要执行）
    // 添加 A (Accessed) 和 D (Dirty) 位，避免硬件触发额外的页错误
    // uint64_t perm = PTE_V | PTE_U | PTE_A | PTE_D;
    uint64_t perm = PTE_V | PTE_U;
ffffffe0002015a0:	01100793          	li	a5,17
ffffffe0002015a4:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_READ) perm |= PTE_R;
ffffffe0002015a8:	fc043783          	ld	a5,-64(s0)
ffffffe0002015ac:	0287b783          	ld	a5,40(a5)
ffffffe0002015b0:	0027f793          	andi	a5,a5,2
ffffffe0002015b4:	00078863          	beqz	a5,ffffffe0002015c4 <do_page_fault+0x218>
ffffffe0002015b8:	fe043783          	ld	a5,-32(s0)
ffffffe0002015bc:	0027e793          	ori	a5,a5,2
ffffffe0002015c0:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_WRITE) perm |= PTE_W;
ffffffe0002015c4:	fc043783          	ld	a5,-64(s0)
ffffffe0002015c8:	0287b783          	ld	a5,40(a5)
ffffffe0002015cc:	0047f793          	andi	a5,a5,4
ffffffe0002015d0:	00078863          	beqz	a5,ffffffe0002015e0 <do_page_fault+0x234>
ffffffe0002015d4:	fe043783          	ld	a5,-32(s0)
ffffffe0002015d8:	0047e793          	ori	a5,a5,4
ffffffe0002015dc:	fef43023          	sd	a5,-32(s0)
    if(vma->vm_flags & VM_EXEC) perm |= PTE_X;
ffffffe0002015e0:	fc043783          	ld	a5,-64(s0)
ffffffe0002015e4:	0287b783          	ld	a5,40(a5)
ffffffe0002015e8:	0087f793          	andi	a5,a5,8
ffffffe0002015ec:	00078863          	beqz	a5,ffffffe0002015fc <do_page_fault+0x250>
ffffffe0002015f0:	fe043783          	ld	a5,-32(s0)
ffffffe0002015f4:	0087e793          	ori	a5,a5,8
ffffffe0002015f8:	fef43023          	sd	a5,-32(s0)

    // 建立映射（匿名和非匿名区域都需要执行）
    create_mapping(current->pgd,
ffffffe0002015fc:	0000d797          	auipc	a5,0xd
ffffffe000201600:	a1478793          	addi	a5,a5,-1516 # ffffffe00020e010 <current>
ffffffe000201604:	0007b783          	ld	a5,0(a5)
ffffffe000201608:	0a87b503          	ld	a0,168(a5)
                   va_aligned,
                   (uint64_t)page - PA2VA_OFFSET,  // 物理地址
ffffffe00020160c:	fb843703          	ld	a4,-72(s0)
    create_mapping(current->pgd,
ffffffe000201610:	04100793          	li	a5,65
ffffffe000201614:	01f79793          	slli	a5,a5,0x1f
ffffffe000201618:	00f707b3          	add	a5,a4,a5
ffffffe00020161c:	fe043703          	ld	a4,-32(s0)
ffffffe000201620:	000016b7          	lui	a3,0x1
ffffffe000201624:	00078613          	mv	a2,a5
ffffffe000201628:	fb043583          	ld	a1,-80(s0)
ffffffe00020162c:	5c8010ef          	jal	ffffffe000202bf4 <create_mapping>
                   PGSIZE,
                   perm);

}
ffffffe000201630:	00000013          	nop
ffffffe000201634:	06813083          	ld	ra,104(sp)
ffffffe000201638:	06013403          	ld	s0,96(sp)
ffffffe00020163c:	07010113          	addi	sp,sp,112
ffffffe000201640:	00008067          	ret

ffffffe000201644 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000201644:	fd010113          	addi	sp,sp,-48
ffffffe000201648:	02813423          	sd	s0,40(sp)
ffffffe00020164c:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
ffffffe000201650:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe000201654:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000201658:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe00020165c:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe000201660:	fff00793          	li	a5,-1
ffffffe000201664:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000201668:	fe442783          	lw	a5,-28(s0)
ffffffe00020166c:	0007871b          	sext.w	a4,a5
ffffffe000201670:	fff00793          	li	a5,-1
ffffffe000201674:	00f70e63          	beq	a4,a5,ffffffe000201690 <dummy+0x4c>
ffffffe000201678:	0000d797          	auipc	a5,0xd
ffffffe00020167c:	99878793          	addi	a5,a5,-1640 # ffffffe00020e010 <current>
ffffffe000201680:	0007b783          	ld	a5,0(a5)
ffffffe000201684:	0087b703          	ld	a4,8(a5)
ffffffe000201688:	fe442783          	lw	a5,-28(s0)
ffffffe00020168c:	fcf70ee3          	beq	a4,a5,ffffffe000201668 <dummy+0x24>
ffffffe000201690:	0000d797          	auipc	a5,0xd
ffffffe000201694:	98078793          	addi	a5,a5,-1664 # ffffffe00020e010 <current>
ffffffe000201698:	0007b783          	ld	a5,0(a5)
ffffffe00020169c:	0087b783          	ld	a5,8(a5)
ffffffe0002016a0:	fc0784e3          	beqz	a5,ffffffe000201668 <dummy+0x24>
            if (current->counter == 1) {
ffffffe0002016a4:	0000d797          	auipc	a5,0xd
ffffffe0002016a8:	96c78793          	addi	a5,a5,-1684 # ffffffe00020e010 <current>
ffffffe0002016ac:	0007b783          	ld	a5,0(a5)
ffffffe0002016b0:	0087b703          	ld	a4,8(a5)
ffffffe0002016b4:	00100793          	li	a5,1
ffffffe0002016b8:	00f71e63          	bne	a4,a5,ffffffe0002016d4 <dummy+0x90>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe0002016bc:	0000d797          	auipc	a5,0xd
ffffffe0002016c0:	95478793          	addi	a5,a5,-1708 # ffffffe00020e010 <current>
ffffffe0002016c4:	0007b783          	ld	a5,0(a5)
ffffffe0002016c8:	0087b703          	ld	a4,8(a5)
ffffffe0002016cc:	fff70713          	addi	a4,a4,-1
ffffffe0002016d0:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            // printk("[PID = %d] is ready. counter = %d\n", current->pid, current->counter);
            last_counter = current->counter;
ffffffe0002016d4:	0000d797          	auipc	a5,0xd
ffffffe0002016d8:	93c78793          	addi	a5,a5,-1732 # ffffffe00020e010 <current>
ffffffe0002016dc:	0007b783          	ld	a5,0(a5)
ffffffe0002016e0:	0087b783          	ld	a5,8(a5)
ffffffe0002016e4:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe0002016e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002016ec:	00178713          	addi	a4,a5,1
ffffffe0002016f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002016f4:	02f777b3          	remu	a5,a4,a5
ffffffe0002016f8:	fef43423          	sd	a5,-24(s0)
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002016fc:	f6dff06f          	j	ffffffe000201668 <dummy+0x24>

ffffffe000201700 <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
ffffffe000201700:	fd010113          	addi	sp,sp,-48
ffffffe000201704:	02113423          	sd	ra,40(sp)
ffffffe000201708:	02813023          	sd	s0,32(sp)
ffffffe00020170c:	03010413          	addi	s0,sp,48
ffffffe000201710:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
ffffffe000201714:	0000d797          	auipc	a5,0xd
ffffffe000201718:	8fc78793          	addi	a5,a5,-1796 # ffffffe00020e010 <current>
ffffffe00020171c:	0007b783          	ld	a5,0(a5)
ffffffe000201720:	fd843703          	ld	a4,-40(s0)
ffffffe000201724:	02f70863          	beq	a4,a5,ffffffe000201754 <switch_to+0x54>
        struct task_struct *prev = current;
ffffffe000201728:	0000d797          	auipc	a5,0xd
ffffffe00020172c:	8e878793          	addi	a5,a5,-1816 # ffffffe00020e010 <current>
ffffffe000201730:	0007b783          	ld	a5,0(a5)
ffffffe000201734:	fef43423          	sd	a5,-24(s0)
        current = next;
ffffffe000201738:	0000d797          	auipc	a5,0xd
ffffffe00020173c:	8d878793          	addi	a5,a5,-1832 # ffffffe00020e010 <current>
ffffffe000201740:	fd843703          	ld	a4,-40(s0)
ffffffe000201744:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        // printk(GREEN "\nswitch to [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET, current->pid, current->priority, current->counter);
        __switch_to(prev, next);
ffffffe000201748:	fd843583          	ld	a1,-40(s0)
ffffffe00020174c:	fe843503          	ld	a0,-24(s0)
ffffffe000201750:	aa5fe0ef          	jal	ffffffe0002001f4 <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        // printk("switch_to: same task, no switch\n");
    }
}
ffffffe000201754:	00000013          	nop
ffffffe000201758:	02813083          	ld	ra,40(sp)
ffffffe00020175c:	02013403          	ld	s0,32(sp)
ffffffe000201760:	03010113          	addi	sp,sp,48
ffffffe000201764:	00008067          	ret

ffffffe000201768 <do_timer>:
//     }

    
// }

void do_timer(){
ffffffe000201768:	ff010113          	addi	sp,sp,-16
ffffffe00020176c:	00113423          	sd	ra,8(sp)
ffffffe000201770:	00813023          	sd	s0,0(sp)
ffffffe000201774:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
ffffffe000201778:	0000d797          	auipc	a5,0xd
ffffffe00020177c:	89878793          	addi	a5,a5,-1896 # ffffffe00020e010 <current>
ffffffe000201780:	0007b703          	ld	a4,0(a5)
ffffffe000201784:	0000d797          	auipc	a5,0xd
ffffffe000201788:	88478793          	addi	a5,a5,-1916 # ffffffe00020e008 <idle>
ffffffe00020178c:	0007b783          	ld	a5,0(a5)
ffffffe000201790:	00f70c63          	beq	a4,a5,ffffffe0002017a8 <do_timer+0x40>
ffffffe000201794:	0000d797          	auipc	a5,0xd
ffffffe000201798:	87c78793          	addi	a5,a5,-1924 # ffffffe00020e010 <current>
ffffffe00020179c:	0007b783          	ld	a5,0(a5)
ffffffe0002017a0:	0087b783          	ld	a5,8(a5)
ffffffe0002017a4:	00079663          	bnez	a5,ffffffe0002017b0 <do_timer+0x48>
        //printk("1\n");
        schedule();
ffffffe0002017a8:	040000ef          	jal	ffffffe0002017e8 <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
ffffffe0002017ac:	0280006f          	j	ffffffe0002017d4 <do_timer+0x6c>
    else if(--current->counter == 0) 
ffffffe0002017b0:	0000d797          	auipc	a5,0xd
ffffffe0002017b4:	86078793          	addi	a5,a5,-1952 # ffffffe00020e010 <current>
ffffffe0002017b8:	0007b783          	ld	a5,0(a5)
ffffffe0002017bc:	0087b703          	ld	a4,8(a5)
ffffffe0002017c0:	fff70713          	addi	a4,a4,-1
ffffffe0002017c4:	00e7b423          	sd	a4,8(a5)
ffffffe0002017c8:	0087b783          	ld	a5,8(a5)
ffffffe0002017cc:	00079463          	bnez	a5,ffffffe0002017d4 <do_timer+0x6c>
        schedule();
ffffffe0002017d0:	018000ef          	jal	ffffffe0002017e8 <schedule>
}
ffffffe0002017d4:	00000013          	nop
ffffffe0002017d8:	00813083          	ld	ra,8(sp)
ffffffe0002017dc:	00013403          	ld	s0,0(sp)
ffffffe0002017e0:	01010113          	addi	sp,sp,16
ffffffe0002017e4:	00008067          	ret

ffffffe0002017e8 <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
ffffffe0002017e8:	fe010113          	addi	sp,sp,-32
ffffffe0002017ec:	00113c23          	sd	ra,24(sp)
ffffffe0002017f0:	00813823          	sd	s0,16(sp)
ffffffe0002017f4:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
ffffffe0002017f8:	fe042423          	sw	zero,-24(s0)
        c = 0;
ffffffe0002017fc:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < nr_tasks; i++){
ffffffe000201800:	fe042623          	sw	zero,-20(s0)
ffffffe000201804:	0a80006f          	j	ffffffe0002018ac <schedule+0xc4>
            if(!task[i]) {
ffffffe000201808:	0000d717          	auipc	a4,0xd
ffffffe00020180c:	84070713          	addi	a4,a4,-1984 # ffffffe00020e048 <task>
ffffffe000201810:	fec42783          	lw	a5,-20(s0)
ffffffe000201814:	00379793          	slli	a5,a5,0x3
ffffffe000201818:	00f707b3          	add	a5,a4,a5
ffffffe00020181c:	0007b783          	ld	a5,0(a5)
ffffffe000201820:	06078e63          	beqz	a5,ffffffe00020189c <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
ffffffe000201824:	0000d717          	auipc	a4,0xd
ffffffe000201828:	82470713          	addi	a4,a4,-2012 # ffffffe00020e048 <task>
ffffffe00020182c:	fec42783          	lw	a5,-20(s0)
ffffffe000201830:	00379793          	slli	a5,a5,0x3
ffffffe000201834:	00f707b3          	add	a5,a4,a5
ffffffe000201838:	0007b783          	ld	a5,0(a5)
ffffffe00020183c:	0007b783          	ld	a5,0(a5)
ffffffe000201840:	06079063          	bnez	a5,ffffffe0002018a0 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
ffffffe000201844:	fe043783          	ld	a5,-32(s0)
ffffffe000201848:	02078463          	beqz	a5,ffffffe000201870 <schedule+0x88>
ffffffe00020184c:	0000c717          	auipc	a4,0xc
ffffffe000201850:	7fc70713          	addi	a4,a4,2044 # ffffffe00020e048 <task>
ffffffe000201854:	fec42783          	lw	a5,-20(s0)
ffffffe000201858:	00379793          	slli	a5,a5,0x3
ffffffe00020185c:	00f707b3          	add	a5,a4,a5
ffffffe000201860:	0007b783          	ld	a5,0(a5)
ffffffe000201864:	0087b703          	ld	a4,8(a5)
ffffffe000201868:	fe043783          	ld	a5,-32(s0)
ffffffe00020186c:	02e7fa63          	bgeu	a5,a4,ffffffe0002018a0 <schedule+0xb8>
                    c = task[i]->counter;
ffffffe000201870:	0000c717          	auipc	a4,0xc
ffffffe000201874:	7d870713          	addi	a4,a4,2008 # ffffffe00020e048 <task>
ffffffe000201878:	fec42783          	lw	a5,-20(s0)
ffffffe00020187c:	00379793          	slli	a5,a5,0x3
ffffffe000201880:	00f707b3          	add	a5,a4,a5
ffffffe000201884:	0007b783          	ld	a5,0(a5)
ffffffe000201888:	0087b783          	ld	a5,8(a5)
ffffffe00020188c:	fef43023          	sd	a5,-32(s0)
                    next = i;
ffffffe000201890:	fec42783          	lw	a5,-20(s0)
ffffffe000201894:	fef42423          	sw	a5,-24(s0)
ffffffe000201898:	0080006f          	j	ffffffe0002018a0 <schedule+0xb8>
                continue;
ffffffe00020189c:	00000013          	nop
        for(i = 0; i < nr_tasks; i++){
ffffffe0002018a0:	fec42783          	lw	a5,-20(s0)
ffffffe0002018a4:	0017879b          	addiw	a5,a5,1
ffffffe0002018a8:	fef42623          	sw	a5,-20(s0)
ffffffe0002018ac:	fec42703          	lw	a4,-20(s0)
ffffffe0002018b0:	00007797          	auipc	a5,0x7
ffffffe0002018b4:	76078793          	addi	a5,a5,1888 # ffffffe000209010 <nr_tasks>
ffffffe0002018b8:	0007b783          	ld	a5,0(a5)
ffffffe0002018bc:	f4f766e3          	bltu	a4,a5,ffffffe000201808 <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
ffffffe0002018c0:	fe043783          	ld	a5,-32(s0)
ffffffe0002018c4:	02f05463          	blez	a5,ffffffe0002018ec <schedule+0x104>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
ffffffe0002018c8:	0000c717          	auipc	a4,0xc
ffffffe0002018cc:	78070713          	addi	a4,a4,1920 # ffffffe00020e048 <task>
ffffffe0002018d0:	fe842783          	lw	a5,-24(s0)
ffffffe0002018d4:	00379793          	slli	a5,a5,0x3
ffffffe0002018d8:	00f707b3          	add	a5,a4,a5
ffffffe0002018dc:	0007b783          	ld	a5,0(a5)
ffffffe0002018e0:	00078513          	mv	a0,a5
ffffffe0002018e4:	e1dff0ef          	jal	ffffffe000201700 <switch_to>
            return;
ffffffe0002018e8:	0900006f          	j	ffffffe000201978 <schedule+0x190>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 1; i < nr_tasks; i++){  // 从 1 开始，跳过 idle 进程
ffffffe0002018ec:	00100793          	li	a5,1
ffffffe0002018f0:	fef42623          	sw	a5,-20(s0)
ffffffe0002018f4:	06c0006f          	j	ffffffe000201960 <schedule+0x178>
            if(!task[i]) continue;
ffffffe0002018f8:	0000c717          	auipc	a4,0xc
ffffffe0002018fc:	75070713          	addi	a4,a4,1872 # ffffffe00020e048 <task>
ffffffe000201900:	fec42783          	lw	a5,-20(s0)
ffffffe000201904:	00379793          	slli	a5,a5,0x3
ffffffe000201908:	00f707b3          	add	a5,a4,a5
ffffffe00020190c:	0007b783          	ld	a5,0(a5)
ffffffe000201910:	04078063          	beqz	a5,ffffffe000201950 <schedule+0x168>
            task[i]->counter = task[i]->priority;
ffffffe000201914:	0000c717          	auipc	a4,0xc
ffffffe000201918:	73470713          	addi	a4,a4,1844 # ffffffe00020e048 <task>
ffffffe00020191c:	fec42783          	lw	a5,-20(s0)
ffffffe000201920:	00379793          	slli	a5,a5,0x3
ffffffe000201924:	00f707b3          	add	a5,a4,a5
ffffffe000201928:	0007b703          	ld	a4,0(a5)
ffffffe00020192c:	0000c697          	auipc	a3,0xc
ffffffe000201930:	71c68693          	addi	a3,a3,1820 # ffffffe00020e048 <task>
ffffffe000201934:	fec42783          	lw	a5,-20(s0)
ffffffe000201938:	00379793          	slli	a5,a5,0x3
ffffffe00020193c:	00f687b3          	add	a5,a3,a5
ffffffe000201940:	0007b783          	ld	a5,0(a5)
ffffffe000201944:	01073703          	ld	a4,16(a4)
ffffffe000201948:	00e7b423          	sd	a4,8(a5)
ffffffe00020194c:	0080006f          	j	ffffffe000201954 <schedule+0x16c>
            if(!task[i]) continue;
ffffffe000201950:	00000013          	nop
        for(i = 1; i < nr_tasks; i++){  // 从 1 开始，跳过 idle 进程
ffffffe000201954:	fec42783          	lw	a5,-20(s0)
ffffffe000201958:	0017879b          	addiw	a5,a5,1
ffffffe00020195c:	fef42623          	sw	a5,-20(s0)
ffffffe000201960:	fec42703          	lw	a4,-20(s0)
ffffffe000201964:	00007797          	auipc	a5,0x7
ffffffe000201968:	6ac78793          	addi	a5,a5,1708 # ffffffe000209010 <nr_tasks>
ffffffe00020196c:	0007b783          	ld	a5,0(a5)
ffffffe000201970:	f8f764e3          	bltu	a4,a5,ffffffe0002018f8 <schedule+0x110>
        next = 0;
ffffffe000201974:	e85ff06f          	j	ffffffe0002017f8 <schedule+0x10>
            // printk(YELLOW"SET [PID = %d PRIORITY = %d COUNTER = %d]\n" RESET,task[i]->pid, task[i]->priority, task[i]->counter);
        }
    }
}
ffffffe000201978:	01813083          	ld	ra,24(sp)
ffffffe00020197c:	01013403          	ld	s0,16(sp)
ffffffe000201980:	02010113          	addi	sp,sp,32
ffffffe000201984:	00008067          	ret

ffffffe000201988 <find_vma>:


struct vm_area_struct* find_vma(struct mm_struct *mm, uint64_t addr) {
ffffffe000201988:	fd010113          	addi	sp,sp,-48
ffffffe00020198c:	02813423          	sd	s0,40(sp)
ffffffe000201990:	03010413          	addi	s0,sp,48
ffffffe000201994:	fca43c23          	sd	a0,-40(s0)
ffffffe000201998:	fcb43823          	sd	a1,-48(s0)
    struct vm_area_struct *vma = mm->mmap;
ffffffe00020199c:	fd843783          	ld	a5,-40(s0)
ffffffe0002019a0:	0007b783          	ld	a5,0(a5)
ffffffe0002019a4:	fef43423          	sd	a5,-24(s0)
    if(!vma) {
ffffffe0002019a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019ac:	04079063          	bnez	a5,ffffffe0002019ec <find_vma+0x64>
        return NULL;
ffffffe0002019b0:	00000793          	li	a5,0
ffffffe0002019b4:	0440006f          	j	ffffffe0002019f8 <find_vma+0x70>
    }
    while (vma) {
        if(addr >= vma->vm_start && addr < vma->vm_end) {
ffffffe0002019b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019bc:	0087b783          	ld	a5,8(a5)
ffffffe0002019c0:	fd043703          	ld	a4,-48(s0)
ffffffe0002019c4:	00f76e63          	bltu	a4,a5,ffffffe0002019e0 <find_vma+0x58>
ffffffe0002019c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019cc:	0107b783          	ld	a5,16(a5)
ffffffe0002019d0:	fd043703          	ld	a4,-48(s0)
ffffffe0002019d4:	00f77663          	bgeu	a4,a5,ffffffe0002019e0 <find_vma+0x58>
            return vma;
ffffffe0002019d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002019dc:	01c0006f          	j	ffffffe0002019f8 <find_vma+0x70>
        }
        vma = vma->vm_next;
ffffffe0002019e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002019e4:	0187b783          	ld	a5,24(a5)
ffffffe0002019e8:	fef43423          	sd	a5,-24(s0)
    while (vma) {
ffffffe0002019ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002019f0:	fc0794e3          	bnez	a5,ffffffe0002019b8 <find_vma+0x30>
    }
    return NULL;
ffffffe0002019f4:	00000793          	li	a5,0
}
ffffffe0002019f8:	00078513          	mv	a0,a5
ffffffe0002019fc:	02813403          	ld	s0,40(sp)
ffffffe000201a00:	03010113          	addi	sp,sp,48
ffffffe000201a04:	00008067          	ret

ffffffe000201a08 <do_mmap>:

uint64_t do_mmap(struct mm_struct *mm, uint64_t addr, uint64_t len, uint64_t vm_pgoff, uint64_t vm_filesz, uint64_t flags) {
ffffffe000201a08:	fb010113          	addi	sp,sp,-80
ffffffe000201a0c:	04113423          	sd	ra,72(sp)
ffffffe000201a10:	04813023          	sd	s0,64(sp)
ffffffe000201a14:	05010413          	addi	s0,sp,80
ffffffe000201a18:	fca43c23          	sd	a0,-40(s0)
ffffffe000201a1c:	fcb43823          	sd	a1,-48(s0)
ffffffe000201a20:	fcc43423          	sd	a2,-56(s0)
ffffffe000201a24:	fcd43023          	sd	a3,-64(s0)
ffffffe000201a28:	fae43c23          	sd	a4,-72(s0)
ffffffe000201a2c:	faf43823          	sd	a5,-80(s0)
    struct vm_area_struct *vma = (struct vm_area_struct*) kalloc();
ffffffe000201a30:	8c0ff0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000201a34:	fea43023          	sd	a0,-32(s0)
    
    // 检查内存分配是否成功
    if (!vma) {
ffffffe000201a38:	fe043783          	ld	a5,-32(s0)
ffffffe000201a3c:	00079c63          	bnez	a5,ffffffe000201a54 <do_mmap+0x4c>
        printk("[do_mmap] failed to allocate vma\n");
ffffffe000201a40:	00005517          	auipc	a0,0x5
ffffffe000201a44:	78050513          	addi	a0,a0,1920 # ffffffe0002071c0 <_srodata+0x1c0>
ffffffe000201a48:	514020ef          	jal	ffffffe000203f5c <printk>
        return 0;
ffffffe000201a4c:	00000793          	li	a5,0
ffffffe000201a50:	0c40006f          	j	ffffffe000201b14 <do_mmap+0x10c>
    }
    
    vma->vm_mm = mm;
ffffffe000201a54:	fe043783          	ld	a5,-32(s0)
ffffffe000201a58:	fd843703          	ld	a4,-40(s0)
ffffffe000201a5c:	00e7b023          	sd	a4,0(a5)
    vma->vm_start = addr;
ffffffe000201a60:	fe043783          	ld	a5,-32(s0)
ffffffe000201a64:	fd043703          	ld	a4,-48(s0)
ffffffe000201a68:	00e7b423          	sd	a4,8(a5)
    vma->vm_end = addr + len;
ffffffe000201a6c:	fd043703          	ld	a4,-48(s0)
ffffffe000201a70:	fc843783          	ld	a5,-56(s0)
ffffffe000201a74:	00f70733          	add	a4,a4,a5
ffffffe000201a78:	fe043783          	ld	a5,-32(s0)
ffffffe000201a7c:	00e7b823          	sd	a4,16(a5)
    vma->vm_pgoff = vm_pgoff;
ffffffe000201a80:	fe043783          	ld	a5,-32(s0)
ffffffe000201a84:	fc043703          	ld	a4,-64(s0)
ffffffe000201a88:	02e7b823          	sd	a4,48(a5)
    vma->vm_filesz = vm_filesz;
ffffffe000201a8c:	fe043783          	ld	a5,-32(s0)
ffffffe000201a90:	fb843703          	ld	a4,-72(s0)
ffffffe000201a94:	02e7bc23          	sd	a4,56(a5)
    vma->vm_flags = flags;
ffffffe000201a98:	fe043783          	ld	a5,-32(s0)
ffffffe000201a9c:	fb043703          	ld	a4,-80(s0)
ffffffe000201aa0:	02e7b423          	sd	a4,40(a5)
    vma->vm_next = NULL;
ffffffe000201aa4:	fe043783          	ld	a5,-32(s0)
ffffffe000201aa8:	0007bc23          	sd	zero,24(a5)
    vma->vm_prev = NULL;  
ffffffe000201aac:	fe043783          	ld	a5,-32(s0)
ffffffe000201ab0:	0207b023          	sd	zero,32(a5)

    // 插入链表（处理空链表的情况）
    if (mm->mmap == NULL) {
ffffffe000201ab4:	fd843783          	ld	a5,-40(s0)
ffffffe000201ab8:	0007b783          	ld	a5,0(a5)
ffffffe000201abc:	00079a63          	bnez	a5,ffffffe000201ad0 <do_mmap+0xc8>
        mm->mmap = vma;
ffffffe000201ac0:	fd843783          	ld	a5,-40(s0)
ffffffe000201ac4:	fe043703          	ld	a4,-32(s0)
ffffffe000201ac8:	00e7b023          	sd	a4,0(a5)
ffffffe000201acc:	0440006f          	j	ffffffe000201b10 <do_mmap+0x108>
    } else {
        struct vm_area_struct* tail = mm->mmap;
ffffffe000201ad0:	fd843783          	ld	a5,-40(s0)
ffffffe000201ad4:	0007b783          	ld	a5,0(a5)
ffffffe000201ad8:	fef43423          	sd	a5,-24(s0)
        while (tail->vm_next) {
ffffffe000201adc:	0100006f          	j	ffffffe000201aec <do_mmap+0xe4>
            tail = tail->vm_next;
ffffffe000201ae0:	fe843783          	ld	a5,-24(s0)
ffffffe000201ae4:	0187b783          	ld	a5,24(a5)
ffffffe000201ae8:	fef43423          	sd	a5,-24(s0)
        while (tail->vm_next) {
ffffffe000201aec:	fe843783          	ld	a5,-24(s0)
ffffffe000201af0:	0187b783          	ld	a5,24(a5)
ffffffe000201af4:	fe0796e3          	bnez	a5,ffffffe000201ae0 <do_mmap+0xd8>
        }
        tail->vm_next = vma;
ffffffe000201af8:	fe843783          	ld	a5,-24(s0)
ffffffe000201afc:	fe043703          	ld	a4,-32(s0)
ffffffe000201b00:	00e7bc23          	sd	a4,24(a5)
        vma->vm_prev = tail;
ffffffe000201b04:	fe043783          	ld	a5,-32(s0)
ffffffe000201b08:	fe843703          	ld	a4,-24(s0)
ffffffe000201b0c:	02e7b023          	sd	a4,32(a5)
    }

    return addr;
ffffffe000201b10:	fd043783          	ld	a5,-48(s0)
}
ffffffe000201b14:	00078513          	mv	a0,a5
ffffffe000201b18:	04813083          	ld	ra,72(sp)
ffffffe000201b1c:	04013403          	ld	s0,64(sp)
ffffffe000201b20:	05010113          	addi	sp,sp,80
ffffffe000201b24:	00008067          	ret

ffffffe000201b28 <do_fork>:

uint64_t do_fork(struct pt_regs* regs){
ffffffe000201b28:	f7010113          	addi	sp,sp,-144
ffffffe000201b2c:	08113423          	sd	ra,136(sp)
ffffffe000201b30:	08813023          	sd	s0,128(sp)
ffffffe000201b34:	09010413          	addi	s0,sp,144
ffffffe000201b38:	f6a43c23          	sd	a0,-136(s0)
    //     printk(RED"[do_fork] reached max task limit\n" RESET);
    //     return -1;
    // }

    // 2.深拷贝task_struct
    struct task_struct* child = (struct task_struct*)kalloc();
ffffffe000201b3c:	fb5fe0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000201b40:	fca43423          	sd	a0,-56(s0)
    if(!child){
ffffffe000201b44:	fc843783          	ld	a5,-56(s0)
ffffffe000201b48:	00079c63          	bnez	a5,ffffffe000201b60 <do_fork+0x38>
        printk(RED"[do_fork] failed to allocate new task_struct\n" RESET);
ffffffe000201b4c:	00005517          	auipc	a0,0x5
ffffffe000201b50:	69c50513          	addi	a0,a0,1692 # ffffffe0002071e8 <_srodata+0x1e8>
ffffffe000201b54:	408020ef          	jal	ffffffe000203f5c <printk>
        return -1;
ffffffe000201b58:	fff00793          	li	a5,-1
ffffffe000201b5c:	30c0006f          	j	ffffffe000201e68 <do_fork+0x340>
    }
    memcpy(child, current, sizeof(struct task_struct));
ffffffe000201b60:	0000c797          	auipc	a5,0xc
ffffffe000201b64:	4b078793          	addi	a5,a5,1200 # ffffffe00020e010 <current>
ffffffe000201b68:	0007b783          	ld	a5,0(a5)
ffffffe000201b6c:	0c000613          	li	a2,192
ffffffe000201b70:	00078593          	mv	a1,a5
ffffffe000201b74:	fc843503          	ld	a0,-56(s0)
ffffffe000201b78:	574020ef          	jal	ffffffe0002040ec <memcpy>

    // 3.修改子进程的基本信息
    child->pid = nr_tasks;
ffffffe000201b7c:	00007797          	auipc	a5,0x7
ffffffe000201b80:	49478793          	addi	a5,a5,1172 # ffffffe000209010 <nr_tasks>
ffffffe000201b84:	0007b703          	ld	a4,0(a5)
ffffffe000201b88:	fc843783          	ld	a5,-56(s0)
ffffffe000201b8c:	00e7bc23          	sd	a4,24(a5)
    child->state = TASK_RUNNING;
ffffffe000201b90:	fc843783          	ld	a5,-56(s0)
ffffffe000201b94:	0007b023          	sd	zero,0(a5)
    child->counter = child->priority;
ffffffe000201b98:	fc843783          	ld	a5,-56(s0)
ffffffe000201b9c:	0107b703          	ld	a4,16(a5)
ffffffe000201ba0:	fc843783          	ld	a5,-56(s0)
ffffffe000201ba4:	00e7b423          	sd	a4,8(a5)

    // 4. 创建新的页表并复制内核页表
    child->pgd = (uint64_t*)kalloc();
ffffffe000201ba8:	f49fe0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000201bac:	00050713          	mv	a4,a0
ffffffe000201bb0:	fc843783          	ld	a5,-56(s0)
ffffffe000201bb4:	0ae7b423          	sd	a4,168(a5)
    memcpy(child->pgd, swapper_pg_dir, PGSIZE);
ffffffe000201bb8:	fc843783          	ld	a5,-56(s0)
ffffffe000201bbc:	0a87b783          	ld	a5,168(a5)
ffffffe000201bc0:	00001637          	lui	a2,0x1
ffffffe000201bc4:	0000e597          	auipc	a1,0xe
ffffffe000201bc8:	43c58593          	addi	a1,a1,1084 # ffffffe000210000 <swapper_pg_dir>
ffffffe000201bcc:	00078513          	mv	a0,a5
ffffffe000201bd0:	51c020ef          	jal	ffffffe0002040ec <memcpy>

    // 5. 遍历父进程VMA，并遍历父进程页表
    struct vm_area_struct* parent_vma = current->mm.mmap;
ffffffe000201bd4:	0000c797          	auipc	a5,0xc
ffffffe000201bd8:	43c78793          	addi	a5,a5,1084 # ffffffe00020e010 <current>
ffffffe000201bdc:	0007b783          	ld	a5,0(a5)
ffffffe000201be0:	0b07b783          	ld	a5,176(a5)
ffffffe000201be4:	fef43423          	sd	a5,-24(s0)
    struct vm_area_struct* prev_vma = NULL;
ffffffe000201be8:	fe043023          	sd	zero,-32(s0)
    while(parent_vma){
ffffffe000201bec:	0940006f          	j	ffffffe000201c80 <do_fork+0x158>
        struct vm_area_struct* new_vma = (struct vm_area_struct*)kalloc();
ffffffe000201bf0:	f01fe0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000201bf4:	f8a43023          	sd	a0,-128(s0)
        if(!new_vma){
ffffffe000201bf8:	f8043783          	ld	a5,-128(s0)
ffffffe000201bfc:	00079c63          	bnez	a5,ffffffe000201c14 <do_fork+0xec>
            printk(RED"[do_fork] failed to allocate new vma\n" RESET);
ffffffe000201c00:	00005517          	auipc	a0,0x5
ffffffe000201c04:	62050513          	addi	a0,a0,1568 # ffffffe000207220 <_srodata+0x220>
ffffffe000201c08:	354020ef          	jal	ffffffe000203f5c <printk>
            return -1;
ffffffe000201c0c:	fff00793          	li	a5,-1
ffffffe000201c10:	2580006f          	j	ffffffe000201e68 <do_fork+0x340>
        }
        memcpy(new_vma, parent_vma, sizeof(struct vm_area_struct));
ffffffe000201c14:	04000613          	li	a2,64
ffffffe000201c18:	fe843583          	ld	a1,-24(s0)
ffffffe000201c1c:	f8043503          	ld	a0,-128(s0)
ffffffe000201c20:	4cc020ef          	jal	ffffffe0002040ec <memcpy>
        new_vma->vm_mm = &child->mm;
ffffffe000201c24:	fc843783          	ld	a5,-56(s0)
ffffffe000201c28:	0b078713          	addi	a4,a5,176
ffffffe000201c2c:	f8043783          	ld	a5,-128(s0)
ffffffe000201c30:	00e7b023          	sd	a4,0(a5)
        new_vma->vm_next = NULL;
ffffffe000201c34:	f8043783          	ld	a5,-128(s0)
ffffffe000201c38:	0007bc23          	sd	zero,24(a5)
        new_vma->vm_prev = prev_vma;
ffffffe000201c3c:	f8043783          	ld	a5,-128(s0)
ffffffe000201c40:	fe043703          	ld	a4,-32(s0)
ffffffe000201c44:	02e7b023          	sd	a4,32(a5)

        if(prev_vma){
ffffffe000201c48:	fe043783          	ld	a5,-32(s0)
ffffffe000201c4c:	00078a63          	beqz	a5,ffffffe000201c60 <do_fork+0x138>
            prev_vma->vm_next = new_vma;
ffffffe000201c50:	fe043783          	ld	a5,-32(s0)
ffffffe000201c54:	f8043703          	ld	a4,-128(s0)
ffffffe000201c58:	00e7bc23          	sd	a4,24(a5)
ffffffe000201c5c:	0100006f          	j	ffffffe000201c6c <do_fork+0x144>
        } else {
            child->mm.mmap = new_vma;
ffffffe000201c60:	fc843783          	ld	a5,-56(s0)
ffffffe000201c64:	f8043703          	ld	a4,-128(s0)
ffffffe000201c68:	0ae7b823          	sd	a4,176(a5)
        }

        prev_vma = new_vma;
ffffffe000201c6c:	f8043783          	ld	a5,-128(s0)
ffffffe000201c70:	fef43023          	sd	a5,-32(s0)
        parent_vma = parent_vma->vm_next;
ffffffe000201c74:	fe843783          	ld	a5,-24(s0)
ffffffe000201c78:	0187b783          	ld	a5,24(a5)
ffffffe000201c7c:	fef43423          	sd	a5,-24(s0)
    while(parent_vma){
ffffffe000201c80:	fe843783          	ld	a5,-24(s0)
ffffffe000201c84:	f60796e3          	bnez	a5,ffffffe000201bf0 <do_fork+0xc8>
    }

    // 6. Copy-on-write
    parent_vma = current->mm.mmap;
ffffffe000201c88:	0000c797          	auipc	a5,0xc
ffffffe000201c8c:	38878793          	addi	a5,a5,904 # ffffffe00020e010 <current>
ffffffe000201c90:	0007b783          	ld	a5,0(a5)
ffffffe000201c94:	0b07b783          	ld	a5,176(a5)
ffffffe000201c98:	fef43423          	sd	a5,-24(s0)
    struct vm_area_struct* child_vma = child->mm.mmap;
ffffffe000201c9c:	fc843783          	ld	a5,-56(s0)
ffffffe000201ca0:	0b07b783          	ld	a5,176(a5)
ffffffe000201ca4:	fcf43c23          	sd	a5,-40(s0)
    while(parent_vma && child_vma){
ffffffe000201ca8:	1040006f          	j	ffffffe000201dac <do_fork+0x284>
        uint64_t va_start = parent_vma->vm_start;
ffffffe000201cac:	fe843783          	ld	a5,-24(s0)
ffffffe000201cb0:	0087b783          	ld	a5,8(a5)
ffffffe000201cb4:	fcf43023          	sd	a5,-64(s0)
        uint64_t va_end = parent_vma->vm_end;
ffffffe000201cb8:	fe843783          	ld	a5,-24(s0)
ffffffe000201cbc:	0107b783          	ld	a5,16(a5)
ffffffe000201cc0:	faf43c23          	sd	a5,-72(s0)

        for(uint64_t va = va_start; va < va_end; va+=PGSIZE){
ffffffe000201cc4:	fc043783          	ld	a5,-64(s0)
ffffffe000201cc8:	fcf43823          	sd	a5,-48(s0)
ffffffe000201ccc:	0bc0006f          	j	ffffffe000201d88 <do_fork+0x260>
            uint64_t parent_pte = get_pte(current->pgd, va);
ffffffe000201cd0:	0000c797          	auipc	a5,0xc
ffffffe000201cd4:	34078793          	addi	a5,a5,832 # ffffffe00020e010 <current>
ffffffe000201cd8:	0007b783          	ld	a5,0(a5)
ffffffe000201cdc:	0a87b783          	ld	a5,168(a5)
ffffffe000201ce0:	fd043583          	ld	a1,-48(s0)
ffffffe000201ce4:	00078513          	mv	a0,a5
ffffffe000201ce8:	268010ef          	jal	ffffffe000202f50 <get_pte>
ffffffe000201cec:	faa43823          	sd	a0,-80(s0)
            if(parent_pte & PTE_V){//valid页表项有效
ffffffe000201cf0:	fb043783          	ld	a5,-80(s0)
ffffffe000201cf4:	0017f793          	andi	a5,a5,1
ffffffe000201cf8:	08078063          	beqz	a5,ffffffe000201d78 <do_fork+0x250>
                uint64_t pa = (parent_pte >> 10) << 12; //提取物理地址(>>10去除标志位,<<12页面大小是4KB)
ffffffe000201cfc:	fb043783          	ld	a5,-80(s0)
ffffffe000201d00:	00a7d793          	srli	a5,a5,0xa
ffffffe000201d04:	00c79793          	slli	a5,a5,0xc
ffffffe000201d08:	faf43423          	sd	a5,-88(s0)

                // 拷贝内容(使用虚拟地址)
                uint64_t* new_page = (uint64_t*)alloc_page();
ffffffe000201d0c:	d71fe0ef          	jal	ffffffe000200a7c <alloc_page>
ffffffe000201d10:	faa43023          	sd	a0,-96(s0)
                memcpy((void*)new_page,(void*)pa + PA2VA_OFFSET, PGSIZE);
ffffffe000201d14:	fa843703          	ld	a4,-88(s0)
ffffffe000201d18:	fbf00793          	li	a5,-65
ffffffe000201d1c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201d20:	00f707b3          	add	a5,a4,a5
ffffffe000201d24:	00001637          	lui	a2,0x1
ffffffe000201d28:	00078593          	mv	a1,a5
ffffffe000201d2c:	fa043503          	ld	a0,-96(s0)
ffffffe000201d30:	3bc020ef          	jal	ffffffe0002040ec <memcpy>

                // 在子进程页表中建立映射
                uint64_t perm = parent_pte & 0x3FF; //保留权限位(低10位)
ffffffe000201d34:	fb043783          	ld	a5,-80(s0)
ffffffe000201d38:	3ff7f793          	andi	a5,a5,1023
ffffffe000201d3c:	f8f43c23          	sd	a5,-104(s0)
                create_mapping(child->pgd, va, (uint64_t)new_page - PA2VA_OFFSET, PGSIZE, perm);
ffffffe000201d40:	fc843783          	ld	a5,-56(s0)
ffffffe000201d44:	0a87b503          	ld	a0,168(a5)
ffffffe000201d48:	fa043703          	ld	a4,-96(s0)
ffffffe000201d4c:	04100793          	li	a5,65
ffffffe000201d50:	01f79793          	slli	a5,a5,0x1f
ffffffe000201d54:	00f707b3          	add	a5,a4,a5
ffffffe000201d58:	f9843703          	ld	a4,-104(s0)
ffffffe000201d5c:	000016b7          	lui	a3,0x1
ffffffe000201d60:	00078613          	mv	a2,a5
ffffffe000201d64:	fd043583          	ld	a1,-48(s0)
ffffffe000201d68:	68d000ef          	jal	ffffffe000202bf4 <create_mapping>
                printk("copy one page");
ffffffe000201d6c:	00005517          	auipc	a0,0x5
ffffffe000201d70:	4e450513          	addi	a0,a0,1252 # ffffffe000207250 <_srodata+0x250>
ffffffe000201d74:	1e8020ef          	jal	ffffffe000203f5c <printk>
        for(uint64_t va = va_start; va < va_end; va+=PGSIZE){
ffffffe000201d78:	fd043703          	ld	a4,-48(s0)
ffffffe000201d7c:	000017b7          	lui	a5,0x1
ffffffe000201d80:	00f707b3          	add	a5,a4,a5
ffffffe000201d84:	fcf43823          	sd	a5,-48(s0)
ffffffe000201d88:	fd043703          	ld	a4,-48(s0)
ffffffe000201d8c:	fb843783          	ld	a5,-72(s0)
ffffffe000201d90:	f4f760e3          	bltu	a4,a5,ffffffe000201cd0 <do_fork+0x1a8>
            }
        }
        parent_vma = parent_vma->vm_next;
ffffffe000201d94:	fe843783          	ld	a5,-24(s0)
ffffffe000201d98:	0187b783          	ld	a5,24(a5) # 1018 <PGSIZE+0x18>
ffffffe000201d9c:	fef43423          	sd	a5,-24(s0)
        child_vma = child_vma->vm_next;
ffffffe000201da0:	fd843783          	ld	a5,-40(s0)
ffffffe000201da4:	0187b783          	ld	a5,24(a5)
ffffffe000201da8:	fcf43c23          	sd	a5,-40(s0)
    while(parent_vma && child_vma){
ffffffe000201dac:	fe843783          	ld	a5,-24(s0)
ffffffe000201db0:	00078663          	beqz	a5,ffffffe000201dbc <do_fork+0x294>
ffffffe000201db4:	fd843783          	ld	a5,-40(s0)
ffffffe000201db8:	ee079ae3          	bnez	a5,ffffffe000201cac <do_fork+0x184>
    }

    // 7. 设置子进程返回的上下文
    child->thread.ra = (uint64_t)__ret_from_fork;
ffffffe000201dbc:	ffffe717          	auipc	a4,0xffffe
ffffffe000201dc0:	39c70713          	addi	a4,a4,924 # ffffffe000200158 <__ret_from_fork>
ffffffe000201dc4:	fc843783          	ld	a5,-56(s0)
ffffffe000201dc8:	02e7b023          	sd	a4,32(a5)

    // 设置子进程的内核栈指针
    //struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - sizeof(struct pt_regs));
    struct pt_regs* child_regs = (struct pt_regs*)((uint64_t)child + PGSIZE - 256);
ffffffe000201dcc:	fc843703          	ld	a4,-56(s0)
ffffffe000201dd0:	000017b7          	lui	a5,0x1
ffffffe000201dd4:	f0078793          	addi	a5,a5,-256 # f00 <PGSIZE-0x100>
ffffffe000201dd8:	00f707b3          	add	a5,a4,a5
ffffffe000201ddc:	f8f43823          	sd	a5,-112(s0)
    
    child->thread.sp = (uint64_t)child_regs;
ffffffe000201de0:	f9043703          	ld	a4,-112(s0)
ffffffe000201de4:	fc843783          	ld	a5,-56(s0)
ffffffe000201de8:	02e7b423          	sd	a4,40(a5)
    //child->thread.sscratch = current->thread.sscratch; //父进程和子进程使用相同的trap处理方法，进程共享

    uint64_t user_sp;
    asm volatile("csrr %0, sscratch" : "=r" (user_sp)); //获取用户栈指针
ffffffe000201dec:	140027f3          	csrr	a5,sscratch
ffffffe000201df0:	f8f43423          	sd	a5,-120(s0)
    child->thread.sscratch = user_sp; //设置子进程的用户栈指针
ffffffe000201df4:	fc843783          	ld	a5,-56(s0)
ffffffe000201df8:	f8843703          	ld	a4,-120(s0)
ffffffe000201dfc:	0ae7b023          	sd	a4,160(a5)

    // 设置子进程的pt_regs
    memcpy(child_regs, regs, sizeof(struct pt_regs));
ffffffe000201e00:	10000613          	li	a2,256
ffffffe000201e04:	f7843583          	ld	a1,-136(s0)
ffffffe000201e08:	f9043503          	ld	a0,-112(s0)
ffffffe000201e0c:	2e0020ef          	jal	ffffffe0002040ec <memcpy>
    child_regs->x10 = 0; //子进程返回值为0
ffffffe000201e10:	f9043783          	ld	a5,-112(s0)
ffffffe000201e14:	0407b023          	sd	zero,64(a5)
    child_regs->sepc += 4;//跳过ecall指令，防止卡死
ffffffe000201e18:	f9043783          	ld	a5,-112(s0)
ffffffe000201e1c:	0f87b783          	ld	a5,248(a5)
ffffffe000201e20:	00478713          	addi	a4,a5,4
ffffffe000201e24:	f9043783          	ld	a5,-112(s0)
ffffffe000201e28:	0ee7bc23          	sd	a4,248(a5)

    // 8. 将子进程放入任务数组
    task[nr_tasks++] = child;
ffffffe000201e2c:	00007797          	auipc	a5,0x7
ffffffe000201e30:	1e478793          	addi	a5,a5,484 # ffffffe000209010 <nr_tasks>
ffffffe000201e34:	0007b783          	ld	a5,0(a5)
ffffffe000201e38:	00178693          	addi	a3,a5,1
ffffffe000201e3c:	00007717          	auipc	a4,0x7
ffffffe000201e40:	1d470713          	addi	a4,a4,468 # ffffffe000209010 <nr_tasks>
ffffffe000201e44:	00d73023          	sd	a3,0(a4)
ffffffe000201e48:	0000c717          	auipc	a4,0xc
ffffffe000201e4c:	20070713          	addi	a4,a4,512 # ffffffe00020e048 <task>
ffffffe000201e50:	00379793          	slli	a5,a5,0x3
ffffffe000201e54:	00f707b3          	add	a5,a4,a5
ffffffe000201e58:	fc843703          	ld	a4,-56(s0)
ffffffe000201e5c:	00e7b023          	sd	a4,0(a5)

    // printk(GREEN "\n[PID = %d] forked from [PID = %d]\n\n" RESET, child->pid, current->pid);
    return child->pid; // 父进程返回子进程的 PID
ffffffe000201e60:	fc843783          	ld	a5,-56(s0)
ffffffe000201e64:	0187b783          	ld	a5,24(a5)
ffffffe000201e68:	00078513          	mv	a0,a5
ffffffe000201e6c:	08813083          	ld	ra,136(sp)
ffffffe000201e70:	08013403          	ld	s0,128(sp)
ffffffe000201e74:	09010113          	addi	sp,sp,144
ffffffe000201e78:	00008067          	ret

ffffffe000201e7c <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000201e7c:	f8010113          	addi	sp,sp,-128
ffffffe000201e80:	06813c23          	sd	s0,120(sp)
ffffffe000201e84:	06913823          	sd	s1,112(sp)
ffffffe000201e88:	08010413          	addi	s0,sp,128
ffffffe000201e8c:	faa43c23          	sd	a0,-72(s0)
ffffffe000201e90:	fab43823          	sd	a1,-80(s0)
ffffffe000201e94:	fac43423          	sd	a2,-88(s0)
ffffffe000201e98:	fad43023          	sd	a3,-96(s0)
ffffffe000201e9c:	f8e43c23          	sd	a4,-104(s0)
ffffffe000201ea0:	f8f43823          	sd	a5,-112(s0)
ffffffe000201ea4:	f9043423          	sd	a6,-120(s0)
ffffffe000201ea8:	f9143023          	sd	a7,-128(s0)
    //#error Unimplemented
    struct sbiret ret;
    uint64_t error;
    uint64_t value;

    asm volatile(
ffffffe000201eac:	fb843583          	ld	a1,-72(s0)
ffffffe000201eb0:	fb043503          	ld	a0,-80(s0)
ffffffe000201eb4:	fa843e03          	ld	t3,-88(s0)
ffffffe000201eb8:	fa043e83          	ld	t4,-96(s0)
ffffffe000201ebc:	f9843f03          	ld	t5,-104(s0)
ffffffe000201ec0:	f9043f83          	ld	t6,-112(s0)
ffffffe000201ec4:	f8843283          	ld	t0,-120(s0)
ffffffe000201ec8:	f8043483          	ld	s1,-128(s0)
ffffffe000201ecc:	00058893          	mv	a7,a1
ffffffe000201ed0:	00050813          	mv	a6,a0
ffffffe000201ed4:	000e0513          	mv	a0,t3
ffffffe000201ed8:	000e8593          	mv	a1,t4
ffffffe000201edc:	000f0613          	mv	a2,t5
ffffffe000201ee0:	000f8693          	mv	a3,t6
ffffffe000201ee4:	00028713          	mv	a4,t0
ffffffe000201ee8:	00048793          	mv	a5,s1
ffffffe000201eec:	00000073          	ecall
ffffffe000201ef0:	00050513          	mv	a0,a0
ffffffe000201ef4:	00058593          	mv	a1,a1
ffffffe000201ef8:	fea43423          	sd	a0,-24(s0)
ffffffe000201efc:	feb43023          	sd	a1,-32(s0)
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory", "a2", "a3", "a4", "a5", "a6", "a7"
    );

    ret.error = error;
ffffffe000201f00:	fe843783          	ld	a5,-24(s0)
ffffffe000201f04:	fcf43023          	sd	a5,-64(s0)
    ret.value = value;
ffffffe000201f08:	fe043783          	ld	a5,-32(s0)
ffffffe000201f0c:	fcf43423          	sd	a5,-56(s0)
    return ret;
ffffffe000201f10:	fc043783          	ld	a5,-64(s0)
ffffffe000201f14:	fcf43823          	sd	a5,-48(s0)
ffffffe000201f18:	fc843783          	ld	a5,-56(s0)
ffffffe000201f1c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201f20:	fd043703          	ld	a4,-48(s0)
ffffffe000201f24:	fd843783          	ld	a5,-40(s0)
ffffffe000201f28:	00070313          	mv	t1,a4
ffffffe000201f2c:	00078393          	mv	t2,a5
ffffffe000201f30:	00030713          	mv	a4,t1
ffffffe000201f34:	00038793          	mv	a5,t2
}
ffffffe000201f38:	00070513          	mv	a0,a4
ffffffe000201f3c:	00078593          	mv	a1,a5
ffffffe000201f40:	07813403          	ld	s0,120(sp)
ffffffe000201f44:	07013483          	ld	s1,112(sp)
ffffffe000201f48:	08010113          	addi	sp,sp,128
ffffffe000201f4c:	00008067          	ret

ffffffe000201f50 <sbi_set_timer>:
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct sbiret sbi_set_timer(uint64_t stime_value){
ffffffe000201f50:	fc010113          	addi	sp,sp,-64
ffffffe000201f54:	02113c23          	sd	ra,56(sp)
ffffffe000201f58:	02813823          	sd	s0,48(sp)
ffffffe000201f5c:	03213423          	sd	s2,40(sp)
ffffffe000201f60:	03313023          	sd	s3,32(sp)
ffffffe000201f64:	04010413          	addi	s0,sp,64
ffffffe000201f68:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000201f6c:	00000893          	li	a7,0
ffffffe000201f70:	00000813          	li	a6,0
ffffffe000201f74:	00000793          	li	a5,0
ffffffe000201f78:	00000713          	li	a4,0
ffffffe000201f7c:	00000693          	li	a3,0
ffffffe000201f80:	fc843603          	ld	a2,-56(s0)
ffffffe000201f84:	00000593          	li	a1,0
ffffffe000201f88:	54495537          	lui	a0,0x54495
ffffffe000201f8c:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000201f90:	eedff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe000201f94:	00050713          	mv	a4,a0
ffffffe000201f98:	00058793          	mv	a5,a1
ffffffe000201f9c:	fce43823          	sd	a4,-48(s0)
ffffffe000201fa0:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201fa4:	fd043703          	ld	a4,-48(s0)
ffffffe000201fa8:	fd843783          	ld	a5,-40(s0)
ffffffe000201fac:	00070913          	mv	s2,a4
ffffffe000201fb0:	00078993          	mv	s3,a5
ffffffe000201fb4:	00090713          	mv	a4,s2
ffffffe000201fb8:	00098793          	mv	a5,s3
}
ffffffe000201fbc:	00070513          	mv	a0,a4
ffffffe000201fc0:	00078593          	mv	a1,a5
ffffffe000201fc4:	03813083          	ld	ra,56(sp)
ffffffe000201fc8:	03013403          	ld	s0,48(sp)
ffffffe000201fcc:	02813903          	ld	s2,40(sp)
ffffffe000201fd0:	02013983          	ld	s3,32(sp)
ffffffe000201fd4:	04010113          	addi	sp,sp,64
ffffffe000201fd8:	00008067          	ret

ffffffe000201fdc <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000201fdc:	fc010113          	addi	sp,sp,-64
ffffffe000201fe0:	02113c23          	sd	ra,56(sp)
ffffffe000201fe4:	02813823          	sd	s0,48(sp)
ffffffe000201fe8:	03213423          	sd	s2,40(sp)
ffffffe000201fec:	03313023          	sd	s3,32(sp)
ffffffe000201ff0:	04010413          	addi	s0,sp,64
ffffffe000201ff4:	00050793          	mv	a5,a0
ffffffe000201ff8:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
ffffffe000201ffc:	fcf44603          	lbu	a2,-49(s0)
ffffffe000202000:	00000893          	li	a7,0
ffffffe000202004:	00000813          	li	a6,0
ffffffe000202008:	00000793          	li	a5,0
ffffffe00020200c:	00000713          	li	a4,0
ffffffe000202010:	00000693          	li	a3,0
ffffffe000202014:	00200593          	li	a1,2
ffffffe000202018:	44424537          	lui	a0,0x44424
ffffffe00020201c:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000202020:	e5dff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe000202024:	00050713          	mv	a4,a0
ffffffe000202028:	00058793          	mv	a5,a1
ffffffe00020202c:	fce43823          	sd	a4,-48(s0)
ffffffe000202030:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202034:	fd043703          	ld	a4,-48(s0)
ffffffe000202038:	fd843783          	ld	a5,-40(s0)
ffffffe00020203c:	00070913          	mv	s2,a4
ffffffe000202040:	00078993          	mv	s3,a5
ffffffe000202044:	00090713          	mv	a4,s2
ffffffe000202048:	00098793          	mv	a5,s3
}
ffffffe00020204c:	00070513          	mv	a0,a4
ffffffe000202050:	00078593          	mv	a1,a5
ffffffe000202054:	03813083          	ld	ra,56(sp)
ffffffe000202058:	03013403          	ld	s0,48(sp)
ffffffe00020205c:	02813903          	ld	s2,40(sp)
ffffffe000202060:	02013983          	ld	s3,32(sp)
ffffffe000202064:	04010113          	addi	sp,sp,64
ffffffe000202068:	00008067          	ret

ffffffe00020206c <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
ffffffe00020206c:	fc010113          	addi	sp,sp,-64
ffffffe000202070:	02113c23          	sd	ra,56(sp)
ffffffe000202074:	02813823          	sd	s0,48(sp)
ffffffe000202078:	03213423          	sd	s2,40(sp)
ffffffe00020207c:	03313023          	sd	s3,32(sp)
ffffffe000202080:	04010413          	addi	s0,sp,64
ffffffe000202084:	fca43423          	sd	a0,-56(s0)
ffffffe000202088:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
ffffffe00020208c:	fc843603          	ld	a2,-56(s0)
ffffffe000202090:	00000893          	li	a7,0
ffffffe000202094:	00000813          	li	a6,0
ffffffe000202098:	00000793          	li	a5,0
ffffffe00020209c:	00000713          	li	a4,0
ffffffe0002020a0:	fc043683          	ld	a3,-64(s0)
ffffffe0002020a4:	00000593          	li	a1,0
ffffffe0002020a8:	44424537          	lui	a0,0x44424
ffffffe0002020ac:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002020b0:	dcdff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe0002020b4:	00050713          	mv	a4,a0
ffffffe0002020b8:	00058793          	mv	a5,a1
ffffffe0002020bc:	fce43823          	sd	a4,-48(s0)
ffffffe0002020c0:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002020c4:	fd043703          	ld	a4,-48(s0)
ffffffe0002020c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002020cc:	00070913          	mv	s2,a4
ffffffe0002020d0:	00078993          	mv	s3,a5
ffffffe0002020d4:	00090713          	mv	a4,s2
ffffffe0002020d8:	00098793          	mv	a5,s3
}
ffffffe0002020dc:	00070513          	mv	a0,a4
ffffffe0002020e0:	00078593          	mv	a1,a5
ffffffe0002020e4:	03813083          	ld	ra,56(sp)
ffffffe0002020e8:	03013403          	ld	s0,48(sp)
ffffffe0002020ec:	02813903          	ld	s2,40(sp)
ffffffe0002020f0:	02013983          	ld	s3,32(sp)
ffffffe0002020f4:	04010113          	addi	sp,sp,64
ffffffe0002020f8:	00008067          	ret

ffffffe0002020fc <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
ffffffe0002020fc:	fc010113          	addi	sp,sp,-64
ffffffe000202100:	02113c23          	sd	ra,56(sp)
ffffffe000202104:	02813823          	sd	s0,48(sp)
ffffffe000202108:	03213423          	sd	s2,40(sp)
ffffffe00020210c:	03313023          	sd	s3,32(sp)
ffffffe000202110:	04010413          	addi	s0,sp,64
ffffffe000202114:	fca43423          	sd	a0,-56(s0)
ffffffe000202118:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
ffffffe00020211c:	fc843603          	ld	a2,-56(s0)
ffffffe000202120:	00000893          	li	a7,0
ffffffe000202124:	00000813          	li	a6,0
ffffffe000202128:	00000793          	li	a5,0
ffffffe00020212c:	00000713          	li	a4,0
ffffffe000202130:	fc043683          	ld	a3,-64(s0)
ffffffe000202134:	00100593          	li	a1,1
ffffffe000202138:	44424537          	lui	a0,0x44424
ffffffe00020213c:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000202140:	d3dff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe000202144:	00050713          	mv	a4,a0
ffffffe000202148:	00058793          	mv	a5,a1
ffffffe00020214c:	fce43823          	sd	a4,-48(s0)
ffffffe000202150:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202154:	fd043703          	ld	a4,-48(s0)
ffffffe000202158:	fd843783          	ld	a5,-40(s0)
ffffffe00020215c:	00070913          	mv	s2,a4
ffffffe000202160:	00078993          	mv	s3,a5
ffffffe000202164:	00090713          	mv	a4,s2
ffffffe000202168:	00098793          	mv	a5,s3
}
ffffffe00020216c:	00070513          	mv	a0,a4
ffffffe000202170:	00078593          	mv	a1,a5
ffffffe000202174:	03813083          	ld	ra,56(sp)
ffffffe000202178:	03013403          	ld	s0,48(sp)
ffffffe00020217c:	02813903          	ld	s2,40(sp)
ffffffe000202180:	02013983          	ld	s3,32(sp)
ffffffe000202184:	04010113          	addi	sp,sp,64
ffffffe000202188:	00008067          	ret

ffffffe00020218c <sbi_debug_console_read>:

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
ffffffe00020218c:	fb010113          	addi	sp,sp,-80
ffffffe000202190:	04113423          	sd	ra,72(sp)
ffffffe000202194:	04813023          	sd	s0,64(sp)
ffffffe000202198:	03213c23          	sd	s2,56(sp)
ffffffe00020219c:	03313823          	sd	s3,48(sp)
ffffffe0002021a0:	05010413          	addi	s0,sp,80
ffffffe0002021a4:	fca43423          	sd	a0,-56(s0)
ffffffe0002021a8:	fcb43023          	sd	a1,-64(s0)
ffffffe0002021ac:	fac43c23          	sd	a2,-72(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, num_bytes, base_addr_lo, base_addr_hi, 0, 0, 0);
ffffffe0002021b0:	00000893          	li	a7,0
ffffffe0002021b4:	00000813          	li	a6,0
ffffffe0002021b8:	00000793          	li	a5,0
ffffffe0002021bc:	fb843703          	ld	a4,-72(s0)
ffffffe0002021c0:	fc043683          	ld	a3,-64(s0)
ffffffe0002021c4:	fc843603          	ld	a2,-56(s0)
ffffffe0002021c8:	00100593          	li	a1,1
ffffffe0002021cc:	44424537          	lui	a0,0x44424
ffffffe0002021d0:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002021d4:	ca9ff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe0002021d8:	00050713          	mv	a4,a0
ffffffe0002021dc:	00058793          	mv	a5,a1
ffffffe0002021e0:	fce43823          	sd	a4,-48(s0)
ffffffe0002021e4:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002021e8:	fd043703          	ld	a4,-48(s0)
ffffffe0002021ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002021f0:	00070913          	mv	s2,a4
ffffffe0002021f4:	00078993          	mv	s3,a5
ffffffe0002021f8:	00090713          	mv	a4,s2
ffffffe0002021fc:	00098793          	mv	a5,s3
}
ffffffe000202200:	00070513          	mv	a0,a4
ffffffe000202204:	00078593          	mv	a1,a5
ffffffe000202208:	04813083          	ld	ra,72(sp)
ffffffe00020220c:	04013403          	ld	s0,64(sp)
ffffffe000202210:	03813903          	ld	s2,56(sp)
ffffffe000202214:	03013983          	ld	s3,48(sp)
ffffffe000202218:	05010113          	addi	sp,sp,80
ffffffe00020221c:	00008067          	ret

ffffffe000202220 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe000202220:	fc010113          	addi	sp,sp,-64
ffffffe000202224:	02113c23          	sd	ra,56(sp)
ffffffe000202228:	02813823          	sd	s0,48(sp)
ffffffe00020222c:	03213423          	sd	s2,40(sp)
ffffffe000202230:	03313023          	sd	s3,32(sp)
ffffffe000202234:	04010413          	addi	s0,sp,64
ffffffe000202238:	00050793          	mv	a5,a0
ffffffe00020223c:	00058713          	mv	a4,a1
ffffffe000202240:	fcf42623          	sw	a5,-52(s0)
ffffffe000202244:	00070793          	mv	a5,a4
ffffffe000202248:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe00020224c:	fcc46603          	lwu	a2,-52(s0)
ffffffe000202250:	fc846683          	lwu	a3,-56(s0)
ffffffe000202254:	00000893          	li	a7,0
ffffffe000202258:	00000813          	li	a6,0
ffffffe00020225c:	00000793          	li	a5,0
ffffffe000202260:	00000713          	li	a4,0
ffffffe000202264:	00000593          	li	a1,0
ffffffe000202268:	53525537          	lui	a0,0x53525
ffffffe00020226c:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000202270:	c0dff0ef          	jal	ffffffe000201e7c <sbi_ecall>
ffffffe000202274:	00050713          	mv	a4,a0
ffffffe000202278:	00058793          	mv	a5,a1
ffffffe00020227c:	fce43823          	sd	a4,-48(s0)
ffffffe000202280:	fcf43c23          	sd	a5,-40(s0)
ffffffe000202284:	fd043703          	ld	a4,-48(s0)
ffffffe000202288:	fd843783          	ld	a5,-40(s0)
ffffffe00020228c:	00070913          	mv	s2,a4
ffffffe000202290:	00078993          	mv	s3,a5
ffffffe000202294:	00090713          	mv	a4,s2
ffffffe000202298:	00098793          	mv	a5,s3
ffffffe00020229c:	00070513          	mv	a0,a4
ffffffe0002022a0:	00078593          	mv	a1,a5
ffffffe0002022a4:	03813083          	ld	ra,56(sp)
ffffffe0002022a8:	03013403          	ld	s0,48(sp)
ffffffe0002022ac:	02813903          	ld	s2,40(sp)
ffffffe0002022b0:	02013983          	ld	s3,32(sp)
ffffffe0002022b4:	04010113          	addi	sp,sp,64
ffffffe0002022b8:	00008067          	ret

ffffffe0002022bc <sys_write>:
/*
fd == 0：标准输入（stdin）
fd == 1：标准输出（stdout）
fd == 2：标准错误输出（stderr）
*/
uint64_t sys_write(unsigned int fd, const char *buf, size_t count){
ffffffe0002022bc:	fc010113          	addi	sp,sp,-64
ffffffe0002022c0:	02113c23          	sd	ra,56(sp)
ffffffe0002022c4:	02813823          	sd	s0,48(sp)
ffffffe0002022c8:	04010413          	addi	s0,sp,64
ffffffe0002022cc:	00050793          	mv	a5,a0
ffffffe0002022d0:	fcb43823          	sd	a1,-48(s0)
ffffffe0002022d4:	fcc43423          	sd	a2,-56(s0)
ffffffe0002022d8:	fcf42e23          	sw	a5,-36(s0)
    if(fd >= MAX_FILE_NUMBER){
ffffffe0002022dc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002022e0:	0007871b          	sext.w	a4,a5
ffffffe0002022e4:	00f00793          	li	a5,15
ffffffe0002022e8:	00e7f663          	bgeu	a5,a4,ffffffe0002022f4 <sys_write+0x38>
        return -1;
ffffffe0002022ec:	fff00793          	li	a5,-1
ffffffe0002022f0:	09c0006f          	j	ffffffe00020238c <sys_write+0xd0>
    }
    struct file *file = &(current->files->fd_array[fd]);
ffffffe0002022f4:	0000c797          	auipc	a5,0xc
ffffffe0002022f8:	d1c78793          	addi	a5,a5,-740 # ffffffe00020e010 <current>
ffffffe0002022fc:	0007b783          	ld	a5,0(a5)
ffffffe000202300:	0b87b683          	ld	a3,184(a5)
ffffffe000202304:	fdc46703          	lwu	a4,-36(s0)
ffffffe000202308:	00070793          	mv	a5,a4
ffffffe00020230c:	00479793          	slli	a5,a5,0x4
ffffffe000202310:	00e787b3          	add	a5,a5,a4
ffffffe000202314:	00379793          	slli	a5,a5,0x3
ffffffe000202318:	00f687b3          	add	a5,a3,a5
ffffffe00020231c:	fef43423          	sd	a5,-24(s0)
    if(file->opened == 0){
ffffffe000202320:	fe843783          	ld	a5,-24(s0)
ffffffe000202324:	0007a783          	lw	a5,0(a5)
ffffffe000202328:	00079c63          	bnez	a5,ffffffe000202340 <sys_write+0x84>
        printk(RED"file not opened\n" RESET);
ffffffe00020232c:	00005517          	auipc	a0,0x5
ffffffe000202330:	f3450513          	addi	a0,a0,-204 # ffffffe000207260 <_srodata+0x260>
ffffffe000202334:	429010ef          	jal	ffffffe000203f5c <printk>
        return ERROR_FILE_NOT_OPEN;
ffffffe000202338:	0ff00793          	li	a5,255
ffffffe00020233c:	0500006f          	j	ffffffe00020238c <sys_write+0xd0>
    }else{
        if(!(file->perms & FILE_WRITABLE)){
ffffffe000202340:	fe843783          	ld	a5,-24(s0)
ffffffe000202344:	0047a783          	lw	a5,4(a5)
ffffffe000202348:	0027f793          	andi	a5,a5,2
ffffffe00020234c:	0007879b          	sext.w	a5,a5
ffffffe000202350:	00079663          	bnez	a5,ffffffe00020235c <sys_write+0xa0>
            return -1;
ffffffe000202354:	fff00793          	li	a5,-1
ffffffe000202358:	0340006f          	j	ffffffe00020238c <sys_write+0xd0>
        }
        if(file->write){
ffffffe00020235c:	fe843783          	ld	a5,-24(s0)
ffffffe000202360:	0287b783          	ld	a5,40(a5)
ffffffe000202364:	02078263          	beqz	a5,ffffffe000202388 <sys_write+0xcc>
            return file->write(file, buf, count);
ffffffe000202368:	fe843783          	ld	a5,-24(s0)
ffffffe00020236c:	0287b783          	ld	a5,40(a5)
ffffffe000202370:	fc843603          	ld	a2,-56(s0)
ffffffe000202374:	fd043583          	ld	a1,-48(s0)
ffffffe000202378:	fe843503          	ld	a0,-24(s0)
ffffffe00020237c:	000780e7          	jalr	a5
ffffffe000202380:	00050793          	mv	a5,a0
ffffffe000202384:	0080006f          	j	ffffffe00020238c <sys_write+0xd0>
        }
    }
    return -1;
ffffffe000202388:	fff00793          	li	a5,-1
}
ffffffe00020238c:	00078513          	mv	a0,a5
ffffffe000202390:	03813083          	ld	ra,56(sp)
ffffffe000202394:	03013403          	ld	s0,48(sp)
ffffffe000202398:	04010113          	addi	sp,sp,64
ffffffe00020239c:	00008067          	ret

ffffffe0002023a0 <sys_read>:

// 63号系统调用sys_read
uint64_t sys_read(unsigned int fd, char *buf, size_t count){
ffffffe0002023a0:	fc010113          	addi	sp,sp,-64
ffffffe0002023a4:	02113c23          	sd	ra,56(sp)
ffffffe0002023a8:	02813823          	sd	s0,48(sp)
ffffffe0002023ac:	04010413          	addi	s0,sp,64
ffffffe0002023b0:	00050793          	mv	a5,a0
ffffffe0002023b4:	fcb43823          	sd	a1,-48(s0)
ffffffe0002023b8:	fcc43423          	sd	a2,-56(s0)
ffffffe0002023bc:	fcf42e23          	sw	a5,-36(s0)
    // printk("[sys_read] fd: %d, count: %d\n", fd, (int)count);
    if(fd >= MAX_FILE_NUMBER){
ffffffe0002023c0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002023c4:	0007871b          	sext.w	a4,a5
ffffffe0002023c8:	00f00793          	li	a5,15
ffffffe0002023cc:	00e7f663          	bgeu	a5,a4,ffffffe0002023d8 <sys_read+0x38>
        // printk("[sys_read] fd out of range\n");
        return -1;
ffffffe0002023d0:	fff00793          	li	a5,-1
ffffffe0002023d4:	0900006f          	j	ffffffe000202464 <sys_read+0xc4>
    }
    struct file *file = &(current->files->fd_array[fd]);
ffffffe0002023d8:	0000c797          	auipc	a5,0xc
ffffffe0002023dc:	c3878793          	addi	a5,a5,-968 # ffffffe00020e010 <current>
ffffffe0002023e0:	0007b783          	ld	a5,0(a5)
ffffffe0002023e4:	0b87b683          	ld	a3,184(a5)
ffffffe0002023e8:	fdc46703          	lwu	a4,-36(s0)
ffffffe0002023ec:	00070793          	mv	a5,a4
ffffffe0002023f0:	00479793          	slli	a5,a5,0x4
ffffffe0002023f4:	00e787b3          	add	a5,a5,a4
ffffffe0002023f8:	00379793          	slli	a5,a5,0x3
ffffffe0002023fc:	00f687b3          	add	a5,a3,a5
ffffffe000202400:	fef43423          	sd	a5,-24(s0)
    // printk("[sys_read] opened: %d, perms: %d, read: %p\n", file->opened, file->perms, file->read);
    if(file->opened == 0){
ffffffe000202404:	fe843783          	ld	a5,-24(s0)
ffffffe000202408:	0007a783          	lw	a5,0(a5)
ffffffe00020240c:	00079663          	bnez	a5,ffffffe000202418 <sys_read+0x78>
        // printk(RED"file not opened\n" RESET);
        return ERROR_FILE_NOT_OPEN;
ffffffe000202410:	0ff00793          	li	a5,255
ffffffe000202414:	0500006f          	j	ffffffe000202464 <sys_read+0xc4>
    }else{
        if(!(file->perms & FILE_READABLE)){
ffffffe000202418:	fe843783          	ld	a5,-24(s0)
ffffffe00020241c:	0047a783          	lw	a5,4(a5)
ffffffe000202420:	0017f793          	andi	a5,a5,1
ffffffe000202424:	0007879b          	sext.w	a5,a5
ffffffe000202428:	00079663          	bnez	a5,ffffffe000202434 <sys_read+0x94>
            //printk("[sys_read] not readable\n");
            return -1;
ffffffe00020242c:	fff00793          	li	a5,-1
ffffffe000202430:	0340006f          	j	ffffffe000202464 <sys_read+0xc4>
        }
        if(file->read){
ffffffe000202434:	fe843783          	ld	a5,-24(s0)
ffffffe000202438:	0307b783          	ld	a5,48(a5)
ffffffe00020243c:	02078263          	beqz	a5,ffffffe000202460 <sys_read+0xc0>
            // printk("[sys_read] calling file->read\n");
            return file->read(file, buf, count);
ffffffe000202440:	fe843783          	ld	a5,-24(s0)
ffffffe000202444:	0307b783          	ld	a5,48(a5)
ffffffe000202448:	fc843603          	ld	a2,-56(s0)
ffffffe00020244c:	fd043583          	ld	a1,-48(s0)
ffffffe000202450:	fe843503          	ld	a0,-24(s0)
ffffffe000202454:	000780e7          	jalr	a5
ffffffe000202458:	00050793          	mv	a5,a0
ffffffe00020245c:	0080006f          	j	ffffffe000202464 <sys_read+0xc4>
        }
        // printk("[sys_read] read function is NULL\n");
    }
    return -1;
ffffffe000202460:	fff00793          	li	a5,-1
}
ffffffe000202464:	00078513          	mv	a0,a5
ffffffe000202468:	03813083          	ld	ra,56(sp)
ffffffe00020246c:	03013403          	ld	s0,48(sp)
ffffffe000202470:	04010113          	addi	sp,sp,64
ffffffe000202474:	00008067          	ret

ffffffe000202478 <sys_getpid>:

// 172号系统调用sys_getpid:从current中获取当前的pid放入a0中返回，无参数
uint64_t sys_getpid(){
ffffffe000202478:	ff010113          	addi	sp,sp,-16
ffffffe00020247c:	00813423          	sd	s0,8(sp)
ffffffe000202480:	01010413          	addi	s0,sp,16
    return current->pid;
ffffffe000202484:	0000c797          	auipc	a5,0xc
ffffffe000202488:	b8c78793          	addi	a5,a5,-1140 # ffffffe00020e010 <current>
ffffffe00020248c:	0007b783          	ld	a5,0(a5)
ffffffe000202490:	0187b783          	ld	a5,24(a5)
}
ffffffe000202494:	00078513          	mv	a0,a5
ffffffe000202498:	00813403          	ld	s0,8(sp)
ffffffe00020249c:	01010113          	addi	sp,sp,16
ffffffe0002024a0:	00008067          	ret

ffffffe0002024a4 <sys_openat>:

// 56号系统调用sys_openat: 打开文件
int64_t sys_openat(int dfd, const char *filename, int flags) {
ffffffe0002024a4:	fd010113          	addi	sp,sp,-48
ffffffe0002024a8:	02113423          	sd	ra,40(sp)
ffffffe0002024ac:	02813023          	sd	s0,32(sp)
ffffffe0002024b0:	03010413          	addi	s0,sp,48
ffffffe0002024b4:	00050793          	mv	a5,a0
ffffffe0002024b8:	fcb43823          	sd	a1,-48(s0)
ffffffe0002024bc:	00060713          	mv	a4,a2
ffffffe0002024c0:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002024c4:	00070793          	mv	a5,a4
ffffffe0002024c8:	fcf42c23          	sw	a5,-40(s0)
    // printk("[sys_openat] filename: %s, flags: %d\n", filename, flags);
    // 寻找一个空闲的文件描述符
    int fd = -1;
ffffffe0002024cc:	fff00793          	li	a5,-1
ffffffe0002024d0:	fef42623          	sw	a5,-20(s0)
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
ffffffe0002024d4:	fe042423          	sw	zero,-24(s0)
ffffffe0002024d8:	04c0006f          	j	ffffffe000202524 <sys_openat+0x80>
        if (current->files->fd_array[i].opened == 0) {
ffffffe0002024dc:	0000c797          	auipc	a5,0xc
ffffffe0002024e0:	b3478793          	addi	a5,a5,-1228 # ffffffe00020e010 <current>
ffffffe0002024e4:	0007b783          	ld	a5,0(a5)
ffffffe0002024e8:	0b87b683          	ld	a3,184(a5)
ffffffe0002024ec:	fe842703          	lw	a4,-24(s0)
ffffffe0002024f0:	00070793          	mv	a5,a4
ffffffe0002024f4:	00479793          	slli	a5,a5,0x4
ffffffe0002024f8:	00e787b3          	add	a5,a5,a4
ffffffe0002024fc:	00379793          	slli	a5,a5,0x3
ffffffe000202500:	00f687b3          	add	a5,a3,a5
ffffffe000202504:	0007a783          	lw	a5,0(a5)
ffffffe000202508:	00079863          	bnez	a5,ffffffe000202518 <sys_openat+0x74>
            fd = i;
ffffffe00020250c:	fe842783          	lw	a5,-24(s0)
ffffffe000202510:	fef42623          	sw	a5,-20(s0)
            break;
ffffffe000202514:	0200006f          	j	ffffffe000202534 <sys_openat+0x90>
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
ffffffe000202518:	fe842783          	lw	a5,-24(s0)
ffffffe00020251c:	0017879b          	addiw	a5,a5,1
ffffffe000202520:	fef42423          	sw	a5,-24(s0)
ffffffe000202524:	fe842783          	lw	a5,-24(s0)
ffffffe000202528:	0007871b          	sext.w	a4,a5
ffffffe00020252c:	00f00793          	li	a5,15
ffffffe000202530:	fae7d6e3          	bge	a5,a4,ffffffe0002024dc <sys_openat+0x38>
        }
    }

    if (fd == -1) {
ffffffe000202534:	fec42783          	lw	a5,-20(s0)
ffffffe000202538:	0007871b          	sext.w	a4,a5
ffffffe00020253c:	fff00793          	li	a5,-1
ffffffe000202540:	00f71663          	bne	a4,a5,ffffffe00020254c <sys_openat+0xa8>
        // printk(RED "[sys_openat] no free fd\n" RESET);
        return -1;
ffffffe000202544:	fff00793          	li	a5,-1
ffffffe000202548:	09c0006f          	j	ffffffe0002025e4 <sys_openat+0x140>

    // printk("[sys_openat] found free fd: %d\n", fd);

    // 设置文件权限
    // 用户程序定义: O_RDONLY=0x0001, O_WRONLY=0x0002, O_RDWR=0x0003
    int perms = 0;
ffffffe00020254c:	fe042223          	sw	zero,-28(s0)
    if (flags & 0x0001) {  // O_RDONLY
ffffffe000202550:	fd842783          	lw	a5,-40(s0)
ffffffe000202554:	0017f793          	andi	a5,a5,1
ffffffe000202558:	0007879b          	sext.w	a5,a5
ffffffe00020255c:	00078863          	beqz	a5,ffffffe00020256c <sys_openat+0xc8>
        perms |= FILE_READABLE;
ffffffe000202560:	fe442783          	lw	a5,-28(s0)
ffffffe000202564:	0017e793          	ori	a5,a5,1
ffffffe000202568:	fef42223          	sw	a5,-28(s0)
    }
    if (flags & 0x0002) {  // O_WRONLY
ffffffe00020256c:	fd842783          	lw	a5,-40(s0)
ffffffe000202570:	0027f793          	andi	a5,a5,2
ffffffe000202574:	0007879b          	sext.w	a5,a5
ffffffe000202578:	00078863          	beqz	a5,ffffffe000202588 <sys_openat+0xe4>
        perms |= FILE_WRITABLE;
ffffffe00020257c:	fe442783          	lw	a5,-28(s0)
ffffffe000202580:	0027e793          	ori	a5,a5,2
ffffffe000202584:	fef42223          	sw	a5,-28(s0)
    }
    // printk("[sys_openat] flags: 0x%x, perms: %d\n", flags, perms);

    // 调用 file_open 初始化文件描述符
    int32_t ret = file_open(&current->files->fd_array[fd], filename, perms);
ffffffe000202588:	0000c797          	auipc	a5,0xc
ffffffe00020258c:	a8878793          	addi	a5,a5,-1400 # ffffffe00020e010 <current>
ffffffe000202590:	0007b783          	ld	a5,0(a5)
ffffffe000202594:	0b87b683          	ld	a3,184(a5)
ffffffe000202598:	fec42703          	lw	a4,-20(s0)
ffffffe00020259c:	00070793          	mv	a5,a4
ffffffe0002025a0:	00479793          	slli	a5,a5,0x4
ffffffe0002025a4:	00e787b3          	add	a5,a5,a4
ffffffe0002025a8:	00379793          	slli	a5,a5,0x3
ffffffe0002025ac:	00f687b3          	add	a5,a3,a5
ffffffe0002025b0:	fe442703          	lw	a4,-28(s0)
ffffffe0002025b4:	00070613          	mv	a2,a4
ffffffe0002025b8:	fd043583          	ld	a1,-48(s0)
ffffffe0002025bc:	00078513          	mv	a0,a5
ffffffe0002025c0:	579020ef          	jal	ffffffe000205338 <file_open>
ffffffe0002025c4:	00050793          	mv	a5,a0
ffffffe0002025c8:	fef42023          	sw	a5,-32(s0)
    // printk("[sys_openat] file_open returned: %d\n", ret);
    if (ret < 0) {
ffffffe0002025cc:	fe042783          	lw	a5,-32(s0)
ffffffe0002025d0:	0007879b          	sext.w	a5,a5
ffffffe0002025d4:	0007d663          	bgez	a5,ffffffe0002025e0 <sys_openat+0x13c>
        return -1;
ffffffe0002025d8:	fff00793          	li	a5,-1
ffffffe0002025dc:	0080006f          	j	ffffffe0002025e4 <sys_openat+0x140>
    }

    // printk("[sys_openat] returning fd: %d\n", fd);
    return fd;
ffffffe0002025e0:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002025e4:	00078513          	mv	a0,a5
ffffffe0002025e8:	02813083          	ld	ra,40(sp)
ffffffe0002025ec:	02013403          	ld	s0,32(sp)
ffffffe0002025f0:	03010113          	addi	sp,sp,48
ffffffe0002025f4:	00008067          	ret

ffffffe0002025f8 <sys_close>:

// 57号系统调用sys_close: 关闭文件
int64_t sys_close(int fd) {
ffffffe0002025f8:	fd010113          	addi	sp,sp,-48
ffffffe0002025fc:	02813423          	sd	s0,40(sp)
ffffffe000202600:	03010413          	addi	s0,sp,48
ffffffe000202604:	00050793          	mv	a5,a0
ffffffe000202608:	fcf42e23          	sw	a5,-36(s0)
    if (fd < 0 || fd >= MAX_FILE_NUMBER) {
ffffffe00020260c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202610:	0007879b          	sext.w	a5,a5
ffffffe000202614:	0007ca63          	bltz	a5,ffffffe000202628 <sys_close+0x30>
ffffffe000202618:	fdc42783          	lw	a5,-36(s0)
ffffffe00020261c:	0007871b          	sext.w	a4,a5
ffffffe000202620:	00f00793          	li	a5,15
ffffffe000202624:	00e7d663          	bge	a5,a4,ffffffe000202630 <sys_close+0x38>
        return -1;
ffffffe000202628:	fff00793          	li	a5,-1
ffffffe00020262c:	0800006f          	j	ffffffe0002026ac <sys_close+0xb4>
    }

    struct file *file = &current->files->fd_array[fd];
ffffffe000202630:	0000c797          	auipc	a5,0xc
ffffffe000202634:	9e078793          	addi	a5,a5,-1568 # ffffffe00020e010 <current>
ffffffe000202638:	0007b783          	ld	a5,0(a5)
ffffffe00020263c:	0b87b683          	ld	a3,184(a5)
ffffffe000202640:	fdc42703          	lw	a4,-36(s0)
ffffffe000202644:	00070793          	mv	a5,a4
ffffffe000202648:	00479793          	slli	a5,a5,0x4
ffffffe00020264c:	00e787b3          	add	a5,a5,a4
ffffffe000202650:	00379793          	slli	a5,a5,0x3
ffffffe000202654:	00f687b3          	add	a5,a3,a5
ffffffe000202658:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe00020265c:	fe843783          	ld	a5,-24(s0)
ffffffe000202660:	0007a783          	lw	a5,0(a5)
ffffffe000202664:	00079663          	bnez	a5,ffffffe000202670 <sys_close+0x78>
        return -1;
ffffffe000202668:	fff00793          	li	a5,-1
ffffffe00020266c:	0400006f          	j	ffffffe0002026ac <sys_close+0xb4>
    }

    // 关闭文件
    file->opened = 0;
ffffffe000202670:	fe843783          	ld	a5,-24(s0)
ffffffe000202674:	0007a023          	sw	zero,0(a5)
    file->perms = 0;
ffffffe000202678:	fe843783          	ld	a5,-24(s0)
ffffffe00020267c:	0007a223          	sw	zero,4(a5)
    file->cfo = 0;
ffffffe000202680:	fe843783          	ld	a5,-24(s0)
ffffffe000202684:	0007b423          	sd	zero,8(a5)
    file->lseek = NULL;
ffffffe000202688:	fe843783          	ld	a5,-24(s0)
ffffffe00020268c:	0207b023          	sd	zero,32(a5)
    file->write = NULL;
ffffffe000202690:	fe843783          	ld	a5,-24(s0)
ffffffe000202694:	0207b423          	sd	zero,40(a5)
    file->read = NULL;
ffffffe000202698:	fe843783          	ld	a5,-24(s0)
ffffffe00020269c:	0207b823          	sd	zero,48(a5)
    file->path[0] = '\0';
ffffffe0002026a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002026a4:	02078c23          	sb	zero,56(a5)

    return 0;
ffffffe0002026a8:	00000793          	li	a5,0
}
ffffffe0002026ac:	00078513          	mv	a0,a5
ffffffe0002026b0:	02813403          	ld	s0,40(sp)
ffffffe0002026b4:	03010113          	addi	sp,sp,48
ffffffe0002026b8:	00008067          	ret

ffffffe0002026bc <sys_lseek>:

// 62号系统调用sys_lseek: 调整文件指针
int64_t sys_lseek(int fd, int64_t offset, int whence) {
ffffffe0002026bc:	fd010113          	addi	sp,sp,-48
ffffffe0002026c0:	02113423          	sd	ra,40(sp)
ffffffe0002026c4:	02813023          	sd	s0,32(sp)
ffffffe0002026c8:	03010413          	addi	s0,sp,48
ffffffe0002026cc:	00050793          	mv	a5,a0
ffffffe0002026d0:	fcb43823          	sd	a1,-48(s0)
ffffffe0002026d4:	00060713          	mv	a4,a2
ffffffe0002026d8:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002026dc:	00070793          	mv	a5,a4
ffffffe0002026e0:	fcf42c23          	sw	a5,-40(s0)
    if (fd < 0 || fd >= MAX_FILE_NUMBER) {
ffffffe0002026e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002026e8:	0007879b          	sext.w	a5,a5
ffffffe0002026ec:	0007ca63          	bltz	a5,ffffffe000202700 <sys_lseek+0x44>
ffffffe0002026f0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002026f4:	0007871b          	sext.w	a4,a5
ffffffe0002026f8:	00f00793          	li	a5,15
ffffffe0002026fc:	00e7d663          	bge	a5,a4,ffffffe000202708 <sys_lseek+0x4c>
        return -1;
ffffffe000202700:	fff00793          	li	a5,-1
ffffffe000202704:	0840006f          	j	ffffffe000202788 <sys_lseek+0xcc>
    }

    struct file *file = &current->files->fd_array[fd];
ffffffe000202708:	0000c797          	auipc	a5,0xc
ffffffe00020270c:	90878793          	addi	a5,a5,-1784 # ffffffe00020e010 <current>
ffffffe000202710:	0007b783          	ld	a5,0(a5)
ffffffe000202714:	0b87b683          	ld	a3,184(a5)
ffffffe000202718:	fdc42703          	lw	a4,-36(s0)
ffffffe00020271c:	00070793          	mv	a5,a4
ffffffe000202720:	00479793          	slli	a5,a5,0x4
ffffffe000202724:	00e787b3          	add	a5,a5,a4
ffffffe000202728:	00379793          	slli	a5,a5,0x3
ffffffe00020272c:	00f687b3          	add	a5,a3,a5
ffffffe000202730:	fef43423          	sd	a5,-24(s0)
    if (file->opened == 0) {
ffffffe000202734:	fe843783          	ld	a5,-24(s0)
ffffffe000202738:	0007a783          	lw	a5,0(a5)
ffffffe00020273c:	00079c63          	bnez	a5,ffffffe000202754 <sys_lseek+0x98>
        printk(RED "file not opened\n" RESET);
ffffffe000202740:	00005517          	auipc	a0,0x5
ffffffe000202744:	b2050513          	addi	a0,a0,-1248 # ffffffe000207260 <_srodata+0x260>
ffffffe000202748:	015010ef          	jal	ffffffe000203f5c <printk>
        return ERROR_FILE_NOT_OPEN;
ffffffe00020274c:	0ff00793          	li	a5,255
ffffffe000202750:	0380006f          	j	ffffffe000202788 <sys_lseek+0xcc>
    }

    if (file->lseek) {
ffffffe000202754:	fe843783          	ld	a5,-24(s0)
ffffffe000202758:	0207b783          	ld	a5,32(a5)
ffffffe00020275c:	02078463          	beqz	a5,ffffffe000202784 <sys_lseek+0xc8>
        return file->lseek(file, offset, whence);
ffffffe000202760:	fe843783          	ld	a5,-24(s0)
ffffffe000202764:	0207b783          	ld	a5,32(a5)
ffffffe000202768:	fd842703          	lw	a4,-40(s0)
ffffffe00020276c:	00070613          	mv	a2,a4
ffffffe000202770:	fd043583          	ld	a1,-48(s0)
ffffffe000202774:	fe843503          	ld	a0,-24(s0)
ffffffe000202778:	000780e7          	jalr	a5
ffffffe00020277c:	00050793          	mv	a5,a0
ffffffe000202780:	0080006f          	j	ffffffe000202788 <sys_lseek+0xcc>
    }

    return -1;
ffffffe000202784:	fff00793          	li	a5,-1
}
ffffffe000202788:	00078513          	mv	a0,a5
ffffffe00020278c:	02813083          	ld	ra,40(sp)
ffffffe000202790:	02013403          	ld	s0,32(sp)
ffffffe000202794:	03010113          	addi	sp,sp,48
ffffffe000202798:	00008067          	ret

ffffffe00020279c <syscall>:

void syscall(struct pt_regs *regs)
{
ffffffe00020279c:	fd010113          	addi	sp,sp,-48
ffffffe0002027a0:	02113423          	sd	ra,40(sp)
ffffffe0002027a4:	02813023          	sd	s0,32(sp)
ffffffe0002027a8:	03010413          	addi	s0,sp,48
ffffffe0002027ac:	fca43c23          	sd	a0,-40(s0)
    uint64_t syscall_num = regs->x17; //a7中存放系统调用号
ffffffe0002027b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002027b4:	0787b783          	ld	a5,120(a5)
ffffffe0002027b8:	fef43423          	sd	a5,-24(s0)
    switch(syscall_num){
ffffffe0002027bc:	fe843703          	ld	a4,-24(s0)
ffffffe0002027c0:	0dc00793          	li	a5,220
ffffffe0002027c4:	10f70263          	beq	a4,a5,ffffffe0002028c8 <syscall+0x12c>
ffffffe0002027c8:	fe843703          	ld	a4,-24(s0)
ffffffe0002027cc:	0dc00793          	li	a5,220
ffffffe0002027d0:	1ce7e463          	bltu	a5,a4,ffffffe000202998 <syscall+0x1fc>
ffffffe0002027d4:	fe843703          	ld	a4,-24(s0)
ffffffe0002027d8:	04000793          	li	a5,64
ffffffe0002027dc:	04e7e463          	bltu	a5,a4,ffffffe000202824 <syscall+0x88>
ffffffe0002027e0:	fe843703          	ld	a4,-24(s0)
ffffffe0002027e4:	03800793          	li	a5,56
ffffffe0002027e8:	1af76863          	bltu	a4,a5,ffffffe000202998 <syscall+0x1fc>
ffffffe0002027ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002027f0:	fc878793          	addi	a5,a5,-56
ffffffe0002027f4:	00800713          	li	a4,8
ffffffe0002027f8:	1af76063          	bltu	a4,a5,ffffffe000202998 <syscall+0x1fc>
ffffffe0002027fc:	00279713          	slli	a4,a5,0x2
ffffffe000202800:	00005797          	auipc	a5,0x5
ffffffe000202804:	ab078793          	addi	a5,a5,-1360 # ffffffe0002072b0 <_srodata+0x2b0>
ffffffe000202808:	00f707b3          	add	a5,a4,a5
ffffffe00020280c:	0007a783          	lw	a5,0(a5)
ffffffe000202810:	0007871b          	sext.w	a4,a5
ffffffe000202814:	00005797          	auipc	a5,0x5
ffffffe000202818:	a9c78793          	addi	a5,a5,-1380 # ffffffe0002072b0 <_srodata+0x2b0>
ffffffe00020281c:	00f707b3          	add	a5,a4,a5
ffffffe000202820:	00078067          	jr	a5
ffffffe000202824:	fe843703          	ld	a4,-24(s0)
ffffffe000202828:	0ac00793          	li	a5,172
ffffffe00020282c:	04f70463          	beq	a4,a5,ffffffe000202874 <syscall+0xd8>
ffffffe000202830:	1680006f          	j	ffffffe000202998 <syscall+0x1fc>
        case SYS_WRITE:
            //a0 = fd,a1 = buf,a2 = count
            regs->x10 = sys_write((unsigned int)regs->x10, (const char*)regs->x11, (size_t)regs->x12); //a0-a2中存放参数，返回值放入a0中
ffffffe000202834:	fd843783          	ld	a5,-40(s0)
ffffffe000202838:	0407b783          	ld	a5,64(a5)
ffffffe00020283c:	0007871b          	sext.w	a4,a5
ffffffe000202840:	fd843783          	ld	a5,-40(s0)
ffffffe000202844:	0487b783          	ld	a5,72(a5)
ffffffe000202848:	00078693          	mv	a3,a5
ffffffe00020284c:	fd843783          	ld	a5,-40(s0)
ffffffe000202850:	0507b783          	ld	a5,80(a5)
ffffffe000202854:	00078613          	mv	a2,a5
ffffffe000202858:	00068593          	mv	a1,a3
ffffffe00020285c:	00070513          	mv	a0,a4
ffffffe000202860:	a5dff0ef          	jal	ffffffe0002022bc <sys_write>
ffffffe000202864:	00050713          	mv	a4,a0
ffffffe000202868:	fd843783          	ld	a5,-40(s0)
ffffffe00020286c:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202870:	13c0006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_GETPID:
            regs->x10 = sys_getpid(); //无参数，返回值放入a0中
ffffffe000202874:	c05ff0ef          	jal	ffffffe000202478 <sys_getpid>
ffffffe000202878:	00050713          	mv	a4,a0
ffffffe00020287c:	fd843783          	ld	a5,-40(s0)
ffffffe000202880:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202884:	1280006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_READ:
            regs->x10 = sys_read((unsigned int)regs->x10, (char*)regs->x11, (size_t)regs->x12);
ffffffe000202888:	fd843783          	ld	a5,-40(s0)
ffffffe00020288c:	0407b783          	ld	a5,64(a5)
ffffffe000202890:	0007871b          	sext.w	a4,a5
ffffffe000202894:	fd843783          	ld	a5,-40(s0)
ffffffe000202898:	0487b783          	ld	a5,72(a5)
ffffffe00020289c:	00078693          	mv	a3,a5
ffffffe0002028a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002028a4:	0507b783          	ld	a5,80(a5)
ffffffe0002028a8:	00078613          	mv	a2,a5
ffffffe0002028ac:	00068593          	mv	a1,a3
ffffffe0002028b0:	00070513          	mv	a0,a4
ffffffe0002028b4:	aedff0ef          	jal	ffffffe0002023a0 <sys_read>
ffffffe0002028b8:	00050713          	mv	a4,a0
ffffffe0002028bc:	fd843783          	ld	a5,-40(s0)
ffffffe0002028c0:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe0002028c4:	0e80006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_CLONE:
            regs->x10 = do_fork(regs);
ffffffe0002028c8:	fd843503          	ld	a0,-40(s0)
ffffffe0002028cc:	a5cff0ef          	jal	ffffffe000201b28 <do_fork>
ffffffe0002028d0:	00050713          	mv	a4,a0
ffffffe0002028d4:	fd843783          	ld	a5,-40(s0)
ffffffe0002028d8:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe0002028dc:	0d00006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_OPENAT:
            // a0 = dfd, a1 = filename, a2 = flags
            regs->x10 = sys_openat((int)regs->x10, (const char*)regs->x11, (int)regs->x12);
ffffffe0002028e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002028e4:	0407b783          	ld	a5,64(a5)
ffffffe0002028e8:	0007871b          	sext.w	a4,a5
ffffffe0002028ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002028f0:	0487b783          	ld	a5,72(a5)
ffffffe0002028f4:	00078693          	mv	a3,a5
ffffffe0002028f8:	fd843783          	ld	a5,-40(s0)
ffffffe0002028fc:	0507b783          	ld	a5,80(a5)
ffffffe000202900:	0007879b          	sext.w	a5,a5
ffffffe000202904:	00078613          	mv	a2,a5
ffffffe000202908:	00068593          	mv	a1,a3
ffffffe00020290c:	00070513          	mv	a0,a4
ffffffe000202910:	b95ff0ef          	jal	ffffffe0002024a4 <sys_openat>
ffffffe000202914:	00050793          	mv	a5,a0
ffffffe000202918:	00078713          	mv	a4,a5
ffffffe00020291c:	fd843783          	ld	a5,-40(s0)
ffffffe000202920:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202924:	0880006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_CLOSE:
            // a0 = fd
            regs->x10 = sys_close((int)regs->x10);
ffffffe000202928:	fd843783          	ld	a5,-40(s0)
ffffffe00020292c:	0407b783          	ld	a5,64(a5)
ffffffe000202930:	0007879b          	sext.w	a5,a5
ffffffe000202934:	00078513          	mv	a0,a5
ffffffe000202938:	cc1ff0ef          	jal	ffffffe0002025f8 <sys_close>
ffffffe00020293c:	00050793          	mv	a5,a0
ffffffe000202940:	00078713          	mv	a4,a5
ffffffe000202944:	fd843783          	ld	a5,-40(s0)
ffffffe000202948:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe00020294c:	0600006f          	j	ffffffe0002029ac <syscall+0x210>
        case SYS_LSEEK:
            // a0 = fd, a1 = offset, a2 = whence
            regs->x10 = sys_lseek((int)regs->x10, (int64_t)regs->x11, (int)regs->x12);
ffffffe000202950:	fd843783          	ld	a5,-40(s0)
ffffffe000202954:	0407b783          	ld	a5,64(a5)
ffffffe000202958:	0007871b          	sext.w	a4,a5
ffffffe00020295c:	fd843783          	ld	a5,-40(s0)
ffffffe000202960:	0487b783          	ld	a5,72(a5)
ffffffe000202964:	00078693          	mv	a3,a5
ffffffe000202968:	fd843783          	ld	a5,-40(s0)
ffffffe00020296c:	0507b783          	ld	a5,80(a5)
ffffffe000202970:	0007879b          	sext.w	a5,a5
ffffffe000202974:	00078613          	mv	a2,a5
ffffffe000202978:	00068593          	mv	a1,a3
ffffffe00020297c:	00070513          	mv	a0,a4
ffffffe000202980:	d3dff0ef          	jal	ffffffe0002026bc <sys_lseek>
ffffffe000202984:	00050793          	mv	a5,a0
ffffffe000202988:	00078713          	mv	a4,a5
ffffffe00020298c:	fd843783          	ld	a5,-40(s0)
ffffffe000202990:	04e7b023          	sd	a4,64(a5)
            break;
ffffffe000202994:	0180006f          	j	ffffffe0002029ac <syscall+0x210>
        default:
            printk(RED"[syscall] unknown syscall number: %d\n" RESET, syscall_num);
ffffffe000202998:	fe843583          	ld	a1,-24(s0)
ffffffe00020299c:	00005517          	auipc	a0,0x5
ffffffe0002029a0:	8e450513          	addi	a0,a0,-1820 # ffffffe000207280 <_srodata+0x280>
ffffffe0002029a4:	5b8010ef          	jal	ffffffe000203f5c <printk>
            break;
ffffffe0002029a8:	00000013          	nop
    }
ffffffe0002029ac:	00000013          	nop
ffffffe0002029b0:	02813083          	ld	ra,40(sp)
ffffffe0002029b4:	02013403          	ld	s0,32(sp)
ffffffe0002029b8:	03010113          	addi	sp,sp,48
ffffffe0002029bc:	00008067          	ret

ffffffe0002029c0 <trap_handler>:
// #define BLUE    "\033[1;34m"
// #define MAGENTA "\033[1;35m"
// #define CYAN    "\033[1;36m"
// #define RESET   "\033[0m"

void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe0002029c0:	fc010113          	addi	sp,sp,-64
ffffffe0002029c4:	02113c23          	sd	ra,56(sp)
ffffffe0002029c8:	02813823          	sd	s0,48(sp)
ffffffe0002029cc:	04010413          	addi	s0,sp,64
ffffffe0002029d0:	fca43c23          	sd	a0,-40(s0)
ffffffe0002029d4:	fcb43823          	sd	a1,-48(s0)
ffffffe0002029d8:	fcc43423          	sd	a2,-56(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
ffffffe0002029dc:	fd843783          	ld	a5,-40(s0)
ffffffe0002029e0:	03f7d793          	srli	a5,a5,0x3f
ffffffe0002029e4:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
ffffffe0002029e8:	fd843703          	ld	a4,-40(s0)
ffffffe0002029ec:	000017b7          	lui	a5,0x1
ffffffe0002029f0:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002029f4:	00f777b3          	and	a5,a4,a5
ffffffe0002029f8:	fef43023          	sd	a5,-32(s0)

    if(is_interrupt){
ffffffe0002029fc:	fe843783          	ld	a5,-24(s0)
ffffffe000202a00:	02078a63          	beqz	a5,ffffffe000202a34 <trap_handler+0x74>
        // 处理中断
        if (cause == 5) {
ffffffe000202a04:	fe043703          	ld	a4,-32(s0)
ffffffe000202a08:	00500793          	li	a5,5
ffffffe000202a0c:	00f71863          	bne	a4,a5,ffffffe000202a1c <trap_handler+0x5c>
            // 时钟中断
            clock_set_next_event();
ffffffe000202a10:	8e5fd0ef          	jal	ffffffe0002002f4 <clock_set_next_event>
            do_timer();
ffffffe000202a14:	d55fe0ef          	jal	ffffffe000201768 <do_timer>
            // 未知异常 - 用红色显示
            printk(RED "[trap] unknown exception: scause = %lx, sepc = %lx, stval = %lx\n" RESET,
                   scause, sepc, csr_read(stval));
        }
    }
ffffffe000202a18:	09c0006f          	j	ffffffe000202ab4 <trap_handler+0xf4>
            printk(RED "[trap] unhandled interrupt: scause = %lx, sepc = %lx\n" RESET, scause, sepc);
ffffffe000202a1c:	fd043603          	ld	a2,-48(s0)
ffffffe000202a20:	fd843583          	ld	a1,-40(s0)
ffffffe000202a24:	00005517          	auipc	a0,0x5
ffffffe000202a28:	8b450513          	addi	a0,a0,-1868 # ffffffe0002072d8 <_srodata+0x2d8>
ffffffe000202a2c:	530010ef          	jal	ffffffe000203f5c <printk>
ffffffe000202a30:	0840006f          	j	ffffffe000202ab4 <trap_handler+0xf4>
        if(cause == 8){
ffffffe000202a34:	fe043703          	ld	a4,-32(s0)
ffffffe000202a38:	00800793          	li	a5,8
ffffffe000202a3c:	02f71263          	bne	a4,a5,ffffffe000202a60 <trap_handler+0xa0>
            syscall(regs);
ffffffe000202a40:	fc843503          	ld	a0,-56(s0)
ffffffe000202a44:	d59ff0ef          	jal	ffffffe00020279c <syscall>
            regs->sepc += 4;
ffffffe000202a48:	fc843783          	ld	a5,-56(s0)
ffffffe000202a4c:	0f87b783          	ld	a5,248(a5)
ffffffe000202a50:	00478713          	addi	a4,a5,4
ffffffe000202a54:	fc843783          	ld	a5,-56(s0)
ffffffe000202a58:	0ee7bc23          	sd	a4,248(a5)
ffffffe000202a5c:	0580006f          	j	ffffffe000202ab4 <trap_handler+0xf4>
        else if(cause == 12 || cause == 13 || cause == 15) {
ffffffe000202a60:	fe043703          	ld	a4,-32(s0)
ffffffe000202a64:	00c00793          	li	a5,12
ffffffe000202a68:	00f70e63          	beq	a4,a5,ffffffe000202a84 <trap_handler+0xc4>
ffffffe000202a6c:	fe043703          	ld	a4,-32(s0)
ffffffe000202a70:	00d00793          	li	a5,13
ffffffe000202a74:	00f70863          	beq	a4,a5,ffffffe000202a84 <trap_handler+0xc4>
ffffffe000202a78:	fe043703          	ld	a4,-32(s0)
ffffffe000202a7c:	00f00793          	li	a5,15
ffffffe000202a80:	00f71863          	bne	a4,a5,ffffffe000202a90 <trap_handler+0xd0>
            do_page_fault(regs);
ffffffe000202a84:	fc843503          	ld	a0,-56(s0)
ffffffe000202a88:	925fe0ef          	jal	ffffffe0002013ac <do_page_fault>
ffffffe000202a8c:	0280006f          	j	ffffffe000202ab4 <trap_handler+0xf4>
                   scause, sepc, csr_read(stval));
ffffffe000202a90:	143027f3          	csrr	a5,stval
ffffffe000202a94:	00078093          	mv	ra,a5
ffffffe000202a98:	00008793          	mv	a5,ra
            printk(RED "[trap] unknown exception: scause = %lx, sepc = %lx, stval = %lx\n" RESET,
ffffffe000202a9c:	00078693          	mv	a3,a5
ffffffe000202aa0:	fd043603          	ld	a2,-48(s0)
ffffffe000202aa4:	fd843583          	ld	a1,-40(s0)
ffffffe000202aa8:	00005517          	auipc	a0,0x5
ffffffe000202aac:	87050513          	addi	a0,a0,-1936 # ffffffe000207318 <_srodata+0x318>
ffffffe000202ab0:	4ac010ef          	jal	ffffffe000203f5c <printk>
ffffffe000202ab4:	00000013          	nop
ffffffe000202ab8:	03813083          	ld	ra,56(sp)
ffffffe000202abc:	03013403          	ld	s0,48(sp)
ffffffe000202ac0:	04010113          	addi	sp,sp,64
ffffffe000202ac4:	00008067          	ret

ffffffe000202ac8 <io_to_virt>:

      // 检查二级页表是否存在
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
   + PA2VA_OFFSET);
      if (!(pgd[vpn2] & PTE_V)) {
          return 0;  // 页表不存在
ffffffe000202ac8:	fe010113          	addi	sp,sp,-32
ffffffe000202acc:	00813c23          	sd	s0,24(sp)
ffffffe000202ad0:	02010413          	addi	s0,sp,32
ffffffe000202ad4:	fea43423          	sd	a0,-24(s0)
      }
ffffffe000202ad8:	fe843703          	ld	a4,-24(s0)
ffffffe000202adc:	ff900793          	li	a5,-7
ffffffe000202ae0:	02379793          	slli	a5,a5,0x23
ffffffe000202ae4:	00f707b3          	add	a5,a4,a5

ffffffe000202ae8:	00078513          	mv	a0,a5
ffffffe000202aec:	01813403          	ld	s0,24(sp)
ffffffe000202af0:	02010113          	addi	sp,sp,32
ffffffe000202af4:	00008067          	ret

ffffffe000202af8 <setup_vm>:
void setup_vm() {
ffffffe000202af8:	fb010113          	addi	sp,sp,-80
ffffffe000202afc:	04813423          	sd	s0,72(sp)
ffffffe000202b00:	05010413          	addi	s0,sp,80
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;
ffffffe000202b04:	fe042623          	sw	zero,-20(s0)
ffffffe000202b08:	0280006f          	j	ffffffe000202b30 <setup_vm+0x38>
ffffffe000202b0c:	0000c717          	auipc	a4,0xc
ffffffe000202b10:	4f470713          	addi	a4,a4,1268 # ffffffe00020f000 <early_pgtbl>
ffffffe000202b14:	fec42783          	lw	a5,-20(s0)
ffffffe000202b18:	00379793          	slli	a5,a5,0x3
ffffffe000202b1c:	00f707b3          	add	a5,a4,a5
ffffffe000202b20:	0007b023          	sd	zero,0(a5)
ffffffe000202b24:	fec42783          	lw	a5,-20(s0)
ffffffe000202b28:	0017879b          	addiw	a5,a5,1
ffffffe000202b2c:	fef42623          	sw	a5,-20(s0)
ffffffe000202b30:	fec42783          	lw	a5,-20(s0)
ffffffe000202b34:	0007871b          	sext.w	a4,a5
ffffffe000202b38:	1ff00793          	li	a5,511
ffffffe000202b3c:	fce7d8e3          	bge	a5,a4,ffffffe000202b0c <setup_vm+0x14>
    uint64_t pa_base = 0x80000000UL; /* PHY_START */
ffffffe000202b40:	00100793          	li	a5,1
ffffffe000202b44:	01f79793          	slli	a5,a5,0x1f
ffffffe000202b48:	fef43023          	sd	a5,-32(s0)
        uint64_t va = PHY_START;
ffffffe000202b4c:	00100793          	li	a5,1
ffffffe000202b50:	01f79793          	slli	a5,a5,0x1f
ffffffe000202b54:	fcf43c23          	sd	a5,-40(s0)
        uint64_t idx = (va >> 30) & 0x1FF; /* 9 bits */
ffffffe000202b58:	fd843783          	ld	a5,-40(s0)
ffffffe000202b5c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202b60:	1ff7f793          	andi	a5,a5,511
ffffffe000202b64:	fcf43823          	sd	a5,-48(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000202b68:	fe043783          	ld	a5,-32(s0)
ffffffe000202b6c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202b70:	fcf43423          	sd	a5,-56(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe000202b74:	fc843783          	ld	a5,-56(s0)
ffffffe000202b78:	00a79793          	slli	a5,a5,0xa
ffffffe000202b7c:	00f7e713          	ori	a4,a5,15
ffffffe000202b80:	0000c697          	auipc	a3,0xc
ffffffe000202b84:	48068693          	addi	a3,a3,1152 # ffffffe00020f000 <early_pgtbl>
ffffffe000202b88:	fd043783          	ld	a5,-48(s0)
ffffffe000202b8c:	00379793          	slli	a5,a5,0x3
ffffffe000202b90:	00f687b3          	add	a5,a3,a5
ffffffe000202b94:	00e7b023          	sd	a4,0(a5)
        uint64_t va = PHY_START+PA2VA_OFFSET;
ffffffe000202b98:	fff00793          	li	a5,-1
ffffffe000202b9c:	02579793          	slli	a5,a5,0x25
ffffffe000202ba0:	fcf43023          	sd	a5,-64(s0)
        uint64_t idx = (va >> 30) & 0x1FF;
ffffffe000202ba4:	fc043783          	ld	a5,-64(s0)
ffffffe000202ba8:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202bac:	1ff7f793          	andi	a5,a5,511
ffffffe000202bb0:	faf43c23          	sd	a5,-72(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000202bb4:	fe043783          	ld	a5,-32(s0)
ffffffe000202bb8:	00c7d793          	srli	a5,a5,0xc
ffffffe000202bbc:	faf43823          	sd	a5,-80(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe000202bc0:	fb043783          	ld	a5,-80(s0)
ffffffe000202bc4:	00a79793          	slli	a5,a5,0xa
ffffffe000202bc8:	00f7e713          	ori	a4,a5,15
ffffffe000202bcc:	0000c697          	auipc	a3,0xc
ffffffe000202bd0:	43468693          	addi	a3,a3,1076 # ffffffe00020f000 <early_pgtbl>
ffffffe000202bd4:	fb843783          	ld	a5,-72(s0)
ffffffe000202bd8:	00379793          	slli	a5,a5,0x3
ffffffe000202bdc:	00f687b3          	add	a5,a3,a5
ffffffe000202be0:	00e7b023          	sd	a4,0(a5)
}
ffffffe000202be4:	00000013          	nop
ffffffe000202be8:	04813403          	ld	s0,72(sp)
ffffffe000202bec:	05010113          	addi	sp,sp,80
ffffffe000202bf0:	00008067          	ret

ffffffe000202bf4 <create_mapping>:
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000202bf4:	f7010113          	addi	sp,sp,-144
ffffffe000202bf8:	08113423          	sd	ra,136(sp)
ffffffe000202bfc:	08813023          	sd	s0,128(sp)
ffffffe000202c00:	09010413          	addi	s0,sp,144
ffffffe000202c04:	f8a43c23          	sd	a0,-104(s0)
ffffffe000202c08:	f8b43823          	sd	a1,-112(s0)
ffffffe000202c0c:	f8c43423          	sd	a2,-120(s0)
ffffffe000202c10:	f8d43023          	sd	a3,-128(s0)
ffffffe000202c14:	f6e43c23          	sd	a4,-136(s0)
    uint64_t start  = PGROUNDDOWN(va);
ffffffe000202c18:	f9043703          	ld	a4,-112(s0)
ffffffe000202c1c:	fffff7b7          	lui	a5,0xfffff
ffffffe000202c20:	00f777b3          	and	a5,a4,a5
ffffffe000202c24:	fef43423          	sd	a5,-24(s0)
    uint64_t last   = PGROUNDDOWN(va + sz - 1);
ffffffe000202c28:	f9043703          	ld	a4,-112(s0)
ffffffe000202c2c:	f8043783          	ld	a5,-128(s0)
ffffffe000202c30:	00f707b3          	add	a5,a4,a5
ffffffe000202c34:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <VM_END+0xffffefff>
ffffffe000202c38:	fffff7b7          	lui	a5,0xfffff
ffffffe000202c3c:	00f777b3          	and	a5,a4,a5
ffffffe000202c40:	fef43023          	sd	a5,-32(s0)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000202c44:	17c0006f          	j	ffffffe000202dc0 <create_mapping+0x1cc>
        uint64_t vpn2 = (start >> 30) & 0x1FF;
ffffffe000202c48:	fe843783          	ld	a5,-24(s0)
ffffffe000202c4c:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202c50:	1ff7f793          	andi	a5,a5,511
ffffffe000202c54:	fcf43c23          	sd	a5,-40(s0)
        uint64_t vpn1 = (start >> 21) & 0x1FF;
ffffffe000202c58:	fe843783          	ld	a5,-24(s0)
ffffffe000202c5c:	0157d793          	srli	a5,a5,0x15
ffffffe000202c60:	1ff7f793          	andi	a5,a5,511
ffffffe000202c64:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn0 = (start >> 12) & 0x1FF;
ffffffe000202c68:	fe843783          	ld	a5,-24(s0)
ffffffe000202c6c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202c70:	1ff7f793          	andi	a5,a5,511
ffffffe000202c74:	fcf43423          	sd	a5,-56(s0)
        if(!(pgtbl[vpn2] & 0x1)){
ffffffe000202c78:	fd843783          	ld	a5,-40(s0)
ffffffe000202c7c:	00379793          	slli	a5,a5,0x3
ffffffe000202c80:	f9843703          	ld	a4,-104(s0)
ffffffe000202c84:	00f707b3          	add	a5,a4,a5
ffffffe000202c88:	0007b783          	ld	a5,0(a5) # fffffffffffff000 <VM_END+0xfffff000>
ffffffe000202c8c:	0017f793          	andi	a5,a5,1
ffffffe000202c90:	02079e63          	bnez	a5,ffffffe000202ccc <create_mapping+0xd8>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000202c94:	e5dfd0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000202c98:	fca43023          	sd	a0,-64(s0)
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000202c9c:	fc043703          	ld	a4,-64(s0)
ffffffe000202ca0:	04100793          	li	a5,65
ffffffe000202ca4:	01f79793          	slli	a5,a5,0x1f
ffffffe000202ca8:	00f707b3          	add	a5,a4,a5
ffffffe000202cac:	00c7d793          	srli	a5,a5,0xc
ffffffe000202cb0:	00a79713          	slli	a4,a5,0xa
ffffffe000202cb4:	fd843783          	ld	a5,-40(s0)
ffffffe000202cb8:	00379793          	slli	a5,a5,0x3
ffffffe000202cbc:	f9843683          	ld	a3,-104(s0)
ffffffe000202cc0:	00f687b3          	add	a5,a3,a5
ffffffe000202cc4:	00176713          	ori	a4,a4,1
ffffffe000202cc8:	00e7b023          	sd	a4,0(a5)
        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
ffffffe000202ccc:	fd843783          	ld	a5,-40(s0)
ffffffe000202cd0:	00379793          	slli	a5,a5,0x3
ffffffe000202cd4:	f9843703          	ld	a4,-104(s0)
ffffffe000202cd8:	00f707b3          	add	a5,a4,a5
ffffffe000202cdc:	0007b783          	ld	a5,0(a5)
ffffffe000202ce0:	00a7d793          	srli	a5,a5,0xa
ffffffe000202ce4:	00c79713          	slli	a4,a5,0xc
ffffffe000202ce8:	fbf00793          	li	a5,-65
ffffffe000202cec:	01f79793          	slli	a5,a5,0x1f
ffffffe000202cf0:	00f707b3          	add	a5,a4,a5
ffffffe000202cf4:	faf43c23          	sd	a5,-72(s0)
        if(!(table1[vpn1] & 0x1)){
ffffffe000202cf8:	fd043783          	ld	a5,-48(s0)
ffffffe000202cfc:	00379793          	slli	a5,a5,0x3
ffffffe000202d00:	fb843703          	ld	a4,-72(s0)
ffffffe000202d04:	00f707b3          	add	a5,a4,a5
ffffffe000202d08:	0007b783          	ld	a5,0(a5)
ffffffe000202d0c:	0017f793          	andi	a5,a5,1
ffffffe000202d10:	02079e63          	bnez	a5,ffffffe000202d4c <create_mapping+0x158>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000202d14:	dddfd0ef          	jal	ffffffe000200af0 <kalloc>
ffffffe000202d18:	faa43823          	sd	a0,-80(s0)
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000202d1c:	fb043703          	ld	a4,-80(s0)
ffffffe000202d20:	04100793          	li	a5,65
ffffffe000202d24:	01f79793          	slli	a5,a5,0x1f
ffffffe000202d28:	00f707b3          	add	a5,a4,a5
ffffffe000202d2c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202d30:	00a79713          	slli	a4,a5,0xa
ffffffe000202d34:	fd043783          	ld	a5,-48(s0)
ffffffe000202d38:	00379793          	slli	a5,a5,0x3
ffffffe000202d3c:	fb843683          	ld	a3,-72(s0)
ffffffe000202d40:	00f687b3          	add	a5,a3,a5
ffffffe000202d44:	00176713          	ori	a4,a4,1
ffffffe000202d48:	00e7b023          	sd	a4,0(a5)
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);
ffffffe000202d4c:	fd043783          	ld	a5,-48(s0)
ffffffe000202d50:	00379793          	slli	a5,a5,0x3
ffffffe000202d54:	fb843703          	ld	a4,-72(s0)
ffffffe000202d58:	00f707b3          	add	a5,a4,a5
ffffffe000202d5c:	0007b783          	ld	a5,0(a5)
ffffffe000202d60:	00a7d793          	srli	a5,a5,0xa
ffffffe000202d64:	00c79713          	slli	a4,a5,0xc
ffffffe000202d68:	fbf00793          	li	a5,-65
ffffffe000202d6c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202d70:	00f707b3          	add	a5,a4,a5
ffffffe000202d74:	faf43423          	sd	a5,-88(s0)
        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
ffffffe000202d78:	f8843783          	ld	a5,-120(s0)
ffffffe000202d7c:	00c7d793          	srli	a5,a5,0xc
ffffffe000202d80:	00a79693          	slli	a3,a5,0xa
ffffffe000202d84:	fc843783          	ld	a5,-56(s0)
ffffffe000202d88:	00379793          	slli	a5,a5,0x3
ffffffe000202d8c:	fa843703          	ld	a4,-88(s0)
ffffffe000202d90:	00f707b3          	add	a5,a4,a5
ffffffe000202d94:	f7843703          	ld	a4,-136(s0)
ffffffe000202d98:	00e6e733          	or	a4,a3,a4
ffffffe000202d9c:	00e7b023          	sd	a4,0(a5)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000202da0:	fe843703          	ld	a4,-24(s0)
ffffffe000202da4:	000017b7          	lui	a5,0x1
ffffffe000202da8:	00f707b3          	add	a5,a4,a5
ffffffe000202dac:	fef43423          	sd	a5,-24(s0)
ffffffe000202db0:	f8843703          	ld	a4,-120(s0)
ffffffe000202db4:	000017b7          	lui	a5,0x1
ffffffe000202db8:	00f707b3          	add	a5,a4,a5
ffffffe000202dbc:	f8f43423          	sd	a5,-120(s0)
ffffffe000202dc0:	fe843703          	ld	a4,-24(s0)
ffffffe000202dc4:	fe043783          	ld	a5,-32(s0)
ffffffe000202dc8:	e8e7f0e3          	bgeu	a5,a4,ffffffe000202c48 <create_mapping+0x54>
}
ffffffe000202dcc:	00000013          	nop
ffffffe000202dd0:	00000013          	nop
ffffffe000202dd4:	08813083          	ld	ra,136(sp)
ffffffe000202dd8:	08013403          	ld	s0,128(sp)
ffffffe000202ddc:	09010113          	addi	sp,sp,144
ffffffe000202de0:	00008067          	ret

ffffffe000202de4 <setup_vm_final>:
void setup_vm_final() {
ffffffe000202de4:	fd010113          	addi	sp,sp,-48
ffffffe000202de8:	02113423          	sd	ra,40(sp)
ffffffe000202dec:	02813023          	sd	s0,32(sp)
ffffffe000202df0:	03010413          	addi	s0,sp,48
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe000202df4:	00001637          	lui	a2,0x1
ffffffe000202df8:	00000593          	li	a1,0
ffffffe000202dfc:	0000d517          	auipc	a0,0xd
ffffffe000202e00:	20450513          	addi	a0,a0,516 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202e04:	278010ef          	jal	ffffffe00020407c <memset>
    create_mapping(swapper_pg_dir,
ffffffe000202e08:	ffffd597          	auipc	a1,0xffffd
ffffffe000202e0c:	1f858593          	addi	a1,a1,504 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext - PA2VA_OFFSET,
ffffffe000202e10:	ffffd717          	auipc	a4,0xffffd
ffffffe000202e14:	1f070713          	addi	a4,a4,496 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202e18:	04100793          	li	a5,65
ffffffe000202e1c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202e20:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000202e24:	00003717          	auipc	a4,0x3
ffffffe000202e28:	4b070713          	addi	a4,a4,1200 # ffffffe0002062d4 <_etext>
ffffffe000202e2c:	ffffd797          	auipc	a5,0xffffd
ffffffe000202e30:	1d478793          	addi	a5,a5,468 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000202e34:	40f707b3          	sub	a5,a4,a5
ffffffe000202e38:	00b00713          	li	a4,11
ffffffe000202e3c:	00078693          	mv	a3,a5
ffffffe000202e40:	0000d517          	auipc	a0,0xd
ffffffe000202e44:	1c050513          	addi	a0,a0,448 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202e48:	dadff0ef          	jal	ffffffe000202bf4 <create_mapping>
    create_mapping(swapper_pg_dir,
ffffffe000202e4c:	00004597          	auipc	a1,0x4
ffffffe000202e50:	1b458593          	addi	a1,a1,436 # ffffffe000207000 <_srodata>
                   (uint64_t)_srodata - PA2VA_OFFSET,
ffffffe000202e54:	00004717          	auipc	a4,0x4
ffffffe000202e58:	1ac70713          	addi	a4,a4,428 # ffffffe000207000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202e5c:	04100793          	li	a5,65
ffffffe000202e60:	01f79793          	slli	a5,a5,0x1f
ffffffe000202e64:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000202e68:	00004717          	auipc	a4,0x4
ffffffe000202e6c:	69070713          	addi	a4,a4,1680 # ffffffe0002074f8 <_erodata>
ffffffe000202e70:	00004797          	auipc	a5,0x4
ffffffe000202e74:	19078793          	addi	a5,a5,400 # ffffffe000207000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000202e78:	40f707b3          	sub	a5,a4,a5
ffffffe000202e7c:	00300713          	li	a4,3
ffffffe000202e80:	00078693          	mv	a3,a5
ffffffe000202e84:	0000d517          	auipc	a0,0xd
ffffffe000202e88:	17c50513          	addi	a0,a0,380 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202e8c:	d69ff0ef          	jal	ffffffe000202bf4 <create_mapping>
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
ffffffe000202e90:	00006717          	auipc	a4,0x6
ffffffe000202e94:	17070713          	addi	a4,a4,368 # ffffffe000209000 <TIMECLOCK>
ffffffe000202e98:	04100793          	li	a5,65
ffffffe000202e9c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202ea0:	00f707b3          	add	a5,a4,a5
ffffffe000202ea4:	fef43423          	sd	a5,-24(s0)
    create_mapping(swapper_pg_dir,
ffffffe000202ea8:	00006597          	auipc	a1,0x6
ffffffe000202eac:	15858593          	addi	a1,a1,344 # ffffffe000209000 <TIMECLOCK>
ffffffe000202eb0:	fe843603          	ld	a2,-24(s0)
                   PHY_END - pa_sdata,
ffffffe000202eb4:	01100793          	li	a5,17
ffffffe000202eb8:	01b79713          	slli	a4,a5,0x1b
ffffffe000202ebc:	fe843783          	ld	a5,-24(s0)
ffffffe000202ec0:	40f707b3          	sub	a5,a4,a5
    create_mapping(swapper_pg_dir,
ffffffe000202ec4:	00700713          	li	a4,7
ffffffe000202ec8:	00078693          	mv	a3,a5
ffffffe000202ecc:	0000d517          	auipc	a0,0xd
ffffffe000202ed0:	13450513          	addi	a0,a0,308 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202ed4:	d21ff0ef          	jal	ffffffe000202bf4 <create_mapping>
    create_mapping(swapper_pg_dir,
ffffffe000202ed8:	10001537          	lui	a0,0x10001
ffffffe000202edc:	bedff0ef          	jal	ffffffe000202ac8 <io_to_virt>
ffffffe000202ee0:	00050793          	mv	a5,a0
ffffffe000202ee4:	00700713          	li	a4,7
ffffffe000202ee8:	000086b7          	lui	a3,0x8
ffffffe000202eec:	10001637          	lui	a2,0x10001
ffffffe000202ef0:	00078593          	mv	a1,a5
ffffffe000202ef4:	0000d517          	auipc	a0,0xd
ffffffe000202ef8:	10c50513          	addi	a0,a0,268 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202efc:	cf9ff0ef          	jal	ffffffe000202bf4 <create_mapping>
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
ffffffe000202f00:	0000d717          	auipc	a4,0xd
ffffffe000202f04:	10070713          	addi	a4,a4,256 # ffffffe000210000 <swapper_pg_dir>
ffffffe000202f08:	04100793          	li	a5,65
ffffffe000202f0c:	01f79793          	slli	a5,a5,0x1f
ffffffe000202f10:	00f707b3          	add	a5,a4,a5
ffffffe000202f14:	00c7d793          	srli	a5,a5,0xc
ffffffe000202f18:	fef43023          	sd	a5,-32(s0)
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
ffffffe000202f1c:	fe043703          	ld	a4,-32(s0)
ffffffe000202f20:	fff00793          	li	a5,-1
ffffffe000202f24:	03f79793          	slli	a5,a5,0x3f
ffffffe000202f28:	00f767b3          	or	a5,a4,a5
ffffffe000202f2c:	fcf43c23          	sd	a5,-40(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_val));
ffffffe000202f30:	fd843783          	ld	a5,-40(s0)
ffffffe000202f34:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma zero, zero");
ffffffe000202f38:	12000073          	sfence.vma
    return;
ffffffe000202f3c:	00000013          	nop
}
ffffffe000202f40:	02813083          	ld	ra,40(sp)
ffffffe000202f44:	02013403          	ld	s0,32(sp)
ffffffe000202f48:	03010113          	addi	sp,sp,48
ffffffe000202f4c:	00008067          	ret

ffffffe000202f50 <get_pte>:
  uint64_t get_pte(uint64_t *pgd, uint64_t va) {
ffffffe000202f50:	fb010113          	addi	sp,sp,-80
ffffffe000202f54:	04813423          	sd	s0,72(sp)
ffffffe000202f58:	05010413          	addi	s0,sp,80
ffffffe000202f5c:	faa43c23          	sd	a0,-72(s0)
ffffffe000202f60:	fab43823          	sd	a1,-80(s0)
      uint64_t vpn2 = (va >> 30) & 0x1FF;  // 第39-31位
ffffffe000202f64:	fb043783          	ld	a5,-80(s0)
ffffffe000202f68:	01e7d793          	srli	a5,a5,0x1e
ffffffe000202f6c:	1ff7f793          	andi	a5,a5,511
ffffffe000202f70:	fef43423          	sd	a5,-24(s0)
      uint64_t vpn1 = (va >> 21) & 0x1FF;  // 第30-22位
ffffffe000202f74:	fb043783          	ld	a5,-80(s0)
ffffffe000202f78:	0157d793          	srli	a5,a5,0x15
ffffffe000202f7c:	1ff7f793          	andi	a5,a5,511
ffffffe000202f80:	fef43023          	sd	a5,-32(s0)
      uint64_t vpn0 = (va >> 12) & 0x1FF;  // 第21-12位
ffffffe000202f84:	fb043783          	ld	a5,-80(s0)
ffffffe000202f88:	00c7d793          	srli	a5,a5,0xc
ffffffe000202f8c:	1ff7f793          	andi	a5,a5,511
ffffffe000202f90:	fcf43c23          	sd	a5,-40(s0)
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
ffffffe000202f94:	fe843783          	ld	a5,-24(s0)
ffffffe000202f98:	00379793          	slli	a5,a5,0x3
ffffffe000202f9c:	fb843703          	ld	a4,-72(s0)
ffffffe000202fa0:	00f707b3          	add	a5,a4,a5
ffffffe000202fa4:	0007b783          	ld	a5,0(a5)
ffffffe000202fa8:	00a7d793          	srli	a5,a5,0xa
ffffffe000202fac:	00c79713          	slli	a4,a5,0xc
   + PA2VA_OFFSET);
ffffffe000202fb0:	fbf00793          	li	a5,-65
ffffffe000202fb4:	01f79793          	slli	a5,a5,0x1f
ffffffe000202fb8:	00f707b3          	add	a5,a4,a5
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
ffffffe000202fbc:	fcf43823          	sd	a5,-48(s0)
      if (!(pgd[vpn2] & PTE_V)) {
ffffffe000202fc0:	fe843783          	ld	a5,-24(s0)
ffffffe000202fc4:	00379793          	slli	a5,a5,0x3
ffffffe000202fc8:	fb843703          	ld	a4,-72(s0)
ffffffe000202fcc:	00f707b3          	add	a5,a4,a5
ffffffe000202fd0:	0007b783          	ld	a5,0(a5)
ffffffe000202fd4:	0017f793          	andi	a5,a5,1
ffffffe000202fd8:	00079663          	bnez	a5,ffffffe000202fe4 <get_pte+0x94>
          return 0;  // 页表不存在
ffffffe000202fdc:	00000793          	li	a5,0
ffffffe000202fe0:	0680006f          	j	ffffffe000203048 <get_pte+0xf8>
      // 检查一级页表是否存在
      uint64_t *table0 = (uint64_t*)(((table1[vpn1] >> 10) <<
ffffffe000202fe4:	fe043783          	ld	a5,-32(s0)
ffffffe000202fe8:	00379793          	slli	a5,a5,0x3
ffffffe000202fec:	fd043703          	ld	a4,-48(s0)
ffffffe000202ff0:	00f707b3          	add	a5,a4,a5
ffffffe000202ff4:	0007b783          	ld	a5,0(a5)
ffffffe000202ff8:	00a7d793          	srli	a5,a5,0xa
ffffffe000202ffc:	00c79713          	slli	a4,a5,0xc
  12) + PA2VA_OFFSET);
ffffffe000203000:	fbf00793          	li	a5,-65
ffffffe000203004:	01f79793          	slli	a5,a5,0x1f
ffffffe000203008:	00f707b3          	add	a5,a4,a5
      uint64_t *table0 = (uint64_t*)(((table1[vpn1] >> 10) <<
ffffffe00020300c:	fcf43423          	sd	a5,-56(s0)
      if (!(table1[vpn1] & PTE_V)) {
ffffffe000203010:	fe043783          	ld	a5,-32(s0)
ffffffe000203014:	00379793          	slli	a5,a5,0x3
ffffffe000203018:	fd043703          	ld	a4,-48(s0)
ffffffe00020301c:	00f707b3          	add	a5,a4,a5
ffffffe000203020:	0007b783          	ld	a5,0(a5)
ffffffe000203024:	0017f793          	andi	a5,a5,1
ffffffe000203028:	00079663          	bnez	a5,ffffffe000203034 <get_pte+0xe4>
          return 0;  // 页表不存在
ffffffe00020302c:	00000793          	li	a5,0
ffffffe000203030:	0180006f          	j	ffffffe000203048 <get_pte+0xf8>
      }

      // 返回PTE
      return table0[vpn0];
ffffffe000203034:	fd843783          	ld	a5,-40(s0)
ffffffe000203038:	00379793          	slli	a5,a5,0x3
ffffffe00020303c:	fc843703          	ld	a4,-56(s0)
ffffffe000203040:	00f707b3          	add	a5,a4,a5
ffffffe000203044:	0007b783          	ld	a5,0(a5)
ffffffe000203048:	00078513          	mv	a0,a5
ffffffe00020304c:	04813403          	ld	s0,72(sp)
ffffffe000203050:	05010113          	addi	sp,sp,80
ffffffe000203054:	00008067          	ret

ffffffe000203058 <start_kernel>:
#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
ffffffe000203058:	ff010113          	addi	sp,sp,-16
ffffffe00020305c:	00113423          	sd	ra,8(sp)
ffffffe000203060:	00813023          	sd	s0,0(sp)
ffffffe000203064:	01010413          	addi	s0,sp,16
    // printk("2024");
    // printk(" ZJU Operating System\n");

    // OS boot 完成后立即调度 uapp 运行
    schedule();
ffffffe000203068:	f80fe0ef          	jal	ffffffe0002017e8 <schedule>

    test();
ffffffe00020306c:	01c000ef          	jal	ffffffe000203088 <test>
    return 0;
ffffffe000203070:	00000793          	li	a5,0
ffffffe000203074:	00078513          	mv	a0,a5
ffffffe000203078:	00813083          	ld	ra,8(sp)
ffffffe00020307c:	00013403          	ld	s0,0(sp)
ffffffe000203080:	01010113          	addi	sp,sp,16
ffffffe000203084:	00008067          	ret

ffffffe000203088 <test>:
// }




void test() {
ffffffe000203088:	fe010113          	addi	sp,sp,-32
ffffffe00020308c:	00813c23          	sd	s0,24(sp)
ffffffe000203090:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
ffffffe000203094:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
ffffffe000203098:	fec42783          	lw	a5,-20(s0)
ffffffe00020309c:	0017879b          	addiw	a5,a5,1
ffffffe0002030a0:	fef42623          	sw	a5,-20(s0)
ffffffe0002030a4:	fec42783          	lw	a5,-20(s0)
ffffffe0002030a8:	00078713          	mv	a4,a5
ffffffe0002030ac:	1dcd67b7          	lui	a5,0x1dcd6
ffffffe0002030b0:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <PHY_SIZE+0x15cd6500>
ffffffe0002030b4:	02f767bb          	remw	a5,a4,a5
ffffffe0002030b8:	0007879b          	sext.w	a5,a5
ffffffe0002030bc:	fc079ee3          	bnez	a5,ffffffe000203098 <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
ffffffe0002030c0:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
ffffffe0002030c4:	fd5ff06f          	j	ffffffe000203098 <test+0x10>

ffffffe0002030c8 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe0002030c8:	fe010113          	addi	sp,sp,-32
ffffffe0002030cc:	00113c23          	sd	ra,24(sp)
ffffffe0002030d0:	00813823          	sd	s0,16(sp)
ffffffe0002030d4:	02010413          	addi	s0,sp,32
ffffffe0002030d8:	00050793          	mv	a5,a0
ffffffe0002030dc:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe0002030e0:	fec42783          	lw	a5,-20(s0)
ffffffe0002030e4:	0ff7f793          	zext.b	a5,a5
ffffffe0002030e8:	00078513          	mv	a0,a5
ffffffe0002030ec:	ef1fe0ef          	jal	ffffffe000201fdc <sbi_debug_console_write_byte>
    return (char)c;
ffffffe0002030f0:	fec42783          	lw	a5,-20(s0)
ffffffe0002030f4:	0ff7f793          	zext.b	a5,a5
ffffffe0002030f8:	0007879b          	sext.w	a5,a5
}
ffffffe0002030fc:	00078513          	mv	a0,a5
ffffffe000203100:	01813083          	ld	ra,24(sp)
ffffffe000203104:	01013403          	ld	s0,16(sp)
ffffffe000203108:	02010113          	addi	sp,sp,32
ffffffe00020310c:	00008067          	ret

ffffffe000203110 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000203110:	fe010113          	addi	sp,sp,-32
ffffffe000203114:	00813c23          	sd	s0,24(sp)
ffffffe000203118:	02010413          	addi	s0,sp,32
ffffffe00020311c:	00050793          	mv	a5,a0
ffffffe000203120:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000203124:	fec42783          	lw	a5,-20(s0)
ffffffe000203128:	0007871b          	sext.w	a4,a5
ffffffe00020312c:	02000793          	li	a5,32
ffffffe000203130:	02f70263          	beq	a4,a5,ffffffe000203154 <isspace+0x44>
ffffffe000203134:	fec42783          	lw	a5,-20(s0)
ffffffe000203138:	0007871b          	sext.w	a4,a5
ffffffe00020313c:	00800793          	li	a5,8
ffffffe000203140:	00e7de63          	bge	a5,a4,ffffffe00020315c <isspace+0x4c>
ffffffe000203144:	fec42783          	lw	a5,-20(s0)
ffffffe000203148:	0007871b          	sext.w	a4,a5
ffffffe00020314c:	00d00793          	li	a5,13
ffffffe000203150:	00e7c663          	blt	a5,a4,ffffffe00020315c <isspace+0x4c>
ffffffe000203154:	00100793          	li	a5,1
ffffffe000203158:	0080006f          	j	ffffffe000203160 <isspace+0x50>
ffffffe00020315c:	00000793          	li	a5,0
}
ffffffe000203160:	00078513          	mv	a0,a5
ffffffe000203164:	01813403          	ld	s0,24(sp)
ffffffe000203168:	02010113          	addi	sp,sp,32
ffffffe00020316c:	00008067          	ret

ffffffe000203170 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000203170:	fb010113          	addi	sp,sp,-80
ffffffe000203174:	04113423          	sd	ra,72(sp)
ffffffe000203178:	04813023          	sd	s0,64(sp)
ffffffe00020317c:	05010413          	addi	s0,sp,80
ffffffe000203180:	fca43423          	sd	a0,-56(s0)
ffffffe000203184:	fcb43023          	sd	a1,-64(s0)
ffffffe000203188:	00060793          	mv	a5,a2
ffffffe00020318c:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000203190:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000203194:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000203198:	fc843783          	ld	a5,-56(s0)
ffffffe00020319c:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe0002031a0:	0100006f          	j	ffffffe0002031b0 <strtol+0x40>
        p++;
ffffffe0002031a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002031a8:	00178793          	addi	a5,a5,1
ffffffe0002031ac:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe0002031b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002031b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002031b8:	0007879b          	sext.w	a5,a5
ffffffe0002031bc:	00078513          	mv	a0,a5
ffffffe0002031c0:	f51ff0ef          	jal	ffffffe000203110 <isspace>
ffffffe0002031c4:	00050793          	mv	a5,a0
ffffffe0002031c8:	fc079ee3          	bnez	a5,ffffffe0002031a4 <strtol+0x34>
    }

    if (*p == '-') {
ffffffe0002031cc:	fd843783          	ld	a5,-40(s0)
ffffffe0002031d0:	0007c783          	lbu	a5,0(a5)
ffffffe0002031d4:	00078713          	mv	a4,a5
ffffffe0002031d8:	02d00793          	li	a5,45
ffffffe0002031dc:	00f71e63          	bne	a4,a5,ffffffe0002031f8 <strtol+0x88>
        neg = true;
ffffffe0002031e0:	00100793          	li	a5,1
ffffffe0002031e4:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe0002031e8:	fd843783          	ld	a5,-40(s0)
ffffffe0002031ec:	00178793          	addi	a5,a5,1
ffffffe0002031f0:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002031f4:	0240006f          	j	ffffffe000203218 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe0002031f8:	fd843783          	ld	a5,-40(s0)
ffffffe0002031fc:	0007c783          	lbu	a5,0(a5)
ffffffe000203200:	00078713          	mv	a4,a5
ffffffe000203204:	02b00793          	li	a5,43
ffffffe000203208:	00f71863          	bne	a4,a5,ffffffe000203218 <strtol+0xa8>
        p++;
ffffffe00020320c:	fd843783          	ld	a5,-40(s0)
ffffffe000203210:	00178793          	addi	a5,a5,1
ffffffe000203214:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000203218:	fbc42783          	lw	a5,-68(s0)
ffffffe00020321c:	0007879b          	sext.w	a5,a5
ffffffe000203220:	06079c63          	bnez	a5,ffffffe000203298 <strtol+0x128>
        if (*p == '0') {
ffffffe000203224:	fd843783          	ld	a5,-40(s0)
ffffffe000203228:	0007c783          	lbu	a5,0(a5)
ffffffe00020322c:	00078713          	mv	a4,a5
ffffffe000203230:	03000793          	li	a5,48
ffffffe000203234:	04f71e63          	bne	a4,a5,ffffffe000203290 <strtol+0x120>
            p++;
ffffffe000203238:	fd843783          	ld	a5,-40(s0)
ffffffe00020323c:	00178793          	addi	a5,a5,1
ffffffe000203240:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000203244:	fd843783          	ld	a5,-40(s0)
ffffffe000203248:	0007c783          	lbu	a5,0(a5)
ffffffe00020324c:	00078713          	mv	a4,a5
ffffffe000203250:	07800793          	li	a5,120
ffffffe000203254:	00f70c63          	beq	a4,a5,ffffffe00020326c <strtol+0xfc>
ffffffe000203258:	fd843783          	ld	a5,-40(s0)
ffffffe00020325c:	0007c783          	lbu	a5,0(a5)
ffffffe000203260:	00078713          	mv	a4,a5
ffffffe000203264:	05800793          	li	a5,88
ffffffe000203268:	00f71e63          	bne	a4,a5,ffffffe000203284 <strtol+0x114>
                base = 16;
ffffffe00020326c:	01000793          	li	a5,16
ffffffe000203270:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000203274:	fd843783          	ld	a5,-40(s0)
ffffffe000203278:	00178793          	addi	a5,a5,1
ffffffe00020327c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000203280:	0180006f          	j	ffffffe000203298 <strtol+0x128>
            } else {
                base = 8;
ffffffe000203284:	00800793          	li	a5,8
ffffffe000203288:	faf42e23          	sw	a5,-68(s0)
ffffffe00020328c:	00c0006f          	j	ffffffe000203298 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000203290:	00a00793          	li	a5,10
ffffffe000203294:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000203298:	fd843783          	ld	a5,-40(s0)
ffffffe00020329c:	0007c783          	lbu	a5,0(a5)
ffffffe0002032a0:	00078713          	mv	a4,a5
ffffffe0002032a4:	02f00793          	li	a5,47
ffffffe0002032a8:	02e7f863          	bgeu	a5,a4,ffffffe0002032d8 <strtol+0x168>
ffffffe0002032ac:	fd843783          	ld	a5,-40(s0)
ffffffe0002032b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002032b4:	00078713          	mv	a4,a5
ffffffe0002032b8:	03900793          	li	a5,57
ffffffe0002032bc:	00e7ee63          	bltu	a5,a4,ffffffe0002032d8 <strtol+0x168>
            digit = *p - '0';
ffffffe0002032c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002032c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002032c8:	0007879b          	sext.w	a5,a5
ffffffe0002032cc:	fd07879b          	addiw	a5,a5,-48
ffffffe0002032d0:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002032d4:	0800006f          	j	ffffffe000203354 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe0002032d8:	fd843783          	ld	a5,-40(s0)
ffffffe0002032dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002032e0:	00078713          	mv	a4,a5
ffffffe0002032e4:	06000793          	li	a5,96
ffffffe0002032e8:	02e7f863          	bgeu	a5,a4,ffffffe000203318 <strtol+0x1a8>
ffffffe0002032ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002032f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002032f4:	00078713          	mv	a4,a5
ffffffe0002032f8:	07a00793          	li	a5,122
ffffffe0002032fc:	00e7ee63          	bltu	a5,a4,ffffffe000203318 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000203300:	fd843783          	ld	a5,-40(s0)
ffffffe000203304:	0007c783          	lbu	a5,0(a5)
ffffffe000203308:	0007879b          	sext.w	a5,a5
ffffffe00020330c:	fa97879b          	addiw	a5,a5,-87
ffffffe000203310:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203314:	0400006f          	j	ffffffe000203354 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000203318:	fd843783          	ld	a5,-40(s0)
ffffffe00020331c:	0007c783          	lbu	a5,0(a5)
ffffffe000203320:	00078713          	mv	a4,a5
ffffffe000203324:	04000793          	li	a5,64
ffffffe000203328:	06e7f863          	bgeu	a5,a4,ffffffe000203398 <strtol+0x228>
ffffffe00020332c:	fd843783          	ld	a5,-40(s0)
ffffffe000203330:	0007c783          	lbu	a5,0(a5)
ffffffe000203334:	00078713          	mv	a4,a5
ffffffe000203338:	05a00793          	li	a5,90
ffffffe00020333c:	04e7ee63          	bltu	a5,a4,ffffffe000203398 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000203340:	fd843783          	ld	a5,-40(s0)
ffffffe000203344:	0007c783          	lbu	a5,0(a5)
ffffffe000203348:	0007879b          	sext.w	a5,a5
ffffffe00020334c:	fc97879b          	addiw	a5,a5,-55
ffffffe000203350:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000203354:	fd442783          	lw	a5,-44(s0)
ffffffe000203358:	00078713          	mv	a4,a5
ffffffe00020335c:	fbc42783          	lw	a5,-68(s0)
ffffffe000203360:	0007071b          	sext.w	a4,a4
ffffffe000203364:	0007879b          	sext.w	a5,a5
ffffffe000203368:	02f75663          	bge	a4,a5,ffffffe000203394 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe00020336c:	fbc42703          	lw	a4,-68(s0)
ffffffe000203370:	fe843783          	ld	a5,-24(s0)
ffffffe000203374:	02f70733          	mul	a4,a4,a5
ffffffe000203378:	fd442783          	lw	a5,-44(s0)
ffffffe00020337c:	00f707b3          	add	a5,a4,a5
ffffffe000203380:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000203384:	fd843783          	ld	a5,-40(s0)
ffffffe000203388:	00178793          	addi	a5,a5,1
ffffffe00020338c:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000203390:	f09ff06f          	j	ffffffe000203298 <strtol+0x128>
            break;
ffffffe000203394:	00000013          	nop
    }

    if (endptr) {
ffffffe000203398:	fc043783          	ld	a5,-64(s0)
ffffffe00020339c:	00078863          	beqz	a5,ffffffe0002033ac <strtol+0x23c>
        *endptr = (char *)p;
ffffffe0002033a0:	fc043783          	ld	a5,-64(s0)
ffffffe0002033a4:	fd843703          	ld	a4,-40(s0)
ffffffe0002033a8:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe0002033ac:	fe744783          	lbu	a5,-25(s0)
ffffffe0002033b0:	0ff7f793          	zext.b	a5,a5
ffffffe0002033b4:	00078863          	beqz	a5,ffffffe0002033c4 <strtol+0x254>
ffffffe0002033b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002033bc:	40f007b3          	neg	a5,a5
ffffffe0002033c0:	0080006f          	j	ffffffe0002033c8 <strtol+0x258>
ffffffe0002033c4:	fe843783          	ld	a5,-24(s0)
}
ffffffe0002033c8:	00078513          	mv	a0,a5
ffffffe0002033cc:	04813083          	ld	ra,72(sp)
ffffffe0002033d0:	04013403          	ld	s0,64(sp)
ffffffe0002033d4:	05010113          	addi	sp,sp,80
ffffffe0002033d8:	00008067          	ret

ffffffe0002033dc <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe0002033dc:	fd010113          	addi	sp,sp,-48
ffffffe0002033e0:	02113423          	sd	ra,40(sp)
ffffffe0002033e4:	02813023          	sd	s0,32(sp)
ffffffe0002033e8:	03010413          	addi	s0,sp,48
ffffffe0002033ec:	fca43c23          	sd	a0,-40(s0)
ffffffe0002033f0:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe0002033f4:	fd043783          	ld	a5,-48(s0)
ffffffe0002033f8:	00079863          	bnez	a5,ffffffe000203408 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe0002033fc:	00004797          	auipc	a5,0x4
ffffffe000203400:	f6c78793          	addi	a5,a5,-148 # ffffffe000207368 <_srodata+0x368>
ffffffe000203404:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000203408:	fd043783          	ld	a5,-48(s0)
ffffffe00020340c:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000203410:	0240006f          	j	ffffffe000203434 <puts_wo_nl+0x58>
        putch(*p++);
ffffffe000203414:	fe843783          	ld	a5,-24(s0)
ffffffe000203418:	00178713          	addi	a4,a5,1
ffffffe00020341c:	fee43423          	sd	a4,-24(s0)
ffffffe000203420:	0007c783          	lbu	a5,0(a5)
ffffffe000203424:	0007871b          	sext.w	a4,a5
ffffffe000203428:	fd843783          	ld	a5,-40(s0)
ffffffe00020342c:	00070513          	mv	a0,a4
ffffffe000203430:	000780e7          	jalr	a5
    while (*p) {
ffffffe000203434:	fe843783          	ld	a5,-24(s0)
ffffffe000203438:	0007c783          	lbu	a5,0(a5)
ffffffe00020343c:	fc079ce3          	bnez	a5,ffffffe000203414 <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000203440:	fe843703          	ld	a4,-24(s0)
ffffffe000203444:	fd043783          	ld	a5,-48(s0)
ffffffe000203448:	40f707b3          	sub	a5,a4,a5
ffffffe00020344c:	0007879b          	sext.w	a5,a5
}
ffffffe000203450:	00078513          	mv	a0,a5
ffffffe000203454:	02813083          	ld	ra,40(sp)
ffffffe000203458:	02013403          	ld	s0,32(sp)
ffffffe00020345c:	03010113          	addi	sp,sp,48
ffffffe000203460:	00008067          	ret

ffffffe000203464 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000203464:	f9010113          	addi	sp,sp,-112
ffffffe000203468:	06113423          	sd	ra,104(sp)
ffffffe00020346c:	06813023          	sd	s0,96(sp)
ffffffe000203470:	07010413          	addi	s0,sp,112
ffffffe000203474:	faa43423          	sd	a0,-88(s0)
ffffffe000203478:	fab43023          	sd	a1,-96(s0)
ffffffe00020347c:	00060793          	mv	a5,a2
ffffffe000203480:	f8d43823          	sd	a3,-112(s0)
ffffffe000203484:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000203488:	f9f44783          	lbu	a5,-97(s0)
ffffffe00020348c:	0ff7f793          	zext.b	a5,a5
ffffffe000203490:	02078663          	beqz	a5,ffffffe0002034bc <print_dec_int+0x58>
ffffffe000203494:	fa043703          	ld	a4,-96(s0)
ffffffe000203498:	fff00793          	li	a5,-1
ffffffe00020349c:	03f79793          	slli	a5,a5,0x3f
ffffffe0002034a0:	00f71e63          	bne	a4,a5,ffffffe0002034bc <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe0002034a4:	00004597          	auipc	a1,0x4
ffffffe0002034a8:	ecc58593          	addi	a1,a1,-308 # ffffffe000207370 <_srodata+0x370>
ffffffe0002034ac:	fa843503          	ld	a0,-88(s0)
ffffffe0002034b0:	f2dff0ef          	jal	ffffffe0002033dc <puts_wo_nl>
ffffffe0002034b4:	00050793          	mv	a5,a0
ffffffe0002034b8:	2a00006f          	j	ffffffe000203758 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe0002034bc:	f9043783          	ld	a5,-112(s0)
ffffffe0002034c0:	00c7a783          	lw	a5,12(a5)
ffffffe0002034c4:	00079a63          	bnez	a5,ffffffe0002034d8 <print_dec_int+0x74>
ffffffe0002034c8:	fa043783          	ld	a5,-96(s0)
ffffffe0002034cc:	00079663          	bnez	a5,ffffffe0002034d8 <print_dec_int+0x74>
        return 0;
ffffffe0002034d0:	00000793          	li	a5,0
ffffffe0002034d4:	2840006f          	j	ffffffe000203758 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe0002034d8:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe0002034dc:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002034e0:	0ff7f793          	zext.b	a5,a5
ffffffe0002034e4:	02078063          	beqz	a5,ffffffe000203504 <print_dec_int+0xa0>
ffffffe0002034e8:	fa043783          	ld	a5,-96(s0)
ffffffe0002034ec:	0007dc63          	bgez	a5,ffffffe000203504 <print_dec_int+0xa0>
        neg = true;
ffffffe0002034f0:	00100793          	li	a5,1
ffffffe0002034f4:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe0002034f8:	fa043783          	ld	a5,-96(s0)
ffffffe0002034fc:	40f007b3          	neg	a5,a5
ffffffe000203500:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000203504:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000203508:	f9f44783          	lbu	a5,-97(s0)
ffffffe00020350c:	0ff7f793          	zext.b	a5,a5
ffffffe000203510:	02078863          	beqz	a5,ffffffe000203540 <print_dec_int+0xdc>
ffffffe000203514:	fef44783          	lbu	a5,-17(s0)
ffffffe000203518:	0ff7f793          	zext.b	a5,a5
ffffffe00020351c:	00079e63          	bnez	a5,ffffffe000203538 <print_dec_int+0xd4>
ffffffe000203520:	f9043783          	ld	a5,-112(s0)
ffffffe000203524:	0057c783          	lbu	a5,5(a5)
ffffffe000203528:	00079863          	bnez	a5,ffffffe000203538 <print_dec_int+0xd4>
ffffffe00020352c:	f9043783          	ld	a5,-112(s0)
ffffffe000203530:	0047c783          	lbu	a5,4(a5)
ffffffe000203534:	00078663          	beqz	a5,ffffffe000203540 <print_dec_int+0xdc>
ffffffe000203538:	00100793          	li	a5,1
ffffffe00020353c:	0080006f          	j	ffffffe000203544 <print_dec_int+0xe0>
ffffffe000203540:	00000793          	li	a5,0
ffffffe000203544:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000203548:	fd744783          	lbu	a5,-41(s0)
ffffffe00020354c:	0017f793          	andi	a5,a5,1
ffffffe000203550:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000203554:	fa043703          	ld	a4,-96(s0)
ffffffe000203558:	00a00793          	li	a5,10
ffffffe00020355c:	02f777b3          	remu	a5,a4,a5
ffffffe000203560:	0ff7f713          	zext.b	a4,a5
ffffffe000203564:	fe842783          	lw	a5,-24(s0)
ffffffe000203568:	0017869b          	addiw	a3,a5,1
ffffffe00020356c:	fed42423          	sw	a3,-24(s0)
ffffffe000203570:	0307071b          	addiw	a4,a4,48
ffffffe000203574:	0ff77713          	zext.b	a4,a4
ffffffe000203578:	ff078793          	addi	a5,a5,-16
ffffffe00020357c:	008787b3          	add	a5,a5,s0
ffffffe000203580:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000203584:	fa043703          	ld	a4,-96(s0)
ffffffe000203588:	00a00793          	li	a5,10
ffffffe00020358c:	02f757b3          	divu	a5,a4,a5
ffffffe000203590:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe000203594:	fa043783          	ld	a5,-96(s0)
ffffffe000203598:	fa079ee3          	bnez	a5,ffffffe000203554 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe00020359c:	f9043783          	ld	a5,-112(s0)
ffffffe0002035a0:	00c7a783          	lw	a5,12(a5)
ffffffe0002035a4:	00078713          	mv	a4,a5
ffffffe0002035a8:	fff00793          	li	a5,-1
ffffffe0002035ac:	02f71063          	bne	a4,a5,ffffffe0002035cc <print_dec_int+0x168>
ffffffe0002035b0:	f9043783          	ld	a5,-112(s0)
ffffffe0002035b4:	0037c783          	lbu	a5,3(a5)
ffffffe0002035b8:	00078a63          	beqz	a5,ffffffe0002035cc <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe0002035bc:	f9043783          	ld	a5,-112(s0)
ffffffe0002035c0:	0087a703          	lw	a4,8(a5)
ffffffe0002035c4:	f9043783          	ld	a5,-112(s0)
ffffffe0002035c8:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe0002035cc:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002035d0:	f9043783          	ld	a5,-112(s0)
ffffffe0002035d4:	0087a703          	lw	a4,8(a5)
ffffffe0002035d8:	fe842783          	lw	a5,-24(s0)
ffffffe0002035dc:	fcf42823          	sw	a5,-48(s0)
ffffffe0002035e0:	f9043783          	ld	a5,-112(s0)
ffffffe0002035e4:	00c7a783          	lw	a5,12(a5)
ffffffe0002035e8:	fcf42623          	sw	a5,-52(s0)
ffffffe0002035ec:	fd042783          	lw	a5,-48(s0)
ffffffe0002035f0:	00078593          	mv	a1,a5
ffffffe0002035f4:	fcc42783          	lw	a5,-52(s0)
ffffffe0002035f8:	00078613          	mv	a2,a5
ffffffe0002035fc:	0006069b          	sext.w	a3,a2
ffffffe000203600:	0005879b          	sext.w	a5,a1
ffffffe000203604:	00f6d463          	bge	a3,a5,ffffffe00020360c <print_dec_int+0x1a8>
ffffffe000203608:	00058613          	mv	a2,a1
ffffffe00020360c:	0006079b          	sext.w	a5,a2
ffffffe000203610:	40f707bb          	subw	a5,a4,a5
ffffffe000203614:	0007871b          	sext.w	a4,a5
ffffffe000203618:	fd744783          	lbu	a5,-41(s0)
ffffffe00020361c:	0007879b          	sext.w	a5,a5
ffffffe000203620:	40f707bb          	subw	a5,a4,a5
ffffffe000203624:	fef42023          	sw	a5,-32(s0)
ffffffe000203628:	0280006f          	j	ffffffe000203650 <print_dec_int+0x1ec>
        putch(' ');
ffffffe00020362c:	fa843783          	ld	a5,-88(s0)
ffffffe000203630:	02000513          	li	a0,32
ffffffe000203634:	000780e7          	jalr	a5
        ++written;
ffffffe000203638:	fe442783          	lw	a5,-28(s0)
ffffffe00020363c:	0017879b          	addiw	a5,a5,1
ffffffe000203640:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000203644:	fe042783          	lw	a5,-32(s0)
ffffffe000203648:	fff7879b          	addiw	a5,a5,-1
ffffffe00020364c:	fef42023          	sw	a5,-32(s0)
ffffffe000203650:	fe042783          	lw	a5,-32(s0)
ffffffe000203654:	0007879b          	sext.w	a5,a5
ffffffe000203658:	fcf04ae3          	bgtz	a5,ffffffe00020362c <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe00020365c:	fd744783          	lbu	a5,-41(s0)
ffffffe000203660:	0ff7f793          	zext.b	a5,a5
ffffffe000203664:	04078463          	beqz	a5,ffffffe0002036ac <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000203668:	fef44783          	lbu	a5,-17(s0)
ffffffe00020366c:	0ff7f793          	zext.b	a5,a5
ffffffe000203670:	00078663          	beqz	a5,ffffffe00020367c <print_dec_int+0x218>
ffffffe000203674:	02d00793          	li	a5,45
ffffffe000203678:	01c0006f          	j	ffffffe000203694 <print_dec_int+0x230>
ffffffe00020367c:	f9043783          	ld	a5,-112(s0)
ffffffe000203680:	0057c783          	lbu	a5,5(a5)
ffffffe000203684:	00078663          	beqz	a5,ffffffe000203690 <print_dec_int+0x22c>
ffffffe000203688:	02b00793          	li	a5,43
ffffffe00020368c:	0080006f          	j	ffffffe000203694 <print_dec_int+0x230>
ffffffe000203690:	02000793          	li	a5,32
ffffffe000203694:	fa843703          	ld	a4,-88(s0)
ffffffe000203698:	00078513          	mv	a0,a5
ffffffe00020369c:	000700e7          	jalr	a4
        ++written;
ffffffe0002036a0:	fe442783          	lw	a5,-28(s0)
ffffffe0002036a4:	0017879b          	addiw	a5,a5,1
ffffffe0002036a8:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002036ac:	fe842783          	lw	a5,-24(s0)
ffffffe0002036b0:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002036b4:	0280006f          	j	ffffffe0002036dc <print_dec_int+0x278>
        putch('0');
ffffffe0002036b8:	fa843783          	ld	a5,-88(s0)
ffffffe0002036bc:	03000513          	li	a0,48
ffffffe0002036c0:	000780e7          	jalr	a5
        ++written;
ffffffe0002036c4:	fe442783          	lw	a5,-28(s0)
ffffffe0002036c8:	0017879b          	addiw	a5,a5,1
ffffffe0002036cc:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002036d0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036d4:	0017879b          	addiw	a5,a5,1
ffffffe0002036d8:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002036dc:	f9043783          	ld	a5,-112(s0)
ffffffe0002036e0:	00c7a703          	lw	a4,12(a5)
ffffffe0002036e4:	fd744783          	lbu	a5,-41(s0)
ffffffe0002036e8:	0007879b          	sext.w	a5,a5
ffffffe0002036ec:	40f707bb          	subw	a5,a4,a5
ffffffe0002036f0:	0007871b          	sext.w	a4,a5
ffffffe0002036f4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036f8:	0007879b          	sext.w	a5,a5
ffffffe0002036fc:	fae7cee3          	blt	a5,a4,ffffffe0002036b8 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000203700:	fe842783          	lw	a5,-24(s0)
ffffffe000203704:	fff7879b          	addiw	a5,a5,-1
ffffffe000203708:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020370c:	03c0006f          	j	ffffffe000203748 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000203710:	fd842783          	lw	a5,-40(s0)
ffffffe000203714:	ff078793          	addi	a5,a5,-16
ffffffe000203718:	008787b3          	add	a5,a5,s0
ffffffe00020371c:	fc87c783          	lbu	a5,-56(a5)
ffffffe000203720:	0007871b          	sext.w	a4,a5
ffffffe000203724:	fa843783          	ld	a5,-88(s0)
ffffffe000203728:	00070513          	mv	a0,a4
ffffffe00020372c:	000780e7          	jalr	a5
        ++written;
ffffffe000203730:	fe442783          	lw	a5,-28(s0)
ffffffe000203734:	0017879b          	addiw	a5,a5,1
ffffffe000203738:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe00020373c:	fd842783          	lw	a5,-40(s0)
ffffffe000203740:	fff7879b          	addiw	a5,a5,-1
ffffffe000203744:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203748:	fd842783          	lw	a5,-40(s0)
ffffffe00020374c:	0007879b          	sext.w	a5,a5
ffffffe000203750:	fc07d0e3          	bgez	a5,ffffffe000203710 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000203754:	fe442783          	lw	a5,-28(s0)
}
ffffffe000203758:	00078513          	mv	a0,a5
ffffffe00020375c:	06813083          	ld	ra,104(sp)
ffffffe000203760:	06013403          	ld	s0,96(sp)
ffffffe000203764:	07010113          	addi	sp,sp,112
ffffffe000203768:	00008067          	ret

ffffffe00020376c <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe00020376c:	f4010113          	addi	sp,sp,-192
ffffffe000203770:	0a113c23          	sd	ra,184(sp)
ffffffe000203774:	0a813823          	sd	s0,176(sp)
ffffffe000203778:	0c010413          	addi	s0,sp,192
ffffffe00020377c:	f4a43c23          	sd	a0,-168(s0)
ffffffe000203780:	f4b43823          	sd	a1,-176(s0)
ffffffe000203784:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000203788:	f8043023          	sd	zero,-128(s0)
ffffffe00020378c:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000203790:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000203794:	7a40006f          	j	ffffffe000203f38 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000203798:	f8044783          	lbu	a5,-128(s0)
ffffffe00020379c:	72078e63          	beqz	a5,ffffffe000203ed8 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe0002037a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002037a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002037a8:	00078713          	mv	a4,a5
ffffffe0002037ac:	02300793          	li	a5,35
ffffffe0002037b0:	00f71863          	bne	a4,a5,ffffffe0002037c0 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe0002037b4:	00100793          	li	a5,1
ffffffe0002037b8:	f8f40123          	sb	a5,-126(s0)
ffffffe0002037bc:	7700006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe0002037c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002037c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002037c8:	00078713          	mv	a4,a5
ffffffe0002037cc:	03000793          	li	a5,48
ffffffe0002037d0:	00f71863          	bne	a4,a5,ffffffe0002037e0 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe0002037d4:	00100793          	li	a5,1
ffffffe0002037d8:	f8f401a3          	sb	a5,-125(s0)
ffffffe0002037dc:	7500006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe0002037e0:	f5043783          	ld	a5,-176(s0)
ffffffe0002037e4:	0007c783          	lbu	a5,0(a5)
ffffffe0002037e8:	00078713          	mv	a4,a5
ffffffe0002037ec:	06c00793          	li	a5,108
ffffffe0002037f0:	04f70063          	beq	a4,a5,ffffffe000203830 <vprintfmt+0xc4>
ffffffe0002037f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002037f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002037fc:	00078713          	mv	a4,a5
ffffffe000203800:	07a00793          	li	a5,122
ffffffe000203804:	02f70663          	beq	a4,a5,ffffffe000203830 <vprintfmt+0xc4>
ffffffe000203808:	f5043783          	ld	a5,-176(s0)
ffffffe00020380c:	0007c783          	lbu	a5,0(a5)
ffffffe000203810:	00078713          	mv	a4,a5
ffffffe000203814:	07400793          	li	a5,116
ffffffe000203818:	00f70c63          	beq	a4,a5,ffffffe000203830 <vprintfmt+0xc4>
ffffffe00020381c:	f5043783          	ld	a5,-176(s0)
ffffffe000203820:	0007c783          	lbu	a5,0(a5)
ffffffe000203824:	00078713          	mv	a4,a5
ffffffe000203828:	06a00793          	li	a5,106
ffffffe00020382c:	00f71863          	bne	a4,a5,ffffffe00020383c <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000203830:	00100793          	li	a5,1
ffffffe000203834:	f8f400a3          	sb	a5,-127(s0)
ffffffe000203838:	6f40006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe00020383c:	f5043783          	ld	a5,-176(s0)
ffffffe000203840:	0007c783          	lbu	a5,0(a5)
ffffffe000203844:	00078713          	mv	a4,a5
ffffffe000203848:	02b00793          	li	a5,43
ffffffe00020384c:	00f71863          	bne	a4,a5,ffffffe00020385c <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000203850:	00100793          	li	a5,1
ffffffe000203854:	f8f402a3          	sb	a5,-123(s0)
ffffffe000203858:	6d40006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe00020385c:	f5043783          	ld	a5,-176(s0)
ffffffe000203860:	0007c783          	lbu	a5,0(a5)
ffffffe000203864:	00078713          	mv	a4,a5
ffffffe000203868:	02000793          	li	a5,32
ffffffe00020386c:	00f71863          	bne	a4,a5,ffffffe00020387c <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000203870:	00100793          	li	a5,1
ffffffe000203874:	f8f40223          	sb	a5,-124(s0)
ffffffe000203878:	6b40006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe00020387c:	f5043783          	ld	a5,-176(s0)
ffffffe000203880:	0007c783          	lbu	a5,0(a5)
ffffffe000203884:	00078713          	mv	a4,a5
ffffffe000203888:	02a00793          	li	a5,42
ffffffe00020388c:	00f71e63          	bne	a4,a5,ffffffe0002038a8 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000203890:	f4843783          	ld	a5,-184(s0)
ffffffe000203894:	00878713          	addi	a4,a5,8
ffffffe000203898:	f4e43423          	sd	a4,-184(s0)
ffffffe00020389c:	0007a783          	lw	a5,0(a5)
ffffffe0002038a0:	f8f42423          	sw	a5,-120(s0)
ffffffe0002038a4:	6880006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe0002038a8:	f5043783          	ld	a5,-176(s0)
ffffffe0002038ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002038b0:	00078713          	mv	a4,a5
ffffffe0002038b4:	03000793          	li	a5,48
ffffffe0002038b8:	04e7f663          	bgeu	a5,a4,ffffffe000203904 <vprintfmt+0x198>
ffffffe0002038bc:	f5043783          	ld	a5,-176(s0)
ffffffe0002038c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002038c4:	00078713          	mv	a4,a5
ffffffe0002038c8:	03900793          	li	a5,57
ffffffe0002038cc:	02e7ec63          	bltu	a5,a4,ffffffe000203904 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe0002038d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002038d4:	f5040713          	addi	a4,s0,-176
ffffffe0002038d8:	00a00613          	li	a2,10
ffffffe0002038dc:	00070593          	mv	a1,a4
ffffffe0002038e0:	00078513          	mv	a0,a5
ffffffe0002038e4:	88dff0ef          	jal	ffffffe000203170 <strtol>
ffffffe0002038e8:	00050793          	mv	a5,a0
ffffffe0002038ec:	0007879b          	sext.w	a5,a5
ffffffe0002038f0:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe0002038f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002038f8:	fff78793          	addi	a5,a5,-1
ffffffe0002038fc:	f4f43823          	sd	a5,-176(s0)
ffffffe000203900:	62c0006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000203904:	f5043783          	ld	a5,-176(s0)
ffffffe000203908:	0007c783          	lbu	a5,0(a5)
ffffffe00020390c:	00078713          	mv	a4,a5
ffffffe000203910:	02e00793          	li	a5,46
ffffffe000203914:	06f71863          	bne	a4,a5,ffffffe000203984 <vprintfmt+0x218>
                fmt++;
ffffffe000203918:	f5043783          	ld	a5,-176(s0)
ffffffe00020391c:	00178793          	addi	a5,a5,1
ffffffe000203920:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000203924:	f5043783          	ld	a5,-176(s0)
ffffffe000203928:	0007c783          	lbu	a5,0(a5)
ffffffe00020392c:	00078713          	mv	a4,a5
ffffffe000203930:	02a00793          	li	a5,42
ffffffe000203934:	00f71e63          	bne	a4,a5,ffffffe000203950 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe000203938:	f4843783          	ld	a5,-184(s0)
ffffffe00020393c:	00878713          	addi	a4,a5,8
ffffffe000203940:	f4e43423          	sd	a4,-184(s0)
ffffffe000203944:	0007a783          	lw	a5,0(a5)
ffffffe000203948:	f8f42623          	sw	a5,-116(s0)
ffffffe00020394c:	5e00006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000203950:	f5043783          	ld	a5,-176(s0)
ffffffe000203954:	f5040713          	addi	a4,s0,-176
ffffffe000203958:	00a00613          	li	a2,10
ffffffe00020395c:	00070593          	mv	a1,a4
ffffffe000203960:	00078513          	mv	a0,a5
ffffffe000203964:	80dff0ef          	jal	ffffffe000203170 <strtol>
ffffffe000203968:	00050793          	mv	a5,a0
ffffffe00020396c:	0007879b          	sext.w	a5,a5
ffffffe000203970:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000203974:	f5043783          	ld	a5,-176(s0)
ffffffe000203978:	fff78793          	addi	a5,a5,-1
ffffffe00020397c:	f4f43823          	sd	a5,-176(s0)
ffffffe000203980:	5ac0006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203984:	f5043783          	ld	a5,-176(s0)
ffffffe000203988:	0007c783          	lbu	a5,0(a5)
ffffffe00020398c:	00078713          	mv	a4,a5
ffffffe000203990:	07800793          	li	a5,120
ffffffe000203994:	02f70663          	beq	a4,a5,ffffffe0002039c0 <vprintfmt+0x254>
ffffffe000203998:	f5043783          	ld	a5,-176(s0)
ffffffe00020399c:	0007c783          	lbu	a5,0(a5)
ffffffe0002039a0:	00078713          	mv	a4,a5
ffffffe0002039a4:	05800793          	li	a5,88
ffffffe0002039a8:	00f70c63          	beq	a4,a5,ffffffe0002039c0 <vprintfmt+0x254>
ffffffe0002039ac:	f5043783          	ld	a5,-176(s0)
ffffffe0002039b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002039b4:	00078713          	mv	a4,a5
ffffffe0002039b8:	07000793          	li	a5,112
ffffffe0002039bc:	30f71263          	bne	a4,a5,ffffffe000203cc0 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe0002039c0:	f5043783          	ld	a5,-176(s0)
ffffffe0002039c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002039c8:	00078713          	mv	a4,a5
ffffffe0002039cc:	07000793          	li	a5,112
ffffffe0002039d0:	00f70663          	beq	a4,a5,ffffffe0002039dc <vprintfmt+0x270>
ffffffe0002039d4:	f8144783          	lbu	a5,-127(s0)
ffffffe0002039d8:	00078663          	beqz	a5,ffffffe0002039e4 <vprintfmt+0x278>
ffffffe0002039dc:	00100793          	li	a5,1
ffffffe0002039e0:	0080006f          	j	ffffffe0002039e8 <vprintfmt+0x27c>
ffffffe0002039e4:	00000793          	li	a5,0
ffffffe0002039e8:	faf403a3          	sb	a5,-89(s0)
ffffffe0002039ec:	fa744783          	lbu	a5,-89(s0)
ffffffe0002039f0:	0017f793          	andi	a5,a5,1
ffffffe0002039f4:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002039f8:	fa744783          	lbu	a5,-89(s0)
ffffffe0002039fc:	0ff7f793          	zext.b	a5,a5
ffffffe000203a00:	00078c63          	beqz	a5,ffffffe000203a18 <vprintfmt+0x2ac>
ffffffe000203a04:	f4843783          	ld	a5,-184(s0)
ffffffe000203a08:	00878713          	addi	a4,a5,8
ffffffe000203a0c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203a10:	0007b783          	ld	a5,0(a5)
ffffffe000203a14:	01c0006f          	j	ffffffe000203a30 <vprintfmt+0x2c4>
ffffffe000203a18:	f4843783          	ld	a5,-184(s0)
ffffffe000203a1c:	00878713          	addi	a4,a5,8
ffffffe000203a20:	f4e43423          	sd	a4,-184(s0)
ffffffe000203a24:	0007a783          	lw	a5,0(a5)
ffffffe000203a28:	02079793          	slli	a5,a5,0x20
ffffffe000203a2c:	0207d793          	srli	a5,a5,0x20
ffffffe000203a30:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000203a34:	f8c42783          	lw	a5,-116(s0)
ffffffe000203a38:	02079463          	bnez	a5,ffffffe000203a60 <vprintfmt+0x2f4>
ffffffe000203a3c:	fe043783          	ld	a5,-32(s0)
ffffffe000203a40:	02079063          	bnez	a5,ffffffe000203a60 <vprintfmt+0x2f4>
ffffffe000203a44:	f5043783          	ld	a5,-176(s0)
ffffffe000203a48:	0007c783          	lbu	a5,0(a5)
ffffffe000203a4c:	00078713          	mv	a4,a5
ffffffe000203a50:	07000793          	li	a5,112
ffffffe000203a54:	00f70663          	beq	a4,a5,ffffffe000203a60 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000203a58:	f8040023          	sb	zero,-128(s0)
ffffffe000203a5c:	4d00006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000203a60:	f5043783          	ld	a5,-176(s0)
ffffffe000203a64:	0007c783          	lbu	a5,0(a5)
ffffffe000203a68:	00078713          	mv	a4,a5
ffffffe000203a6c:	07000793          	li	a5,112
ffffffe000203a70:	00f70a63          	beq	a4,a5,ffffffe000203a84 <vprintfmt+0x318>
ffffffe000203a74:	f8244783          	lbu	a5,-126(s0)
ffffffe000203a78:	00078a63          	beqz	a5,ffffffe000203a8c <vprintfmt+0x320>
ffffffe000203a7c:	fe043783          	ld	a5,-32(s0)
ffffffe000203a80:	00078663          	beqz	a5,ffffffe000203a8c <vprintfmt+0x320>
ffffffe000203a84:	00100793          	li	a5,1
ffffffe000203a88:	0080006f          	j	ffffffe000203a90 <vprintfmt+0x324>
ffffffe000203a8c:	00000793          	li	a5,0
ffffffe000203a90:	faf40323          	sb	a5,-90(s0)
ffffffe000203a94:	fa644783          	lbu	a5,-90(s0)
ffffffe000203a98:	0017f793          	andi	a5,a5,1
ffffffe000203a9c:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000203aa0:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000203aa4:	f5043783          	ld	a5,-176(s0)
ffffffe000203aa8:	0007c783          	lbu	a5,0(a5)
ffffffe000203aac:	00078713          	mv	a4,a5
ffffffe000203ab0:	05800793          	li	a5,88
ffffffe000203ab4:	00f71863          	bne	a4,a5,ffffffe000203ac4 <vprintfmt+0x358>
ffffffe000203ab8:	00004797          	auipc	a5,0x4
ffffffe000203abc:	8d078793          	addi	a5,a5,-1840 # ffffffe000207388 <upperxdigits.1>
ffffffe000203ac0:	00c0006f          	j	ffffffe000203acc <vprintfmt+0x360>
ffffffe000203ac4:	00004797          	auipc	a5,0x4
ffffffe000203ac8:	8dc78793          	addi	a5,a5,-1828 # ffffffe0002073a0 <lowerxdigits.0>
ffffffe000203acc:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000203ad0:	fe043783          	ld	a5,-32(s0)
ffffffe000203ad4:	00f7f793          	andi	a5,a5,15
ffffffe000203ad8:	f9843703          	ld	a4,-104(s0)
ffffffe000203adc:	00f70733          	add	a4,a4,a5
ffffffe000203ae0:	fdc42783          	lw	a5,-36(s0)
ffffffe000203ae4:	0017869b          	addiw	a3,a5,1
ffffffe000203ae8:	fcd42e23          	sw	a3,-36(s0)
ffffffe000203aec:	00074703          	lbu	a4,0(a4)
ffffffe000203af0:	ff078793          	addi	a5,a5,-16
ffffffe000203af4:	008787b3          	add	a5,a5,s0
ffffffe000203af8:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000203afc:	fe043783          	ld	a5,-32(s0)
ffffffe000203b00:	0047d793          	srli	a5,a5,0x4
ffffffe000203b04:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000203b08:	fe043783          	ld	a5,-32(s0)
ffffffe000203b0c:	fc0792e3          	bnez	a5,ffffffe000203ad0 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000203b10:	f8c42783          	lw	a5,-116(s0)
ffffffe000203b14:	00078713          	mv	a4,a5
ffffffe000203b18:	fff00793          	li	a5,-1
ffffffe000203b1c:	02f71663          	bne	a4,a5,ffffffe000203b48 <vprintfmt+0x3dc>
ffffffe000203b20:	f8344783          	lbu	a5,-125(s0)
ffffffe000203b24:	02078263          	beqz	a5,ffffffe000203b48 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000203b28:	f8842703          	lw	a4,-120(s0)
ffffffe000203b2c:	fa644783          	lbu	a5,-90(s0)
ffffffe000203b30:	0007879b          	sext.w	a5,a5
ffffffe000203b34:	0017979b          	slliw	a5,a5,0x1
ffffffe000203b38:	0007879b          	sext.w	a5,a5
ffffffe000203b3c:	40f707bb          	subw	a5,a4,a5
ffffffe000203b40:	0007879b          	sext.w	a5,a5
ffffffe000203b44:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000203b48:	f8842703          	lw	a4,-120(s0)
ffffffe000203b4c:	fa644783          	lbu	a5,-90(s0)
ffffffe000203b50:	0007879b          	sext.w	a5,a5
ffffffe000203b54:	0017979b          	slliw	a5,a5,0x1
ffffffe000203b58:	0007879b          	sext.w	a5,a5
ffffffe000203b5c:	40f707bb          	subw	a5,a4,a5
ffffffe000203b60:	0007871b          	sext.w	a4,a5
ffffffe000203b64:	fdc42783          	lw	a5,-36(s0)
ffffffe000203b68:	f8f42a23          	sw	a5,-108(s0)
ffffffe000203b6c:	f8c42783          	lw	a5,-116(s0)
ffffffe000203b70:	f8f42823          	sw	a5,-112(s0)
ffffffe000203b74:	f9442783          	lw	a5,-108(s0)
ffffffe000203b78:	00078593          	mv	a1,a5
ffffffe000203b7c:	f9042783          	lw	a5,-112(s0)
ffffffe000203b80:	00078613          	mv	a2,a5
ffffffe000203b84:	0006069b          	sext.w	a3,a2
ffffffe000203b88:	0005879b          	sext.w	a5,a1
ffffffe000203b8c:	00f6d463          	bge	a3,a5,ffffffe000203b94 <vprintfmt+0x428>
ffffffe000203b90:	00058613          	mv	a2,a1
ffffffe000203b94:	0006079b          	sext.w	a5,a2
ffffffe000203b98:	40f707bb          	subw	a5,a4,a5
ffffffe000203b9c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203ba0:	0280006f          	j	ffffffe000203bc8 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000203ba4:	f5843783          	ld	a5,-168(s0)
ffffffe000203ba8:	02000513          	li	a0,32
ffffffe000203bac:	000780e7          	jalr	a5
                    ++written;
ffffffe000203bb0:	fec42783          	lw	a5,-20(s0)
ffffffe000203bb4:	0017879b          	addiw	a5,a5,1
ffffffe000203bb8:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000203bbc:	fd842783          	lw	a5,-40(s0)
ffffffe000203bc0:	fff7879b          	addiw	a5,a5,-1
ffffffe000203bc4:	fcf42c23          	sw	a5,-40(s0)
ffffffe000203bc8:	fd842783          	lw	a5,-40(s0)
ffffffe000203bcc:	0007879b          	sext.w	a5,a5
ffffffe000203bd0:	fcf04ae3          	bgtz	a5,ffffffe000203ba4 <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000203bd4:	fa644783          	lbu	a5,-90(s0)
ffffffe000203bd8:	0ff7f793          	zext.b	a5,a5
ffffffe000203bdc:	04078463          	beqz	a5,ffffffe000203c24 <vprintfmt+0x4b8>
                    putch('0');
ffffffe000203be0:	f5843783          	ld	a5,-168(s0)
ffffffe000203be4:	03000513          	li	a0,48
ffffffe000203be8:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000203bec:	f5043783          	ld	a5,-176(s0)
ffffffe000203bf0:	0007c783          	lbu	a5,0(a5)
ffffffe000203bf4:	00078713          	mv	a4,a5
ffffffe000203bf8:	05800793          	li	a5,88
ffffffe000203bfc:	00f71663          	bne	a4,a5,ffffffe000203c08 <vprintfmt+0x49c>
ffffffe000203c00:	05800793          	li	a5,88
ffffffe000203c04:	0080006f          	j	ffffffe000203c0c <vprintfmt+0x4a0>
ffffffe000203c08:	07800793          	li	a5,120
ffffffe000203c0c:	f5843703          	ld	a4,-168(s0)
ffffffe000203c10:	00078513          	mv	a0,a5
ffffffe000203c14:	000700e7          	jalr	a4
                    written += 2;
ffffffe000203c18:	fec42783          	lw	a5,-20(s0)
ffffffe000203c1c:	0027879b          	addiw	a5,a5,2
ffffffe000203c20:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000203c24:	fdc42783          	lw	a5,-36(s0)
ffffffe000203c28:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203c2c:	0280006f          	j	ffffffe000203c54 <vprintfmt+0x4e8>
                    putch('0');
ffffffe000203c30:	f5843783          	ld	a5,-168(s0)
ffffffe000203c34:	03000513          	li	a0,48
ffffffe000203c38:	000780e7          	jalr	a5
                    ++written;
ffffffe000203c3c:	fec42783          	lw	a5,-20(s0)
ffffffe000203c40:	0017879b          	addiw	a5,a5,1
ffffffe000203c44:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000203c48:	fd442783          	lw	a5,-44(s0)
ffffffe000203c4c:	0017879b          	addiw	a5,a5,1
ffffffe000203c50:	fcf42a23          	sw	a5,-44(s0)
ffffffe000203c54:	f8c42703          	lw	a4,-116(s0)
ffffffe000203c58:	fd442783          	lw	a5,-44(s0)
ffffffe000203c5c:	0007879b          	sext.w	a5,a5
ffffffe000203c60:	fce7c8e3          	blt	a5,a4,ffffffe000203c30 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000203c64:	fdc42783          	lw	a5,-36(s0)
ffffffe000203c68:	fff7879b          	addiw	a5,a5,-1
ffffffe000203c6c:	fcf42823          	sw	a5,-48(s0)
ffffffe000203c70:	03c0006f          	j	ffffffe000203cac <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000203c74:	fd042783          	lw	a5,-48(s0)
ffffffe000203c78:	ff078793          	addi	a5,a5,-16
ffffffe000203c7c:	008787b3          	add	a5,a5,s0
ffffffe000203c80:	f807c783          	lbu	a5,-128(a5)
ffffffe000203c84:	0007871b          	sext.w	a4,a5
ffffffe000203c88:	f5843783          	ld	a5,-168(s0)
ffffffe000203c8c:	00070513          	mv	a0,a4
ffffffe000203c90:	000780e7          	jalr	a5
                    ++written;
ffffffe000203c94:	fec42783          	lw	a5,-20(s0)
ffffffe000203c98:	0017879b          	addiw	a5,a5,1
ffffffe000203c9c:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000203ca0:	fd042783          	lw	a5,-48(s0)
ffffffe000203ca4:	fff7879b          	addiw	a5,a5,-1
ffffffe000203ca8:	fcf42823          	sw	a5,-48(s0)
ffffffe000203cac:	fd042783          	lw	a5,-48(s0)
ffffffe000203cb0:	0007879b          	sext.w	a5,a5
ffffffe000203cb4:	fc07d0e3          	bgez	a5,ffffffe000203c74 <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000203cb8:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000203cbc:	2700006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203cc0:	f5043783          	ld	a5,-176(s0)
ffffffe000203cc4:	0007c783          	lbu	a5,0(a5)
ffffffe000203cc8:	00078713          	mv	a4,a5
ffffffe000203ccc:	06400793          	li	a5,100
ffffffe000203cd0:	02f70663          	beq	a4,a5,ffffffe000203cfc <vprintfmt+0x590>
ffffffe000203cd4:	f5043783          	ld	a5,-176(s0)
ffffffe000203cd8:	0007c783          	lbu	a5,0(a5)
ffffffe000203cdc:	00078713          	mv	a4,a5
ffffffe000203ce0:	06900793          	li	a5,105
ffffffe000203ce4:	00f70c63          	beq	a4,a5,ffffffe000203cfc <vprintfmt+0x590>
ffffffe000203ce8:	f5043783          	ld	a5,-176(s0)
ffffffe000203cec:	0007c783          	lbu	a5,0(a5)
ffffffe000203cf0:	00078713          	mv	a4,a5
ffffffe000203cf4:	07500793          	li	a5,117
ffffffe000203cf8:	08f71063          	bne	a4,a5,ffffffe000203d78 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000203cfc:	f8144783          	lbu	a5,-127(s0)
ffffffe000203d00:	00078c63          	beqz	a5,ffffffe000203d18 <vprintfmt+0x5ac>
ffffffe000203d04:	f4843783          	ld	a5,-184(s0)
ffffffe000203d08:	00878713          	addi	a4,a5,8
ffffffe000203d0c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203d10:	0007b783          	ld	a5,0(a5)
ffffffe000203d14:	0140006f          	j	ffffffe000203d28 <vprintfmt+0x5bc>
ffffffe000203d18:	f4843783          	ld	a5,-184(s0)
ffffffe000203d1c:	00878713          	addi	a4,a5,8
ffffffe000203d20:	f4e43423          	sd	a4,-184(s0)
ffffffe000203d24:	0007a783          	lw	a5,0(a5)
ffffffe000203d28:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000203d2c:	fa843583          	ld	a1,-88(s0)
ffffffe000203d30:	f5043783          	ld	a5,-176(s0)
ffffffe000203d34:	0007c783          	lbu	a5,0(a5)
ffffffe000203d38:	0007871b          	sext.w	a4,a5
ffffffe000203d3c:	07500793          	li	a5,117
ffffffe000203d40:	40f707b3          	sub	a5,a4,a5
ffffffe000203d44:	00f037b3          	snez	a5,a5
ffffffe000203d48:	0ff7f793          	zext.b	a5,a5
ffffffe000203d4c:	f8040713          	addi	a4,s0,-128
ffffffe000203d50:	00070693          	mv	a3,a4
ffffffe000203d54:	00078613          	mv	a2,a5
ffffffe000203d58:	f5843503          	ld	a0,-168(s0)
ffffffe000203d5c:	f08ff0ef          	jal	ffffffe000203464 <print_dec_int>
ffffffe000203d60:	00050793          	mv	a5,a0
ffffffe000203d64:	fec42703          	lw	a4,-20(s0)
ffffffe000203d68:	00f707bb          	addw	a5,a4,a5
ffffffe000203d6c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203d70:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000203d74:	1b80006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000203d78:	f5043783          	ld	a5,-176(s0)
ffffffe000203d7c:	0007c783          	lbu	a5,0(a5)
ffffffe000203d80:	00078713          	mv	a4,a5
ffffffe000203d84:	06e00793          	li	a5,110
ffffffe000203d88:	04f71c63          	bne	a4,a5,ffffffe000203de0 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000203d8c:	f8144783          	lbu	a5,-127(s0)
ffffffe000203d90:	02078463          	beqz	a5,ffffffe000203db8 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe000203d94:	f4843783          	ld	a5,-184(s0)
ffffffe000203d98:	00878713          	addi	a4,a5,8
ffffffe000203d9c:	f4e43423          	sd	a4,-184(s0)
ffffffe000203da0:	0007b783          	ld	a5,0(a5)
ffffffe000203da4:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000203da8:	fec42703          	lw	a4,-20(s0)
ffffffe000203dac:	fb043783          	ld	a5,-80(s0)
ffffffe000203db0:	00e7b023          	sd	a4,0(a5)
ffffffe000203db4:	0240006f          	j	ffffffe000203dd8 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000203db8:	f4843783          	ld	a5,-184(s0)
ffffffe000203dbc:	00878713          	addi	a4,a5,8
ffffffe000203dc0:	f4e43423          	sd	a4,-184(s0)
ffffffe000203dc4:	0007b783          	ld	a5,0(a5)
ffffffe000203dc8:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000203dcc:	fb843783          	ld	a5,-72(s0)
ffffffe000203dd0:	fec42703          	lw	a4,-20(s0)
ffffffe000203dd4:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000203dd8:	f8040023          	sb	zero,-128(s0)
ffffffe000203ddc:	1500006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000203de0:	f5043783          	ld	a5,-176(s0)
ffffffe000203de4:	0007c783          	lbu	a5,0(a5)
ffffffe000203de8:	00078713          	mv	a4,a5
ffffffe000203dec:	07300793          	li	a5,115
ffffffe000203df0:	02f71e63          	bne	a4,a5,ffffffe000203e2c <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe000203df4:	f4843783          	ld	a5,-184(s0)
ffffffe000203df8:	00878713          	addi	a4,a5,8
ffffffe000203dfc:	f4e43423          	sd	a4,-184(s0)
ffffffe000203e00:	0007b783          	ld	a5,0(a5)
ffffffe000203e04:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000203e08:	fc043583          	ld	a1,-64(s0)
ffffffe000203e0c:	f5843503          	ld	a0,-168(s0)
ffffffe000203e10:	dccff0ef          	jal	ffffffe0002033dc <puts_wo_nl>
ffffffe000203e14:	00050793          	mv	a5,a0
ffffffe000203e18:	fec42703          	lw	a4,-20(s0)
ffffffe000203e1c:	00f707bb          	addw	a5,a4,a5
ffffffe000203e20:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203e24:	f8040023          	sb	zero,-128(s0)
ffffffe000203e28:	1040006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe000203e2c:	f5043783          	ld	a5,-176(s0)
ffffffe000203e30:	0007c783          	lbu	a5,0(a5)
ffffffe000203e34:	00078713          	mv	a4,a5
ffffffe000203e38:	06300793          	li	a5,99
ffffffe000203e3c:	02f71e63          	bne	a4,a5,ffffffe000203e78 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe000203e40:	f4843783          	ld	a5,-184(s0)
ffffffe000203e44:	00878713          	addi	a4,a5,8
ffffffe000203e48:	f4e43423          	sd	a4,-184(s0)
ffffffe000203e4c:	0007a783          	lw	a5,0(a5)
ffffffe000203e50:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000203e54:	fcc42703          	lw	a4,-52(s0)
ffffffe000203e58:	f5843783          	ld	a5,-168(s0)
ffffffe000203e5c:	00070513          	mv	a0,a4
ffffffe000203e60:	000780e7          	jalr	a5
                ++written;
ffffffe000203e64:	fec42783          	lw	a5,-20(s0)
ffffffe000203e68:	0017879b          	addiw	a5,a5,1
ffffffe000203e6c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203e70:	f8040023          	sb	zero,-128(s0)
ffffffe000203e74:	0b80006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000203e78:	f5043783          	ld	a5,-176(s0)
ffffffe000203e7c:	0007c783          	lbu	a5,0(a5)
ffffffe000203e80:	00078713          	mv	a4,a5
ffffffe000203e84:	02500793          	li	a5,37
ffffffe000203e88:	02f71263          	bne	a4,a5,ffffffe000203eac <vprintfmt+0x740>
                putch('%');
ffffffe000203e8c:	f5843783          	ld	a5,-168(s0)
ffffffe000203e90:	02500513          	li	a0,37
ffffffe000203e94:	000780e7          	jalr	a5
                ++written;
ffffffe000203e98:	fec42783          	lw	a5,-20(s0)
ffffffe000203e9c:	0017879b          	addiw	a5,a5,1
ffffffe000203ea0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203ea4:	f8040023          	sb	zero,-128(s0)
ffffffe000203ea8:	0840006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000203eac:	f5043783          	ld	a5,-176(s0)
ffffffe000203eb0:	0007c783          	lbu	a5,0(a5)
ffffffe000203eb4:	0007871b          	sext.w	a4,a5
ffffffe000203eb8:	f5843783          	ld	a5,-168(s0)
ffffffe000203ebc:	00070513          	mv	a0,a4
ffffffe000203ec0:	000780e7          	jalr	a5
                ++written;
ffffffe000203ec4:	fec42783          	lw	a5,-20(s0)
ffffffe000203ec8:	0017879b          	addiw	a5,a5,1
ffffffe000203ecc:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000203ed0:	f8040023          	sb	zero,-128(s0)
ffffffe000203ed4:	0580006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000203ed8:	f5043783          	ld	a5,-176(s0)
ffffffe000203edc:	0007c783          	lbu	a5,0(a5)
ffffffe000203ee0:	00078713          	mv	a4,a5
ffffffe000203ee4:	02500793          	li	a5,37
ffffffe000203ee8:	02f71063          	bne	a4,a5,ffffffe000203f08 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000203eec:	f8043023          	sd	zero,-128(s0)
ffffffe000203ef0:	f8043423          	sd	zero,-120(s0)
ffffffe000203ef4:	00100793          	li	a5,1
ffffffe000203ef8:	f8f40023          	sb	a5,-128(s0)
ffffffe000203efc:	fff00793          	li	a5,-1
ffffffe000203f00:	f8f42623          	sw	a5,-116(s0)
ffffffe000203f04:	0280006f          	j	ffffffe000203f2c <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000203f08:	f5043783          	ld	a5,-176(s0)
ffffffe000203f0c:	0007c783          	lbu	a5,0(a5)
ffffffe000203f10:	0007871b          	sext.w	a4,a5
ffffffe000203f14:	f5843783          	ld	a5,-168(s0)
ffffffe000203f18:	00070513          	mv	a0,a4
ffffffe000203f1c:	000780e7          	jalr	a5
            ++written;
ffffffe000203f20:	fec42783          	lw	a5,-20(s0)
ffffffe000203f24:	0017879b          	addiw	a5,a5,1
ffffffe000203f28:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000203f2c:	f5043783          	ld	a5,-176(s0)
ffffffe000203f30:	00178793          	addi	a5,a5,1
ffffffe000203f34:	f4f43823          	sd	a5,-176(s0)
ffffffe000203f38:	f5043783          	ld	a5,-176(s0)
ffffffe000203f3c:	0007c783          	lbu	a5,0(a5)
ffffffe000203f40:	84079ce3          	bnez	a5,ffffffe000203798 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe000203f44:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203f48:	00078513          	mv	a0,a5
ffffffe000203f4c:	0b813083          	ld	ra,184(sp)
ffffffe000203f50:	0b013403          	ld	s0,176(sp)
ffffffe000203f54:	0c010113          	addi	sp,sp,192
ffffffe000203f58:	00008067          	ret

ffffffe000203f5c <printk>:

int printk(const char* s, ...) {
ffffffe000203f5c:	f9010113          	addi	sp,sp,-112
ffffffe000203f60:	02113423          	sd	ra,40(sp)
ffffffe000203f64:	02813023          	sd	s0,32(sp)
ffffffe000203f68:	03010413          	addi	s0,sp,48
ffffffe000203f6c:	fca43c23          	sd	a0,-40(s0)
ffffffe000203f70:	00b43423          	sd	a1,8(s0)
ffffffe000203f74:	00c43823          	sd	a2,16(s0)
ffffffe000203f78:	00d43c23          	sd	a3,24(s0)
ffffffe000203f7c:	02e43023          	sd	a4,32(s0)
ffffffe000203f80:	02f43423          	sd	a5,40(s0)
ffffffe000203f84:	03043823          	sd	a6,48(s0)
ffffffe000203f88:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000203f8c:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000203f90:	04040793          	addi	a5,s0,64
ffffffe000203f94:	fcf43823          	sd	a5,-48(s0)
ffffffe000203f98:	fd043783          	ld	a5,-48(s0)
ffffffe000203f9c:	fc878793          	addi	a5,a5,-56
ffffffe000203fa0:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000203fa4:	fe043783          	ld	a5,-32(s0)
ffffffe000203fa8:	00078613          	mv	a2,a5
ffffffe000203fac:	fd843583          	ld	a1,-40(s0)
ffffffe000203fb0:	fffff517          	auipc	a0,0xfffff
ffffffe000203fb4:	11850513          	addi	a0,a0,280 # ffffffe0002030c8 <putc>
ffffffe000203fb8:	fb4ff0ef          	jal	ffffffe00020376c <vprintfmt>
ffffffe000203fbc:	00050793          	mv	a5,a0
ffffffe000203fc0:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000203fc4:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203fc8:	00078513          	mv	a0,a5
ffffffe000203fcc:	02813083          	ld	ra,40(sp)
ffffffe000203fd0:	02013403          	ld	s0,32(sp)
ffffffe000203fd4:	07010113          	addi	sp,sp,112
ffffffe000203fd8:	00008067          	ret

ffffffe000203fdc <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000203fdc:	fe010113          	addi	sp,sp,-32
ffffffe000203fe0:	00813c23          	sd	s0,24(sp)
ffffffe000203fe4:	02010413          	addi	s0,sp,32
ffffffe000203fe8:	00050793          	mv	a5,a0
ffffffe000203fec:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000203ff0:	fec42783          	lw	a5,-20(s0)
ffffffe000203ff4:	fff7879b          	addiw	a5,a5,-1
ffffffe000203ff8:	0007879b          	sext.w	a5,a5
ffffffe000203ffc:	02079713          	slli	a4,a5,0x20
ffffffe000204000:	02075713          	srli	a4,a4,0x20
ffffffe000204004:	0000a797          	auipc	a5,0xa
ffffffe000204008:	01478793          	addi	a5,a5,20 # ffffffe00020e018 <seed>
ffffffe00020400c:	00e7b023          	sd	a4,0(a5)
}
ffffffe000204010:	00000013          	nop
ffffffe000204014:	01813403          	ld	s0,24(sp)
ffffffe000204018:	02010113          	addi	sp,sp,32
ffffffe00020401c:	00008067          	ret

ffffffe000204020 <rand>:

int rand(void) {
ffffffe000204020:	ff010113          	addi	sp,sp,-16
ffffffe000204024:	00813423          	sd	s0,8(sp)
ffffffe000204028:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe00020402c:	0000a797          	auipc	a5,0xa
ffffffe000204030:	fec78793          	addi	a5,a5,-20 # ffffffe00020e018 <seed>
ffffffe000204034:	0007b703          	ld	a4,0(a5)
ffffffe000204038:	00003797          	auipc	a5,0x3
ffffffe00020403c:	38078793          	addi	a5,a5,896 # ffffffe0002073b8 <lowerxdigits.0+0x18>
ffffffe000204040:	0007b783          	ld	a5,0(a5)
ffffffe000204044:	02f707b3          	mul	a5,a4,a5
ffffffe000204048:	00178713          	addi	a4,a5,1
ffffffe00020404c:	0000a797          	auipc	a5,0xa
ffffffe000204050:	fcc78793          	addi	a5,a5,-52 # ffffffe00020e018 <seed>
ffffffe000204054:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000204058:	0000a797          	auipc	a5,0xa
ffffffe00020405c:	fc078793          	addi	a5,a5,-64 # ffffffe00020e018 <seed>
ffffffe000204060:	0007b783          	ld	a5,0(a5)
ffffffe000204064:	0217d793          	srli	a5,a5,0x21
ffffffe000204068:	0007879b          	sext.w	a5,a5
}
ffffffe00020406c:	00078513          	mv	a0,a5
ffffffe000204070:	00813403          	ld	s0,8(sp)
ffffffe000204074:	01010113          	addi	sp,sp,16
ffffffe000204078:	00008067          	ret

ffffffe00020407c <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe00020407c:	fc010113          	addi	sp,sp,-64
ffffffe000204080:	02813c23          	sd	s0,56(sp)
ffffffe000204084:	04010413          	addi	s0,sp,64
ffffffe000204088:	fca43c23          	sd	a0,-40(s0)
ffffffe00020408c:	00058793          	mv	a5,a1
ffffffe000204090:	fcc43423          	sd	a2,-56(s0)
ffffffe000204094:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000204098:	fd843783          	ld	a5,-40(s0)
ffffffe00020409c:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe0002040a0:	fe043423          	sd	zero,-24(s0)
ffffffe0002040a4:	0280006f          	j	ffffffe0002040cc <memset+0x50>
        s[i] = c;
ffffffe0002040a8:	fe043703          	ld	a4,-32(s0)
ffffffe0002040ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002040b0:	00f707b3          	add	a5,a4,a5
ffffffe0002040b4:	fd442703          	lw	a4,-44(s0)
ffffffe0002040b8:	0ff77713          	zext.b	a4,a4
ffffffe0002040bc:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe0002040c0:	fe843783          	ld	a5,-24(s0)
ffffffe0002040c4:	00178793          	addi	a5,a5,1
ffffffe0002040c8:	fef43423          	sd	a5,-24(s0)
ffffffe0002040cc:	fe843703          	ld	a4,-24(s0)
ffffffe0002040d0:	fc843783          	ld	a5,-56(s0)
ffffffe0002040d4:	fcf76ae3          	bltu	a4,a5,ffffffe0002040a8 <memset+0x2c>
    }
    return dest;
ffffffe0002040d8:	fd843783          	ld	a5,-40(s0)
}
ffffffe0002040dc:	00078513          	mv	a0,a5
ffffffe0002040e0:	03813403          	ld	s0,56(sp)
ffffffe0002040e4:	04010113          	addi	sp,sp,64
ffffffe0002040e8:	00008067          	ret

ffffffe0002040ec <memcpy>:

void *memcpy(void *dest, const void *src, uint64_t n) {
ffffffe0002040ec:	fb010113          	addi	sp,sp,-80
ffffffe0002040f0:	04813423          	sd	s0,72(sp)
ffffffe0002040f4:	05010413          	addi	s0,sp,80
ffffffe0002040f8:	fca43423          	sd	a0,-56(s0)
ffffffe0002040fc:	fcb43023          	sd	a1,-64(s0)
ffffffe000204100:	fac43c23          	sd	a2,-72(s0)
    char *d = (char *)dest;
ffffffe000204104:	fc843783          	ld	a5,-56(s0)
ffffffe000204108:	fef43023          	sd	a5,-32(s0)
    const char *s = (const char *)src;
ffffffe00020410c:	fc043783          	ld	a5,-64(s0)
ffffffe000204110:	fcf43c23          	sd	a5,-40(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000204114:	fe043423          	sd	zero,-24(s0)
ffffffe000204118:	0300006f          	j	ffffffe000204148 <memcpy+0x5c>
        d[i] = s[i];
ffffffe00020411c:	fd843703          	ld	a4,-40(s0)
ffffffe000204120:	fe843783          	ld	a5,-24(s0)
ffffffe000204124:	00f70733          	add	a4,a4,a5
ffffffe000204128:	fe043683          	ld	a3,-32(s0)
ffffffe00020412c:	fe843783          	ld	a5,-24(s0)
ffffffe000204130:	00f687b3          	add	a5,a3,a5
ffffffe000204134:	00074703          	lbu	a4,0(a4)
ffffffe000204138:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe00020413c:	fe843783          	ld	a5,-24(s0)
ffffffe000204140:	00178793          	addi	a5,a5,1
ffffffe000204144:	fef43423          	sd	a5,-24(s0)
ffffffe000204148:	fe843703          	ld	a4,-24(s0)
ffffffe00020414c:	fb843783          	ld	a5,-72(s0)
ffffffe000204150:	fcf766e3          	bltu	a4,a5,ffffffe00020411c <memcpy+0x30>
    }
    return dest;
ffffffe000204154:	fc843783          	ld	a5,-56(s0)
}
ffffffe000204158:	00078513          	mv	a0,a5
ffffffe00020415c:	04813403          	ld	s0,72(sp)
ffffffe000204160:	05010113          	addi	sp,sp,80
ffffffe000204164:	00008067          	ret

ffffffe000204168 <memcmp>:

int memcmp(const void *s1, const void *s2, uint64_t n) {
ffffffe000204168:	fb010113          	addi	sp,sp,-80
ffffffe00020416c:	04813423          	sd	s0,72(sp)
ffffffe000204170:	05010413          	addi	s0,sp,80
ffffffe000204174:	fca43423          	sd	a0,-56(s0)
ffffffe000204178:	fcb43023          	sd	a1,-64(s0)
ffffffe00020417c:	fac43c23          	sd	a2,-72(s0)
    const char *p1 = (const char *)s1;
ffffffe000204180:	fc843783          	ld	a5,-56(s0)
ffffffe000204184:	fef43023          	sd	a5,-32(s0)
    const char *p2 = (const char *)s2;
ffffffe000204188:	fc043783          	ld	a5,-64(s0)
ffffffe00020418c:	fcf43c23          	sd	a5,-40(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000204190:	fe043423          	sd	zero,-24(s0)
ffffffe000204194:	06c0006f          	j	ffffffe000204200 <memcmp+0x98>
        if (p1[i] != p2[i]) {
ffffffe000204198:	fe043703          	ld	a4,-32(s0)
ffffffe00020419c:	fe843783          	ld	a5,-24(s0)
ffffffe0002041a0:	00f707b3          	add	a5,a4,a5
ffffffe0002041a4:	0007c683          	lbu	a3,0(a5)
ffffffe0002041a8:	fd843703          	ld	a4,-40(s0)
ffffffe0002041ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002041b0:	00f707b3          	add	a5,a4,a5
ffffffe0002041b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002041b8:	00068713          	mv	a4,a3
ffffffe0002041bc:	02f70c63          	beq	a4,a5,ffffffe0002041f4 <memcmp+0x8c>
            return p1[i] - p2[i];
ffffffe0002041c0:	fe043703          	ld	a4,-32(s0)
ffffffe0002041c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002041c8:	00f707b3          	add	a5,a4,a5
ffffffe0002041cc:	0007c783          	lbu	a5,0(a5)
ffffffe0002041d0:	0007871b          	sext.w	a4,a5
ffffffe0002041d4:	fd843683          	ld	a3,-40(s0)
ffffffe0002041d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002041dc:	00f687b3          	add	a5,a3,a5
ffffffe0002041e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002041e4:	0007879b          	sext.w	a5,a5
ffffffe0002041e8:	40f707bb          	subw	a5,a4,a5
ffffffe0002041ec:	0007879b          	sext.w	a5,a5
ffffffe0002041f0:	0200006f          	j	ffffffe000204210 <memcmp+0xa8>
    for (uint64_t i = 0; i < n; ++i) {
ffffffe0002041f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002041f8:	00178793          	addi	a5,a5,1
ffffffe0002041fc:	fef43423          	sd	a5,-24(s0)
ffffffe000204200:	fe843703          	ld	a4,-24(s0)
ffffffe000204204:	fb843783          	ld	a5,-72(s0)
ffffffe000204208:	f8f768e3          	bltu	a4,a5,ffffffe000204198 <memcmp+0x30>
        }
    }
    return 0;
ffffffe00020420c:	00000793          	li	a5,0
}
ffffffe000204210:	00078513          	mv	a0,a5
ffffffe000204214:	04813403          	ld	s0,72(sp)
ffffffe000204218:	05010113          	addi	sp,sp,80
ffffffe00020421c:	00008067          	ret

ffffffe000204220 <strlen>:

int64_t strlen(const char *str) {
ffffffe000204220:	fd010113          	addi	sp,sp,-48
ffffffe000204224:	02813423          	sd	s0,40(sp)
ffffffe000204228:	03010413          	addi	s0,sp,48
ffffffe00020422c:	fca43c23          	sd	a0,-40(s0)
    int64_t len = 0;
ffffffe000204230:	fe043423          	sd	zero,-24(s0)
    while (*str++)
ffffffe000204234:	0100006f          	j	ffffffe000204244 <strlen+0x24>
        len++;
ffffffe000204238:	fe843783          	ld	a5,-24(s0)
ffffffe00020423c:	00178793          	addi	a5,a5,1
ffffffe000204240:	fef43423          	sd	a5,-24(s0)
    while (*str++)
ffffffe000204244:	fd843783          	ld	a5,-40(s0)
ffffffe000204248:	00178713          	addi	a4,a5,1
ffffffe00020424c:	fce43c23          	sd	a4,-40(s0)
ffffffe000204250:	0007c783          	lbu	a5,0(a5)
ffffffe000204254:	fe0792e3          	bnez	a5,ffffffe000204238 <strlen+0x18>
    return len;
ffffffe000204258:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020425c:	00078513          	mv	a0,a5
ffffffe000204260:	02813403          	ld	s0,40(sp)
ffffffe000204264:	03010113          	addi	sp,sp,48
ffffffe000204268:	00008067          	ret

ffffffe00020426c <strcpy>:

char *strcpy(char *dest, const char *src) {
ffffffe00020426c:	fd010113          	addi	sp,sp,-48
ffffffe000204270:	02813423          	sd	s0,40(sp)
ffffffe000204274:	03010413          	addi	s0,sp,48
ffffffe000204278:	fca43c23          	sd	a0,-40(s0)
ffffffe00020427c:	fcb43823          	sd	a1,-48(s0)
    char *p = dest;
ffffffe000204280:	fd843783          	ld	a5,-40(s0)
ffffffe000204284:	fef43423          	sd	a5,-24(s0)
    while ((*p++ = *src++) != '\0')
ffffffe000204288:	00000013          	nop
ffffffe00020428c:	fd043703          	ld	a4,-48(s0)
ffffffe000204290:	00170793          	addi	a5,a4,1
ffffffe000204294:	fcf43823          	sd	a5,-48(s0)
ffffffe000204298:	fe843783          	ld	a5,-24(s0)
ffffffe00020429c:	00178693          	addi	a3,a5,1
ffffffe0002042a0:	fed43423          	sd	a3,-24(s0)
ffffffe0002042a4:	00074703          	lbu	a4,0(a4)
ffffffe0002042a8:	00e78023          	sb	a4,0(a5)
ffffffe0002042ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002042b0:	fc079ee3          	bnez	a5,ffffffe00020428c <strcpy+0x20>
        ;
    return dest;
ffffffe0002042b4:	fd843783          	ld	a5,-40(s0)
}
ffffffe0002042b8:	00078513          	mv	a0,a5
ffffffe0002042bc:	02813403          	ld	s0,40(sp)
ffffffe0002042c0:	03010113          	addi	sp,sp,48
ffffffe0002042c4:	00008067          	ret

ffffffe0002042c8 <cluster_to_sector>:
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
ffffffe0002042c8:	fe010113          	addi	sp,sp,-32
ffffffe0002042cc:	00813c23          	sd	s0,24(sp)
ffffffe0002042d0:	02010413          	addi	s0,sp,32
ffffffe0002042d4:	fea43423          	sd	a0,-24(s0)
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
ffffffe0002042d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002042dc:	ffe78713          	addi	a4,a5,-2
ffffffe0002042e0:	0000d797          	auipc	a5,0xd
ffffffe0002042e4:	f2078793          	addi	a5,a5,-224 # ffffffe000211200 <fat32_volume>
ffffffe0002042e8:	0107b783          	ld	a5,16(a5)
ffffffe0002042ec:	02f70733          	mul	a4,a4,a5
ffffffe0002042f0:	0000d797          	auipc	a5,0xd
ffffffe0002042f4:	f1078793          	addi	a5,a5,-240 # ffffffe000211200 <fat32_volume>
ffffffe0002042f8:	0007b783          	ld	a5,0(a5)
ffffffe0002042fc:	00f707b3          	add	a5,a4,a5
}
ffffffe000204300:	00078513          	mv	a0,a5
ffffffe000204304:	01813403          	ld	s0,24(sp)
ffffffe000204308:	02010113          	addi	sp,sp,32
ffffffe00020430c:	00008067          	ret

ffffffe000204310 <next_cluster>:

uint32_t next_cluster(uint64_t cluster) {
ffffffe000204310:	fc010113          	addi	sp,sp,-64
ffffffe000204314:	02113c23          	sd	ra,56(sp)
ffffffe000204318:	02813823          	sd	s0,48(sp)
ffffffe00020431c:	04010413          	addi	s0,sp,64
ffffffe000204320:	fca43423          	sd	a0,-56(s0)
    // 每个 FAT 条目是 4 字节
    uint64_t fat_offset = cluster * 4;
ffffffe000204324:	fc843783          	ld	a5,-56(s0)
ffffffe000204328:	00279793          	slli	a5,a5,0x2
ffffffe00020432c:	fef43423          	sd	a5,-24(s0)
    // 计算 FAT 条目所在的扇区
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204330:	0000d797          	auipc	a5,0xd
ffffffe000204334:	ed078793          	addi	a5,a5,-304 # ffffffe000211200 <fat32_volume>
ffffffe000204338:	0087b703          	ld	a4,8(a5)
ffffffe00020433c:	fe843783          	ld	a5,-24(s0)
ffffffe000204340:	0097d793          	srli	a5,a5,0x9
ffffffe000204344:	00f707b3          	add	a5,a4,a5
ffffffe000204348:	fef43023          	sd	a5,-32(s0)
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
ffffffe00020434c:	0000d597          	auipc	a1,0xd
ffffffe000204350:	0d458593          	addi	a1,a1,212 # ffffffe000211420 <fat32_table_buf>
ffffffe000204354:	fe043503          	ld	a0,-32(s0)
ffffffe000204358:	4d9010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>
    // 计算在扇区内的字节偏移
    uint64_t offset_in_sector = fat_offset % VIRTIO_BLK_SECTOR_SIZE;
ffffffe00020435c:	fe843783          	ld	a5,-24(s0)
ffffffe000204360:	1ff7f793          	andi	a5,a5,511
ffffffe000204364:	fcf43c23          	sd	a5,-40(s0)
    // 返回下一个簇号（低 28 位有效）
    return (*(uint32_t*)(fat32_table_buf + offset_in_sector)) & 0x0FFFFFFF;
ffffffe000204368:	fd843703          	ld	a4,-40(s0)
ffffffe00020436c:	0000d797          	auipc	a5,0xd
ffffffe000204370:	0b478793          	addi	a5,a5,180 # ffffffe000211420 <fat32_table_buf>
ffffffe000204374:	00f707b3          	add	a5,a4,a5
ffffffe000204378:	0007a783          	lw	a5,0(a5)
ffffffe00020437c:	00078713          	mv	a4,a5
ffffffe000204380:	100007b7          	lui	a5,0x10000
ffffffe000204384:	fff78793          	addi	a5,a5,-1 # fffffff <PHY_SIZE+0x7ffffff>
ffffffe000204388:	00f777b3          	and	a5,a4,a5
ffffffe00020438c:	0007879b          	sext.w	a5,a5
}
ffffffe000204390:	00078513          	mv	a0,a5
ffffffe000204394:	03813083          	ld	ra,56(sp)
ffffffe000204398:	03013403          	ld	s0,48(sp)
ffffffe00020439c:	04010113          	addi	sp,sp,64
ffffffe0002043a0:	00008067          	ret

ffffffe0002043a4 <fat32_init>:

void fat32_init(uint64_t lba, uint64_t size) {
ffffffe0002043a4:	fe010113          	addi	sp,sp,-32
ffffffe0002043a8:	00113c23          	sd	ra,24(sp)
ffffffe0002043ac:	00813823          	sd	s0,16(sp)
ffffffe0002043b0:	02010413          	addi	s0,sp,32
ffffffe0002043b4:	fea43423          	sd	a0,-24(s0)
ffffffe0002043b8:	feb43023          	sd	a1,-32(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe0002043bc:	0000d597          	auipc	a1,0xd
ffffffe0002043c0:	c4458593          	addi	a1,a1,-956 # ffffffe000211000 <fat32_header>
ffffffe0002043c4:	fe843503          	ld	a0,-24(s0)
ffffffe0002043c8:	469010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>

    // FAT32 分区结构：BPB -> 保留扇区 -> FAT1 -> FAT2 -> 数据区
    // lba 是分区的起始扇区（BPB所在位置）

    // 每个簇的扇区数
    fat32_volume.sec_per_cluster = fat32_header.sec_per_clus;
ffffffe0002043cc:	0000d797          	auipc	a5,0xd
ffffffe0002043d0:	c3478793          	addi	a5,a5,-972 # ffffffe000211000 <fat32_header>
ffffffe0002043d4:	00d7c783          	lbu	a5,13(a5)
ffffffe0002043d8:	00078713          	mv	a4,a5
ffffffe0002043dc:	0000d797          	auipc	a5,0xd
ffffffe0002043e0:	e2478793          	addi	a5,a5,-476 # ffffffe000211200 <fat32_volume>
ffffffe0002043e4:	00e7b823          	sd	a4,16(a5)

    // 每个 FAT 表占用的扇区数
    fat32_volume.fat_sz = fat32_header.fat_sz32;
ffffffe0002043e8:	0000d797          	auipc	a5,0xd
ffffffe0002043ec:	c1878793          	addi	a5,a5,-1000 # ffffffe000211000 <fat32_header>
ffffffe0002043f0:	0247a783          	lw	a5,36(a5)
ffffffe0002043f4:	02079713          	slli	a4,a5,0x20
ffffffe0002043f8:	02075713          	srli	a4,a4,0x20
ffffffe0002043fc:	0000d797          	auipc	a5,0xd
ffffffe000204400:	e0478793          	addi	a5,a5,-508 # ffffffe000211200 <fat32_volume>
ffffffe000204404:	00e7bc23          	sd	a4,24(a5)

    // 第一个 FAT 表所在的扇区号 = lba + 保留扇区数
    fat32_volume.first_fat_sec = lba + fat32_header.rsvd_sec_cnt;
ffffffe000204408:	0000d797          	auipc	a5,0xd
ffffffe00020440c:	bf878793          	addi	a5,a5,-1032 # ffffffe000211000 <fat32_header>
ffffffe000204410:	00e7d783          	lhu	a5,14(a5)
ffffffe000204414:	00078713          	mv	a4,a5
ffffffe000204418:	fe843783          	ld	a5,-24(s0)
ffffffe00020441c:	00f70733          	add	a4,a4,a5
ffffffe000204420:	0000d797          	auipc	a5,0xd
ffffffe000204424:	de078793          	addi	a5,a5,-544 # ffffffe000211200 <fat32_volume>
ffffffe000204428:	00e7b423          	sd	a4,8(a5)

    // 第一个数据簇所在的扇区号 = first_fat_sec + FAT表数量 * 每个FAT表的扇区数
    // FAT32 通常有 2 个 FAT 表（num_fats = 2）
    fat32_volume.first_data_sec = fat32_volume.first_fat_sec +
ffffffe00020442c:	0000d797          	auipc	a5,0xd
ffffffe000204430:	dd478793          	addi	a5,a5,-556 # ffffffe000211200 <fat32_volume>
ffffffe000204434:	0087b703          	ld	a4,8(a5)
                                   fat32_header.num_fats * fat32_header.fat_sz32;
ffffffe000204438:	0000d797          	auipc	a5,0xd
ffffffe00020443c:	bc878793          	addi	a5,a5,-1080 # ffffffe000211000 <fat32_header>
ffffffe000204440:	0107c783          	lbu	a5,16(a5)
ffffffe000204444:	0007869b          	sext.w	a3,a5
ffffffe000204448:	0000d797          	auipc	a5,0xd
ffffffe00020444c:	bb878793          	addi	a5,a5,-1096 # ffffffe000211000 <fat32_header>
ffffffe000204450:	0247a783          	lw	a5,36(a5)
ffffffe000204454:	02f687bb          	mulw	a5,a3,a5
ffffffe000204458:	0007879b          	sext.w	a5,a5
ffffffe00020445c:	02079793          	slli	a5,a5,0x20
ffffffe000204460:	0207d793          	srli	a5,a5,0x20
    fat32_volume.first_data_sec = fat32_volume.first_fat_sec +
ffffffe000204464:	00f70733          	add	a4,a4,a5
ffffffe000204468:	0000d797          	auipc	a5,0xd
ffffffe00020446c:	d9878793          	addi	a5,a5,-616 # ffffffe000211200 <fat32_volume>
ffffffe000204470:	00e7b023          	sd	a4,0(a5)
}
ffffffe000204474:	00000013          	nop
ffffffe000204478:	01813083          	ld	ra,24(sp)
ffffffe00020447c:	01013403          	ld	s0,16(sp)
ffffffe000204480:	02010113          	addi	sp,sp,32
ffffffe000204484:	00008067          	ret

ffffffe000204488 <is_fat32>:

int is_fat32(uint64_t lba) {
ffffffe000204488:	fe010113          	addi	sp,sp,-32
ffffffe00020448c:	00113c23          	sd	ra,24(sp)
ffffffe000204490:	00813823          	sd	s0,16(sp)
ffffffe000204494:	02010413          	addi	s0,sp,32
ffffffe000204498:	fea43423          	sd	a0,-24(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe00020449c:	0000d597          	auipc	a1,0xd
ffffffe0002044a0:	b6458593          	addi	a1,a1,-1180 # ffffffe000211000 <fat32_header>
ffffffe0002044a4:	fe843503          	ld	a0,-24(s0)
ffffffe0002044a8:	389010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>
    if (fat32_header.boot_sector_signature != 0xaa55) {
ffffffe0002044ac:	0000d797          	auipc	a5,0xd
ffffffe0002044b0:	b5478793          	addi	a5,a5,-1196 # ffffffe000211000 <fat32_header>
ffffffe0002044b4:	1fe7d783          	lhu	a5,510(a5)
ffffffe0002044b8:	0007871b          	sext.w	a4,a5
ffffffe0002044bc:	0000b7b7          	lui	a5,0xb
ffffffe0002044c0:	a5578793          	addi	a5,a5,-1451 # aa55 <PGSIZE+0x9a55>
ffffffe0002044c4:	00f70663          	beq	a4,a5,ffffffe0002044d0 <is_fat32+0x48>
        return 0;
ffffffe0002044c8:	00000793          	li	a5,0
ffffffe0002044cc:	0080006f          	j	ffffffe0002044d4 <is_fat32+0x4c>
    }
    return 1;
ffffffe0002044d0:	00100793          	li	a5,1
}
ffffffe0002044d4:	00078513          	mv	a0,a5
ffffffe0002044d8:	01813083          	ld	ra,24(sp)
ffffffe0002044dc:	01013403          	ld	s0,16(sp)
ffffffe0002044e0:	02010113          	addi	sp,sp,32
ffffffe0002044e4:	00008067          	ret

ffffffe0002044e8 <next_slash>:

int next_slash(const char* path) {  // util function to be used in fat32_open_file
ffffffe0002044e8:	fd010113          	addi	sp,sp,-48
ffffffe0002044ec:	02813423          	sd	s0,40(sp)
ffffffe0002044f0:	03010413          	addi	s0,sp,48
ffffffe0002044f4:	fca43c23          	sd	a0,-40(s0)
    int i = 0;
ffffffe0002044f8:	fe042623          	sw	zero,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe0002044fc:	0100006f          	j	ffffffe00020450c <next_slash+0x24>
        i++;
ffffffe000204500:	fec42783          	lw	a5,-20(s0)
ffffffe000204504:	0017879b          	addiw	a5,a5,1
ffffffe000204508:	fef42623          	sw	a5,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe00020450c:	fec42783          	lw	a5,-20(s0)
ffffffe000204510:	fd843703          	ld	a4,-40(s0)
ffffffe000204514:	00f707b3          	add	a5,a4,a5
ffffffe000204518:	0007c783          	lbu	a5,0(a5)
ffffffe00020451c:	02078063          	beqz	a5,ffffffe00020453c <next_slash+0x54>
ffffffe000204520:	fec42783          	lw	a5,-20(s0)
ffffffe000204524:	fd843703          	ld	a4,-40(s0)
ffffffe000204528:	00f707b3          	add	a5,a4,a5
ffffffe00020452c:	0007c783          	lbu	a5,0(a5)
ffffffe000204530:	00078713          	mv	a4,a5
ffffffe000204534:	02f00793          	li	a5,47
ffffffe000204538:	fcf714e3          	bne	a4,a5,ffffffe000204500 <next_slash+0x18>
    }
    if (path[i] == '\0') {
ffffffe00020453c:	fec42783          	lw	a5,-20(s0)
ffffffe000204540:	fd843703          	ld	a4,-40(s0)
ffffffe000204544:	00f707b3          	add	a5,a4,a5
ffffffe000204548:	0007c783          	lbu	a5,0(a5)
ffffffe00020454c:	00079663          	bnez	a5,ffffffe000204558 <next_slash+0x70>
        return -1;
ffffffe000204550:	fff00793          	li	a5,-1
ffffffe000204554:	0080006f          	j	ffffffe00020455c <next_slash+0x74>
    }
    return i;
ffffffe000204558:	fec42783          	lw	a5,-20(s0)
}
ffffffe00020455c:	00078513          	mv	a0,a5
ffffffe000204560:	02813403          	ld	s0,40(sp)
ffffffe000204564:	03010113          	addi	sp,sp,48
ffffffe000204568:	00008067          	ret

ffffffe00020456c <to_upper_case>:

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
ffffffe00020456c:	fd010113          	addi	sp,sp,-48
ffffffe000204570:	02813423          	sd	s0,40(sp)
ffffffe000204574:	03010413          	addi	s0,sp,48
ffffffe000204578:	fca43c23          	sd	a0,-40(s0)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe00020457c:	fe042623          	sw	zero,-20(s0)
ffffffe000204580:	0700006f          	j	ffffffe0002045f0 <to_upper_case+0x84>
        if (str[i] >= 'a' && str[i] <= 'z') {
ffffffe000204584:	fec42783          	lw	a5,-20(s0)
ffffffe000204588:	fd843703          	ld	a4,-40(s0)
ffffffe00020458c:	00f707b3          	add	a5,a4,a5
ffffffe000204590:	0007c783          	lbu	a5,0(a5)
ffffffe000204594:	00078713          	mv	a4,a5
ffffffe000204598:	06000793          	li	a5,96
ffffffe00020459c:	04e7f463          	bgeu	a5,a4,ffffffe0002045e4 <to_upper_case+0x78>
ffffffe0002045a0:	fec42783          	lw	a5,-20(s0)
ffffffe0002045a4:	fd843703          	ld	a4,-40(s0)
ffffffe0002045a8:	00f707b3          	add	a5,a4,a5
ffffffe0002045ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002045b0:	00078713          	mv	a4,a5
ffffffe0002045b4:	07a00793          	li	a5,122
ffffffe0002045b8:	02e7e663          	bltu	a5,a4,ffffffe0002045e4 <to_upper_case+0x78>
            str[i] -= 32;
ffffffe0002045bc:	fec42783          	lw	a5,-20(s0)
ffffffe0002045c0:	fd843703          	ld	a4,-40(s0)
ffffffe0002045c4:	00f707b3          	add	a5,a4,a5
ffffffe0002045c8:	0007c703          	lbu	a4,0(a5)
ffffffe0002045cc:	fec42783          	lw	a5,-20(s0)
ffffffe0002045d0:	fd843683          	ld	a3,-40(s0)
ffffffe0002045d4:	00f687b3          	add	a5,a3,a5
ffffffe0002045d8:	fe07071b          	addiw	a4,a4,-32
ffffffe0002045dc:	0ff77713          	zext.b	a4,a4
ffffffe0002045e0:	00e78023          	sb	a4,0(a5)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe0002045e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002045e8:	0017879b          	addiw	a5,a5,1
ffffffe0002045ec:	fef42623          	sw	a5,-20(s0)
ffffffe0002045f0:	fec42783          	lw	a5,-20(s0)
ffffffe0002045f4:	fd843703          	ld	a4,-40(s0)
ffffffe0002045f8:	00f707b3          	add	a5,a4,a5
ffffffe0002045fc:	0007c783          	lbu	a5,0(a5)
ffffffe000204600:	f80792e3          	bnez	a5,ffffffe000204584 <to_upper_case+0x18>
        }
    }
}
ffffffe000204604:	00000013          	nop
ffffffe000204608:	00000013          	nop
ffffffe00020460c:	02813403          	ld	s0,40(sp)
ffffffe000204610:	03010113          	addi	sp,sp,48
ffffffe000204614:	00008067          	ret

ffffffe000204618 <get_file_size>:

// 辅助函数：获取文件大小
static uint32_t get_file_size(struct fat32_file *fat32_file) {
ffffffe000204618:	fd010113          	addi	sp,sp,-48
ffffffe00020461c:	02113423          	sd	ra,40(sp)
ffffffe000204620:	02813023          	sd	s0,32(sp)
ffffffe000204624:	03010413          	addi	s0,sp,48
ffffffe000204628:	fca43c23          	sd	a0,-40(s0)
    // 读取目录项所在的扇区
    uint64_t dir_sector = cluster_to_sector(fat32_file->dir.cluster);
ffffffe00020462c:	fd843783          	ld	a5,-40(s0)
ffffffe000204630:	0047a783          	lw	a5,4(a5)
ffffffe000204634:	02079793          	slli	a5,a5,0x20
ffffffe000204638:	0207d793          	srli	a5,a5,0x20
ffffffe00020463c:	00078513          	mv	a0,a5
ffffffe000204640:	c89ff0ef          	jal	ffffffe0002042c8 <cluster_to_sector>
ffffffe000204644:	fea43423          	sd	a0,-24(s0)
    virtio_blk_read_sector(dir_sector, fat32_buf);
ffffffe000204648:	0000d597          	auipc	a1,0xd
ffffffe00020464c:	bd858593          	addi	a1,a1,-1064 # ffffffe000211220 <fat32_buf>
ffffffe000204650:	fe843503          	ld	a0,-24(s0)
ffffffe000204654:	1dd010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>

    // 获取目录项
    struct fat32_dir_entry *entries = (struct fat32_dir_entry *)fat32_buf;
ffffffe000204658:	0000d797          	auipc	a5,0xd
ffffffe00020465c:	bc878793          	addi	a5,a5,-1080 # ffffffe000211220 <fat32_buf>
ffffffe000204660:	fef43023          	sd	a5,-32(s0)
    return entries[fat32_file->dir.index].size;
ffffffe000204664:	fd843783          	ld	a5,-40(s0)
ffffffe000204668:	0087a783          	lw	a5,8(a5)
ffffffe00020466c:	02079793          	slli	a5,a5,0x20
ffffffe000204670:	0207d793          	srli	a5,a5,0x20
ffffffe000204674:	00579793          	slli	a5,a5,0x5
ffffffe000204678:	fe043703          	ld	a4,-32(s0)
ffffffe00020467c:	00f707b3          	add	a5,a4,a5
ffffffe000204680:	01c7a783          	lw	a5,28(a5)
}
ffffffe000204684:	00078513          	mv	a0,a5
ffffffe000204688:	02813083          	ld	ra,40(sp)
ffffffe00020468c:	02013403          	ld	s0,32(sp)
ffffffe000204690:	03010113          	addi	sp,sp,48
ffffffe000204694:	00008067          	ret

ffffffe000204698 <fat32_open_file>:

struct fat32_file fat32_open_file(const char *path) {
ffffffe000204698:	f6010113          	addi	sp,sp,-160
ffffffe00020469c:	08113c23          	sd	ra,152(sp)
ffffffe0002046a0:	08813823          	sd	s0,144(sp)
ffffffe0002046a4:	09213423          	sd	s2,136(sp)
ffffffe0002046a8:	09313023          	sd	s3,128(sp)
ffffffe0002046ac:	0a010413          	addi	s0,sp,160
ffffffe0002046b0:	f6a43423          	sd	a0,-152(s0)
    struct fat32_file file;
    file.cluster = 0;  // 初始化为无效值
ffffffe0002046b4:	f8042823          	sw	zero,-112(s0)

    // printk("[fat32_open_file] path: %s\n", path);

    // 跳过 "/fat32/" 前缀，获取文件名
    const char *filename = path;
ffffffe0002046b8:	f6843783          	ld	a5,-152(s0)
ffffffe0002046bc:	fcf43c23          	sd	a5,-40(s0)
    if (memcmp(path, "/fat32/", 7) == 0) {
ffffffe0002046c0:	00700613          	li	a2,7
ffffffe0002046c4:	00003597          	auipc	a1,0x3
ffffffe0002046c8:	cfc58593          	addi	a1,a1,-772 # ffffffe0002073c0 <lowerxdigits.0+0x20>
ffffffe0002046cc:	f6843503          	ld	a0,-152(s0)
ffffffe0002046d0:	a99ff0ef          	jal	ffffffe000204168 <memcmp>
ffffffe0002046d4:	00050793          	mv	a5,a0
ffffffe0002046d8:	00079863          	bnez	a5,ffffffe0002046e8 <fat32_open_file+0x50>
        filename = path + 7;
ffffffe0002046dc:	f6843783          	ld	a5,-152(s0)
ffffffe0002046e0:	00778793          	addi	a5,a5,7
ffffffe0002046e4:	fcf43c23          	sd	a5,-40(s0)

    // printk("[fat32_open_file] filename: %s\n", filename);

    // 将文件名转换为大写并补齐到 8 字符（FAT32 短文件名格式）
    char name_upper[9];  // 多一个字节用于打印
    int name_len = 0;
ffffffe0002046e8:	fc042a23          	sw	zero,-44(s0)
    for (int i = 0; filename[i] != '\0' && i < 8; i++) {
ffffffe0002046ec:	fc042823          	sw	zero,-48(s0)
ffffffe0002046f0:	0a00006f          	j	ffffffe000204790 <fat32_open_file+0xf8>
        if (filename[i] >= 'a' && filename[i] <= 'z') {
ffffffe0002046f4:	fd042783          	lw	a5,-48(s0)
ffffffe0002046f8:	fd843703          	ld	a4,-40(s0)
ffffffe0002046fc:	00f707b3          	add	a5,a4,a5
ffffffe000204700:	0007c783          	lbu	a5,0(a5)
ffffffe000204704:	00078713          	mv	a4,a5
ffffffe000204708:	06000793          	li	a5,96
ffffffe00020470c:	04e7f663          	bgeu	a5,a4,ffffffe000204758 <fat32_open_file+0xc0>
ffffffe000204710:	fd042783          	lw	a5,-48(s0)
ffffffe000204714:	fd843703          	ld	a4,-40(s0)
ffffffe000204718:	00f707b3          	add	a5,a4,a5
ffffffe00020471c:	0007c783          	lbu	a5,0(a5)
ffffffe000204720:	00078713          	mv	a4,a5
ffffffe000204724:	07a00793          	li	a5,122
ffffffe000204728:	02e7e863          	bltu	a5,a4,ffffffe000204758 <fat32_open_file+0xc0>
            name_upper[i] = filename[i] - 32;  // 转换为大写
ffffffe00020472c:	fd042783          	lw	a5,-48(s0)
ffffffe000204730:	fd843703          	ld	a4,-40(s0)
ffffffe000204734:	00f707b3          	add	a5,a4,a5
ffffffe000204738:	0007c783          	lbu	a5,0(a5)
ffffffe00020473c:	fe07879b          	addiw	a5,a5,-32
ffffffe000204740:	0ff7f713          	zext.b	a4,a5
ffffffe000204744:	fd042783          	lw	a5,-48(s0)
ffffffe000204748:	fe078793          	addi	a5,a5,-32
ffffffe00020474c:	008787b3          	add	a5,a5,s0
ffffffe000204750:	fae78023          	sb	a4,-96(a5)
ffffffe000204754:	0240006f          	j	ffffffe000204778 <fat32_open_file+0xe0>
        } else {
            name_upper[i] = filename[i];
ffffffe000204758:	fd042783          	lw	a5,-48(s0)
ffffffe00020475c:	fd843703          	ld	a4,-40(s0)
ffffffe000204760:	00f707b3          	add	a5,a4,a5
ffffffe000204764:	0007c703          	lbu	a4,0(a5)
ffffffe000204768:	fd042783          	lw	a5,-48(s0)
ffffffe00020476c:	fe078793          	addi	a5,a5,-32
ffffffe000204770:	008787b3          	add	a5,a5,s0
ffffffe000204774:	fae78023          	sb	a4,-96(a5)
        }
        name_len++;
ffffffe000204778:	fd442783          	lw	a5,-44(s0)
ffffffe00020477c:	0017879b          	addiw	a5,a5,1
ffffffe000204780:	fcf42a23          	sw	a5,-44(s0)
    for (int i = 0; filename[i] != '\0' && i < 8; i++) {
ffffffe000204784:	fd042783          	lw	a5,-48(s0)
ffffffe000204788:	0017879b          	addiw	a5,a5,1
ffffffe00020478c:	fcf42823          	sw	a5,-48(s0)
ffffffe000204790:	fd042783          	lw	a5,-48(s0)
ffffffe000204794:	fd843703          	ld	a4,-40(s0)
ffffffe000204798:	00f707b3          	add	a5,a4,a5
ffffffe00020479c:	0007c783          	lbu	a5,0(a5)
ffffffe0002047a0:	00078a63          	beqz	a5,ffffffe0002047b4 <fat32_open_file+0x11c>
ffffffe0002047a4:	fd042783          	lw	a5,-48(s0)
ffffffe0002047a8:	0007871b          	sext.w	a4,a5
ffffffe0002047ac:	00700793          	li	a5,7
ffffffe0002047b0:	f4e7d2e3          	bge	a5,a4,ffffffe0002046f4 <fat32_open_file+0x5c>
    }
    // 用空格填充剩余部分（FAT32 文件名规范）
    for (int i = name_len; i < 8; i++) {
ffffffe0002047b4:	fd442783          	lw	a5,-44(s0)
ffffffe0002047b8:	fcf42623          	sw	a5,-52(s0)
ffffffe0002047bc:	0240006f          	j	ffffffe0002047e0 <fat32_open_file+0x148>
        name_upper[i] = ' ';
ffffffe0002047c0:	fcc42783          	lw	a5,-52(s0)
ffffffe0002047c4:	fe078793          	addi	a5,a5,-32
ffffffe0002047c8:	008787b3          	add	a5,a5,s0
ffffffe0002047cc:	02000713          	li	a4,32
ffffffe0002047d0:	fae78023          	sb	a4,-96(a5)
    for (int i = name_len; i < 8; i++) {
ffffffe0002047d4:	fcc42783          	lw	a5,-52(s0)
ffffffe0002047d8:	0017879b          	addiw	a5,a5,1
ffffffe0002047dc:	fcf42623          	sw	a5,-52(s0)
ffffffe0002047e0:	fcc42783          	lw	a5,-52(s0)
ffffffe0002047e4:	0007871b          	sext.w	a4,a5
ffffffe0002047e8:	00700793          	li	a5,7
ffffffe0002047ec:	fce7dae3          	bge	a5,a4,ffffffe0002047c0 <fat32_open_file+0x128>
    }
    name_upper[8] = '\0';  // 用于打印
ffffffe0002047f0:	f8040423          	sb	zero,-120(s0)
    // printk("[fat32_open_file] name_upper: '%s', len: %d\n", name_upper, name_len);

    // 根目录在簇号 2（root_clus 通常是 2）
    uint32_t root_cluster = fat32_header.root_clus;
ffffffe0002047f4:	0000d797          	auipc	a5,0xd
ffffffe0002047f8:	80c78793          	addi	a5,a5,-2036 # ffffffe000211000 <fat32_header>
ffffffe0002047fc:	02c7a783          	lw	a5,44(a5)
ffffffe000204800:	fcf42023          	sw	a5,-64(s0)
    uint64_t root_sector = cluster_to_sector(root_cluster);
ffffffe000204804:	fc046783          	lwu	a5,-64(s0)
ffffffe000204808:	00078513          	mv	a0,a5
ffffffe00020480c:	abdff0ef          	jal	ffffffe0002042c8 <cluster_to_sector>
ffffffe000204810:	faa43c23          	sd	a0,-72(s0)

    // printk("[fat32_open_file] root_cluster: %d, root_sector: %d\n", root_cluster, root_sector);

    // 读取根目录扇区
    virtio_blk_read_sector(root_sector, fat32_buf);
ffffffe000204814:	0000d597          	auipc	a1,0xd
ffffffe000204818:	a0c58593          	addi	a1,a1,-1524 # ffffffe000211220 <fat32_buf>
ffffffe00020481c:	fb843503          	ld	a0,-72(s0)
ffffffe000204820:	011010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>

    // 遍历目录项寻找匹配的文件
    struct fat32_dir_entry *entries = (struct fat32_dir_entry *)fat32_buf;
ffffffe000204824:	0000d797          	auipc	a5,0xd
ffffffe000204828:	9fc78793          	addi	a5,a5,-1540 # ffffffe000211220 <fat32_buf>
ffffffe00020482c:	faf43823          	sd	a5,-80(s0)
    for (int i = 0; i < FAT32_ENTRY_PER_SECTOR; i++) {
ffffffe000204830:	fc042423          	sw	zero,-56(s0)
ffffffe000204834:	1640006f          	j	ffffffe000204998 <fat32_open_file+0x300>
        // 检查目录项是否有效（第一个字节为 0 表示目录结束，0xE5 表示已删除）
        if (entries[i].name[0] == 0x00) {
ffffffe000204838:	fc842783          	lw	a5,-56(s0)
ffffffe00020483c:	00579793          	slli	a5,a5,0x5
ffffffe000204840:	fb043703          	ld	a4,-80(s0)
ffffffe000204844:	00f707b3          	add	a5,a4,a5
ffffffe000204848:	0007c783          	lbu	a5,0(a5)
ffffffe00020484c:	16078063          	beqz	a5,ffffffe0002049ac <fat32_open_file+0x314>
            // printk("[fat32_open_file] end of directory at entry %d\n", i);
            break;  // 目录结束
        }
        if (entries[i].name[0] == 0xE5) {
ffffffe000204850:	fc842783          	lw	a5,-56(s0)
ffffffe000204854:	00579793          	slli	a5,a5,0x5
ffffffe000204858:	fb043703          	ld	a4,-80(s0)
ffffffe00020485c:	00f707b3          	add	a5,a4,a5
ffffffe000204860:	0007c783          	lbu	a5,0(a5)
ffffffe000204864:	00078713          	mv	a4,a5
ffffffe000204868:	0e500793          	li	a5,229
ffffffe00020486c:	10f70a63          	beq	a4,a5,ffffffe000204980 <fat32_open_file+0x2e8>
            continue;  // 已删除的条目
        }
        // 跳过长文件名条目 (LFN)，其 attr 为 0x0F
        if (entries[i].attr == 0x0F) {
ffffffe000204870:	fc842783          	lw	a5,-56(s0)
ffffffe000204874:	00579793          	slli	a5,a5,0x5
ffffffe000204878:	fb043703          	ld	a4,-80(s0)
ffffffe00020487c:	00f707b3          	add	a5,a4,a5
ffffffe000204880:	00b7c783          	lbu	a5,11(a5)
ffffffe000204884:	00078713          	mv	a4,a5
ffffffe000204888:	00f00793          	li	a5,15
ffffffe00020488c:	0ef70e63          	beq	a4,a5,ffffffe000204988 <fat32_open_file+0x2f0>
            continue;
        }

        // 打印目录项名称用于调试
        char entry_name[9];
        for (int j = 0; j < 8; j++) entry_name[j] = entries[i].name[j];
ffffffe000204890:	fc042223          	sw	zero,-60(s0)
ffffffe000204894:	03c0006f          	j	ffffffe0002048d0 <fat32_open_file+0x238>
ffffffe000204898:	fc842783          	lw	a5,-56(s0)
ffffffe00020489c:	00579793          	slli	a5,a5,0x5
ffffffe0002048a0:	fb043703          	ld	a4,-80(s0)
ffffffe0002048a4:	00f70733          	add	a4,a4,a5
ffffffe0002048a8:	fc442783          	lw	a5,-60(s0)
ffffffe0002048ac:	00f707b3          	add	a5,a4,a5
ffffffe0002048b0:	0007c703          	lbu	a4,0(a5)
ffffffe0002048b4:	fc442783          	lw	a5,-60(s0)
ffffffe0002048b8:	fe078793          	addi	a5,a5,-32
ffffffe0002048bc:	008787b3          	add	a5,a5,s0
ffffffe0002048c0:	f8e78823          	sb	a4,-112(a5)
ffffffe0002048c4:	fc442783          	lw	a5,-60(s0)
ffffffe0002048c8:	0017879b          	addiw	a5,a5,1
ffffffe0002048cc:	fcf42223          	sw	a5,-60(s0)
ffffffe0002048d0:	fc442783          	lw	a5,-60(s0)
ffffffe0002048d4:	0007871b          	sext.w	a4,a5
ffffffe0002048d8:	00700793          	li	a5,7
ffffffe0002048dc:	fae7dee3          	bge	a5,a4,ffffffe000204898 <fat32_open_file+0x200>
        entry_name[8] = '\0';
ffffffe0002048e0:	f6040c23          	sb	zero,-136(s0)
        // printk("[fat32_open_file] entry[%d]: '%s', cluster: %d\n", i, entry_name,
            //    ((uint32_t)entries[i].starthi << 16) | entries[i].startlow);

        // 比较文件名（8 字节）
        if (memcmp(entries[i].name, name_upper, 8) == 0) {
ffffffe0002048e4:	fc842783          	lw	a5,-56(s0)
ffffffe0002048e8:	00579793          	slli	a5,a5,0x5
ffffffe0002048ec:	fb043703          	ld	a4,-80(s0)
ffffffe0002048f0:	00f707b3          	add	a5,a4,a5
ffffffe0002048f4:	00078713          	mv	a4,a5
ffffffe0002048f8:	f8040793          	addi	a5,s0,-128
ffffffe0002048fc:	00800613          	li	a2,8
ffffffe000204900:	00078593          	mv	a1,a5
ffffffe000204904:	00070513          	mv	a0,a4
ffffffe000204908:	861ff0ef          	jal	ffffffe000204168 <memcmp>
ffffffe00020490c:	00050793          	mv	a5,a0
ffffffe000204910:	06079e63          	bnez	a5,ffffffe00020498c <fat32_open_file+0x2f4>
            // 找到匹配的文件
            // 计算文件起始簇号（由 starthi 和 startlow 组合）
            file.cluster = ((uint32_t)entries[i].starthi << 16) | entries[i].startlow;
ffffffe000204914:	fc842783          	lw	a5,-56(s0)
ffffffe000204918:	00579793          	slli	a5,a5,0x5
ffffffe00020491c:	fb043703          	ld	a4,-80(s0)
ffffffe000204920:	00f707b3          	add	a5,a4,a5
ffffffe000204924:	0147d783          	lhu	a5,20(a5)
ffffffe000204928:	0007879b          	sext.w	a5,a5
ffffffe00020492c:	0107979b          	slliw	a5,a5,0x10
ffffffe000204930:	0007869b          	sext.w	a3,a5
ffffffe000204934:	fc842783          	lw	a5,-56(s0)
ffffffe000204938:	00579793          	slli	a5,a5,0x5
ffffffe00020493c:	fb043703          	ld	a4,-80(s0)
ffffffe000204940:	00f707b3          	add	a5,a4,a5
ffffffe000204944:	01a7d783          	lhu	a5,26(a5)
ffffffe000204948:	0007879b          	sext.w	a5,a5
ffffffe00020494c:	00068713          	mv	a4,a3
ffffffe000204950:	00f767b3          	or	a5,a4,a5
ffffffe000204954:	0007879b          	sext.w	a5,a5
ffffffe000204958:	f8f42823          	sw	a5,-112(s0)
            file.dir.cluster = root_cluster;
ffffffe00020495c:	fc042783          	lw	a5,-64(s0)
ffffffe000204960:	f8f42a23          	sw	a5,-108(s0)
            file.dir.index = i;
ffffffe000204964:	fc842783          	lw	a5,-56(s0)
ffffffe000204968:	f8f42c23          	sw	a5,-104(s0)
            // printk("[fat32_open_file] found! cluster: %d, size: %d\n", file.cluster, entries[i].size);
            return file;
ffffffe00020496c:	f9043783          	ld	a5,-112(s0)
ffffffe000204970:	faf43023          	sd	a5,-96(s0)
ffffffe000204974:	f9842783          	lw	a5,-104(s0)
ffffffe000204978:	faf42423          	sw	a5,-88(s0)
ffffffe00020497c:	0480006f          	j	ffffffe0002049c4 <fat32_open_file+0x32c>
            continue;  // 已删除的条目
ffffffe000204980:	00000013          	nop
ffffffe000204984:	0080006f          	j	ffffffe00020498c <fat32_open_file+0x2f4>
            continue;
ffffffe000204988:	00000013          	nop
    for (int i = 0; i < FAT32_ENTRY_PER_SECTOR; i++) {
ffffffe00020498c:	fc842783          	lw	a5,-56(s0)
ffffffe000204990:	0017879b          	addiw	a5,a5,1
ffffffe000204994:	fcf42423          	sw	a5,-56(s0)
ffffffe000204998:	fc842783          	lw	a5,-56(s0)
ffffffe00020499c:	00078713          	mv	a4,a5
ffffffe0002049a0:	00f00793          	li	a5,15
ffffffe0002049a4:	e8e7fae3          	bgeu	a5,a4,ffffffe000204838 <fat32_open_file+0x1a0>
ffffffe0002049a8:	0080006f          	j	ffffffe0002049b0 <fat32_open_file+0x318>
            break;  // 目录结束
ffffffe0002049ac:	00000013          	nop
        }
    }

    // 未找到文件，返回无效的 file 结构
    // printk("[fat32_open_file] file not found\n");
    file.cluster = 0;
ffffffe0002049b0:	f8042823          	sw	zero,-112(s0)
    return file;
ffffffe0002049b4:	f9043783          	ld	a5,-112(s0)
ffffffe0002049b8:	faf43023          	sd	a5,-96(s0)
ffffffe0002049bc:	f9842783          	lw	a5,-104(s0)
ffffffe0002049c0:	faf42423          	sw	a5,-88(s0)
}
ffffffe0002049c4:	00000793          	li	a5,0
ffffffe0002049c8:	fa046683          	lwu	a3,-96(s0)
ffffffe0002049cc:	fff00713          	li	a4,-1
ffffffe0002049d0:	02075713          	srli	a4,a4,0x20
ffffffe0002049d4:	00e6f733          	and	a4,a3,a4
ffffffe0002049d8:	fff00693          	li	a3,-1
ffffffe0002049dc:	02069693          	slli	a3,a3,0x20
ffffffe0002049e0:	00d7f7b3          	and	a5,a5,a3
ffffffe0002049e4:	00e7e7b3          	or	a5,a5,a4
ffffffe0002049e8:	fa446703          	lwu	a4,-92(s0)
ffffffe0002049ec:	02071713          	slli	a4,a4,0x20
ffffffe0002049f0:	fff00693          	li	a3,-1
ffffffe0002049f4:	0206d693          	srli	a3,a3,0x20
ffffffe0002049f8:	00d7f7b3          	and	a5,a5,a3
ffffffe0002049fc:	00e7e7b3          	or	a5,a5,a4
ffffffe000204a00:	00000713          	li	a4,0
ffffffe000204a04:	fa846603          	lwu	a2,-88(s0)
ffffffe000204a08:	fff00693          	li	a3,-1
ffffffe000204a0c:	0206d693          	srli	a3,a3,0x20
ffffffe000204a10:	00d676b3          	and	a3,a2,a3
ffffffe000204a14:	fff00613          	li	a2,-1
ffffffe000204a18:	02061613          	slli	a2,a2,0x20
ffffffe000204a1c:	00c77733          	and	a4,a4,a2
ffffffe000204a20:	00d76733          	or	a4,a4,a3
ffffffe000204a24:	00078913          	mv	s2,a5
ffffffe000204a28:	00070993          	mv	s3,a4
ffffffe000204a2c:	00090713          	mv	a4,s2
ffffffe000204a30:	00098793          	mv	a5,s3
ffffffe000204a34:	00070513          	mv	a0,a4
ffffffe000204a38:	00078593          	mv	a1,a5
ffffffe000204a3c:	09813083          	ld	ra,152(sp)
ffffffe000204a40:	09013403          	ld	s0,144(sp)
ffffffe000204a44:	08813903          	ld	s2,136(sp)
ffffffe000204a48:	08013983          	ld	s3,128(sp)
ffffffe000204a4c:	0a010113          	addi	sp,sp,160
ffffffe000204a50:	00008067          	ret

ffffffe000204a54 <fat32_lseek>:

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
ffffffe000204a54:	fc010113          	addi	sp,sp,-64
ffffffe000204a58:	02113c23          	sd	ra,56(sp)
ffffffe000204a5c:	02813823          	sd	s0,48(sp)
ffffffe000204a60:	04010413          	addi	s0,sp,64
ffffffe000204a64:	fca43c23          	sd	a0,-40(s0)
ffffffe000204a68:	fcb43823          	sd	a1,-48(s0)
ffffffe000204a6c:	fcc43423          	sd	a2,-56(s0)
    // 获取文件大小
    uint32_t file_size = get_file_size(&file->fat32_file);
ffffffe000204a70:	fd843783          	ld	a5,-40(s0)
ffffffe000204a74:	01478793          	addi	a5,a5,20
ffffffe000204a78:	00078513          	mv	a0,a5
ffffffe000204a7c:	b9dff0ef          	jal	ffffffe000204618 <get_file_size>
ffffffe000204a80:	00050793          	mv	a5,a0
ffffffe000204a84:	fef42623          	sw	a5,-20(s0)

    if (whence == SEEK_SET) {
ffffffe000204a88:	fc843783          	ld	a5,-56(s0)
ffffffe000204a8c:	00079a63          	bnez	a5,ffffffe000204aa0 <fat32_lseek+0x4c>
        // 从文件开头开始偏移
        file->cfo = offset;
ffffffe000204a90:	fd843783          	ld	a5,-40(s0)
ffffffe000204a94:	fd043703          	ld	a4,-48(s0)
ffffffe000204a98:	00e7b423          	sd	a4,8(a5)
ffffffe000204a9c:	0540006f          	j	ffffffe000204af0 <fat32_lseek+0x9c>
    } else if (whence == SEEK_CUR) {
ffffffe000204aa0:	fc843703          	ld	a4,-56(s0)
ffffffe000204aa4:	00100793          	li	a5,1
ffffffe000204aa8:	02f71063          	bne	a4,a5,ffffffe000204ac8 <fat32_lseek+0x74>
        // 从当前位置开始偏移
        file->cfo = file->cfo + offset;
ffffffe000204aac:	fd843783          	ld	a5,-40(s0)
ffffffe000204ab0:	0087b703          	ld	a4,8(a5)
ffffffe000204ab4:	fd043783          	ld	a5,-48(s0)
ffffffe000204ab8:	00f70733          	add	a4,a4,a5
ffffffe000204abc:	fd843783          	ld	a5,-40(s0)
ffffffe000204ac0:	00e7b423          	sd	a4,8(a5)
ffffffe000204ac4:	02c0006f          	j	ffffffe000204af0 <fat32_lseek+0x9c>
    } else if (whence == SEEK_END) {
ffffffe000204ac8:	fc843703          	ld	a4,-56(s0)
ffffffe000204acc:	00200793          	li	a5,2
ffffffe000204ad0:	00f71e63          	bne	a4,a5,ffffffe000204aec <fat32_lseek+0x98>
        // 从文件末尾开始偏移
        file->cfo = file_size + offset;
ffffffe000204ad4:	fec46703          	lwu	a4,-20(s0)
ffffffe000204ad8:	fd043783          	ld	a5,-48(s0)
ffffffe000204adc:	00f70733          	add	a4,a4,a5
ffffffe000204ae0:	fd843783          	ld	a5,-40(s0)
ffffffe000204ae4:	00e7b423          	sd	a4,8(a5)
ffffffe000204ae8:	0080006f          	j	ffffffe000204af0 <fat32_lseek+0x9c>
    } else {
        // printk("fat32_lseek: whence not implemented\n");
        while (1);
ffffffe000204aec:	0000006f          	j	ffffffe000204aec <fat32_lseek+0x98>
    }

    // 确保文件偏移不为负
    if (file->cfo < 0) {
ffffffe000204af0:	fd843783          	ld	a5,-40(s0)
ffffffe000204af4:	0087b783          	ld	a5,8(a5)
ffffffe000204af8:	0007d663          	bgez	a5,ffffffe000204b04 <fat32_lseek+0xb0>
        file->cfo = 0;
ffffffe000204afc:	fd843783          	ld	a5,-40(s0)
ffffffe000204b00:	0007b423          	sd	zero,8(a5)
    }

    return file->cfo;
ffffffe000204b04:	fd843783          	ld	a5,-40(s0)
ffffffe000204b08:	0087b783          	ld	a5,8(a5)
}
ffffffe000204b0c:	00078513          	mv	a0,a5
ffffffe000204b10:	03813083          	ld	ra,56(sp)
ffffffe000204b14:	03013403          	ld	s0,48(sp)
ffffffe000204b18:	04010113          	addi	sp,sp,64
ffffffe000204b1c:	00008067          	ret

ffffffe000204b20 <fat32_table_sector_of_cluster>:

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
ffffffe000204b20:	fe010113          	addi	sp,sp,-32
ffffffe000204b24:	00813c23          	sd	s0,24(sp)
ffffffe000204b28:	02010413          	addi	s0,sp,32
ffffffe000204b2c:	00050793          	mv	a5,a0
ffffffe000204b30:	fef42623          	sw	a5,-20(s0)
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe000204b34:	0000c797          	auipc	a5,0xc
ffffffe000204b38:	6cc78793          	addi	a5,a5,1740 # ffffffe000211200 <fat32_volume>
ffffffe000204b3c:	0087b703          	ld	a4,8(a5)
ffffffe000204b40:	fec42783          	lw	a5,-20(s0)
ffffffe000204b44:	0077d79b          	srliw	a5,a5,0x7
ffffffe000204b48:	0007879b          	sext.w	a5,a5
ffffffe000204b4c:	02079793          	slli	a5,a5,0x20
ffffffe000204b50:	0207d793          	srli	a5,a5,0x20
ffffffe000204b54:	00f707b3          	add	a5,a4,a5
}
ffffffe000204b58:	00078513          	mv	a0,a5
ffffffe000204b5c:	01813403          	ld	s0,24(sp)
ffffffe000204b60:	02010113          	addi	sp,sp,32
ffffffe000204b64:	00008067          	ret

ffffffe000204b68 <fat32_read>:

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
ffffffe000204b68:	f8010113          	addi	sp,sp,-128
ffffffe000204b6c:	06113c23          	sd	ra,120(sp)
ffffffe000204b70:	06813823          	sd	s0,112(sp)
ffffffe000204b74:	08010413          	addi	s0,sp,128
ffffffe000204b78:	f8a43c23          	sd	a0,-104(s0)
ffffffe000204b7c:	f8b43823          	sd	a1,-112(s0)
ffffffe000204b80:	f8c43423          	sd	a2,-120(s0)
    // 获取文件大小
    uint32_t file_size = get_file_size(&file->fat32_file);
ffffffe000204b84:	f9843783          	ld	a5,-104(s0)
ffffffe000204b88:	01478793          	addi	a5,a5,20
ffffffe000204b8c:	00078513          	mv	a0,a5
ffffffe000204b90:	a89ff0ef          	jal	ffffffe000204618 <get_file_size>
ffffffe000204b94:	00050793          	mv	a5,a0
ffffffe000204b98:	fcf42623          	sw	a5,-52(s0)

    // printk("[fat32_read] file_size: %d, cfo: %d, len: %d\n", file_size, (int)file->cfo, (int)len);

    // 检查文件指针是否已经到达或超过文件末尾
    if (file->cfo >= file_size) {
ffffffe000204b9c:	f9843783          	ld	a5,-104(s0)
ffffffe000204ba0:	0087b703          	ld	a4,8(a5)
ffffffe000204ba4:	fcc46783          	lwu	a5,-52(s0)
ffffffe000204ba8:	00f74663          	blt	a4,a5,ffffffe000204bb4 <fat32_read+0x4c>
        // printk("[fat32_read] EOF reached\n");
        return 0;  // 已到达文件末尾
ffffffe000204bac:	00000793          	li	a5,0
ffffffe000204bb0:	2000006f          	j	ffffffe000204db0 <fat32_read+0x248>
    }

    // 计算实际可读取的长度
    uint64_t remaining = file_size - file->cfo;
ffffffe000204bb4:	fcc46703          	lwu	a4,-52(s0)
ffffffe000204bb8:	f9843783          	ld	a5,-104(s0)
ffffffe000204bbc:	0087b783          	ld	a5,8(a5)
ffffffe000204bc0:	40f707b3          	sub	a5,a4,a5
ffffffe000204bc4:	fcf43023          	sd	a5,-64(s0)
    if (len > remaining) {
ffffffe000204bc8:	f8843703          	ld	a4,-120(s0)
ffffffe000204bcc:	fc043783          	ld	a5,-64(s0)
ffffffe000204bd0:	00e7f663          	bgeu	a5,a4,ffffffe000204bdc <fat32_read+0x74>
        len = remaining;
ffffffe000204bd4:	fc043783          	ld	a5,-64(s0)
ffffffe000204bd8:	f8f43423          	sd	a5,-120(s0)
    }

    uint64_t bytes_read = 0;
ffffffe000204bdc:	fe043423          	sd	zero,-24(s0)
    uint32_t cluster = file->fat32_file.cluster;
ffffffe000204be0:	f9843783          	ld	a5,-104(s0)
ffffffe000204be4:	0147a783          	lw	a5,20(a5)
ffffffe000204be8:	fef42223          	sw	a5,-28(s0)
    int64_t offset = file->cfo;
ffffffe000204bec:	f9843783          	ld	a5,-104(s0)
ffffffe000204bf0:	0087b783          	ld	a5,8(a5)
ffffffe000204bf4:	fcf43c23          	sd	a5,-40(s0)
    uint64_t cluster_size = fat32_volume.sec_per_cluster * VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204bf8:	0000c797          	auipc	a5,0xc
ffffffe000204bfc:	60878793          	addi	a5,a5,1544 # ffffffe000211200 <fat32_volume>
ffffffe000204c00:	0107b783          	ld	a5,16(a5)
ffffffe000204c04:	00979793          	slli	a5,a5,0x9
ffffffe000204c08:	faf43c23          	sd	a5,-72(s0)

    // printk("[fat32_read] start cluster: %d, cluster_size: %d\n", cluster, (int)cluster_size);

    // 跳过 offset 之前的簇
    while (offset >= cluster_size) {
ffffffe000204c0c:	0440006f          	j	ffffffe000204c50 <fat32_read+0xe8>
        cluster = next_cluster(cluster);
ffffffe000204c10:	fe446783          	lwu	a5,-28(s0)
ffffffe000204c14:	00078513          	mv	a0,a5
ffffffe000204c18:	ef8ff0ef          	jal	ffffffe000204310 <next_cluster>
ffffffe000204c1c:	00050793          	mv	a5,a0
ffffffe000204c20:	fef42223          	sw	a5,-28(s0)
        if (cluster >= 0x0FFFFFF8) {
ffffffe000204c24:	fe442783          	lw	a5,-28(s0)
ffffffe000204c28:	0007871b          	sext.w	a4,a5
ffffffe000204c2c:	100007b7          	lui	a5,0x10000
ffffffe000204c30:	ff778793          	addi	a5,a5,-9 # ffffff7 <PHY_SIZE+0x7fffff7>
ffffffe000204c34:	00e7f663          	bgeu	a5,a4,ffffffe000204c40 <fat32_read+0xd8>
            return bytes_read;  // 到达文件末尾
ffffffe000204c38:	fe843783          	ld	a5,-24(s0)
ffffffe000204c3c:	1740006f          	j	ffffffe000204db0 <fat32_read+0x248>
        }
        offset -= cluster_size;
ffffffe000204c40:	fd843703          	ld	a4,-40(s0)
ffffffe000204c44:	fb843783          	ld	a5,-72(s0)
ffffffe000204c48:	40f707b3          	sub	a5,a4,a5
ffffffe000204c4c:	fcf43c23          	sd	a5,-40(s0)
    while (offset >= cluster_size) {
ffffffe000204c50:	fd843783          	ld	a5,-40(s0)
ffffffe000204c54:	fb843703          	ld	a4,-72(s0)
ffffffe000204c58:	fae7fce3          	bgeu	a5,a4,ffffffe000204c10 <fat32_read+0xa8>
    }

    // 读取数据
    while (bytes_read < len) {
ffffffe000204c5c:	11c0006f          	j	ffffffe000204d78 <fat32_read+0x210>
        if (cluster >= 0x0FFFFFF8) {
ffffffe000204c60:	fe442783          	lw	a5,-28(s0)
ffffffe000204c64:	0007871b          	sext.w	a4,a5
ffffffe000204c68:	100007b7          	lui	a5,0x10000
ffffffe000204c6c:	ff778793          	addi	a5,a5,-9 # ffffff7 <PHY_SIZE+0x7fffff7>
ffffffe000204c70:	10e7ec63          	bltu	a5,a4,ffffffe000204d88 <fat32_read+0x220>
            break;  // 到达文件末尾
        }

        // 读取当前簇的扇区
        uint64_t sector = cluster_to_sector(cluster);
ffffffe000204c74:	fe446783          	lwu	a5,-28(s0)
ffffffe000204c78:	00078513          	mv	a0,a5
ffffffe000204c7c:	e4cff0ef          	jal	ffffffe0002042c8 <cluster_to_sector>
ffffffe000204c80:	faa43823          	sd	a0,-80(s0)

        // 计算在当前簇内的扇区偏移
        uint64_t sector_offset = offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204c84:	fd843783          	ld	a5,-40(s0)
ffffffe000204c88:	43f7d713          	srai	a4,a5,0x3f
ffffffe000204c8c:	1ff77713          	andi	a4,a4,511
ffffffe000204c90:	00f707b3          	add	a5,a4,a5
ffffffe000204c94:	4097d793          	srai	a5,a5,0x9
ffffffe000204c98:	faf43423          	sd	a5,-88(s0)
        uint64_t byte_offset = offset % VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204c9c:	fd843703          	ld	a4,-40(s0)
ffffffe000204ca0:	43f75793          	srai	a5,a4,0x3f
ffffffe000204ca4:	0377d793          	srli	a5,a5,0x37
ffffffe000204ca8:	00f70733          	add	a4,a4,a5
ffffffe000204cac:	1ff77713          	andi	a4,a4,511
ffffffe000204cb0:	40f707b3          	sub	a5,a4,a5
ffffffe000204cb4:	faf43023          	sd	a5,-96(s0)

        // 读取扇区
        virtio_blk_read_sector(sector + sector_offset, fat32_buf);
ffffffe000204cb8:	fb043703          	ld	a4,-80(s0)
ffffffe000204cbc:	fa843783          	ld	a5,-88(s0)
ffffffe000204cc0:	00f707b3          	add	a5,a4,a5
ffffffe000204cc4:	0000c597          	auipc	a1,0xc
ffffffe000204cc8:	55c58593          	addi	a1,a1,1372 # ffffffe000211220 <fat32_buf>
ffffffe000204ccc:	00078513          	mv	a0,a5
ffffffe000204cd0:	360010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>

        // 计算本次可以读取的字节数
        uint64_t bytes_to_read = VIRTIO_BLK_SECTOR_SIZE - byte_offset;
ffffffe000204cd4:	20000713          	li	a4,512
ffffffe000204cd8:	fa043783          	ld	a5,-96(s0)
ffffffe000204cdc:	40f707b3          	sub	a5,a4,a5
ffffffe000204ce0:	fcf43823          	sd	a5,-48(s0)
        if (bytes_to_read > len - bytes_read) {
ffffffe000204ce4:	f8843703          	ld	a4,-120(s0)
ffffffe000204ce8:	fe843783          	ld	a5,-24(s0)
ffffffe000204cec:	40f707b3          	sub	a5,a4,a5
ffffffe000204cf0:	fd043703          	ld	a4,-48(s0)
ffffffe000204cf4:	00e7fa63          	bgeu	a5,a4,ffffffe000204d08 <fat32_read+0x1a0>
            bytes_to_read = len - bytes_read;
ffffffe000204cf8:	f8843703          	ld	a4,-120(s0)
ffffffe000204cfc:	fe843783          	ld	a5,-24(s0)
ffffffe000204d00:	40f707b3          	sub	a5,a4,a5
ffffffe000204d04:	fcf43823          	sd	a5,-48(s0)
        }

        // 复制数据到 buf
        memcpy((char*)buf + bytes_read, fat32_buf + byte_offset, bytes_to_read);
ffffffe000204d08:	f9043703          	ld	a4,-112(s0)
ffffffe000204d0c:	fe843783          	ld	a5,-24(s0)
ffffffe000204d10:	00f706b3          	add	a3,a4,a5
ffffffe000204d14:	fa043703          	ld	a4,-96(s0)
ffffffe000204d18:	0000c797          	auipc	a5,0xc
ffffffe000204d1c:	50878793          	addi	a5,a5,1288 # ffffffe000211220 <fat32_buf>
ffffffe000204d20:	00f707b3          	add	a5,a4,a5
ffffffe000204d24:	fd043603          	ld	a2,-48(s0)
ffffffe000204d28:	00078593          	mv	a1,a5
ffffffe000204d2c:	00068513          	mv	a0,a3
ffffffe000204d30:	bbcff0ef          	jal	ffffffe0002040ec <memcpy>
        bytes_read += bytes_to_read;
ffffffe000204d34:	fe843703          	ld	a4,-24(s0)
ffffffe000204d38:	fd043783          	ld	a5,-48(s0)
ffffffe000204d3c:	00f707b3          	add	a5,a4,a5
ffffffe000204d40:	fef43423          	sd	a5,-24(s0)
        offset += bytes_to_read;
ffffffe000204d44:	fd843703          	ld	a4,-40(s0)
ffffffe000204d48:	fd043783          	ld	a5,-48(s0)
ffffffe000204d4c:	00f707b3          	add	a5,a4,a5
ffffffe000204d50:	fcf43c23          	sd	a5,-40(s0)

        // 检查是否需要移动到下一个扇区或簇
        if (offset >= cluster_size) {
ffffffe000204d54:	fd843783          	ld	a5,-40(s0)
ffffffe000204d58:	fb843703          	ld	a4,-72(s0)
ffffffe000204d5c:	00e7ee63          	bltu	a5,a4,ffffffe000204d78 <fat32_read+0x210>
            cluster = next_cluster(cluster);
ffffffe000204d60:	fe446783          	lwu	a5,-28(s0)
ffffffe000204d64:	00078513          	mv	a0,a5
ffffffe000204d68:	da8ff0ef          	jal	ffffffe000204310 <next_cluster>
ffffffe000204d6c:	00050793          	mv	a5,a0
ffffffe000204d70:	fef42223          	sw	a5,-28(s0)
            offset = 0;
ffffffe000204d74:	fc043c23          	sd	zero,-40(s0)
    while (bytes_read < len) {
ffffffe000204d78:	fe843703          	ld	a4,-24(s0)
ffffffe000204d7c:	f8843783          	ld	a5,-120(s0)
ffffffe000204d80:	eef760e3          	bltu	a4,a5,ffffffe000204c60 <fat32_read+0xf8>
ffffffe000204d84:	0080006f          	j	ffffffe000204d8c <fat32_read+0x224>
            break;  // 到达文件末尾
ffffffe000204d88:	00000013          	nop
        }
    }

    // 更新文件偏移
    file->cfo += bytes_read;
ffffffe000204d8c:	f9843783          	ld	a5,-104(s0)
ffffffe000204d90:	0087b783          	ld	a5,8(a5)
ffffffe000204d94:	00078713          	mv	a4,a5
ffffffe000204d98:	fe843783          	ld	a5,-24(s0)
ffffffe000204d9c:	00f707b3          	add	a5,a4,a5
ffffffe000204da0:	00078713          	mv	a4,a5
ffffffe000204da4:	f9843783          	ld	a5,-104(s0)
ffffffe000204da8:	00e7b423          	sd	a4,8(a5)
    // printk("[fat32_read] bytes_read: %d, new cfo: %d\n", (int)bytes_read, (int)file->cfo);
    return bytes_read;
ffffffe000204dac:	fe843783          	ld	a5,-24(s0)
}
ffffffe000204db0:	00078513          	mv	a0,a5
ffffffe000204db4:	07813083          	ld	ra,120(sp)
ffffffe000204db8:	07013403          	ld	s0,112(sp)
ffffffe000204dbc:	08010113          	addi	sp,sp,128
ffffffe000204dc0:	00008067          	ret

ffffffe000204dc4 <fat32_write>:

int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
ffffffe000204dc4:	f8010113          	addi	sp,sp,-128
ffffffe000204dc8:	06113c23          	sd	ra,120(sp)
ffffffe000204dcc:	06813823          	sd	s0,112(sp)
ffffffe000204dd0:	08010413          	addi	s0,sp,128
ffffffe000204dd4:	f8a43c23          	sd	a0,-104(s0)
ffffffe000204dd8:	f8b43823          	sd	a1,-112(s0)
ffffffe000204ddc:	f8c43423          	sd	a2,-120(s0)
    // 获取文件大小（本实验不涉及文件大小修改）
    uint32_t file_size = get_file_size(&file->fat32_file);
ffffffe000204de0:	f9843783          	ld	a5,-104(s0)
ffffffe000204de4:	01478793          	addi	a5,a5,20
ffffffe000204de8:	00078513          	mv	a0,a5
ffffffe000204dec:	82dff0ef          	jal	ffffffe000204618 <get_file_size>
ffffffe000204df0:	00050793          	mv	a5,a0
ffffffe000204df4:	fcf42623          	sw	a5,-52(s0)

    // 检查写入是否会超出文件大小
    if (file->cfo + len > file_size) {
ffffffe000204df8:	f9843783          	ld	a5,-104(s0)
ffffffe000204dfc:	0087b783          	ld	a5,8(a5)
ffffffe000204e00:	00078713          	mv	a4,a5
ffffffe000204e04:	f8843783          	ld	a5,-120(s0)
ffffffe000204e08:	00f70733          	add	a4,a4,a5
ffffffe000204e0c:	fcc46783          	lwu	a5,-52(s0)
ffffffe000204e10:	00e7fc63          	bgeu	a5,a4,ffffffe000204e28 <fat32_write+0x64>
        len = file_size - file->cfo;
ffffffe000204e14:	fcc46703          	lwu	a4,-52(s0)
ffffffe000204e18:	f9843783          	ld	a5,-104(s0)
ffffffe000204e1c:	0087b783          	ld	a5,8(a5)
ffffffe000204e20:	40f707b3          	sub	a5,a4,a5
ffffffe000204e24:	f8f43423          	sd	a5,-120(s0)
    }

    if (len == 0) {
ffffffe000204e28:	f8843783          	ld	a5,-120(s0)
ffffffe000204e2c:	00079663          	bnez	a5,ffffffe000204e38 <fat32_write+0x74>
        return 0;
ffffffe000204e30:	00000793          	li	a5,0
ffffffe000204e34:	1f40006f          	j	ffffffe000205028 <fat32_write+0x264>
    }

    uint64_t bytes_written = 0;
ffffffe000204e38:	fe043423          	sd	zero,-24(s0)
    uint32_t cluster = file->fat32_file.cluster;
ffffffe000204e3c:	f9843783          	ld	a5,-104(s0)
ffffffe000204e40:	0147a783          	lw	a5,20(a5)
ffffffe000204e44:	fef42223          	sw	a5,-28(s0)
    int64_t offset = file->cfo;
ffffffe000204e48:	f9843783          	ld	a5,-104(s0)
ffffffe000204e4c:	0087b783          	ld	a5,8(a5)
ffffffe000204e50:	fcf43c23          	sd	a5,-40(s0)
    uint64_t cluster_size = fat32_volume.sec_per_cluster * VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204e54:	0000c797          	auipc	a5,0xc
ffffffe000204e58:	3ac78793          	addi	a5,a5,940 # ffffffe000211200 <fat32_volume>
ffffffe000204e5c:	0107b783          	ld	a5,16(a5)
ffffffe000204e60:	00979793          	slli	a5,a5,0x9
ffffffe000204e64:	fcf43023          	sd	a5,-64(s0)

    // 跳过 offset 之前的簇
    while (offset >= cluster_size) {
ffffffe000204e68:	0440006f          	j	ffffffe000204eac <fat32_write+0xe8>
        cluster = next_cluster(cluster);
ffffffe000204e6c:	fe446783          	lwu	a5,-28(s0)
ffffffe000204e70:	00078513          	mv	a0,a5
ffffffe000204e74:	c9cff0ef          	jal	ffffffe000204310 <next_cluster>
ffffffe000204e78:	00050793          	mv	a5,a0
ffffffe000204e7c:	fef42223          	sw	a5,-28(s0)
        if (cluster >= 0x0FFFFFF8) {
ffffffe000204e80:	fe442783          	lw	a5,-28(s0)
ffffffe000204e84:	0007871b          	sext.w	a4,a5
ffffffe000204e88:	100007b7          	lui	a5,0x10000
ffffffe000204e8c:	ff778793          	addi	a5,a5,-9 # ffffff7 <PHY_SIZE+0x7fffff7>
ffffffe000204e90:	00e7f663          	bgeu	a5,a4,ffffffe000204e9c <fat32_write+0xd8>
            return bytes_written;
ffffffe000204e94:	fe843783          	ld	a5,-24(s0)
ffffffe000204e98:	1900006f          	j	ffffffe000205028 <fat32_write+0x264>
        }
        offset -= cluster_size;
ffffffe000204e9c:	fd843703          	ld	a4,-40(s0)
ffffffe000204ea0:	fc043783          	ld	a5,-64(s0)
ffffffe000204ea4:	40f707b3          	sub	a5,a4,a5
ffffffe000204ea8:	fcf43c23          	sd	a5,-40(s0)
    while (offset >= cluster_size) {
ffffffe000204eac:	fd843783          	ld	a5,-40(s0)
ffffffe000204eb0:	fc043703          	ld	a4,-64(s0)
ffffffe000204eb4:	fae7fce3          	bgeu	a5,a4,ffffffe000204e6c <fat32_write+0xa8>
    }

    // 写入数据
    while (bytes_written < len) {
ffffffe000204eb8:	1380006f          	j	ffffffe000204ff0 <fat32_write+0x22c>
        if (cluster >= 0x0FFFFFF8) {
ffffffe000204ebc:	fe442783          	lw	a5,-28(s0)
ffffffe000204ec0:	0007871b          	sext.w	a4,a5
ffffffe000204ec4:	100007b7          	lui	a5,0x10000
ffffffe000204ec8:	ff778793          	addi	a5,a5,-9 # ffffff7 <PHY_SIZE+0x7fffff7>
ffffffe000204ecc:	12e7ea63          	bltu	a5,a4,ffffffe000205000 <fat32_write+0x23c>
            break;
        }

        // 计算当前簇的扇区
        uint64_t sector = cluster_to_sector(cluster);
ffffffe000204ed0:	fe446783          	lwu	a5,-28(s0)
ffffffe000204ed4:	00078513          	mv	a0,a5
ffffffe000204ed8:	bf0ff0ef          	jal	ffffffe0002042c8 <cluster_to_sector>
ffffffe000204edc:	faa43c23          	sd	a0,-72(s0)

        // 计算在当前簇内的扇区偏移
        uint64_t sector_offset = offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204ee0:	fd843783          	ld	a5,-40(s0)
ffffffe000204ee4:	43f7d713          	srai	a4,a5,0x3f
ffffffe000204ee8:	1ff77713          	andi	a4,a4,511
ffffffe000204eec:	00f707b3          	add	a5,a4,a5
ffffffe000204ef0:	4097d793          	srai	a5,a5,0x9
ffffffe000204ef4:	faf43823          	sd	a5,-80(s0)
        uint64_t byte_offset = offset % VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204ef8:	fd843703          	ld	a4,-40(s0)
ffffffe000204efc:	43f75793          	srai	a5,a4,0x3f
ffffffe000204f00:	0377d793          	srli	a5,a5,0x37
ffffffe000204f04:	00f70733          	add	a4,a4,a5
ffffffe000204f08:	1ff77713          	andi	a4,a4,511
ffffffe000204f0c:	40f707b3          	sub	a5,a4,a5
ffffffe000204f10:	faf43423          	sd	a5,-88(s0)

        // 先读取扇区内容
        virtio_blk_read_sector(sector + sector_offset, fat32_buf);
ffffffe000204f14:	fb843703          	ld	a4,-72(s0)
ffffffe000204f18:	fb043783          	ld	a5,-80(s0)
ffffffe000204f1c:	00f707b3          	add	a5,a4,a5
ffffffe000204f20:	0000c597          	auipc	a1,0xc
ffffffe000204f24:	30058593          	addi	a1,a1,768 # ffffffe000211220 <fat32_buf>
ffffffe000204f28:	00078513          	mv	a0,a5
ffffffe000204f2c:	104010ef          	jal	ffffffe000206030 <virtio_blk_read_sector>

        // 计算本次可以写入的字节数
        uint64_t bytes_to_write = VIRTIO_BLK_SECTOR_SIZE - byte_offset;
ffffffe000204f30:	20000713          	li	a4,512
ffffffe000204f34:	fa843783          	ld	a5,-88(s0)
ffffffe000204f38:	40f707b3          	sub	a5,a4,a5
ffffffe000204f3c:	fcf43823          	sd	a5,-48(s0)
        if (bytes_to_write > len - bytes_written) {
ffffffe000204f40:	f8843703          	ld	a4,-120(s0)
ffffffe000204f44:	fe843783          	ld	a5,-24(s0)
ffffffe000204f48:	40f707b3          	sub	a5,a4,a5
ffffffe000204f4c:	fd043703          	ld	a4,-48(s0)
ffffffe000204f50:	00e7fa63          	bgeu	a5,a4,ffffffe000204f64 <fat32_write+0x1a0>
            bytes_to_write = len - bytes_written;
ffffffe000204f54:	f8843703          	ld	a4,-120(s0)
ffffffe000204f58:	fe843783          	ld	a5,-24(s0)
ffffffe000204f5c:	40f707b3          	sub	a5,a4,a5
ffffffe000204f60:	fcf43823          	sd	a5,-48(s0)
        }

        // 复制数据到缓冲区
        memcpy(fat32_buf + byte_offset, (const char*)buf + bytes_written, bytes_to_write);
ffffffe000204f64:	fa843703          	ld	a4,-88(s0)
ffffffe000204f68:	0000c797          	auipc	a5,0xc
ffffffe000204f6c:	2b878793          	addi	a5,a5,696 # ffffffe000211220 <fat32_buf>
ffffffe000204f70:	00f706b3          	add	a3,a4,a5
ffffffe000204f74:	f9043703          	ld	a4,-112(s0)
ffffffe000204f78:	fe843783          	ld	a5,-24(s0)
ffffffe000204f7c:	00f707b3          	add	a5,a4,a5
ffffffe000204f80:	fd043603          	ld	a2,-48(s0)
ffffffe000204f84:	00078593          	mv	a1,a5
ffffffe000204f88:	00068513          	mv	a0,a3
ffffffe000204f8c:	960ff0ef          	jal	ffffffe0002040ec <memcpy>

        // 写回扇区
        virtio_blk_write_sector(sector + sector_offset, fat32_buf);
ffffffe000204f90:	fb843703          	ld	a4,-72(s0)
ffffffe000204f94:	fb043783          	ld	a5,-80(s0)
ffffffe000204f98:	00f707b3          	add	a5,a4,a5
ffffffe000204f9c:	0000c597          	auipc	a1,0xc
ffffffe000204fa0:	28458593          	addi	a1,a1,644 # ffffffe000211220 <fat32_buf>
ffffffe000204fa4:	00078513          	mv	a0,a5
ffffffe000204fa8:	104010ef          	jal	ffffffe0002060ac <virtio_blk_write_sector>

        bytes_written += bytes_to_write;
ffffffe000204fac:	fe843703          	ld	a4,-24(s0)
ffffffe000204fb0:	fd043783          	ld	a5,-48(s0)
ffffffe000204fb4:	00f707b3          	add	a5,a4,a5
ffffffe000204fb8:	fef43423          	sd	a5,-24(s0)
        offset += bytes_to_write;
ffffffe000204fbc:	fd843703          	ld	a4,-40(s0)
ffffffe000204fc0:	fd043783          	ld	a5,-48(s0)
ffffffe000204fc4:	00f707b3          	add	a5,a4,a5
ffffffe000204fc8:	fcf43c23          	sd	a5,-40(s0)

        // 检查是否需要移动到下一个扇区或簇
        if (offset >= cluster_size) {
ffffffe000204fcc:	fd843783          	ld	a5,-40(s0)
ffffffe000204fd0:	fc043703          	ld	a4,-64(s0)
ffffffe000204fd4:	00e7ee63          	bltu	a5,a4,ffffffe000204ff0 <fat32_write+0x22c>
            cluster = next_cluster(cluster);
ffffffe000204fd8:	fe446783          	lwu	a5,-28(s0)
ffffffe000204fdc:	00078513          	mv	a0,a5
ffffffe000204fe0:	b30ff0ef          	jal	ffffffe000204310 <next_cluster>
ffffffe000204fe4:	00050793          	mv	a5,a0
ffffffe000204fe8:	fef42223          	sw	a5,-28(s0)
            offset = 0;
ffffffe000204fec:	fc043c23          	sd	zero,-40(s0)
    while (bytes_written < len) {
ffffffe000204ff0:	fe843703          	ld	a4,-24(s0)
ffffffe000204ff4:	f8843783          	ld	a5,-120(s0)
ffffffe000204ff8:	ecf762e3          	bltu	a4,a5,ffffffe000204ebc <fat32_write+0xf8>
ffffffe000204ffc:	0080006f          	j	ffffffe000205004 <fat32_write+0x240>
            break;
ffffffe000205000:	00000013          	nop
        }
    }

    // 更新文件偏移
    file->cfo += bytes_written;
ffffffe000205004:	f9843783          	ld	a5,-104(s0)
ffffffe000205008:	0087b783          	ld	a5,8(a5)
ffffffe00020500c:	00078713          	mv	a4,a5
ffffffe000205010:	fe843783          	ld	a5,-24(s0)
ffffffe000205014:	00f707b3          	add	a5,a4,a5
ffffffe000205018:	00078713          	mv	a4,a5
ffffffe00020501c:	f9843783          	ld	a5,-104(s0)
ffffffe000205020:	00e7b423          	sd	a4,8(a5)
    return bytes_written;
ffffffe000205024:	fe843783          	ld	a5,-24(s0)
ffffffe000205028:	00078513          	mv	a0,a5
ffffffe00020502c:	07813083          	ld	ra,120(sp)
ffffffe000205030:	07013403          	ld	s0,112(sp)
ffffffe000205034:	08010113          	addi	sp,sp,128
ffffffe000205038:	00008067          	ret

ffffffe00020503c <file_init>:
#include "mm.h"
#include "string.h"
#include "printk.h"
#include "fat32.h"

struct files_struct *file_init() {
ffffffe00020503c:	fe010113          	addi	sp,sp,-32
ffffffe000205040:	00113c23          	sd	ra,24(sp)
ffffffe000205044:	00813823          	sd	s0,16(sp)
ffffffe000205048:	02010413          	addi	s0,sp,32
    // todo: alloc pages for files_struct, and initialize stdin, stdout, stderr
    struct files_struct *ret = (struct files_struct *)alloc_pages(1);
ffffffe00020504c:	00100513          	li	a0,1
ffffffe000205050:	9d5fb0ef          	jal	ffffffe000200a24 <alloc_pages>
ffffffe000205054:	fea43023          	sd	a0,-32(s0)
    
    // 文件初始化为未打开
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
ffffffe000205058:	fe042623          	sw	zero,-20(s0)
ffffffe00020505c:	1100006f          	j	ffffffe00020516c <file_init+0x130>
        ret->fd_array[i].opened = 0;
ffffffe000205060:	fe043683          	ld	a3,-32(s0)
ffffffe000205064:	fec42703          	lw	a4,-20(s0)
ffffffe000205068:	00070793          	mv	a5,a4
ffffffe00020506c:	00479793          	slli	a5,a5,0x4
ffffffe000205070:	00e787b3          	add	a5,a5,a4
ffffffe000205074:	00379793          	slli	a5,a5,0x3
ffffffe000205078:	00f687b3          	add	a5,a3,a5
ffffffe00020507c:	0007a023          	sw	zero,0(a5)
        ret->fd_array[i].perms = 0;
ffffffe000205080:	fe043683          	ld	a3,-32(s0)
ffffffe000205084:	fec42703          	lw	a4,-20(s0)
ffffffe000205088:	00070793          	mv	a5,a4
ffffffe00020508c:	00479793          	slli	a5,a5,0x4
ffffffe000205090:	00e787b3          	add	a5,a5,a4
ffffffe000205094:	00379793          	slli	a5,a5,0x3
ffffffe000205098:	00f687b3          	add	a5,a3,a5
ffffffe00020509c:	0007a223          	sw	zero,4(a5)
        ret->fd_array[i].cfo = 0;
ffffffe0002050a0:	fe043683          	ld	a3,-32(s0)
ffffffe0002050a4:	fec42703          	lw	a4,-20(s0)
ffffffe0002050a8:	00070793          	mv	a5,a4
ffffffe0002050ac:	00479793          	slli	a5,a5,0x4
ffffffe0002050b0:	00e787b3          	add	a5,a5,a4
ffffffe0002050b4:	00379793          	slli	a5,a5,0x3
ffffffe0002050b8:	00f687b3          	add	a5,a3,a5
ffffffe0002050bc:	0007b423          	sd	zero,8(a5)
        ret->fd_array[i].fs_type = 0;
ffffffe0002050c0:	fe043683          	ld	a3,-32(s0)
ffffffe0002050c4:	fec42703          	lw	a4,-20(s0)
ffffffe0002050c8:	00070793          	mv	a5,a4
ffffffe0002050cc:	00479793          	slli	a5,a5,0x4
ffffffe0002050d0:	00e787b3          	add	a5,a5,a4
ffffffe0002050d4:	00379793          	slli	a5,a5,0x3
ffffffe0002050d8:	00f687b3          	add	a5,a3,a5
ffffffe0002050dc:	0007a823          	sw	zero,16(a5)
        ret->fd_array[i].lseek = NULL;
ffffffe0002050e0:	fe043683          	ld	a3,-32(s0)
ffffffe0002050e4:	fec42703          	lw	a4,-20(s0)
ffffffe0002050e8:	00070793          	mv	a5,a4
ffffffe0002050ec:	00479793          	slli	a5,a5,0x4
ffffffe0002050f0:	00e787b3          	add	a5,a5,a4
ffffffe0002050f4:	00379793          	slli	a5,a5,0x3
ffffffe0002050f8:	00f687b3          	add	a5,a3,a5
ffffffe0002050fc:	0207b023          	sd	zero,32(a5)
        ret->fd_array[i].write = NULL;
ffffffe000205100:	fe043683          	ld	a3,-32(s0)
ffffffe000205104:	fec42703          	lw	a4,-20(s0)
ffffffe000205108:	00070793          	mv	a5,a4
ffffffe00020510c:	00479793          	slli	a5,a5,0x4
ffffffe000205110:	00e787b3          	add	a5,a5,a4
ffffffe000205114:	00379793          	slli	a5,a5,0x3
ffffffe000205118:	00f687b3          	add	a5,a3,a5
ffffffe00020511c:	0207b423          	sd	zero,40(a5)
        ret->fd_array[i].read = NULL;
ffffffe000205120:	fe043683          	ld	a3,-32(s0)
ffffffe000205124:	fec42703          	lw	a4,-20(s0)
ffffffe000205128:	00070793          	mv	a5,a4
ffffffe00020512c:	00479793          	slli	a5,a5,0x4
ffffffe000205130:	00e787b3          	add	a5,a5,a4
ffffffe000205134:	00379793          	slli	a5,a5,0x3
ffffffe000205138:	00f687b3          	add	a5,a3,a5
ffffffe00020513c:	0207b823          	sd	zero,48(a5)
        ret->fd_array[i].path[0] = '\0';
ffffffe000205140:	fe043683          	ld	a3,-32(s0)
ffffffe000205144:	fec42703          	lw	a4,-20(s0)
ffffffe000205148:	00070793          	mv	a5,a4
ffffffe00020514c:	00479793          	slli	a5,a5,0x4
ffffffe000205150:	00e787b3          	add	a5,a5,a4
ffffffe000205154:	00379793          	slli	a5,a5,0x3
ffffffe000205158:	00f687b3          	add	a5,a3,a5
ffffffe00020515c:	02078c23          	sb	zero,56(a5)
    for (int i = 0; i < MAX_FILE_NUMBER; i++) {
ffffffe000205160:	fec42783          	lw	a5,-20(s0)
ffffffe000205164:	0017879b          	addiw	a5,a5,1
ffffffe000205168:	fef42623          	sw	a5,-20(s0)
ffffffe00020516c:	fec42783          	lw	a5,-20(s0)
ffffffe000205170:	0007871b          	sext.w	a4,a5
ffffffe000205174:	00f00793          	li	a5,15
ffffffe000205178:	eee7d4e3          	bge	a5,a4,ffffffe000205060 <file_init+0x24>
    }

    // Initialize stdin (fd = 0)
    ret->fd_array[0].opened = 1;
ffffffe00020517c:	fe043783          	ld	a5,-32(s0)
ffffffe000205180:	00100713          	li	a4,1
ffffffe000205184:	00e7a023          	sw	a4,0(a5)
    ret->fd_array[0].perms = FILE_READABLE;
ffffffe000205188:	fe043783          	ld	a5,-32(s0)
ffffffe00020518c:	00100713          	li	a4,1
ffffffe000205190:	00e7a223          	sw	a4,4(a5)
    ret->fd_array[0].cfo = 0;
ffffffe000205194:	fe043783          	ld	a5,-32(s0)
ffffffe000205198:	0007b423          	sd	zero,8(a5)
    ret->fd_array[0].fs_type = 0;
ffffffe00020519c:	fe043783          	ld	a5,-32(s0)
ffffffe0002051a0:	0007a823          	sw	zero,16(a5)
    ret->fd_array[0].lseek = NULL;
ffffffe0002051a4:	fe043783          	ld	a5,-32(s0)
ffffffe0002051a8:	0207b023          	sd	zero,32(a5)
    ret->fd_array[0].write = NULL;
ffffffe0002051ac:	fe043783          	ld	a5,-32(s0)
ffffffe0002051b0:	0207b423          	sd	zero,40(a5)
    ret->fd_array[0].read = stdin_read; // 读指针指向读取函数
ffffffe0002051b4:	fe043783          	ld	a5,-32(s0)
ffffffe0002051b8:	00000717          	auipc	a4,0x0
ffffffe0002051bc:	4f470713          	addi	a4,a4,1268 # ffffffe0002056ac <stdin_read>
ffffffe0002051c0:	02e7b823          	sd	a4,48(a5)
    strcpy(ret->fd_array[0].path, "stdin");
ffffffe0002051c4:	fe043783          	ld	a5,-32(s0)
ffffffe0002051c8:	03878793          	addi	a5,a5,56
ffffffe0002051cc:	00002597          	auipc	a1,0x2
ffffffe0002051d0:	1fc58593          	addi	a1,a1,508 # ffffffe0002073c8 <lowerxdigits.0+0x28>
ffffffe0002051d4:	00078513          	mv	a0,a5
ffffffe0002051d8:	894ff0ef          	jal	ffffffe00020426c <strcpy>

    // Initialize stdout (fd = 1)
    ret->fd_array[1].opened = 1;
ffffffe0002051dc:	fe043783          	ld	a5,-32(s0)
ffffffe0002051e0:	00100713          	li	a4,1
ffffffe0002051e4:	08e7a423          	sw	a4,136(a5)
    ret->fd_array[1].perms = FILE_WRITABLE;
ffffffe0002051e8:	fe043783          	ld	a5,-32(s0)
ffffffe0002051ec:	00200713          	li	a4,2
ffffffe0002051f0:	08e7a623          	sw	a4,140(a5)
    ret->fd_array[1].cfo = 0;
ffffffe0002051f4:	fe043783          	ld	a5,-32(s0)
ffffffe0002051f8:	0807b823          	sd	zero,144(a5)
    ret->fd_array[1].fs_type = 0;
ffffffe0002051fc:	fe043783          	ld	a5,-32(s0)
ffffffe000205200:	0807ac23          	sw	zero,152(a5)
    ret->fd_array[1].lseek = NULL;
ffffffe000205204:	fe043783          	ld	a5,-32(s0)
ffffffe000205208:	0a07b423          	sd	zero,168(a5)
    ret->fd_array[1].write = stdout_write; // 写指针指向写入函数(正确信息的显示)
ffffffe00020520c:	fe043783          	ld	a5,-32(s0)
ffffffe000205210:	00000717          	auipc	a4,0x0
ffffffe000205214:	51070713          	addi	a4,a4,1296 # ffffffe000205720 <stdout_write>
ffffffe000205218:	0ae7b823          	sd	a4,176(a5)
    ret->fd_array[1].read = NULL;
ffffffe00020521c:	fe043783          	ld	a5,-32(s0)
ffffffe000205220:	0a07bc23          	sd	zero,184(a5)
    strcpy(ret->fd_array[1].path, "stdout");
ffffffe000205224:	fe043783          	ld	a5,-32(s0)
ffffffe000205228:	0c078793          	addi	a5,a5,192
ffffffe00020522c:	00002597          	auipc	a1,0x2
ffffffe000205230:	1a458593          	addi	a1,a1,420 # ffffffe0002073d0 <lowerxdigits.0+0x30>
ffffffe000205234:	00078513          	mv	a0,a5
ffffffe000205238:	834ff0ef          	jal	ffffffe00020426c <strcpy>

    // Initialize stderr (fd = 2)
    ret->fd_array[2].opened = 1;
ffffffe00020523c:	fe043783          	ld	a5,-32(s0)
ffffffe000205240:	00100713          	li	a4,1
ffffffe000205244:	10e7a823          	sw	a4,272(a5)
    ret->fd_array[2].perms = FILE_WRITABLE;
ffffffe000205248:	fe043783          	ld	a5,-32(s0)
ffffffe00020524c:	00200713          	li	a4,2
ffffffe000205250:	10e7aa23          	sw	a4,276(a5)
    ret->fd_array[2].cfo = 0;
ffffffe000205254:	fe043783          	ld	a5,-32(s0)
ffffffe000205258:	1007bc23          	sd	zero,280(a5)
    ret->fd_array[2].fs_type = 0;
ffffffe00020525c:	fe043783          	ld	a5,-32(s0)
ffffffe000205260:	1207a023          	sw	zero,288(a5)
    ret->fd_array[2].lseek = NULL;
ffffffe000205264:	fe043783          	ld	a5,-32(s0)
ffffffe000205268:	1207b823          	sd	zero,304(a5)
    ret->fd_array[2].write = stderr_write; // 写指针指向写入函数(错误信息的显示)
ffffffe00020526c:	fe043783          	ld	a5,-32(s0)
ffffffe000205270:	00000717          	auipc	a4,0x0
ffffffe000205274:	5b470713          	addi	a4,a4,1460 # ffffffe000205824 <stderr_write>
ffffffe000205278:	12e7bc23          	sd	a4,312(a5)
    ret->fd_array[2].read = NULL;
ffffffe00020527c:	fe043783          	ld	a5,-32(s0)
ffffffe000205280:	1407b023          	sd	zero,320(a5)
    strcpy(ret->fd_array[2].path, "stderr");
ffffffe000205284:	fe043783          	ld	a5,-32(s0)
ffffffe000205288:	14878793          	addi	a5,a5,328
ffffffe00020528c:	00002597          	auipc	a1,0x2
ffffffe000205290:	14c58593          	addi	a1,a1,332 # ffffffe0002073d8 <lowerxdigits.0+0x38>
ffffffe000205294:	00078513          	mv	a0,a5
ffffffe000205298:	fd5fe0ef          	jal	ffffffe00020426c <strcpy>

    return ret;
ffffffe00020529c:	fe043783          	ld	a5,-32(s0)
}
ffffffe0002052a0:	00078513          	mv	a0,a5
ffffffe0002052a4:	01813083          	ld	ra,24(sp)
ffffffe0002052a8:	01013403          	ld	s0,16(sp)
ffffffe0002052ac:	02010113          	addi	sp,sp,32
ffffffe0002052b0:	00008067          	ret

ffffffe0002052b4 <get_fs_type>:

uint32_t get_fs_type(const char *filename) {
ffffffe0002052b4:	fd010113          	addi	sp,sp,-48
ffffffe0002052b8:	02113423          	sd	ra,40(sp)
ffffffe0002052bc:	02813023          	sd	s0,32(sp)
ffffffe0002052c0:	03010413          	addi	s0,sp,48
ffffffe0002052c4:	fca43c23          	sd	a0,-40(s0)
    uint32_t ret;
    if (memcmp(filename, "/fat32/", 7) == 0) {
ffffffe0002052c8:	00700613          	li	a2,7
ffffffe0002052cc:	00002597          	auipc	a1,0x2
ffffffe0002052d0:	11458593          	addi	a1,a1,276 # ffffffe0002073e0 <lowerxdigits.0+0x40>
ffffffe0002052d4:	fd843503          	ld	a0,-40(s0)
ffffffe0002052d8:	e91fe0ef          	jal	ffffffe000204168 <memcmp>
ffffffe0002052dc:	00050793          	mv	a5,a0
ffffffe0002052e0:	00079863          	bnez	a5,ffffffe0002052f0 <get_fs_type+0x3c>
        ret = FS_TYPE_FAT32;
ffffffe0002052e4:	00100793          	li	a5,1
ffffffe0002052e8:	fef42623          	sw	a5,-20(s0)
ffffffe0002052ec:	0340006f          	j	ffffffe000205320 <get_fs_type+0x6c>
    } else if (memcmp(filename, "/ext2/", 6) == 0) {
ffffffe0002052f0:	00600613          	li	a2,6
ffffffe0002052f4:	00002597          	auipc	a1,0x2
ffffffe0002052f8:	0f458593          	addi	a1,a1,244 # ffffffe0002073e8 <lowerxdigits.0+0x48>
ffffffe0002052fc:	fd843503          	ld	a0,-40(s0)
ffffffe000205300:	e69fe0ef          	jal	ffffffe000204168 <memcmp>
ffffffe000205304:	00050793          	mv	a5,a0
ffffffe000205308:	00079863          	bnez	a5,ffffffe000205318 <get_fs_type+0x64>
        ret = FS_TYPE_EXT2;
ffffffe00020530c:	00200793          	li	a5,2
ffffffe000205310:	fef42623          	sw	a5,-20(s0)
ffffffe000205314:	00c0006f          	j	ffffffe000205320 <get_fs_type+0x6c>
    } else {
        ret = -1;
ffffffe000205318:	fff00793          	li	a5,-1
ffffffe00020531c:	fef42623          	sw	a5,-20(s0)
    }
    return ret;
ffffffe000205320:	fec42783          	lw	a5,-20(s0)
}
ffffffe000205324:	00078513          	mv	a0,a5
ffffffe000205328:	02813083          	ld	ra,40(sp)
ffffffe00020532c:	02013403          	ld	s0,32(sp)
ffffffe000205330:	03010113          	addi	sp,sp,48
ffffffe000205334:	00008067          	ret

ffffffe000205338 <file_open>:

int32_t file_open(struct file* file, const char* path, int flags) {
ffffffe000205338:	fc010113          	addi	sp,sp,-64
ffffffe00020533c:	02113c23          	sd	ra,56(sp)
ffffffe000205340:	02813823          	sd	s0,48(sp)
ffffffe000205344:	02913423          	sd	s1,40(sp)
ffffffe000205348:	04010413          	addi	s0,sp,64
ffffffe00020534c:	fca43c23          	sd	a0,-40(s0)
ffffffe000205350:	fcb43823          	sd	a1,-48(s0)
ffffffe000205354:	00060793          	mv	a5,a2
ffffffe000205358:	fcf42623          	sw	a5,-52(s0)
    file->opened = 1;
ffffffe00020535c:	fd843783          	ld	a5,-40(s0)
ffffffe000205360:	00100713          	li	a4,1
ffffffe000205364:	00e7a023          	sw	a4,0(a5)
    file->perms = flags;
ffffffe000205368:	fcc42703          	lw	a4,-52(s0)
ffffffe00020536c:	fd843783          	ld	a5,-40(s0)
ffffffe000205370:	00e7a223          	sw	a4,4(a5)
    file->cfo = 0;
ffffffe000205374:	fd843783          	ld	a5,-40(s0)
ffffffe000205378:	0007b423          	sd	zero,8(a5)
    file->fs_type = get_fs_type(path);
ffffffe00020537c:	fd043503          	ld	a0,-48(s0)
ffffffe000205380:	f35ff0ef          	jal	ffffffe0002052b4 <get_fs_type>
ffffffe000205384:	00050793          	mv	a5,a0
ffffffe000205388:	0007871b          	sext.w	a4,a5
ffffffe00020538c:	fd843783          	ld	a5,-40(s0)
ffffffe000205390:	00e7a823          	sw	a4,16(a5)
    memcpy(file->path, path, strlen(path) + 1);
ffffffe000205394:	fd843783          	ld	a5,-40(s0)
ffffffe000205398:	03878493          	addi	s1,a5,56
ffffffe00020539c:	fd043503          	ld	a0,-48(s0)
ffffffe0002053a0:	e81fe0ef          	jal	ffffffe000204220 <strlen>
ffffffe0002053a4:	00050793          	mv	a5,a0
ffffffe0002053a8:	00178793          	addi	a5,a5,1
ffffffe0002053ac:	00078613          	mv	a2,a5
ffffffe0002053b0:	fd043583          	ld	a1,-48(s0)
ffffffe0002053b4:	00048513          	mv	a0,s1
ffffffe0002053b8:	d35fe0ef          	jal	ffffffe0002040ec <memcpy>

    if (file->fs_type == FS_TYPE_FAT32) {
ffffffe0002053bc:	fd843783          	ld	a5,-40(s0)
ffffffe0002053c0:	0107a783          	lw	a5,16(a5)
ffffffe0002053c4:	00078713          	mv	a4,a5
ffffffe0002053c8:	00100793          	li	a5,1
ffffffe0002053cc:	08f71663          	bne	a4,a5,ffffffe000205458 <file_open+0x120>
        file->lseek = fat32_lseek;
ffffffe0002053d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002053d4:	fffff717          	auipc	a4,0xfffff
ffffffe0002053d8:	68070713          	addi	a4,a4,1664 # ffffffe000204a54 <fat32_lseek>
ffffffe0002053dc:	02e7b023          	sd	a4,32(a5)
        file->write = fat32_write;
ffffffe0002053e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002053e4:	00000717          	auipc	a4,0x0
ffffffe0002053e8:	9e070713          	addi	a4,a4,-1568 # ffffffe000204dc4 <fat32_write>
ffffffe0002053ec:	02e7b423          	sd	a4,40(a5)
        file->read = fat32_read;
ffffffe0002053f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002053f4:	fffff717          	auipc	a4,0xfffff
ffffffe0002053f8:	77470713          	addi	a4,a4,1908 # ffffffe000204b68 <fat32_read>
ffffffe0002053fc:	02e7b823          	sd	a4,48(a5)
        file->fat32_file = fat32_open_file(path);
ffffffe000205400:	fd843483          	ld	s1,-40(s0)
ffffffe000205404:	fd043503          	ld	a0,-48(s0)
ffffffe000205408:	a90ff0ef          	jal	ffffffe000204698 <fat32_open_file>
ffffffe00020540c:	00050713          	mv	a4,a0
ffffffe000205410:	00058793          	mv	a5,a1
ffffffe000205414:	00e4aa23          	sw	a4,20(s1)
ffffffe000205418:	02075693          	srli	a3,a4,0x20
ffffffe00020541c:	00d4ac23          	sw	a3,24(s1)
ffffffe000205420:	00f4ae23          	sw	a5,28(s1)
        // 检查 fat32_file 是否有效（cluster 为 0 表示未找到文件）
        if (file->fat32_file.cluster == 0) {
ffffffe000205424:	fd843783          	ld	a5,-40(s0)
ffffffe000205428:	0147a783          	lw	a5,20(a5)
ffffffe00020542c:	02079263          	bnez	a5,ffffffe000205450 <file_open+0x118>
            file->opened = 0;
ffffffe000205430:	fd843783          	ld	a5,-40(s0)
ffffffe000205434:	0007a023          	sw	zero,0(a5)
            printk(RED "File not found: %s\n" CLEAR, path);
ffffffe000205438:	fd043583          	ld	a1,-48(s0)
ffffffe00020543c:	00002517          	auipc	a0,0x2
ffffffe000205440:	fb450513          	addi	a0,a0,-76 # ffffffe0002073f0 <lowerxdigits.0+0x50>
ffffffe000205444:	b19fe0ef          	jal	ffffffe000203f5c <printk>
            return -1;
ffffffe000205448:	fff00793          	li	a5,-1
ffffffe00020544c:	0480006f          	j	ffffffe000205494 <file_open+0x15c>
        }
        return 0;
ffffffe000205450:	00000793          	li	a5,0
ffffffe000205454:	0400006f          	j	ffffffe000205494 <file_open+0x15c>
    } else if (file->fs_type == FS_TYPE_EXT2) {
ffffffe000205458:	fd843783          	ld	a5,-40(s0)
ffffffe00020545c:	0107a783          	lw	a5,16(a5)
ffffffe000205460:	00078713          	mv	a4,a5
ffffffe000205464:	00200793          	li	a5,2
ffffffe000205468:	00f71c63          	bne	a4,a5,ffffffe000205480 <file_open+0x148>
        printk(RED "Unsupport ext2\n" CLEAR);
ffffffe00020546c:	00002517          	auipc	a0,0x2
ffffffe000205470:	fa450513          	addi	a0,a0,-92 # ffffffe000207410 <lowerxdigits.0+0x70>
ffffffe000205474:	ae9fe0ef          	jal	ffffffe000203f5c <printk>
        return -1;
ffffffe000205478:	fff00793          	li	a5,-1
ffffffe00020547c:	0180006f          	j	ffffffe000205494 <file_open+0x15c>
    } else {
        printk(RED "Unknown fs type: %s\n" CLEAR, path);
ffffffe000205480:	fd043583          	ld	a1,-48(s0)
ffffffe000205484:	00002517          	auipc	a0,0x2
ffffffe000205488:	fac50513          	addi	a0,a0,-84 # ffffffe000207430 <lowerxdigits.0+0x90>
ffffffe00020548c:	ad1fe0ef          	jal	ffffffe000203f5c <printk>
        return -1;
ffffffe000205490:	fff00793          	li	a5,-1
    }
ffffffe000205494:	00078513          	mv	a0,a5
ffffffe000205498:	03813083          	ld	ra,56(sp)
ffffffe00020549c:	03013403          	ld	s0,48(sp)
ffffffe0002054a0:	02813483          	ld	s1,40(sp)
ffffffe0002054a4:	04010113          	addi	sp,sp,64
ffffffe0002054a8:	00008067          	ret

ffffffe0002054ac <mbr_init>:
#include "fat32.h"

uint8_t mbr_buf[VIRTIO_BLK_SECTOR_SIZE];
struct partition_info partitions[MBR_MAX_PARTITIONS];

void mbr_init() {
ffffffe0002054ac:	fd010113          	addi	sp,sp,-48
ffffffe0002054b0:	02113423          	sd	ra,40(sp)
ffffffe0002054b4:	02813023          	sd	s0,32(sp)
ffffffe0002054b8:	03010413          	addi	s0,sp,48
    virtio_blk_read_sector(0, mbr_buf);
ffffffe0002054bc:	0000c597          	auipc	a1,0xc
ffffffe0002054c0:	16458593          	addi	a1,a1,356 # ffffffe000211620 <mbr_buf>
ffffffe0002054c4:	00000513          	li	a0,0
ffffffe0002054c8:	369000ef          	jal	ffffffe000206030 <virtio_blk_read_sector>
    struct mbr_layout *mbr = (struct mbr_layout *)mbr_buf;
ffffffe0002054cc:	0000c797          	auipc	a5,0xc
ffffffe0002054d0:	15478793          	addi	a5,a5,340 # ffffffe000211620 <mbr_buf>
ffffffe0002054d4:	fef43023          	sd	a5,-32(s0)
    for (int i = 0; i < 4; i++) {
ffffffe0002054d8:	fe042623          	sw	zero,-20(s0)
ffffffe0002054dc:	0d40006f          	j	ffffffe0002055b0 <mbr_init+0x104>
        if (mbr->partition_table[i].type == 0x83) {
ffffffe0002054e0:	fe043703          	ld	a4,-32(s0)
ffffffe0002054e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002054e8:	01b78793          	addi	a5,a5,27
ffffffe0002054ec:	00479793          	slli	a5,a5,0x4
ffffffe0002054f0:	00f707b3          	add	a5,a4,a5
ffffffe0002054f4:	0127c783          	lbu	a5,18(a5)
ffffffe0002054f8:	00078713          	mv	a4,a5
ffffffe0002054fc:	08300793          	li	a5,131
ffffffe000205500:	0af71263          	bne	a4,a5,ffffffe0002055a4 <mbr_init+0xf8>
            uint32_t lba = mbr->partition_table[i].lba_first_sector;
ffffffe000205504:	fe043703          	ld	a4,-32(s0)
ffffffe000205508:	fec42783          	lw	a5,-20(s0)
ffffffe00020550c:	01b78793          	addi	a5,a5,27
ffffffe000205510:	00479793          	slli	a5,a5,0x4
ffffffe000205514:	00f707b3          	add	a5,a4,a5
ffffffe000205518:	0167c703          	lbu	a4,22(a5)
ffffffe00020551c:	0177c683          	lbu	a3,23(a5)
ffffffe000205520:	00869693          	slli	a3,a3,0x8
ffffffe000205524:	00e6e733          	or	a4,a3,a4
ffffffe000205528:	0187c683          	lbu	a3,24(a5)
ffffffe00020552c:	01069693          	slli	a3,a3,0x10
ffffffe000205530:	00e6e733          	or	a4,a3,a4
ffffffe000205534:	0197c783          	lbu	a5,25(a5)
ffffffe000205538:	01879793          	slli	a5,a5,0x18
ffffffe00020553c:	00e7e7b3          	or	a5,a5,a4
ffffffe000205540:	fcf42e23          	sw	a5,-36(s0)
            partition_init(i + 1, lba, mbr->partition_table[i].sector_count);
ffffffe000205544:	fec42783          	lw	a5,-20(s0)
ffffffe000205548:	0017879b          	addiw	a5,a5,1
ffffffe00020554c:	0007851b          	sext.w	a0,a5
ffffffe000205550:	fdc46583          	lwu	a1,-36(s0)
ffffffe000205554:	fe043703          	ld	a4,-32(s0)
ffffffe000205558:	fec42783          	lw	a5,-20(s0)
ffffffe00020555c:	01b78793          	addi	a5,a5,27
ffffffe000205560:	00479793          	slli	a5,a5,0x4
ffffffe000205564:	00f707b3          	add	a5,a4,a5
ffffffe000205568:	01a7c703          	lbu	a4,26(a5)
ffffffe00020556c:	01b7c683          	lbu	a3,27(a5)
ffffffe000205570:	00869693          	slli	a3,a3,0x8
ffffffe000205574:	00e6e733          	or	a4,a3,a4
ffffffe000205578:	01c7c683          	lbu	a3,28(a5)
ffffffe00020557c:	01069693          	slli	a3,a3,0x10
ffffffe000205580:	00e6e733          	or	a4,a3,a4
ffffffe000205584:	01d7c783          	lbu	a5,29(a5)
ffffffe000205588:	01879793          	slli	a5,a5,0x18
ffffffe00020558c:	00e7e7b3          	or	a5,a5,a4
ffffffe000205590:	0007879b          	sext.w	a5,a5
ffffffe000205594:	02079793          	slli	a5,a5,0x20
ffffffe000205598:	0207d793          	srli	a5,a5,0x20
ffffffe00020559c:	00078613          	mv	a2,a5
ffffffe0002055a0:	038000ef          	jal	ffffffe0002055d8 <partition_init>
    for (int i = 0; i < 4; i++) {
ffffffe0002055a4:	fec42783          	lw	a5,-20(s0)
ffffffe0002055a8:	0017879b          	addiw	a5,a5,1
ffffffe0002055ac:	fef42623          	sw	a5,-20(s0)
ffffffe0002055b0:	fec42783          	lw	a5,-20(s0)
ffffffe0002055b4:	0007871b          	sext.w	a4,a5
ffffffe0002055b8:	00300793          	li	a5,3
ffffffe0002055bc:	f2e7d2e3          	bge	a5,a4,ffffffe0002054e0 <mbr_init+0x34>
        }
    }
}
ffffffe0002055c0:	00000013          	nop
ffffffe0002055c4:	00000013          	nop
ffffffe0002055c8:	02813083          	ld	ra,40(sp)
ffffffe0002055cc:	02013403          	ld	s0,32(sp)
ffffffe0002055d0:	03010113          	addi	sp,sp,48
ffffffe0002055d4:	00008067          	ret

ffffffe0002055d8 <partition_init>:

void partition_init(int partion_number, uint64_t start_lba, uint64_t sector_count) {
ffffffe0002055d8:	fd010113          	addi	sp,sp,-48
ffffffe0002055dc:	02113423          	sd	ra,40(sp)
ffffffe0002055e0:	02813023          	sd	s0,32(sp)
ffffffe0002055e4:	03010413          	addi	s0,sp,48
ffffffe0002055e8:	00050793          	mv	a5,a0
ffffffe0002055ec:	feb43023          	sd	a1,-32(s0)
ffffffe0002055f0:	fcc43c23          	sd	a2,-40(s0)
ffffffe0002055f4:	fef42623          	sw	a5,-20(s0)
    if (is_fat32(start_lba)) {
ffffffe0002055f8:	fe043503          	ld	a0,-32(s0)
ffffffe0002055fc:	e8dfe0ef          	jal	ffffffe000204488 <is_fat32>
ffffffe000205600:	00050793          	mv	a5,a0
ffffffe000205604:	02078263          	beqz	a5,ffffffe000205628 <partition_init+0x50>
        fat32_init(start_lba, sector_count);
ffffffe000205608:	fd843583          	ld	a1,-40(s0)
ffffffe00020560c:	fe043503          	ld	a0,-32(s0)
ffffffe000205610:	d95fe0ef          	jal	ffffffe0002043a4 <fat32_init>
        printk("...fat32 partition #%d init done!\n", partion_number);
ffffffe000205614:	fec42783          	lw	a5,-20(s0)
ffffffe000205618:	00078593          	mv	a1,a5
ffffffe00020561c:	00002517          	auipc	a0,0x2
ffffffe000205620:	e3450513          	addi	a0,a0,-460 # ffffffe000207450 <lowerxdigits.0+0xb0>
ffffffe000205624:	939fe0ef          	jal	ffffffe000203f5c <printk>
    }
}
ffffffe000205628:	00000013          	nop
ffffffe00020562c:	02813083          	ld	ra,40(sp)
ffffffe000205630:	02013403          	ld	s0,32(sp)
ffffffe000205634:	03010113          	addi	sp,sp,48
ffffffe000205638:	00008067          	ret

ffffffe00020563c <uart_getchar>:
#include "string.h"

/*
* 用于实现标准输入（键盘输入），把用户输入的字符逐个存入缓冲区
*/
 char uart_getchar() {
ffffffe00020563c:	fd010113          	addi	sp,sp,-48
ffffffe000205640:	02113423          	sd	ra,40(sp)
ffffffe000205644:	02813023          	sd	s0,32(sp)
ffffffe000205648:	03010413          	addi	s0,sp,48
      char ret;
      // 在内核态栈上定义缓冲区，避免地址转换问题
      while (1) {
          // 使用物理地址直接传递
          uint64_t phys_addr = (uint64_t)&ret - PA2VA_OFFSET;
ffffffe00020564c:	fe740713          	addi	a4,s0,-25
ffffffe000205650:	04100793          	li	a5,65
ffffffe000205654:	01f79793          	slli	a5,a5,0x1f
ffffffe000205658:	00f707b3          	add	a5,a4,a5
ffffffe00020565c:	fef43423          	sd	a5,-24(s0)
          struct sbiret sbi_result = sbi_debug_console_read(1, phys_addr, 0);
ffffffe000205660:	00000613          	li	a2,0
ffffffe000205664:	fe843583          	ld	a1,-24(s0)
ffffffe000205668:	00100513          	li	a0,1
ffffffe00020566c:	b21fc0ef          	jal	ffffffe00020218c <sbi_debug_console_read>
ffffffe000205670:	00050713          	mv	a4,a0
ffffffe000205674:	00058793          	mv	a5,a1
ffffffe000205678:	fce43823          	sd	a4,-48(s0)
ffffffe00020567c:	fcf43c23          	sd	a5,-40(s0)
          if (sbi_result.error == 0 && sbi_result.value == 1) {
ffffffe000205680:	fd043783          	ld	a5,-48(s0)
ffffffe000205684:	fc0794e3          	bnez	a5,ffffffe00020564c <uart_getchar+0x10>
ffffffe000205688:	fd843703          	ld	a4,-40(s0)
ffffffe00020568c:	00100793          	li	a5,1
ffffffe000205690:	faf71ee3          	bne	a4,a5,ffffffe00020564c <uart_getchar+0x10>
              break;
          }
      }
      return ret;
ffffffe000205694:	fe744783          	lbu	a5,-25(s0)
  }
ffffffe000205698:	00078513          	mv	a0,a5
ffffffe00020569c:	02813083          	ld	ra,40(sp)
ffffffe0002056a0:	02013403          	ld	s0,32(sp)
ffffffe0002056a4:	03010113          	addi	sp,sp,48
ffffffe0002056a8:	00008067          	ret

ffffffe0002056ac <stdin_read>:

int64_t stdin_read(struct file *file, void *buf, uint64_t len) {
ffffffe0002056ac:	fb010113          	addi	sp,sp,-80
ffffffe0002056b0:	04113423          	sd	ra,72(sp)
ffffffe0002056b4:	04813023          	sd	s0,64(sp)
ffffffe0002056b8:	02913c23          	sd	s1,56(sp)
ffffffe0002056bc:	05010413          	addi	s0,sp,80
ffffffe0002056c0:	fca43423          	sd	a0,-56(s0)
ffffffe0002056c4:	fcb43023          	sd	a1,-64(s0)
ffffffe0002056c8:	fac43c23          	sd	a2,-72(s0)
    // todo: use uart_getchar() to get `len` chars
    for(int i = 0;i < len;i++){
ffffffe0002056cc:	fc042e23          	sw	zero,-36(s0)
ffffffe0002056d0:	0280006f          	j	ffffffe0002056f8 <stdin_read+0x4c>
        ((char*)buf)[i] = uart_getchar(); // 把从串口读取到的一个字符存入buf的第i个字节
ffffffe0002056d4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002056d8:	fc043703          	ld	a4,-64(s0)
ffffffe0002056dc:	00f704b3          	add	s1,a4,a5
ffffffe0002056e0:	f5dff0ef          	jal	ffffffe00020563c <uart_getchar>
ffffffe0002056e4:	00050793          	mv	a5,a0
ffffffe0002056e8:	00f48023          	sb	a5,0(s1)
    for(int i = 0;i < len;i++){
ffffffe0002056ec:	fdc42783          	lw	a5,-36(s0)
ffffffe0002056f0:	0017879b          	addiw	a5,a5,1
ffffffe0002056f4:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002056f8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002056fc:	fb843703          	ld	a4,-72(s0)
ffffffe000205700:	fce7eae3          	bltu	a5,a4,ffffffe0002056d4 <stdin_read+0x28>
    }
    return len;
ffffffe000205704:	fb843783          	ld	a5,-72(s0)
}
ffffffe000205708:	00078513          	mv	a0,a5
ffffffe00020570c:	04813083          	ld	ra,72(sp)
ffffffe000205710:	04013403          	ld	s0,64(sp)
ffffffe000205714:	03813483          	ld	s1,56(sp)
ffffffe000205718:	05010113          	addi	sp,sp,80
ffffffe00020571c:	00008067          	ret

ffffffe000205720 <stdout_write>:

int64_t stdout_write(struct file *file, const void *buf, uint64_t len) {
ffffffe000205720:	fa010113          	addi	sp,sp,-96
ffffffe000205724:	04113c23          	sd	ra,88(sp)
ffffffe000205728:	04813823          	sd	s0,80(sp)
ffffffe00020572c:	04913423          	sd	s1,72(sp)
ffffffe000205730:	06010413          	addi	s0,sp,96
ffffffe000205734:	faa43c23          	sd	a0,-72(s0)
ffffffe000205738:	fab43823          	sd	a1,-80(s0)
ffffffe00020573c:	fac43423          	sd	a2,-88(s0)
ffffffe000205740:	00010693          	mv	a3,sp
ffffffe000205744:	00068493          	mv	s1,a3
    char to_print[len + 1];
ffffffe000205748:	fa843683          	ld	a3,-88(s0)
ffffffe00020574c:	00168693          	addi	a3,a3,1 # 8001 <PGSIZE+0x7001>
ffffffe000205750:	00068613          	mv	a2,a3
ffffffe000205754:	fff60613          	addi	a2,a2,-1 # 10000fff <PHY_SIZE+0x8000fff>
ffffffe000205758:	fcc43823          	sd	a2,-48(s0)
ffffffe00020575c:	00068e13          	mv	t3,a3
ffffffe000205760:	00000e93          	li	t4,0
ffffffe000205764:	03de5613          	srli	a2,t3,0x3d
ffffffe000205768:	003e9893          	slli	a7,t4,0x3
ffffffe00020576c:	011668b3          	or	a7,a2,a7
ffffffe000205770:	003e1813          	slli	a6,t3,0x3
ffffffe000205774:	00068313          	mv	t1,a3
ffffffe000205778:	00000393          	li	t2,0
ffffffe00020577c:	03d35613          	srli	a2,t1,0x3d
ffffffe000205780:	00339793          	slli	a5,t2,0x3
ffffffe000205784:	00f667b3          	or	a5,a2,a5
ffffffe000205788:	00331713          	slli	a4,t1,0x3
ffffffe00020578c:	00f68793          	addi	a5,a3,15
ffffffe000205790:	0047d793          	srli	a5,a5,0x4
ffffffe000205794:	00479793          	slli	a5,a5,0x4
ffffffe000205798:	40f10133          	sub	sp,sp,a5
ffffffe00020579c:	00010793          	mv	a5,sp
ffffffe0002057a0:	00078793          	mv	a5,a5
ffffffe0002057a4:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe0002057a8:	fc042e23          	sw	zero,-36(s0)
ffffffe0002057ac:	0300006f          	j	ffffffe0002057dc <stdout_write+0xbc>
        to_print[i] = ((const char *)buf)[i];
ffffffe0002057b0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002057b4:	fb043703          	ld	a4,-80(s0)
ffffffe0002057b8:	00f707b3          	add	a5,a4,a5
ffffffe0002057bc:	0007c703          	lbu	a4,0(a5)
ffffffe0002057c0:	fc843683          	ld	a3,-56(s0)
ffffffe0002057c4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002057c8:	00f687b3          	add	a5,a3,a5
ffffffe0002057cc:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe0002057d0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002057d4:	0017879b          	addiw	a5,a5,1
ffffffe0002057d8:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002057dc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002057e0:	fa843703          	ld	a4,-88(s0)
ffffffe0002057e4:	fce7e6e3          	bltu	a5,a4,ffffffe0002057b0 <stdout_write+0x90>
    }
    to_print[len] = 0;
ffffffe0002057e8:	fc843703          	ld	a4,-56(s0)
ffffffe0002057ec:	fa843783          	ld	a5,-88(s0)
ffffffe0002057f0:	00f707b3          	add	a5,a4,a5
ffffffe0002057f4:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002057f8:	fc843503          	ld	a0,-56(s0)
ffffffe0002057fc:	f60fe0ef          	jal	ffffffe000203f5c <printk>
ffffffe000205800:	00050793          	mv	a5,a0
ffffffe000205804:	00048113          	mv	sp,s1
}
ffffffe000205808:	00078513          	mv	a0,a5
ffffffe00020580c:	fa040113          	addi	sp,s0,-96
ffffffe000205810:	05813083          	ld	ra,88(sp)
ffffffe000205814:	05013403          	ld	s0,80(sp)
ffffffe000205818:	04813483          	ld	s1,72(sp)
ffffffe00020581c:	06010113          	addi	sp,sp,96
ffffffe000205820:	00008067          	ret

ffffffe000205824 <stderr_write>:

int64_t stderr_write(struct file *file, const void *buf, uint64_t len) {
ffffffe000205824:	fa010113          	addi	sp,sp,-96
ffffffe000205828:	04113c23          	sd	ra,88(sp)
ffffffe00020582c:	04813823          	sd	s0,80(sp)
ffffffe000205830:	04913423          	sd	s1,72(sp)
ffffffe000205834:	06010413          	addi	s0,sp,96
ffffffe000205838:	faa43c23          	sd	a0,-72(s0)
ffffffe00020583c:	fab43823          	sd	a1,-80(s0)
ffffffe000205840:	fac43423          	sd	a2,-88(s0)
ffffffe000205844:	00010693          	mv	a3,sp
ffffffe000205848:	00068493          	mv	s1,a3
    char to_print[len+1];
ffffffe00020584c:	fa843683          	ld	a3,-88(s0)
ffffffe000205850:	00168693          	addi	a3,a3,1
ffffffe000205854:	00068613          	mv	a2,a3
ffffffe000205858:	fff60613          	addi	a2,a2,-1
ffffffe00020585c:	fcc43823          	sd	a2,-48(s0)
ffffffe000205860:	00068e13          	mv	t3,a3
ffffffe000205864:	00000e93          	li	t4,0
ffffffe000205868:	03de5613          	srli	a2,t3,0x3d
ffffffe00020586c:	003e9893          	slli	a7,t4,0x3
ffffffe000205870:	011668b3          	or	a7,a2,a7
ffffffe000205874:	003e1813          	slli	a6,t3,0x3
ffffffe000205878:	00068313          	mv	t1,a3
ffffffe00020587c:	00000393          	li	t2,0
ffffffe000205880:	03d35613          	srli	a2,t1,0x3d
ffffffe000205884:	00339793          	slli	a5,t2,0x3
ffffffe000205888:	00f667b3          	or	a5,a2,a5
ffffffe00020588c:	00331713          	slli	a4,t1,0x3
ffffffe000205890:	00f68793          	addi	a5,a3,15
ffffffe000205894:	0047d793          	srli	a5,a5,0x4
ffffffe000205898:	00479793          	slli	a5,a5,0x4
ffffffe00020589c:	40f10133          	sub	sp,sp,a5
ffffffe0002058a0:	00010793          	mv	a5,sp
ffffffe0002058a4:	00078793          	mv	a5,a5
ffffffe0002058a8:	fcf43423          	sd	a5,-56(s0)
    for(int i = 0;i < len;i++){
ffffffe0002058ac:	fc042e23          	sw	zero,-36(s0)
ffffffe0002058b0:	0300006f          	j	ffffffe0002058e0 <stderr_write+0xbc>
        to_print[i] = ((const char*)buf)[i];
ffffffe0002058b4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002058b8:	fb043703          	ld	a4,-80(s0)
ffffffe0002058bc:	00f707b3          	add	a5,a4,a5
ffffffe0002058c0:	0007c703          	lbu	a4,0(a5)
ffffffe0002058c4:	fc843683          	ld	a3,-56(s0)
ffffffe0002058c8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002058cc:	00f687b3          	add	a5,a3,a5
ffffffe0002058d0:	00e78023          	sb	a4,0(a5)
    for(int i = 0;i < len;i++){
ffffffe0002058d4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002058d8:	0017879b          	addiw	a5,a5,1
ffffffe0002058dc:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002058e0:	fdc42783          	lw	a5,-36(s0)
ffffffe0002058e4:	fa843703          	ld	a4,-88(s0)
ffffffe0002058e8:	fce7e6e3          	bltu	a5,a4,ffffffe0002058b4 <stderr_write+0x90>
    }
    to_print[len] = 0;
ffffffe0002058ec:	fc843703          	ld	a4,-56(s0)
ffffffe0002058f0:	fa843783          	ld	a5,-88(s0)
ffffffe0002058f4:	00f707b3          	add	a5,a4,a5
ffffffe0002058f8:	00078023          	sb	zero,0(a5)
    return printk(to_print);
ffffffe0002058fc:	fc843503          	ld	a0,-56(s0)
ffffffe000205900:	e5cfe0ef          	jal	ffffffe000203f5c <printk>
ffffffe000205904:	00050793          	mv	a5,a0
ffffffe000205908:	00048113          	mv	sp,s1
}
ffffffe00020590c:	00078513          	mv	a0,a5
ffffffe000205910:	fa040113          	addi	sp,s0,-96
ffffffe000205914:	05813083          	ld	ra,88(sp)
ffffffe000205918:	05013403          	ld	s0,80(sp)
ffffffe00020591c:	04813483          	ld	s1,72(sp)
ffffffe000205920:	06010113          	addi	sp,sp,96
ffffffe000205924:	00008067          	ret

ffffffe000205928 <in32>:

void virtio_dev_init() {
    for (int i = 0; i < VIRTIO_COUNT; i++) {
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
        virtio_dev_test(io_to_virt(addr));
    }
ffffffe000205928:	fd010113          	addi	sp,sp,-48
ffffffe00020592c:	02813423          	sd	s0,40(sp)
ffffffe000205930:	03010413          	addi	s0,sp,48
ffffffe000205934:	fca43c23          	sd	a0,-40(s0)

    if (virtio_blk_regs) {
ffffffe000205938:	fd843783          	ld	a5,-40(s0)
ffffffe00020593c:	0007a783          	lw	a5,0(a5)
ffffffe000205940:	fef42623          	sw	a5,-20(s0)
        virtio_blk_init();
    }
ffffffe000205944:	fec42783          	lw	a5,-20(s0)
ffffffe000205948:	00078513          	mv	a0,a5
ffffffe00020594c:	02813403          	ld	s0,40(sp)
ffffffe000205950:	03010113          	addi	sp,sp,48
ffffffe000205954:	00008067          	ret

ffffffe000205958 <memory_barrier>:
ffffffe000205958:	ff010113          	addi	sp,sp,-16
ffffffe00020595c:	00813423          	sd	s0,8(sp)
ffffffe000205960:	01010413          	addi	s0,sp,16
ffffffe000205964:	0330000f          	fence	rw,rw
ffffffe000205968:	00000013          	nop
ffffffe00020596c:	00813403          	ld	s0,8(sp)
ffffffe000205970:	01010113          	addi	sp,sp,16
ffffffe000205974:	00008067          	ret

ffffffe000205978 <io_to_virt>:
ffffffe000205978:	fe010113          	addi	sp,sp,-32
ffffffe00020597c:	00813c23          	sd	s0,24(sp)
ffffffe000205980:	02010413          	addi	s0,sp,32
ffffffe000205984:	fea43423          	sd	a0,-24(s0)
ffffffe000205988:	fe843703          	ld	a4,-24(s0)
ffffffe00020598c:	ff900793          	li	a5,-7
ffffffe000205990:	02379793          	slli	a5,a5,0x23
ffffffe000205994:	00f707b3          	add	a5,a4,a5
ffffffe000205998:	00078513          	mv	a0,a5
ffffffe00020599c:	01813403          	ld	s0,24(sp)
ffffffe0002059a0:	02010113          	addi	sp,sp,32
ffffffe0002059a4:	00008067          	ret

ffffffe0002059a8 <virtio_blk_driver_init>:
void virtio_blk_driver_init() {
ffffffe0002059a8:	ff010113          	addi	sp,sp,-16
ffffffe0002059ac:	00113423          	sd	ra,8(sp)
ffffffe0002059b0:	00813023          	sd	s0,0(sp)
ffffffe0002059b4:	01010413          	addi	s0,sp,16
    virtio_blk_regs->Status = 0;
ffffffe0002059b8:	00008797          	auipc	a5,0x8
ffffffe0002059bc:	66878793          	addi	a5,a5,1640 # ffffffe00020e020 <virtio_blk_regs>
ffffffe0002059c0:	0007b783          	ld	a5,0(a5)
ffffffe0002059c4:	0607a823          	sw	zero,112(a5)
    virtio_blk_regs->Status |= DEVICE_ACKNOWLEDGE;
ffffffe0002059c8:	00008797          	auipc	a5,0x8
ffffffe0002059cc:	65878793          	addi	a5,a5,1624 # ffffffe00020e020 <virtio_blk_regs>
ffffffe0002059d0:	0007b783          	ld	a5,0(a5)
ffffffe0002059d4:	0707a783          	lw	a5,112(a5)
ffffffe0002059d8:	0007871b          	sext.w	a4,a5
ffffffe0002059dc:	00008797          	auipc	a5,0x8
ffffffe0002059e0:	64478793          	addi	a5,a5,1604 # ffffffe00020e020 <virtio_blk_regs>
ffffffe0002059e4:	0007b783          	ld	a5,0(a5)
ffffffe0002059e8:	00176713          	ori	a4,a4,1
ffffffe0002059ec:	0007071b          	sext.w	a4,a4
ffffffe0002059f0:	06e7a823          	sw	a4,112(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER;
ffffffe0002059f4:	00008797          	auipc	a5,0x8
ffffffe0002059f8:	62c78793          	addi	a5,a5,1580 # ffffffe00020e020 <virtio_blk_regs>
ffffffe0002059fc:	0007b783          	ld	a5,0(a5)
ffffffe000205a00:	0707a783          	lw	a5,112(a5)
ffffffe000205a04:	0007871b          	sext.w	a4,a5
ffffffe000205a08:	00008797          	auipc	a5,0x8
ffffffe000205a0c:	61878793          	addi	a5,a5,1560 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a10:	0007b783          	ld	a5,0(a5)
ffffffe000205a14:	00276713          	ori	a4,a4,2
ffffffe000205a18:	0007071b          	sext.w	a4,a4
ffffffe000205a1c:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe000205a20:	f39ff0ef          	jal	ffffffe000205958 <memory_barrier>
}
ffffffe000205a24:	00000013          	nop
ffffffe000205a28:	00813083          	ld	ra,8(sp)
ffffffe000205a2c:	00013403          	ld	s0,0(sp)
ffffffe000205a30:	01010113          	addi	sp,sp,16
ffffffe000205a34:	00008067          	ret

ffffffe000205a38 <virtio_blk_feature_init>:
void virtio_blk_feature_init() {
ffffffe000205a38:	ff010113          	addi	sp,sp,-16
ffffffe000205a3c:	00113423          	sd	ra,8(sp)
ffffffe000205a40:	00813023          	sd	s0,0(sp)
ffffffe000205a44:	01010413          	addi	s0,sp,16
    virtio_blk_regs->DeviceFeaturesSel = 0;
ffffffe000205a48:	00008797          	auipc	a5,0x8
ffffffe000205a4c:	5d878793          	addi	a5,a5,1496 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a50:	0007b783          	ld	a5,0(a5)
ffffffe000205a54:	0007aa23          	sw	zero,20(a5)
    virtio_blk_regs->DeviceFeaturesSel = 1;
ffffffe000205a58:	00008797          	auipc	a5,0x8
ffffffe000205a5c:	5c878793          	addi	a5,a5,1480 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a60:	0007b783          	ld	a5,0(a5)
ffffffe000205a64:	00100713          	li	a4,1
ffffffe000205a68:	00e7aa23          	sw	a4,20(a5)
    virtio_blk_regs->DriverFeaturesSel = 0;
ffffffe000205a6c:	00008797          	auipc	a5,0x8
ffffffe000205a70:	5b478793          	addi	a5,a5,1460 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a74:	0007b783          	ld	a5,0(a5)
ffffffe000205a78:	0207a223          	sw	zero,36(a5)
    virtio_blk_regs->DriverFeatures = 0x30000200;
ffffffe000205a7c:	00008797          	auipc	a5,0x8
ffffffe000205a80:	5a478793          	addi	a5,a5,1444 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a84:	0007b783          	ld	a5,0(a5)
ffffffe000205a88:	30000737          	lui	a4,0x30000
ffffffe000205a8c:	20070713          	addi	a4,a4,512 # 30000200 <PHY_SIZE+0x28000200>
ffffffe000205a90:	02e7a023          	sw	a4,32(a5)
    virtio_blk_regs->DriverFeaturesSel = 1;
ffffffe000205a94:	00008797          	auipc	a5,0x8
ffffffe000205a98:	58c78793          	addi	a5,a5,1420 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205a9c:	0007b783          	ld	a5,0(a5)
ffffffe000205aa0:	00100713          	li	a4,1
ffffffe000205aa4:	02e7a223          	sw	a4,36(a5)
    virtio_blk_regs->DriverFeatures = 0x0;
ffffffe000205aa8:	00008797          	auipc	a5,0x8
ffffffe000205aac:	57878793          	addi	a5,a5,1400 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205ab0:	0007b783          	ld	a5,0(a5)
ffffffe000205ab4:	0207a023          	sw	zero,32(a5)
    virtio_blk_regs->Status |= DEVICE_FEATURES_OK;
ffffffe000205ab8:	00008797          	auipc	a5,0x8
ffffffe000205abc:	56878793          	addi	a5,a5,1384 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205ac0:	0007b783          	ld	a5,0(a5)
ffffffe000205ac4:	0707a783          	lw	a5,112(a5)
ffffffe000205ac8:	0007871b          	sext.w	a4,a5
ffffffe000205acc:	00008797          	auipc	a5,0x8
ffffffe000205ad0:	55478793          	addi	a5,a5,1364 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205ad4:	0007b783          	ld	a5,0(a5)
ffffffe000205ad8:	00876713          	ori	a4,a4,8
ffffffe000205adc:	0007071b          	sext.w	a4,a4
ffffffe000205ae0:	06e7a823          	sw	a4,112(a5)
    memory_barrier();
ffffffe000205ae4:	e75ff0ef          	jal	ffffffe000205958 <memory_barrier>
}
ffffffe000205ae8:	00000013          	nop
ffffffe000205aec:	00813083          	ld	ra,8(sp)
ffffffe000205af0:	00013403          	ld	s0,0(sp)
ffffffe000205af4:	01010113          	addi	sp,sp,16
ffffffe000205af8:	00008067          	ret

ffffffe000205afc <virtio_blk_queue_init>:
void virtio_blk_queue_init() {
ffffffe000205afc:	fc010113          	addi	sp,sp,-64
ffffffe000205b00:	02113c23          	sd	ra,56(sp)
ffffffe000205b04:	02813823          	sd	s0,48(sp)
ffffffe000205b08:	04010413          	addi	s0,sp,64
    virtio_blk_ring.num = VIRTIO_QUEUE_SIZE;
ffffffe000205b0c:	0000c797          	auipc	a5,0xc
ffffffe000205b10:	d4478793          	addi	a5,a5,-700 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205b14:	01000713          	li	a4,16
ffffffe000205b18:	00e79023          	sh	a4,0(a5)
    uint64_t size_of_descs = VIRTIO_QUEUE_SIZE * sizeof(struct virtio_desc);
ffffffe000205b1c:	10000793          	li	a5,256
ffffffe000205b20:	fef43023          	sd	a5,-32(s0)
    uint64_t size_of_avail = sizeof(struct virtio_avail);
ffffffe000205b24:	02600793          	li	a5,38
ffffffe000205b28:	fcf43c23          	sd	a5,-40(s0)
    uint64_t size_of_used = sizeof(struct virtio_used);
ffffffe000205b2c:	08800793          	li	a5,136
ffffffe000205b30:	fcf43823          	sd	a5,-48(s0)
    uint64_t pages = alloc_pages(3);
ffffffe000205b34:	00300513          	li	a0,3
ffffffe000205b38:	eedfa0ef          	jal	ffffffe000200a24 <alloc_pages>
ffffffe000205b3c:	00050793          	mv	a5,a0
ffffffe000205b40:	fcf43423          	sd	a5,-56(s0)
    virtio_blk_ring.desc = (struct virtio_desc*)(pages);
ffffffe000205b44:	fc843703          	ld	a4,-56(s0)
ffffffe000205b48:	0000c797          	auipc	a5,0xc
ffffffe000205b4c:	d0878793          	addi	a5,a5,-760 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205b50:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.avail = (struct virtio_avail*)(pages + PGSIZE);
ffffffe000205b54:	fc843703          	ld	a4,-56(s0)
ffffffe000205b58:	000017b7          	lui	a5,0x1
ffffffe000205b5c:	00f707b3          	add	a5,a4,a5
ffffffe000205b60:	00078713          	mv	a4,a5
ffffffe000205b64:	0000c797          	auipc	a5,0xc
ffffffe000205b68:	cec78793          	addi	a5,a5,-788 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205b6c:	00e7b823          	sd	a4,16(a5)
    virtio_blk_ring.used = (struct virtio_used*)(pages + 2*PGSIZE);
ffffffe000205b70:	fc843703          	ld	a4,-56(s0)
ffffffe000205b74:	000027b7          	lui	a5,0x2
ffffffe000205b78:	00f707b3          	add	a5,a4,a5
ffffffe000205b7c:	00078713          	mv	a4,a5
ffffffe000205b80:	0000c797          	auipc	a5,0xc
ffffffe000205b84:	cd078793          	addi	a5,a5,-816 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205b88:	00e7bc23          	sd	a4,24(a5)
    virtio_blk_ring.avail->flags = VIRTQ_AVAIL_F_NO_INTERRUPT;
ffffffe000205b8c:	0000c797          	auipc	a5,0xc
ffffffe000205b90:	cc478793          	addi	a5,a5,-828 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205b94:	0107b783          	ld	a5,16(a5)
ffffffe000205b98:	00100713          	li	a4,1
ffffffe000205b9c:	00e79023          	sh	a4,0(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000205ba0:	00100793          	li	a5,1
ffffffe000205ba4:	fef42623          	sw	a5,-20(s0)
ffffffe000205ba8:	03c0006f          	j	ffffffe000205be4 <virtio_blk_queue_init+0xe8>
        virtio_blk_ring.desc[i - 1].next = i;
ffffffe000205bac:	0000c797          	auipc	a5,0xc
ffffffe000205bb0:	ca478793          	addi	a5,a5,-860 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205bb4:	0087b703          	ld	a4,8(a5)
ffffffe000205bb8:	fec42783          	lw	a5,-20(s0)
ffffffe000205bbc:	00479793          	slli	a5,a5,0x4
ffffffe000205bc0:	ff078793          	addi	a5,a5,-16
ffffffe000205bc4:	00f707b3          	add	a5,a4,a5
ffffffe000205bc8:	fec42703          	lw	a4,-20(s0)
ffffffe000205bcc:	03071713          	slli	a4,a4,0x30
ffffffe000205bd0:	03075713          	srli	a4,a4,0x30
ffffffe000205bd4:	00e79723          	sh	a4,14(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000205bd8:	fec42783          	lw	a5,-20(s0)
ffffffe000205bdc:	0017879b          	addiw	a5,a5,1
ffffffe000205be0:	fef42623          	sw	a5,-20(s0)
ffffffe000205be4:	fec42783          	lw	a5,-20(s0)
ffffffe000205be8:	0007871b          	sext.w	a4,a5
ffffffe000205bec:	00f00793          	li	a5,15
ffffffe000205bf0:	fae7dee3          	bge	a5,a4,ffffffe000205bac <virtio_blk_queue_init+0xb0>
    virtio_blk_regs->QueueSel = 0;
ffffffe000205bf4:	00008797          	auipc	a5,0x8
ffffffe000205bf8:	42c78793          	addi	a5,a5,1068 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205bfc:	0007b783          	ld	a5,0(a5)
ffffffe000205c00:	0207a823          	sw	zero,48(a5)
    virtio_blk_regs->QueueNum = VIRTIO_QUEUE_SIZE;
ffffffe000205c04:	00008797          	auipc	a5,0x8
ffffffe000205c08:	41c78793          	addi	a5,a5,1052 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205c0c:	0007b783          	ld	a5,0(a5)
ffffffe000205c10:	01000713          	li	a4,16
ffffffe000205c14:	02e7ac23          	sw	a4,56(a5)
    virtio_blk_regs->QueueAvailLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.avail);
ffffffe000205c18:	0000c797          	auipc	a5,0xc
ffffffe000205c1c:	c3878793          	addi	a5,a5,-968 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205c20:	0107b783          	ld	a5,16(a5)
ffffffe000205c24:	0007869b          	sext.w	a3,a5
ffffffe000205c28:	00008797          	auipc	a5,0x8
ffffffe000205c2c:	3f878793          	addi	a5,a5,1016 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205c30:	0007b783          	ld	a5,0(a5)
ffffffe000205c34:	80000737          	lui	a4,0x80000
ffffffe000205c38:	00e6873b          	addw	a4,a3,a4
ffffffe000205c3c:	0007071b          	sext.w	a4,a4
ffffffe000205c40:	08e7a823          	sw	a4,144(a5)
    virtio_blk_regs->QueueAvailHigh = virt_to_phys((uint64_t)virtio_blk_ring.avail) >> 32;
ffffffe000205c44:	0000c797          	auipc	a5,0xc
ffffffe000205c48:	c0c78793          	addi	a5,a5,-1012 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205c4c:	0107b783          	ld	a5,16(a5)
ffffffe000205c50:	00078713          	mv	a4,a5
ffffffe000205c54:	04100793          	li	a5,65
ffffffe000205c58:	01f79793          	slli	a5,a5,0x1f
ffffffe000205c5c:	00f707b3          	add	a5,a4,a5
ffffffe000205c60:	0207d713          	srli	a4,a5,0x20
ffffffe000205c64:	00008797          	auipc	a5,0x8
ffffffe000205c68:	3bc78793          	addi	a5,a5,956 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205c6c:	0007b783          	ld	a5,0(a5)
ffffffe000205c70:	0007071b          	sext.w	a4,a4
ffffffe000205c74:	08e7aa23          	sw	a4,148(a5)
    virtio_blk_regs->QueueDescLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.desc);
ffffffe000205c78:	0000c797          	auipc	a5,0xc
ffffffe000205c7c:	bd878793          	addi	a5,a5,-1064 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205c80:	0087b783          	ld	a5,8(a5)
ffffffe000205c84:	0007869b          	sext.w	a3,a5
ffffffe000205c88:	00008797          	auipc	a5,0x8
ffffffe000205c8c:	39878793          	addi	a5,a5,920 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205c90:	0007b783          	ld	a5,0(a5)
ffffffe000205c94:	80000737          	lui	a4,0x80000
ffffffe000205c98:	00e6873b          	addw	a4,a3,a4
ffffffe000205c9c:	0007071b          	sext.w	a4,a4
ffffffe000205ca0:	08e7a023          	sw	a4,128(a5)
    virtio_blk_regs->QueueDescHigh = virt_to_phys((uint64_t)virtio_blk_ring.desc) >> 32;
ffffffe000205ca4:	0000c797          	auipc	a5,0xc
ffffffe000205ca8:	bac78793          	addi	a5,a5,-1108 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205cac:	0087b783          	ld	a5,8(a5)
ffffffe000205cb0:	00078713          	mv	a4,a5
ffffffe000205cb4:	04100793          	li	a5,65
ffffffe000205cb8:	01f79793          	slli	a5,a5,0x1f
ffffffe000205cbc:	00f707b3          	add	a5,a4,a5
ffffffe000205cc0:	0207d713          	srli	a4,a5,0x20
ffffffe000205cc4:	00008797          	auipc	a5,0x8
ffffffe000205cc8:	35c78793          	addi	a5,a5,860 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205ccc:	0007b783          	ld	a5,0(a5)
ffffffe000205cd0:	0007071b          	sext.w	a4,a4
ffffffe000205cd4:	08e7a223          	sw	a4,132(a5)
    virtio_blk_regs->QueueUsedLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.used);
ffffffe000205cd8:	0000c797          	auipc	a5,0xc
ffffffe000205cdc:	b7878793          	addi	a5,a5,-1160 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ce0:	0187b783          	ld	a5,24(a5)
ffffffe000205ce4:	0007869b          	sext.w	a3,a5
ffffffe000205ce8:	00008797          	auipc	a5,0x8
ffffffe000205cec:	33878793          	addi	a5,a5,824 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205cf0:	0007b783          	ld	a5,0(a5)
ffffffe000205cf4:	80000737          	lui	a4,0x80000
ffffffe000205cf8:	00e6873b          	addw	a4,a3,a4
ffffffe000205cfc:	0007071b          	sext.w	a4,a4
ffffffe000205d00:	0ae7a023          	sw	a4,160(a5)
    virtio_blk_regs->QueueUsedHigh = virt_to_phys((uint64_t)virtio_blk_ring.used) >> 32;
ffffffe000205d04:	0000c797          	auipc	a5,0xc
ffffffe000205d08:	b4c78793          	addi	a5,a5,-1204 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205d0c:	0187b783          	ld	a5,24(a5)
ffffffe000205d10:	00078713          	mv	a4,a5
ffffffe000205d14:	04100793          	li	a5,65
ffffffe000205d18:	01f79793          	slli	a5,a5,0x1f
ffffffe000205d1c:	00f707b3          	add	a5,a4,a5
ffffffe000205d20:	0207d713          	srli	a4,a5,0x20
ffffffe000205d24:	00008797          	auipc	a5,0x8
ffffffe000205d28:	2fc78793          	addi	a5,a5,764 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205d2c:	0007b783          	ld	a5,0(a5)
ffffffe000205d30:	0007071b          	sext.w	a4,a4
ffffffe000205d34:	0ae7a223          	sw	a4,164(a5)
    memory_barrier();
ffffffe000205d38:	c21ff0ef          	jal	ffffffe000205958 <memory_barrier>
    virtio_blk_regs->QueueReady = 1;
ffffffe000205d3c:	00008797          	auipc	a5,0x8
ffffffe000205d40:	2e478793          	addi	a5,a5,740 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205d44:	0007b783          	ld	a5,0(a5)
ffffffe000205d48:	00100713          	li	a4,1
ffffffe000205d4c:	04e7a223          	sw	a4,68(a5)
    memory_barrier();
ffffffe000205d50:	c09ff0ef          	jal	ffffffe000205958 <memory_barrier>
}
ffffffe000205d54:	00000013          	nop
ffffffe000205d58:	03813083          	ld	ra,56(sp)
ffffffe000205d5c:	03013403          	ld	s0,48(sp)
ffffffe000205d60:	04010113          	addi	sp,sp,64
ffffffe000205d64:	00008067          	ret

ffffffe000205d68 <virtio_blk_config_init>:
void virtio_blk_config_init() {
ffffffe000205d68:	fe010113          	addi	sp,sp,-32
ffffffe000205d6c:	00813c23          	sd	s0,24(sp)
ffffffe000205d70:	02010413          	addi	s0,sp,32
    volatile struct virtio_blk_config *config = (struct virtio_blk_config*)(&virtio_blk_regs->Config);
ffffffe000205d74:	00008797          	auipc	a5,0x8
ffffffe000205d78:	2ac78793          	addi	a5,a5,684 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205d7c:	0007b783          	ld	a5,0(a5)
ffffffe000205d80:	10078793          	addi	a5,a5,256
ffffffe000205d84:	fef43423          	sd	a5,-24(s0)
    uint64_t capacity = ((uint64_t)config->capacity_hi << 32) | config->capacity_lo;
ffffffe000205d88:	fe843783          	ld	a5,-24(s0)
ffffffe000205d8c:	0047a783          	lw	a5,4(a5)
ffffffe000205d90:	0007879b          	sext.w	a5,a5
ffffffe000205d94:	02079793          	slli	a5,a5,0x20
ffffffe000205d98:	0207d793          	srli	a5,a5,0x20
ffffffe000205d9c:	02079713          	slli	a4,a5,0x20
ffffffe000205da0:	fe843783          	ld	a5,-24(s0)
ffffffe000205da4:	0007a783          	lw	a5,0(a5)
ffffffe000205da8:	0007879b          	sext.w	a5,a5
ffffffe000205dac:	02079793          	slli	a5,a5,0x20
ffffffe000205db0:	0207d793          	srli	a5,a5,0x20
ffffffe000205db4:	00f767b3          	or	a5,a4,a5
ffffffe000205db8:	fef43023          	sd	a5,-32(s0)
}
ffffffe000205dbc:	00000013          	nop
ffffffe000205dc0:	01813403          	ld	s0,24(sp)
ffffffe000205dc4:	02010113          	addi	sp,sp,32
ffffffe000205dc8:	00008067          	ret

ffffffe000205dcc <virtio_blk_cmd>:
void virtio_blk_cmd(uint32_t type, uint32_t sector, void* buf) {
ffffffe000205dcc:	fe010113          	addi	sp,sp,-32
ffffffe000205dd0:	00113c23          	sd	ra,24(sp)
ffffffe000205dd4:	00813823          	sd	s0,16(sp)
ffffffe000205dd8:	02010413          	addi	s0,sp,32
ffffffe000205ddc:	00050793          	mv	a5,a0
ffffffe000205de0:	00058713          	mv	a4,a1
ffffffe000205de4:	fec43023          	sd	a2,-32(s0)
ffffffe000205de8:	fef42623          	sw	a5,-20(s0)
ffffffe000205dec:	00070793          	mv	a5,a4
ffffffe000205df0:	fef42423          	sw	a5,-24(s0)
	virtio_blk_req.type = type;
ffffffe000205df4:	0000c797          	auipc	a5,0xc
ffffffe000205df8:	a7c78793          	addi	a5,a5,-1412 # ffffffe000211870 <virtio_blk_req>
ffffffe000205dfc:	fec42703          	lw	a4,-20(s0)
ffffffe000205e00:	00e7a023          	sw	a4,0(a5)
    virtio_blk_req.sector = sector;
ffffffe000205e04:	fe846703          	lwu	a4,-24(s0)
ffffffe000205e08:	0000c797          	auipc	a5,0xc
ffffffe000205e0c:	a6878793          	addi	a5,a5,-1432 # ffffffe000211870 <virtio_blk_req>
ffffffe000205e10:	00e7b423          	sd	a4,8(a5)
    virtio_blk_ring.desc[0].addr = virt_to_phys((uint64_t)&virtio_blk_req);
ffffffe000205e14:	0000c697          	auipc	a3,0xc
ffffffe000205e18:	a5c68693          	addi	a3,a3,-1444 # ffffffe000211870 <virtio_blk_req>
ffffffe000205e1c:	0000c797          	auipc	a5,0xc
ffffffe000205e20:	a3478793          	addi	a5,a5,-1484 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205e24:	0087b783          	ld	a5,8(a5)
ffffffe000205e28:	04100713          	li	a4,65
ffffffe000205e2c:	01f71713          	slli	a4,a4,0x1f
ffffffe000205e30:	00e68733          	add	a4,a3,a4
ffffffe000205e34:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[0].len = sizeof(struct virtio_blk_req);
ffffffe000205e38:	0000c797          	auipc	a5,0xc
ffffffe000205e3c:	a1878793          	addi	a5,a5,-1512 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205e40:	0087b783          	ld	a5,8(a5)
ffffffe000205e44:	01000713          	li	a4,16
ffffffe000205e48:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[0].flags = VIRTQ_DESC_F_NEXT;
ffffffe000205e4c:	0000c797          	auipc	a5,0xc
ffffffe000205e50:	a0478793          	addi	a5,a5,-1532 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205e54:	0087b783          	ld	a5,8(a5)
ffffffe000205e58:	00100713          	li	a4,1
ffffffe000205e5c:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[0].next = 1;
ffffffe000205e60:	0000c797          	auipc	a5,0xc
ffffffe000205e64:	9f078793          	addi	a5,a5,-1552 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205e68:	0087b783          	ld	a5,8(a5)
ffffffe000205e6c:	00100713          	li	a4,1
ffffffe000205e70:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[1].addr = virt_to_phys((uint64_t)buf);
ffffffe000205e74:	fe043683          	ld	a3,-32(s0)
ffffffe000205e78:	0000c797          	auipc	a5,0xc
ffffffe000205e7c:	9d878793          	addi	a5,a5,-1576 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205e80:	0087b783          	ld	a5,8(a5)
ffffffe000205e84:	01078793          	addi	a5,a5,16
ffffffe000205e88:	04100713          	li	a4,65
ffffffe000205e8c:	01f71713          	slli	a4,a4,0x1f
ffffffe000205e90:	00e68733          	add	a4,a3,a4
ffffffe000205e94:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[1].len = VIRTIO_BLK_SECTOR_SIZE;
ffffffe000205e98:	0000c797          	auipc	a5,0xc
ffffffe000205e9c:	9b878793          	addi	a5,a5,-1608 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ea0:	0087b783          	ld	a5,8(a5)
ffffffe000205ea4:	01078793          	addi	a5,a5,16
ffffffe000205ea8:	20000713          	li	a4,512
ffffffe000205eac:	00e7a423          	sw	a4,8(a5)
    if (type == VIRTIO_BLK_T_IN) {
ffffffe000205eb0:	fec42783          	lw	a5,-20(s0)
ffffffe000205eb4:	0007879b          	sext.w	a5,a5
ffffffe000205eb8:	02079063          	bnez	a5,ffffffe000205ed8 <virtio_blk_cmd+0x10c>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_WRITE | VIRTQ_DESC_F_NEXT; 
ffffffe000205ebc:	0000c797          	auipc	a5,0xc
ffffffe000205ec0:	99478793          	addi	a5,a5,-1644 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ec4:	0087b783          	ld	a5,8(a5)
ffffffe000205ec8:	01078793          	addi	a5,a5,16
ffffffe000205ecc:	00300713          	li	a4,3
ffffffe000205ed0:	00e79623          	sh	a4,12(a5)
ffffffe000205ed4:	01c0006f          	j	ffffffe000205ef0 <virtio_blk_cmd+0x124>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_NEXT;
ffffffe000205ed8:	0000c797          	auipc	a5,0xc
ffffffe000205edc:	97878793          	addi	a5,a5,-1672 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ee0:	0087b783          	ld	a5,8(a5)
ffffffe000205ee4:	01078793          	addi	a5,a5,16
ffffffe000205ee8:	00100713          	li	a4,1
ffffffe000205eec:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[1].next = 2;
ffffffe000205ef0:	0000c797          	auipc	a5,0xc
ffffffe000205ef4:	96078793          	addi	a5,a5,-1696 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ef8:	0087b783          	ld	a5,8(a5)
ffffffe000205efc:	01078793          	addi	a5,a5,16
ffffffe000205f00:	00200713          	li	a4,2
ffffffe000205f04:	00e79723          	sh	a4,14(a5)
    virtio_blk_ring.desc[2].addr = virt_to_phys((uint64_t)&virtio_blk_status);
ffffffe000205f08:	00008697          	auipc	a3,0x8
ffffffe000205f0c:	12868693          	addi	a3,a3,296 # ffffffe00020e030 <virtio_blk_status>
ffffffe000205f10:	0000c797          	auipc	a5,0xc
ffffffe000205f14:	94078793          	addi	a5,a5,-1728 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205f18:	0087b783          	ld	a5,8(a5)
ffffffe000205f1c:	02078793          	addi	a5,a5,32
ffffffe000205f20:	04100713          	li	a4,65
ffffffe000205f24:	01f71713          	slli	a4,a4,0x1f
ffffffe000205f28:	00e68733          	add	a4,a3,a4
ffffffe000205f2c:	00e7b023          	sd	a4,0(a5)
    virtio_blk_ring.desc[2].len = sizeof(virtio_blk_status);
ffffffe000205f30:	0000c797          	auipc	a5,0xc
ffffffe000205f34:	92078793          	addi	a5,a5,-1760 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205f38:	0087b783          	ld	a5,8(a5)
ffffffe000205f3c:	02078793          	addi	a5,a5,32
ffffffe000205f40:	00100713          	li	a4,1
ffffffe000205f44:	00e7a423          	sw	a4,8(a5)
    virtio_blk_ring.desc[2].flags = VIRTQ_DESC_F_WRITE;
ffffffe000205f48:	0000c797          	auipc	a5,0xc
ffffffe000205f4c:	90878793          	addi	a5,a5,-1784 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205f50:	0087b783          	ld	a5,8(a5)
ffffffe000205f54:	02078793          	addi	a5,a5,32
ffffffe000205f58:	00200713          	li	a4,2
ffffffe000205f5c:	00e79623          	sh	a4,12(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER_OK;
ffffffe000205f60:	00008797          	auipc	a5,0x8
ffffffe000205f64:	0c078793          	addi	a5,a5,192 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205f68:	0007b783          	ld	a5,0(a5)
ffffffe000205f6c:	0707a783          	lw	a5,112(a5)
ffffffe000205f70:	0007871b          	sext.w	a4,a5
ffffffe000205f74:	00008797          	auipc	a5,0x8
ffffffe000205f78:	0ac78793          	addi	a5,a5,172 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000205f7c:	0007b783          	ld	a5,0(a5)
ffffffe000205f80:	00476713          	ori	a4,a4,4
ffffffe000205f84:	0007071b          	sext.w	a4,a4
ffffffe000205f88:	06e7a823          	sw	a4,112(a5)
    virtio_blk_ring.avail->ring[(virtio_blk_ring.avail->idx + 1) % VIRTIO_QUEUE_SIZE] = 0;
ffffffe000205f8c:	0000c797          	auipc	a5,0xc
ffffffe000205f90:	8c478793          	addi	a5,a5,-1852 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205f94:	0107b683          	ld	a3,16(a5)
ffffffe000205f98:	0000c797          	auipc	a5,0xc
ffffffe000205f9c:	8b878793          	addi	a5,a5,-1864 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205fa0:	0107b783          	ld	a5,16(a5)
ffffffe000205fa4:	0027d783          	lhu	a5,2(a5)
ffffffe000205fa8:	0007879b          	sext.w	a5,a5
ffffffe000205fac:	0017879b          	addiw	a5,a5,1
ffffffe000205fb0:	0007879b          	sext.w	a5,a5
ffffffe000205fb4:	00078713          	mv	a4,a5
ffffffe000205fb8:	41f7579b          	sraiw	a5,a4,0x1f
ffffffe000205fbc:	01c7d79b          	srliw	a5,a5,0x1c
ffffffe000205fc0:	00f7073b          	addw	a4,a4,a5
ffffffe000205fc4:	00f77713          	andi	a4,a4,15
ffffffe000205fc8:	40f707bb          	subw	a5,a4,a5
ffffffe000205fcc:	0007879b          	sext.w	a5,a5
ffffffe000205fd0:	00179793          	slli	a5,a5,0x1
ffffffe000205fd4:	00f687b3          	add	a5,a3,a5
ffffffe000205fd8:	00079223          	sh	zero,4(a5)
    virtio_blk_ring.avail->idx += 1;
ffffffe000205fdc:	0000c797          	auipc	a5,0xc
ffffffe000205fe0:	87478793          	addi	a5,a5,-1932 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205fe4:	0107b783          	ld	a5,16(a5)
ffffffe000205fe8:	0027d703          	lhu	a4,2(a5)
ffffffe000205fec:	0000c797          	auipc	a5,0xc
ffffffe000205ff0:	86478793          	addi	a5,a5,-1948 # ffffffe000211850 <virtio_blk_ring>
ffffffe000205ff4:	0107b783          	ld	a5,16(a5)
ffffffe000205ff8:	0017071b          	addiw	a4,a4,1 # ffffffff80000001 <VM_END+0x80000001>
ffffffe000205ffc:	03071713          	slli	a4,a4,0x30
ffffffe000206000:	03075713          	srli	a4,a4,0x30
ffffffe000206004:	00e79123          	sh	a4,2(a5)
    virtio_blk_regs->QueueNotify = 0;
ffffffe000206008:	00008797          	auipc	a5,0x8
ffffffe00020600c:	01878793          	addi	a5,a5,24 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000206010:	0007b783          	ld	a5,0(a5)
ffffffe000206014:	0407a823          	sw	zero,80(a5)
    memory_barrier();
ffffffe000206018:	941ff0ef          	jal	ffffffe000205958 <memory_barrier>
}
ffffffe00020601c:	00000013          	nop
ffffffe000206020:	01813083          	ld	ra,24(sp)
ffffffe000206024:	01013403          	ld	s0,16(sp)
ffffffe000206028:	02010113          	addi	sp,sp,32
ffffffe00020602c:	00008067          	ret

ffffffe000206030 <virtio_blk_read_sector>:
void virtio_blk_read_sector(uint64_t sector, void *buf) {
ffffffe000206030:	fd010113          	addi	sp,sp,-48
ffffffe000206034:	02113423          	sd	ra,40(sp)
ffffffe000206038:	02813023          	sd	s0,32(sp)
ffffffe00020603c:	03010413          	addi	s0,sp,48
ffffffe000206040:	fca43c23          	sd	a0,-40(s0)
ffffffe000206044:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe000206048:	0000c797          	auipc	a5,0xc
ffffffe00020604c:	80878793          	addi	a5,a5,-2040 # ffffffe000211850 <virtio_blk_ring>
ffffffe000206050:	0187b783          	ld	a5,24(a5)
ffffffe000206054:	0027d783          	lhu	a5,2(a5)
ffffffe000206058:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_IN, sector, buf);
ffffffe00020605c:	fd843783          	ld	a5,-40(s0)
ffffffe000206060:	0007879b          	sext.w	a5,a5
ffffffe000206064:	fd043603          	ld	a2,-48(s0)
ffffffe000206068:	00078593          	mv	a1,a5
ffffffe00020606c:	00000513          	li	a0,0
ffffffe000206070:	d5dff0ef          	jal	ffffffe000205dcc <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe000206074:	0000b797          	auipc	a5,0xb
ffffffe000206078:	7dc78793          	addi	a5,a5,2012 # ffffffe000211850 <virtio_blk_ring>
ffffffe00020607c:	0187b783          	ld	a5,24(a5)
ffffffe000206080:	0027d783          	lhu	a5,2(a5)
ffffffe000206084:	00078713          	mv	a4,a5
ffffffe000206088:	fe843783          	ld	a5,-24(s0)
ffffffe00020608c:	00e79463          	bne	a5,a4,ffffffe000206094 <virtio_blk_read_sector+0x64>
ffffffe000206090:	fe5ff06f          	j	ffffffe000206074 <virtio_blk_read_sector+0x44>
            break;
ffffffe000206094:	00000013          	nop
}
ffffffe000206098:	00000013          	nop
ffffffe00020609c:	02813083          	ld	ra,40(sp)
ffffffe0002060a0:	02013403          	ld	s0,32(sp)
ffffffe0002060a4:	03010113          	addi	sp,sp,48
ffffffe0002060a8:	00008067          	ret

ffffffe0002060ac <virtio_blk_write_sector>:
void virtio_blk_write_sector(uint64_t sector, const void *buf) {
ffffffe0002060ac:	fd010113          	addi	sp,sp,-48
ffffffe0002060b0:	02113423          	sd	ra,40(sp)
ffffffe0002060b4:	02813023          	sd	s0,32(sp)
ffffffe0002060b8:	03010413          	addi	s0,sp,48
ffffffe0002060bc:	fca43c23          	sd	a0,-40(s0)
ffffffe0002060c0:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe0002060c4:	0000b797          	auipc	a5,0xb
ffffffe0002060c8:	78c78793          	addi	a5,a5,1932 # ffffffe000211850 <virtio_blk_ring>
ffffffe0002060cc:	0187b783          	ld	a5,24(a5)
ffffffe0002060d0:	0027d783          	lhu	a5,2(a5)
ffffffe0002060d4:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_OUT, sector, (void*)buf);
ffffffe0002060d8:	fd843783          	ld	a5,-40(s0)
ffffffe0002060dc:	0007879b          	sext.w	a5,a5
ffffffe0002060e0:	fd043603          	ld	a2,-48(s0)
ffffffe0002060e4:	00078593          	mv	a1,a5
ffffffe0002060e8:	00100513          	li	a0,1
ffffffe0002060ec:	ce1ff0ef          	jal	ffffffe000205dcc <virtio_blk_cmd>
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe0002060f0:	0000b797          	auipc	a5,0xb
ffffffe0002060f4:	76078793          	addi	a5,a5,1888 # ffffffe000211850 <virtio_blk_ring>
ffffffe0002060f8:	0187b783          	ld	a5,24(a5)
ffffffe0002060fc:	0027d783          	lhu	a5,2(a5)
ffffffe000206100:	00078713          	mv	a4,a5
ffffffe000206104:	fe843783          	ld	a5,-24(s0)
ffffffe000206108:	00e79463          	bne	a5,a4,ffffffe000206110 <virtio_blk_write_sector+0x64>
ffffffe00020610c:	fe5ff06f          	j	ffffffe0002060f0 <virtio_blk_write_sector+0x44>
            break;
ffffffe000206110:	00000013          	nop
}
ffffffe000206114:	00000013          	nop
ffffffe000206118:	02813083          	ld	ra,40(sp)
ffffffe00020611c:	02013403          	ld	s0,32(sp)
ffffffe000206120:	03010113          	addi	sp,sp,48
ffffffe000206124:	00008067          	ret

ffffffe000206128 <virtio_blk_init>:
void virtio_blk_init() {
ffffffe000206128:	de010113          	addi	sp,sp,-544
ffffffe00020612c:	20113c23          	sd	ra,536(sp)
ffffffe000206130:	20813823          	sd	s0,528(sp)
ffffffe000206134:	22010413          	addi	s0,sp,544
    virtio_blk_driver_init();
ffffffe000206138:	871ff0ef          	jal	ffffffe0002059a8 <virtio_blk_driver_init>
    virtio_blk_feature_init();
ffffffe00020613c:	8fdff0ef          	jal	ffffffe000205a38 <virtio_blk_feature_init>
    virtio_blk_config_init();
ffffffe000206140:	c29ff0ef          	jal	ffffffe000205d68 <virtio_blk_config_init>
    virtio_blk_queue_init();
ffffffe000206144:	9b9ff0ef          	jal	ffffffe000205afc <virtio_blk_queue_init>
    virtio_blk_read_sector(0, buf);
ffffffe000206148:	df040793          	addi	a5,s0,-528
ffffffe00020614c:	00078593          	mv	a1,a5
ffffffe000206150:	00000513          	li	a0,0
ffffffe000206154:	eddff0ef          	jal	ffffffe000206030 <virtio_blk_read_sector>
    boot_signature[0] = buf[510];
ffffffe000206158:	fee44783          	lbu	a5,-18(s0)
ffffffe00020615c:	def40423          	sb	a5,-536(s0)
    boot_signature[1] = buf[511];
ffffffe000206160:	fef44783          	lbu	a5,-17(s0)
ffffffe000206164:	def404a3          	sb	a5,-535(s0)
    if (boot_signature[0] != 0x55 || boot_signature[1] != 0xaa) {
ffffffe000206168:	de844783          	lbu	a5,-536(s0)
ffffffe00020616c:	00078713          	mv	a4,a5
ffffffe000206170:	05500793          	li	a5,85
ffffffe000206174:	00f71a63          	bne	a4,a5,ffffffe000206188 <virtio_blk_init+0x60>
ffffffe000206178:	de944783          	lbu	a5,-535(s0)
ffffffe00020617c:	00078713          	mv	a4,a5
ffffffe000206180:	0aa00793          	li	a5,170
ffffffe000206184:	02f70663          	beq	a4,a5,ffffffe0002061b0 <virtio_blk_init+0x88>
        Err("[S] mbr boot signature not found!");
ffffffe000206188:	00001697          	auipc	a3,0x1
ffffffe00020618c:	36068693          	addi	a3,a3,864 # ffffffe0002074e8 <__func__.0>
ffffffe000206190:	08a00613          	li	a2,138
ffffffe000206194:	00001597          	auipc	a1,0x1
ffffffe000206198:	2e458593          	addi	a1,a1,740 # ffffffe000207478 <lowerxdigits.0+0xd8>
ffffffe00020619c:	00001517          	auipc	a0,0x1
ffffffe0002061a0:	2ec50513          	addi	a0,a0,748 # ffffffe000207488 <lowerxdigits.0+0xe8>
ffffffe0002061a4:	db9fd0ef          	jal	ffffffe000203f5c <printk>
ffffffe0002061a8:	00000013          	nop
ffffffe0002061ac:	ffdff06f          	j	ffffffe0002061a8 <virtio_blk_init+0x80>
    printk("...virtio_blk_init done!\n");
ffffffe0002061b0:	00001517          	auipc	a0,0x1
ffffffe0002061b4:	31850513          	addi	a0,a0,792 # ffffffe0002074c8 <lowerxdigits.0+0x128>
ffffffe0002061b8:	da5fd0ef          	jal	ffffffe000203f5c <printk>
}
ffffffe0002061bc:	00000013          	nop
ffffffe0002061c0:	21813083          	ld	ra,536(sp)
ffffffe0002061c4:	21013403          	ld	s0,528(sp)
ffffffe0002061c8:	22010113          	addi	sp,sp,544
ffffffe0002061cc:	00008067          	ret

ffffffe0002061d0 <virtio_dev_test>:
int virtio_dev_test(uint64_t virtio_addr) {
ffffffe0002061d0:	fd010113          	addi	sp,sp,-48
ffffffe0002061d4:	02113423          	sd	ra,40(sp)
ffffffe0002061d8:	02813023          	sd	s0,32(sp)
ffffffe0002061dc:	03010413          	addi	s0,sp,48
ffffffe0002061e0:	fca43c23          	sd	a0,-40(s0)
    void *virtio_space = (char*)(virtio_addr);
ffffffe0002061e4:	fd843783          	ld	a5,-40(s0)
ffffffe0002061e8:	fef43423          	sd	a5,-24(s0)
    struct virtio_regs *virtio_header = virtio_space;
ffffffe0002061ec:	fe843783          	ld	a5,-24(s0)
ffffffe0002061f0:	fef43023          	sd	a5,-32(s0)
    if (in32(&virtio_header->DeviceID) == ID_VIRTIO_BLK) {
ffffffe0002061f4:	fe043783          	ld	a5,-32(s0)
ffffffe0002061f8:	00878793          	addi	a5,a5,8
ffffffe0002061fc:	00078513          	mv	a0,a5
ffffffe000206200:	f28ff0ef          	jal	ffffffe000205928 <in32>
ffffffe000206204:	00050793          	mv	a5,a0
ffffffe000206208:	0007879b          	sext.w	a5,a5
ffffffe00020620c:	00078713          	mv	a4,a5
ffffffe000206210:	00200793          	li	a5,2
ffffffe000206214:	00f71a63          	bne	a4,a5,ffffffe000206228 <virtio_dev_test+0x58>
        virtio_blk_regs = virtio_space;
ffffffe000206218:	00008797          	auipc	a5,0x8
ffffffe00020621c:	e0878793          	addi	a5,a5,-504 # ffffffe00020e020 <virtio_blk_regs>
ffffffe000206220:	fe843703          	ld	a4,-24(s0)
ffffffe000206224:	00e7b023          	sd	a4,0(a5)
    return 0;
ffffffe000206228:	00000793          	li	a5,0
}
ffffffe00020622c:	00078513          	mv	a0,a5
ffffffe000206230:	02813083          	ld	ra,40(sp)
ffffffe000206234:	02013403          	ld	s0,32(sp)
ffffffe000206238:	03010113          	addi	sp,sp,48
ffffffe00020623c:	00008067          	ret

ffffffe000206240 <virtio_dev_init>:
void virtio_dev_init() {
ffffffe000206240:	fe010113          	addi	sp,sp,-32
ffffffe000206244:	00113c23          	sd	ra,24(sp)
ffffffe000206248:	00813823          	sd	s0,16(sp)
ffffffe00020624c:	02010413          	addi	s0,sp,32
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe000206250:	fe042623          	sw	zero,-20(s0)
ffffffe000206254:	0480006f          	j	ffffffe00020629c <virtio_dev_init+0x5c>
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe000206258:	fec42783          	lw	a5,-20(s0)
ffffffe00020625c:	00078713          	mv	a4,a5
ffffffe000206260:	000107b7          	lui	a5,0x10
ffffffe000206264:	0017879b          	addiw	a5,a5,1 # 10001 <PGSIZE+0xf001>
ffffffe000206268:	00f707bb          	addw	a5,a4,a5
ffffffe00020626c:	0007879b          	sext.w	a5,a5
ffffffe000206270:	00c7979b          	slliw	a5,a5,0xc
ffffffe000206274:	0007879b          	sext.w	a5,a5
ffffffe000206278:	fef43023          	sd	a5,-32(s0)
        virtio_dev_test(io_to_virt(addr));
ffffffe00020627c:	fe043503          	ld	a0,-32(s0)
ffffffe000206280:	ef8ff0ef          	jal	ffffffe000205978 <io_to_virt>
ffffffe000206284:	00050793          	mv	a5,a0
ffffffe000206288:	00078513          	mv	a0,a5
ffffffe00020628c:	f45ff0ef          	jal	ffffffe0002061d0 <virtio_dev_test>
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe000206290:	fec42783          	lw	a5,-20(s0)
ffffffe000206294:	0017879b          	addiw	a5,a5,1
ffffffe000206298:	fef42623          	sw	a5,-20(s0)
ffffffe00020629c:	fec42783          	lw	a5,-20(s0)
ffffffe0002062a0:	0007871b          	sext.w	a4,a5
ffffffe0002062a4:	00700793          	li	a5,7
ffffffe0002062a8:	fae7d8e3          	bge	a5,a4,ffffffe000206258 <virtio_dev_init+0x18>
    if (virtio_blk_regs) {
ffffffe0002062ac:	00008797          	auipc	a5,0x8
ffffffe0002062b0:	d7478793          	addi	a5,a5,-652 # ffffffe00020e020 <virtio_blk_regs>
ffffffe0002062b4:	0007b783          	ld	a5,0(a5)
ffffffe0002062b8:	00078463          	beqz	a5,ffffffe0002062c0 <virtio_dev_init+0x80>
        virtio_blk_init();
ffffffe0002062bc:	e6dff0ef          	jal	ffffffe000206128 <virtio_blk_init>
ffffffe0002062c0:	00000013          	nop
ffffffe0002062c4:	01813083          	ld	ra,24(sp)
ffffffe0002062c8:	01013403          	ld	s0,16(sp)
ffffffe0002062cc:	02010113          	addi	sp,sp,32
ffffffe0002062d0:	00008067          	ret
