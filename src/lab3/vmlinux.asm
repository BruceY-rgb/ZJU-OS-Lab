
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
ffffffe000200000:	00006117          	auipc	sp,0x6
ffffffe000200004:	00010113          	mv	sp,sp
    call setup_vm
ffffffe000200008:	7ed000ef          	jal	ffffffe000200ff4 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>
    call mm_init
ffffffe000200010:	52c000ef          	jal	ffffffe00020053c <mm_init>

    call setup_vm_final
ffffffe000200014:	2cc010ef          	jal	ffffffe0002012e0 <setup_vm_final>

    
    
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
ffffffe000200044:	439000ef          	jal	ffffffe000200c7c <sbi_set_timer>

    # 开启S态下的中断响应
    li t0, 1<<1
ffffffe000200048:	00200293          	li	t0,2
    csrs sstatus, t0 # 按位或，只修改sstatus[SIE]
ffffffe00020004c:	1002a073          	csrs	sstatus,t0

    call task_init
ffffffe000200050:	530000ef          	jal	ffffffe000200580 <task_init>
    j start_kernel # 无条件跳转到内核启动函数start_kernel
ffffffe000200054:	3d00106f          	j	ffffffe000201424 <start_kernel>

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
ffffffe000200088:	00007397          	auipc	t2,0x7
ffffffe00020008c:	f7838393          	addi	t2,t2,-136 # ffffffe000207000 <early_pgtbl>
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
    .extern dummy
    .globl __switch_to
_traps:

    # 为保存寄存器预留栈空间
    addi sp, sp, -256
ffffffe0002000b0:	f0010113          	addi	sp,sp,-256 # ffffffe000205f00 <_sbss+0xf00>
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
ffffffe0002000b4:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
ffffffe0002000b8:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
ffffffe0002000bc:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
ffffffe0002000c0:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
ffffffe0002000c4:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
ffffffe0002000c8:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
ffffffe0002000cc:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
ffffffe0002000d0:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
ffffffe0002000d4:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
ffffffe0002000d8:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
ffffffe0002000dc:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
ffffffe0002000e0:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
ffffffe0002000e4:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
ffffffe0002000e8:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
ffffffe0002000ec:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
ffffffe0002000f0:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
ffffffe0002000f4:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
ffffffe0002000f8:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
ffffffe0002000fc:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
ffffffe000200100:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
ffffffe000200104:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
ffffffe000200108:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
ffffffe00020010c:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
ffffffe000200110:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
ffffffe000200114:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
ffffffe000200118:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
ffffffe00020011c:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
ffffffe000200120:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
ffffffe000200124:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
ffffffe000200128:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
ffffffe00020012c:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
ffffffe000200130:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
ffffffe000200134:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0
ffffffe000200138:	00028513          	mv	a0,t0
    mv a1, t1
ffffffe00020013c:	00030593          	mv	a1,t1
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
ffffffe000200140:	615000ef          	jal	ffffffe000200f54 <trap_handler>

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
ffffffe000200144:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
ffffffe000200148:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
ffffffe00020014c:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
ffffffe000200150:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
ffffffe000200154:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
ffffffe000200158:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
ffffffe00020015c:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
ffffffe000200160:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
ffffffe000200164:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
ffffffe000200168:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
ffffffe00020016c:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
ffffffe000200170:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
ffffffe000200174:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
ffffffe000200178:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
ffffffe00020017c:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
ffffffe000200180:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
ffffffe000200184:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
ffffffe000200188:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
ffffffe00020018c:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
ffffffe000200190:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
ffffffe000200194:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
ffffffe000200198:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
ffffffe00020019c:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
ffffffe0002001a0:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
ffffffe0002001a4:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
ffffffe0002001a8:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
ffffffe0002001ac:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
ffffffe0002001b0:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
ffffffe0002001b4:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
ffffffe0002001b8:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
ffffffe0002001bc:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
ffffffe0002001c0:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
ffffffe0002001c4:	10010113          	addi	sp,sp,256
    
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    

    sret
ffffffe0002001c8:	10200073          	sret

ffffffe0002001cc <__dummy>:

    .global __dummy
__dummy:
    la t1, dummy
ffffffe0002001cc:	00000317          	auipc	t1,0x0
ffffffe0002001d0:	5b430313          	addi	t1,t1,1460 # ffffffe000200780 <dummy>
    csrw sepc , t1
ffffffe0002001d4:	14131073          	csrw	sepc,t1

    sret # CPU跳转到sepc指向的地址(即dummy函数)
ffffffe0002001d8:	10200073          	sret

ffffffe0002001dc <__switch_to>:

#    ret # 跳转到ra指向的地址

__switch_to:
    # save state to prev process
    sd ra, 32(a0)
ffffffe0002001dc:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
ffffffe0002001e0:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
ffffffe0002001e4:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
ffffffe0002001e8:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
ffffffe0002001ec:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
ffffffe0002001f0:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
ffffffe0002001f4:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
ffffffe0002001f8:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
ffffffe0002001fc:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
ffffffe000200200:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
ffffffe000200204:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
ffffffe000200208:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
ffffffe00020020c:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
ffffffe000200210:	09b53423          	sd	s11,136(a0)

    # restore state from next process
    ld ra, 32(a1)
ffffffe000200214:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
ffffffe000200218:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
ffffffe00020021c:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
ffffffe000200220:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
ffffffe000200224:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
ffffffe000200228:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
ffffffe00020022c:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
ffffffe000200230:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
ffffffe000200234:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
ffffffe000200238:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
ffffffe00020023c:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
ffffffe000200240:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
ffffffe000200244:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
ffffffe000200248:	0885bd83          	ld	s11,136(a1)

ffffffe00020024c:	00008067          	ret

ffffffe000200250 <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 1000000;

uint64_t get_cycles() {
ffffffe000200250:	fe010113          	addi	sp,sp,-32
ffffffe000200254:	00813c23          	sd	s0,24(sp)
ffffffe000200258:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
ffffffe00020025c:	c01027f3          	rdtime	a5
ffffffe000200260:	fef43423          	sd	a5,-24(s0)
    return t;
ffffffe000200264:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200268:	00078513          	mv	a0,a5
ffffffe00020026c:	01813403          	ld	s0,24(sp)
ffffffe000200270:	02010113          	addi	sp,sp,32
ffffffe000200274:	00008067          	ret

ffffffe000200278 <clock_set_next_event>:

void clock_set_next_event() {
ffffffe000200278:	fe010113          	addi	sp,sp,-32
ffffffe00020027c:	00113c23          	sd	ra,24(sp)
ffffffe000200280:	00813823          	sd	s0,16(sp)
ffffffe000200284:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
ffffffe000200288:	fc9ff0ef          	jal	ffffffe000200250 <get_cycles>
ffffffe00020028c:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
ffffffe000200290:	00004797          	auipc	a5,0x4
ffffffe000200294:	d7078793          	addi	a5,a5,-656 # ffffffe000204000 <TIMECLOCK>
ffffffe000200298:	0007b783          	ld	a5,0(a5)
ffffffe00020029c:	fe843703          	ld	a4,-24(s0)
ffffffe0002002a0:	00f707b3          	add	a5,a4,a5
ffffffe0002002a4:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
ffffffe0002002a8:	fe043503          	ld	a0,-32(s0)
ffffffe0002002ac:	1d1000ef          	jal	ffffffe000200c7c <sbi_set_timer>
ffffffe0002002b0:	00000013          	nop
ffffffe0002002b4:	01813083          	ld	ra,24(sp)
ffffffe0002002b8:	01013403          	ld	s0,16(sp)
ffffffe0002002bc:	02010113          	addi	sp,sp,32
ffffffe0002002c0:	00008067          	ret

ffffffe0002002c4 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
ffffffe0002002c4:	fe010113          	addi	sp,sp,-32
ffffffe0002002c8:	00113c23          	sd	ra,24(sp)
ffffffe0002002cc:	00813823          	sd	s0,16(sp)
ffffffe0002002d0:	02010413          	addi	s0,sp,32
ffffffe0002002d4:	fea43423          	sd	a0,-24(s0)
ffffffe0002002d8:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
ffffffe0002002dc:	fe043603          	ld	a2,-32(s0)
ffffffe0002002e0:	fe843583          	ld	a1,-24(s0)
ffffffe0002002e4:	00003517          	auipc	a0,0x3
ffffffe0002002e8:	d1c50513          	addi	a0,a0,-740 # ffffffe000203000 <_srodata>
ffffffe0002002ec:	038020ef          	jal	ffffffe000202324 <printk>
}
ffffffe0002002f0:	00000013          	nop
ffffffe0002002f4:	01813083          	ld	ra,24(sp)
ffffffe0002002f8:	01013403          	ld	s0,16(sp)
ffffffe0002002fc:	02010113          	addi	sp,sp,32
ffffffe000200300:	00008067          	ret

ffffffe000200304 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
ffffffe000200304:	fd010113          	addi	sp,sp,-48
ffffffe000200308:	02113423          	sd	ra,40(sp)
ffffffe00020030c:	02813023          	sd	s0,32(sp)
ffffffe000200310:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
ffffffe000200314:	105027f3          	csrr	a5,stvec
ffffffe000200318:	00078093          	mv	ra,a5
ffffffe00020031c:	00008793          	mv	a5,ra
ffffffe000200320:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
ffffffe000200324:	104027f3          	csrr	a5,sie
ffffffe000200328:	00078093          	mv	ra,a5
ffffffe00020032c:	00008793          	mv	a5,ra
ffffffe000200330:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
ffffffe000200334:	100027f3          	csrr	a5,sstatus
ffffffe000200338:	00078093          	mv	ra,a5
ffffffe00020033c:	00008793          	mv	a5,ra
ffffffe000200340:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
ffffffe000200344:	fe843583          	ld	a1,-24(s0)
ffffffe000200348:	00003517          	auipc	a0,0x3
ffffffe00020034c:	cc850513          	addi	a0,a0,-824 # ffffffe000203010 <_srodata+0x10>
ffffffe000200350:	f75ff0ef          	jal	ffffffe0002002c4 <print_hex64>
    print_hex64("sie", siev);
ffffffe000200354:	fe043583          	ld	a1,-32(s0)
ffffffe000200358:	00003517          	auipc	a0,0x3
ffffffe00020035c:	cc050513          	addi	a0,a0,-832 # ffffffe000203018 <_srodata+0x18>
ffffffe000200360:	f65ff0ef          	jal	ffffffe0002002c4 <print_hex64>
    print_hex64("sstatus", sst);
ffffffe000200364:	fd843583          	ld	a1,-40(s0)
ffffffe000200368:	00003517          	auipc	a0,0x3
ffffffe00020036c:	cb850513          	addi	a0,a0,-840 # ffffffe000203020 <_srodata+0x20>
ffffffe000200370:	f55ff0ef          	jal	ffffffe0002002c4 <print_hex64>
}
ffffffe000200374:	00000013          	nop
ffffffe000200378:	02813083          	ld	ra,40(sp)
ffffffe00020037c:	02013403          	ld	s0,32(sp)
ffffffe000200380:	03010113          	addi	sp,sp,48
ffffffe000200384:	00008067          	ret

ffffffe000200388 <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
ffffffe000200388:	fd010113          	addi	sp,sp,-48
ffffffe00020038c:	02113423          	sd	ra,40(sp)
ffffffe000200390:	02813023          	sd	s0,32(sp)
ffffffe000200394:	03010413          	addi	s0,sp,48
ffffffe000200398:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
ffffffe00020039c:	fd843783          	ld	a5,-40(s0)
ffffffe0002003a0:	fef43423          	sd	a5,-24(s0)
ffffffe0002003a4:	fe843783          	ld	a5,-24(s0)
ffffffe0002003a8:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
ffffffe0002003ac:	140027f3          	csrr	a5,sscratch
ffffffe0002003b0:	00078093          	mv	ra,a5
ffffffe0002003b4:	00008793          	mv	a5,ra
ffffffe0002003b8:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
ffffffe0002003bc:	fe043603          	ld	a2,-32(s0)
ffffffe0002003c0:	fd843583          	ld	a1,-40(s0)
ffffffe0002003c4:	00003517          	auipc	a0,0x3
ffffffe0002003c8:	c6450513          	addi	a0,a0,-924 # ffffffe000203028 <_srodata+0x28>
ffffffe0002003cc:	759010ef          	jal	ffffffe000202324 <printk>
}
ffffffe0002003d0:	00000013          	nop
ffffffe0002003d4:	02813083          	ld	ra,40(sp)
ffffffe0002003d8:	02013403          	ld	s0,32(sp)
ffffffe0002003dc:	03010113          	addi	sp,sp,48
ffffffe0002003e0:	00008067          	ret

ffffffe0002003e4 <kalloc>:

struct {
    struct run *freelist;
} kmem;

void *kalloc() {
ffffffe0002003e4:	fe010113          	addi	sp,sp,-32
ffffffe0002003e8:	00113c23          	sd	ra,24(sp)
ffffffe0002003ec:	00813823          	sd	s0,16(sp)
ffffffe0002003f0:	02010413          	addi	s0,sp,32
    struct run *r;

    r = kmem.freelist;
ffffffe0002003f4:	00006797          	auipc	a5,0x6
ffffffe0002003f8:	c0c78793          	addi	a5,a5,-1012 # ffffffe000206000 <kmem>
ffffffe0002003fc:	0007b783          	ld	a5,0(a5)
ffffffe000200400:	fef43423          	sd	a5,-24(s0)
    kmem.freelist = r->next;
ffffffe000200404:	fe843783          	ld	a5,-24(s0)
ffffffe000200408:	0007b703          	ld	a4,0(a5)
ffffffe00020040c:	00006797          	auipc	a5,0x6
ffffffe000200410:	bf478793          	addi	a5,a5,-1036 # ffffffe000206000 <kmem>
ffffffe000200414:	00e7b023          	sd	a4,0(a5)
    
    memset((void *)r, 0x0, PGSIZE);
ffffffe000200418:	00001637          	lui	a2,0x1
ffffffe00020041c:	00000593          	li	a1,0
ffffffe000200420:	fe843503          	ld	a0,-24(s0)
ffffffe000200424:	020020ef          	jal	ffffffe000202444 <memset>
    return (void *)r;
ffffffe000200428:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020042c:	00078513          	mv	a0,a5
ffffffe000200430:	01813083          	ld	ra,24(sp)
ffffffe000200434:	01013403          	ld	s0,16(sp)
ffffffe000200438:	02010113          	addi	sp,sp,32
ffffffe00020043c:	00008067          	ret

ffffffe000200440 <kfree>:

void kfree(void *addr) {
ffffffe000200440:	fd010113          	addi	sp,sp,-48
ffffffe000200444:	02113423          	sd	ra,40(sp)
ffffffe000200448:	02813023          	sd	s0,32(sp)
ffffffe00020044c:	03010413          	addi	s0,sp,48
ffffffe000200450:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // PGSIZE align 
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
ffffffe000200454:	fd843783          	ld	a5,-40(s0)
ffffffe000200458:	00078693          	mv	a3,a5
ffffffe00020045c:	fd840793          	addi	a5,s0,-40
ffffffe000200460:	fffff737          	lui	a4,0xfffff
ffffffe000200464:	00e6f733          	and	a4,a3,a4
ffffffe000200468:	00e7b023          	sd	a4,0(a5)

    memset(addr, 0x0, (uint64_t)PGSIZE);
ffffffe00020046c:	fd843783          	ld	a5,-40(s0)
ffffffe000200470:	00001637          	lui	a2,0x1
ffffffe000200474:	00000593          	li	a1,0
ffffffe000200478:	00078513          	mv	a0,a5
ffffffe00020047c:	7c9010ef          	jal	ffffffe000202444 <memset>

    r = (struct run *)addr;
ffffffe000200480:	fd843783          	ld	a5,-40(s0)
ffffffe000200484:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
ffffffe000200488:	00006797          	auipc	a5,0x6
ffffffe00020048c:	b7878793          	addi	a5,a5,-1160 # ffffffe000206000 <kmem>
ffffffe000200490:	0007b703          	ld	a4,0(a5)
ffffffe000200494:	fe843783          	ld	a5,-24(s0)
ffffffe000200498:	00e7b023          	sd	a4,0(a5)
    kmem.freelist = r;
ffffffe00020049c:	00006797          	auipc	a5,0x6
ffffffe0002004a0:	b6478793          	addi	a5,a5,-1180 # ffffffe000206000 <kmem>
ffffffe0002004a4:	fe843703          	ld	a4,-24(s0)
ffffffe0002004a8:	00e7b023          	sd	a4,0(a5)

    return;
ffffffe0002004ac:	00000013          	nop
}
ffffffe0002004b0:	02813083          	ld	ra,40(sp)
ffffffe0002004b4:	02013403          	ld	s0,32(sp)
ffffffe0002004b8:	03010113          	addi	sp,sp,48
ffffffe0002004bc:	00008067          	ret

ffffffe0002004c0 <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe0002004c0:	fd010113          	addi	sp,sp,-48
ffffffe0002004c4:	02113423          	sd	ra,40(sp)
ffffffe0002004c8:	02813023          	sd	s0,32(sp)
ffffffe0002004cc:	03010413          	addi	s0,sp,48
ffffffe0002004d0:	fca43c23          	sd	a0,-40(s0)
ffffffe0002004d4:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe0002004d8:	fd843703          	ld	a4,-40(s0)
ffffffe0002004dc:	000017b7          	lui	a5,0x1
ffffffe0002004e0:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002004e4:	00f70733          	add	a4,a4,a5
ffffffe0002004e8:	fffff7b7          	lui	a5,0xfffff
ffffffe0002004ec:	00f777b3          	and	a5,a4,a5
ffffffe0002004f0:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe0002004f4:	01c0006f          	j	ffffffe000200510 <kfreerange+0x50>
        kfree((void *)addr);
ffffffe0002004f8:	fe843503          	ld	a0,-24(s0)
ffffffe0002004fc:	f45ff0ef          	jal	ffffffe000200440 <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200500:	fe843703          	ld	a4,-24(s0)
ffffffe000200504:	000017b7          	lui	a5,0x1
ffffffe000200508:	00f707b3          	add	a5,a4,a5
ffffffe00020050c:	fef43423          	sd	a5,-24(s0)
ffffffe000200510:	fe843703          	ld	a4,-24(s0)
ffffffe000200514:	000017b7          	lui	a5,0x1
ffffffe000200518:	00f70733          	add	a4,a4,a5
ffffffe00020051c:	fd043783          	ld	a5,-48(s0)
ffffffe000200520:	fce7fce3          	bgeu	a5,a4,ffffffe0002004f8 <kfreerange+0x38>
    }
}
ffffffe000200524:	00000013          	nop
ffffffe000200528:	00000013          	nop
ffffffe00020052c:	02813083          	ld	ra,40(sp)
ffffffe000200530:	02013403          	ld	s0,32(sp)
ffffffe000200534:	03010113          	addi	sp,sp,48
ffffffe000200538:	00008067          	ret

ffffffe00020053c <mm_init>:

void mm_init(void) {
ffffffe00020053c:	ff010113          	addi	sp,sp,-16
ffffffe000200540:	00113423          	sd	ra,8(sp)
ffffffe000200544:	00813023          	sd	s0,0(sp)
ffffffe000200548:	01010413          	addi	s0,sp,16
    kfreerange(_ekernel, (char *)PHY_END + PA2VA_OFFSET);
ffffffe00020054c:	c0100793          	li	a5,-1023
ffffffe000200550:	01b79593          	slli	a1,a5,0x1b
ffffffe000200554:	00009517          	auipc	a0,0x9
ffffffe000200558:	aac50513          	addi	a0,a0,-1364 # ffffffe000209000 <_ebss>
ffffffe00020055c:	f65ff0ef          	jal	ffffffe0002004c0 <kfreerange>
    printk("...mm_init done!\n");
ffffffe000200560:	00003517          	auipc	a0,0x3
ffffffe000200564:	af050513          	addi	a0,a0,-1296 # ffffffe000203050 <_srodata+0x50>
ffffffe000200568:	5bd010ef          	jal	ffffffe000202324 <printk>
}
ffffffe00020056c:	00000013          	nop
ffffffe000200570:	00813083          	ld	ra,8(sp)
ffffffe000200574:	00013403          	ld	s0,0(sp)
ffffffe000200578:	01010113          	addi	sp,sp,16
ffffffe00020057c:	00008067          	ret

ffffffe000200580 <task_init>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init() {
ffffffe000200580:	fe010113          	addi	sp,sp,-32
ffffffe000200584:	00113c23          	sd	ra,24(sp)
ffffffe000200588:	00813823          	sd	s0,16(sp)
ffffffe00020058c:	02010413          	addi	s0,sp,32
    srand(2024);
ffffffe000200590:	7e800513          	li	a0,2024
ffffffe000200594:	611010ef          	jal	ffffffe0002023a4 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
ffffffe000200598:	e4dff0ef          	jal	ffffffe0002003e4 <kalloc>
ffffffe00020059c:	00050713          	mv	a4,a0
ffffffe0002005a0:	00006797          	auipc	a5,0x6
ffffffe0002005a4:	a6878793          	addi	a5,a5,-1432 # ffffffe000206008 <idle>
ffffffe0002005a8:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
ffffffe0002005ac:	00006797          	auipc	a5,0x6
ffffffe0002005b0:	a5c78793          	addi	a5,a5,-1444 # ffffffe000206008 <idle>
ffffffe0002005b4:	0007b783          	ld	a5,0(a5)
ffffffe0002005b8:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe0002005bc:	00006797          	auipc	a5,0x6
ffffffe0002005c0:	a4c78793          	addi	a5,a5,-1460 # ffffffe000206008 <idle>
ffffffe0002005c4:	0007b783          	ld	a5,0(a5)
ffffffe0002005c8:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe0002005cc:	00006797          	auipc	a5,0x6
ffffffe0002005d0:	a3c78793          	addi	a5,a5,-1476 # ffffffe000206008 <idle>
ffffffe0002005d4:	0007b783          	ld	a5,0(a5)
ffffffe0002005d8:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe0002005dc:	00006797          	auipc	a5,0x6
ffffffe0002005e0:	a2c78793          	addi	a5,a5,-1492 # ffffffe000206008 <idle>
ffffffe0002005e4:	0007b783          	ld	a5,0(a5)
ffffffe0002005e8:	0007bc23          	sd	zero,24(a5)
    current = idle;
ffffffe0002005ec:	00006797          	auipc	a5,0x6
ffffffe0002005f0:	a1c78793          	addi	a5,a5,-1508 # ffffffe000206008 <idle>
ffffffe0002005f4:	0007b703          	ld	a4,0(a5)
ffffffe0002005f8:	00006797          	auipc	a5,0x6
ffffffe0002005fc:	a1878793          	addi	a5,a5,-1512 # ffffffe000206010 <current>
ffffffe000200600:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200604:	00006797          	auipc	a5,0x6
ffffffe000200608:	a0478793          	addi	a5,a5,-1532 # ffffffe000206008 <idle>
ffffffe00020060c:	0007b703          	ld	a4,0(a5)
ffffffe000200610:	00006797          	auipc	a5,0x6
ffffffe000200614:	a1078793          	addi	a5,a5,-1520 # ffffffe000206020 <task>
ffffffe000200618:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
    for(int i = 1; i < NR_TASKS; i++){
ffffffe00020061c:	00100793          	li	a5,1
ffffffe000200620:	fef42623          	sw	a5,-20(s0)
ffffffe000200624:	12c0006f          	j	ffffffe000200750 <task_init+0x1d0>
        task[i] = (struct task_struct*)kalloc();
ffffffe000200628:	dbdff0ef          	jal	ffffffe0002003e4 <kalloc>
ffffffe00020062c:	00050693          	mv	a3,a0
ffffffe000200630:	00006717          	auipc	a4,0x6
ffffffe000200634:	9f070713          	addi	a4,a4,-1552 # ffffffe000206020 <task>
ffffffe000200638:	fec42783          	lw	a5,-20(s0)
ffffffe00020063c:	00379793          	slli	a5,a5,0x3
ffffffe000200640:	00f707b3          	add	a5,a4,a5
ffffffe000200644:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe000200648:	00006717          	auipc	a4,0x6
ffffffe00020064c:	9d870713          	addi	a4,a4,-1576 # ffffffe000206020 <task>
ffffffe000200650:	fec42783          	lw	a5,-20(s0)
ffffffe000200654:	00379793          	slli	a5,a5,0x3
ffffffe000200658:	00f707b3          	add	a5,a4,a5
ffffffe00020065c:	0007b783          	ld	a5,0(a5)
ffffffe000200660:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe000200664:	00006717          	auipc	a4,0x6
ffffffe000200668:	9bc70713          	addi	a4,a4,-1604 # ffffffe000206020 <task>
ffffffe00020066c:	fec42783          	lw	a5,-20(s0)
ffffffe000200670:	00379793          	slli	a5,a5,0x3
ffffffe000200674:	00f707b3          	add	a5,a4,a5
ffffffe000200678:	0007b783          	ld	a5,0(a5)
ffffffe00020067c:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000200680:	569010ef          	jal	ffffffe0002023e8 <rand>
ffffffe000200684:	00050793          	mv	a5,a0
ffffffe000200688:	00078713          	mv	a4,a5
ffffffe00020068c:	00a00793          	li	a5,10
ffffffe000200690:	02f767bb          	remw	a5,a4,a5
ffffffe000200694:	0007879b          	sext.w	a5,a5
ffffffe000200698:	0017879b          	addiw	a5,a5,1
ffffffe00020069c:	0007869b          	sext.w	a3,a5
ffffffe0002006a0:	00006717          	auipc	a4,0x6
ffffffe0002006a4:	98070713          	addi	a4,a4,-1664 # ffffffe000206020 <task>
ffffffe0002006a8:	fec42783          	lw	a5,-20(s0)
ffffffe0002006ac:	00379793          	slli	a5,a5,0x3
ffffffe0002006b0:	00f707b3          	add	a5,a4,a5
ffffffe0002006b4:	0007b783          	ld	a5,0(a5)
ffffffe0002006b8:	00068713          	mv	a4,a3
ffffffe0002006bc:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe0002006c0:	00006717          	auipc	a4,0x6
ffffffe0002006c4:	96070713          	addi	a4,a4,-1696 # ffffffe000206020 <task>
ffffffe0002006c8:	fec42783          	lw	a5,-20(s0)
ffffffe0002006cc:	00379793          	slli	a5,a5,0x3
ffffffe0002006d0:	00f707b3          	add	a5,a4,a5
ffffffe0002006d4:	0007b783          	ld	a5,0(a5)
ffffffe0002006d8:	fec42703          	lw	a4,-20(s0)
ffffffe0002006dc:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
ffffffe0002006e0:	00006717          	auipc	a4,0x6
ffffffe0002006e4:	94070713          	addi	a4,a4,-1728 # ffffffe000206020 <task>
ffffffe0002006e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002006ec:	00379793          	slli	a5,a5,0x3
ffffffe0002006f0:	00f707b3          	add	a5,a4,a5
ffffffe0002006f4:	0007b783          	ld	a5,0(a5)
ffffffe0002006f8:	00000717          	auipc	a4,0x0
ffffffe0002006fc:	ad470713          	addi	a4,a4,-1324 # ffffffe0002001cc <__dummy>
ffffffe000200700:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;//Problem solving
ffffffe000200704:	00006717          	auipc	a4,0x6
ffffffe000200708:	91c70713          	addi	a4,a4,-1764 # ffffffe000206020 <task>
ffffffe00020070c:	fec42783          	lw	a5,-20(s0)
ffffffe000200710:	00379793          	slli	a5,a5,0x3
ffffffe000200714:	00f707b3          	add	a5,a4,a5
ffffffe000200718:	0007b783          	ld	a5,0(a5)
ffffffe00020071c:	00078693          	mv	a3,a5
ffffffe000200720:	00006717          	auipc	a4,0x6
ffffffe000200724:	90070713          	addi	a4,a4,-1792 # ffffffe000206020 <task>
ffffffe000200728:	fec42783          	lw	a5,-20(s0)
ffffffe00020072c:	00379793          	slli	a5,a5,0x3
ffffffe000200730:	00f707b3          	add	a5,a4,a5
ffffffe000200734:	0007b783          	ld	a5,0(a5)
ffffffe000200738:	00001737          	lui	a4,0x1
ffffffe00020073c:	00e68733          	add	a4,a3,a4
ffffffe000200740:	02e7b423          	sd	a4,40(a5)
    for(int i = 1; i < NR_TASKS; i++){
ffffffe000200744:	fec42783          	lw	a5,-20(s0)
ffffffe000200748:	0017879b          	addiw	a5,a5,1
ffffffe00020074c:	fef42623          	sw	a5,-20(s0)
ffffffe000200750:	fec42783          	lw	a5,-20(s0)
ffffffe000200754:	0007871b          	sext.w	a4,a5
ffffffe000200758:	01f00793          	li	a5,31
ffffffe00020075c:	ece7d6e3          	bge	a5,a4,ffffffe000200628 <task_init+0xa8>

        //printk("the initial ra is %p\n", task[i]->thread.ra);
    }

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
ffffffe000200760:	00003517          	auipc	a0,0x3
ffffffe000200764:	90850513          	addi	a0,a0,-1784 # ffffffe000203068 <_srodata+0x68>
ffffffe000200768:	3bd010ef          	jal	ffffffe000202324 <printk>
}
ffffffe00020076c:	00000013          	nop
ffffffe000200770:	01813083          	ld	ra,24(sp)
ffffffe000200774:	01013403          	ld	s0,16(sp)
ffffffe000200778:	02010113          	addi	sp,sp,32
ffffffe00020077c:	00008067          	ret

ffffffe000200780 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000200780:	fd010113          	addi	sp,sp,-48
ffffffe000200784:	02113423          	sd	ra,40(sp)
ffffffe000200788:	02813023          	sd	s0,32(sp)
ffffffe00020078c:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
ffffffe000200790:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe000200794:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000200798:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe00020079c:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe0002007a0:	fff00793          	li	a5,-1
ffffffe0002007a4:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002007a8:	fe442783          	lw	a5,-28(s0)
ffffffe0002007ac:	0007871b          	sext.w	a4,a5
ffffffe0002007b0:	fff00793          	li	a5,-1
ffffffe0002007b4:	00f70e63          	beq	a4,a5,ffffffe0002007d0 <dummy+0x50>
ffffffe0002007b8:	00006797          	auipc	a5,0x6
ffffffe0002007bc:	85878793          	addi	a5,a5,-1960 # ffffffe000206010 <current>
ffffffe0002007c0:	0007b783          	ld	a5,0(a5)
ffffffe0002007c4:	0087b703          	ld	a4,8(a5)
ffffffe0002007c8:	fe442783          	lw	a5,-28(s0)
ffffffe0002007cc:	fcf70ee3          	beq	a4,a5,ffffffe0002007a8 <dummy+0x28>
ffffffe0002007d0:	00006797          	auipc	a5,0x6
ffffffe0002007d4:	84078793          	addi	a5,a5,-1984 # ffffffe000206010 <current>
ffffffe0002007d8:	0007b783          	ld	a5,0(a5)
ffffffe0002007dc:	0087b783          	ld	a5,8(a5)
ffffffe0002007e0:	fc0784e3          	beqz	a5,ffffffe0002007a8 <dummy+0x28>
            if (current->counter == 1) {
ffffffe0002007e4:	00006797          	auipc	a5,0x6
ffffffe0002007e8:	82c78793          	addi	a5,a5,-2004 # ffffffe000206010 <current>
ffffffe0002007ec:	0007b783          	ld	a5,0(a5)
ffffffe0002007f0:	0087b703          	ld	a4,8(a5)
ffffffe0002007f4:	00100793          	li	a5,1
ffffffe0002007f8:	00f71e63          	bne	a4,a5,ffffffe000200814 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe0002007fc:	00006797          	auipc	a5,0x6
ffffffe000200800:	81478793          	addi	a5,a5,-2028 # ffffffe000206010 <current>
ffffffe000200804:	0007b783          	ld	a5,0(a5)
ffffffe000200808:	0087b703          	ld	a4,8(a5)
ffffffe00020080c:	fff70713          	addi	a4,a4,-1 # fff <PGSIZE-0x1>
ffffffe000200810:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000200814:	00005797          	auipc	a5,0x5
ffffffe000200818:	7fc78793          	addi	a5,a5,2044 # ffffffe000206010 <current>
ffffffe00020081c:	0007b783          	ld	a5,0(a5)
ffffffe000200820:	0087b783          	ld	a5,8(a5)
ffffffe000200824:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe000200828:	fe843783          	ld	a5,-24(s0)
ffffffe00020082c:	00178713          	addi	a4,a5,1
ffffffe000200830:	fd843783          	ld	a5,-40(s0)
ffffffe000200834:	02f777b3          	remu	a5,a4,a5
ffffffe000200838:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe00020083c:	00005797          	auipc	a5,0x5
ffffffe000200840:	7d478793          	addi	a5,a5,2004 # ffffffe000206010 <current>
ffffffe000200844:	0007b783          	ld	a5,0(a5)
ffffffe000200848:	0187b703          	ld	a4,24(a5)
ffffffe00020084c:	00005797          	auipc	a5,0x5
ffffffe000200850:	7c478793          	addi	a5,a5,1988 # ffffffe000206010 <current>
ffffffe000200854:	0007b783          	ld	a5,0(a5)
ffffffe000200858:	0087b783          	ld	a5,8(a5)
ffffffe00020085c:	00078693          	mv	a3,a5
ffffffe000200860:	fe843603          	ld	a2,-24(s0)
ffffffe000200864:	00070593          	mv	a1,a4
ffffffe000200868:	00003517          	auipc	a0,0x3
ffffffe00020086c:	83050513          	addi	a0,a0,-2000 # ffffffe000203098 <_srodata+0x98>
ffffffe000200870:	2b5010ef          	jal	ffffffe000202324 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000200874:	f35ff06f          	j	ffffffe0002007a8 <dummy+0x28>

ffffffe000200878 <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
ffffffe000200878:	fd010113          	addi	sp,sp,-48
ffffffe00020087c:	02113423          	sd	ra,40(sp)
ffffffe000200880:	02813023          	sd	s0,32(sp)
ffffffe000200884:	03010413          	addi	s0,sp,48
ffffffe000200888:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
ffffffe00020088c:	00005797          	auipc	a5,0x5
ffffffe000200890:	78478793          	addi	a5,a5,1924 # ffffffe000206010 <current>
ffffffe000200894:	0007b783          	ld	a5,0(a5)
ffffffe000200898:	fd843703          	ld	a4,-40(s0)
ffffffe00020089c:	08f70263          	beq	a4,a5,ffffffe000200920 <switch_to+0xa8>
        struct task_struct *prev = current;
ffffffe0002008a0:	00005797          	auipc	a5,0x5
ffffffe0002008a4:	77078793          	addi	a5,a5,1904 # ffffffe000206010 <current>
ffffffe0002008a8:	0007b783          	ld	a5,0(a5)
ffffffe0002008ac:	fef43423          	sd	a5,-24(s0)
        current = next;
ffffffe0002008b0:	00005797          	auipc	a5,0x5
ffffffe0002008b4:	76078793          	addi	a5,a5,1888 # ffffffe000206010 <current>
ffffffe0002008b8:	fd843703          	ld	a4,-40(s0)
ffffffe0002008bc:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk("\n");
ffffffe0002008c0:	00003517          	auipc	a0,0x3
ffffffe0002008c4:	81850513          	addi	a0,a0,-2024 # ffffffe0002030d8 <_srodata+0xd8>
ffffffe0002008c8:	25d010ef          	jal	ffffffe000202324 <printk>
        printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
ffffffe0002008cc:	00005797          	auipc	a5,0x5
ffffffe0002008d0:	74478793          	addi	a5,a5,1860 # ffffffe000206010 <current>
ffffffe0002008d4:	0007b783          	ld	a5,0(a5)
ffffffe0002008d8:	0187b703          	ld	a4,24(a5)
ffffffe0002008dc:	00005797          	auipc	a5,0x5
ffffffe0002008e0:	73478793          	addi	a5,a5,1844 # ffffffe000206010 <current>
ffffffe0002008e4:	0007b783          	ld	a5,0(a5)
ffffffe0002008e8:	0107b603          	ld	a2,16(a5)
ffffffe0002008ec:	00005797          	auipc	a5,0x5
ffffffe0002008f0:	72478793          	addi	a5,a5,1828 # ffffffe000206010 <current>
ffffffe0002008f4:	0007b783          	ld	a5,0(a5)
ffffffe0002008f8:	0087b783          	ld	a5,8(a5)
ffffffe0002008fc:	00078693          	mv	a3,a5
ffffffe000200900:	00070593          	mv	a1,a4
ffffffe000200904:	00002517          	auipc	a0,0x2
ffffffe000200908:	7dc50513          	addi	a0,a0,2012 # ffffffe0002030e0 <_srodata+0xe0>
ffffffe00020090c:	219010ef          	jal	ffffffe000202324 <printk>
        __switch_to(prev, next);
ffffffe000200910:	fd843583          	ld	a1,-40(s0)
ffffffe000200914:	fe843503          	ld	a0,-24(s0)
ffffffe000200918:	8c5ff0ef          	jal	ffffffe0002001dc <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}
ffffffe00020091c:	0100006f          	j	ffffffe00020092c <switch_to+0xb4>
        printk("switch_to: same task, no switch\n");
ffffffe000200920:	00002517          	auipc	a0,0x2
ffffffe000200924:	7f850513          	addi	a0,a0,2040 # ffffffe000203118 <_srodata+0x118>
ffffffe000200928:	1fd010ef          	jal	ffffffe000202324 <printk>
}
ffffffe00020092c:	00000013          	nop
ffffffe000200930:	02813083          	ld	ra,40(sp)
ffffffe000200934:	02013403          	ld	s0,32(sp)
ffffffe000200938:	03010113          	addi	sp,sp,48
ffffffe00020093c:	00008067          	ret

ffffffe000200940 <do_timer>:
//     }

    
// }

void do_timer(){
ffffffe000200940:	ff010113          	addi	sp,sp,-16
ffffffe000200944:	00113423          	sd	ra,8(sp)
ffffffe000200948:	00813023          	sd	s0,0(sp)
ffffffe00020094c:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
ffffffe000200950:	00005797          	auipc	a5,0x5
ffffffe000200954:	6c078793          	addi	a5,a5,1728 # ffffffe000206010 <current>
ffffffe000200958:	0007b703          	ld	a4,0(a5)
ffffffe00020095c:	00005797          	auipc	a5,0x5
ffffffe000200960:	6ac78793          	addi	a5,a5,1708 # ffffffe000206008 <idle>
ffffffe000200964:	0007b783          	ld	a5,0(a5)
ffffffe000200968:	00f70c63          	beq	a4,a5,ffffffe000200980 <do_timer+0x40>
ffffffe00020096c:	00005797          	auipc	a5,0x5
ffffffe000200970:	6a478793          	addi	a5,a5,1700 # ffffffe000206010 <current>
ffffffe000200974:	0007b783          	ld	a5,0(a5)
ffffffe000200978:	0087b783          	ld	a5,8(a5)
ffffffe00020097c:	00079663          	bnez	a5,ffffffe000200988 <do_timer+0x48>
        //printk("1\n");
        schedule();
ffffffe000200980:	040000ef          	jal	ffffffe0002009c0 <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
ffffffe000200984:	0280006f          	j	ffffffe0002009ac <do_timer+0x6c>
    else if(--current->counter == 0) 
ffffffe000200988:	00005797          	auipc	a5,0x5
ffffffe00020098c:	68878793          	addi	a5,a5,1672 # ffffffe000206010 <current>
ffffffe000200990:	0007b783          	ld	a5,0(a5)
ffffffe000200994:	0087b703          	ld	a4,8(a5)
ffffffe000200998:	fff70713          	addi	a4,a4,-1
ffffffe00020099c:	00e7b423          	sd	a4,8(a5)
ffffffe0002009a0:	0087b783          	ld	a5,8(a5)
ffffffe0002009a4:	00079463          	bnez	a5,ffffffe0002009ac <do_timer+0x6c>
        schedule();
ffffffe0002009a8:	018000ef          	jal	ffffffe0002009c0 <schedule>
}
ffffffe0002009ac:	00000013          	nop
ffffffe0002009b0:	00813083          	ld	ra,8(sp)
ffffffe0002009b4:	00013403          	ld	s0,0(sp)
ffffffe0002009b8:	01010113          	addi	sp,sp,16
ffffffe0002009bc:	00008067          	ret

ffffffe0002009c0 <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
ffffffe0002009c0:	fe010113          	addi	sp,sp,-32
ffffffe0002009c4:	00113c23          	sd	ra,24(sp)
ffffffe0002009c8:	00813823          	sd	s0,16(sp)
ffffffe0002009cc:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
ffffffe0002009d0:	fe042423          	sw	zero,-24(s0)
        c = 0;
ffffffe0002009d4:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < NR_TASKS; i++){
ffffffe0002009d8:	fe042623          	sw	zero,-20(s0)
ffffffe0002009dc:	0a80006f          	j	ffffffe000200a84 <schedule+0xc4>
            if(!task[i]) {
ffffffe0002009e0:	00005717          	auipc	a4,0x5
ffffffe0002009e4:	64070713          	addi	a4,a4,1600 # ffffffe000206020 <task>
ffffffe0002009e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002009ec:	00379793          	slli	a5,a5,0x3
ffffffe0002009f0:	00f707b3          	add	a5,a4,a5
ffffffe0002009f4:	0007b783          	ld	a5,0(a5)
ffffffe0002009f8:	06078e63          	beqz	a5,ffffffe000200a74 <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
ffffffe0002009fc:	00005717          	auipc	a4,0x5
ffffffe000200a00:	62470713          	addi	a4,a4,1572 # ffffffe000206020 <task>
ffffffe000200a04:	fec42783          	lw	a5,-20(s0)
ffffffe000200a08:	00379793          	slli	a5,a5,0x3
ffffffe000200a0c:	00f707b3          	add	a5,a4,a5
ffffffe000200a10:	0007b783          	ld	a5,0(a5)
ffffffe000200a14:	0007b783          	ld	a5,0(a5)
ffffffe000200a18:	06079063          	bnez	a5,ffffffe000200a78 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
ffffffe000200a1c:	fe043783          	ld	a5,-32(s0)
ffffffe000200a20:	02078463          	beqz	a5,ffffffe000200a48 <schedule+0x88>
ffffffe000200a24:	00005717          	auipc	a4,0x5
ffffffe000200a28:	5fc70713          	addi	a4,a4,1532 # ffffffe000206020 <task>
ffffffe000200a2c:	fec42783          	lw	a5,-20(s0)
ffffffe000200a30:	00379793          	slli	a5,a5,0x3
ffffffe000200a34:	00f707b3          	add	a5,a4,a5
ffffffe000200a38:	0007b783          	ld	a5,0(a5)
ffffffe000200a3c:	0087b703          	ld	a4,8(a5)
ffffffe000200a40:	fe043783          	ld	a5,-32(s0)
ffffffe000200a44:	02e7fa63          	bgeu	a5,a4,ffffffe000200a78 <schedule+0xb8>
                    c = task[i]->counter;
ffffffe000200a48:	00005717          	auipc	a4,0x5
ffffffe000200a4c:	5d870713          	addi	a4,a4,1496 # ffffffe000206020 <task>
ffffffe000200a50:	fec42783          	lw	a5,-20(s0)
ffffffe000200a54:	00379793          	slli	a5,a5,0x3
ffffffe000200a58:	00f707b3          	add	a5,a4,a5
ffffffe000200a5c:	0007b783          	ld	a5,0(a5)
ffffffe000200a60:	0087b783          	ld	a5,8(a5)
ffffffe000200a64:	fef43023          	sd	a5,-32(s0)
                    next = i;
ffffffe000200a68:	fec42783          	lw	a5,-20(s0)
ffffffe000200a6c:	fef42423          	sw	a5,-24(s0)
ffffffe000200a70:	0080006f          	j	ffffffe000200a78 <schedule+0xb8>
                continue;
ffffffe000200a74:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
ffffffe000200a78:	fec42783          	lw	a5,-20(s0)
ffffffe000200a7c:	0017879b          	addiw	a5,a5,1
ffffffe000200a80:	fef42623          	sw	a5,-20(s0)
ffffffe000200a84:	fec42783          	lw	a5,-20(s0)
ffffffe000200a88:	0007871b          	sext.w	a4,a5
ffffffe000200a8c:	01f00793          	li	a5,31
ffffffe000200a90:	f4e7d8e3          	bge	a5,a4,ffffffe0002009e0 <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
ffffffe000200a94:	fe043783          	ld	a5,-32(s0)
ffffffe000200a98:	02f05463          	blez	a5,ffffffe000200ac0 <schedule+0x100>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
ffffffe000200a9c:	00005717          	auipc	a4,0x5
ffffffe000200aa0:	58470713          	addi	a4,a4,1412 # ffffffe000206020 <task>
ffffffe000200aa4:	fe842783          	lw	a5,-24(s0)
ffffffe000200aa8:	00379793          	slli	a5,a5,0x3
ffffffe000200aac:	00f707b3          	add	a5,a4,a5
ffffffe000200ab0:	0007b783          	ld	a5,0(a5)
ffffffe000200ab4:	00078513          	mv	a0,a5
ffffffe000200ab8:	dc1ff0ef          	jal	ffffffe000200878 <switch_to>
            return;
ffffffe000200abc:	0ec0006f          	j	ffffffe000200ba8 <schedule+0x1e8>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 0; i < NR_TASKS; i++){
ffffffe000200ac0:	fe042623          	sw	zero,-20(s0)
ffffffe000200ac4:	0d00006f          	j	ffffffe000200b94 <schedule+0x1d4>
            if(!task[i]) continue;
ffffffe000200ac8:	00005717          	auipc	a4,0x5
ffffffe000200acc:	55870713          	addi	a4,a4,1368 # ffffffe000206020 <task>
ffffffe000200ad0:	fec42783          	lw	a5,-20(s0)
ffffffe000200ad4:	00379793          	slli	a5,a5,0x3
ffffffe000200ad8:	00f707b3          	add	a5,a4,a5
ffffffe000200adc:	0007b783          	ld	a5,0(a5)
ffffffe000200ae0:	0a078263          	beqz	a5,ffffffe000200b84 <schedule+0x1c4>
            task[i]->counter = task[i]->priority;
ffffffe000200ae4:	00005717          	auipc	a4,0x5
ffffffe000200ae8:	53c70713          	addi	a4,a4,1340 # ffffffe000206020 <task>
ffffffe000200aec:	fec42783          	lw	a5,-20(s0)
ffffffe000200af0:	00379793          	slli	a5,a5,0x3
ffffffe000200af4:	00f707b3          	add	a5,a4,a5
ffffffe000200af8:	0007b703          	ld	a4,0(a5)
ffffffe000200afc:	00005697          	auipc	a3,0x5
ffffffe000200b00:	52468693          	addi	a3,a3,1316 # ffffffe000206020 <task>
ffffffe000200b04:	fec42783          	lw	a5,-20(s0)
ffffffe000200b08:	00379793          	slli	a5,a5,0x3
ffffffe000200b0c:	00f687b3          	add	a5,a3,a5
ffffffe000200b10:	0007b783          	ld	a5,0(a5)
ffffffe000200b14:	01073703          	ld	a4,16(a4)
ffffffe000200b18:	00e7b423          	sd	a4,8(a5)
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe000200b1c:	00005717          	auipc	a4,0x5
ffffffe000200b20:	50470713          	addi	a4,a4,1284 # ffffffe000206020 <task>
ffffffe000200b24:	fec42783          	lw	a5,-20(s0)
ffffffe000200b28:	00379793          	slli	a5,a5,0x3
ffffffe000200b2c:	00f707b3          	add	a5,a4,a5
ffffffe000200b30:	0007b783          	ld	a5,0(a5)
ffffffe000200b34:	0187b583          	ld	a1,24(a5)
ffffffe000200b38:	00005717          	auipc	a4,0x5
ffffffe000200b3c:	4e870713          	addi	a4,a4,1256 # ffffffe000206020 <task>
ffffffe000200b40:	fec42783          	lw	a5,-20(s0)
ffffffe000200b44:	00379793          	slli	a5,a5,0x3
ffffffe000200b48:	00f707b3          	add	a5,a4,a5
ffffffe000200b4c:	0007b783          	ld	a5,0(a5)
ffffffe000200b50:	0107b603          	ld	a2,16(a5)
ffffffe000200b54:	00005717          	auipc	a4,0x5
ffffffe000200b58:	4cc70713          	addi	a4,a4,1228 # ffffffe000206020 <task>
ffffffe000200b5c:	fec42783          	lw	a5,-20(s0)
ffffffe000200b60:	00379793          	slli	a5,a5,0x3
ffffffe000200b64:	00f707b3          	add	a5,a4,a5
ffffffe000200b68:	0007b783          	ld	a5,0(a5)
ffffffe000200b6c:	0087b783          	ld	a5,8(a5)
ffffffe000200b70:	00078693          	mv	a3,a5
ffffffe000200b74:	00002517          	auipc	a0,0x2
ffffffe000200b78:	5cc50513          	addi	a0,a0,1484 # ffffffe000203140 <_srodata+0x140>
ffffffe000200b7c:	7a8010ef          	jal	ffffffe000202324 <printk>
ffffffe000200b80:	0080006f          	j	ffffffe000200b88 <schedule+0x1c8>
            if(!task[i]) continue;
ffffffe000200b84:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
ffffffe000200b88:	fec42783          	lw	a5,-20(s0)
ffffffe000200b8c:	0017879b          	addiw	a5,a5,1
ffffffe000200b90:	fef42623          	sw	a5,-20(s0)
ffffffe000200b94:	fec42783          	lw	a5,-20(s0)
ffffffe000200b98:	0007871b          	sext.w	a4,a5
ffffffe000200b9c:	01f00793          	li	a5,31
ffffffe000200ba0:	f2e7d4e3          	bge	a5,a4,ffffffe000200ac8 <schedule+0x108>
        next = 0;
ffffffe000200ba4:	e2dff06f          	j	ffffffe0002009d0 <schedule+0x10>
        }
    }
}
ffffffe000200ba8:	01813083          	ld	ra,24(sp)
ffffffe000200bac:	01013403          	ld	s0,16(sp)
ffffffe000200bb0:	02010113          	addi	sp,sp,32
ffffffe000200bb4:	00008067          	ret

ffffffe000200bb8 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000200bb8:	f9010113          	addi	sp,sp,-112
ffffffe000200bbc:	06813423          	sd	s0,104(sp)
ffffffe000200bc0:	07010413          	addi	s0,sp,112
ffffffe000200bc4:	fca43423          	sd	a0,-56(s0)
ffffffe000200bc8:	fcb43023          	sd	a1,-64(s0)
ffffffe000200bcc:	fac43c23          	sd	a2,-72(s0)
ffffffe000200bd0:	fad43823          	sd	a3,-80(s0)
ffffffe000200bd4:	fae43423          	sd	a4,-88(s0)
ffffffe000200bd8:	faf43023          	sd	a5,-96(s0)
ffffffe000200bdc:	f9043c23          	sd	a6,-104(s0)
ffffffe000200be0:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
ffffffe000200be4:	fc843783          	ld	a5,-56(s0)
ffffffe000200be8:	fc043703          	ld	a4,-64(s0)
ffffffe000200bec:	fb843683          	ld	a3,-72(s0)
ffffffe000200bf0:	fb043603          	ld	a2,-80(s0)
ffffffe000200bf4:	fa843583          	ld	a1,-88(s0)
ffffffe000200bf8:	fa043503          	ld	a0,-96(s0)
ffffffe000200bfc:	f9843803          	ld	a6,-104(s0)
ffffffe000200c00:	f9043883          	ld	a7,-112(s0)
ffffffe000200c04:	00078893          	mv	a7,a5
ffffffe000200c08:	00070813          	mv	a6,a4
ffffffe000200c0c:	00068513          	mv	a0,a3
ffffffe000200c10:	00060593          	mv	a1,a2
ffffffe000200c14:	00058613          	mv	a2,a1
ffffffe000200c18:	00050693          	mv	a3,a0
ffffffe000200c1c:	00080713          	mv	a4,a6
ffffffe000200c20:	00088793          	mv	a5,a7
ffffffe000200c24:	00000073          	ecall
ffffffe000200c28:	00050513          	mv	a0,a0
ffffffe000200c2c:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
ffffffe000200c30:	00050793          	mv	a5,a0
ffffffe000200c34:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
ffffffe000200c38:	00058793          	mv	a5,a1
ffffffe000200c3c:	fcf43c23          	sd	a5,-40(s0)
    return ret;
ffffffe000200c40:	fd043783          	ld	a5,-48(s0)
ffffffe000200c44:	fef43023          	sd	a5,-32(s0)
ffffffe000200c48:	fd843783          	ld	a5,-40(s0)
ffffffe000200c4c:	fef43423          	sd	a5,-24(s0)
ffffffe000200c50:	fe043703          	ld	a4,-32(s0)
ffffffe000200c54:	fe843783          	ld	a5,-24(s0)
ffffffe000200c58:	00070313          	mv	t1,a4
ffffffe000200c5c:	00078393          	mv	t2,a5
ffffffe000200c60:	00030713          	mv	a4,t1
ffffffe000200c64:	00038793          	mv	a5,t2
}
ffffffe000200c68:	00070513          	mv	a0,a4
ffffffe000200c6c:	00078593          	mv	a1,a5
ffffffe000200c70:	06813403          	ld	s0,104(sp)
ffffffe000200c74:	07010113          	addi	sp,sp,112
ffffffe000200c78:	00008067          	ret

ffffffe000200c7c <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value){
ffffffe000200c7c:	fc010113          	addi	sp,sp,-64
ffffffe000200c80:	02113c23          	sd	ra,56(sp)
ffffffe000200c84:	02813823          	sd	s0,48(sp)
ffffffe000200c88:	03213423          	sd	s2,40(sp)
ffffffe000200c8c:	03313023          	sd	s3,32(sp)
ffffffe000200c90:	04010413          	addi	s0,sp,64
ffffffe000200c94:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000200c98:	00000893          	li	a7,0
ffffffe000200c9c:	00000813          	li	a6,0
ffffffe000200ca0:	00000793          	li	a5,0
ffffffe000200ca4:	00000713          	li	a4,0
ffffffe000200ca8:	00000693          	li	a3,0
ffffffe000200cac:	fc843603          	ld	a2,-56(s0)
ffffffe000200cb0:	00000593          	li	a1,0
ffffffe000200cb4:	54495537          	lui	a0,0x54495
ffffffe000200cb8:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000200cbc:	efdff0ef          	jal	ffffffe000200bb8 <sbi_ecall>
ffffffe000200cc0:	00050713          	mv	a4,a0
ffffffe000200cc4:	00058793          	mv	a5,a1
ffffffe000200cc8:	fce43823          	sd	a4,-48(s0)
ffffffe000200ccc:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200cd0:	fd043703          	ld	a4,-48(s0)
ffffffe000200cd4:	fd843783          	ld	a5,-40(s0)
ffffffe000200cd8:	00070913          	mv	s2,a4
ffffffe000200cdc:	00078993          	mv	s3,a5
ffffffe000200ce0:	00090713          	mv	a4,s2
ffffffe000200ce4:	00098793          	mv	a5,s3
}
ffffffe000200ce8:	00070513          	mv	a0,a4
ffffffe000200cec:	00078593          	mv	a1,a5
ffffffe000200cf0:	03813083          	ld	ra,56(sp)
ffffffe000200cf4:	03013403          	ld	s0,48(sp)
ffffffe000200cf8:	02813903          	ld	s2,40(sp)
ffffffe000200cfc:	02013983          	ld	s3,32(sp)
ffffffe000200d00:	04010113          	addi	sp,sp,64
ffffffe000200d04:	00008067          	ret

ffffffe000200d08 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000200d08:	fc010113          	addi	sp,sp,-64
ffffffe000200d0c:	02113c23          	sd	ra,56(sp)
ffffffe000200d10:	02813823          	sd	s0,48(sp)
ffffffe000200d14:	03213423          	sd	s2,40(sp)
ffffffe000200d18:	03313023          	sd	s3,32(sp)
ffffffe000200d1c:	04010413          	addi	s0,sp,64
ffffffe000200d20:	00050793          	mv	a5,a0
ffffffe000200d24:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
ffffffe000200d28:	fcf44603          	lbu	a2,-49(s0)
ffffffe000200d2c:	00000893          	li	a7,0
ffffffe000200d30:	00000813          	li	a6,0
ffffffe000200d34:	00000793          	li	a5,0
ffffffe000200d38:	00000713          	li	a4,0
ffffffe000200d3c:	00000693          	li	a3,0
ffffffe000200d40:	00200593          	li	a1,2
ffffffe000200d44:	44424537          	lui	a0,0x44424
ffffffe000200d48:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200d4c:	e6dff0ef          	jal	ffffffe000200bb8 <sbi_ecall>
ffffffe000200d50:	00050713          	mv	a4,a0
ffffffe000200d54:	00058793          	mv	a5,a1
ffffffe000200d58:	fce43823          	sd	a4,-48(s0)
ffffffe000200d5c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200d60:	fd043703          	ld	a4,-48(s0)
ffffffe000200d64:	fd843783          	ld	a5,-40(s0)
ffffffe000200d68:	00070913          	mv	s2,a4
ffffffe000200d6c:	00078993          	mv	s3,a5
ffffffe000200d70:	00090713          	mv	a4,s2
ffffffe000200d74:	00098793          	mv	a5,s3
}
ffffffe000200d78:	00070513          	mv	a0,a4
ffffffe000200d7c:	00078593          	mv	a1,a5
ffffffe000200d80:	03813083          	ld	ra,56(sp)
ffffffe000200d84:	03013403          	ld	s0,48(sp)
ffffffe000200d88:	02813903          	ld	s2,40(sp)
ffffffe000200d8c:	02013983          	ld	s3,32(sp)
ffffffe000200d90:	04010113          	addi	sp,sp,64
ffffffe000200d94:	00008067          	ret

ffffffe000200d98 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
ffffffe000200d98:	fc010113          	addi	sp,sp,-64
ffffffe000200d9c:	02113c23          	sd	ra,56(sp)
ffffffe000200da0:	02813823          	sd	s0,48(sp)
ffffffe000200da4:	03213423          	sd	s2,40(sp)
ffffffe000200da8:	03313023          	sd	s3,32(sp)
ffffffe000200dac:	04010413          	addi	s0,sp,64
ffffffe000200db0:	fca43423          	sd	a0,-56(s0)
ffffffe000200db4:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
ffffffe000200db8:	fc843603          	ld	a2,-56(s0)
ffffffe000200dbc:	00000893          	li	a7,0
ffffffe000200dc0:	00000813          	li	a6,0
ffffffe000200dc4:	00000793          	li	a5,0
ffffffe000200dc8:	00000713          	li	a4,0
ffffffe000200dcc:	fc043683          	ld	a3,-64(s0)
ffffffe000200dd0:	00000593          	li	a1,0
ffffffe000200dd4:	44424537          	lui	a0,0x44424
ffffffe000200dd8:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200ddc:	dddff0ef          	jal	ffffffe000200bb8 <sbi_ecall>
ffffffe000200de0:	00050713          	mv	a4,a0
ffffffe000200de4:	00058793          	mv	a5,a1
ffffffe000200de8:	fce43823          	sd	a4,-48(s0)
ffffffe000200dec:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200df0:	fd043703          	ld	a4,-48(s0)
ffffffe000200df4:	fd843783          	ld	a5,-40(s0)
ffffffe000200df8:	00070913          	mv	s2,a4
ffffffe000200dfc:	00078993          	mv	s3,a5
ffffffe000200e00:	00090713          	mv	a4,s2
ffffffe000200e04:	00098793          	mv	a5,s3
}
ffffffe000200e08:	00070513          	mv	a0,a4
ffffffe000200e0c:	00078593          	mv	a1,a5
ffffffe000200e10:	03813083          	ld	ra,56(sp)
ffffffe000200e14:	03013403          	ld	s0,48(sp)
ffffffe000200e18:	02813903          	ld	s2,40(sp)
ffffffe000200e1c:	02013983          	ld	s3,32(sp)
ffffffe000200e20:	04010113          	addi	sp,sp,64
ffffffe000200e24:	00008067          	ret

ffffffe000200e28 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
ffffffe000200e28:	fc010113          	addi	sp,sp,-64
ffffffe000200e2c:	02113c23          	sd	ra,56(sp)
ffffffe000200e30:	02813823          	sd	s0,48(sp)
ffffffe000200e34:	03213423          	sd	s2,40(sp)
ffffffe000200e38:	03313023          	sd	s3,32(sp)
ffffffe000200e3c:	04010413          	addi	s0,sp,64
ffffffe000200e40:	fca43423          	sd	a0,-56(s0)
ffffffe000200e44:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
ffffffe000200e48:	fc843603          	ld	a2,-56(s0)
ffffffe000200e4c:	00000893          	li	a7,0
ffffffe000200e50:	00000813          	li	a6,0
ffffffe000200e54:	00000793          	li	a5,0
ffffffe000200e58:	00000713          	li	a4,0
ffffffe000200e5c:	fc043683          	ld	a3,-64(s0)
ffffffe000200e60:	00100593          	li	a1,1
ffffffe000200e64:	44424537          	lui	a0,0x44424
ffffffe000200e68:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200e6c:	d4dff0ef          	jal	ffffffe000200bb8 <sbi_ecall>
ffffffe000200e70:	00050713          	mv	a4,a0
ffffffe000200e74:	00058793          	mv	a5,a1
ffffffe000200e78:	fce43823          	sd	a4,-48(s0)
ffffffe000200e7c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200e80:	fd043703          	ld	a4,-48(s0)
ffffffe000200e84:	fd843783          	ld	a5,-40(s0)
ffffffe000200e88:	00070913          	mv	s2,a4
ffffffe000200e8c:	00078993          	mv	s3,a5
ffffffe000200e90:	00090713          	mv	a4,s2
ffffffe000200e94:	00098793          	mv	a5,s3
}
ffffffe000200e98:	00070513          	mv	a0,a4
ffffffe000200e9c:	00078593          	mv	a1,a5
ffffffe000200ea0:	03813083          	ld	ra,56(sp)
ffffffe000200ea4:	03013403          	ld	s0,48(sp)
ffffffe000200ea8:	02813903          	ld	s2,40(sp)
ffffffe000200eac:	02013983          	ld	s3,32(sp)
ffffffe000200eb0:	04010113          	addi	sp,sp,64
ffffffe000200eb4:	00008067          	ret

ffffffe000200eb8 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe000200eb8:	fc010113          	addi	sp,sp,-64
ffffffe000200ebc:	02113c23          	sd	ra,56(sp)
ffffffe000200ec0:	02813823          	sd	s0,48(sp)
ffffffe000200ec4:	03213423          	sd	s2,40(sp)
ffffffe000200ec8:	03313023          	sd	s3,32(sp)
ffffffe000200ecc:	04010413          	addi	s0,sp,64
ffffffe000200ed0:	00050793          	mv	a5,a0
ffffffe000200ed4:	00058713          	mv	a4,a1
ffffffe000200ed8:	fcf42623          	sw	a5,-52(s0)
ffffffe000200edc:	00070793          	mv	a5,a4
ffffffe000200ee0:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe000200ee4:	fcc46603          	lwu	a2,-52(s0)
ffffffe000200ee8:	fc846683          	lwu	a3,-56(s0)
ffffffe000200eec:	00000893          	li	a7,0
ffffffe000200ef0:	00000813          	li	a6,0
ffffffe000200ef4:	00000793          	li	a5,0
ffffffe000200ef8:	00000713          	li	a4,0
ffffffe000200efc:	00000593          	li	a1,0
ffffffe000200f00:	53525537          	lui	a0,0x53525
ffffffe000200f04:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000200f08:	cb1ff0ef          	jal	ffffffe000200bb8 <sbi_ecall>
ffffffe000200f0c:	00050713          	mv	a4,a0
ffffffe000200f10:	00058793          	mv	a5,a1
ffffffe000200f14:	fce43823          	sd	a4,-48(s0)
ffffffe000200f18:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200f1c:	fd043703          	ld	a4,-48(s0)
ffffffe000200f20:	fd843783          	ld	a5,-40(s0)
ffffffe000200f24:	00070913          	mv	s2,a4
ffffffe000200f28:	00078993          	mv	s3,a5
ffffffe000200f2c:	00090713          	mv	a4,s2
ffffffe000200f30:	00098793          	mv	a5,s3
ffffffe000200f34:	00070513          	mv	a0,a4
ffffffe000200f38:	00078593          	mv	a1,a5
ffffffe000200f3c:	03813083          	ld	ra,56(sp)
ffffffe000200f40:	03013403          	ld	s0,48(sp)
ffffffe000200f44:	02813903          	ld	s2,40(sp)
ffffffe000200f48:	02013983          	ld	s3,32(sp)
ffffffe000200f4c:	04010113          	addi	sp,sp,64
ffffffe000200f50:	00008067          	ret

ffffffe000200f54 <trap_handler>:
//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc){
ffffffe000200f54:	fd010113          	addi	sp,sp,-48
ffffffe000200f58:	02113423          	sd	ra,40(sp)
ffffffe000200f5c:	02813023          	sd	s0,32(sp)
ffffffe000200f60:	03010413          	addi	s0,sp,48
ffffffe000200f64:	fca43c23          	sd	a0,-40(s0)
ffffffe000200f68:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
ffffffe000200f6c:	fd843783          	ld	a5,-40(s0)
ffffffe000200f70:	03f7d793          	srli	a5,a5,0x3f
ffffffe000200f74:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
ffffffe000200f78:	fd843703          	ld	a4,-40(s0)
ffffffe000200f7c:	000017b7          	lui	a5,0x1
ffffffe000200f80:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200f84:	00f777b3          	and	a5,a4,a5
ffffffe000200f88:	fef43023          	sd	a5,-32(s0)

    //printk("is_interrupt = %lu cause = %lu",(unsigned long)is_interrupt,(unsigned long)cause);
    // is_interrupt == 1 & cause == 5 说明是时钟中断异常
    if(is_interrupt){
ffffffe000200f8c:	fe843783          	ld	a5,-24(s0)
ffffffe000200f90:	02078e63          	beqz	a5,ffffffe000200fcc <trap_handler+0x78>
        if (is_interrupt && cause == 5) {
ffffffe000200f94:	fe843783          	ld	a5,-24(s0)
ffffffe000200f98:	00078e63          	beqz	a5,ffffffe000200fb4 <trap_handler+0x60>
ffffffe000200f9c:	fe043703          	ld	a4,-32(s0)
ffffffe000200fa0:	00500793          	li	a5,5
ffffffe000200fa4:	00f71863          	bne	a4,a5,ffffffe000200fb4 <trap_handler+0x60>
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            clock_set_next_event();
ffffffe000200fa8:	ad0ff0ef          	jal	ffffffe000200278 <clock_set_next_event>
            do_timer();
ffffffe000200fac:	995ff0ef          	jal	ffffffe000200940 <do_timer>
ffffffe000200fb0:	0340006f          	j	ffffffe000200fe4 <trap_handler+0x90>
        } else {
            printk("[trap] unhandled: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000200fb4:	fd043603          	ld	a2,-48(s0)
ffffffe000200fb8:	fd843583          	ld	a1,-40(s0)
ffffffe000200fbc:	00002517          	auipc	a0,0x2
ffffffe000200fc0:	1b450513          	addi	a0,a0,436 # ffffffe000203170 <_srodata+0x170>
ffffffe000200fc4:	360010ef          	jal	ffffffe000202324 <printk>
ffffffe000200fc8:	01c0006f          	j	ffffffe000200fe4 <trap_handler+0x90>
        }
    }else {
        printk("[trap] unknown exception: scause = %lx, stval = %lx\n",scause, sepc);
ffffffe000200fcc:	fd043603          	ld	a2,-48(s0)
ffffffe000200fd0:	fd843583          	ld	a1,-40(s0)
ffffffe000200fd4:	00002517          	auipc	a0,0x2
ffffffe000200fd8:	1cc50513          	addi	a0,a0,460 # ffffffe0002031a0 <_srodata+0x1a0>
ffffffe000200fdc:	348010ef          	jal	ffffffe000202324 <printk>
        return;
ffffffe000200fe0:	00000013          	nop
    }
ffffffe000200fe4:	02813083          	ld	ra,40(sp)
ffffffe000200fe8:	02013403          	ld	s0,32(sp)
ffffffe000200fec:	03010113          	addi	sp,sp,48
ffffffe000200ff0:	00008067          	ret

ffffffe000200ff4 <setup_vm>:
// static inline uint64_t pg_round_up(uint64_t addr) {
//     return (addr + PGSIZE - 1) & ~(PGSIZE - 1);
// }

/* setup_vm: 建立 early 1GiB 映射（根页表的每项对应 1GiB） */
void setup_vm() {
ffffffe000200ff4:	fb010113          	addi	sp,sp,-80
ffffffe000200ff8:	04813423          	sd	s0,72(sp)
ffffffe000200ffc:	05010413          	addi	s0,sp,80

    /* 清零根页表 */
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;
ffffffe000201000:	fe042623          	sw	zero,-20(s0)
ffffffe000201004:	0280006f          	j	ffffffe00020102c <setup_vm+0x38>
ffffffe000201008:	00006717          	auipc	a4,0x6
ffffffe00020100c:	ff870713          	addi	a4,a4,-8 # ffffffe000207000 <early_pgtbl>
ffffffe000201010:	fec42783          	lw	a5,-20(s0)
ffffffe000201014:	00379793          	slli	a5,a5,0x3
ffffffe000201018:	00f707b3          	add	a5,a4,a5
ffffffe00020101c:	0007b023          	sd	zero,0(a5)
ffffffe000201020:	fec42783          	lw	a5,-20(s0)
ffffffe000201024:	0017879b          	addiw	a5,a5,1
ffffffe000201028:	fef42623          	sw	a5,-20(s0)
ffffffe00020102c:	fec42783          	lw	a5,-20(s0)
ffffffe000201030:	0007871b          	sext.w	a4,a5
ffffffe000201034:	1ff00793          	li	a5,511
ffffffe000201038:	fce7d8e3          	bge	a5,a4,ffffffe000201008 <setup_vm+0x14>

    /* 注意：使用 0x80000000 而不是十进制 */
    uint64_t pa_base = 0x80000000UL; /* PHY_START */
ffffffe00020103c:	00100793          	li	a5,1
ffffffe000201040:	01f79793          	slli	a5,a5,0x1f
ffffffe000201044:	fef43023          	sd	a5,-32(s0)

    /* identity mapping: VA == PA for the kernel physical region (one 1GiB slot) */
    {
        uint64_t va = PHY_START;
ffffffe000201048:	00100793          	li	a5,1
ffffffe00020104c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201050:	fcf43c23          	sd	a5,-40(s0)
        uint64_t idx = (va >> 30) & 0x1FF; /* 9 bits */
ffffffe000201054:	fd843783          	ld	a5,-40(s0)
ffffffe000201058:	01e7d793          	srli	a5,a5,0x1e
ffffffe00020105c:	1ff7f793          	andi	a5,a5,511
ffffffe000201060:	fcf43823          	sd	a5,-48(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000201064:	fe043783          	ld	a5,-32(s0)
ffffffe000201068:	00c7d793          	srli	a5,a5,0xc
ffffffe00020106c:	fcf43423          	sd	a5,-56(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe000201070:	fc843783          	ld	a5,-56(s0)
ffffffe000201074:	00a79793          	slli	a5,a5,0xa
ffffffe000201078:	00f7e713          	ori	a4,a5,15
ffffffe00020107c:	00006697          	auipc	a3,0x6
ffffffe000201080:	f8468693          	addi	a3,a3,-124 # ffffffe000207000 <early_pgtbl>
ffffffe000201084:	fd043783          	ld	a5,-48(s0)
ffffffe000201088:	00379793          	slli	a5,a5,0x3
ffffffe00020108c:	00f687b3          	add	a5,a3,a5
ffffffe000201090:	00e7b023          	sd	a4,0(a5)
    }

    /* direct mapping at VM_START: VA = VM_START -> PA = PHY_START */
    {
        uint64_t va = PHY_START+PA2VA_OFFSET;
ffffffe000201094:	fff00793          	li	a5,-1
ffffffe000201098:	02579793          	slli	a5,a5,0x25
ffffffe00020109c:	fcf43023          	sd	a5,-64(s0)
        uint64_t idx = (va >> 30) & 0x1FF;
ffffffe0002010a0:	fc043783          	ld	a5,-64(s0)
ffffffe0002010a4:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002010a8:	1ff7f793          	andi	a5,a5,511
ffffffe0002010ac:	faf43c23          	sd	a5,-72(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe0002010b0:	fe043783          	ld	a5,-32(s0)
ffffffe0002010b4:	00c7d793          	srli	a5,a5,0xc
ffffffe0002010b8:	faf43823          	sd	a5,-80(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe0002010bc:	fb043783          	ld	a5,-80(s0)
ffffffe0002010c0:	00a79793          	slli	a5,a5,0xa
ffffffe0002010c4:	00f7e713          	ori	a4,a5,15
ffffffe0002010c8:	00006697          	auipc	a3,0x6
ffffffe0002010cc:	f3868693          	addi	a3,a3,-200 # ffffffe000207000 <early_pgtbl>
ffffffe0002010d0:	fb843783          	ld	a5,-72(s0)
ffffffe0002010d4:	00379793          	slli	a5,a5,0x3
ffffffe0002010d8:	00f687b3          	add	a5,a3,a5
ffffffe0002010dc:	00e7b023          	sd	a4,0(a5)
    }
}
ffffffe0002010e0:	00000013          	nop
ffffffe0002010e4:	04813403          	ld	s0,72(sp)
ffffffe0002010e8:	05010113          	addi	sp,sp,80
ffffffe0002010ec:	00008067          	ret

ffffffe0002010f0 <create_mapping>:
 * 若遍历发现中间页表项无效（V=0），则分配一页作为下一级页表（使用 kalloc）
 * 注意：写入页表项时需要写物理 PPN（physical >> 12）
 */

/* create_mapping: 将 [va, va+sz) 映射到 [pa, pa+sz), 使用 4KiB 叶子页 */
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe0002010f0:	f7010113          	addi	sp,sp,-144
ffffffe0002010f4:	08113423          	sd	ra,136(sp)
ffffffe0002010f8:	08813023          	sd	s0,128(sp)
ffffffe0002010fc:	09010413          	addi	s0,sp,144
ffffffe000201100:	f8a43c23          	sd	a0,-104(s0)
ffffffe000201104:	f8b43823          	sd	a1,-112(s0)
ffffffe000201108:	f8c43423          	sd	a2,-120(s0)
ffffffe00020110c:	f8d43023          	sd	a3,-128(s0)
ffffffe000201110:	f6e43c23          	sd	a4,-136(s0)
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
    
    uint64_t start  = PGROUNDDOWN(va);
ffffffe000201114:	f9043703          	ld	a4,-112(s0)
ffffffe000201118:	fffff7b7          	lui	a5,0xfffff
ffffffe00020111c:	00f777b3          	and	a5,a4,a5
ffffffe000201120:	fef43423          	sd	a5,-24(s0)
    uint64_t last   = PGROUNDDOWN(va + sz - 1);
ffffffe000201124:	f9043703          	ld	a4,-112(s0)
ffffffe000201128:	f8043783          	ld	a5,-128(s0)
ffffffe00020112c:	00f707b3          	add	a5,a4,a5
ffffffe000201130:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <VM_END+0xffffefff>
ffffffe000201134:	fffff7b7          	lui	a5,0xfffff
ffffffe000201138:	00f777b3          	and	a5,a4,a5
ffffffe00020113c:	fef43023          	sd	a5,-32(s0)

    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe000201140:	17c0006f          	j	ffffffe0002012bc <create_mapping+0x1cc>
        //为每一页建立页表项
        uint64_t vpn2 = (start >> 30) & 0x1FF;
ffffffe000201144:	fe843783          	ld	a5,-24(s0)
ffffffe000201148:	01e7d793          	srli	a5,a5,0x1e
ffffffe00020114c:	1ff7f793          	andi	a5,a5,511
ffffffe000201150:	fcf43c23          	sd	a5,-40(s0)
        uint64_t vpn1 = (start >> 21) & 0x1FF;
ffffffe000201154:	fe843783          	ld	a5,-24(s0)
ffffffe000201158:	0157d793          	srli	a5,a5,0x15
ffffffe00020115c:	1ff7f793          	andi	a5,a5,511
ffffffe000201160:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn0 = (start >> 12) & 0x1FF;
ffffffe000201164:	fe843783          	ld	a5,-24(s0)
ffffffe000201168:	00c7d793          	srli	a5,a5,0xc
ffffffe00020116c:	1ff7f793          	andi	a5,a5,511
ffffffe000201170:	fcf43423          	sd	a5,-56(s0)

        if(!(pgtbl[vpn2] & 0x1)){
ffffffe000201174:	fd843783          	ld	a5,-40(s0)
ffffffe000201178:	00379793          	slli	a5,a5,0x3
ffffffe00020117c:	f9843703          	ld	a4,-104(s0)
ffffffe000201180:	00f707b3          	add	a5,a4,a5
ffffffe000201184:	0007b783          	ld	a5,0(a5) # fffffffffffff000 <VM_END+0xfffff000>
ffffffe000201188:	0017f793          	andi	a5,a5,1
ffffffe00020118c:	02079e63          	bnez	a5,ffffffe0002011c8 <create_mapping+0xd8>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000201190:	a54ff0ef          	jal	ffffffe0002003e4 <kalloc>
ffffffe000201194:	fca43023          	sd	a0,-64(s0)
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000201198:	fc043703          	ld	a4,-64(s0)
ffffffe00020119c:	04100793          	li	a5,65
ffffffe0002011a0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002011a4:	00f707b3          	add	a5,a4,a5
ffffffe0002011a8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002011ac:	00a79713          	slli	a4,a5,0xa
ffffffe0002011b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002011b4:	00379793          	slli	a5,a5,0x3
ffffffe0002011b8:	f9843683          	ld	a3,-104(s0)
ffffffe0002011bc:	00f687b3          	add	a5,a3,a5
ffffffe0002011c0:	00176713          	ori	a4,a4,1
ffffffe0002011c4:	00e7b023          	sd	a4,0(a5)
        }

        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
ffffffe0002011c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002011cc:	00379793          	slli	a5,a5,0x3
ffffffe0002011d0:	f9843703          	ld	a4,-104(s0)
ffffffe0002011d4:	00f707b3          	add	a5,a4,a5
ffffffe0002011d8:	0007b783          	ld	a5,0(a5)
ffffffe0002011dc:	00a7d793          	srli	a5,a5,0xa
ffffffe0002011e0:	00c79713          	slli	a4,a5,0xc
ffffffe0002011e4:	fbf00793          	li	a5,-65
ffffffe0002011e8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002011ec:	00f707b3          	add	a5,a4,a5
ffffffe0002011f0:	faf43c23          	sd	a5,-72(s0)
        if(!(table1[vpn1] & 0x1)){
ffffffe0002011f4:	fd043783          	ld	a5,-48(s0)
ffffffe0002011f8:	00379793          	slli	a5,a5,0x3
ffffffe0002011fc:	fb843703          	ld	a4,-72(s0)
ffffffe000201200:	00f707b3          	add	a5,a4,a5
ffffffe000201204:	0007b783          	ld	a5,0(a5)
ffffffe000201208:	0017f793          	andi	a5,a5,1
ffffffe00020120c:	02079e63          	bnez	a5,ffffffe000201248 <create_mapping+0x158>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000201210:	9d4ff0ef          	jal	ffffffe0002003e4 <kalloc>
ffffffe000201214:	faa43823          	sd	a0,-80(s0)
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000201218:	fb043703          	ld	a4,-80(s0)
ffffffe00020121c:	04100793          	li	a5,65
ffffffe000201220:	01f79793          	slli	a5,a5,0x1f
ffffffe000201224:	00f707b3          	add	a5,a4,a5
ffffffe000201228:	00c7d793          	srli	a5,a5,0xc
ffffffe00020122c:	00a79713          	slli	a4,a5,0xa
ffffffe000201230:	fd043783          	ld	a5,-48(s0)
ffffffe000201234:	00379793          	slli	a5,a5,0x3
ffffffe000201238:	fb843683          	ld	a3,-72(s0)
ffffffe00020123c:	00f687b3          	add	a5,a3,a5
ffffffe000201240:	00176713          	ori	a4,a4,1
ffffffe000201244:	00e7b023          	sd	a4,0(a5)
        }
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);
ffffffe000201248:	fd043783          	ld	a5,-48(s0)
ffffffe00020124c:	00379793          	slli	a5,a5,0x3
ffffffe000201250:	fb843703          	ld	a4,-72(s0)
ffffffe000201254:	00f707b3          	add	a5,a4,a5
ffffffe000201258:	0007b783          	ld	a5,0(a5)
ffffffe00020125c:	00a7d793          	srli	a5,a5,0xa
ffffffe000201260:	00c79713          	slli	a4,a5,0xc
ffffffe000201264:	fbf00793          	li	a5,-65
ffffffe000201268:	01f79793          	slli	a5,a5,0x1f
ffffffe00020126c:	00f707b3          	add	a5,a4,a5
ffffffe000201270:	faf43423          	sd	a5,-88(s0)

        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
ffffffe000201274:	f8843783          	ld	a5,-120(s0)
ffffffe000201278:	00c7d793          	srli	a5,a5,0xc
ffffffe00020127c:	00a79693          	slli	a3,a5,0xa
ffffffe000201280:	fc843783          	ld	a5,-56(s0)
ffffffe000201284:	00379793          	slli	a5,a5,0x3
ffffffe000201288:	fa843703          	ld	a4,-88(s0)
ffffffe00020128c:	00f707b3          	add	a5,a4,a5
ffffffe000201290:	f7843703          	ld	a4,-136(s0)
ffffffe000201294:	00e6e733          	or	a4,a3,a4
ffffffe000201298:	00e7b023          	sd	a4,0(a5)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe00020129c:	fe843703          	ld	a4,-24(s0)
ffffffe0002012a0:	000017b7          	lui	a5,0x1
ffffffe0002012a4:	00f707b3          	add	a5,a4,a5
ffffffe0002012a8:	fef43423          	sd	a5,-24(s0)
ffffffe0002012ac:	f8843703          	ld	a4,-120(s0)
ffffffe0002012b0:	000017b7          	lui	a5,0x1
ffffffe0002012b4:	00f707b3          	add	a5,a4,a5
ffffffe0002012b8:	f8f43423          	sd	a5,-120(s0)
ffffffe0002012bc:	fe843703          	ld	a4,-24(s0)
ffffffe0002012c0:	fe043783          	ld	a5,-32(s0)
ffffffe0002012c4:	e8e7f0e3          	bgeu	a5,a4,ffffffe000201144 <create_mapping+0x54>
    }
}
ffffffe0002012c8:	00000013          	nop
ffffffe0002012cc:	00000013          	nop
ffffffe0002012d0:	08813083          	ld	ra,136(sp)
ffffffe0002012d4:	08013403          	ld	s0,128(sp)
ffffffe0002012d8:	09010113          	addi	sp,sp,144
ffffffe0002012dc:	00008067          	ret

ffffffe0002012e0 <setup_vm_final>:

void setup_vm_final() {
ffffffe0002012e0:	fd010113          	addi	sp,sp,-48
ffffffe0002012e4:	02113423          	sd	ra,40(sp)
ffffffe0002012e8:	02813023          	sd	s0,32(sp)
ffffffe0002012ec:	03010413          	addi	s0,sp,48
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe0002012f0:	00001637          	lui	a2,0x1
ffffffe0002012f4:	00000593          	li	a1,0
ffffffe0002012f8:	00007517          	auipc	a0,0x7
ffffffe0002012fc:	d0850513          	addi	a0,a0,-760 # ffffffe000208000 <swapper_pg_dir>
ffffffe000201300:	144010ef          	jal	ffffffe000202444 <memset>
    // mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
ffffffe000201304:	fffff597          	auipc	a1,0xfffff
ffffffe000201308:	cfc58593          	addi	a1,a1,-772 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
ffffffe00020130c:	fffff717          	auipc	a4,0xfffff
ffffffe000201310:	cf470713          	addi	a4,a4,-780 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201314:	04100793          	li	a5,65
ffffffe000201318:	01f79793          	slli	a5,a5,0x1f
ffffffe00020131c:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe000201320:	00001717          	auipc	a4,0x1
ffffffe000201324:	19470713          	addi	a4,a4,404 # ffffffe0002024b4 <_etext>
ffffffe000201328:	fffff797          	auipc	a5,0xfffff
ffffffe00020132c:	cd878793          	addi	a5,a5,-808 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe000201330:	40f707b3          	sub	a5,a4,a5
ffffffe000201334:	00b00713          	li	a4,11
ffffffe000201338:	00078693          	mv	a3,a5
ffffffe00020133c:	00007517          	auipc	a0,0x7
ffffffe000201340:	cc450513          	addi	a0,a0,-828 # ffffffe000208000 <swapper_pg_dir>
ffffffe000201344:	dadff0ef          	jal	ffffffe0002010f0 <create_mapping>
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
ffffffe000201348:	00002597          	auipc	a1,0x2
ffffffe00020134c:	cb858593          	addi	a1,a1,-840 # ffffffe000203000 <_srodata>
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
ffffffe000201350:	00002717          	auipc	a4,0x2
ffffffe000201354:	cb070713          	addi	a4,a4,-848 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201358:	04100793          	li	a5,65
ffffffe00020135c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201360:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000201364:	00002717          	auipc	a4,0x2
ffffffe000201368:	ecc70713          	addi	a4,a4,-308 # ffffffe000203230 <_erodata>
ffffffe00020136c:	00002797          	auipc	a5,0x2
ffffffe000201370:	c9478793          	addi	a5,a5,-876 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201374:	40f707b3          	sub	a5,a4,a5
ffffffe000201378:	00300713          	li	a4,3
ffffffe00020137c:	00078693          	mv	a3,a5
ffffffe000201380:	00007517          	auipc	a0,0x7
ffffffe000201384:	c8050513          	addi	a0,a0,-896 # ffffffe000208000 <swapper_pg_dir>
ffffffe000201388:	d69ff0ef          	jal	ffffffe0002010f0 <create_mapping>
                    (uint64_t)_sdata,
                    pa_sdata,
                    PHY_END - pa_sdata,  // 正确大小
                    PTE_W | PTE_R | PTE_V);
    */
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
ffffffe00020138c:	00003717          	auipc	a4,0x3
ffffffe000201390:	c7470713          	addi	a4,a4,-908 # ffffffe000204000 <TIMECLOCK>
ffffffe000201394:	04100793          	li	a5,65
ffffffe000201398:	01f79793          	slli	a5,a5,0x1f
ffffffe00020139c:	00f707b3          	add	a5,a4,a5
ffffffe0002013a0:	fef43423          	sd	a5,-24(s0)
    create_mapping(swapper_pg_dir,
ffffffe0002013a4:	00003597          	auipc	a1,0x3
ffffffe0002013a8:	c5c58593          	addi	a1,a1,-932 # ffffffe000204000 <TIMECLOCK>
ffffffe0002013ac:	fe843603          	ld	a2,-24(s0)
                   (uint64_t)_sdata,
                   pa_sdata,
                   PHY_END - pa_sdata,
ffffffe0002013b0:	01100793          	li	a5,17
ffffffe0002013b4:	01b79713          	slli	a4,a5,0x1b
ffffffe0002013b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002013bc:	40f707b3          	sub	a5,a4,a5
    create_mapping(swapper_pg_dir,
ffffffe0002013c0:	00700713          	li	a4,7
ffffffe0002013c4:	00078693          	mv	a3,a5
ffffffe0002013c8:	00007517          	auipc	a0,0x7
ffffffe0002013cc:	c3850513          	addi	a0,a0,-968 # ffffffe000208000 <swapper_pg_dir>
ffffffe0002013d0:	d21ff0ef          	jal	ffffffe0002010f0 <create_mapping>
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
ffffffe0002013d4:	00007717          	auipc	a4,0x7
ffffffe0002013d8:	c2c70713          	addi	a4,a4,-980 # ffffffe000208000 <swapper_pg_dir>
ffffffe0002013dc:	04100793          	li	a5,65
ffffffe0002013e0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002013e4:	00f707b3          	add	a5,a4,a5
ffffffe0002013e8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002013ec:	fef43023          	sd	a5,-32(s0)
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
ffffffe0002013f0:	fe043703          	ld	a4,-32(s0)
ffffffe0002013f4:	fff00793          	li	a5,-1
ffffffe0002013f8:	03f79793          	slli	a5,a5,0x3f
ffffffe0002013fc:	00f767b3          	or	a5,a4,a5
ffffffe000201400:	fcf43c23          	sd	a5,-40(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_val));
ffffffe000201404:	fd843783          	ld	a5,-40(s0)
ffffffe000201408:	18079073          	csrw	satp,a5
    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe00020140c:	12000073          	sfence.vma
    return;
ffffffe000201410:	00000013          	nop
ffffffe000201414:	02813083          	ld	ra,40(sp)
ffffffe000201418:	02013403          	ld	s0,32(sp)
ffffffe00020141c:	03010113          	addi	sp,sp,48
ffffffe000201420:	00008067          	ret

ffffffe000201424 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
ffffffe000201424:	ff010113          	addi	sp,sp,-16
ffffffe000201428:	00113423          	sd	ra,8(sp)
ffffffe00020142c:	00813023          	sd	s0,0(sp)
ffffffe000201430:	01010413          	addi	s0,sp,16
    // printk("2024");
    // printk(" ZJU Operating System\n");
    test();
ffffffe000201434:	01c000ef          	jal	ffffffe000201450 <test>
    return 0;
ffffffe000201438:	00000793          	li	a5,0
ffffffe00020143c:	00078513          	mv	a0,a5
ffffffe000201440:	00813083          	ld	ra,8(sp)
ffffffe000201444:	00013403          	ld	s0,0(sp)
ffffffe000201448:	01010113          	addi	sp,sp,16
ffffffe00020144c:	00008067          	ret

ffffffe000201450 <test>:
// }




void test() {
ffffffe000201450:	fe010113          	addi	sp,sp,-32
ffffffe000201454:	00813c23          	sd	s0,24(sp)
ffffffe000201458:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
ffffffe00020145c:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
ffffffe000201460:	fec42783          	lw	a5,-20(s0)
ffffffe000201464:	0017879b          	addiw	a5,a5,1
ffffffe000201468:	fef42623          	sw	a5,-20(s0)
ffffffe00020146c:	fec42783          	lw	a5,-20(s0)
ffffffe000201470:	00078713          	mv	a4,a5
ffffffe000201474:	1dcd67b7          	lui	a5,0x1dcd6
ffffffe000201478:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <PHY_SIZE+0x15cd6500>
ffffffe00020147c:	02f767bb          	remw	a5,a4,a5
ffffffe000201480:	0007879b          	sext.w	a5,a5
ffffffe000201484:	fc079ee3          	bnez	a5,ffffffe000201460 <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
ffffffe000201488:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
ffffffe00020148c:	fd5ff06f          	j	ffffffe000201460 <test+0x10>

ffffffe000201490 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000201490:	fe010113          	addi	sp,sp,-32
ffffffe000201494:	00113c23          	sd	ra,24(sp)
ffffffe000201498:	00813823          	sd	s0,16(sp)
ffffffe00020149c:	02010413          	addi	s0,sp,32
ffffffe0002014a0:	00050793          	mv	a5,a0
ffffffe0002014a4:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe0002014a8:	fec42783          	lw	a5,-20(s0)
ffffffe0002014ac:	0ff7f793          	zext.b	a5,a5
ffffffe0002014b0:	00078513          	mv	a0,a5
ffffffe0002014b4:	855ff0ef          	jal	ffffffe000200d08 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe0002014b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002014bc:	0ff7f793          	zext.b	a5,a5
ffffffe0002014c0:	0007879b          	sext.w	a5,a5
}
ffffffe0002014c4:	00078513          	mv	a0,a5
ffffffe0002014c8:	01813083          	ld	ra,24(sp)
ffffffe0002014cc:	01013403          	ld	s0,16(sp)
ffffffe0002014d0:	02010113          	addi	sp,sp,32
ffffffe0002014d4:	00008067          	ret

ffffffe0002014d8 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe0002014d8:	fe010113          	addi	sp,sp,-32
ffffffe0002014dc:	00813c23          	sd	s0,24(sp)
ffffffe0002014e0:	02010413          	addi	s0,sp,32
ffffffe0002014e4:	00050793          	mv	a5,a0
ffffffe0002014e8:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe0002014ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002014f0:	0007871b          	sext.w	a4,a5
ffffffe0002014f4:	02000793          	li	a5,32
ffffffe0002014f8:	02f70263          	beq	a4,a5,ffffffe00020151c <isspace+0x44>
ffffffe0002014fc:	fec42783          	lw	a5,-20(s0)
ffffffe000201500:	0007871b          	sext.w	a4,a5
ffffffe000201504:	00800793          	li	a5,8
ffffffe000201508:	00e7de63          	bge	a5,a4,ffffffe000201524 <isspace+0x4c>
ffffffe00020150c:	fec42783          	lw	a5,-20(s0)
ffffffe000201510:	0007871b          	sext.w	a4,a5
ffffffe000201514:	00d00793          	li	a5,13
ffffffe000201518:	00e7c663          	blt	a5,a4,ffffffe000201524 <isspace+0x4c>
ffffffe00020151c:	00100793          	li	a5,1
ffffffe000201520:	0080006f          	j	ffffffe000201528 <isspace+0x50>
ffffffe000201524:	00000793          	li	a5,0
}
ffffffe000201528:	00078513          	mv	a0,a5
ffffffe00020152c:	01813403          	ld	s0,24(sp)
ffffffe000201530:	02010113          	addi	sp,sp,32
ffffffe000201534:	00008067          	ret

ffffffe000201538 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000201538:	fb010113          	addi	sp,sp,-80
ffffffe00020153c:	04113423          	sd	ra,72(sp)
ffffffe000201540:	04813023          	sd	s0,64(sp)
ffffffe000201544:	05010413          	addi	s0,sp,80
ffffffe000201548:	fca43423          	sd	a0,-56(s0)
ffffffe00020154c:	fcb43023          	sd	a1,-64(s0)
ffffffe000201550:	00060793          	mv	a5,a2
ffffffe000201554:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000201558:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe00020155c:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000201560:	fc843783          	ld	a5,-56(s0)
ffffffe000201564:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000201568:	0100006f          	j	ffffffe000201578 <strtol+0x40>
        p++;
ffffffe00020156c:	fd843783          	ld	a5,-40(s0)
ffffffe000201570:	00178793          	addi	a5,a5,1
ffffffe000201574:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000201578:	fd843783          	ld	a5,-40(s0)
ffffffe00020157c:	0007c783          	lbu	a5,0(a5)
ffffffe000201580:	0007879b          	sext.w	a5,a5
ffffffe000201584:	00078513          	mv	a0,a5
ffffffe000201588:	f51ff0ef          	jal	ffffffe0002014d8 <isspace>
ffffffe00020158c:	00050793          	mv	a5,a0
ffffffe000201590:	fc079ee3          	bnez	a5,ffffffe00020156c <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000201594:	fd843783          	ld	a5,-40(s0)
ffffffe000201598:	0007c783          	lbu	a5,0(a5)
ffffffe00020159c:	00078713          	mv	a4,a5
ffffffe0002015a0:	02d00793          	li	a5,45
ffffffe0002015a4:	00f71e63          	bne	a4,a5,ffffffe0002015c0 <strtol+0x88>
        neg = true;
ffffffe0002015a8:	00100793          	li	a5,1
ffffffe0002015ac:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe0002015b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015b4:	00178793          	addi	a5,a5,1
ffffffe0002015b8:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002015bc:	0240006f          	j	ffffffe0002015e0 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe0002015c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002015c8:	00078713          	mv	a4,a5
ffffffe0002015cc:	02b00793          	li	a5,43
ffffffe0002015d0:	00f71863          	bne	a4,a5,ffffffe0002015e0 <strtol+0xa8>
        p++;
ffffffe0002015d4:	fd843783          	ld	a5,-40(s0)
ffffffe0002015d8:	00178793          	addi	a5,a5,1
ffffffe0002015dc:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe0002015e0:	fbc42783          	lw	a5,-68(s0)
ffffffe0002015e4:	0007879b          	sext.w	a5,a5
ffffffe0002015e8:	06079c63          	bnez	a5,ffffffe000201660 <strtol+0x128>
        if (*p == '0') {
ffffffe0002015ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002015f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002015f4:	00078713          	mv	a4,a5
ffffffe0002015f8:	03000793          	li	a5,48
ffffffe0002015fc:	04f71e63          	bne	a4,a5,ffffffe000201658 <strtol+0x120>
            p++;
ffffffe000201600:	fd843783          	ld	a5,-40(s0)
ffffffe000201604:	00178793          	addi	a5,a5,1
ffffffe000201608:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe00020160c:	fd843783          	ld	a5,-40(s0)
ffffffe000201610:	0007c783          	lbu	a5,0(a5)
ffffffe000201614:	00078713          	mv	a4,a5
ffffffe000201618:	07800793          	li	a5,120
ffffffe00020161c:	00f70c63          	beq	a4,a5,ffffffe000201634 <strtol+0xfc>
ffffffe000201620:	fd843783          	ld	a5,-40(s0)
ffffffe000201624:	0007c783          	lbu	a5,0(a5)
ffffffe000201628:	00078713          	mv	a4,a5
ffffffe00020162c:	05800793          	li	a5,88
ffffffe000201630:	00f71e63          	bne	a4,a5,ffffffe00020164c <strtol+0x114>
                base = 16;
ffffffe000201634:	01000793          	li	a5,16
ffffffe000201638:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe00020163c:	fd843783          	ld	a5,-40(s0)
ffffffe000201640:	00178793          	addi	a5,a5,1
ffffffe000201644:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201648:	0180006f          	j	ffffffe000201660 <strtol+0x128>
            } else {
                base = 8;
ffffffe00020164c:	00800793          	li	a5,8
ffffffe000201650:	faf42e23          	sw	a5,-68(s0)
ffffffe000201654:	00c0006f          	j	ffffffe000201660 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000201658:	00a00793          	li	a5,10
ffffffe00020165c:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000201660:	fd843783          	ld	a5,-40(s0)
ffffffe000201664:	0007c783          	lbu	a5,0(a5)
ffffffe000201668:	00078713          	mv	a4,a5
ffffffe00020166c:	02f00793          	li	a5,47
ffffffe000201670:	02e7f863          	bgeu	a5,a4,ffffffe0002016a0 <strtol+0x168>
ffffffe000201674:	fd843783          	ld	a5,-40(s0)
ffffffe000201678:	0007c783          	lbu	a5,0(a5)
ffffffe00020167c:	00078713          	mv	a4,a5
ffffffe000201680:	03900793          	li	a5,57
ffffffe000201684:	00e7ee63          	bltu	a5,a4,ffffffe0002016a0 <strtol+0x168>
            digit = *p - '0';
ffffffe000201688:	fd843783          	ld	a5,-40(s0)
ffffffe00020168c:	0007c783          	lbu	a5,0(a5)
ffffffe000201690:	0007879b          	sext.w	a5,a5
ffffffe000201694:	fd07879b          	addiw	a5,a5,-48
ffffffe000201698:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020169c:	0800006f          	j	ffffffe00020171c <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe0002016a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002016a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002016a8:	00078713          	mv	a4,a5
ffffffe0002016ac:	06000793          	li	a5,96
ffffffe0002016b0:	02e7f863          	bgeu	a5,a4,ffffffe0002016e0 <strtol+0x1a8>
ffffffe0002016b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002016b8:	0007c783          	lbu	a5,0(a5)
ffffffe0002016bc:	00078713          	mv	a4,a5
ffffffe0002016c0:	07a00793          	li	a5,122
ffffffe0002016c4:	00e7ee63          	bltu	a5,a4,ffffffe0002016e0 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe0002016c8:	fd843783          	ld	a5,-40(s0)
ffffffe0002016cc:	0007c783          	lbu	a5,0(a5)
ffffffe0002016d0:	0007879b          	sext.w	a5,a5
ffffffe0002016d4:	fa97879b          	addiw	a5,a5,-87
ffffffe0002016d8:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002016dc:	0400006f          	j	ffffffe00020171c <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe0002016e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002016e4:	0007c783          	lbu	a5,0(a5)
ffffffe0002016e8:	00078713          	mv	a4,a5
ffffffe0002016ec:	04000793          	li	a5,64
ffffffe0002016f0:	06e7f863          	bgeu	a5,a4,ffffffe000201760 <strtol+0x228>
ffffffe0002016f4:	fd843783          	ld	a5,-40(s0)
ffffffe0002016f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002016fc:	00078713          	mv	a4,a5
ffffffe000201700:	05a00793          	li	a5,90
ffffffe000201704:	04e7ee63          	bltu	a5,a4,ffffffe000201760 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe000201708:	fd843783          	ld	a5,-40(s0)
ffffffe00020170c:	0007c783          	lbu	a5,0(a5)
ffffffe000201710:	0007879b          	sext.w	a5,a5
ffffffe000201714:	fc97879b          	addiw	a5,a5,-55
ffffffe000201718:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe00020171c:	fd442783          	lw	a5,-44(s0)
ffffffe000201720:	00078713          	mv	a4,a5
ffffffe000201724:	fbc42783          	lw	a5,-68(s0)
ffffffe000201728:	0007071b          	sext.w	a4,a4
ffffffe00020172c:	0007879b          	sext.w	a5,a5
ffffffe000201730:	02f75663          	bge	a4,a5,ffffffe00020175c <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe000201734:	fbc42703          	lw	a4,-68(s0)
ffffffe000201738:	fe843783          	ld	a5,-24(s0)
ffffffe00020173c:	02f70733          	mul	a4,a4,a5
ffffffe000201740:	fd442783          	lw	a5,-44(s0)
ffffffe000201744:	00f707b3          	add	a5,a4,a5
ffffffe000201748:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe00020174c:	fd843783          	ld	a5,-40(s0)
ffffffe000201750:	00178793          	addi	a5,a5,1
ffffffe000201754:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000201758:	f09ff06f          	j	ffffffe000201660 <strtol+0x128>
            break;
ffffffe00020175c:	00000013          	nop
    }

    if (endptr) {
ffffffe000201760:	fc043783          	ld	a5,-64(s0)
ffffffe000201764:	00078863          	beqz	a5,ffffffe000201774 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000201768:	fc043783          	ld	a5,-64(s0)
ffffffe00020176c:	fd843703          	ld	a4,-40(s0)
ffffffe000201770:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000201774:	fe744783          	lbu	a5,-25(s0)
ffffffe000201778:	0ff7f793          	zext.b	a5,a5
ffffffe00020177c:	00078863          	beqz	a5,ffffffe00020178c <strtol+0x254>
ffffffe000201780:	fe843783          	ld	a5,-24(s0)
ffffffe000201784:	40f007b3          	neg	a5,a5
ffffffe000201788:	0080006f          	j	ffffffe000201790 <strtol+0x258>
ffffffe00020178c:	fe843783          	ld	a5,-24(s0)
}
ffffffe000201790:	00078513          	mv	a0,a5
ffffffe000201794:	04813083          	ld	ra,72(sp)
ffffffe000201798:	04013403          	ld	s0,64(sp)
ffffffe00020179c:	05010113          	addi	sp,sp,80
ffffffe0002017a0:	00008067          	ret

ffffffe0002017a4 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe0002017a4:	fd010113          	addi	sp,sp,-48
ffffffe0002017a8:	02113423          	sd	ra,40(sp)
ffffffe0002017ac:	02813023          	sd	s0,32(sp)
ffffffe0002017b0:	03010413          	addi	s0,sp,48
ffffffe0002017b4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002017b8:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe0002017bc:	fd043783          	ld	a5,-48(s0)
ffffffe0002017c0:	00079863          	bnez	a5,ffffffe0002017d0 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe0002017c4:	00002797          	auipc	a5,0x2
ffffffe0002017c8:	a1478793          	addi	a5,a5,-1516 # ffffffe0002031d8 <_srodata+0x1d8>
ffffffe0002017cc:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe0002017d0:	fd043783          	ld	a5,-48(s0)
ffffffe0002017d4:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe0002017d8:	0240006f          	j	ffffffe0002017fc <puts_wo_nl+0x58>
        putch(*p++);
ffffffe0002017dc:	fe843783          	ld	a5,-24(s0)
ffffffe0002017e0:	00178713          	addi	a4,a5,1
ffffffe0002017e4:	fee43423          	sd	a4,-24(s0)
ffffffe0002017e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002017ec:	0007871b          	sext.w	a4,a5
ffffffe0002017f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002017f4:	00070513          	mv	a0,a4
ffffffe0002017f8:	000780e7          	jalr	a5
    while (*p) {
ffffffe0002017fc:	fe843783          	ld	a5,-24(s0)
ffffffe000201800:	0007c783          	lbu	a5,0(a5)
ffffffe000201804:	fc079ce3          	bnez	a5,ffffffe0002017dc <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe000201808:	fe843703          	ld	a4,-24(s0)
ffffffe00020180c:	fd043783          	ld	a5,-48(s0)
ffffffe000201810:	40f707b3          	sub	a5,a4,a5
ffffffe000201814:	0007879b          	sext.w	a5,a5
}
ffffffe000201818:	00078513          	mv	a0,a5
ffffffe00020181c:	02813083          	ld	ra,40(sp)
ffffffe000201820:	02013403          	ld	s0,32(sp)
ffffffe000201824:	03010113          	addi	sp,sp,48
ffffffe000201828:	00008067          	ret

ffffffe00020182c <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe00020182c:	f9010113          	addi	sp,sp,-112
ffffffe000201830:	06113423          	sd	ra,104(sp)
ffffffe000201834:	06813023          	sd	s0,96(sp)
ffffffe000201838:	07010413          	addi	s0,sp,112
ffffffe00020183c:	faa43423          	sd	a0,-88(s0)
ffffffe000201840:	fab43023          	sd	a1,-96(s0)
ffffffe000201844:	00060793          	mv	a5,a2
ffffffe000201848:	f8d43823          	sd	a3,-112(s0)
ffffffe00020184c:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000201850:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201854:	0ff7f793          	zext.b	a5,a5
ffffffe000201858:	02078663          	beqz	a5,ffffffe000201884 <print_dec_int+0x58>
ffffffe00020185c:	fa043703          	ld	a4,-96(s0)
ffffffe000201860:	fff00793          	li	a5,-1
ffffffe000201864:	03f79793          	slli	a5,a5,0x3f
ffffffe000201868:	00f71e63          	bne	a4,a5,ffffffe000201884 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe00020186c:	00002597          	auipc	a1,0x2
ffffffe000201870:	97458593          	addi	a1,a1,-1676 # ffffffe0002031e0 <_srodata+0x1e0>
ffffffe000201874:	fa843503          	ld	a0,-88(s0)
ffffffe000201878:	f2dff0ef          	jal	ffffffe0002017a4 <puts_wo_nl>
ffffffe00020187c:	00050793          	mv	a5,a0
ffffffe000201880:	2a00006f          	j	ffffffe000201b20 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000201884:	f9043783          	ld	a5,-112(s0)
ffffffe000201888:	00c7a783          	lw	a5,12(a5)
ffffffe00020188c:	00079a63          	bnez	a5,ffffffe0002018a0 <print_dec_int+0x74>
ffffffe000201890:	fa043783          	ld	a5,-96(s0)
ffffffe000201894:	00079663          	bnez	a5,ffffffe0002018a0 <print_dec_int+0x74>
        return 0;
ffffffe000201898:	00000793          	li	a5,0
ffffffe00020189c:	2840006f          	j	ffffffe000201b20 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe0002018a0:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe0002018a4:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002018a8:	0ff7f793          	zext.b	a5,a5
ffffffe0002018ac:	02078063          	beqz	a5,ffffffe0002018cc <print_dec_int+0xa0>
ffffffe0002018b0:	fa043783          	ld	a5,-96(s0)
ffffffe0002018b4:	0007dc63          	bgez	a5,ffffffe0002018cc <print_dec_int+0xa0>
        neg = true;
ffffffe0002018b8:	00100793          	li	a5,1
ffffffe0002018bc:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe0002018c0:	fa043783          	ld	a5,-96(s0)
ffffffe0002018c4:	40f007b3          	neg	a5,a5
ffffffe0002018c8:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe0002018cc:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe0002018d0:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002018d4:	0ff7f793          	zext.b	a5,a5
ffffffe0002018d8:	02078863          	beqz	a5,ffffffe000201908 <print_dec_int+0xdc>
ffffffe0002018dc:	fef44783          	lbu	a5,-17(s0)
ffffffe0002018e0:	0ff7f793          	zext.b	a5,a5
ffffffe0002018e4:	00079e63          	bnez	a5,ffffffe000201900 <print_dec_int+0xd4>
ffffffe0002018e8:	f9043783          	ld	a5,-112(s0)
ffffffe0002018ec:	0057c783          	lbu	a5,5(a5)
ffffffe0002018f0:	00079863          	bnez	a5,ffffffe000201900 <print_dec_int+0xd4>
ffffffe0002018f4:	f9043783          	ld	a5,-112(s0)
ffffffe0002018f8:	0047c783          	lbu	a5,4(a5)
ffffffe0002018fc:	00078663          	beqz	a5,ffffffe000201908 <print_dec_int+0xdc>
ffffffe000201900:	00100793          	li	a5,1
ffffffe000201904:	0080006f          	j	ffffffe00020190c <print_dec_int+0xe0>
ffffffe000201908:	00000793          	li	a5,0
ffffffe00020190c:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000201910:	fd744783          	lbu	a5,-41(s0)
ffffffe000201914:	0017f793          	andi	a5,a5,1
ffffffe000201918:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe00020191c:	fa043703          	ld	a4,-96(s0)
ffffffe000201920:	00a00793          	li	a5,10
ffffffe000201924:	02f777b3          	remu	a5,a4,a5
ffffffe000201928:	0ff7f713          	zext.b	a4,a5
ffffffe00020192c:	fe842783          	lw	a5,-24(s0)
ffffffe000201930:	0017869b          	addiw	a3,a5,1
ffffffe000201934:	fed42423          	sw	a3,-24(s0)
ffffffe000201938:	0307071b          	addiw	a4,a4,48
ffffffe00020193c:	0ff77713          	zext.b	a4,a4
ffffffe000201940:	ff078793          	addi	a5,a5,-16
ffffffe000201944:	008787b3          	add	a5,a5,s0
ffffffe000201948:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe00020194c:	fa043703          	ld	a4,-96(s0)
ffffffe000201950:	00a00793          	li	a5,10
ffffffe000201954:	02f757b3          	divu	a5,a4,a5
ffffffe000201958:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe00020195c:	fa043783          	ld	a5,-96(s0)
ffffffe000201960:	fa079ee3          	bnez	a5,ffffffe00020191c <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000201964:	f9043783          	ld	a5,-112(s0)
ffffffe000201968:	00c7a783          	lw	a5,12(a5)
ffffffe00020196c:	00078713          	mv	a4,a5
ffffffe000201970:	fff00793          	li	a5,-1
ffffffe000201974:	02f71063          	bne	a4,a5,ffffffe000201994 <print_dec_int+0x168>
ffffffe000201978:	f9043783          	ld	a5,-112(s0)
ffffffe00020197c:	0037c783          	lbu	a5,3(a5)
ffffffe000201980:	00078a63          	beqz	a5,ffffffe000201994 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000201984:	f9043783          	ld	a5,-112(s0)
ffffffe000201988:	0087a703          	lw	a4,8(a5)
ffffffe00020198c:	f9043783          	ld	a5,-112(s0)
ffffffe000201990:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000201994:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000201998:	f9043783          	ld	a5,-112(s0)
ffffffe00020199c:	0087a703          	lw	a4,8(a5)
ffffffe0002019a0:	fe842783          	lw	a5,-24(s0)
ffffffe0002019a4:	fcf42823          	sw	a5,-48(s0)
ffffffe0002019a8:	f9043783          	ld	a5,-112(s0)
ffffffe0002019ac:	00c7a783          	lw	a5,12(a5)
ffffffe0002019b0:	fcf42623          	sw	a5,-52(s0)
ffffffe0002019b4:	fd042783          	lw	a5,-48(s0)
ffffffe0002019b8:	00078593          	mv	a1,a5
ffffffe0002019bc:	fcc42783          	lw	a5,-52(s0)
ffffffe0002019c0:	00078613          	mv	a2,a5
ffffffe0002019c4:	0006069b          	sext.w	a3,a2
ffffffe0002019c8:	0005879b          	sext.w	a5,a1
ffffffe0002019cc:	00f6d463          	bge	a3,a5,ffffffe0002019d4 <print_dec_int+0x1a8>
ffffffe0002019d0:	00058613          	mv	a2,a1
ffffffe0002019d4:	0006079b          	sext.w	a5,a2
ffffffe0002019d8:	40f707bb          	subw	a5,a4,a5
ffffffe0002019dc:	0007871b          	sext.w	a4,a5
ffffffe0002019e0:	fd744783          	lbu	a5,-41(s0)
ffffffe0002019e4:	0007879b          	sext.w	a5,a5
ffffffe0002019e8:	40f707bb          	subw	a5,a4,a5
ffffffe0002019ec:	fef42023          	sw	a5,-32(s0)
ffffffe0002019f0:	0280006f          	j	ffffffe000201a18 <print_dec_int+0x1ec>
        putch(' ');
ffffffe0002019f4:	fa843783          	ld	a5,-88(s0)
ffffffe0002019f8:	02000513          	li	a0,32
ffffffe0002019fc:	000780e7          	jalr	a5
        ++written;
ffffffe000201a00:	fe442783          	lw	a5,-28(s0)
ffffffe000201a04:	0017879b          	addiw	a5,a5,1
ffffffe000201a08:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000201a0c:	fe042783          	lw	a5,-32(s0)
ffffffe000201a10:	fff7879b          	addiw	a5,a5,-1
ffffffe000201a14:	fef42023          	sw	a5,-32(s0)
ffffffe000201a18:	fe042783          	lw	a5,-32(s0)
ffffffe000201a1c:	0007879b          	sext.w	a5,a5
ffffffe000201a20:	fcf04ae3          	bgtz	a5,ffffffe0002019f4 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe000201a24:	fd744783          	lbu	a5,-41(s0)
ffffffe000201a28:	0ff7f793          	zext.b	a5,a5
ffffffe000201a2c:	04078463          	beqz	a5,ffffffe000201a74 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000201a30:	fef44783          	lbu	a5,-17(s0)
ffffffe000201a34:	0ff7f793          	zext.b	a5,a5
ffffffe000201a38:	00078663          	beqz	a5,ffffffe000201a44 <print_dec_int+0x218>
ffffffe000201a3c:	02d00793          	li	a5,45
ffffffe000201a40:	01c0006f          	j	ffffffe000201a5c <print_dec_int+0x230>
ffffffe000201a44:	f9043783          	ld	a5,-112(s0)
ffffffe000201a48:	0057c783          	lbu	a5,5(a5)
ffffffe000201a4c:	00078663          	beqz	a5,ffffffe000201a58 <print_dec_int+0x22c>
ffffffe000201a50:	02b00793          	li	a5,43
ffffffe000201a54:	0080006f          	j	ffffffe000201a5c <print_dec_int+0x230>
ffffffe000201a58:	02000793          	li	a5,32
ffffffe000201a5c:	fa843703          	ld	a4,-88(s0)
ffffffe000201a60:	00078513          	mv	a0,a5
ffffffe000201a64:	000700e7          	jalr	a4
        ++written;
ffffffe000201a68:	fe442783          	lw	a5,-28(s0)
ffffffe000201a6c:	0017879b          	addiw	a5,a5,1
ffffffe000201a70:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000201a74:	fe842783          	lw	a5,-24(s0)
ffffffe000201a78:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201a7c:	0280006f          	j	ffffffe000201aa4 <print_dec_int+0x278>
        putch('0');
ffffffe000201a80:	fa843783          	ld	a5,-88(s0)
ffffffe000201a84:	03000513          	li	a0,48
ffffffe000201a88:	000780e7          	jalr	a5
        ++written;
ffffffe000201a8c:	fe442783          	lw	a5,-28(s0)
ffffffe000201a90:	0017879b          	addiw	a5,a5,1
ffffffe000201a94:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000201a98:	fdc42783          	lw	a5,-36(s0)
ffffffe000201a9c:	0017879b          	addiw	a5,a5,1
ffffffe000201aa0:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201aa4:	f9043783          	ld	a5,-112(s0)
ffffffe000201aa8:	00c7a703          	lw	a4,12(a5)
ffffffe000201aac:	fd744783          	lbu	a5,-41(s0)
ffffffe000201ab0:	0007879b          	sext.w	a5,a5
ffffffe000201ab4:	40f707bb          	subw	a5,a4,a5
ffffffe000201ab8:	0007871b          	sext.w	a4,a5
ffffffe000201abc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201ac0:	0007879b          	sext.w	a5,a5
ffffffe000201ac4:	fae7cee3          	blt	a5,a4,ffffffe000201a80 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000201ac8:	fe842783          	lw	a5,-24(s0)
ffffffe000201acc:	fff7879b          	addiw	a5,a5,-1
ffffffe000201ad0:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201ad4:	03c0006f          	j	ffffffe000201b10 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000201ad8:	fd842783          	lw	a5,-40(s0)
ffffffe000201adc:	ff078793          	addi	a5,a5,-16
ffffffe000201ae0:	008787b3          	add	a5,a5,s0
ffffffe000201ae4:	fc87c783          	lbu	a5,-56(a5)
ffffffe000201ae8:	0007871b          	sext.w	a4,a5
ffffffe000201aec:	fa843783          	ld	a5,-88(s0)
ffffffe000201af0:	00070513          	mv	a0,a4
ffffffe000201af4:	000780e7          	jalr	a5
        ++written;
ffffffe000201af8:	fe442783          	lw	a5,-28(s0)
ffffffe000201afc:	0017879b          	addiw	a5,a5,1
ffffffe000201b00:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000201b04:	fd842783          	lw	a5,-40(s0)
ffffffe000201b08:	fff7879b          	addiw	a5,a5,-1
ffffffe000201b0c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201b10:	fd842783          	lw	a5,-40(s0)
ffffffe000201b14:	0007879b          	sext.w	a5,a5
ffffffe000201b18:	fc07d0e3          	bgez	a5,ffffffe000201ad8 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000201b1c:	fe442783          	lw	a5,-28(s0)
}
ffffffe000201b20:	00078513          	mv	a0,a5
ffffffe000201b24:	06813083          	ld	ra,104(sp)
ffffffe000201b28:	06013403          	ld	s0,96(sp)
ffffffe000201b2c:	07010113          	addi	sp,sp,112
ffffffe000201b30:	00008067          	ret

ffffffe000201b34 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000201b34:	f4010113          	addi	sp,sp,-192
ffffffe000201b38:	0a113c23          	sd	ra,184(sp)
ffffffe000201b3c:	0a813823          	sd	s0,176(sp)
ffffffe000201b40:	0c010413          	addi	s0,sp,192
ffffffe000201b44:	f4a43c23          	sd	a0,-168(s0)
ffffffe000201b48:	f4b43823          	sd	a1,-176(s0)
ffffffe000201b4c:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000201b50:	f8043023          	sd	zero,-128(s0)
ffffffe000201b54:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000201b58:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000201b5c:	7a40006f          	j	ffffffe000202300 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000201b60:	f8044783          	lbu	a5,-128(s0)
ffffffe000201b64:	72078e63          	beqz	a5,ffffffe0002022a0 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe000201b68:	f5043783          	ld	a5,-176(s0)
ffffffe000201b6c:	0007c783          	lbu	a5,0(a5)
ffffffe000201b70:	00078713          	mv	a4,a5
ffffffe000201b74:	02300793          	li	a5,35
ffffffe000201b78:	00f71863          	bne	a4,a5,ffffffe000201b88 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe000201b7c:	00100793          	li	a5,1
ffffffe000201b80:	f8f40123          	sb	a5,-126(s0)
ffffffe000201b84:	7700006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe000201b88:	f5043783          	ld	a5,-176(s0)
ffffffe000201b8c:	0007c783          	lbu	a5,0(a5)
ffffffe000201b90:	00078713          	mv	a4,a5
ffffffe000201b94:	03000793          	li	a5,48
ffffffe000201b98:	00f71863          	bne	a4,a5,ffffffe000201ba8 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe000201b9c:	00100793          	li	a5,1
ffffffe000201ba0:	f8f401a3          	sb	a5,-125(s0)
ffffffe000201ba4:	7500006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe000201ba8:	f5043783          	ld	a5,-176(s0)
ffffffe000201bac:	0007c783          	lbu	a5,0(a5)
ffffffe000201bb0:	00078713          	mv	a4,a5
ffffffe000201bb4:	06c00793          	li	a5,108
ffffffe000201bb8:	04f70063          	beq	a4,a5,ffffffe000201bf8 <vprintfmt+0xc4>
ffffffe000201bbc:	f5043783          	ld	a5,-176(s0)
ffffffe000201bc0:	0007c783          	lbu	a5,0(a5)
ffffffe000201bc4:	00078713          	mv	a4,a5
ffffffe000201bc8:	07a00793          	li	a5,122
ffffffe000201bcc:	02f70663          	beq	a4,a5,ffffffe000201bf8 <vprintfmt+0xc4>
ffffffe000201bd0:	f5043783          	ld	a5,-176(s0)
ffffffe000201bd4:	0007c783          	lbu	a5,0(a5)
ffffffe000201bd8:	00078713          	mv	a4,a5
ffffffe000201bdc:	07400793          	li	a5,116
ffffffe000201be0:	00f70c63          	beq	a4,a5,ffffffe000201bf8 <vprintfmt+0xc4>
ffffffe000201be4:	f5043783          	ld	a5,-176(s0)
ffffffe000201be8:	0007c783          	lbu	a5,0(a5)
ffffffe000201bec:	00078713          	mv	a4,a5
ffffffe000201bf0:	06a00793          	li	a5,106
ffffffe000201bf4:	00f71863          	bne	a4,a5,ffffffe000201c04 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000201bf8:	00100793          	li	a5,1
ffffffe000201bfc:	f8f400a3          	sb	a5,-127(s0)
ffffffe000201c00:	6f40006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000201c04:	f5043783          	ld	a5,-176(s0)
ffffffe000201c08:	0007c783          	lbu	a5,0(a5)
ffffffe000201c0c:	00078713          	mv	a4,a5
ffffffe000201c10:	02b00793          	li	a5,43
ffffffe000201c14:	00f71863          	bne	a4,a5,ffffffe000201c24 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000201c18:	00100793          	li	a5,1
ffffffe000201c1c:	f8f402a3          	sb	a5,-123(s0)
ffffffe000201c20:	6d40006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000201c24:	f5043783          	ld	a5,-176(s0)
ffffffe000201c28:	0007c783          	lbu	a5,0(a5)
ffffffe000201c2c:	00078713          	mv	a4,a5
ffffffe000201c30:	02000793          	li	a5,32
ffffffe000201c34:	00f71863          	bne	a4,a5,ffffffe000201c44 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000201c38:	00100793          	li	a5,1
ffffffe000201c3c:	f8f40223          	sb	a5,-124(s0)
ffffffe000201c40:	6b40006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000201c44:	f5043783          	ld	a5,-176(s0)
ffffffe000201c48:	0007c783          	lbu	a5,0(a5)
ffffffe000201c4c:	00078713          	mv	a4,a5
ffffffe000201c50:	02a00793          	li	a5,42
ffffffe000201c54:	00f71e63          	bne	a4,a5,ffffffe000201c70 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000201c58:	f4843783          	ld	a5,-184(s0)
ffffffe000201c5c:	00878713          	addi	a4,a5,8
ffffffe000201c60:	f4e43423          	sd	a4,-184(s0)
ffffffe000201c64:	0007a783          	lw	a5,0(a5)
ffffffe000201c68:	f8f42423          	sw	a5,-120(s0)
ffffffe000201c6c:	6880006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000201c70:	f5043783          	ld	a5,-176(s0)
ffffffe000201c74:	0007c783          	lbu	a5,0(a5)
ffffffe000201c78:	00078713          	mv	a4,a5
ffffffe000201c7c:	03000793          	li	a5,48
ffffffe000201c80:	04e7f663          	bgeu	a5,a4,ffffffe000201ccc <vprintfmt+0x198>
ffffffe000201c84:	f5043783          	ld	a5,-176(s0)
ffffffe000201c88:	0007c783          	lbu	a5,0(a5)
ffffffe000201c8c:	00078713          	mv	a4,a5
ffffffe000201c90:	03900793          	li	a5,57
ffffffe000201c94:	02e7ec63          	bltu	a5,a4,ffffffe000201ccc <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000201c98:	f5043783          	ld	a5,-176(s0)
ffffffe000201c9c:	f5040713          	addi	a4,s0,-176
ffffffe000201ca0:	00a00613          	li	a2,10
ffffffe000201ca4:	00070593          	mv	a1,a4
ffffffe000201ca8:	00078513          	mv	a0,a5
ffffffe000201cac:	88dff0ef          	jal	ffffffe000201538 <strtol>
ffffffe000201cb0:	00050793          	mv	a5,a0
ffffffe000201cb4:	0007879b          	sext.w	a5,a5
ffffffe000201cb8:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000201cbc:	f5043783          	ld	a5,-176(s0)
ffffffe000201cc0:	fff78793          	addi	a5,a5,-1
ffffffe000201cc4:	f4f43823          	sd	a5,-176(s0)
ffffffe000201cc8:	62c0006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000201ccc:	f5043783          	ld	a5,-176(s0)
ffffffe000201cd0:	0007c783          	lbu	a5,0(a5)
ffffffe000201cd4:	00078713          	mv	a4,a5
ffffffe000201cd8:	02e00793          	li	a5,46
ffffffe000201cdc:	06f71863          	bne	a4,a5,ffffffe000201d4c <vprintfmt+0x218>
                fmt++;
ffffffe000201ce0:	f5043783          	ld	a5,-176(s0)
ffffffe000201ce4:	00178793          	addi	a5,a5,1
ffffffe000201ce8:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000201cec:	f5043783          	ld	a5,-176(s0)
ffffffe000201cf0:	0007c783          	lbu	a5,0(a5)
ffffffe000201cf4:	00078713          	mv	a4,a5
ffffffe000201cf8:	02a00793          	li	a5,42
ffffffe000201cfc:	00f71e63          	bne	a4,a5,ffffffe000201d18 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe000201d00:	f4843783          	ld	a5,-184(s0)
ffffffe000201d04:	00878713          	addi	a4,a5,8
ffffffe000201d08:	f4e43423          	sd	a4,-184(s0)
ffffffe000201d0c:	0007a783          	lw	a5,0(a5)
ffffffe000201d10:	f8f42623          	sw	a5,-116(s0)
ffffffe000201d14:	5e00006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000201d18:	f5043783          	ld	a5,-176(s0)
ffffffe000201d1c:	f5040713          	addi	a4,s0,-176
ffffffe000201d20:	00a00613          	li	a2,10
ffffffe000201d24:	00070593          	mv	a1,a4
ffffffe000201d28:	00078513          	mv	a0,a5
ffffffe000201d2c:	80dff0ef          	jal	ffffffe000201538 <strtol>
ffffffe000201d30:	00050793          	mv	a5,a0
ffffffe000201d34:	0007879b          	sext.w	a5,a5
ffffffe000201d38:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000201d3c:	f5043783          	ld	a5,-176(s0)
ffffffe000201d40:	fff78793          	addi	a5,a5,-1
ffffffe000201d44:	f4f43823          	sd	a5,-176(s0)
ffffffe000201d48:	5ac0006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000201d4c:	f5043783          	ld	a5,-176(s0)
ffffffe000201d50:	0007c783          	lbu	a5,0(a5)
ffffffe000201d54:	00078713          	mv	a4,a5
ffffffe000201d58:	07800793          	li	a5,120
ffffffe000201d5c:	02f70663          	beq	a4,a5,ffffffe000201d88 <vprintfmt+0x254>
ffffffe000201d60:	f5043783          	ld	a5,-176(s0)
ffffffe000201d64:	0007c783          	lbu	a5,0(a5)
ffffffe000201d68:	00078713          	mv	a4,a5
ffffffe000201d6c:	05800793          	li	a5,88
ffffffe000201d70:	00f70c63          	beq	a4,a5,ffffffe000201d88 <vprintfmt+0x254>
ffffffe000201d74:	f5043783          	ld	a5,-176(s0)
ffffffe000201d78:	0007c783          	lbu	a5,0(a5)
ffffffe000201d7c:	00078713          	mv	a4,a5
ffffffe000201d80:	07000793          	li	a5,112
ffffffe000201d84:	30f71263          	bne	a4,a5,ffffffe000202088 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000201d88:	f5043783          	ld	a5,-176(s0)
ffffffe000201d8c:	0007c783          	lbu	a5,0(a5)
ffffffe000201d90:	00078713          	mv	a4,a5
ffffffe000201d94:	07000793          	li	a5,112
ffffffe000201d98:	00f70663          	beq	a4,a5,ffffffe000201da4 <vprintfmt+0x270>
ffffffe000201d9c:	f8144783          	lbu	a5,-127(s0)
ffffffe000201da0:	00078663          	beqz	a5,ffffffe000201dac <vprintfmt+0x278>
ffffffe000201da4:	00100793          	li	a5,1
ffffffe000201da8:	0080006f          	j	ffffffe000201db0 <vprintfmt+0x27c>
ffffffe000201dac:	00000793          	li	a5,0
ffffffe000201db0:	faf403a3          	sb	a5,-89(s0)
ffffffe000201db4:	fa744783          	lbu	a5,-89(s0)
ffffffe000201db8:	0017f793          	andi	a5,a5,1
ffffffe000201dbc:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe000201dc0:	fa744783          	lbu	a5,-89(s0)
ffffffe000201dc4:	0ff7f793          	zext.b	a5,a5
ffffffe000201dc8:	00078c63          	beqz	a5,ffffffe000201de0 <vprintfmt+0x2ac>
ffffffe000201dcc:	f4843783          	ld	a5,-184(s0)
ffffffe000201dd0:	00878713          	addi	a4,a5,8
ffffffe000201dd4:	f4e43423          	sd	a4,-184(s0)
ffffffe000201dd8:	0007b783          	ld	a5,0(a5)
ffffffe000201ddc:	01c0006f          	j	ffffffe000201df8 <vprintfmt+0x2c4>
ffffffe000201de0:	f4843783          	ld	a5,-184(s0)
ffffffe000201de4:	00878713          	addi	a4,a5,8
ffffffe000201de8:	f4e43423          	sd	a4,-184(s0)
ffffffe000201dec:	0007a783          	lw	a5,0(a5)
ffffffe000201df0:	02079793          	slli	a5,a5,0x20
ffffffe000201df4:	0207d793          	srli	a5,a5,0x20
ffffffe000201df8:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000201dfc:	f8c42783          	lw	a5,-116(s0)
ffffffe000201e00:	02079463          	bnez	a5,ffffffe000201e28 <vprintfmt+0x2f4>
ffffffe000201e04:	fe043783          	ld	a5,-32(s0)
ffffffe000201e08:	02079063          	bnez	a5,ffffffe000201e28 <vprintfmt+0x2f4>
ffffffe000201e0c:	f5043783          	ld	a5,-176(s0)
ffffffe000201e10:	0007c783          	lbu	a5,0(a5)
ffffffe000201e14:	00078713          	mv	a4,a5
ffffffe000201e18:	07000793          	li	a5,112
ffffffe000201e1c:	00f70663          	beq	a4,a5,ffffffe000201e28 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000201e20:	f8040023          	sb	zero,-128(s0)
ffffffe000201e24:	4d00006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000201e28:	f5043783          	ld	a5,-176(s0)
ffffffe000201e2c:	0007c783          	lbu	a5,0(a5)
ffffffe000201e30:	00078713          	mv	a4,a5
ffffffe000201e34:	07000793          	li	a5,112
ffffffe000201e38:	00f70a63          	beq	a4,a5,ffffffe000201e4c <vprintfmt+0x318>
ffffffe000201e3c:	f8244783          	lbu	a5,-126(s0)
ffffffe000201e40:	00078a63          	beqz	a5,ffffffe000201e54 <vprintfmt+0x320>
ffffffe000201e44:	fe043783          	ld	a5,-32(s0)
ffffffe000201e48:	00078663          	beqz	a5,ffffffe000201e54 <vprintfmt+0x320>
ffffffe000201e4c:	00100793          	li	a5,1
ffffffe000201e50:	0080006f          	j	ffffffe000201e58 <vprintfmt+0x324>
ffffffe000201e54:	00000793          	li	a5,0
ffffffe000201e58:	faf40323          	sb	a5,-90(s0)
ffffffe000201e5c:	fa644783          	lbu	a5,-90(s0)
ffffffe000201e60:	0017f793          	andi	a5,a5,1
ffffffe000201e64:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000201e68:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000201e6c:	f5043783          	ld	a5,-176(s0)
ffffffe000201e70:	0007c783          	lbu	a5,0(a5)
ffffffe000201e74:	00078713          	mv	a4,a5
ffffffe000201e78:	05800793          	li	a5,88
ffffffe000201e7c:	00f71863          	bne	a4,a5,ffffffe000201e8c <vprintfmt+0x358>
ffffffe000201e80:	00001797          	auipc	a5,0x1
ffffffe000201e84:	37878793          	addi	a5,a5,888 # ffffffe0002031f8 <upperxdigits.1>
ffffffe000201e88:	00c0006f          	j	ffffffe000201e94 <vprintfmt+0x360>
ffffffe000201e8c:	00001797          	auipc	a5,0x1
ffffffe000201e90:	38478793          	addi	a5,a5,900 # ffffffe000203210 <lowerxdigits.0>
ffffffe000201e94:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000201e98:	fe043783          	ld	a5,-32(s0)
ffffffe000201e9c:	00f7f793          	andi	a5,a5,15
ffffffe000201ea0:	f9843703          	ld	a4,-104(s0)
ffffffe000201ea4:	00f70733          	add	a4,a4,a5
ffffffe000201ea8:	fdc42783          	lw	a5,-36(s0)
ffffffe000201eac:	0017869b          	addiw	a3,a5,1
ffffffe000201eb0:	fcd42e23          	sw	a3,-36(s0)
ffffffe000201eb4:	00074703          	lbu	a4,0(a4)
ffffffe000201eb8:	ff078793          	addi	a5,a5,-16
ffffffe000201ebc:	008787b3          	add	a5,a5,s0
ffffffe000201ec0:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000201ec4:	fe043783          	ld	a5,-32(s0)
ffffffe000201ec8:	0047d793          	srli	a5,a5,0x4
ffffffe000201ecc:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000201ed0:	fe043783          	ld	a5,-32(s0)
ffffffe000201ed4:	fc0792e3          	bnez	a5,ffffffe000201e98 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000201ed8:	f8c42783          	lw	a5,-116(s0)
ffffffe000201edc:	00078713          	mv	a4,a5
ffffffe000201ee0:	fff00793          	li	a5,-1
ffffffe000201ee4:	02f71663          	bne	a4,a5,ffffffe000201f10 <vprintfmt+0x3dc>
ffffffe000201ee8:	f8344783          	lbu	a5,-125(s0)
ffffffe000201eec:	02078263          	beqz	a5,ffffffe000201f10 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000201ef0:	f8842703          	lw	a4,-120(s0)
ffffffe000201ef4:	fa644783          	lbu	a5,-90(s0)
ffffffe000201ef8:	0007879b          	sext.w	a5,a5
ffffffe000201efc:	0017979b          	slliw	a5,a5,0x1
ffffffe000201f00:	0007879b          	sext.w	a5,a5
ffffffe000201f04:	40f707bb          	subw	a5,a4,a5
ffffffe000201f08:	0007879b          	sext.w	a5,a5
ffffffe000201f0c:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000201f10:	f8842703          	lw	a4,-120(s0)
ffffffe000201f14:	fa644783          	lbu	a5,-90(s0)
ffffffe000201f18:	0007879b          	sext.w	a5,a5
ffffffe000201f1c:	0017979b          	slliw	a5,a5,0x1
ffffffe000201f20:	0007879b          	sext.w	a5,a5
ffffffe000201f24:	40f707bb          	subw	a5,a4,a5
ffffffe000201f28:	0007871b          	sext.w	a4,a5
ffffffe000201f2c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201f30:	f8f42a23          	sw	a5,-108(s0)
ffffffe000201f34:	f8c42783          	lw	a5,-116(s0)
ffffffe000201f38:	f8f42823          	sw	a5,-112(s0)
ffffffe000201f3c:	f9442783          	lw	a5,-108(s0)
ffffffe000201f40:	00078593          	mv	a1,a5
ffffffe000201f44:	f9042783          	lw	a5,-112(s0)
ffffffe000201f48:	00078613          	mv	a2,a5
ffffffe000201f4c:	0006069b          	sext.w	a3,a2
ffffffe000201f50:	0005879b          	sext.w	a5,a1
ffffffe000201f54:	00f6d463          	bge	a3,a5,ffffffe000201f5c <vprintfmt+0x428>
ffffffe000201f58:	00058613          	mv	a2,a1
ffffffe000201f5c:	0006079b          	sext.w	a5,a2
ffffffe000201f60:	40f707bb          	subw	a5,a4,a5
ffffffe000201f64:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201f68:	0280006f          	j	ffffffe000201f90 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000201f6c:	f5843783          	ld	a5,-168(s0)
ffffffe000201f70:	02000513          	li	a0,32
ffffffe000201f74:	000780e7          	jalr	a5
                    ++written;
ffffffe000201f78:	fec42783          	lw	a5,-20(s0)
ffffffe000201f7c:	0017879b          	addiw	a5,a5,1
ffffffe000201f80:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000201f84:	fd842783          	lw	a5,-40(s0)
ffffffe000201f88:	fff7879b          	addiw	a5,a5,-1
ffffffe000201f8c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201f90:	fd842783          	lw	a5,-40(s0)
ffffffe000201f94:	0007879b          	sext.w	a5,a5
ffffffe000201f98:	fcf04ae3          	bgtz	a5,ffffffe000201f6c <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000201f9c:	fa644783          	lbu	a5,-90(s0)
ffffffe000201fa0:	0ff7f793          	zext.b	a5,a5
ffffffe000201fa4:	04078463          	beqz	a5,ffffffe000201fec <vprintfmt+0x4b8>
                    putch('0');
ffffffe000201fa8:	f5843783          	ld	a5,-168(s0)
ffffffe000201fac:	03000513          	li	a0,48
ffffffe000201fb0:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000201fb4:	f5043783          	ld	a5,-176(s0)
ffffffe000201fb8:	0007c783          	lbu	a5,0(a5)
ffffffe000201fbc:	00078713          	mv	a4,a5
ffffffe000201fc0:	05800793          	li	a5,88
ffffffe000201fc4:	00f71663          	bne	a4,a5,ffffffe000201fd0 <vprintfmt+0x49c>
ffffffe000201fc8:	05800793          	li	a5,88
ffffffe000201fcc:	0080006f          	j	ffffffe000201fd4 <vprintfmt+0x4a0>
ffffffe000201fd0:	07800793          	li	a5,120
ffffffe000201fd4:	f5843703          	ld	a4,-168(s0)
ffffffe000201fd8:	00078513          	mv	a0,a5
ffffffe000201fdc:	000700e7          	jalr	a4
                    written += 2;
ffffffe000201fe0:	fec42783          	lw	a5,-20(s0)
ffffffe000201fe4:	0027879b          	addiw	a5,a5,2
ffffffe000201fe8:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000201fec:	fdc42783          	lw	a5,-36(s0)
ffffffe000201ff0:	fcf42a23          	sw	a5,-44(s0)
ffffffe000201ff4:	0280006f          	j	ffffffe00020201c <vprintfmt+0x4e8>
                    putch('0');
ffffffe000201ff8:	f5843783          	ld	a5,-168(s0)
ffffffe000201ffc:	03000513          	li	a0,48
ffffffe000202000:	000780e7          	jalr	a5
                    ++written;
ffffffe000202004:	fec42783          	lw	a5,-20(s0)
ffffffe000202008:	0017879b          	addiw	a5,a5,1
ffffffe00020200c:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000202010:	fd442783          	lw	a5,-44(s0)
ffffffe000202014:	0017879b          	addiw	a5,a5,1
ffffffe000202018:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020201c:	f8c42703          	lw	a4,-116(s0)
ffffffe000202020:	fd442783          	lw	a5,-44(s0)
ffffffe000202024:	0007879b          	sext.w	a5,a5
ffffffe000202028:	fce7c8e3          	blt	a5,a4,ffffffe000201ff8 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe00020202c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202030:	fff7879b          	addiw	a5,a5,-1
ffffffe000202034:	fcf42823          	sw	a5,-48(s0)
ffffffe000202038:	03c0006f          	j	ffffffe000202074 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe00020203c:	fd042783          	lw	a5,-48(s0)
ffffffe000202040:	ff078793          	addi	a5,a5,-16
ffffffe000202044:	008787b3          	add	a5,a5,s0
ffffffe000202048:	f807c783          	lbu	a5,-128(a5)
ffffffe00020204c:	0007871b          	sext.w	a4,a5
ffffffe000202050:	f5843783          	ld	a5,-168(s0)
ffffffe000202054:	00070513          	mv	a0,a4
ffffffe000202058:	000780e7          	jalr	a5
                    ++written;
ffffffe00020205c:	fec42783          	lw	a5,-20(s0)
ffffffe000202060:	0017879b          	addiw	a5,a5,1
ffffffe000202064:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202068:	fd042783          	lw	a5,-48(s0)
ffffffe00020206c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202070:	fcf42823          	sw	a5,-48(s0)
ffffffe000202074:	fd042783          	lw	a5,-48(s0)
ffffffe000202078:	0007879b          	sext.w	a5,a5
ffffffe00020207c:	fc07d0e3          	bgez	a5,ffffffe00020203c <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000202080:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202084:	2700006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202088:	f5043783          	ld	a5,-176(s0)
ffffffe00020208c:	0007c783          	lbu	a5,0(a5)
ffffffe000202090:	00078713          	mv	a4,a5
ffffffe000202094:	06400793          	li	a5,100
ffffffe000202098:	02f70663          	beq	a4,a5,ffffffe0002020c4 <vprintfmt+0x590>
ffffffe00020209c:	f5043783          	ld	a5,-176(s0)
ffffffe0002020a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002020a4:	00078713          	mv	a4,a5
ffffffe0002020a8:	06900793          	li	a5,105
ffffffe0002020ac:	00f70c63          	beq	a4,a5,ffffffe0002020c4 <vprintfmt+0x590>
ffffffe0002020b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002020b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002020b8:	00078713          	mv	a4,a5
ffffffe0002020bc:	07500793          	li	a5,117
ffffffe0002020c0:	08f71063          	bne	a4,a5,ffffffe000202140 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe0002020c4:	f8144783          	lbu	a5,-127(s0)
ffffffe0002020c8:	00078c63          	beqz	a5,ffffffe0002020e0 <vprintfmt+0x5ac>
ffffffe0002020cc:	f4843783          	ld	a5,-184(s0)
ffffffe0002020d0:	00878713          	addi	a4,a5,8
ffffffe0002020d4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002020d8:	0007b783          	ld	a5,0(a5)
ffffffe0002020dc:	0140006f          	j	ffffffe0002020f0 <vprintfmt+0x5bc>
ffffffe0002020e0:	f4843783          	ld	a5,-184(s0)
ffffffe0002020e4:	00878713          	addi	a4,a5,8
ffffffe0002020e8:	f4e43423          	sd	a4,-184(s0)
ffffffe0002020ec:	0007a783          	lw	a5,0(a5)
ffffffe0002020f0:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe0002020f4:	fa843583          	ld	a1,-88(s0)
ffffffe0002020f8:	f5043783          	ld	a5,-176(s0)
ffffffe0002020fc:	0007c783          	lbu	a5,0(a5)
ffffffe000202100:	0007871b          	sext.w	a4,a5
ffffffe000202104:	07500793          	li	a5,117
ffffffe000202108:	40f707b3          	sub	a5,a4,a5
ffffffe00020210c:	00f037b3          	snez	a5,a5
ffffffe000202110:	0ff7f793          	zext.b	a5,a5
ffffffe000202114:	f8040713          	addi	a4,s0,-128
ffffffe000202118:	00070693          	mv	a3,a4
ffffffe00020211c:	00078613          	mv	a2,a5
ffffffe000202120:	f5843503          	ld	a0,-168(s0)
ffffffe000202124:	f08ff0ef          	jal	ffffffe00020182c <print_dec_int>
ffffffe000202128:	00050793          	mv	a5,a0
ffffffe00020212c:	fec42703          	lw	a4,-20(s0)
ffffffe000202130:	00f707bb          	addw	a5,a4,a5
ffffffe000202134:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202138:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe00020213c:	1b80006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe000202140:	f5043783          	ld	a5,-176(s0)
ffffffe000202144:	0007c783          	lbu	a5,0(a5)
ffffffe000202148:	00078713          	mv	a4,a5
ffffffe00020214c:	06e00793          	li	a5,110
ffffffe000202150:	04f71c63          	bne	a4,a5,ffffffe0002021a8 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000202154:	f8144783          	lbu	a5,-127(s0)
ffffffe000202158:	02078463          	beqz	a5,ffffffe000202180 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe00020215c:	f4843783          	ld	a5,-184(s0)
ffffffe000202160:	00878713          	addi	a4,a5,8
ffffffe000202164:	f4e43423          	sd	a4,-184(s0)
ffffffe000202168:	0007b783          	ld	a5,0(a5)
ffffffe00020216c:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000202170:	fec42703          	lw	a4,-20(s0)
ffffffe000202174:	fb043783          	ld	a5,-80(s0)
ffffffe000202178:	00e7b023          	sd	a4,0(a5)
ffffffe00020217c:	0240006f          	j	ffffffe0002021a0 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000202180:	f4843783          	ld	a5,-184(s0)
ffffffe000202184:	00878713          	addi	a4,a5,8
ffffffe000202188:	f4e43423          	sd	a4,-184(s0)
ffffffe00020218c:	0007b783          	ld	a5,0(a5)
ffffffe000202190:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000202194:	fb843783          	ld	a5,-72(s0)
ffffffe000202198:	fec42703          	lw	a4,-20(s0)
ffffffe00020219c:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe0002021a0:	f8040023          	sb	zero,-128(s0)
ffffffe0002021a4:	1500006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe0002021a8:	f5043783          	ld	a5,-176(s0)
ffffffe0002021ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002021b0:	00078713          	mv	a4,a5
ffffffe0002021b4:	07300793          	li	a5,115
ffffffe0002021b8:	02f71e63          	bne	a4,a5,ffffffe0002021f4 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe0002021bc:	f4843783          	ld	a5,-184(s0)
ffffffe0002021c0:	00878713          	addi	a4,a5,8
ffffffe0002021c4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002021c8:	0007b783          	ld	a5,0(a5)
ffffffe0002021cc:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe0002021d0:	fc043583          	ld	a1,-64(s0)
ffffffe0002021d4:	f5843503          	ld	a0,-168(s0)
ffffffe0002021d8:	dccff0ef          	jal	ffffffe0002017a4 <puts_wo_nl>
ffffffe0002021dc:	00050793          	mv	a5,a0
ffffffe0002021e0:	fec42703          	lw	a4,-20(s0)
ffffffe0002021e4:	00f707bb          	addw	a5,a4,a5
ffffffe0002021e8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002021ec:	f8040023          	sb	zero,-128(s0)
ffffffe0002021f0:	1040006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe0002021f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002021f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002021fc:	00078713          	mv	a4,a5
ffffffe000202200:	06300793          	li	a5,99
ffffffe000202204:	02f71e63          	bne	a4,a5,ffffffe000202240 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe000202208:	f4843783          	ld	a5,-184(s0)
ffffffe00020220c:	00878713          	addi	a4,a5,8
ffffffe000202210:	f4e43423          	sd	a4,-184(s0)
ffffffe000202214:	0007a783          	lw	a5,0(a5)
ffffffe000202218:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe00020221c:	fcc42703          	lw	a4,-52(s0)
ffffffe000202220:	f5843783          	ld	a5,-168(s0)
ffffffe000202224:	00070513          	mv	a0,a4
ffffffe000202228:	000780e7          	jalr	a5
                ++written;
ffffffe00020222c:	fec42783          	lw	a5,-20(s0)
ffffffe000202230:	0017879b          	addiw	a5,a5,1
ffffffe000202234:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202238:	f8040023          	sb	zero,-128(s0)
ffffffe00020223c:	0b80006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe000202240:	f5043783          	ld	a5,-176(s0)
ffffffe000202244:	0007c783          	lbu	a5,0(a5)
ffffffe000202248:	00078713          	mv	a4,a5
ffffffe00020224c:	02500793          	li	a5,37
ffffffe000202250:	02f71263          	bne	a4,a5,ffffffe000202274 <vprintfmt+0x740>
                putch('%');
ffffffe000202254:	f5843783          	ld	a5,-168(s0)
ffffffe000202258:	02500513          	li	a0,37
ffffffe00020225c:	000780e7          	jalr	a5
                ++written;
ffffffe000202260:	fec42783          	lw	a5,-20(s0)
ffffffe000202264:	0017879b          	addiw	a5,a5,1
ffffffe000202268:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020226c:	f8040023          	sb	zero,-128(s0)
ffffffe000202270:	0840006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000202274:	f5043783          	ld	a5,-176(s0)
ffffffe000202278:	0007c783          	lbu	a5,0(a5)
ffffffe00020227c:	0007871b          	sext.w	a4,a5
ffffffe000202280:	f5843783          	ld	a5,-168(s0)
ffffffe000202284:	00070513          	mv	a0,a4
ffffffe000202288:	000780e7          	jalr	a5
                ++written;
ffffffe00020228c:	fec42783          	lw	a5,-20(s0)
ffffffe000202290:	0017879b          	addiw	a5,a5,1
ffffffe000202294:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202298:	f8040023          	sb	zero,-128(s0)
ffffffe00020229c:	0580006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe0002022a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002022a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002022a8:	00078713          	mv	a4,a5
ffffffe0002022ac:	02500793          	li	a5,37
ffffffe0002022b0:	02f71063          	bne	a4,a5,ffffffe0002022d0 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe0002022b4:	f8043023          	sd	zero,-128(s0)
ffffffe0002022b8:	f8043423          	sd	zero,-120(s0)
ffffffe0002022bc:	00100793          	li	a5,1
ffffffe0002022c0:	f8f40023          	sb	a5,-128(s0)
ffffffe0002022c4:	fff00793          	li	a5,-1
ffffffe0002022c8:	f8f42623          	sw	a5,-116(s0)
ffffffe0002022cc:	0280006f          	j	ffffffe0002022f4 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe0002022d0:	f5043783          	ld	a5,-176(s0)
ffffffe0002022d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002022d8:	0007871b          	sext.w	a4,a5
ffffffe0002022dc:	f5843783          	ld	a5,-168(s0)
ffffffe0002022e0:	00070513          	mv	a0,a4
ffffffe0002022e4:	000780e7          	jalr	a5
            ++written;
ffffffe0002022e8:	fec42783          	lw	a5,-20(s0)
ffffffe0002022ec:	0017879b          	addiw	a5,a5,1
ffffffe0002022f0:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002022f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002022f8:	00178793          	addi	a5,a5,1
ffffffe0002022fc:	f4f43823          	sd	a5,-176(s0)
ffffffe000202300:	f5043783          	ld	a5,-176(s0)
ffffffe000202304:	0007c783          	lbu	a5,0(a5)
ffffffe000202308:	84079ce3          	bnez	a5,ffffffe000201b60 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe00020230c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202310:	00078513          	mv	a0,a5
ffffffe000202314:	0b813083          	ld	ra,184(sp)
ffffffe000202318:	0b013403          	ld	s0,176(sp)
ffffffe00020231c:	0c010113          	addi	sp,sp,192
ffffffe000202320:	00008067          	ret

ffffffe000202324 <printk>:

int printk(const char* s, ...) {
ffffffe000202324:	f9010113          	addi	sp,sp,-112
ffffffe000202328:	02113423          	sd	ra,40(sp)
ffffffe00020232c:	02813023          	sd	s0,32(sp)
ffffffe000202330:	03010413          	addi	s0,sp,48
ffffffe000202334:	fca43c23          	sd	a0,-40(s0)
ffffffe000202338:	00b43423          	sd	a1,8(s0)
ffffffe00020233c:	00c43823          	sd	a2,16(s0)
ffffffe000202340:	00d43c23          	sd	a3,24(s0)
ffffffe000202344:	02e43023          	sd	a4,32(s0)
ffffffe000202348:	02f43423          	sd	a5,40(s0)
ffffffe00020234c:	03043823          	sd	a6,48(s0)
ffffffe000202350:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000202354:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000202358:	04040793          	addi	a5,s0,64
ffffffe00020235c:	fcf43823          	sd	a5,-48(s0)
ffffffe000202360:	fd043783          	ld	a5,-48(s0)
ffffffe000202364:	fc878793          	addi	a5,a5,-56
ffffffe000202368:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe00020236c:	fe043783          	ld	a5,-32(s0)
ffffffe000202370:	00078613          	mv	a2,a5
ffffffe000202374:	fd843583          	ld	a1,-40(s0)
ffffffe000202378:	fffff517          	auipc	a0,0xfffff
ffffffe00020237c:	11850513          	addi	a0,a0,280 # ffffffe000201490 <putc>
ffffffe000202380:	fb4ff0ef          	jal	ffffffe000201b34 <vprintfmt>
ffffffe000202384:	00050793          	mv	a5,a0
ffffffe000202388:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe00020238c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202390:	00078513          	mv	a0,a5
ffffffe000202394:	02813083          	ld	ra,40(sp)
ffffffe000202398:	02013403          	ld	s0,32(sp)
ffffffe00020239c:	07010113          	addi	sp,sp,112
ffffffe0002023a0:	00008067          	ret

ffffffe0002023a4 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe0002023a4:	fe010113          	addi	sp,sp,-32
ffffffe0002023a8:	00813c23          	sd	s0,24(sp)
ffffffe0002023ac:	02010413          	addi	s0,sp,32
ffffffe0002023b0:	00050793          	mv	a5,a0
ffffffe0002023b4:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe0002023b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002023bc:	fff7879b          	addiw	a5,a5,-1
ffffffe0002023c0:	0007879b          	sext.w	a5,a5
ffffffe0002023c4:	02079713          	slli	a4,a5,0x20
ffffffe0002023c8:	02075713          	srli	a4,a4,0x20
ffffffe0002023cc:	00004797          	auipc	a5,0x4
ffffffe0002023d0:	c4c78793          	addi	a5,a5,-948 # ffffffe000206018 <seed>
ffffffe0002023d4:	00e7b023          	sd	a4,0(a5)
}
ffffffe0002023d8:	00000013          	nop
ffffffe0002023dc:	01813403          	ld	s0,24(sp)
ffffffe0002023e0:	02010113          	addi	sp,sp,32
ffffffe0002023e4:	00008067          	ret

ffffffe0002023e8 <rand>:

int rand(void) {
ffffffe0002023e8:	ff010113          	addi	sp,sp,-16
ffffffe0002023ec:	00813423          	sd	s0,8(sp)
ffffffe0002023f0:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe0002023f4:	00004797          	auipc	a5,0x4
ffffffe0002023f8:	c2478793          	addi	a5,a5,-988 # ffffffe000206018 <seed>
ffffffe0002023fc:	0007b703          	ld	a4,0(a5)
ffffffe000202400:	00001797          	auipc	a5,0x1
ffffffe000202404:	e2878793          	addi	a5,a5,-472 # ffffffe000203228 <lowerxdigits.0+0x18>
ffffffe000202408:	0007b783          	ld	a5,0(a5)
ffffffe00020240c:	02f707b3          	mul	a5,a4,a5
ffffffe000202410:	00178713          	addi	a4,a5,1
ffffffe000202414:	00004797          	auipc	a5,0x4
ffffffe000202418:	c0478793          	addi	a5,a5,-1020 # ffffffe000206018 <seed>
ffffffe00020241c:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe000202420:	00004797          	auipc	a5,0x4
ffffffe000202424:	bf878793          	addi	a5,a5,-1032 # ffffffe000206018 <seed>
ffffffe000202428:	0007b783          	ld	a5,0(a5)
ffffffe00020242c:	0217d793          	srli	a5,a5,0x21
ffffffe000202430:	0007879b          	sext.w	a5,a5
}
ffffffe000202434:	00078513          	mv	a0,a5
ffffffe000202438:	00813403          	ld	s0,8(sp)
ffffffe00020243c:	01010113          	addi	sp,sp,16
ffffffe000202440:	00008067          	ret

ffffffe000202444 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000202444:	fc010113          	addi	sp,sp,-64
ffffffe000202448:	02813c23          	sd	s0,56(sp)
ffffffe00020244c:	04010413          	addi	s0,sp,64
ffffffe000202450:	fca43c23          	sd	a0,-40(s0)
ffffffe000202454:	00058793          	mv	a5,a1
ffffffe000202458:	fcc43423          	sd	a2,-56(s0)
ffffffe00020245c:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000202460:	fd843783          	ld	a5,-40(s0)
ffffffe000202464:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202468:	fe043423          	sd	zero,-24(s0)
ffffffe00020246c:	0280006f          	j	ffffffe000202494 <memset+0x50>
        s[i] = c;
ffffffe000202470:	fe043703          	ld	a4,-32(s0)
ffffffe000202474:	fe843783          	ld	a5,-24(s0)
ffffffe000202478:	00f707b3          	add	a5,a4,a5
ffffffe00020247c:	fd442703          	lw	a4,-44(s0)
ffffffe000202480:	0ff77713          	zext.b	a4,a4
ffffffe000202484:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202488:	fe843783          	ld	a5,-24(s0)
ffffffe00020248c:	00178793          	addi	a5,a5,1
ffffffe000202490:	fef43423          	sd	a5,-24(s0)
ffffffe000202494:	fe843703          	ld	a4,-24(s0)
ffffffe000202498:	fc843783          	ld	a5,-56(s0)
ffffffe00020249c:	fcf76ae3          	bltu	a4,a5,ffffffe000202470 <memset+0x2c>
    }
    return dest;
ffffffe0002024a0:	fd843783          	ld	a5,-40(s0)
}
ffffffe0002024a4:	00078513          	mv	a0,a5
ffffffe0002024a8:	03813403          	ld	s0,56(sp)
ffffffe0002024ac:	04010113          	addi	sp,sp,64
ffffffe0002024b0:	00008067          	ret
