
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
ffffffe000200008:	7e9000ef          	jal	ffffffe000200ff0 <setup_vm>
    call relocate
ffffffe00020000c:	04c000ef          	jal	ffffffe000200058 <relocate>
    call mm_init
ffffffe000200010:	528000ef          	jal	ffffffe000200538 <mm_init>

    call setup_vm_final
ffffffe000200014:	27c010ef          	jal	ffffffe000201290 <setup_vm_final>

    
    
    andi sp, sp, -16 # 栈顶对齐
ffffffe000200018:	ff017113          	andi	sp,sp,-16

    # 设置stvec = _traps
    la t0, _traps
ffffffe00020001c:	00000297          	auipc	t0,0x0
ffffffe000200020:	09028293          	addi	t0,t0,144 # ffffffe0002000ac <_traps>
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
ffffffe000200044:	435000ef          	jal	ffffffe000200c78 <sbi_set_timer>

    # 开启S态下的中断响应
    li t0, 1<<1
ffffffe000200048:	00200293          	li	t0,2
    csrs sstatus, t0 # 按位或，只修改sstatus[SIE]
ffffffe00020004c:	1002a073          	csrs	sstatus,t0

    call task_init
ffffffe000200050:	52c000ef          	jal	ffffffe00020057c <task_init>
    j start_kernel # 无条件跳转到内核启动函数start_kernel
ffffffe000200054:	3800106f          	j	ffffffe0002013d4 <start_kernel>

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

    la t3, 1f
ffffffe000200074:	00000e17          	auipc	t3,0x0
ffffffe000200078:	034e0e13          	addi	t3,t3,52 # ffffffe0002000a8 <relocate+0x50>
    add t3, t3, t0
ffffffe00020007c:	005e0e33          	add	t3,t3,t0
    csrw stvec, t3
ffffffe000200080:	105e1073          	csrw	stvec,t3

    # need a fence to ensure the new translations are in use
    sfence.vma zero, zero
ffffffe000200084:	12000073          	sfence.vma

    ###################### 
    #   YOUR CODE HERE   #
    ######################

    la t1, early_pgtbl
ffffffe000200088:	00007317          	auipc	t1,0x7
ffffffe00020008c:	f7830313          	addi	t1,t1,-136 # ffffffe000207000 <early_pgtbl>
    srli t1, t1, 12
ffffffe000200090:	00c35313          	srli	t1,t1,0xc
    li t2, 8 # sv39 寄存器
ffffffe000200094:	00800393          	li	t2,8
    slli t2, t2, 60 # 移到模式位位置
ffffffe000200098:	03c39393          	slli	t2,t2,0x3c
    or t2, t2, t1 # 组合模式位和页表PPN
ffffffe00020009c:	0063e3b3          	or	t2,t2,t1

    # 写入satp寄存器
    csrw satp, t2 # write to satp register
ffffffe0002000a0:	18039073          	csrw	satp,t2
    sfence.vma zero, zero
ffffffe0002000a4:	12000073          	sfence.vma
1:
    ret
ffffffe0002000a8:	00008067          	ret

ffffffe0002000ac <_traps>:
    .extern dummy
    .globl __switch_to
_traps:

    # 为保存寄存器预留栈空间
    addi sp, sp, -256
ffffffe0002000ac:	f0010113          	addi	sp,sp,-256 # ffffffe000205f00 <_sbss+0xf00>
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
ffffffe0002000b0:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
ffffffe0002000b4:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
ffffffe0002000b8:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
ffffffe0002000bc:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
ffffffe0002000c0:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
ffffffe0002000c4:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
ffffffe0002000c8:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
ffffffe0002000cc:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
ffffffe0002000d0:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
ffffffe0002000d4:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
ffffffe0002000d8:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
ffffffe0002000dc:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
ffffffe0002000e0:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
ffffffe0002000e4:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
ffffffe0002000e8:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
ffffffe0002000ec:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
ffffffe0002000f0:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
ffffffe0002000f4:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
ffffffe0002000f8:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
ffffffe0002000fc:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
ffffffe000200100:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
ffffffe000200104:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
ffffffe000200108:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
ffffffe00020010c:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
ffffffe000200110:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
ffffffe000200114:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
ffffffe000200118:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
ffffffe00020011c:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
ffffffe000200120:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
ffffffe000200124:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
ffffffe000200128:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
ffffffe00020012c:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
ffffffe000200130:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0
ffffffe000200134:	00028513          	mv	a0,t0
    mv a1, t1
ffffffe000200138:	00030593          	mv	a1,t1
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
ffffffe00020013c:	615000ef          	jal	ffffffe000200f50 <trap_handler>

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
ffffffe000200140:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
ffffffe000200144:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
ffffffe000200148:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
ffffffe00020014c:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
ffffffe000200150:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
ffffffe000200154:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
ffffffe000200158:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
ffffffe00020015c:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
ffffffe000200160:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
ffffffe000200164:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
ffffffe000200168:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
ffffffe00020016c:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
ffffffe000200170:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
ffffffe000200174:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
ffffffe000200178:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
ffffffe00020017c:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
ffffffe000200180:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
ffffffe000200184:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
ffffffe000200188:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
ffffffe00020018c:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
ffffffe000200190:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
ffffffe000200194:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
ffffffe000200198:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
ffffffe00020019c:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
ffffffe0002001a0:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
ffffffe0002001a4:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
ffffffe0002001a8:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
ffffffe0002001ac:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
ffffffe0002001b0:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
ffffffe0002001b4:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
ffffffe0002001b8:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
ffffffe0002001bc:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
ffffffe0002001c0:	10010113          	addi	sp,sp,256
    
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    

    sret
ffffffe0002001c4:	10200073          	sret

ffffffe0002001c8 <__dummy>:

    .global __dummy
__dummy:
    la t1, dummy
ffffffe0002001c8:	00000317          	auipc	t1,0x0
ffffffe0002001cc:	5b430313          	addi	t1,t1,1460 # ffffffe00020077c <dummy>
    csrw sepc , t1
ffffffe0002001d0:	14131073          	csrw	sepc,t1

    sret # CPU跳转到sepc指向的地址(即dummy函数)
ffffffe0002001d4:	10200073          	sret

ffffffe0002001d8 <__switch_to>:

#    ret # 跳转到ra指向的地址

__switch_to:
    # save state to prev process
    sd ra, 32(a0)
ffffffe0002001d8:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
ffffffe0002001dc:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
ffffffe0002001e0:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
ffffffe0002001e4:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
ffffffe0002001e8:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
ffffffe0002001ec:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
ffffffe0002001f0:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
ffffffe0002001f4:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
ffffffe0002001f8:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
ffffffe0002001fc:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
ffffffe000200200:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
ffffffe000200204:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
ffffffe000200208:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
ffffffe00020020c:	09b53423          	sd	s11,136(a0)

    # restore state from next process
    ld ra, 32(a1)
ffffffe000200210:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
ffffffe000200214:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
ffffffe000200218:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
ffffffe00020021c:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
ffffffe000200220:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
ffffffe000200224:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
ffffffe000200228:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
ffffffe00020022c:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
ffffffe000200230:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
ffffffe000200234:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
ffffffe000200238:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
ffffffe00020023c:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
ffffffe000200240:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
ffffffe000200244:	0885bd83          	ld	s11,136(a1)

ffffffe000200248:	00008067          	ret

ffffffe00020024c <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 1000000;

uint64_t get_cycles() {
ffffffe00020024c:	fe010113          	addi	sp,sp,-32
ffffffe000200250:	00813c23          	sd	s0,24(sp)
ffffffe000200254:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
ffffffe000200258:	c01027f3          	rdtime	a5
ffffffe00020025c:	fef43423          	sd	a5,-24(s0)
    return t;
ffffffe000200260:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200264:	00078513          	mv	a0,a5
ffffffe000200268:	01813403          	ld	s0,24(sp)
ffffffe00020026c:	02010113          	addi	sp,sp,32
ffffffe000200270:	00008067          	ret

ffffffe000200274 <clock_set_next_event>:

void clock_set_next_event() {
ffffffe000200274:	fe010113          	addi	sp,sp,-32
ffffffe000200278:	00113c23          	sd	ra,24(sp)
ffffffe00020027c:	00813823          	sd	s0,16(sp)
ffffffe000200280:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
ffffffe000200284:	fc9ff0ef          	jal	ffffffe00020024c <get_cycles>
ffffffe000200288:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
ffffffe00020028c:	00004797          	auipc	a5,0x4
ffffffe000200290:	d7478793          	addi	a5,a5,-652 # ffffffe000204000 <TIMECLOCK>
ffffffe000200294:	0007b783          	ld	a5,0(a5)
ffffffe000200298:	fe843703          	ld	a4,-24(s0)
ffffffe00020029c:	00f707b3          	add	a5,a4,a5
ffffffe0002002a0:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
ffffffe0002002a4:	fe043503          	ld	a0,-32(s0)
ffffffe0002002a8:	1d1000ef          	jal	ffffffe000200c78 <sbi_set_timer>
ffffffe0002002ac:	00000013          	nop
ffffffe0002002b0:	01813083          	ld	ra,24(sp)
ffffffe0002002b4:	01013403          	ld	s0,16(sp)
ffffffe0002002b8:	02010113          	addi	sp,sp,32
ffffffe0002002bc:	00008067          	ret

ffffffe0002002c0 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
ffffffe0002002c0:	fe010113          	addi	sp,sp,-32
ffffffe0002002c4:	00113c23          	sd	ra,24(sp)
ffffffe0002002c8:	00813823          	sd	s0,16(sp)
ffffffe0002002cc:	02010413          	addi	s0,sp,32
ffffffe0002002d0:	fea43423          	sd	a0,-24(s0)
ffffffe0002002d4:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
ffffffe0002002d8:	fe043603          	ld	a2,-32(s0)
ffffffe0002002dc:	fe843583          	ld	a1,-24(s0)
ffffffe0002002e0:	00003517          	auipc	a0,0x3
ffffffe0002002e4:	d2050513          	addi	a0,a0,-736 # ffffffe000203000 <_srodata>
ffffffe0002002e8:	7ed010ef          	jal	ffffffe0002022d4 <printk>
}
ffffffe0002002ec:	00000013          	nop
ffffffe0002002f0:	01813083          	ld	ra,24(sp)
ffffffe0002002f4:	01013403          	ld	s0,16(sp)
ffffffe0002002f8:	02010113          	addi	sp,sp,32
ffffffe0002002fc:	00008067          	ret

ffffffe000200300 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
ffffffe000200300:	fd010113          	addi	sp,sp,-48
ffffffe000200304:	02113423          	sd	ra,40(sp)
ffffffe000200308:	02813023          	sd	s0,32(sp)
ffffffe00020030c:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
ffffffe000200310:	105027f3          	csrr	a5,stvec
ffffffe000200314:	00078093          	mv	ra,a5
ffffffe000200318:	00008793          	mv	a5,ra
ffffffe00020031c:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
ffffffe000200320:	104027f3          	csrr	a5,sie
ffffffe000200324:	00078093          	mv	ra,a5
ffffffe000200328:	00008793          	mv	a5,ra
ffffffe00020032c:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
ffffffe000200330:	100027f3          	csrr	a5,sstatus
ffffffe000200334:	00078093          	mv	ra,a5
ffffffe000200338:	00008793          	mv	a5,ra
ffffffe00020033c:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
ffffffe000200340:	fe843583          	ld	a1,-24(s0)
ffffffe000200344:	00003517          	auipc	a0,0x3
ffffffe000200348:	ccc50513          	addi	a0,a0,-820 # ffffffe000203010 <_srodata+0x10>
ffffffe00020034c:	f75ff0ef          	jal	ffffffe0002002c0 <print_hex64>
    print_hex64("sie", siev);
ffffffe000200350:	fe043583          	ld	a1,-32(s0)
ffffffe000200354:	00003517          	auipc	a0,0x3
ffffffe000200358:	cc450513          	addi	a0,a0,-828 # ffffffe000203018 <_srodata+0x18>
ffffffe00020035c:	f65ff0ef          	jal	ffffffe0002002c0 <print_hex64>
    print_hex64("sstatus", sst);
ffffffe000200360:	fd843583          	ld	a1,-40(s0)
ffffffe000200364:	00003517          	auipc	a0,0x3
ffffffe000200368:	cbc50513          	addi	a0,a0,-836 # ffffffe000203020 <_srodata+0x20>
ffffffe00020036c:	f55ff0ef          	jal	ffffffe0002002c0 <print_hex64>
}
ffffffe000200370:	00000013          	nop
ffffffe000200374:	02813083          	ld	ra,40(sp)
ffffffe000200378:	02013403          	ld	s0,32(sp)
ffffffe00020037c:	03010113          	addi	sp,sp,48
ffffffe000200380:	00008067          	ret

ffffffe000200384 <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
ffffffe000200384:	fd010113          	addi	sp,sp,-48
ffffffe000200388:	02113423          	sd	ra,40(sp)
ffffffe00020038c:	02813023          	sd	s0,32(sp)
ffffffe000200390:	03010413          	addi	s0,sp,48
ffffffe000200394:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
ffffffe000200398:	fd843783          	ld	a5,-40(s0)
ffffffe00020039c:	fef43423          	sd	a5,-24(s0)
ffffffe0002003a0:	fe843783          	ld	a5,-24(s0)
ffffffe0002003a4:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
ffffffe0002003a8:	140027f3          	csrr	a5,sscratch
ffffffe0002003ac:	00078093          	mv	ra,a5
ffffffe0002003b0:	00008793          	mv	a5,ra
ffffffe0002003b4:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
ffffffe0002003b8:	fe043603          	ld	a2,-32(s0)
ffffffe0002003bc:	fd843583          	ld	a1,-40(s0)
ffffffe0002003c0:	00003517          	auipc	a0,0x3
ffffffe0002003c4:	c6850513          	addi	a0,a0,-920 # ffffffe000203028 <_srodata+0x28>
ffffffe0002003c8:	70d010ef          	jal	ffffffe0002022d4 <printk>
}
ffffffe0002003cc:	00000013          	nop
ffffffe0002003d0:	02813083          	ld	ra,40(sp)
ffffffe0002003d4:	02013403          	ld	s0,32(sp)
ffffffe0002003d8:	03010113          	addi	sp,sp,48
ffffffe0002003dc:	00008067          	ret

ffffffe0002003e0 <kalloc>:

struct {
    struct run *freelist;
} kmem;

void *kalloc() {
ffffffe0002003e0:	fe010113          	addi	sp,sp,-32
ffffffe0002003e4:	00113c23          	sd	ra,24(sp)
ffffffe0002003e8:	00813823          	sd	s0,16(sp)
ffffffe0002003ec:	02010413          	addi	s0,sp,32
    struct run *r;

    r = kmem.freelist;
ffffffe0002003f0:	00006797          	auipc	a5,0x6
ffffffe0002003f4:	c1078793          	addi	a5,a5,-1008 # ffffffe000206000 <kmem>
ffffffe0002003f8:	0007b783          	ld	a5,0(a5)
ffffffe0002003fc:	fef43423          	sd	a5,-24(s0)
    kmem.freelist = r->next;
ffffffe000200400:	fe843783          	ld	a5,-24(s0)
ffffffe000200404:	0007b703          	ld	a4,0(a5)
ffffffe000200408:	00006797          	auipc	a5,0x6
ffffffe00020040c:	bf878793          	addi	a5,a5,-1032 # ffffffe000206000 <kmem>
ffffffe000200410:	00e7b023          	sd	a4,0(a5)
    
    memset((void *)r, 0x0, PGSIZE);
ffffffe000200414:	00001637          	lui	a2,0x1
ffffffe000200418:	00000593          	li	a1,0
ffffffe00020041c:	fe843503          	ld	a0,-24(s0)
ffffffe000200420:	7d5010ef          	jal	ffffffe0002023f4 <memset>
    return (void *)r;
ffffffe000200424:	fe843783          	ld	a5,-24(s0)
}
ffffffe000200428:	00078513          	mv	a0,a5
ffffffe00020042c:	01813083          	ld	ra,24(sp)
ffffffe000200430:	01013403          	ld	s0,16(sp)
ffffffe000200434:	02010113          	addi	sp,sp,32
ffffffe000200438:	00008067          	ret

ffffffe00020043c <kfree>:

void kfree(void *addr) {
ffffffe00020043c:	fd010113          	addi	sp,sp,-48
ffffffe000200440:	02113423          	sd	ra,40(sp)
ffffffe000200444:	02813023          	sd	s0,32(sp)
ffffffe000200448:	03010413          	addi	s0,sp,48
ffffffe00020044c:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // PGSIZE align 
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
ffffffe000200450:	fd843783          	ld	a5,-40(s0)
ffffffe000200454:	00078693          	mv	a3,a5
ffffffe000200458:	fd840793          	addi	a5,s0,-40
ffffffe00020045c:	fffff737          	lui	a4,0xfffff
ffffffe000200460:	00e6f733          	and	a4,a3,a4
ffffffe000200464:	00e7b023          	sd	a4,0(a5)

    memset(addr, 0x0, (uint64_t)PGSIZE);
ffffffe000200468:	fd843783          	ld	a5,-40(s0)
ffffffe00020046c:	00001637          	lui	a2,0x1
ffffffe000200470:	00000593          	li	a1,0
ffffffe000200474:	00078513          	mv	a0,a5
ffffffe000200478:	77d010ef          	jal	ffffffe0002023f4 <memset>

    r = (struct run *)addr;
ffffffe00020047c:	fd843783          	ld	a5,-40(s0)
ffffffe000200480:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
ffffffe000200484:	00006797          	auipc	a5,0x6
ffffffe000200488:	b7c78793          	addi	a5,a5,-1156 # ffffffe000206000 <kmem>
ffffffe00020048c:	0007b703          	ld	a4,0(a5)
ffffffe000200490:	fe843783          	ld	a5,-24(s0)
ffffffe000200494:	00e7b023          	sd	a4,0(a5)
    kmem.freelist = r;
ffffffe000200498:	00006797          	auipc	a5,0x6
ffffffe00020049c:	b6878793          	addi	a5,a5,-1176 # ffffffe000206000 <kmem>
ffffffe0002004a0:	fe843703          	ld	a4,-24(s0)
ffffffe0002004a4:	00e7b023          	sd	a4,0(a5)

    return;
ffffffe0002004a8:	00000013          	nop
}
ffffffe0002004ac:	02813083          	ld	ra,40(sp)
ffffffe0002004b0:	02013403          	ld	s0,32(sp)
ffffffe0002004b4:	03010113          	addi	sp,sp,48
ffffffe0002004b8:	00008067          	ret

ffffffe0002004bc <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe0002004bc:	fd010113          	addi	sp,sp,-48
ffffffe0002004c0:	02113423          	sd	ra,40(sp)
ffffffe0002004c4:	02813023          	sd	s0,32(sp)
ffffffe0002004c8:	03010413          	addi	s0,sp,48
ffffffe0002004cc:	fca43c23          	sd	a0,-40(s0)
ffffffe0002004d0:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe0002004d4:	fd843703          	ld	a4,-40(s0)
ffffffe0002004d8:	000017b7          	lui	a5,0x1
ffffffe0002004dc:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe0002004e0:	00f70733          	add	a4,a4,a5
ffffffe0002004e4:	fffff7b7          	lui	a5,0xfffff
ffffffe0002004e8:	00f777b3          	and	a5,a4,a5
ffffffe0002004ec:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe0002004f0:	01c0006f          	j	ffffffe00020050c <kfreerange+0x50>
        kfree((void *)addr);
ffffffe0002004f4:	fe843503          	ld	a0,-24(s0)
ffffffe0002004f8:	f45ff0ef          	jal	ffffffe00020043c <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe0002004fc:	fe843703          	ld	a4,-24(s0)
ffffffe000200500:	000017b7          	lui	a5,0x1
ffffffe000200504:	00f707b3          	add	a5,a4,a5
ffffffe000200508:	fef43423          	sd	a5,-24(s0)
ffffffe00020050c:	fe843703          	ld	a4,-24(s0)
ffffffe000200510:	000017b7          	lui	a5,0x1
ffffffe000200514:	00f70733          	add	a4,a4,a5
ffffffe000200518:	fd043783          	ld	a5,-48(s0)
ffffffe00020051c:	fce7fce3          	bgeu	a5,a4,ffffffe0002004f4 <kfreerange+0x38>
    }
}
ffffffe000200520:	00000013          	nop
ffffffe000200524:	00000013          	nop
ffffffe000200528:	02813083          	ld	ra,40(sp)
ffffffe00020052c:	02013403          	ld	s0,32(sp)
ffffffe000200530:	03010113          	addi	sp,sp,48
ffffffe000200534:	00008067          	ret

ffffffe000200538 <mm_init>:

void mm_init(void) {
ffffffe000200538:	ff010113          	addi	sp,sp,-16
ffffffe00020053c:	00113423          	sd	ra,8(sp)
ffffffe000200540:	00813023          	sd	s0,0(sp)
ffffffe000200544:	01010413          	addi	s0,sp,16
    kfreerange(_ekernel, (char *)PHY_END + PA2VA_OFFSET);
ffffffe000200548:	c0100793          	li	a5,-1023
ffffffe00020054c:	01b79593          	slli	a1,a5,0x1b
ffffffe000200550:	00009517          	auipc	a0,0x9
ffffffe000200554:	ab050513          	addi	a0,a0,-1360 # ffffffe000209000 <_ebss>
ffffffe000200558:	f65ff0ef          	jal	ffffffe0002004bc <kfreerange>
    printk("...mm_init done!\n");
ffffffe00020055c:	00003517          	auipc	a0,0x3
ffffffe000200560:	af450513          	addi	a0,a0,-1292 # ffffffe000203050 <_srodata+0x50>
ffffffe000200564:	571010ef          	jal	ffffffe0002022d4 <printk>
}
ffffffe000200568:	00000013          	nop
ffffffe00020056c:	00813083          	ld	ra,8(sp)
ffffffe000200570:	00013403          	ld	s0,0(sp)
ffffffe000200574:	01010113          	addi	sp,sp,16
ffffffe000200578:	00008067          	ret

ffffffe00020057c <task_init>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init() {
ffffffe00020057c:	fe010113          	addi	sp,sp,-32
ffffffe000200580:	00113c23          	sd	ra,24(sp)
ffffffe000200584:	00813823          	sd	s0,16(sp)
ffffffe000200588:	02010413          	addi	s0,sp,32
    srand(2024);
ffffffe00020058c:	7e800513          	li	a0,2024
ffffffe000200590:	5c5010ef          	jal	ffffffe000202354 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
ffffffe000200594:	e4dff0ef          	jal	ffffffe0002003e0 <kalloc>
ffffffe000200598:	00050713          	mv	a4,a0
ffffffe00020059c:	00006797          	auipc	a5,0x6
ffffffe0002005a0:	a6c78793          	addi	a5,a5,-1428 # ffffffe000206008 <idle>
ffffffe0002005a4:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
ffffffe0002005a8:	00006797          	auipc	a5,0x6
ffffffe0002005ac:	a6078793          	addi	a5,a5,-1440 # ffffffe000206008 <idle>
ffffffe0002005b0:	0007b783          	ld	a5,0(a5)
ffffffe0002005b4:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
ffffffe0002005b8:	00006797          	auipc	a5,0x6
ffffffe0002005bc:	a5078793          	addi	a5,a5,-1456 # ffffffe000206008 <idle>
ffffffe0002005c0:	0007b783          	ld	a5,0(a5)
ffffffe0002005c4:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe0002005c8:	00006797          	auipc	a5,0x6
ffffffe0002005cc:	a4078793          	addi	a5,a5,-1472 # ffffffe000206008 <idle>
ffffffe0002005d0:	0007b783          	ld	a5,0(a5)
ffffffe0002005d4:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
ffffffe0002005d8:	00006797          	auipc	a5,0x6
ffffffe0002005dc:	a3078793          	addi	a5,a5,-1488 # ffffffe000206008 <idle>
ffffffe0002005e0:	0007b783          	ld	a5,0(a5)
ffffffe0002005e4:	0007bc23          	sd	zero,24(a5)
    current = idle;
ffffffe0002005e8:	00006797          	auipc	a5,0x6
ffffffe0002005ec:	a2078793          	addi	a5,a5,-1504 # ffffffe000206008 <idle>
ffffffe0002005f0:	0007b703          	ld	a4,0(a5)
ffffffe0002005f4:	00006797          	auipc	a5,0x6
ffffffe0002005f8:	a1c78793          	addi	a5,a5,-1508 # ffffffe000206010 <current>
ffffffe0002005fc:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200600:	00006797          	auipc	a5,0x6
ffffffe000200604:	a0878793          	addi	a5,a5,-1528 # ffffffe000206008 <idle>
ffffffe000200608:	0007b703          	ld	a4,0(a5)
ffffffe00020060c:	00006797          	auipc	a5,0x6
ffffffe000200610:	a1478793          	addi	a5,a5,-1516 # ffffffe000206020 <task>
ffffffe000200614:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
    for(int i = 1; i < NR_TASKS; i++){
ffffffe000200618:	00100793          	li	a5,1
ffffffe00020061c:	fef42623          	sw	a5,-20(s0)
ffffffe000200620:	12c0006f          	j	ffffffe00020074c <task_init+0x1d0>
        task[i] = (struct task_struct*)kalloc();
ffffffe000200624:	dbdff0ef          	jal	ffffffe0002003e0 <kalloc>
ffffffe000200628:	00050693          	mv	a3,a0
ffffffe00020062c:	00006717          	auipc	a4,0x6
ffffffe000200630:	9f470713          	addi	a4,a4,-1548 # ffffffe000206020 <task>
ffffffe000200634:	fec42783          	lw	a5,-20(s0)
ffffffe000200638:	00379793          	slli	a5,a5,0x3
ffffffe00020063c:	00f707b3          	add	a5,a4,a5
ffffffe000200640:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe000200644:	00006717          	auipc	a4,0x6
ffffffe000200648:	9dc70713          	addi	a4,a4,-1572 # ffffffe000206020 <task>
ffffffe00020064c:	fec42783          	lw	a5,-20(s0)
ffffffe000200650:	00379793          	slli	a5,a5,0x3
ffffffe000200654:	00f707b3          	add	a5,a4,a5
ffffffe000200658:	0007b783          	ld	a5,0(a5)
ffffffe00020065c:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe000200660:	00006717          	auipc	a4,0x6
ffffffe000200664:	9c070713          	addi	a4,a4,-1600 # ffffffe000206020 <task>
ffffffe000200668:	fec42783          	lw	a5,-20(s0)
ffffffe00020066c:	00379793          	slli	a5,a5,0x3
ffffffe000200670:	00f707b3          	add	a5,a4,a5
ffffffe000200674:	0007b783          	ld	a5,0(a5)
ffffffe000200678:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe00020067c:	51d010ef          	jal	ffffffe000202398 <rand>
ffffffe000200680:	00050793          	mv	a5,a0
ffffffe000200684:	00078713          	mv	a4,a5
ffffffe000200688:	00a00793          	li	a5,10
ffffffe00020068c:	02f767bb          	remw	a5,a4,a5
ffffffe000200690:	0007879b          	sext.w	a5,a5
ffffffe000200694:	0017879b          	addiw	a5,a5,1
ffffffe000200698:	0007869b          	sext.w	a3,a5
ffffffe00020069c:	00006717          	auipc	a4,0x6
ffffffe0002006a0:	98470713          	addi	a4,a4,-1660 # ffffffe000206020 <task>
ffffffe0002006a4:	fec42783          	lw	a5,-20(s0)
ffffffe0002006a8:	00379793          	slli	a5,a5,0x3
ffffffe0002006ac:	00f707b3          	add	a5,a4,a5
ffffffe0002006b0:	0007b783          	ld	a5,0(a5)
ffffffe0002006b4:	00068713          	mv	a4,a3
ffffffe0002006b8:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe0002006bc:	00006717          	auipc	a4,0x6
ffffffe0002006c0:	96470713          	addi	a4,a4,-1692 # ffffffe000206020 <task>
ffffffe0002006c4:	fec42783          	lw	a5,-20(s0)
ffffffe0002006c8:	00379793          	slli	a5,a5,0x3
ffffffe0002006cc:	00f707b3          	add	a5,a4,a5
ffffffe0002006d0:	0007b783          	ld	a5,0(a5)
ffffffe0002006d4:	fec42703          	lw	a4,-20(s0)
ffffffe0002006d8:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
ffffffe0002006dc:	00006717          	auipc	a4,0x6
ffffffe0002006e0:	94470713          	addi	a4,a4,-1724 # ffffffe000206020 <task>
ffffffe0002006e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002006e8:	00379793          	slli	a5,a5,0x3
ffffffe0002006ec:	00f707b3          	add	a5,a4,a5
ffffffe0002006f0:	0007b783          	ld	a5,0(a5)
ffffffe0002006f4:	00000717          	auipc	a4,0x0
ffffffe0002006f8:	ad470713          	addi	a4,a4,-1324 # ffffffe0002001c8 <__dummy>
ffffffe0002006fc:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;//Problem solving
ffffffe000200700:	00006717          	auipc	a4,0x6
ffffffe000200704:	92070713          	addi	a4,a4,-1760 # ffffffe000206020 <task>
ffffffe000200708:	fec42783          	lw	a5,-20(s0)
ffffffe00020070c:	00379793          	slli	a5,a5,0x3
ffffffe000200710:	00f707b3          	add	a5,a4,a5
ffffffe000200714:	0007b783          	ld	a5,0(a5)
ffffffe000200718:	00078693          	mv	a3,a5
ffffffe00020071c:	00006717          	auipc	a4,0x6
ffffffe000200720:	90470713          	addi	a4,a4,-1788 # ffffffe000206020 <task>
ffffffe000200724:	fec42783          	lw	a5,-20(s0)
ffffffe000200728:	00379793          	slli	a5,a5,0x3
ffffffe00020072c:	00f707b3          	add	a5,a4,a5
ffffffe000200730:	0007b783          	ld	a5,0(a5)
ffffffe000200734:	00001737          	lui	a4,0x1
ffffffe000200738:	00e68733          	add	a4,a3,a4
ffffffe00020073c:	02e7b423          	sd	a4,40(a5)
    for(int i = 1; i < NR_TASKS; i++){
ffffffe000200740:	fec42783          	lw	a5,-20(s0)
ffffffe000200744:	0017879b          	addiw	a5,a5,1
ffffffe000200748:	fef42623          	sw	a5,-20(s0)
ffffffe00020074c:	fec42783          	lw	a5,-20(s0)
ffffffe000200750:	0007871b          	sext.w	a4,a5
ffffffe000200754:	01f00793          	li	a5,31
ffffffe000200758:	ece7d6e3          	bge	a5,a4,ffffffe000200624 <task_init+0xa8>

        //printk("the initial ra is %p\n", task[i]->thread.ra);
    }

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
ffffffe00020075c:	00003517          	auipc	a0,0x3
ffffffe000200760:	90c50513          	addi	a0,a0,-1780 # ffffffe000203068 <_srodata+0x68>
ffffffe000200764:	371010ef          	jal	ffffffe0002022d4 <printk>
}
ffffffe000200768:	00000013          	nop
ffffffe00020076c:	01813083          	ld	ra,24(sp)
ffffffe000200770:	01013403          	ld	s0,16(sp)
ffffffe000200774:	02010113          	addi	sp,sp,32
ffffffe000200778:	00008067          	ret

ffffffe00020077c <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe00020077c:	fd010113          	addi	sp,sp,-48
ffffffe000200780:	02113423          	sd	ra,40(sp)
ffffffe000200784:	02813023          	sd	s0,32(sp)
ffffffe000200788:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
ffffffe00020078c:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe000200790:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000200794:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
ffffffe000200798:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
ffffffe00020079c:	fff00793          	li	a5,-1
ffffffe0002007a0:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002007a4:	fe442783          	lw	a5,-28(s0)
ffffffe0002007a8:	0007871b          	sext.w	a4,a5
ffffffe0002007ac:	fff00793          	li	a5,-1
ffffffe0002007b0:	00f70e63          	beq	a4,a5,ffffffe0002007cc <dummy+0x50>
ffffffe0002007b4:	00006797          	auipc	a5,0x6
ffffffe0002007b8:	85c78793          	addi	a5,a5,-1956 # ffffffe000206010 <current>
ffffffe0002007bc:	0007b783          	ld	a5,0(a5)
ffffffe0002007c0:	0087b703          	ld	a4,8(a5)
ffffffe0002007c4:	fe442783          	lw	a5,-28(s0)
ffffffe0002007c8:	fcf70ee3          	beq	a4,a5,ffffffe0002007a4 <dummy+0x28>
ffffffe0002007cc:	00006797          	auipc	a5,0x6
ffffffe0002007d0:	84478793          	addi	a5,a5,-1980 # ffffffe000206010 <current>
ffffffe0002007d4:	0007b783          	ld	a5,0(a5)
ffffffe0002007d8:	0087b783          	ld	a5,8(a5)
ffffffe0002007dc:	fc0784e3          	beqz	a5,ffffffe0002007a4 <dummy+0x28>
            if (current->counter == 1) {
ffffffe0002007e0:	00006797          	auipc	a5,0x6
ffffffe0002007e4:	83078793          	addi	a5,a5,-2000 # ffffffe000206010 <current>
ffffffe0002007e8:	0007b783          	ld	a5,0(a5)
ffffffe0002007ec:	0087b703          	ld	a4,8(a5)
ffffffe0002007f0:	00100793          	li	a5,1
ffffffe0002007f4:	00f71e63          	bne	a4,a5,ffffffe000200810 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
ffffffe0002007f8:	00006797          	auipc	a5,0x6
ffffffe0002007fc:	81878793          	addi	a5,a5,-2024 # ffffffe000206010 <current>
ffffffe000200800:	0007b783          	ld	a5,0(a5)
ffffffe000200804:	0087b703          	ld	a4,8(a5)
ffffffe000200808:	fff70713          	addi	a4,a4,-1 # fff <PGSIZE-0x1>
ffffffe00020080c:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
ffffffe000200810:	00006797          	auipc	a5,0x6
ffffffe000200814:	80078793          	addi	a5,a5,-2048 # ffffffe000206010 <current>
ffffffe000200818:	0007b783          	ld	a5,0(a5)
ffffffe00020081c:	0087b783          	ld	a5,8(a5)
ffffffe000200820:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe000200824:	fe843783          	ld	a5,-24(s0)
ffffffe000200828:	00178713          	addi	a4,a5,1
ffffffe00020082c:	fd843783          	ld	a5,-40(s0)
ffffffe000200830:	02f777b3          	remu	a5,a4,a5
ffffffe000200834:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe000200838:	00005797          	auipc	a5,0x5
ffffffe00020083c:	7d878793          	addi	a5,a5,2008 # ffffffe000206010 <current>
ffffffe000200840:	0007b783          	ld	a5,0(a5)
ffffffe000200844:	0187b703          	ld	a4,24(a5)
ffffffe000200848:	00005797          	auipc	a5,0x5
ffffffe00020084c:	7c878793          	addi	a5,a5,1992 # ffffffe000206010 <current>
ffffffe000200850:	0007b783          	ld	a5,0(a5)
ffffffe000200854:	0087b783          	ld	a5,8(a5)
ffffffe000200858:	00078693          	mv	a3,a5
ffffffe00020085c:	fe843603          	ld	a2,-24(s0)
ffffffe000200860:	00070593          	mv	a1,a4
ffffffe000200864:	00003517          	auipc	a0,0x3
ffffffe000200868:	83450513          	addi	a0,a0,-1996 # ffffffe000203098 <_srodata+0x98>
ffffffe00020086c:	269010ef          	jal	ffffffe0002022d4 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000200870:	f35ff06f          	j	ffffffe0002007a4 <dummy+0x28>

ffffffe000200874 <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
ffffffe000200874:	fd010113          	addi	sp,sp,-48
ffffffe000200878:	02113423          	sd	ra,40(sp)
ffffffe00020087c:	02813023          	sd	s0,32(sp)
ffffffe000200880:	03010413          	addi	s0,sp,48
ffffffe000200884:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
ffffffe000200888:	00005797          	auipc	a5,0x5
ffffffe00020088c:	78878793          	addi	a5,a5,1928 # ffffffe000206010 <current>
ffffffe000200890:	0007b783          	ld	a5,0(a5)
ffffffe000200894:	fd843703          	ld	a4,-40(s0)
ffffffe000200898:	08f70263          	beq	a4,a5,ffffffe00020091c <switch_to+0xa8>
        struct task_struct *prev = current;
ffffffe00020089c:	00005797          	auipc	a5,0x5
ffffffe0002008a0:	77478793          	addi	a5,a5,1908 # ffffffe000206010 <current>
ffffffe0002008a4:	0007b783          	ld	a5,0(a5)
ffffffe0002008a8:	fef43423          	sd	a5,-24(s0)
        current = next;
ffffffe0002008ac:	00005797          	auipc	a5,0x5
ffffffe0002008b0:	76478793          	addi	a5,a5,1892 # ffffffe000206010 <current>
ffffffe0002008b4:	fd843703          	ld	a4,-40(s0)
ffffffe0002008b8:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk("\n");
ffffffe0002008bc:	00003517          	auipc	a0,0x3
ffffffe0002008c0:	81c50513          	addi	a0,a0,-2020 # ffffffe0002030d8 <_srodata+0xd8>
ffffffe0002008c4:	211010ef          	jal	ffffffe0002022d4 <printk>
        printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
ffffffe0002008c8:	00005797          	auipc	a5,0x5
ffffffe0002008cc:	74878793          	addi	a5,a5,1864 # ffffffe000206010 <current>
ffffffe0002008d0:	0007b783          	ld	a5,0(a5)
ffffffe0002008d4:	0187b703          	ld	a4,24(a5)
ffffffe0002008d8:	00005797          	auipc	a5,0x5
ffffffe0002008dc:	73878793          	addi	a5,a5,1848 # ffffffe000206010 <current>
ffffffe0002008e0:	0007b783          	ld	a5,0(a5)
ffffffe0002008e4:	0107b603          	ld	a2,16(a5)
ffffffe0002008e8:	00005797          	auipc	a5,0x5
ffffffe0002008ec:	72878793          	addi	a5,a5,1832 # ffffffe000206010 <current>
ffffffe0002008f0:	0007b783          	ld	a5,0(a5)
ffffffe0002008f4:	0087b783          	ld	a5,8(a5)
ffffffe0002008f8:	00078693          	mv	a3,a5
ffffffe0002008fc:	00070593          	mv	a1,a4
ffffffe000200900:	00002517          	auipc	a0,0x2
ffffffe000200904:	7e050513          	addi	a0,a0,2016 # ffffffe0002030e0 <_srodata+0xe0>
ffffffe000200908:	1cd010ef          	jal	ffffffe0002022d4 <printk>
        __switch_to(prev, next);
ffffffe00020090c:	fd843583          	ld	a1,-40(s0)
ffffffe000200910:	fe843503          	ld	a0,-24(s0)
ffffffe000200914:	8c5ff0ef          	jal	ffffffe0002001d8 <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}
ffffffe000200918:	0100006f          	j	ffffffe000200928 <switch_to+0xb4>
        printk("switch_to: same task, no switch\n");
ffffffe00020091c:	00002517          	auipc	a0,0x2
ffffffe000200920:	7fc50513          	addi	a0,a0,2044 # ffffffe000203118 <_srodata+0x118>
ffffffe000200924:	1b1010ef          	jal	ffffffe0002022d4 <printk>
}
ffffffe000200928:	00000013          	nop
ffffffe00020092c:	02813083          	ld	ra,40(sp)
ffffffe000200930:	02013403          	ld	s0,32(sp)
ffffffe000200934:	03010113          	addi	sp,sp,48
ffffffe000200938:	00008067          	ret

ffffffe00020093c <do_timer>:
//     }

    
// }

void do_timer(){
ffffffe00020093c:	ff010113          	addi	sp,sp,-16
ffffffe000200940:	00113423          	sd	ra,8(sp)
ffffffe000200944:	00813023          	sd	s0,0(sp)
ffffffe000200948:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
ffffffe00020094c:	00005797          	auipc	a5,0x5
ffffffe000200950:	6c478793          	addi	a5,a5,1732 # ffffffe000206010 <current>
ffffffe000200954:	0007b703          	ld	a4,0(a5)
ffffffe000200958:	00005797          	auipc	a5,0x5
ffffffe00020095c:	6b078793          	addi	a5,a5,1712 # ffffffe000206008 <idle>
ffffffe000200960:	0007b783          	ld	a5,0(a5)
ffffffe000200964:	00f70c63          	beq	a4,a5,ffffffe00020097c <do_timer+0x40>
ffffffe000200968:	00005797          	auipc	a5,0x5
ffffffe00020096c:	6a878793          	addi	a5,a5,1704 # ffffffe000206010 <current>
ffffffe000200970:	0007b783          	ld	a5,0(a5)
ffffffe000200974:	0087b783          	ld	a5,8(a5)
ffffffe000200978:	00079663          	bnez	a5,ffffffe000200984 <do_timer+0x48>
        //printk("1\n");
        schedule();
ffffffe00020097c:	040000ef          	jal	ffffffe0002009bc <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
ffffffe000200980:	0280006f          	j	ffffffe0002009a8 <do_timer+0x6c>
    else if(--current->counter == 0) 
ffffffe000200984:	00005797          	auipc	a5,0x5
ffffffe000200988:	68c78793          	addi	a5,a5,1676 # ffffffe000206010 <current>
ffffffe00020098c:	0007b783          	ld	a5,0(a5)
ffffffe000200990:	0087b703          	ld	a4,8(a5)
ffffffe000200994:	fff70713          	addi	a4,a4,-1
ffffffe000200998:	00e7b423          	sd	a4,8(a5)
ffffffe00020099c:	0087b783          	ld	a5,8(a5)
ffffffe0002009a0:	00079463          	bnez	a5,ffffffe0002009a8 <do_timer+0x6c>
        schedule();
ffffffe0002009a4:	018000ef          	jal	ffffffe0002009bc <schedule>
}
ffffffe0002009a8:	00000013          	nop
ffffffe0002009ac:	00813083          	ld	ra,8(sp)
ffffffe0002009b0:	00013403          	ld	s0,0(sp)
ffffffe0002009b4:	01010113          	addi	sp,sp,16
ffffffe0002009b8:	00008067          	ret

ffffffe0002009bc <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
ffffffe0002009bc:	fe010113          	addi	sp,sp,-32
ffffffe0002009c0:	00113c23          	sd	ra,24(sp)
ffffffe0002009c4:	00813823          	sd	s0,16(sp)
ffffffe0002009c8:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
ffffffe0002009cc:	fe042423          	sw	zero,-24(s0)
        c = 0;
ffffffe0002009d0:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < NR_TASKS; i++){
ffffffe0002009d4:	fe042623          	sw	zero,-20(s0)
ffffffe0002009d8:	0a80006f          	j	ffffffe000200a80 <schedule+0xc4>
            if(!task[i]) {
ffffffe0002009dc:	00005717          	auipc	a4,0x5
ffffffe0002009e0:	64470713          	addi	a4,a4,1604 # ffffffe000206020 <task>
ffffffe0002009e4:	fec42783          	lw	a5,-20(s0)
ffffffe0002009e8:	00379793          	slli	a5,a5,0x3
ffffffe0002009ec:	00f707b3          	add	a5,a4,a5
ffffffe0002009f0:	0007b783          	ld	a5,0(a5)
ffffffe0002009f4:	06078e63          	beqz	a5,ffffffe000200a70 <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
ffffffe0002009f8:	00005717          	auipc	a4,0x5
ffffffe0002009fc:	62870713          	addi	a4,a4,1576 # ffffffe000206020 <task>
ffffffe000200a00:	fec42783          	lw	a5,-20(s0)
ffffffe000200a04:	00379793          	slli	a5,a5,0x3
ffffffe000200a08:	00f707b3          	add	a5,a4,a5
ffffffe000200a0c:	0007b783          	ld	a5,0(a5)
ffffffe000200a10:	0007b783          	ld	a5,0(a5)
ffffffe000200a14:	06079063          	bnez	a5,ffffffe000200a74 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
ffffffe000200a18:	fe043783          	ld	a5,-32(s0)
ffffffe000200a1c:	02078463          	beqz	a5,ffffffe000200a44 <schedule+0x88>
ffffffe000200a20:	00005717          	auipc	a4,0x5
ffffffe000200a24:	60070713          	addi	a4,a4,1536 # ffffffe000206020 <task>
ffffffe000200a28:	fec42783          	lw	a5,-20(s0)
ffffffe000200a2c:	00379793          	slli	a5,a5,0x3
ffffffe000200a30:	00f707b3          	add	a5,a4,a5
ffffffe000200a34:	0007b783          	ld	a5,0(a5)
ffffffe000200a38:	0087b703          	ld	a4,8(a5)
ffffffe000200a3c:	fe043783          	ld	a5,-32(s0)
ffffffe000200a40:	02e7fa63          	bgeu	a5,a4,ffffffe000200a74 <schedule+0xb8>
                    c = task[i]->counter;
ffffffe000200a44:	00005717          	auipc	a4,0x5
ffffffe000200a48:	5dc70713          	addi	a4,a4,1500 # ffffffe000206020 <task>
ffffffe000200a4c:	fec42783          	lw	a5,-20(s0)
ffffffe000200a50:	00379793          	slli	a5,a5,0x3
ffffffe000200a54:	00f707b3          	add	a5,a4,a5
ffffffe000200a58:	0007b783          	ld	a5,0(a5)
ffffffe000200a5c:	0087b783          	ld	a5,8(a5)
ffffffe000200a60:	fef43023          	sd	a5,-32(s0)
                    next = i;
ffffffe000200a64:	fec42783          	lw	a5,-20(s0)
ffffffe000200a68:	fef42423          	sw	a5,-24(s0)
ffffffe000200a6c:	0080006f          	j	ffffffe000200a74 <schedule+0xb8>
                continue;
ffffffe000200a70:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
ffffffe000200a74:	fec42783          	lw	a5,-20(s0)
ffffffe000200a78:	0017879b          	addiw	a5,a5,1
ffffffe000200a7c:	fef42623          	sw	a5,-20(s0)
ffffffe000200a80:	fec42783          	lw	a5,-20(s0)
ffffffe000200a84:	0007871b          	sext.w	a4,a5
ffffffe000200a88:	01f00793          	li	a5,31
ffffffe000200a8c:	f4e7d8e3          	bge	a5,a4,ffffffe0002009dc <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
ffffffe000200a90:	fe043783          	ld	a5,-32(s0)
ffffffe000200a94:	02f05463          	blez	a5,ffffffe000200abc <schedule+0x100>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
ffffffe000200a98:	00005717          	auipc	a4,0x5
ffffffe000200a9c:	58870713          	addi	a4,a4,1416 # ffffffe000206020 <task>
ffffffe000200aa0:	fe842783          	lw	a5,-24(s0)
ffffffe000200aa4:	00379793          	slli	a5,a5,0x3
ffffffe000200aa8:	00f707b3          	add	a5,a4,a5
ffffffe000200aac:	0007b783          	ld	a5,0(a5)
ffffffe000200ab0:	00078513          	mv	a0,a5
ffffffe000200ab4:	dc1ff0ef          	jal	ffffffe000200874 <switch_to>
            return;
ffffffe000200ab8:	0ec0006f          	j	ffffffe000200ba4 <schedule+0x1e8>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 0; i < NR_TASKS; i++){
ffffffe000200abc:	fe042623          	sw	zero,-20(s0)
ffffffe000200ac0:	0d00006f          	j	ffffffe000200b90 <schedule+0x1d4>
            if(!task[i]) continue;
ffffffe000200ac4:	00005717          	auipc	a4,0x5
ffffffe000200ac8:	55c70713          	addi	a4,a4,1372 # ffffffe000206020 <task>
ffffffe000200acc:	fec42783          	lw	a5,-20(s0)
ffffffe000200ad0:	00379793          	slli	a5,a5,0x3
ffffffe000200ad4:	00f707b3          	add	a5,a4,a5
ffffffe000200ad8:	0007b783          	ld	a5,0(a5)
ffffffe000200adc:	0a078263          	beqz	a5,ffffffe000200b80 <schedule+0x1c4>
            task[i]->counter = task[i]->priority;
ffffffe000200ae0:	00005717          	auipc	a4,0x5
ffffffe000200ae4:	54070713          	addi	a4,a4,1344 # ffffffe000206020 <task>
ffffffe000200ae8:	fec42783          	lw	a5,-20(s0)
ffffffe000200aec:	00379793          	slli	a5,a5,0x3
ffffffe000200af0:	00f707b3          	add	a5,a4,a5
ffffffe000200af4:	0007b703          	ld	a4,0(a5)
ffffffe000200af8:	00005697          	auipc	a3,0x5
ffffffe000200afc:	52868693          	addi	a3,a3,1320 # ffffffe000206020 <task>
ffffffe000200b00:	fec42783          	lw	a5,-20(s0)
ffffffe000200b04:	00379793          	slli	a5,a5,0x3
ffffffe000200b08:	00f687b3          	add	a5,a3,a5
ffffffe000200b0c:	0007b783          	ld	a5,0(a5)
ffffffe000200b10:	01073703          	ld	a4,16(a4)
ffffffe000200b14:	00e7b423          	sd	a4,8(a5)
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe000200b18:	00005717          	auipc	a4,0x5
ffffffe000200b1c:	50870713          	addi	a4,a4,1288 # ffffffe000206020 <task>
ffffffe000200b20:	fec42783          	lw	a5,-20(s0)
ffffffe000200b24:	00379793          	slli	a5,a5,0x3
ffffffe000200b28:	00f707b3          	add	a5,a4,a5
ffffffe000200b2c:	0007b783          	ld	a5,0(a5)
ffffffe000200b30:	0187b583          	ld	a1,24(a5)
ffffffe000200b34:	00005717          	auipc	a4,0x5
ffffffe000200b38:	4ec70713          	addi	a4,a4,1260 # ffffffe000206020 <task>
ffffffe000200b3c:	fec42783          	lw	a5,-20(s0)
ffffffe000200b40:	00379793          	slli	a5,a5,0x3
ffffffe000200b44:	00f707b3          	add	a5,a4,a5
ffffffe000200b48:	0007b783          	ld	a5,0(a5)
ffffffe000200b4c:	0107b603          	ld	a2,16(a5)
ffffffe000200b50:	00005717          	auipc	a4,0x5
ffffffe000200b54:	4d070713          	addi	a4,a4,1232 # ffffffe000206020 <task>
ffffffe000200b58:	fec42783          	lw	a5,-20(s0)
ffffffe000200b5c:	00379793          	slli	a5,a5,0x3
ffffffe000200b60:	00f707b3          	add	a5,a4,a5
ffffffe000200b64:	0007b783          	ld	a5,0(a5)
ffffffe000200b68:	0087b783          	ld	a5,8(a5)
ffffffe000200b6c:	00078693          	mv	a3,a5
ffffffe000200b70:	00002517          	auipc	a0,0x2
ffffffe000200b74:	5d050513          	addi	a0,a0,1488 # ffffffe000203140 <_srodata+0x140>
ffffffe000200b78:	75c010ef          	jal	ffffffe0002022d4 <printk>
ffffffe000200b7c:	0080006f          	j	ffffffe000200b84 <schedule+0x1c8>
            if(!task[i]) continue;
ffffffe000200b80:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
ffffffe000200b84:	fec42783          	lw	a5,-20(s0)
ffffffe000200b88:	0017879b          	addiw	a5,a5,1
ffffffe000200b8c:	fef42623          	sw	a5,-20(s0)
ffffffe000200b90:	fec42783          	lw	a5,-20(s0)
ffffffe000200b94:	0007871b          	sext.w	a4,a5
ffffffe000200b98:	01f00793          	li	a5,31
ffffffe000200b9c:	f2e7d4e3          	bge	a5,a4,ffffffe000200ac4 <schedule+0x108>
        next = 0;
ffffffe000200ba0:	e2dff06f          	j	ffffffe0002009cc <schedule+0x10>
        }
    }
}
ffffffe000200ba4:	01813083          	ld	ra,24(sp)
ffffffe000200ba8:	01013403          	ld	s0,16(sp)
ffffffe000200bac:	02010113          	addi	sp,sp,32
ffffffe000200bb0:	00008067          	ret

ffffffe000200bb4 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000200bb4:	f9010113          	addi	sp,sp,-112
ffffffe000200bb8:	06813423          	sd	s0,104(sp)
ffffffe000200bbc:	07010413          	addi	s0,sp,112
ffffffe000200bc0:	fca43423          	sd	a0,-56(s0)
ffffffe000200bc4:	fcb43023          	sd	a1,-64(s0)
ffffffe000200bc8:	fac43c23          	sd	a2,-72(s0)
ffffffe000200bcc:	fad43823          	sd	a3,-80(s0)
ffffffe000200bd0:	fae43423          	sd	a4,-88(s0)
ffffffe000200bd4:	faf43023          	sd	a5,-96(s0)
ffffffe000200bd8:	f9043c23          	sd	a6,-104(s0)
ffffffe000200bdc:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
ffffffe000200be0:	fc843783          	ld	a5,-56(s0)
ffffffe000200be4:	fc043703          	ld	a4,-64(s0)
ffffffe000200be8:	fb843683          	ld	a3,-72(s0)
ffffffe000200bec:	fb043603          	ld	a2,-80(s0)
ffffffe000200bf0:	fa843583          	ld	a1,-88(s0)
ffffffe000200bf4:	fa043503          	ld	a0,-96(s0)
ffffffe000200bf8:	f9843803          	ld	a6,-104(s0)
ffffffe000200bfc:	f9043883          	ld	a7,-112(s0)
ffffffe000200c00:	00078893          	mv	a7,a5
ffffffe000200c04:	00070813          	mv	a6,a4
ffffffe000200c08:	00068513          	mv	a0,a3
ffffffe000200c0c:	00060593          	mv	a1,a2
ffffffe000200c10:	00058613          	mv	a2,a1
ffffffe000200c14:	00050693          	mv	a3,a0
ffffffe000200c18:	00080713          	mv	a4,a6
ffffffe000200c1c:	00088793          	mv	a5,a7
ffffffe000200c20:	00000073          	ecall
ffffffe000200c24:	00050513          	mv	a0,a0
ffffffe000200c28:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
ffffffe000200c2c:	00050793          	mv	a5,a0
ffffffe000200c30:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
ffffffe000200c34:	00058793          	mv	a5,a1
ffffffe000200c38:	fcf43c23          	sd	a5,-40(s0)
    return ret;
ffffffe000200c3c:	fd043783          	ld	a5,-48(s0)
ffffffe000200c40:	fef43023          	sd	a5,-32(s0)
ffffffe000200c44:	fd843783          	ld	a5,-40(s0)
ffffffe000200c48:	fef43423          	sd	a5,-24(s0)
ffffffe000200c4c:	fe043703          	ld	a4,-32(s0)
ffffffe000200c50:	fe843783          	ld	a5,-24(s0)
ffffffe000200c54:	00070313          	mv	t1,a4
ffffffe000200c58:	00078393          	mv	t2,a5
ffffffe000200c5c:	00030713          	mv	a4,t1
ffffffe000200c60:	00038793          	mv	a5,t2
}
ffffffe000200c64:	00070513          	mv	a0,a4
ffffffe000200c68:	00078593          	mv	a1,a5
ffffffe000200c6c:	06813403          	ld	s0,104(sp)
ffffffe000200c70:	07010113          	addi	sp,sp,112
ffffffe000200c74:	00008067          	ret

ffffffe000200c78 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value){
ffffffe000200c78:	fc010113          	addi	sp,sp,-64
ffffffe000200c7c:	02113c23          	sd	ra,56(sp)
ffffffe000200c80:	02813823          	sd	s0,48(sp)
ffffffe000200c84:	03213423          	sd	s2,40(sp)
ffffffe000200c88:	03313023          	sd	s3,32(sp)
ffffffe000200c8c:	04010413          	addi	s0,sp,64
ffffffe000200c90:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000200c94:	00000893          	li	a7,0
ffffffe000200c98:	00000813          	li	a6,0
ffffffe000200c9c:	00000793          	li	a5,0
ffffffe000200ca0:	00000713          	li	a4,0
ffffffe000200ca4:	00000693          	li	a3,0
ffffffe000200ca8:	fc843603          	ld	a2,-56(s0)
ffffffe000200cac:	00000593          	li	a1,0
ffffffe000200cb0:	54495537          	lui	a0,0x54495
ffffffe000200cb4:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000200cb8:	efdff0ef          	jal	ffffffe000200bb4 <sbi_ecall>
ffffffe000200cbc:	00050713          	mv	a4,a0
ffffffe000200cc0:	00058793          	mv	a5,a1
ffffffe000200cc4:	fce43823          	sd	a4,-48(s0)
ffffffe000200cc8:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200ccc:	fd043703          	ld	a4,-48(s0)
ffffffe000200cd0:	fd843783          	ld	a5,-40(s0)
ffffffe000200cd4:	00070913          	mv	s2,a4
ffffffe000200cd8:	00078993          	mv	s3,a5
ffffffe000200cdc:	00090713          	mv	a4,s2
ffffffe000200ce0:	00098793          	mv	a5,s3
}
ffffffe000200ce4:	00070513          	mv	a0,a4
ffffffe000200ce8:	00078593          	mv	a1,a5
ffffffe000200cec:	03813083          	ld	ra,56(sp)
ffffffe000200cf0:	03013403          	ld	s0,48(sp)
ffffffe000200cf4:	02813903          	ld	s2,40(sp)
ffffffe000200cf8:	02013983          	ld	s3,32(sp)
ffffffe000200cfc:	04010113          	addi	sp,sp,64
ffffffe000200d00:	00008067          	ret

ffffffe000200d04 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000200d04:	fc010113          	addi	sp,sp,-64
ffffffe000200d08:	02113c23          	sd	ra,56(sp)
ffffffe000200d0c:	02813823          	sd	s0,48(sp)
ffffffe000200d10:	03213423          	sd	s2,40(sp)
ffffffe000200d14:	03313023          	sd	s3,32(sp)
ffffffe000200d18:	04010413          	addi	s0,sp,64
ffffffe000200d1c:	00050793          	mv	a5,a0
ffffffe000200d20:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
ffffffe000200d24:	fcf44603          	lbu	a2,-49(s0)
ffffffe000200d28:	00000893          	li	a7,0
ffffffe000200d2c:	00000813          	li	a6,0
ffffffe000200d30:	00000793          	li	a5,0
ffffffe000200d34:	00000713          	li	a4,0
ffffffe000200d38:	00000693          	li	a3,0
ffffffe000200d3c:	00200593          	li	a1,2
ffffffe000200d40:	44424537          	lui	a0,0x44424
ffffffe000200d44:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200d48:	e6dff0ef          	jal	ffffffe000200bb4 <sbi_ecall>
ffffffe000200d4c:	00050713          	mv	a4,a0
ffffffe000200d50:	00058793          	mv	a5,a1
ffffffe000200d54:	fce43823          	sd	a4,-48(s0)
ffffffe000200d58:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200d5c:	fd043703          	ld	a4,-48(s0)
ffffffe000200d60:	fd843783          	ld	a5,-40(s0)
ffffffe000200d64:	00070913          	mv	s2,a4
ffffffe000200d68:	00078993          	mv	s3,a5
ffffffe000200d6c:	00090713          	mv	a4,s2
ffffffe000200d70:	00098793          	mv	a5,s3
}
ffffffe000200d74:	00070513          	mv	a0,a4
ffffffe000200d78:	00078593          	mv	a1,a5
ffffffe000200d7c:	03813083          	ld	ra,56(sp)
ffffffe000200d80:	03013403          	ld	s0,48(sp)
ffffffe000200d84:	02813903          	ld	s2,40(sp)
ffffffe000200d88:	02013983          	ld	s3,32(sp)
ffffffe000200d8c:	04010113          	addi	sp,sp,64
ffffffe000200d90:	00008067          	ret

ffffffe000200d94 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
ffffffe000200d94:	fc010113          	addi	sp,sp,-64
ffffffe000200d98:	02113c23          	sd	ra,56(sp)
ffffffe000200d9c:	02813823          	sd	s0,48(sp)
ffffffe000200da0:	03213423          	sd	s2,40(sp)
ffffffe000200da4:	03313023          	sd	s3,32(sp)
ffffffe000200da8:	04010413          	addi	s0,sp,64
ffffffe000200dac:	fca43423          	sd	a0,-56(s0)
ffffffe000200db0:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
ffffffe000200db4:	fc843603          	ld	a2,-56(s0)
ffffffe000200db8:	00000893          	li	a7,0
ffffffe000200dbc:	00000813          	li	a6,0
ffffffe000200dc0:	00000793          	li	a5,0
ffffffe000200dc4:	00000713          	li	a4,0
ffffffe000200dc8:	fc043683          	ld	a3,-64(s0)
ffffffe000200dcc:	00000593          	li	a1,0
ffffffe000200dd0:	44424537          	lui	a0,0x44424
ffffffe000200dd4:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200dd8:	dddff0ef          	jal	ffffffe000200bb4 <sbi_ecall>
ffffffe000200ddc:	00050713          	mv	a4,a0
ffffffe000200de0:	00058793          	mv	a5,a1
ffffffe000200de4:	fce43823          	sd	a4,-48(s0)
ffffffe000200de8:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200dec:	fd043703          	ld	a4,-48(s0)
ffffffe000200df0:	fd843783          	ld	a5,-40(s0)
ffffffe000200df4:	00070913          	mv	s2,a4
ffffffe000200df8:	00078993          	mv	s3,a5
ffffffe000200dfc:	00090713          	mv	a4,s2
ffffffe000200e00:	00098793          	mv	a5,s3
}
ffffffe000200e04:	00070513          	mv	a0,a4
ffffffe000200e08:	00078593          	mv	a1,a5
ffffffe000200e0c:	03813083          	ld	ra,56(sp)
ffffffe000200e10:	03013403          	ld	s0,48(sp)
ffffffe000200e14:	02813903          	ld	s2,40(sp)
ffffffe000200e18:	02013983          	ld	s3,32(sp)
ffffffe000200e1c:	04010113          	addi	sp,sp,64
ffffffe000200e20:	00008067          	ret

ffffffe000200e24 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
ffffffe000200e24:	fc010113          	addi	sp,sp,-64
ffffffe000200e28:	02113c23          	sd	ra,56(sp)
ffffffe000200e2c:	02813823          	sd	s0,48(sp)
ffffffe000200e30:	03213423          	sd	s2,40(sp)
ffffffe000200e34:	03313023          	sd	s3,32(sp)
ffffffe000200e38:	04010413          	addi	s0,sp,64
ffffffe000200e3c:	fca43423          	sd	a0,-56(s0)
ffffffe000200e40:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
ffffffe000200e44:	fc843603          	ld	a2,-56(s0)
ffffffe000200e48:	00000893          	li	a7,0
ffffffe000200e4c:	00000813          	li	a6,0
ffffffe000200e50:	00000793          	li	a5,0
ffffffe000200e54:	00000713          	li	a4,0
ffffffe000200e58:	fc043683          	ld	a3,-64(s0)
ffffffe000200e5c:	00100593          	li	a1,1
ffffffe000200e60:	44424537          	lui	a0,0x44424
ffffffe000200e64:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200e68:	d4dff0ef          	jal	ffffffe000200bb4 <sbi_ecall>
ffffffe000200e6c:	00050713          	mv	a4,a0
ffffffe000200e70:	00058793          	mv	a5,a1
ffffffe000200e74:	fce43823          	sd	a4,-48(s0)
ffffffe000200e78:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200e7c:	fd043703          	ld	a4,-48(s0)
ffffffe000200e80:	fd843783          	ld	a5,-40(s0)
ffffffe000200e84:	00070913          	mv	s2,a4
ffffffe000200e88:	00078993          	mv	s3,a5
ffffffe000200e8c:	00090713          	mv	a4,s2
ffffffe000200e90:	00098793          	mv	a5,s3
}
ffffffe000200e94:	00070513          	mv	a0,a4
ffffffe000200e98:	00078593          	mv	a1,a5
ffffffe000200e9c:	03813083          	ld	ra,56(sp)
ffffffe000200ea0:	03013403          	ld	s0,48(sp)
ffffffe000200ea4:	02813903          	ld	s2,40(sp)
ffffffe000200ea8:	02013983          	ld	s3,32(sp)
ffffffe000200eac:	04010113          	addi	sp,sp,64
ffffffe000200eb0:	00008067          	ret

ffffffe000200eb4 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe000200eb4:	fc010113          	addi	sp,sp,-64
ffffffe000200eb8:	02113c23          	sd	ra,56(sp)
ffffffe000200ebc:	02813823          	sd	s0,48(sp)
ffffffe000200ec0:	03213423          	sd	s2,40(sp)
ffffffe000200ec4:	03313023          	sd	s3,32(sp)
ffffffe000200ec8:	04010413          	addi	s0,sp,64
ffffffe000200ecc:	00050793          	mv	a5,a0
ffffffe000200ed0:	00058713          	mv	a4,a1
ffffffe000200ed4:	fcf42623          	sw	a5,-52(s0)
ffffffe000200ed8:	00070793          	mv	a5,a4
ffffffe000200edc:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe000200ee0:	fcc46603          	lwu	a2,-52(s0)
ffffffe000200ee4:	fc846683          	lwu	a3,-56(s0)
ffffffe000200ee8:	00000893          	li	a7,0
ffffffe000200eec:	00000813          	li	a6,0
ffffffe000200ef0:	00000793          	li	a5,0
ffffffe000200ef4:	00000713          	li	a4,0
ffffffe000200ef8:	00000593          	li	a1,0
ffffffe000200efc:	53525537          	lui	a0,0x53525
ffffffe000200f00:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000200f04:	cb1ff0ef          	jal	ffffffe000200bb4 <sbi_ecall>
ffffffe000200f08:	00050713          	mv	a4,a0
ffffffe000200f0c:	00058793          	mv	a5,a1
ffffffe000200f10:	fce43823          	sd	a4,-48(s0)
ffffffe000200f14:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200f18:	fd043703          	ld	a4,-48(s0)
ffffffe000200f1c:	fd843783          	ld	a5,-40(s0)
ffffffe000200f20:	00070913          	mv	s2,a4
ffffffe000200f24:	00078993          	mv	s3,a5
ffffffe000200f28:	00090713          	mv	a4,s2
ffffffe000200f2c:	00098793          	mv	a5,s3
ffffffe000200f30:	00070513          	mv	a0,a4
ffffffe000200f34:	00078593          	mv	a1,a5
ffffffe000200f38:	03813083          	ld	ra,56(sp)
ffffffe000200f3c:	03013403          	ld	s0,48(sp)
ffffffe000200f40:	02813903          	ld	s2,40(sp)
ffffffe000200f44:	02013983          	ld	s3,32(sp)
ffffffe000200f48:	04010113          	addi	sp,sp,64
ffffffe000200f4c:	00008067          	ret

ffffffe000200f50 <trap_handler>:
//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc){
ffffffe000200f50:	fd010113          	addi	sp,sp,-48
ffffffe000200f54:	02113423          	sd	ra,40(sp)
ffffffe000200f58:	02813023          	sd	s0,32(sp)
ffffffe000200f5c:	03010413          	addi	s0,sp,48
ffffffe000200f60:	fca43c23          	sd	a0,-40(s0)
ffffffe000200f64:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
ffffffe000200f68:	fd843783          	ld	a5,-40(s0)
ffffffe000200f6c:	03f7d793          	srli	a5,a5,0x3f
ffffffe000200f70:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
ffffffe000200f74:	fd843703          	ld	a4,-40(s0)
ffffffe000200f78:	000017b7          	lui	a5,0x1
ffffffe000200f7c:	fff78793          	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe000200f80:	00f777b3          	and	a5,a4,a5
ffffffe000200f84:	fef43023          	sd	a5,-32(s0)

    //printk("is_interrupt = %lu cause = %lu",(unsigned long)is_interrupt,(unsigned long)cause);
    // is_interrupt == 1 & cause == 5 说明是时钟中断异常
    if(is_interrupt){
ffffffe000200f88:	fe843783          	ld	a5,-24(s0)
ffffffe000200f8c:	02078e63          	beqz	a5,ffffffe000200fc8 <trap_handler+0x78>
        if (is_interrupt && cause == 5) {
ffffffe000200f90:	fe843783          	ld	a5,-24(s0)
ffffffe000200f94:	00078e63          	beqz	a5,ffffffe000200fb0 <trap_handler+0x60>
ffffffe000200f98:	fe043703          	ld	a4,-32(s0)
ffffffe000200f9c:	00500793          	li	a5,5
ffffffe000200fa0:	00f71863          	bne	a4,a5,ffffffe000200fb0 <trap_handler+0x60>
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            clock_set_next_event();
ffffffe000200fa4:	ad0ff0ef          	jal	ffffffe000200274 <clock_set_next_event>
            do_timer();
ffffffe000200fa8:	995ff0ef          	jal	ffffffe00020093c <do_timer>
ffffffe000200fac:	0340006f          	j	ffffffe000200fe0 <trap_handler+0x90>
        } else {
            printk("[trap] unhandled: scause = %lx, sepc = %lx\n", scause, sepc);
ffffffe000200fb0:	fd043603          	ld	a2,-48(s0)
ffffffe000200fb4:	fd843583          	ld	a1,-40(s0)
ffffffe000200fb8:	00002517          	auipc	a0,0x2
ffffffe000200fbc:	1b850513          	addi	a0,a0,440 # ffffffe000203170 <_srodata+0x170>
ffffffe000200fc0:	314010ef          	jal	ffffffe0002022d4 <printk>
ffffffe000200fc4:	01c0006f          	j	ffffffe000200fe0 <trap_handler+0x90>
        }
    }else {
        printk("[trap] unknown exception: scause = %lx, stval = %lx\n",scause, sepc);
ffffffe000200fc8:	fd043603          	ld	a2,-48(s0)
ffffffe000200fcc:	fd843583          	ld	a1,-40(s0)
ffffffe000200fd0:	00002517          	auipc	a0,0x2
ffffffe000200fd4:	1d050513          	addi	a0,a0,464 # ffffffe0002031a0 <_srodata+0x1a0>
ffffffe000200fd8:	2fc010ef          	jal	ffffffe0002022d4 <printk>
        return;
ffffffe000200fdc:	00000013          	nop
    }
ffffffe000200fe0:	02813083          	ld	ra,40(sp)
ffffffe000200fe4:	02013403          	ld	s0,32(sp)
ffffffe000200fe8:	03010113          	addi	sp,sp,48
ffffffe000200fec:	00008067          	ret

ffffffe000200ff0 <setup_vm>:
// static inline uint64_t pg_round_up(uint64_t addr) {
//     return (addr + PGSIZE - 1) & ~(PGSIZE - 1);
// }

/* setup_vm: 建立 early 1GiB 映射（根页表的每项对应 1GiB） */
void setup_vm() {
ffffffe000200ff0:	fc010113          	addi	sp,sp,-64
ffffffe000200ff4:	02813c23          	sd	s0,56(sp)
ffffffe000200ff8:	04010413          	addi	s0,sp,64

    /* 清零根页表 */
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;
ffffffe000200ffc:	fe042623          	sw	zero,-20(s0)
ffffffe000201000:	0280006f          	j	ffffffe000201028 <setup_vm+0x38>
ffffffe000201004:	00006717          	auipc	a4,0x6
ffffffe000201008:	ffc70713          	addi	a4,a4,-4 # ffffffe000207000 <early_pgtbl>
ffffffe00020100c:	fec42783          	lw	a5,-20(s0)
ffffffe000201010:	00379793          	slli	a5,a5,0x3
ffffffe000201014:	00f707b3          	add	a5,a4,a5
ffffffe000201018:	0007b023          	sd	zero,0(a5)
ffffffe00020101c:	fec42783          	lw	a5,-20(s0)
ffffffe000201020:	0017879b          	addiw	a5,a5,1
ffffffe000201024:	fef42623          	sw	a5,-20(s0)
ffffffe000201028:	fec42783          	lw	a5,-20(s0)
ffffffe00020102c:	0007871b          	sext.w	a4,a5
ffffffe000201030:	1ff00793          	li	a5,511
ffffffe000201034:	fce7d8e3          	bge	a5,a4,ffffffe000201004 <setup_vm+0x14>

    /* 注意：使用 0x80000000 而不是十进制 */
    uint64_t pa_base = 0x80000000UL; /* PHY_START */
ffffffe000201038:	00100793          	li	a5,1
ffffffe00020103c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201040:	fef43023          	sd	a5,-32(s0)
    //     early_pgtbl[idx] = (ppn << 10) | 0xF;
    // }

    /* direct mapping at VM_START: VA = VM_START -> PA = PHY_START */
    {
        uint64_t va = PHY_START+PA2VA_OFFSET;
ffffffe000201044:	fff00793          	li	a5,-1
ffffffe000201048:	02579793          	slli	a5,a5,0x25
ffffffe00020104c:	fcf43c23          	sd	a5,-40(s0)
        uint64_t idx = (va >> 30) & 0x1FF;
ffffffe000201050:	fd843783          	ld	a5,-40(s0)
ffffffe000201054:	01e7d793          	srli	a5,a5,0x1e
ffffffe000201058:	1ff7f793          	andi	a5,a5,511
ffffffe00020105c:	fcf43823          	sd	a5,-48(s0)
        uint64_t ppn = (pa_base >> 12);
ffffffe000201060:	fe043783          	ld	a5,-32(s0)
ffffffe000201064:	00c7d793          	srli	a5,a5,0xc
ffffffe000201068:	fcf43423          	sd	a5,-56(s0)
        early_pgtbl[idx] = (ppn << 10) | 0xF;
ffffffe00020106c:	fc843783          	ld	a5,-56(s0)
ffffffe000201070:	00a79793          	slli	a5,a5,0xa
ffffffe000201074:	00f7e713          	ori	a4,a5,15
ffffffe000201078:	00006697          	auipc	a3,0x6
ffffffe00020107c:	f8868693          	addi	a3,a3,-120 # ffffffe000207000 <early_pgtbl>
ffffffe000201080:	fd043783          	ld	a5,-48(s0)
ffffffe000201084:	00379793          	slli	a5,a5,0x3
ffffffe000201088:	00f687b3          	add	a5,a3,a5
ffffffe00020108c:	00e7b023          	sd	a4,0(a5)
    }
}
ffffffe000201090:	00000013          	nop
ffffffe000201094:	03813403          	ld	s0,56(sp)
ffffffe000201098:	04010113          	addi	sp,sp,64
ffffffe00020109c:	00008067          	ret

ffffffe0002010a0 <create_mapping>:
 * 若遍历发现中间页表项无效（V=0），则分配一页作为下一级页表（使用 kalloc）
 * 注意：写入页表项时需要写物理 PPN（physical >> 12）
 */

/* create_mapping: 将 [va, va+sz) 映射到 [pa, pa+sz), 使用 4KiB 叶子页 */
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe0002010a0:	f7010113          	addi	sp,sp,-144
ffffffe0002010a4:	08113423          	sd	ra,136(sp)
ffffffe0002010a8:	08813023          	sd	s0,128(sp)
ffffffe0002010ac:	09010413          	addi	s0,sp,144
ffffffe0002010b0:	f8a43c23          	sd	a0,-104(s0)
ffffffe0002010b4:	f8b43823          	sd	a1,-112(s0)
ffffffe0002010b8:	f8c43423          	sd	a2,-120(s0)
ffffffe0002010bc:	f8d43023          	sd	a3,-128(s0)
ffffffe0002010c0:	f6e43c23          	sd	a4,-136(s0)
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
    
    uint64_t start  = PGROUNDDOWN(va);
ffffffe0002010c4:	f9043703          	ld	a4,-112(s0)
ffffffe0002010c8:	fffff7b7          	lui	a5,0xfffff
ffffffe0002010cc:	00f777b3          	and	a5,a4,a5
ffffffe0002010d0:	fef43423          	sd	a5,-24(s0)
    uint64_t last   = PGROUNDDOWN(va + sz - 1);
ffffffe0002010d4:	f9043703          	ld	a4,-112(s0)
ffffffe0002010d8:	f8043783          	ld	a5,-128(s0)
ffffffe0002010dc:	00f707b3          	add	a5,a4,a5
ffffffe0002010e0:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <VM_END+0xffffefff>
ffffffe0002010e4:	fffff7b7          	lui	a5,0xfffff
ffffffe0002010e8:	00f777b3          	and	a5,a4,a5
ffffffe0002010ec:	fef43023          	sd	a5,-32(s0)

    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe0002010f0:	17c0006f          	j	ffffffe00020126c <create_mapping+0x1cc>
        //为每一页建立页表项
        uint64_t vpn2 = (start >> 30) & 0x1FF;
ffffffe0002010f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002010f8:	01e7d793          	srli	a5,a5,0x1e
ffffffe0002010fc:	1ff7f793          	andi	a5,a5,511
ffffffe000201100:	fcf43c23          	sd	a5,-40(s0)
        uint64_t vpn1 = (start >> 21) & 0x1FF;
ffffffe000201104:	fe843783          	ld	a5,-24(s0)
ffffffe000201108:	0157d793          	srli	a5,a5,0x15
ffffffe00020110c:	1ff7f793          	andi	a5,a5,511
ffffffe000201110:	fcf43823          	sd	a5,-48(s0)
        uint64_t vpn0 = (start >> 12) & 0x1FF;
ffffffe000201114:	fe843783          	ld	a5,-24(s0)
ffffffe000201118:	00c7d793          	srli	a5,a5,0xc
ffffffe00020111c:	1ff7f793          	andi	a5,a5,511
ffffffe000201120:	fcf43423          	sd	a5,-56(s0)

        if(!(pgtbl[vpn2] & 0x1)){
ffffffe000201124:	fd843783          	ld	a5,-40(s0)
ffffffe000201128:	00379793          	slli	a5,a5,0x3
ffffffe00020112c:	f9843703          	ld	a4,-104(s0)
ffffffe000201130:	00f707b3          	add	a5,a4,a5
ffffffe000201134:	0007b783          	ld	a5,0(a5) # fffffffffffff000 <VM_END+0xfffff000>
ffffffe000201138:	0017f793          	andi	a5,a5,1
ffffffe00020113c:	02079e63          	bnez	a5,ffffffe000201178 <create_mapping+0xd8>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe000201140:	aa0ff0ef          	jal	ffffffe0002003e0 <kalloc>
ffffffe000201144:	fca43023          	sd	a0,-64(s0)
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe000201148:	fc043703          	ld	a4,-64(s0)
ffffffe00020114c:	04100793          	li	a5,65
ffffffe000201150:	01f79793          	slli	a5,a5,0x1f
ffffffe000201154:	00f707b3          	add	a5,a4,a5
ffffffe000201158:	00c7d793          	srli	a5,a5,0xc
ffffffe00020115c:	00a79713          	slli	a4,a5,0xa
ffffffe000201160:	fd843783          	ld	a5,-40(s0)
ffffffe000201164:	00379793          	slli	a5,a5,0x3
ffffffe000201168:	f9843683          	ld	a3,-104(s0)
ffffffe00020116c:	00f687b3          	add	a5,a3,a5
ffffffe000201170:	00176713          	ori	a4,a4,1
ffffffe000201174:	00e7b023          	sd	a4,0(a5)
        }

        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
ffffffe000201178:	fd843783          	ld	a5,-40(s0)
ffffffe00020117c:	00379793          	slli	a5,a5,0x3
ffffffe000201180:	f9843703          	ld	a4,-104(s0)
ffffffe000201184:	00f707b3          	add	a5,a4,a5
ffffffe000201188:	0007b783          	ld	a5,0(a5)
ffffffe00020118c:	00a7d793          	srli	a5,a5,0xa
ffffffe000201190:	00c79713          	slli	a4,a5,0xc
ffffffe000201194:	fbf00793          	li	a5,-65
ffffffe000201198:	01f79793          	slli	a5,a5,0x1f
ffffffe00020119c:	00f707b3          	add	a5,a4,a5
ffffffe0002011a0:	faf43c23          	sd	a5,-72(s0)
        if(!(table1[vpn1] & 0x1)){
ffffffe0002011a4:	fd043783          	ld	a5,-48(s0)
ffffffe0002011a8:	00379793          	slli	a5,a5,0x3
ffffffe0002011ac:	fb843703          	ld	a4,-72(s0)
ffffffe0002011b0:	00f707b3          	add	a5,a4,a5
ffffffe0002011b4:	0007b783          	ld	a5,0(a5)
ffffffe0002011b8:	0017f793          	andi	a5,a5,1
ffffffe0002011bc:	02079e63          	bnez	a5,ffffffe0002011f8 <create_mapping+0x158>
            uint64_t *new_table = (uint64_t*)kalloc();
ffffffe0002011c0:	a20ff0ef          	jal	ffffffe0002003e0 <kalloc>
ffffffe0002011c4:	faa43823          	sd	a0,-80(s0)
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
ffffffe0002011c8:	fb043703          	ld	a4,-80(s0)
ffffffe0002011cc:	04100793          	li	a5,65
ffffffe0002011d0:	01f79793          	slli	a5,a5,0x1f
ffffffe0002011d4:	00f707b3          	add	a5,a4,a5
ffffffe0002011d8:	00c7d793          	srli	a5,a5,0xc
ffffffe0002011dc:	00a79713          	slli	a4,a5,0xa
ffffffe0002011e0:	fd043783          	ld	a5,-48(s0)
ffffffe0002011e4:	00379793          	slli	a5,a5,0x3
ffffffe0002011e8:	fb843683          	ld	a3,-72(s0)
ffffffe0002011ec:	00f687b3          	add	a5,a3,a5
ffffffe0002011f0:	00176713          	ori	a4,a4,1
ffffffe0002011f4:	00e7b023          	sd	a4,0(a5)
        }
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);
ffffffe0002011f8:	fd043783          	ld	a5,-48(s0)
ffffffe0002011fc:	00379793          	slli	a5,a5,0x3
ffffffe000201200:	fb843703          	ld	a4,-72(s0)
ffffffe000201204:	00f707b3          	add	a5,a4,a5
ffffffe000201208:	0007b783          	ld	a5,0(a5)
ffffffe00020120c:	00a7d793          	srli	a5,a5,0xa
ffffffe000201210:	00c79713          	slli	a4,a5,0xc
ffffffe000201214:	fbf00793          	li	a5,-65
ffffffe000201218:	01f79793          	slli	a5,a5,0x1f
ffffffe00020121c:	00f707b3          	add	a5,a4,a5
ffffffe000201220:	faf43423          	sd	a5,-88(s0)

        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
ffffffe000201224:	f8843783          	ld	a5,-120(s0)
ffffffe000201228:	00c7d793          	srli	a5,a5,0xc
ffffffe00020122c:	00a79693          	slli	a3,a5,0xa
ffffffe000201230:	fc843783          	ld	a5,-56(s0)
ffffffe000201234:	00379793          	slli	a5,a5,0x3
ffffffe000201238:	fa843703          	ld	a4,-88(s0)
ffffffe00020123c:	00f707b3          	add	a5,a4,a5
ffffffe000201240:	f7843703          	ld	a4,-136(s0)
ffffffe000201244:	00e6e733          	or	a4,a3,a4
ffffffe000201248:	00e7b023          	sd	a4,0(a5)
    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
ffffffe00020124c:	fe843703          	ld	a4,-24(s0)
ffffffe000201250:	000017b7          	lui	a5,0x1
ffffffe000201254:	00f707b3          	add	a5,a4,a5
ffffffe000201258:	fef43423          	sd	a5,-24(s0)
ffffffe00020125c:	f8843703          	ld	a4,-120(s0)
ffffffe000201260:	000017b7          	lui	a5,0x1
ffffffe000201264:	00f707b3          	add	a5,a4,a5
ffffffe000201268:	f8f43423          	sd	a5,-120(s0)
ffffffe00020126c:	fe843703          	ld	a4,-24(s0)
ffffffe000201270:	fe043783          	ld	a5,-32(s0)
ffffffe000201274:	e8e7f0e3          	bgeu	a5,a4,ffffffe0002010f4 <create_mapping+0x54>
    }
}
ffffffe000201278:	00000013          	nop
ffffffe00020127c:	00000013          	nop
ffffffe000201280:	08813083          	ld	ra,136(sp)
ffffffe000201284:	08013403          	ld	s0,128(sp)
ffffffe000201288:	09010113          	addi	sp,sp,144
ffffffe00020128c:	00008067          	ret

ffffffe000201290 <setup_vm_final>:

void setup_vm_final() {
ffffffe000201290:	fd010113          	addi	sp,sp,-48
ffffffe000201294:	02113423          	sd	ra,40(sp)
ffffffe000201298:	02813023          	sd	s0,32(sp)
ffffffe00020129c:	03010413          	addi	s0,sp,48
    memset(swapper_pg_dir, 0x0, PGSIZE);
ffffffe0002012a0:	00001637          	lui	a2,0x1
ffffffe0002012a4:	00000593          	li	a1,0
ffffffe0002012a8:	00007517          	auipc	a0,0x7
ffffffe0002012ac:	d5850513          	addi	a0,a0,-680 # ffffffe000208000 <swapper_pg_dir>
ffffffe0002012b0:	144010ef          	jal	ffffffe0002023f4 <memset>
    // mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
ffffffe0002012b4:	fffff597          	auipc	a1,0xfffff
ffffffe0002012b8:	d4c58593          	addi	a1,a1,-692 # ffffffe000200000 <_skernel>
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
ffffffe0002012bc:	fffff717          	auipc	a4,0xfffff
ffffffe0002012c0:	d4470713          	addi	a4,a4,-700 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe0002012c4:	04100793          	li	a5,65
ffffffe0002012c8:	01f79793          	slli	a5,a5,0x1f
ffffffe0002012cc:	00f70633          	add	a2,a4,a5
                   (uint64_t)_etext - (uint64_t)_stext,
ffffffe0002012d0:	00001717          	auipc	a4,0x1
ffffffe0002012d4:	19470713          	addi	a4,a4,404 # ffffffe000202464 <_etext>
ffffffe0002012d8:	fffff797          	auipc	a5,0xfffff
ffffffe0002012dc:	d2878793          	addi	a5,a5,-728 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir,
ffffffe0002012e0:	40f707b3          	sub	a5,a4,a5
ffffffe0002012e4:	00b00713          	li	a4,11
ffffffe0002012e8:	00078693          	mv	a3,a5
ffffffe0002012ec:	00007517          	auipc	a0,0x7
ffffffe0002012f0:	d1450513          	addi	a0,a0,-748 # ffffffe000208000 <swapper_pg_dir>
ffffffe0002012f4:	dadff0ef          	jal	ffffffe0002010a0 <create_mapping>
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
ffffffe0002012f8:	00002597          	auipc	a1,0x2
ffffffe0002012fc:	d0858593          	addi	a1,a1,-760 # ffffffe000203000 <_srodata>
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
ffffffe000201300:	00002717          	auipc	a4,0x2
ffffffe000201304:	d0070713          	addi	a4,a4,-768 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201308:	04100793          	li	a5,65
ffffffe00020130c:	01f79793          	slli	a5,a5,0x1f
ffffffe000201310:	00f70633          	add	a2,a4,a5
                   (uint64_t)_erodata - (uint64_t)_srodata,
ffffffe000201314:	00002717          	auipc	a4,0x2
ffffffe000201318:	f1c70713          	addi	a4,a4,-228 # ffffffe000203230 <_erodata>
ffffffe00020131c:	00002797          	auipc	a5,0x2
ffffffe000201320:	ce478793          	addi	a5,a5,-796 # ffffffe000203000 <_srodata>
    create_mapping(swapper_pg_dir,
ffffffe000201324:	40f707b3          	sub	a5,a4,a5
ffffffe000201328:	00300713          	li	a4,3
ffffffe00020132c:	00078693          	mv	a3,a5
ffffffe000201330:	00007517          	auipc	a0,0x7
ffffffe000201334:	cd050513          	addi	a0,a0,-816 # ffffffe000208000 <swapper_pg_dir>
ffffffe000201338:	d69ff0ef          	jal	ffffffe0002010a0 <create_mapping>
                    (uint64_t)_sdata,
                    pa_sdata,
                    PHY_END - pa_sdata,  // 正确大小
                    PTE_W | PTE_R | PTE_V);
    */
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
ffffffe00020133c:	00003717          	auipc	a4,0x3
ffffffe000201340:	cc470713          	addi	a4,a4,-828 # ffffffe000204000 <TIMECLOCK>
ffffffe000201344:	04100793          	li	a5,65
ffffffe000201348:	01f79793          	slli	a5,a5,0x1f
ffffffe00020134c:	00f707b3          	add	a5,a4,a5
ffffffe000201350:	fef43423          	sd	a5,-24(s0)
    create_mapping(swapper_pg_dir,
ffffffe000201354:	00003597          	auipc	a1,0x3
ffffffe000201358:	cac58593          	addi	a1,a1,-852 # ffffffe000204000 <TIMECLOCK>
ffffffe00020135c:	fe843603          	ld	a2,-24(s0)
                   (uint64_t)_sdata,
                   pa_sdata,
                   PHY_END - pa_sdata,
ffffffe000201360:	01100793          	li	a5,17
ffffffe000201364:	01b79713          	slli	a4,a5,0x1b
ffffffe000201368:	fe843783          	ld	a5,-24(s0)
ffffffe00020136c:	40f707b3          	sub	a5,a4,a5
    create_mapping(swapper_pg_dir,
ffffffe000201370:	00700713          	li	a4,7
ffffffe000201374:	00078693          	mv	a3,a5
ffffffe000201378:	00007517          	auipc	a0,0x7
ffffffe00020137c:	c8850513          	addi	a0,a0,-888 # ffffffe000208000 <swapper_pg_dir>
ffffffe000201380:	d21ff0ef          	jal	ffffffe0002010a0 <create_mapping>
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
ffffffe000201384:	00007717          	auipc	a4,0x7
ffffffe000201388:	c7c70713          	addi	a4,a4,-900 # ffffffe000208000 <swapper_pg_dir>
ffffffe00020138c:	04100793          	li	a5,65
ffffffe000201390:	01f79793          	slli	a5,a5,0x1f
ffffffe000201394:	00f707b3          	add	a5,a4,a5
ffffffe000201398:	00c7d793          	srli	a5,a5,0xc
ffffffe00020139c:	fef43023          	sd	a5,-32(s0)
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
ffffffe0002013a0:	fe043703          	ld	a4,-32(s0)
ffffffe0002013a4:	fff00793          	li	a5,-1
ffffffe0002013a8:	03f79793          	slli	a5,a5,0x3f
ffffffe0002013ac:	00f767b3          	or	a5,a4,a5
ffffffe0002013b0:	fcf43c23          	sd	a5,-40(s0)
    asm volatile("csrw satp, %0" :: "r"(satp_val));
ffffffe0002013b4:	fd843783          	ld	a5,-40(s0)
ffffffe0002013b8:	18079073          	csrw	satp,a5
    // flush TLB
    asm volatile("sfence.vma zero, zero");
ffffffe0002013bc:	12000073          	sfence.vma
    return;
ffffffe0002013c0:	00000013          	nop
ffffffe0002013c4:	02813083          	ld	ra,40(sp)
ffffffe0002013c8:	02013403          	ld	s0,32(sp)
ffffffe0002013cc:	03010113          	addi	sp,sp,48
ffffffe0002013d0:	00008067          	ret

ffffffe0002013d4 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
ffffffe0002013d4:	ff010113          	addi	sp,sp,-16
ffffffe0002013d8:	00113423          	sd	ra,8(sp)
ffffffe0002013dc:	00813023          	sd	s0,0(sp)
ffffffe0002013e0:	01010413          	addi	s0,sp,16
    // printk("2024");
    // printk(" ZJU Operating System\n");
    test();
ffffffe0002013e4:	01c000ef          	jal	ffffffe000201400 <test>
    return 0;
ffffffe0002013e8:	00000793          	li	a5,0
ffffffe0002013ec:	00078513          	mv	a0,a5
ffffffe0002013f0:	00813083          	ld	ra,8(sp)
ffffffe0002013f4:	00013403          	ld	s0,0(sp)
ffffffe0002013f8:	01010113          	addi	sp,sp,16
ffffffe0002013fc:	00008067          	ret

ffffffe000201400 <test>:
// }




void test() {
ffffffe000201400:	fe010113          	addi	sp,sp,-32
ffffffe000201404:	00813c23          	sd	s0,24(sp)
ffffffe000201408:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
ffffffe00020140c:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
ffffffe000201410:	fec42783          	lw	a5,-20(s0)
ffffffe000201414:	0017879b          	addiw	a5,a5,1
ffffffe000201418:	fef42623          	sw	a5,-20(s0)
ffffffe00020141c:	fec42783          	lw	a5,-20(s0)
ffffffe000201420:	00078713          	mv	a4,a5
ffffffe000201424:	1dcd67b7          	lui	a5,0x1dcd6
ffffffe000201428:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <PHY_SIZE+0x15cd6500>
ffffffe00020142c:	02f767bb          	remw	a5,a4,a5
ffffffe000201430:	0007879b          	sext.w	a5,a5
ffffffe000201434:	fc079ee3          	bnez	a5,ffffffe000201410 <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
ffffffe000201438:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
ffffffe00020143c:	fd5ff06f          	j	ffffffe000201410 <test+0x10>

ffffffe000201440 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000201440:	fe010113          	addi	sp,sp,-32
ffffffe000201444:	00113c23          	sd	ra,24(sp)
ffffffe000201448:	00813823          	sd	s0,16(sp)
ffffffe00020144c:	02010413          	addi	s0,sp,32
ffffffe000201450:	00050793          	mv	a5,a0
ffffffe000201454:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000201458:	fec42783          	lw	a5,-20(s0)
ffffffe00020145c:	0ff7f793          	zext.b	a5,a5
ffffffe000201460:	00078513          	mv	a0,a5
ffffffe000201464:	8a1ff0ef          	jal	ffffffe000200d04 <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000201468:	fec42783          	lw	a5,-20(s0)
ffffffe00020146c:	0ff7f793          	zext.b	a5,a5
ffffffe000201470:	0007879b          	sext.w	a5,a5
}
ffffffe000201474:	00078513          	mv	a0,a5
ffffffe000201478:	01813083          	ld	ra,24(sp)
ffffffe00020147c:	01013403          	ld	s0,16(sp)
ffffffe000201480:	02010113          	addi	sp,sp,32
ffffffe000201484:	00008067          	ret

ffffffe000201488 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000201488:	fe010113          	addi	sp,sp,-32
ffffffe00020148c:	00813c23          	sd	s0,24(sp)
ffffffe000201490:	02010413          	addi	s0,sp,32
ffffffe000201494:	00050793          	mv	a5,a0
ffffffe000201498:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe00020149c:	fec42783          	lw	a5,-20(s0)
ffffffe0002014a0:	0007871b          	sext.w	a4,a5
ffffffe0002014a4:	02000793          	li	a5,32
ffffffe0002014a8:	02f70263          	beq	a4,a5,ffffffe0002014cc <isspace+0x44>
ffffffe0002014ac:	fec42783          	lw	a5,-20(s0)
ffffffe0002014b0:	0007871b          	sext.w	a4,a5
ffffffe0002014b4:	00800793          	li	a5,8
ffffffe0002014b8:	00e7de63          	bge	a5,a4,ffffffe0002014d4 <isspace+0x4c>
ffffffe0002014bc:	fec42783          	lw	a5,-20(s0)
ffffffe0002014c0:	0007871b          	sext.w	a4,a5
ffffffe0002014c4:	00d00793          	li	a5,13
ffffffe0002014c8:	00e7c663          	blt	a5,a4,ffffffe0002014d4 <isspace+0x4c>
ffffffe0002014cc:	00100793          	li	a5,1
ffffffe0002014d0:	0080006f          	j	ffffffe0002014d8 <isspace+0x50>
ffffffe0002014d4:	00000793          	li	a5,0
}
ffffffe0002014d8:	00078513          	mv	a0,a5
ffffffe0002014dc:	01813403          	ld	s0,24(sp)
ffffffe0002014e0:	02010113          	addi	sp,sp,32
ffffffe0002014e4:	00008067          	ret

ffffffe0002014e8 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe0002014e8:	fb010113          	addi	sp,sp,-80
ffffffe0002014ec:	04113423          	sd	ra,72(sp)
ffffffe0002014f0:	04813023          	sd	s0,64(sp)
ffffffe0002014f4:	05010413          	addi	s0,sp,80
ffffffe0002014f8:	fca43423          	sd	a0,-56(s0)
ffffffe0002014fc:	fcb43023          	sd	a1,-64(s0)
ffffffe000201500:	00060793          	mv	a5,a2
ffffffe000201504:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000201508:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe00020150c:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000201510:	fc843783          	ld	a5,-56(s0)
ffffffe000201514:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000201518:	0100006f          	j	ffffffe000201528 <strtol+0x40>
        p++;
ffffffe00020151c:	fd843783          	ld	a5,-40(s0)
ffffffe000201520:	00178793          	addi	a5,a5,1
ffffffe000201524:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000201528:	fd843783          	ld	a5,-40(s0)
ffffffe00020152c:	0007c783          	lbu	a5,0(a5)
ffffffe000201530:	0007879b          	sext.w	a5,a5
ffffffe000201534:	00078513          	mv	a0,a5
ffffffe000201538:	f51ff0ef          	jal	ffffffe000201488 <isspace>
ffffffe00020153c:	00050793          	mv	a5,a0
ffffffe000201540:	fc079ee3          	bnez	a5,ffffffe00020151c <strtol+0x34>
    }

    if (*p == '-') {
ffffffe000201544:	fd843783          	ld	a5,-40(s0)
ffffffe000201548:	0007c783          	lbu	a5,0(a5)
ffffffe00020154c:	00078713          	mv	a4,a5
ffffffe000201550:	02d00793          	li	a5,45
ffffffe000201554:	00f71e63          	bne	a4,a5,ffffffe000201570 <strtol+0x88>
        neg = true;
ffffffe000201558:	00100793          	li	a5,1
ffffffe00020155c:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000201560:	fd843783          	ld	a5,-40(s0)
ffffffe000201564:	00178793          	addi	a5,a5,1
ffffffe000201568:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020156c:	0240006f          	j	ffffffe000201590 <strtol+0xa8>
    } else if (*p == '+') {
ffffffe000201570:	fd843783          	ld	a5,-40(s0)
ffffffe000201574:	0007c783          	lbu	a5,0(a5)
ffffffe000201578:	00078713          	mv	a4,a5
ffffffe00020157c:	02b00793          	li	a5,43
ffffffe000201580:	00f71863          	bne	a4,a5,ffffffe000201590 <strtol+0xa8>
        p++;
ffffffe000201584:	fd843783          	ld	a5,-40(s0)
ffffffe000201588:	00178793          	addi	a5,a5,1
ffffffe00020158c:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000201590:	fbc42783          	lw	a5,-68(s0)
ffffffe000201594:	0007879b          	sext.w	a5,a5
ffffffe000201598:	06079c63          	bnez	a5,ffffffe000201610 <strtol+0x128>
        if (*p == '0') {
ffffffe00020159c:	fd843783          	ld	a5,-40(s0)
ffffffe0002015a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002015a4:	00078713          	mv	a4,a5
ffffffe0002015a8:	03000793          	li	a5,48
ffffffe0002015ac:	04f71e63          	bne	a4,a5,ffffffe000201608 <strtol+0x120>
            p++;
ffffffe0002015b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015b4:	00178793          	addi	a5,a5,1
ffffffe0002015b8:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe0002015bc:	fd843783          	ld	a5,-40(s0)
ffffffe0002015c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002015c4:	00078713          	mv	a4,a5
ffffffe0002015c8:	07800793          	li	a5,120
ffffffe0002015cc:	00f70c63          	beq	a4,a5,ffffffe0002015e4 <strtol+0xfc>
ffffffe0002015d0:	fd843783          	ld	a5,-40(s0)
ffffffe0002015d4:	0007c783          	lbu	a5,0(a5)
ffffffe0002015d8:	00078713          	mv	a4,a5
ffffffe0002015dc:	05800793          	li	a5,88
ffffffe0002015e0:	00f71e63          	bne	a4,a5,ffffffe0002015fc <strtol+0x114>
                base = 16;
ffffffe0002015e4:	01000793          	li	a5,16
ffffffe0002015e8:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe0002015ec:	fd843783          	ld	a5,-40(s0)
ffffffe0002015f0:	00178793          	addi	a5,a5,1
ffffffe0002015f4:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002015f8:	0180006f          	j	ffffffe000201610 <strtol+0x128>
            } else {
                base = 8;
ffffffe0002015fc:	00800793          	li	a5,8
ffffffe000201600:	faf42e23          	sw	a5,-68(s0)
ffffffe000201604:	00c0006f          	j	ffffffe000201610 <strtol+0x128>
            }
        } else {
            base = 10;
ffffffe000201608:	00a00793          	li	a5,10
ffffffe00020160c:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000201610:	fd843783          	ld	a5,-40(s0)
ffffffe000201614:	0007c783          	lbu	a5,0(a5)
ffffffe000201618:	00078713          	mv	a4,a5
ffffffe00020161c:	02f00793          	li	a5,47
ffffffe000201620:	02e7f863          	bgeu	a5,a4,ffffffe000201650 <strtol+0x168>
ffffffe000201624:	fd843783          	ld	a5,-40(s0)
ffffffe000201628:	0007c783          	lbu	a5,0(a5)
ffffffe00020162c:	00078713          	mv	a4,a5
ffffffe000201630:	03900793          	li	a5,57
ffffffe000201634:	00e7ee63          	bltu	a5,a4,ffffffe000201650 <strtol+0x168>
            digit = *p - '0';
ffffffe000201638:	fd843783          	ld	a5,-40(s0)
ffffffe00020163c:	0007c783          	lbu	a5,0(a5)
ffffffe000201640:	0007879b          	sext.w	a5,a5
ffffffe000201644:	fd07879b          	addiw	a5,a5,-48
ffffffe000201648:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020164c:	0800006f          	j	ffffffe0002016cc <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000201650:	fd843783          	ld	a5,-40(s0)
ffffffe000201654:	0007c783          	lbu	a5,0(a5)
ffffffe000201658:	00078713          	mv	a4,a5
ffffffe00020165c:	06000793          	li	a5,96
ffffffe000201660:	02e7f863          	bgeu	a5,a4,ffffffe000201690 <strtol+0x1a8>
ffffffe000201664:	fd843783          	ld	a5,-40(s0)
ffffffe000201668:	0007c783          	lbu	a5,0(a5)
ffffffe00020166c:	00078713          	mv	a4,a5
ffffffe000201670:	07a00793          	li	a5,122
ffffffe000201674:	00e7ee63          	bltu	a5,a4,ffffffe000201690 <strtol+0x1a8>
            digit = *p - ('a' - 10);
ffffffe000201678:	fd843783          	ld	a5,-40(s0)
ffffffe00020167c:	0007c783          	lbu	a5,0(a5)
ffffffe000201680:	0007879b          	sext.w	a5,a5
ffffffe000201684:	fa97879b          	addiw	a5,a5,-87
ffffffe000201688:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020168c:	0400006f          	j	ffffffe0002016cc <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000201690:	fd843783          	ld	a5,-40(s0)
ffffffe000201694:	0007c783          	lbu	a5,0(a5)
ffffffe000201698:	00078713          	mv	a4,a5
ffffffe00020169c:	04000793          	li	a5,64
ffffffe0002016a0:	06e7f863          	bgeu	a5,a4,ffffffe000201710 <strtol+0x228>
ffffffe0002016a4:	fd843783          	ld	a5,-40(s0)
ffffffe0002016a8:	0007c783          	lbu	a5,0(a5)
ffffffe0002016ac:	00078713          	mv	a4,a5
ffffffe0002016b0:	05a00793          	li	a5,90
ffffffe0002016b4:	04e7ee63          	bltu	a5,a4,ffffffe000201710 <strtol+0x228>
            digit = *p - ('A' - 10);
ffffffe0002016b8:	fd843783          	ld	a5,-40(s0)
ffffffe0002016bc:	0007c783          	lbu	a5,0(a5)
ffffffe0002016c0:	0007879b          	sext.w	a5,a5
ffffffe0002016c4:	fc97879b          	addiw	a5,a5,-55
ffffffe0002016c8:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe0002016cc:	fd442783          	lw	a5,-44(s0)
ffffffe0002016d0:	00078713          	mv	a4,a5
ffffffe0002016d4:	fbc42783          	lw	a5,-68(s0)
ffffffe0002016d8:	0007071b          	sext.w	a4,a4
ffffffe0002016dc:	0007879b          	sext.w	a5,a5
ffffffe0002016e0:	02f75663          	bge	a4,a5,ffffffe00020170c <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
ffffffe0002016e4:	fbc42703          	lw	a4,-68(s0)
ffffffe0002016e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002016ec:	02f70733          	mul	a4,a4,a5
ffffffe0002016f0:	fd442783          	lw	a5,-44(s0)
ffffffe0002016f4:	00f707b3          	add	a5,a4,a5
ffffffe0002016f8:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe0002016fc:	fd843783          	ld	a5,-40(s0)
ffffffe000201700:	00178793          	addi	a5,a5,1
ffffffe000201704:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000201708:	f09ff06f          	j	ffffffe000201610 <strtol+0x128>
            break;
ffffffe00020170c:	00000013          	nop
    }

    if (endptr) {
ffffffe000201710:	fc043783          	ld	a5,-64(s0)
ffffffe000201714:	00078863          	beqz	a5,ffffffe000201724 <strtol+0x23c>
        *endptr = (char *)p;
ffffffe000201718:	fc043783          	ld	a5,-64(s0)
ffffffe00020171c:	fd843703          	ld	a4,-40(s0)
ffffffe000201720:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000201724:	fe744783          	lbu	a5,-25(s0)
ffffffe000201728:	0ff7f793          	zext.b	a5,a5
ffffffe00020172c:	00078863          	beqz	a5,ffffffe00020173c <strtol+0x254>
ffffffe000201730:	fe843783          	ld	a5,-24(s0)
ffffffe000201734:	40f007b3          	neg	a5,a5
ffffffe000201738:	0080006f          	j	ffffffe000201740 <strtol+0x258>
ffffffe00020173c:	fe843783          	ld	a5,-24(s0)
}
ffffffe000201740:	00078513          	mv	a0,a5
ffffffe000201744:	04813083          	ld	ra,72(sp)
ffffffe000201748:	04013403          	ld	s0,64(sp)
ffffffe00020174c:	05010113          	addi	sp,sp,80
ffffffe000201750:	00008067          	ret

ffffffe000201754 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000201754:	fd010113          	addi	sp,sp,-48
ffffffe000201758:	02113423          	sd	ra,40(sp)
ffffffe00020175c:	02813023          	sd	s0,32(sp)
ffffffe000201760:	03010413          	addi	s0,sp,48
ffffffe000201764:	fca43c23          	sd	a0,-40(s0)
ffffffe000201768:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe00020176c:	fd043783          	ld	a5,-48(s0)
ffffffe000201770:	00079863          	bnez	a5,ffffffe000201780 <puts_wo_nl+0x2c>
        s = "(null)";
ffffffe000201774:	00002797          	auipc	a5,0x2
ffffffe000201778:	a6478793          	addi	a5,a5,-1436 # ffffffe0002031d8 <_srodata+0x1d8>
ffffffe00020177c:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000201780:	fd043783          	ld	a5,-48(s0)
ffffffe000201784:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000201788:	0240006f          	j	ffffffe0002017ac <puts_wo_nl+0x58>
        putch(*p++);
ffffffe00020178c:	fe843783          	ld	a5,-24(s0)
ffffffe000201790:	00178713          	addi	a4,a5,1
ffffffe000201794:	fee43423          	sd	a4,-24(s0)
ffffffe000201798:	0007c783          	lbu	a5,0(a5)
ffffffe00020179c:	0007871b          	sext.w	a4,a5
ffffffe0002017a0:	fd843783          	ld	a5,-40(s0)
ffffffe0002017a4:	00070513          	mv	a0,a4
ffffffe0002017a8:	000780e7          	jalr	a5
    while (*p) {
ffffffe0002017ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002017b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002017b4:	fc079ce3          	bnez	a5,ffffffe00020178c <puts_wo_nl+0x38>
    }
    return p - s;
ffffffe0002017b8:	fe843703          	ld	a4,-24(s0)
ffffffe0002017bc:	fd043783          	ld	a5,-48(s0)
ffffffe0002017c0:	40f707b3          	sub	a5,a4,a5
ffffffe0002017c4:	0007879b          	sext.w	a5,a5
}
ffffffe0002017c8:	00078513          	mv	a0,a5
ffffffe0002017cc:	02813083          	ld	ra,40(sp)
ffffffe0002017d0:	02013403          	ld	s0,32(sp)
ffffffe0002017d4:	03010113          	addi	sp,sp,48
ffffffe0002017d8:	00008067          	ret

ffffffe0002017dc <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe0002017dc:	f9010113          	addi	sp,sp,-112
ffffffe0002017e0:	06113423          	sd	ra,104(sp)
ffffffe0002017e4:	06813023          	sd	s0,96(sp)
ffffffe0002017e8:	07010413          	addi	s0,sp,112
ffffffe0002017ec:	faa43423          	sd	a0,-88(s0)
ffffffe0002017f0:	fab43023          	sd	a1,-96(s0)
ffffffe0002017f4:	00060793          	mv	a5,a2
ffffffe0002017f8:	f8d43823          	sd	a3,-112(s0)
ffffffe0002017fc:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000201800:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201804:	0ff7f793          	zext.b	a5,a5
ffffffe000201808:	02078663          	beqz	a5,ffffffe000201834 <print_dec_int+0x58>
ffffffe00020180c:	fa043703          	ld	a4,-96(s0)
ffffffe000201810:	fff00793          	li	a5,-1
ffffffe000201814:	03f79793          	slli	a5,a5,0x3f
ffffffe000201818:	00f71e63          	bne	a4,a5,ffffffe000201834 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe00020181c:	00002597          	auipc	a1,0x2
ffffffe000201820:	9c458593          	addi	a1,a1,-1596 # ffffffe0002031e0 <_srodata+0x1e0>
ffffffe000201824:	fa843503          	ld	a0,-88(s0)
ffffffe000201828:	f2dff0ef          	jal	ffffffe000201754 <puts_wo_nl>
ffffffe00020182c:	00050793          	mv	a5,a0
ffffffe000201830:	2a00006f          	j	ffffffe000201ad0 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000201834:	f9043783          	ld	a5,-112(s0)
ffffffe000201838:	00c7a783          	lw	a5,12(a5)
ffffffe00020183c:	00079a63          	bnez	a5,ffffffe000201850 <print_dec_int+0x74>
ffffffe000201840:	fa043783          	ld	a5,-96(s0)
ffffffe000201844:	00079663          	bnez	a5,ffffffe000201850 <print_dec_int+0x74>
        return 0;
ffffffe000201848:	00000793          	li	a5,0
ffffffe00020184c:	2840006f          	j	ffffffe000201ad0 <print_dec_int+0x2f4>
    }

    bool neg = false;
ffffffe000201850:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000201854:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201858:	0ff7f793          	zext.b	a5,a5
ffffffe00020185c:	02078063          	beqz	a5,ffffffe00020187c <print_dec_int+0xa0>
ffffffe000201860:	fa043783          	ld	a5,-96(s0)
ffffffe000201864:	0007dc63          	bgez	a5,ffffffe00020187c <print_dec_int+0xa0>
        neg = true;
ffffffe000201868:	00100793          	li	a5,1
ffffffe00020186c:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000201870:	fa043783          	ld	a5,-96(s0)
ffffffe000201874:	40f007b3          	neg	a5,a5
ffffffe000201878:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe00020187c:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000201880:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201884:	0ff7f793          	zext.b	a5,a5
ffffffe000201888:	02078863          	beqz	a5,ffffffe0002018b8 <print_dec_int+0xdc>
ffffffe00020188c:	fef44783          	lbu	a5,-17(s0)
ffffffe000201890:	0ff7f793          	zext.b	a5,a5
ffffffe000201894:	00079e63          	bnez	a5,ffffffe0002018b0 <print_dec_int+0xd4>
ffffffe000201898:	f9043783          	ld	a5,-112(s0)
ffffffe00020189c:	0057c783          	lbu	a5,5(a5)
ffffffe0002018a0:	00079863          	bnez	a5,ffffffe0002018b0 <print_dec_int+0xd4>
ffffffe0002018a4:	f9043783          	ld	a5,-112(s0)
ffffffe0002018a8:	0047c783          	lbu	a5,4(a5)
ffffffe0002018ac:	00078663          	beqz	a5,ffffffe0002018b8 <print_dec_int+0xdc>
ffffffe0002018b0:	00100793          	li	a5,1
ffffffe0002018b4:	0080006f          	j	ffffffe0002018bc <print_dec_int+0xe0>
ffffffe0002018b8:	00000793          	li	a5,0
ffffffe0002018bc:	fcf40ba3          	sb	a5,-41(s0)
ffffffe0002018c0:	fd744783          	lbu	a5,-41(s0)
ffffffe0002018c4:	0017f793          	andi	a5,a5,1
ffffffe0002018c8:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe0002018cc:	fa043703          	ld	a4,-96(s0)
ffffffe0002018d0:	00a00793          	li	a5,10
ffffffe0002018d4:	02f777b3          	remu	a5,a4,a5
ffffffe0002018d8:	0ff7f713          	zext.b	a4,a5
ffffffe0002018dc:	fe842783          	lw	a5,-24(s0)
ffffffe0002018e0:	0017869b          	addiw	a3,a5,1
ffffffe0002018e4:	fed42423          	sw	a3,-24(s0)
ffffffe0002018e8:	0307071b          	addiw	a4,a4,48
ffffffe0002018ec:	0ff77713          	zext.b	a4,a4
ffffffe0002018f0:	ff078793          	addi	a5,a5,-16
ffffffe0002018f4:	008787b3          	add	a5,a5,s0
ffffffe0002018f8:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe0002018fc:	fa043703          	ld	a4,-96(s0)
ffffffe000201900:	00a00793          	li	a5,10
ffffffe000201904:	02f757b3          	divu	a5,a4,a5
ffffffe000201908:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe00020190c:	fa043783          	ld	a5,-96(s0)
ffffffe000201910:	fa079ee3          	bnez	a5,ffffffe0002018cc <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000201914:	f9043783          	ld	a5,-112(s0)
ffffffe000201918:	00c7a783          	lw	a5,12(a5)
ffffffe00020191c:	00078713          	mv	a4,a5
ffffffe000201920:	fff00793          	li	a5,-1
ffffffe000201924:	02f71063          	bne	a4,a5,ffffffe000201944 <print_dec_int+0x168>
ffffffe000201928:	f9043783          	ld	a5,-112(s0)
ffffffe00020192c:	0037c783          	lbu	a5,3(a5)
ffffffe000201930:	00078a63          	beqz	a5,ffffffe000201944 <print_dec_int+0x168>
        flags->prec = flags->width;
ffffffe000201934:	f9043783          	ld	a5,-112(s0)
ffffffe000201938:	0087a703          	lw	a4,8(a5)
ffffffe00020193c:	f9043783          	ld	a5,-112(s0)
ffffffe000201940:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000201944:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000201948:	f9043783          	ld	a5,-112(s0)
ffffffe00020194c:	0087a703          	lw	a4,8(a5)
ffffffe000201950:	fe842783          	lw	a5,-24(s0)
ffffffe000201954:	fcf42823          	sw	a5,-48(s0)
ffffffe000201958:	f9043783          	ld	a5,-112(s0)
ffffffe00020195c:	00c7a783          	lw	a5,12(a5)
ffffffe000201960:	fcf42623          	sw	a5,-52(s0)
ffffffe000201964:	fd042783          	lw	a5,-48(s0)
ffffffe000201968:	00078593          	mv	a1,a5
ffffffe00020196c:	fcc42783          	lw	a5,-52(s0)
ffffffe000201970:	00078613          	mv	a2,a5
ffffffe000201974:	0006069b          	sext.w	a3,a2
ffffffe000201978:	0005879b          	sext.w	a5,a1
ffffffe00020197c:	00f6d463          	bge	a3,a5,ffffffe000201984 <print_dec_int+0x1a8>
ffffffe000201980:	00058613          	mv	a2,a1
ffffffe000201984:	0006079b          	sext.w	a5,a2
ffffffe000201988:	40f707bb          	subw	a5,a4,a5
ffffffe00020198c:	0007871b          	sext.w	a4,a5
ffffffe000201990:	fd744783          	lbu	a5,-41(s0)
ffffffe000201994:	0007879b          	sext.w	a5,a5
ffffffe000201998:	40f707bb          	subw	a5,a4,a5
ffffffe00020199c:	fef42023          	sw	a5,-32(s0)
ffffffe0002019a0:	0280006f          	j	ffffffe0002019c8 <print_dec_int+0x1ec>
        putch(' ');
ffffffe0002019a4:	fa843783          	ld	a5,-88(s0)
ffffffe0002019a8:	02000513          	li	a0,32
ffffffe0002019ac:	000780e7          	jalr	a5
        ++written;
ffffffe0002019b0:	fe442783          	lw	a5,-28(s0)
ffffffe0002019b4:	0017879b          	addiw	a5,a5,1
ffffffe0002019b8:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe0002019bc:	fe042783          	lw	a5,-32(s0)
ffffffe0002019c0:	fff7879b          	addiw	a5,a5,-1
ffffffe0002019c4:	fef42023          	sw	a5,-32(s0)
ffffffe0002019c8:	fe042783          	lw	a5,-32(s0)
ffffffe0002019cc:	0007879b          	sext.w	a5,a5
ffffffe0002019d0:	fcf04ae3          	bgtz	a5,ffffffe0002019a4 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
ffffffe0002019d4:	fd744783          	lbu	a5,-41(s0)
ffffffe0002019d8:	0ff7f793          	zext.b	a5,a5
ffffffe0002019dc:	04078463          	beqz	a5,ffffffe000201a24 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe0002019e0:	fef44783          	lbu	a5,-17(s0)
ffffffe0002019e4:	0ff7f793          	zext.b	a5,a5
ffffffe0002019e8:	00078663          	beqz	a5,ffffffe0002019f4 <print_dec_int+0x218>
ffffffe0002019ec:	02d00793          	li	a5,45
ffffffe0002019f0:	01c0006f          	j	ffffffe000201a0c <print_dec_int+0x230>
ffffffe0002019f4:	f9043783          	ld	a5,-112(s0)
ffffffe0002019f8:	0057c783          	lbu	a5,5(a5)
ffffffe0002019fc:	00078663          	beqz	a5,ffffffe000201a08 <print_dec_int+0x22c>
ffffffe000201a00:	02b00793          	li	a5,43
ffffffe000201a04:	0080006f          	j	ffffffe000201a0c <print_dec_int+0x230>
ffffffe000201a08:	02000793          	li	a5,32
ffffffe000201a0c:	fa843703          	ld	a4,-88(s0)
ffffffe000201a10:	00078513          	mv	a0,a5
ffffffe000201a14:	000700e7          	jalr	a4
        ++written;
ffffffe000201a18:	fe442783          	lw	a5,-28(s0)
ffffffe000201a1c:	0017879b          	addiw	a5,a5,1
ffffffe000201a20:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000201a24:	fe842783          	lw	a5,-24(s0)
ffffffe000201a28:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201a2c:	0280006f          	j	ffffffe000201a54 <print_dec_int+0x278>
        putch('0');
ffffffe000201a30:	fa843783          	ld	a5,-88(s0)
ffffffe000201a34:	03000513          	li	a0,48
ffffffe000201a38:	000780e7          	jalr	a5
        ++written;
ffffffe000201a3c:	fe442783          	lw	a5,-28(s0)
ffffffe000201a40:	0017879b          	addiw	a5,a5,1
ffffffe000201a44:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe000201a48:	fdc42783          	lw	a5,-36(s0)
ffffffe000201a4c:	0017879b          	addiw	a5,a5,1
ffffffe000201a50:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201a54:	f9043783          	ld	a5,-112(s0)
ffffffe000201a58:	00c7a703          	lw	a4,12(a5)
ffffffe000201a5c:	fd744783          	lbu	a5,-41(s0)
ffffffe000201a60:	0007879b          	sext.w	a5,a5
ffffffe000201a64:	40f707bb          	subw	a5,a4,a5
ffffffe000201a68:	0007871b          	sext.w	a4,a5
ffffffe000201a6c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201a70:	0007879b          	sext.w	a5,a5
ffffffe000201a74:	fae7cee3          	blt	a5,a4,ffffffe000201a30 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000201a78:	fe842783          	lw	a5,-24(s0)
ffffffe000201a7c:	fff7879b          	addiw	a5,a5,-1
ffffffe000201a80:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201a84:	03c0006f          	j	ffffffe000201ac0 <print_dec_int+0x2e4>
        putch(buf[i]);
ffffffe000201a88:	fd842783          	lw	a5,-40(s0)
ffffffe000201a8c:	ff078793          	addi	a5,a5,-16
ffffffe000201a90:	008787b3          	add	a5,a5,s0
ffffffe000201a94:	fc87c783          	lbu	a5,-56(a5)
ffffffe000201a98:	0007871b          	sext.w	a4,a5
ffffffe000201a9c:	fa843783          	ld	a5,-88(s0)
ffffffe000201aa0:	00070513          	mv	a0,a4
ffffffe000201aa4:	000780e7          	jalr	a5
        ++written;
ffffffe000201aa8:	fe442783          	lw	a5,-28(s0)
ffffffe000201aac:	0017879b          	addiw	a5,a5,1
ffffffe000201ab0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000201ab4:	fd842783          	lw	a5,-40(s0)
ffffffe000201ab8:	fff7879b          	addiw	a5,a5,-1
ffffffe000201abc:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201ac0:	fd842783          	lw	a5,-40(s0)
ffffffe000201ac4:	0007879b          	sext.w	a5,a5
ffffffe000201ac8:	fc07d0e3          	bgez	a5,ffffffe000201a88 <print_dec_int+0x2ac>
    }

    return written;
ffffffe000201acc:	fe442783          	lw	a5,-28(s0)
}
ffffffe000201ad0:	00078513          	mv	a0,a5
ffffffe000201ad4:	06813083          	ld	ra,104(sp)
ffffffe000201ad8:	06013403          	ld	s0,96(sp)
ffffffe000201adc:	07010113          	addi	sp,sp,112
ffffffe000201ae0:	00008067          	ret

ffffffe000201ae4 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000201ae4:	f4010113          	addi	sp,sp,-192
ffffffe000201ae8:	0a113c23          	sd	ra,184(sp)
ffffffe000201aec:	0a813823          	sd	s0,176(sp)
ffffffe000201af0:	0c010413          	addi	s0,sp,192
ffffffe000201af4:	f4a43c23          	sd	a0,-168(s0)
ffffffe000201af8:	f4b43823          	sd	a1,-176(s0)
ffffffe000201afc:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000201b00:	f8043023          	sd	zero,-128(s0)
ffffffe000201b04:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000201b08:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe000201b0c:	7a40006f          	j	ffffffe0002022b0 <vprintfmt+0x7cc>
        if (flags.in_format) {
ffffffe000201b10:	f8044783          	lbu	a5,-128(s0)
ffffffe000201b14:	72078e63          	beqz	a5,ffffffe000202250 <vprintfmt+0x76c>
            if (*fmt == '#') {
ffffffe000201b18:	f5043783          	ld	a5,-176(s0)
ffffffe000201b1c:	0007c783          	lbu	a5,0(a5)
ffffffe000201b20:	00078713          	mv	a4,a5
ffffffe000201b24:	02300793          	li	a5,35
ffffffe000201b28:	00f71863          	bne	a4,a5,ffffffe000201b38 <vprintfmt+0x54>
                flags.sharpflag = true;
ffffffe000201b2c:	00100793          	li	a5,1
ffffffe000201b30:	f8f40123          	sb	a5,-126(s0)
ffffffe000201b34:	7700006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
ffffffe000201b38:	f5043783          	ld	a5,-176(s0)
ffffffe000201b3c:	0007c783          	lbu	a5,0(a5)
ffffffe000201b40:	00078713          	mv	a4,a5
ffffffe000201b44:	03000793          	li	a5,48
ffffffe000201b48:	00f71863          	bne	a4,a5,ffffffe000201b58 <vprintfmt+0x74>
                flags.zeroflag = true;
ffffffe000201b4c:	00100793          	li	a5,1
ffffffe000201b50:	f8f401a3          	sb	a5,-125(s0)
ffffffe000201b54:	7500006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe000201b58:	f5043783          	ld	a5,-176(s0)
ffffffe000201b5c:	0007c783          	lbu	a5,0(a5)
ffffffe000201b60:	00078713          	mv	a4,a5
ffffffe000201b64:	06c00793          	li	a5,108
ffffffe000201b68:	04f70063          	beq	a4,a5,ffffffe000201ba8 <vprintfmt+0xc4>
ffffffe000201b6c:	f5043783          	ld	a5,-176(s0)
ffffffe000201b70:	0007c783          	lbu	a5,0(a5)
ffffffe000201b74:	00078713          	mv	a4,a5
ffffffe000201b78:	07a00793          	li	a5,122
ffffffe000201b7c:	02f70663          	beq	a4,a5,ffffffe000201ba8 <vprintfmt+0xc4>
ffffffe000201b80:	f5043783          	ld	a5,-176(s0)
ffffffe000201b84:	0007c783          	lbu	a5,0(a5)
ffffffe000201b88:	00078713          	mv	a4,a5
ffffffe000201b8c:	07400793          	li	a5,116
ffffffe000201b90:	00f70c63          	beq	a4,a5,ffffffe000201ba8 <vprintfmt+0xc4>
ffffffe000201b94:	f5043783          	ld	a5,-176(s0)
ffffffe000201b98:	0007c783          	lbu	a5,0(a5)
ffffffe000201b9c:	00078713          	mv	a4,a5
ffffffe000201ba0:	06a00793          	li	a5,106
ffffffe000201ba4:	00f71863          	bne	a4,a5,ffffffe000201bb4 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe000201ba8:	00100793          	li	a5,1
ffffffe000201bac:	f8f400a3          	sb	a5,-127(s0)
ffffffe000201bb0:	6f40006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
ffffffe000201bb4:	f5043783          	ld	a5,-176(s0)
ffffffe000201bb8:	0007c783          	lbu	a5,0(a5)
ffffffe000201bbc:	00078713          	mv	a4,a5
ffffffe000201bc0:	02b00793          	li	a5,43
ffffffe000201bc4:	00f71863          	bne	a4,a5,ffffffe000201bd4 <vprintfmt+0xf0>
                flags.sign = true;
ffffffe000201bc8:	00100793          	li	a5,1
ffffffe000201bcc:	f8f402a3          	sb	a5,-123(s0)
ffffffe000201bd0:	6d40006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
ffffffe000201bd4:	f5043783          	ld	a5,-176(s0)
ffffffe000201bd8:	0007c783          	lbu	a5,0(a5)
ffffffe000201bdc:	00078713          	mv	a4,a5
ffffffe000201be0:	02000793          	li	a5,32
ffffffe000201be4:	00f71863          	bne	a4,a5,ffffffe000201bf4 <vprintfmt+0x110>
                flags.spaceflag = true;
ffffffe000201be8:	00100793          	li	a5,1
ffffffe000201bec:	f8f40223          	sb	a5,-124(s0)
ffffffe000201bf0:	6b40006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
ffffffe000201bf4:	f5043783          	ld	a5,-176(s0)
ffffffe000201bf8:	0007c783          	lbu	a5,0(a5)
ffffffe000201bfc:	00078713          	mv	a4,a5
ffffffe000201c00:	02a00793          	li	a5,42
ffffffe000201c04:	00f71e63          	bne	a4,a5,ffffffe000201c20 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
ffffffe000201c08:	f4843783          	ld	a5,-184(s0)
ffffffe000201c0c:	00878713          	addi	a4,a5,8
ffffffe000201c10:	f4e43423          	sd	a4,-184(s0)
ffffffe000201c14:	0007a783          	lw	a5,0(a5)
ffffffe000201c18:	f8f42423          	sw	a5,-120(s0)
ffffffe000201c1c:	6880006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000201c20:	f5043783          	ld	a5,-176(s0)
ffffffe000201c24:	0007c783          	lbu	a5,0(a5)
ffffffe000201c28:	00078713          	mv	a4,a5
ffffffe000201c2c:	03000793          	li	a5,48
ffffffe000201c30:	04e7f663          	bgeu	a5,a4,ffffffe000201c7c <vprintfmt+0x198>
ffffffe000201c34:	f5043783          	ld	a5,-176(s0)
ffffffe000201c38:	0007c783          	lbu	a5,0(a5)
ffffffe000201c3c:	00078713          	mv	a4,a5
ffffffe000201c40:	03900793          	li	a5,57
ffffffe000201c44:	02e7ec63          	bltu	a5,a4,ffffffe000201c7c <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000201c48:	f5043783          	ld	a5,-176(s0)
ffffffe000201c4c:	f5040713          	addi	a4,s0,-176
ffffffe000201c50:	00a00613          	li	a2,10
ffffffe000201c54:	00070593          	mv	a1,a4
ffffffe000201c58:	00078513          	mv	a0,a5
ffffffe000201c5c:	88dff0ef          	jal	ffffffe0002014e8 <strtol>
ffffffe000201c60:	00050793          	mv	a5,a0
ffffffe000201c64:	0007879b          	sext.w	a5,a5
ffffffe000201c68:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000201c6c:	f5043783          	ld	a5,-176(s0)
ffffffe000201c70:	fff78793          	addi	a5,a5,-1
ffffffe000201c74:	f4f43823          	sd	a5,-176(s0)
ffffffe000201c78:	62c0006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
ffffffe000201c7c:	f5043783          	ld	a5,-176(s0)
ffffffe000201c80:	0007c783          	lbu	a5,0(a5)
ffffffe000201c84:	00078713          	mv	a4,a5
ffffffe000201c88:	02e00793          	li	a5,46
ffffffe000201c8c:	06f71863          	bne	a4,a5,ffffffe000201cfc <vprintfmt+0x218>
                fmt++;
ffffffe000201c90:	f5043783          	ld	a5,-176(s0)
ffffffe000201c94:	00178793          	addi	a5,a5,1
ffffffe000201c98:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe000201c9c:	f5043783          	ld	a5,-176(s0)
ffffffe000201ca0:	0007c783          	lbu	a5,0(a5)
ffffffe000201ca4:	00078713          	mv	a4,a5
ffffffe000201ca8:	02a00793          	li	a5,42
ffffffe000201cac:	00f71e63          	bne	a4,a5,ffffffe000201cc8 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
ffffffe000201cb0:	f4843783          	ld	a5,-184(s0)
ffffffe000201cb4:	00878713          	addi	a4,a5,8
ffffffe000201cb8:	f4e43423          	sd	a4,-184(s0)
ffffffe000201cbc:	0007a783          	lw	a5,0(a5)
ffffffe000201cc0:	f8f42623          	sw	a5,-116(s0)
ffffffe000201cc4:	5e00006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe000201cc8:	f5043783          	ld	a5,-176(s0)
ffffffe000201ccc:	f5040713          	addi	a4,s0,-176
ffffffe000201cd0:	00a00613          	li	a2,10
ffffffe000201cd4:	00070593          	mv	a1,a4
ffffffe000201cd8:	00078513          	mv	a0,a5
ffffffe000201cdc:	80dff0ef          	jal	ffffffe0002014e8 <strtol>
ffffffe000201ce0:	00050793          	mv	a5,a0
ffffffe000201ce4:	0007879b          	sext.w	a5,a5
ffffffe000201ce8:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000201cec:	f5043783          	ld	a5,-176(s0)
ffffffe000201cf0:	fff78793          	addi	a5,a5,-1
ffffffe000201cf4:	f4f43823          	sd	a5,-176(s0)
ffffffe000201cf8:	5ac0006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000201cfc:	f5043783          	ld	a5,-176(s0)
ffffffe000201d00:	0007c783          	lbu	a5,0(a5)
ffffffe000201d04:	00078713          	mv	a4,a5
ffffffe000201d08:	07800793          	li	a5,120
ffffffe000201d0c:	02f70663          	beq	a4,a5,ffffffe000201d38 <vprintfmt+0x254>
ffffffe000201d10:	f5043783          	ld	a5,-176(s0)
ffffffe000201d14:	0007c783          	lbu	a5,0(a5)
ffffffe000201d18:	00078713          	mv	a4,a5
ffffffe000201d1c:	05800793          	li	a5,88
ffffffe000201d20:	00f70c63          	beq	a4,a5,ffffffe000201d38 <vprintfmt+0x254>
ffffffe000201d24:	f5043783          	ld	a5,-176(s0)
ffffffe000201d28:	0007c783          	lbu	a5,0(a5)
ffffffe000201d2c:	00078713          	mv	a4,a5
ffffffe000201d30:	07000793          	li	a5,112
ffffffe000201d34:	30f71263          	bne	a4,a5,ffffffe000202038 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000201d38:	f5043783          	ld	a5,-176(s0)
ffffffe000201d3c:	0007c783          	lbu	a5,0(a5)
ffffffe000201d40:	00078713          	mv	a4,a5
ffffffe000201d44:	07000793          	li	a5,112
ffffffe000201d48:	00f70663          	beq	a4,a5,ffffffe000201d54 <vprintfmt+0x270>
ffffffe000201d4c:	f8144783          	lbu	a5,-127(s0)
ffffffe000201d50:	00078663          	beqz	a5,ffffffe000201d5c <vprintfmt+0x278>
ffffffe000201d54:	00100793          	li	a5,1
ffffffe000201d58:	0080006f          	j	ffffffe000201d60 <vprintfmt+0x27c>
ffffffe000201d5c:	00000793          	li	a5,0
ffffffe000201d60:	faf403a3          	sb	a5,-89(s0)
ffffffe000201d64:	fa744783          	lbu	a5,-89(s0)
ffffffe000201d68:	0017f793          	andi	a5,a5,1
ffffffe000201d6c:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe000201d70:	fa744783          	lbu	a5,-89(s0)
ffffffe000201d74:	0ff7f793          	zext.b	a5,a5
ffffffe000201d78:	00078c63          	beqz	a5,ffffffe000201d90 <vprintfmt+0x2ac>
ffffffe000201d7c:	f4843783          	ld	a5,-184(s0)
ffffffe000201d80:	00878713          	addi	a4,a5,8
ffffffe000201d84:	f4e43423          	sd	a4,-184(s0)
ffffffe000201d88:	0007b783          	ld	a5,0(a5)
ffffffe000201d8c:	01c0006f          	j	ffffffe000201da8 <vprintfmt+0x2c4>
ffffffe000201d90:	f4843783          	ld	a5,-184(s0)
ffffffe000201d94:	00878713          	addi	a4,a5,8
ffffffe000201d98:	f4e43423          	sd	a4,-184(s0)
ffffffe000201d9c:	0007a783          	lw	a5,0(a5)
ffffffe000201da0:	02079793          	slli	a5,a5,0x20
ffffffe000201da4:	0207d793          	srli	a5,a5,0x20
ffffffe000201da8:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000201dac:	f8c42783          	lw	a5,-116(s0)
ffffffe000201db0:	02079463          	bnez	a5,ffffffe000201dd8 <vprintfmt+0x2f4>
ffffffe000201db4:	fe043783          	ld	a5,-32(s0)
ffffffe000201db8:	02079063          	bnez	a5,ffffffe000201dd8 <vprintfmt+0x2f4>
ffffffe000201dbc:	f5043783          	ld	a5,-176(s0)
ffffffe000201dc0:	0007c783          	lbu	a5,0(a5)
ffffffe000201dc4:	00078713          	mv	a4,a5
ffffffe000201dc8:	07000793          	li	a5,112
ffffffe000201dcc:	00f70663          	beq	a4,a5,ffffffe000201dd8 <vprintfmt+0x2f4>
                    flags.in_format = false;
ffffffe000201dd0:	f8040023          	sb	zero,-128(s0)
ffffffe000201dd4:	4d00006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe000201dd8:	f5043783          	ld	a5,-176(s0)
ffffffe000201ddc:	0007c783          	lbu	a5,0(a5)
ffffffe000201de0:	00078713          	mv	a4,a5
ffffffe000201de4:	07000793          	li	a5,112
ffffffe000201de8:	00f70a63          	beq	a4,a5,ffffffe000201dfc <vprintfmt+0x318>
ffffffe000201dec:	f8244783          	lbu	a5,-126(s0)
ffffffe000201df0:	00078a63          	beqz	a5,ffffffe000201e04 <vprintfmt+0x320>
ffffffe000201df4:	fe043783          	ld	a5,-32(s0)
ffffffe000201df8:	00078663          	beqz	a5,ffffffe000201e04 <vprintfmt+0x320>
ffffffe000201dfc:	00100793          	li	a5,1
ffffffe000201e00:	0080006f          	j	ffffffe000201e08 <vprintfmt+0x324>
ffffffe000201e04:	00000793          	li	a5,0
ffffffe000201e08:	faf40323          	sb	a5,-90(s0)
ffffffe000201e0c:	fa644783          	lbu	a5,-90(s0)
ffffffe000201e10:	0017f793          	andi	a5,a5,1
ffffffe000201e14:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000201e18:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe000201e1c:	f5043783          	ld	a5,-176(s0)
ffffffe000201e20:	0007c783          	lbu	a5,0(a5)
ffffffe000201e24:	00078713          	mv	a4,a5
ffffffe000201e28:	05800793          	li	a5,88
ffffffe000201e2c:	00f71863          	bne	a4,a5,ffffffe000201e3c <vprintfmt+0x358>
ffffffe000201e30:	00001797          	auipc	a5,0x1
ffffffe000201e34:	3c878793          	addi	a5,a5,968 # ffffffe0002031f8 <upperxdigits.1>
ffffffe000201e38:	00c0006f          	j	ffffffe000201e44 <vprintfmt+0x360>
ffffffe000201e3c:	00001797          	auipc	a5,0x1
ffffffe000201e40:	3d478793          	addi	a5,a5,980 # ffffffe000203210 <lowerxdigits.0>
ffffffe000201e44:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000201e48:	fe043783          	ld	a5,-32(s0)
ffffffe000201e4c:	00f7f793          	andi	a5,a5,15
ffffffe000201e50:	f9843703          	ld	a4,-104(s0)
ffffffe000201e54:	00f70733          	add	a4,a4,a5
ffffffe000201e58:	fdc42783          	lw	a5,-36(s0)
ffffffe000201e5c:	0017869b          	addiw	a3,a5,1
ffffffe000201e60:	fcd42e23          	sw	a3,-36(s0)
ffffffe000201e64:	00074703          	lbu	a4,0(a4)
ffffffe000201e68:	ff078793          	addi	a5,a5,-16
ffffffe000201e6c:	008787b3          	add	a5,a5,s0
ffffffe000201e70:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000201e74:	fe043783          	ld	a5,-32(s0)
ffffffe000201e78:	0047d793          	srli	a5,a5,0x4
ffffffe000201e7c:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000201e80:	fe043783          	ld	a5,-32(s0)
ffffffe000201e84:	fc0792e3          	bnez	a5,ffffffe000201e48 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000201e88:	f8c42783          	lw	a5,-116(s0)
ffffffe000201e8c:	00078713          	mv	a4,a5
ffffffe000201e90:	fff00793          	li	a5,-1
ffffffe000201e94:	02f71663          	bne	a4,a5,ffffffe000201ec0 <vprintfmt+0x3dc>
ffffffe000201e98:	f8344783          	lbu	a5,-125(s0)
ffffffe000201e9c:	02078263          	beqz	a5,ffffffe000201ec0 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000201ea0:	f8842703          	lw	a4,-120(s0)
ffffffe000201ea4:	fa644783          	lbu	a5,-90(s0)
ffffffe000201ea8:	0007879b          	sext.w	a5,a5
ffffffe000201eac:	0017979b          	slliw	a5,a5,0x1
ffffffe000201eb0:	0007879b          	sext.w	a5,a5
ffffffe000201eb4:	40f707bb          	subw	a5,a4,a5
ffffffe000201eb8:	0007879b          	sext.w	a5,a5
ffffffe000201ebc:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000201ec0:	f8842703          	lw	a4,-120(s0)
ffffffe000201ec4:	fa644783          	lbu	a5,-90(s0)
ffffffe000201ec8:	0007879b          	sext.w	a5,a5
ffffffe000201ecc:	0017979b          	slliw	a5,a5,0x1
ffffffe000201ed0:	0007879b          	sext.w	a5,a5
ffffffe000201ed4:	40f707bb          	subw	a5,a4,a5
ffffffe000201ed8:	0007871b          	sext.w	a4,a5
ffffffe000201edc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201ee0:	f8f42a23          	sw	a5,-108(s0)
ffffffe000201ee4:	f8c42783          	lw	a5,-116(s0)
ffffffe000201ee8:	f8f42823          	sw	a5,-112(s0)
ffffffe000201eec:	f9442783          	lw	a5,-108(s0)
ffffffe000201ef0:	00078593          	mv	a1,a5
ffffffe000201ef4:	f9042783          	lw	a5,-112(s0)
ffffffe000201ef8:	00078613          	mv	a2,a5
ffffffe000201efc:	0006069b          	sext.w	a3,a2
ffffffe000201f00:	0005879b          	sext.w	a5,a1
ffffffe000201f04:	00f6d463          	bge	a3,a5,ffffffe000201f0c <vprintfmt+0x428>
ffffffe000201f08:	00058613          	mv	a2,a1
ffffffe000201f0c:	0006079b          	sext.w	a5,a2
ffffffe000201f10:	40f707bb          	subw	a5,a4,a5
ffffffe000201f14:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201f18:	0280006f          	j	ffffffe000201f40 <vprintfmt+0x45c>
                    putch(' ');
ffffffe000201f1c:	f5843783          	ld	a5,-168(s0)
ffffffe000201f20:	02000513          	li	a0,32
ffffffe000201f24:	000780e7          	jalr	a5
                    ++written;
ffffffe000201f28:	fec42783          	lw	a5,-20(s0)
ffffffe000201f2c:	0017879b          	addiw	a5,a5,1
ffffffe000201f30:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000201f34:	fd842783          	lw	a5,-40(s0)
ffffffe000201f38:	fff7879b          	addiw	a5,a5,-1
ffffffe000201f3c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201f40:	fd842783          	lw	a5,-40(s0)
ffffffe000201f44:	0007879b          	sext.w	a5,a5
ffffffe000201f48:	fcf04ae3          	bgtz	a5,ffffffe000201f1c <vprintfmt+0x438>
                }

                if (prefix) {
ffffffe000201f4c:	fa644783          	lbu	a5,-90(s0)
ffffffe000201f50:	0ff7f793          	zext.b	a5,a5
ffffffe000201f54:	04078463          	beqz	a5,ffffffe000201f9c <vprintfmt+0x4b8>
                    putch('0');
ffffffe000201f58:	f5843783          	ld	a5,-168(s0)
ffffffe000201f5c:	03000513          	li	a0,48
ffffffe000201f60:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000201f64:	f5043783          	ld	a5,-176(s0)
ffffffe000201f68:	0007c783          	lbu	a5,0(a5)
ffffffe000201f6c:	00078713          	mv	a4,a5
ffffffe000201f70:	05800793          	li	a5,88
ffffffe000201f74:	00f71663          	bne	a4,a5,ffffffe000201f80 <vprintfmt+0x49c>
ffffffe000201f78:	05800793          	li	a5,88
ffffffe000201f7c:	0080006f          	j	ffffffe000201f84 <vprintfmt+0x4a0>
ffffffe000201f80:	07800793          	li	a5,120
ffffffe000201f84:	f5843703          	ld	a4,-168(s0)
ffffffe000201f88:	00078513          	mv	a0,a5
ffffffe000201f8c:	000700e7          	jalr	a4
                    written += 2;
ffffffe000201f90:	fec42783          	lw	a5,-20(s0)
ffffffe000201f94:	0027879b          	addiw	a5,a5,2
ffffffe000201f98:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000201f9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201fa0:	fcf42a23          	sw	a5,-44(s0)
ffffffe000201fa4:	0280006f          	j	ffffffe000201fcc <vprintfmt+0x4e8>
                    putch('0');
ffffffe000201fa8:	f5843783          	ld	a5,-168(s0)
ffffffe000201fac:	03000513          	li	a0,48
ffffffe000201fb0:	000780e7          	jalr	a5
                    ++written;
ffffffe000201fb4:	fec42783          	lw	a5,-20(s0)
ffffffe000201fb8:	0017879b          	addiw	a5,a5,1
ffffffe000201fbc:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000201fc0:	fd442783          	lw	a5,-44(s0)
ffffffe000201fc4:	0017879b          	addiw	a5,a5,1
ffffffe000201fc8:	fcf42a23          	sw	a5,-44(s0)
ffffffe000201fcc:	f8c42703          	lw	a4,-116(s0)
ffffffe000201fd0:	fd442783          	lw	a5,-44(s0)
ffffffe000201fd4:	0007879b          	sext.w	a5,a5
ffffffe000201fd8:	fce7c8e3          	blt	a5,a4,ffffffe000201fa8 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000201fdc:	fdc42783          	lw	a5,-36(s0)
ffffffe000201fe0:	fff7879b          	addiw	a5,a5,-1
ffffffe000201fe4:	fcf42823          	sw	a5,-48(s0)
ffffffe000201fe8:	03c0006f          	j	ffffffe000202024 <vprintfmt+0x540>
                    putch(buf[i]);
ffffffe000201fec:	fd042783          	lw	a5,-48(s0)
ffffffe000201ff0:	ff078793          	addi	a5,a5,-16
ffffffe000201ff4:	008787b3          	add	a5,a5,s0
ffffffe000201ff8:	f807c783          	lbu	a5,-128(a5)
ffffffe000201ffc:	0007871b          	sext.w	a4,a5
ffffffe000202000:	f5843783          	ld	a5,-168(s0)
ffffffe000202004:	00070513          	mv	a0,a4
ffffffe000202008:	000780e7          	jalr	a5
                    ++written;
ffffffe00020200c:	fec42783          	lw	a5,-20(s0)
ffffffe000202010:	0017879b          	addiw	a5,a5,1
ffffffe000202014:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000202018:	fd042783          	lw	a5,-48(s0)
ffffffe00020201c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202020:	fcf42823          	sw	a5,-48(s0)
ffffffe000202024:	fd042783          	lw	a5,-48(s0)
ffffffe000202028:	0007879b          	sext.w	a5,a5
ffffffe00020202c:	fc07d0e3          	bgez	a5,ffffffe000201fec <vprintfmt+0x508>
                }

                flags.in_format = false;
ffffffe000202030:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202034:	2700006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000202038:	f5043783          	ld	a5,-176(s0)
ffffffe00020203c:	0007c783          	lbu	a5,0(a5)
ffffffe000202040:	00078713          	mv	a4,a5
ffffffe000202044:	06400793          	li	a5,100
ffffffe000202048:	02f70663          	beq	a4,a5,ffffffe000202074 <vprintfmt+0x590>
ffffffe00020204c:	f5043783          	ld	a5,-176(s0)
ffffffe000202050:	0007c783          	lbu	a5,0(a5)
ffffffe000202054:	00078713          	mv	a4,a5
ffffffe000202058:	06900793          	li	a5,105
ffffffe00020205c:	00f70c63          	beq	a4,a5,ffffffe000202074 <vprintfmt+0x590>
ffffffe000202060:	f5043783          	ld	a5,-176(s0)
ffffffe000202064:	0007c783          	lbu	a5,0(a5)
ffffffe000202068:	00078713          	mv	a4,a5
ffffffe00020206c:	07500793          	li	a5,117
ffffffe000202070:	08f71063          	bne	a4,a5,ffffffe0002020f0 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000202074:	f8144783          	lbu	a5,-127(s0)
ffffffe000202078:	00078c63          	beqz	a5,ffffffe000202090 <vprintfmt+0x5ac>
ffffffe00020207c:	f4843783          	ld	a5,-184(s0)
ffffffe000202080:	00878713          	addi	a4,a5,8
ffffffe000202084:	f4e43423          	sd	a4,-184(s0)
ffffffe000202088:	0007b783          	ld	a5,0(a5)
ffffffe00020208c:	0140006f          	j	ffffffe0002020a0 <vprintfmt+0x5bc>
ffffffe000202090:	f4843783          	ld	a5,-184(s0)
ffffffe000202094:	00878713          	addi	a4,a5,8
ffffffe000202098:	f4e43423          	sd	a4,-184(s0)
ffffffe00020209c:	0007a783          	lw	a5,0(a5)
ffffffe0002020a0:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe0002020a4:	fa843583          	ld	a1,-88(s0)
ffffffe0002020a8:	f5043783          	ld	a5,-176(s0)
ffffffe0002020ac:	0007c783          	lbu	a5,0(a5)
ffffffe0002020b0:	0007871b          	sext.w	a4,a5
ffffffe0002020b4:	07500793          	li	a5,117
ffffffe0002020b8:	40f707b3          	sub	a5,a4,a5
ffffffe0002020bc:	00f037b3          	snez	a5,a5
ffffffe0002020c0:	0ff7f793          	zext.b	a5,a5
ffffffe0002020c4:	f8040713          	addi	a4,s0,-128
ffffffe0002020c8:	00070693          	mv	a3,a4
ffffffe0002020cc:	00078613          	mv	a2,a5
ffffffe0002020d0:	f5843503          	ld	a0,-168(s0)
ffffffe0002020d4:	f08ff0ef          	jal	ffffffe0002017dc <print_dec_int>
ffffffe0002020d8:	00050793          	mv	a5,a0
ffffffe0002020dc:	fec42703          	lw	a4,-20(s0)
ffffffe0002020e0:	00f707bb          	addw	a5,a4,a5
ffffffe0002020e4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002020e8:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe0002020ec:	1b80006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
ffffffe0002020f0:	f5043783          	ld	a5,-176(s0)
ffffffe0002020f4:	0007c783          	lbu	a5,0(a5)
ffffffe0002020f8:	00078713          	mv	a4,a5
ffffffe0002020fc:	06e00793          	li	a5,110
ffffffe000202100:	04f71c63          	bne	a4,a5,ffffffe000202158 <vprintfmt+0x674>
                if (flags.longflag) {
ffffffe000202104:	f8144783          	lbu	a5,-127(s0)
ffffffe000202108:	02078463          	beqz	a5,ffffffe000202130 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
ffffffe00020210c:	f4843783          	ld	a5,-184(s0)
ffffffe000202110:	00878713          	addi	a4,a5,8
ffffffe000202114:	f4e43423          	sd	a4,-184(s0)
ffffffe000202118:	0007b783          	ld	a5,0(a5)
ffffffe00020211c:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe000202120:	fec42703          	lw	a4,-20(s0)
ffffffe000202124:	fb043783          	ld	a5,-80(s0)
ffffffe000202128:	00e7b023          	sd	a4,0(a5)
ffffffe00020212c:	0240006f          	j	ffffffe000202150 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000202130:	f4843783          	ld	a5,-184(s0)
ffffffe000202134:	00878713          	addi	a4,a5,8
ffffffe000202138:	f4e43423          	sd	a4,-184(s0)
ffffffe00020213c:	0007b783          	ld	a5,0(a5)
ffffffe000202140:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe000202144:	fb843783          	ld	a5,-72(s0)
ffffffe000202148:	fec42703          	lw	a4,-20(s0)
ffffffe00020214c:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe000202150:	f8040023          	sb	zero,-128(s0)
ffffffe000202154:	1500006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
ffffffe000202158:	f5043783          	ld	a5,-176(s0)
ffffffe00020215c:	0007c783          	lbu	a5,0(a5)
ffffffe000202160:	00078713          	mv	a4,a5
ffffffe000202164:	07300793          	li	a5,115
ffffffe000202168:	02f71e63          	bne	a4,a5,ffffffe0002021a4 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
ffffffe00020216c:	f4843783          	ld	a5,-184(s0)
ffffffe000202170:	00878713          	addi	a4,a5,8
ffffffe000202174:	f4e43423          	sd	a4,-184(s0)
ffffffe000202178:	0007b783          	ld	a5,0(a5)
ffffffe00020217c:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000202180:	fc043583          	ld	a1,-64(s0)
ffffffe000202184:	f5843503          	ld	a0,-168(s0)
ffffffe000202188:	dccff0ef          	jal	ffffffe000201754 <puts_wo_nl>
ffffffe00020218c:	00050793          	mv	a5,a0
ffffffe000202190:	fec42703          	lw	a4,-20(s0)
ffffffe000202194:	00f707bb          	addw	a5,a4,a5
ffffffe000202198:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020219c:	f8040023          	sb	zero,-128(s0)
ffffffe0002021a0:	1040006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
ffffffe0002021a4:	f5043783          	ld	a5,-176(s0)
ffffffe0002021a8:	0007c783          	lbu	a5,0(a5)
ffffffe0002021ac:	00078713          	mv	a4,a5
ffffffe0002021b0:	06300793          	li	a5,99
ffffffe0002021b4:	02f71e63          	bne	a4,a5,ffffffe0002021f0 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
ffffffe0002021b8:	f4843783          	ld	a5,-184(s0)
ffffffe0002021bc:	00878713          	addi	a4,a5,8
ffffffe0002021c0:	f4e43423          	sd	a4,-184(s0)
ffffffe0002021c4:	0007a783          	lw	a5,0(a5)
ffffffe0002021c8:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe0002021cc:	fcc42703          	lw	a4,-52(s0)
ffffffe0002021d0:	f5843783          	ld	a5,-168(s0)
ffffffe0002021d4:	00070513          	mv	a0,a4
ffffffe0002021d8:	000780e7          	jalr	a5
                ++written;
ffffffe0002021dc:	fec42783          	lw	a5,-20(s0)
ffffffe0002021e0:	0017879b          	addiw	a5,a5,1
ffffffe0002021e4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002021e8:	f8040023          	sb	zero,-128(s0)
ffffffe0002021ec:	0b80006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
ffffffe0002021f0:	f5043783          	ld	a5,-176(s0)
ffffffe0002021f4:	0007c783          	lbu	a5,0(a5)
ffffffe0002021f8:	00078713          	mv	a4,a5
ffffffe0002021fc:	02500793          	li	a5,37
ffffffe000202200:	02f71263          	bne	a4,a5,ffffffe000202224 <vprintfmt+0x740>
                putch('%');
ffffffe000202204:	f5843783          	ld	a5,-168(s0)
ffffffe000202208:	02500513          	li	a0,37
ffffffe00020220c:	000780e7          	jalr	a5
                ++written;
ffffffe000202210:	fec42783          	lw	a5,-20(s0)
ffffffe000202214:	0017879b          	addiw	a5,a5,1
ffffffe000202218:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020221c:	f8040023          	sb	zero,-128(s0)
ffffffe000202220:	0840006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
ffffffe000202224:	f5043783          	ld	a5,-176(s0)
ffffffe000202228:	0007c783          	lbu	a5,0(a5)
ffffffe00020222c:	0007871b          	sext.w	a4,a5
ffffffe000202230:	f5843783          	ld	a5,-168(s0)
ffffffe000202234:	00070513          	mv	a0,a4
ffffffe000202238:	000780e7          	jalr	a5
                ++written;
ffffffe00020223c:	fec42783          	lw	a5,-20(s0)
ffffffe000202240:	0017879b          	addiw	a5,a5,1
ffffffe000202244:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202248:	f8040023          	sb	zero,-128(s0)
ffffffe00020224c:	0580006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
ffffffe000202250:	f5043783          	ld	a5,-176(s0)
ffffffe000202254:	0007c783          	lbu	a5,0(a5)
ffffffe000202258:	00078713          	mv	a4,a5
ffffffe00020225c:	02500793          	li	a5,37
ffffffe000202260:	02f71063          	bne	a4,a5,ffffffe000202280 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000202264:	f8043023          	sd	zero,-128(s0)
ffffffe000202268:	f8043423          	sd	zero,-120(s0)
ffffffe00020226c:	00100793          	li	a5,1
ffffffe000202270:	f8f40023          	sb	a5,-128(s0)
ffffffe000202274:	fff00793          	li	a5,-1
ffffffe000202278:	f8f42623          	sw	a5,-116(s0)
ffffffe00020227c:	0280006f          	j	ffffffe0002022a4 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
ffffffe000202280:	f5043783          	ld	a5,-176(s0)
ffffffe000202284:	0007c783          	lbu	a5,0(a5)
ffffffe000202288:	0007871b          	sext.w	a4,a5
ffffffe00020228c:	f5843783          	ld	a5,-168(s0)
ffffffe000202290:	00070513          	mv	a0,a4
ffffffe000202294:	000780e7          	jalr	a5
            ++written;
ffffffe000202298:	fec42783          	lw	a5,-20(s0)
ffffffe00020229c:	0017879b          	addiw	a5,a5,1
ffffffe0002022a0:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002022a4:	f5043783          	ld	a5,-176(s0)
ffffffe0002022a8:	00178793          	addi	a5,a5,1
ffffffe0002022ac:	f4f43823          	sd	a5,-176(s0)
ffffffe0002022b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002022b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002022b8:	84079ce3          	bnez	a5,ffffffe000201b10 <vprintfmt+0x2c>
        }
    }

    return written;
ffffffe0002022bc:	fec42783          	lw	a5,-20(s0)
}
ffffffe0002022c0:	00078513          	mv	a0,a5
ffffffe0002022c4:	0b813083          	ld	ra,184(sp)
ffffffe0002022c8:	0b013403          	ld	s0,176(sp)
ffffffe0002022cc:	0c010113          	addi	sp,sp,192
ffffffe0002022d0:	00008067          	ret

ffffffe0002022d4 <printk>:

int printk(const char* s, ...) {
ffffffe0002022d4:	f9010113          	addi	sp,sp,-112
ffffffe0002022d8:	02113423          	sd	ra,40(sp)
ffffffe0002022dc:	02813023          	sd	s0,32(sp)
ffffffe0002022e0:	03010413          	addi	s0,sp,48
ffffffe0002022e4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002022e8:	00b43423          	sd	a1,8(s0)
ffffffe0002022ec:	00c43823          	sd	a2,16(s0)
ffffffe0002022f0:	00d43c23          	sd	a3,24(s0)
ffffffe0002022f4:	02e43023          	sd	a4,32(s0)
ffffffe0002022f8:	02f43423          	sd	a5,40(s0)
ffffffe0002022fc:	03043823          	sd	a6,48(s0)
ffffffe000202300:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000202304:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000202308:	04040793          	addi	a5,s0,64
ffffffe00020230c:	fcf43823          	sd	a5,-48(s0)
ffffffe000202310:	fd043783          	ld	a5,-48(s0)
ffffffe000202314:	fc878793          	addi	a5,a5,-56
ffffffe000202318:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe00020231c:	fe043783          	ld	a5,-32(s0)
ffffffe000202320:	00078613          	mv	a2,a5
ffffffe000202324:	fd843583          	ld	a1,-40(s0)
ffffffe000202328:	fffff517          	auipc	a0,0xfffff
ffffffe00020232c:	11850513          	addi	a0,a0,280 # ffffffe000201440 <putc>
ffffffe000202330:	fb4ff0ef          	jal	ffffffe000201ae4 <vprintfmt>
ffffffe000202334:	00050793          	mv	a5,a0
ffffffe000202338:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe00020233c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202340:	00078513          	mv	a0,a5
ffffffe000202344:	02813083          	ld	ra,40(sp)
ffffffe000202348:	02013403          	ld	s0,32(sp)
ffffffe00020234c:	07010113          	addi	sp,sp,112
ffffffe000202350:	00008067          	ret

ffffffe000202354 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000202354:	fe010113          	addi	sp,sp,-32
ffffffe000202358:	00813c23          	sd	s0,24(sp)
ffffffe00020235c:	02010413          	addi	s0,sp,32
ffffffe000202360:	00050793          	mv	a5,a0
ffffffe000202364:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000202368:	fec42783          	lw	a5,-20(s0)
ffffffe00020236c:	fff7879b          	addiw	a5,a5,-1
ffffffe000202370:	0007879b          	sext.w	a5,a5
ffffffe000202374:	02079713          	slli	a4,a5,0x20
ffffffe000202378:	02075713          	srli	a4,a4,0x20
ffffffe00020237c:	00004797          	auipc	a5,0x4
ffffffe000202380:	c9c78793          	addi	a5,a5,-868 # ffffffe000206018 <seed>
ffffffe000202384:	00e7b023          	sd	a4,0(a5)
}
ffffffe000202388:	00000013          	nop
ffffffe00020238c:	01813403          	ld	s0,24(sp)
ffffffe000202390:	02010113          	addi	sp,sp,32
ffffffe000202394:	00008067          	ret

ffffffe000202398 <rand>:

int rand(void) {
ffffffe000202398:	ff010113          	addi	sp,sp,-16
ffffffe00020239c:	00813423          	sd	s0,8(sp)
ffffffe0002023a0:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe0002023a4:	00004797          	auipc	a5,0x4
ffffffe0002023a8:	c7478793          	addi	a5,a5,-908 # ffffffe000206018 <seed>
ffffffe0002023ac:	0007b703          	ld	a4,0(a5)
ffffffe0002023b0:	00001797          	auipc	a5,0x1
ffffffe0002023b4:	e7878793          	addi	a5,a5,-392 # ffffffe000203228 <lowerxdigits.0+0x18>
ffffffe0002023b8:	0007b783          	ld	a5,0(a5)
ffffffe0002023bc:	02f707b3          	mul	a5,a4,a5
ffffffe0002023c0:	00178713          	addi	a4,a5,1
ffffffe0002023c4:	00004797          	auipc	a5,0x4
ffffffe0002023c8:	c5478793          	addi	a5,a5,-940 # ffffffe000206018 <seed>
ffffffe0002023cc:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
ffffffe0002023d0:	00004797          	auipc	a5,0x4
ffffffe0002023d4:	c4878793          	addi	a5,a5,-952 # ffffffe000206018 <seed>
ffffffe0002023d8:	0007b783          	ld	a5,0(a5)
ffffffe0002023dc:	0217d793          	srli	a5,a5,0x21
ffffffe0002023e0:	0007879b          	sext.w	a5,a5
}
ffffffe0002023e4:	00078513          	mv	a0,a5
ffffffe0002023e8:	00813403          	ld	s0,8(sp)
ffffffe0002023ec:	01010113          	addi	sp,sp,16
ffffffe0002023f0:	00008067          	ret

ffffffe0002023f4 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe0002023f4:	fc010113          	addi	sp,sp,-64
ffffffe0002023f8:	02813c23          	sd	s0,56(sp)
ffffffe0002023fc:	04010413          	addi	s0,sp,64
ffffffe000202400:	fca43c23          	sd	a0,-40(s0)
ffffffe000202404:	00058793          	mv	a5,a1
ffffffe000202408:	fcc43423          	sd	a2,-56(s0)
ffffffe00020240c:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000202410:	fd843783          	ld	a5,-40(s0)
ffffffe000202414:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202418:	fe043423          	sd	zero,-24(s0)
ffffffe00020241c:	0280006f          	j	ffffffe000202444 <memset+0x50>
        s[i] = c;
ffffffe000202420:	fe043703          	ld	a4,-32(s0)
ffffffe000202424:	fe843783          	ld	a5,-24(s0)
ffffffe000202428:	00f707b3          	add	a5,a4,a5
ffffffe00020242c:	fd442703          	lw	a4,-44(s0)
ffffffe000202430:	0ff77713          	zext.b	a4,a4
ffffffe000202434:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202438:	fe843783          	ld	a5,-24(s0)
ffffffe00020243c:	00178793          	addi	a5,a5,1
ffffffe000202440:	fef43423          	sd	a5,-24(s0)
ffffffe000202444:	fe843703          	ld	a4,-24(s0)
ffffffe000202448:	fc843783          	ld	a5,-56(s0)
ffffffe00020244c:	fcf76ae3          	bltu	a4,a5,ffffffe000202420 <memset+0x2c>
    }
    return dest;
ffffffe000202450:	fd843783          	ld	a5,-40(s0)
}
ffffffe000202454:	00078513          	mv	a0,a5
ffffffe000202458:	03813403          	ld	s0,56(sp)
ffffffe00020245c:	04010113          	addi	sp,sp,64
ffffffe000202460:	00008067          	ret
