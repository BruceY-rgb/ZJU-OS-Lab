
../../vmlinux:     file format elf64-littleriscv


Disassembly of section .text:

0000000080200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
    80200000:	00004117          	auipc	sp,0x4
    80200004:	02013103          	ld	sp,32(sp) # 80204020 <_GLOBAL_OFFSET_TABLE_+0x18>

    call mm_init
    80200008:	4d0000ef          	jal	802004d8 <mm_init>

    call task_init
    8020000c:	510000ef          	jal	8020051c <task_init>
    
    andi sp, sp, -16 # 栈顶对齐
    80200010:	ff017113          	andi	sp,sp,-16

    # 设置stvec = _traps
    la t0, _traps
    80200014:	00004297          	auipc	t0,0x4
    80200018:	01c2b283          	ld	t0,28(t0) # 80204030 <_GLOBAL_OFFSET_TABLE_+0x28>
    csrw stvec, t0
    8020001c:	10529073          	csrw	stvec,t0

    # 开启时钟中断
    # SITE是sie的第五位
    li t0, 1<<5 # 0000 0001 -> 0001 0000
    80200020:	02000293          	li	t0,32
    csrs sie, t0
    80200024:	1042a073          	csrs	sie,t0

    # 设置第一次时钟中断
    rdtime t1 # t1 = 当前时间
    80200028:	c0102373          	rdtime	t1
    # 设置一个时间间隔
    li t0, 10000000
    8020002c:	009892b7          	lui	t0,0x989
    80200030:	6802829b          	addiw	t0,t0,1664 # 989680 <_skernel-0x7f876980>
    add t1, t1, t0
    80200034:	00530333          	add	t1,t1,t0

    # 调用sbi_set_timer,开启时钟设置
    mv a0, t1
    80200038:	00030513          	mv	a0,t1
    call sbi_set_timer
    8020003c:	3dd000ef          	jal	80200c18 <sbi_set_timer>

    # 开启S态下的中断响应
    li t0, 1<<1
    80200040:	00200293          	li	t0,2
    csrs sstatus, t0 # 按位或，只修改sstatus[SIE]
    80200044:	1002a073          	csrs	sstatus,t0


    j start_kernel # 无条件跳转到内核启动函数start_kernel
    80200048:	7490006f          	j	80200f90 <start_kernel>

000000008020004c <_traps>:
    .extern dummy
    .globl __switch_to
_traps:

    # 为保存寄存器预留栈空间
    addi sp, sp, -256
    8020004c:	f0010113          	addi	sp,sp,-256
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
    80200050:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
    80200054:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
    80200058:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
    8020005c:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
    80200060:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
    80200064:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
    80200068:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
    8020006c:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
    80200070:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
    80200074:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
    80200078:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
    8020007c:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
    80200080:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
    80200084:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
    80200088:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
    8020008c:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
    80200090:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
    80200094:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
    80200098:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
    8020009c:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
    802000a0:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
    802000a4:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
    802000a8:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
    802000ac:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
    802000b0:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
    802000b4:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
    802000b8:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
    802000bc:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
    802000c0:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
    802000c4:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
    802000c8:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
    802000cc:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
    802000d0:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0
    802000d4:	00028513          	mv	a0,t0
    mv a1, t1
    802000d8:	00030593          	mv	a1,t1
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
    802000dc:	615000ef          	jal	80200ef0 <trap_handler>

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
    802000e0:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
    802000e4:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
    802000e8:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
    802000ec:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
    802000f0:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
    802000f4:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
    802000f8:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
    802000fc:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
    80200100:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
    80200104:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
    80200108:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
    8020010c:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
    80200110:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
    80200114:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
    80200118:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
    8020011c:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
    80200120:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
    80200124:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
    80200128:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
    8020012c:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
    80200130:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
    80200134:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
    80200138:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
    8020013c:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
    80200140:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
    80200144:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
    80200148:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
    8020014c:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
    80200150:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
    80200154:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
    80200158:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
    8020015c:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
    80200160:	10010113          	addi	sp,sp,256
    
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    

    sret
    80200164:	10200073          	sret

0000000080200168 <__dummy>:

    .global __dummy
__dummy:
    la t1, dummy
    80200168:	00004317          	auipc	t1,0x4
    8020016c:	ec033303          	ld	t1,-320(t1) # 80204028 <_GLOBAL_OFFSET_TABLE_+0x20>
    csrw sepc , t1
    80200170:	14131073          	csrw	sepc,t1

    sret # CPU跳转到sepc指向的地址(即dummy函数)
    80200174:	10200073          	sret

0000000080200178 <__switch_to>:

#    ret # 跳转到ra指向的地址

__switch_to:
    # save state to prev process
    sd ra, 32(a0)
    80200178:	02153023          	sd	ra,32(a0)
    sd sp, 40(a0)
    8020017c:	02253423          	sd	sp,40(a0)
    sd s0, 48(a0)
    80200180:	02853823          	sd	s0,48(a0)
    sd s1, 56(a0)
    80200184:	02953c23          	sd	s1,56(a0)
    sd s2, 64(a0)
    80200188:	05253023          	sd	s2,64(a0)
    sd s3, 72(a0)
    8020018c:	05353423          	sd	s3,72(a0)
    sd s4, 80(a0)
    80200190:	05453823          	sd	s4,80(a0)
    sd s5, 88(a0)
    80200194:	05553c23          	sd	s5,88(a0)
    sd s6, 96(a0)
    80200198:	07653023          	sd	s6,96(a0)
    sd s7, 104(a0)
    8020019c:	07753423          	sd	s7,104(a0)
    sd s8, 112(a0)
    802001a0:	07853823          	sd	s8,112(a0)
    sd s9, 120(a0)
    802001a4:	07953c23          	sd	s9,120(a0)
    sd s10, 128(a0)
    802001a8:	09a53023          	sd	s10,128(a0)
    sd s11, 136(a0)
    802001ac:	09b53423          	sd	s11,136(a0)

    # restore state from next process
    ld ra, 32(a1)
    802001b0:	0205b083          	ld	ra,32(a1)
    ld sp, 40(a1)
    802001b4:	0285b103          	ld	sp,40(a1)
    ld s0, 48(a1)
    802001b8:	0305b403          	ld	s0,48(a1)
    ld s1, 56(a1)
    802001bc:	0385b483          	ld	s1,56(a1)
    ld s2, 64(a1)
    802001c0:	0405b903          	ld	s2,64(a1)
    ld s3, 72(a1)
    802001c4:	0485b983          	ld	s3,72(a1)
    ld s4, 80(a1)
    802001c8:	0505ba03          	ld	s4,80(a1)
    ld s5, 88(a1)
    802001cc:	0585ba83          	ld	s5,88(a1)
    ld s6, 96(a1)
    802001d0:	0605bb03          	ld	s6,96(a1)
    ld s7, 104(a1)
    802001d4:	0685bb83          	ld	s7,104(a1)
    ld s8, 112(a1)
    802001d8:	0705bc03          	ld	s8,112(a1)
    ld s9, 120(a1)
    802001dc:	0785bc83          	ld	s9,120(a1)
    ld s10, 128(a1)
    802001e0:	0805bd03          	ld	s10,128(a1)
    ld s11, 136(a1)
    802001e4:	0885bd83          	ld	s11,136(a1)

    802001e8:	00008067          	ret

00000000802001ec <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 1000000;

uint64_t get_cycles() {
    802001ec:	fe010113          	addi	sp,sp,-32
    802001f0:	00813c23          	sd	s0,24(sp)
    802001f4:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
    802001f8:	c01027f3          	rdtime	a5
    802001fc:	fef43423          	sd	a5,-24(s0)
    return t;
    80200200:	fe843783          	ld	a5,-24(s0)
}
    80200204:	00078513          	mv	a0,a5
    80200208:	01813403          	ld	s0,24(sp)
    8020020c:	02010113          	addi	sp,sp,32
    80200210:	00008067          	ret

0000000080200214 <clock_set_next_event>:

void clock_set_next_event() {
    80200214:	fe010113          	addi	sp,sp,-32
    80200218:	00113c23          	sd	ra,24(sp)
    8020021c:	00813823          	sd	s0,16(sp)
    80200220:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
    80200224:	fc9ff0ef          	jal	802001ec <get_cycles>
    80200228:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
    8020022c:	00004797          	auipc	a5,0x4
    80200230:	dd478793          	addi	a5,a5,-556 # 80204000 <TIMECLOCK>
    80200234:	0007b783          	ld	a5,0(a5)
    80200238:	fe843703          	ld	a4,-24(s0)
    8020023c:	00f707b3          	add	a5,a4,a5
    80200240:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
    80200244:	fe043503          	ld	a0,-32(s0)
    80200248:	1d1000ef          	jal	80200c18 <sbi_set_timer>
    8020024c:	00000013          	nop
    80200250:	01813083          	ld	ra,24(sp)
    80200254:	01013403          	ld	s0,16(sp)
    80200258:	02010113          	addi	sp,sp,32
    8020025c:	00008067          	ret

0000000080200260 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
    80200260:	fe010113          	addi	sp,sp,-32
    80200264:	00113c23          	sd	ra,24(sp)
    80200268:	00813823          	sd	s0,16(sp)
    8020026c:	02010413          	addi	s0,sp,32
    80200270:	fea43423          	sd	a0,-24(s0)
    80200274:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
    80200278:	fe043603          	ld	a2,-32(s0)
    8020027c:	fe843583          	ld	a1,-24(s0)
    80200280:	00003517          	auipc	a0,0x3
    80200284:	d8050513          	addi	a0,a0,-640 # 80203000 <_srodata>
    80200288:	409010ef          	jal	80201e90 <printk>
}
    8020028c:	00000013          	nop
    80200290:	01813083          	ld	ra,24(sp)
    80200294:	01013403          	ld	s0,16(sp)
    80200298:	02010113          	addi	sp,sp,32
    8020029c:	00008067          	ret

00000000802002a0 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
    802002a0:	fd010113          	addi	sp,sp,-48
    802002a4:	02113423          	sd	ra,40(sp)
    802002a8:	02813023          	sd	s0,32(sp)
    802002ac:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
    802002b0:	105027f3          	csrr	a5,stvec
    802002b4:	00078093          	mv	ra,a5
    802002b8:	00008793          	mv	a5,ra
    802002bc:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
    802002c0:	104027f3          	csrr	a5,sie
    802002c4:	00078093          	mv	ra,a5
    802002c8:	00008793          	mv	a5,ra
    802002cc:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
    802002d0:	100027f3          	csrr	a5,sstatus
    802002d4:	00078093          	mv	ra,a5
    802002d8:	00008793          	mv	a5,ra
    802002dc:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
    802002e0:	fe843583          	ld	a1,-24(s0)
    802002e4:	00003517          	auipc	a0,0x3
    802002e8:	d2c50513          	addi	a0,a0,-724 # 80203010 <_srodata+0x10>
    802002ec:	f75ff0ef          	jal	80200260 <print_hex64>
    print_hex64("sie", siev);
    802002f0:	fe043583          	ld	a1,-32(s0)
    802002f4:	00003517          	auipc	a0,0x3
    802002f8:	d2450513          	addi	a0,a0,-732 # 80203018 <_srodata+0x18>
    802002fc:	f65ff0ef          	jal	80200260 <print_hex64>
    print_hex64("sstatus", sst);
    80200300:	fd843583          	ld	a1,-40(s0)
    80200304:	00003517          	auipc	a0,0x3
    80200308:	d1c50513          	addi	a0,a0,-740 # 80203020 <_srodata+0x20>
    8020030c:	f55ff0ef          	jal	80200260 <print_hex64>
}
    80200310:	00000013          	nop
    80200314:	02813083          	ld	ra,40(sp)
    80200318:	02013403          	ld	s0,32(sp)
    8020031c:	03010113          	addi	sp,sp,48
    80200320:	00008067          	ret

0000000080200324 <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
    80200324:	fd010113          	addi	sp,sp,-48
    80200328:	02113423          	sd	ra,40(sp)
    8020032c:	02813023          	sd	s0,32(sp)
    80200330:	03010413          	addi	s0,sp,48
    80200334:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
    80200338:	fd843783          	ld	a5,-40(s0)
    8020033c:	fef43423          	sd	a5,-24(s0)
    80200340:	fe843783          	ld	a5,-24(s0)
    80200344:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
    80200348:	140027f3          	csrr	a5,sscratch
    8020034c:	00078093          	mv	ra,a5
    80200350:	00008793          	mv	a5,ra
    80200354:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
    80200358:	fe043603          	ld	a2,-32(s0)
    8020035c:	fd843583          	ld	a1,-40(s0)
    80200360:	00003517          	auipc	a0,0x3
    80200364:	cc850513          	addi	a0,a0,-824 # 80203028 <_srodata+0x28>
    80200368:	329010ef          	jal	80201e90 <printk>
}
    8020036c:	00000013          	nop
    80200370:	02813083          	ld	ra,40(sp)
    80200374:	02013403          	ld	s0,32(sp)
    80200378:	03010113          	addi	sp,sp,48
    8020037c:	00008067          	ret

0000000080200380 <kalloc>:

struct {
    struct run *freelist;
} kmem;

void *kalloc() {
    80200380:	fe010113          	addi	sp,sp,-32
    80200384:	00113c23          	sd	ra,24(sp)
    80200388:	00813823          	sd	s0,16(sp)
    8020038c:	02010413          	addi	s0,sp,32
    struct run *r;

    r = kmem.freelist;
    80200390:	00006797          	auipc	a5,0x6
    80200394:	c7078793          	addi	a5,a5,-912 # 80206000 <kmem>
    80200398:	0007b783          	ld	a5,0(a5)
    8020039c:	fef43423          	sd	a5,-24(s0)
    kmem.freelist = r->next;
    802003a0:	fe843783          	ld	a5,-24(s0)
    802003a4:	0007b703          	ld	a4,0(a5)
    802003a8:	00006797          	auipc	a5,0x6
    802003ac:	c5878793          	addi	a5,a5,-936 # 80206000 <kmem>
    802003b0:	00e7b023          	sd	a4,0(a5)
    
    memset((void *)r, 0x0, PGSIZE);
    802003b4:	00001637          	lui	a2,0x1
    802003b8:	00000593          	li	a1,0
    802003bc:	fe843503          	ld	a0,-24(s0)
    802003c0:	3f1010ef          	jal	80201fb0 <memset>
    return (void *)r;
    802003c4:	fe843783          	ld	a5,-24(s0)
}
    802003c8:	00078513          	mv	a0,a5
    802003cc:	01813083          	ld	ra,24(sp)
    802003d0:	01013403          	ld	s0,16(sp)
    802003d4:	02010113          	addi	sp,sp,32
    802003d8:	00008067          	ret

00000000802003dc <kfree>:

void kfree(void *addr) {
    802003dc:	fd010113          	addi	sp,sp,-48
    802003e0:	02113423          	sd	ra,40(sp)
    802003e4:	02813023          	sd	s0,32(sp)
    802003e8:	03010413          	addi	s0,sp,48
    802003ec:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // PGSIZE align 
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
    802003f0:	fd843783          	ld	a5,-40(s0)
    802003f4:	00078693          	mv	a3,a5
    802003f8:	fd840793          	addi	a5,s0,-40
    802003fc:	fffff737          	lui	a4,0xfffff
    80200400:	00e6f733          	and	a4,a3,a4
    80200404:	00e7b023          	sd	a4,0(a5)

    memset(addr, 0x0, (uint64_t)PGSIZE);
    80200408:	fd843783          	ld	a5,-40(s0)
    8020040c:	00001637          	lui	a2,0x1
    80200410:	00000593          	li	a1,0
    80200414:	00078513          	mv	a0,a5
    80200418:	399010ef          	jal	80201fb0 <memset>

    r = (struct run *)addr;
    8020041c:	fd843783          	ld	a5,-40(s0)
    80200420:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
    80200424:	00006797          	auipc	a5,0x6
    80200428:	bdc78793          	addi	a5,a5,-1060 # 80206000 <kmem>
    8020042c:	0007b703          	ld	a4,0(a5)
    80200430:	fe843783          	ld	a5,-24(s0)
    80200434:	00e7b023          	sd	a4,0(a5)
    kmem.freelist = r;
    80200438:	00006797          	auipc	a5,0x6
    8020043c:	bc878793          	addi	a5,a5,-1080 # 80206000 <kmem>
    80200440:	fe843703          	ld	a4,-24(s0)
    80200444:	00e7b023          	sd	a4,0(a5)

    return;
    80200448:	00000013          	nop
}
    8020044c:	02813083          	ld	ra,40(sp)
    80200450:	02013403          	ld	s0,32(sp)
    80200454:	03010113          	addi	sp,sp,48
    80200458:	00008067          	ret

000000008020045c <kfreerange>:

void kfreerange(char *start, char *end) {
    8020045c:	fd010113          	addi	sp,sp,-48
    80200460:	02113423          	sd	ra,40(sp)
    80200464:	02813023          	sd	s0,32(sp)
    80200468:	03010413          	addi	s0,sp,48
    8020046c:	fca43c23          	sd	a0,-40(s0)
    80200470:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
    80200474:	fd843703          	ld	a4,-40(s0)
    80200478:	000017b7          	lui	a5,0x1
    8020047c:	fff78793          	addi	a5,a5,-1 # fff <_skernel-0x801ff001>
    80200480:	00f70733          	add	a4,a4,a5
    80200484:	fffff7b7          	lui	a5,0xfffff
    80200488:	00f777b3          	and	a5,a4,a5
    8020048c:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    80200490:	01c0006f          	j	802004ac <kfreerange+0x50>
        kfree((void *)addr);
    80200494:	fe843503          	ld	a0,-24(s0)
    80200498:	f45ff0ef          	jal	802003dc <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
    8020049c:	fe843703          	ld	a4,-24(s0)
    802004a0:	000017b7          	lui	a5,0x1
    802004a4:	00f707b3          	add	a5,a4,a5
    802004a8:	fef43423          	sd	a5,-24(s0)
    802004ac:	fe843703          	ld	a4,-24(s0)
    802004b0:	000017b7          	lui	a5,0x1
    802004b4:	00f70733          	add	a4,a4,a5
    802004b8:	fd043783          	ld	a5,-48(s0)
    802004bc:	fce7fce3          	bgeu	a5,a4,80200494 <kfreerange+0x38>
    }
}
    802004c0:	00000013          	nop
    802004c4:	00000013          	nop
    802004c8:	02813083          	ld	ra,40(sp)
    802004cc:	02013403          	ld	s0,32(sp)
    802004d0:	03010113          	addi	sp,sp,48
    802004d4:	00008067          	ret

00000000802004d8 <mm_init>:

void mm_init(void) {
    802004d8:	ff010113          	addi	sp,sp,-16
    802004dc:	00113423          	sd	ra,8(sp)
    802004e0:	00813023          	sd	s0,0(sp)
    802004e4:	01010413          	addi	s0,sp,16
    kfreerange(_ekernel, (char *)PHY_END);
    802004e8:	01100793          	li	a5,17
    802004ec:	01b79593          	slli	a1,a5,0x1b
    802004f0:	00004517          	auipc	a0,0x4
    802004f4:	b2053503          	ld	a0,-1248(a0) # 80204010 <_GLOBAL_OFFSET_TABLE_+0x8>
    802004f8:	f65ff0ef          	jal	8020045c <kfreerange>
    printk("...mm_init done!\n");
    802004fc:	00003517          	auipc	a0,0x3
    80200500:	b5450513          	addi	a0,a0,-1196 # 80203050 <_srodata+0x50>
    80200504:	18d010ef          	jal	80201e90 <printk>
}
    80200508:	00000013          	nop
    8020050c:	00813083          	ld	ra,8(sp)
    80200510:	00013403          	ld	s0,0(sp)
    80200514:	01010113          	addi	sp,sp,16
    80200518:	00008067          	ret

000000008020051c <task_init>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init() {
    8020051c:	fe010113          	addi	sp,sp,-32
    80200520:	00113c23          	sd	ra,24(sp)
    80200524:	00813823          	sd	s0,16(sp)
    80200528:	02010413          	addi	s0,sp,32
    srand(2024);
    8020052c:	7e800513          	li	a0,2024
    80200530:	1e1010ef          	jal	80201f10 <srand>
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    // 4. 设置 idle 的 pid 为 0
    // 5. 将 current 和 task[0] 指向 idle

    /* YOUR CODE HERE */
    idle = (struct task_struct*)kalloc();
    80200534:	e4dff0ef          	jal	80200380 <kalloc>
    80200538:	00050713          	mv	a4,a0
    8020053c:	00006797          	auipc	a5,0x6
    80200540:	acc78793          	addi	a5,a5,-1332 # 80206008 <idle>
    80200544:	00e7b023          	sd	a4,0(a5)
    idle->state = TASK_RUNNING;
    80200548:	00006797          	auipc	a5,0x6
    8020054c:	ac078793          	addi	a5,a5,-1344 # 80206008 <idle>
    80200550:	0007b783          	ld	a5,0(a5)
    80200554:	0007b023          	sd	zero,0(a5)
    idle->counter = 0;
    80200558:	00006797          	auipc	a5,0x6
    8020055c:	ab078793          	addi	a5,a5,-1360 # 80206008 <idle>
    80200560:	0007b783          	ld	a5,0(a5)
    80200564:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
    80200568:	00006797          	auipc	a5,0x6
    8020056c:	aa078793          	addi	a5,a5,-1376 # 80206008 <idle>
    80200570:	0007b783          	ld	a5,0(a5)
    80200574:	0007b823          	sd	zero,16(a5)
    idle->pid = 0;
    80200578:	00006797          	auipc	a5,0x6
    8020057c:	a9078793          	addi	a5,a5,-1392 # 80206008 <idle>
    80200580:	0007b783          	ld	a5,0(a5)
    80200584:	0007bc23          	sd	zero,24(a5)
    current = idle;
    80200588:	00006797          	auipc	a5,0x6
    8020058c:	a8078793          	addi	a5,a5,-1408 # 80206008 <idle>
    80200590:	0007b703          	ld	a4,0(a5)
    80200594:	00006797          	auipc	a5,0x6
    80200598:	a7c78793          	addi	a5,a5,-1412 # 80206010 <current>
    8020059c:	00e7b023          	sd	a4,0(a5)
    task[0] = idle;
    802005a0:	00006797          	auipc	a5,0x6
    802005a4:	a6878793          	addi	a5,a5,-1432 # 80206008 <idle>
    802005a8:	0007b703          	ld	a4,0(a5)
    802005ac:	00006797          	auipc	a5,0x6
    802005b0:	a6c78793          	addi	a5,a5,-1428 # 80206018 <task>
    802005b4:	00e7b023          	sd	a4,0(a5)
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址

    /* YOUR CODE HERE */
    for(int i = 1; i < NR_TASKS; i++){
    802005b8:	00100793          	li	a5,1
    802005bc:	fef42623          	sw	a5,-20(s0)
    802005c0:	12c0006f          	j	802006ec <task_init+0x1d0>
        task[i] = (struct task_struct*)kalloc();
    802005c4:	dbdff0ef          	jal	80200380 <kalloc>
    802005c8:	00050693          	mv	a3,a0
    802005cc:	00006717          	auipc	a4,0x6
    802005d0:	a4c70713          	addi	a4,a4,-1460 # 80206018 <task>
    802005d4:	fec42783          	lw	a5,-20(s0)
    802005d8:	00379793          	slli	a5,a5,0x3
    802005dc:	00f707b3          	add	a5,a4,a5
    802005e0:	00d7b023          	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
    802005e4:	00006717          	auipc	a4,0x6
    802005e8:	a3470713          	addi	a4,a4,-1484 # 80206018 <task>
    802005ec:	fec42783          	lw	a5,-20(s0)
    802005f0:	00379793          	slli	a5,a5,0x3
    802005f4:	00f707b3          	add	a5,a4,a5
    802005f8:	0007b783          	ld	a5,0(a5)
    802005fc:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
    80200600:	00006717          	auipc	a4,0x6
    80200604:	a1870713          	addi	a4,a4,-1512 # 80206018 <task>
    80200608:	fec42783          	lw	a5,-20(s0)
    8020060c:	00379793          	slli	a5,a5,0x3
    80200610:	00f707b3          	add	a5,a4,a5
    80200614:	0007b783          	ld	a5,0(a5)
    80200618:	0007b423          	sd	zero,8(a5)
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
    8020061c:	139010ef          	jal	80201f54 <rand>
    80200620:	00050793          	mv	a5,a0
    80200624:	00078713          	mv	a4,a5
    80200628:	00a00793          	li	a5,10
    8020062c:	02f767bb          	remw	a5,a4,a5
    80200630:	0007879b          	sext.w	a5,a5
    80200634:	0017879b          	addiw	a5,a5,1
    80200638:	0007869b          	sext.w	a3,a5
    8020063c:	00006717          	auipc	a4,0x6
    80200640:	9dc70713          	addi	a4,a4,-1572 # 80206018 <task>
    80200644:	fec42783          	lw	a5,-20(s0)
    80200648:	00379793          	slli	a5,a5,0x3
    8020064c:	00f707b3          	add	a5,a4,a5
    80200650:	0007b783          	ld	a5,0(a5)
    80200654:	00068713          	mv	a4,a3
    80200658:	00e7b823          	sd	a4,16(a5)
        task[i]->pid = i;
    8020065c:	00006717          	auipc	a4,0x6
    80200660:	9bc70713          	addi	a4,a4,-1604 # 80206018 <task>
    80200664:	fec42783          	lw	a5,-20(s0)
    80200668:	00379793          	slli	a5,a5,0x3
    8020066c:	00f707b3          	add	a5,a4,a5
    80200670:	0007b783          	ld	a5,0(a5)
    80200674:	fec42703          	lw	a4,-20(s0)
    80200678:	00e7bc23          	sd	a4,24(a5)
        task[i]->thread.ra = (uint64_t)__dummy;
    8020067c:	00006717          	auipc	a4,0x6
    80200680:	99c70713          	addi	a4,a4,-1636 # 80206018 <task>
    80200684:	fec42783          	lw	a5,-20(s0)
    80200688:	00379793          	slli	a5,a5,0x3
    8020068c:	00f707b3          	add	a5,a4,a5
    80200690:	0007b783          	ld	a5,0(a5)
    80200694:	00004717          	auipc	a4,0x4
    80200698:	98473703          	ld	a4,-1660(a4) # 80204018 <_GLOBAL_OFFSET_TABLE_+0x10>
    8020069c:	02e7b023          	sd	a4,32(a5)
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;//Problem solving
    802006a0:	00006717          	auipc	a4,0x6
    802006a4:	97870713          	addi	a4,a4,-1672 # 80206018 <task>
    802006a8:	fec42783          	lw	a5,-20(s0)
    802006ac:	00379793          	slli	a5,a5,0x3
    802006b0:	00f707b3          	add	a5,a4,a5
    802006b4:	0007b783          	ld	a5,0(a5)
    802006b8:	00078693          	mv	a3,a5
    802006bc:	00006717          	auipc	a4,0x6
    802006c0:	95c70713          	addi	a4,a4,-1700 # 80206018 <task>
    802006c4:	fec42783          	lw	a5,-20(s0)
    802006c8:	00379793          	slli	a5,a5,0x3
    802006cc:	00f707b3          	add	a5,a4,a5
    802006d0:	0007b783          	ld	a5,0(a5)
    802006d4:	00001737          	lui	a4,0x1
    802006d8:	00e68733          	add	a4,a3,a4
    802006dc:	02e7b423          	sd	a4,40(a5)
    for(int i = 1; i < NR_TASKS; i++){
    802006e0:	fec42783          	lw	a5,-20(s0)
    802006e4:	0017879b          	addiw	a5,a5,1
    802006e8:	fef42623          	sw	a5,-20(s0)
    802006ec:	fec42783          	lw	a5,-20(s0)
    802006f0:	0007871b          	sext.w	a4,a5
    802006f4:	01f00793          	li	a5,31
    802006f8:	ece7d6e3          	bge	a5,a4,802005c4 <task_init+0xa8>

        //printk("the initial ra is %p\n", task[i]->thread.ra);
    }

    printk("...task_init done!\n2024 ZJU Operating System\n\n");
    802006fc:	00003517          	auipc	a0,0x3
    80200700:	96c50513          	addi	a0,a0,-1684 # 80203068 <_srodata+0x68>
    80200704:	78c010ef          	jal	80201e90 <printk>
}
    80200708:	00000013          	nop
    8020070c:	01813083          	ld	ra,24(sp)
    80200710:	01013403          	ld	s0,16(sp)
    80200714:	02010113          	addi	sp,sp,32
    80200718:	00008067          	ret

000000008020071c <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    8020071c:	fd010113          	addi	sp,sp,-48
    80200720:	02113423          	sd	ra,40(sp)
    80200724:	02813023          	sd	s0,32(sp)
    80200728:	03010413          	addi	s0,sp,48
    //printk("[PID = %d] dummy function is called\n", current->pid);
    uint64_t MOD = 1000000007;
    8020072c:	3b9ad7b7          	lui	a5,0x3b9ad
    80200730:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <_skernel-0x448535f9>
    80200734:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;
    80200738:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;
    8020073c:	fff00793          	li	a5,-1
    80200740:	fef42223          	sw	a5,-28(s0)
    while (1) {
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    80200744:	fe442783          	lw	a5,-28(s0)
    80200748:	0007871b          	sext.w	a4,a5
    8020074c:	fff00793          	li	a5,-1
    80200750:	00f70e63          	beq	a4,a5,8020076c <dummy+0x50>
    80200754:	00006797          	auipc	a5,0x6
    80200758:	8bc78793          	addi	a5,a5,-1860 # 80206010 <current>
    8020075c:	0007b783          	ld	a5,0(a5)
    80200760:	0087b703          	ld	a4,8(a5)
    80200764:	fe442783          	lw	a5,-28(s0)
    80200768:	fcf70ee3          	beq	a4,a5,80200744 <dummy+0x28>
    8020076c:	00006797          	auipc	a5,0x6
    80200770:	8a478793          	addi	a5,a5,-1884 # 80206010 <current>
    80200774:	0007b783          	ld	a5,0(a5)
    80200778:	0087b783          	ld	a5,8(a5)
    8020077c:	fc0784e3          	beqz	a5,80200744 <dummy+0x28>
            if (current->counter == 1) {
    80200780:	00006797          	auipc	a5,0x6
    80200784:	89078793          	addi	a5,a5,-1904 # 80206010 <current>
    80200788:	0007b783          	ld	a5,0(a5)
    8020078c:	0087b703          	ld	a4,8(a5)
    80200790:	00100793          	li	a5,1
    80200794:	00f71e63          	bne	a4,a5,802007b0 <dummy+0x94>
                --(current->counter);   // forced the counter to be zero if this thread is going to be scheduled
    80200798:	00006797          	auipc	a5,0x6
    8020079c:	87878793          	addi	a5,a5,-1928 # 80206010 <current>
    802007a0:	0007b783          	ld	a5,0(a5)
    802007a4:	0087b703          	ld	a4,8(a5)
    802007a8:	fff70713          	addi	a4,a4,-1 # fff <_skernel-0x801ff001>
    802007ac:	00e7b423          	sd	a4,8(a5)
            }                           // in case that the new counter is also 1, leading the information not printed.
            last_counter = current->counter;
    802007b0:	00006797          	auipc	a5,0x6
    802007b4:	86078793          	addi	a5,a5,-1952 # 80206010 <current>
    802007b8:	0007b783          	ld	a5,0(a5)
    802007bc:	0087b783          	ld	a5,8(a5)
    802007c0:	fef42223          	sw	a5,-28(s0)
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
    802007c4:	fe843783          	ld	a5,-24(s0)
    802007c8:	00178713          	addi	a4,a5,1
    802007cc:	fd843783          	ld	a5,-40(s0)
    802007d0:	02f777b3          	remu	a5,a4,a5
    802007d4:	fef43423          	sd	a5,-24(s0)
            printk("[PID = %d] is running. auto_inc_local_var = %d, counter = %d\n", current->pid, auto_inc_local_var, current->counter);
    802007d8:	00006797          	auipc	a5,0x6
    802007dc:	83878793          	addi	a5,a5,-1992 # 80206010 <current>
    802007e0:	0007b783          	ld	a5,0(a5)
    802007e4:	0187b703          	ld	a4,24(a5)
    802007e8:	00006797          	auipc	a5,0x6
    802007ec:	82878793          	addi	a5,a5,-2008 # 80206010 <current>
    802007f0:	0007b783          	ld	a5,0(a5)
    802007f4:	0087b783          	ld	a5,8(a5)
    802007f8:	00078693          	mv	a3,a5
    802007fc:	fe843603          	ld	a2,-24(s0)
    80200800:	00070593          	mv	a1,a4
    80200804:	00003517          	auipc	a0,0x3
    80200808:	89450513          	addi	a0,a0,-1900 # 80203098 <_srodata+0x98>
    8020080c:	684010ef          	jal	80201e90 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
    80200810:	f35ff06f          	j	80200744 <dummy+0x28>

0000000080200814 <switch_to>:
//         __switch_to(prev, next);
//         //current = next;
//     }
// }

void switch_to(struct task_struct *next) {
    80200814:	fd010113          	addi	sp,sp,-48
    80200818:	02113423          	sd	ra,40(sp)
    8020081c:	02813023          	sd	s0,32(sp)
    80200820:	03010413          	addi	s0,sp,48
    80200824:	fca43c23          	sd	a0,-40(s0)
    // printk("=== switch_to ===\n");
    // printk("current->pid = %d, addr = %p\n", current->pid, current);
    // printk("next->pid = %d, addr = %p\n", next->pid, next);
    // printk("idle addr = %p\n", idle);
    
    if(current != next){
    80200828:	00005797          	auipc	a5,0x5
    8020082c:	7e878793          	addi	a5,a5,2024 # 80206010 <current>
    80200830:	0007b783          	ld	a5,0(a5)
    80200834:	fd843703          	ld	a4,-40(s0)
    80200838:	08f70263          	beq	a4,a5,802008bc <switch_to+0xa8>
        struct task_struct *prev = current;
    8020083c:	00005797          	auipc	a5,0x5
    80200840:	7d478793          	addi	a5,a5,2004 # 80206010 <current>
    80200844:	0007b783          	ld	a5,0(a5)
    80200848:	fef43423          	sd	a5,-24(s0)
        current = next;
    8020084c:	00005797          	auipc	a5,0x5
    80200850:	7c478793          	addi	a5,a5,1988 # 80206010 <current>
    80200854:	fd843703          	ld	a4,-40(s0)
    80200858:	00e7b023          	sd	a4,0(a5)
        
        // printk("prev->pid = %d, addr = %p\n", prev->pid, prev);
        // printk("new current->pid = %d, addr = %p\n", current->pid, current);
        printk("\n");
    8020085c:	00003517          	auipc	a0,0x3
    80200860:	87c50513          	addi	a0,a0,-1924 # 802030d8 <_srodata+0xd8>
    80200864:	62c010ef          	jal	80201e90 <printk>
        printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
    80200868:	00005797          	auipc	a5,0x5
    8020086c:	7a878793          	addi	a5,a5,1960 # 80206010 <current>
    80200870:	0007b783          	ld	a5,0(a5)
    80200874:	0187b703          	ld	a4,24(a5)
    80200878:	00005797          	auipc	a5,0x5
    8020087c:	79878793          	addi	a5,a5,1944 # 80206010 <current>
    80200880:	0007b783          	ld	a5,0(a5)
    80200884:	0107b603          	ld	a2,16(a5)
    80200888:	00005797          	auipc	a5,0x5
    8020088c:	78878793          	addi	a5,a5,1928 # 80206010 <current>
    80200890:	0007b783          	ld	a5,0(a5)
    80200894:	0087b783          	ld	a5,8(a5)
    80200898:	00078693          	mv	a3,a5
    8020089c:	00070593          	mv	a1,a4
    802008a0:	00003517          	auipc	a0,0x3
    802008a4:	84050513          	addi	a0,a0,-1984 # 802030e0 <_srodata+0xe0>
    802008a8:	5e8010ef          	jal	80201e90 <printk>
        __switch_to(prev, next);
    802008ac:	fd843583          	ld	a1,-40(s0)
    802008b0:	fe843503          	ld	a0,-24(s0)
    802008b4:	8c5ff0ef          	jal	80200178 <__switch_to>
        
        // 这里应该不会执行，因为已经切换到其他线程
    } else {
        printk("switch_to: same task, no switch\n");
    }
}
    802008b8:	0100006f          	j	802008c8 <switch_to+0xb4>
        printk("switch_to: same task, no switch\n");
    802008bc:	00003517          	auipc	a0,0x3
    802008c0:	85c50513          	addi	a0,a0,-1956 # 80203118 <_srodata+0x118>
    802008c4:	5cc010ef          	jal	80201e90 <printk>
}
    802008c8:	00000013          	nop
    802008cc:	02813083          	ld	ra,40(sp)
    802008d0:	02013403          	ld	s0,32(sp)
    802008d4:	03010113          	addi	sp,sp,48
    802008d8:	00008067          	ret

00000000802008dc <do_timer>:
//     }

    
// }

void do_timer(){
    802008dc:	ff010113          	addi	sp,sp,-16
    802008e0:	00113423          	sd	ra,8(sp)
    802008e4:	00813023          	sd	s0,0(sp)
    802008e8:	01010413          	addi	s0,sp,16
    // 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
    // 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度

    // YOUR CODE HERE
    //printk("current prt: %d, ctr: %d\n", current->priority, current->counter);
    if(current == idle||current->counter == 0) {
    802008ec:	00005797          	auipc	a5,0x5
    802008f0:	72478793          	addi	a5,a5,1828 # 80206010 <current>
    802008f4:	0007b703          	ld	a4,0(a5)
    802008f8:	00005797          	auipc	a5,0x5
    802008fc:	71078793          	addi	a5,a5,1808 # 80206008 <idle>
    80200900:	0007b783          	ld	a5,0(a5)
    80200904:	00f70c63          	beq	a4,a5,8020091c <do_timer+0x40>
    80200908:	00005797          	auipc	a5,0x5
    8020090c:	70878793          	addi	a5,a5,1800 # 80206010 <current>
    80200910:	0007b783          	ld	a5,0(a5)
    80200914:	0087b783          	ld	a5,8(a5)
    80200918:	00079663          	bnez	a5,80200924 <do_timer+0x48>
        //printk("1\n");
        schedule();
    8020091c:	040000ef          	jal	8020095c <schedule>
        //printk("2\n");
        schedule();
    }

    //else return;
}
    80200920:	0280006f          	j	80200948 <do_timer+0x6c>
    else if(--current->counter == 0) 
    80200924:	00005797          	auipc	a5,0x5
    80200928:	6ec78793          	addi	a5,a5,1772 # 80206010 <current>
    8020092c:	0007b783          	ld	a5,0(a5)
    80200930:	0087b703          	ld	a4,8(a5)
    80200934:	fff70713          	addi	a4,a4,-1
    80200938:	00e7b423          	sd	a4,8(a5)
    8020093c:	0087b783          	ld	a5,8(a5)
    80200940:	00079463          	bnez	a5,80200948 <do_timer+0x6c>
        schedule();
    80200944:	018000ef          	jal	8020095c <schedule>
}
    80200948:	00000013          	nop
    8020094c:	00813083          	ld	ra,8(sp)
    80200950:	00013403          	ld	s0,0(sp)
    80200954:	01010113          	addi	sp,sp,16
    80200958:	00008067          	ret

000000008020095c <schedule>:
//     schedule();
// }

// 用循环代替递归，防止在栈空间有限的情况下出现栈溢出

void schedule() { 
    8020095c:	fe010113          	addi	sp,sp,-32
    80200960:	00113c23          	sd	ra,24(sp)
    80200964:	00813823          	sd	s0,16(sp)
    80200968:	02010413          	addi	s0,sp,32
    //printk("schedule\n");
    int i, next;
    long c;

    while(1){
        next = 0;
    8020096c:	fe042423          	sw	zero,-24(s0)
        c = 0;
    80200970:	fe043023          	sd	zero,-32(s0)

        for(i = 0; i < NR_TASKS; i++){
    80200974:	fe042623          	sw	zero,-20(s0)
    80200978:	0a80006f          	j	80200a20 <schedule+0xc4>
            if(!task[i]) {
    8020097c:	00005717          	auipc	a4,0x5
    80200980:	69c70713          	addi	a4,a4,1692 # 80206018 <task>
    80200984:	fec42783          	lw	a5,-20(s0)
    80200988:	00379793          	slli	a5,a5,0x3
    8020098c:	00f707b3          	add	a5,a4,a5
    80200990:	0007b783          	ld	a5,0(a5)
    80200994:	06078e63          	beqz	a5,80200a10 <schedule+0xb4>
                //printk("task[%d]: NULL\n", i);
                continue;
            }
            //printk("task[%d]: pid=%d, state=%d, counter=%d, priority=%d\n", i, task[i]->pid, task[i]->state, task[i]->counter, task[i]->priority);
            if(task[i]->state == TASK_RUNNING){
    80200998:	00005717          	auipc	a4,0x5
    8020099c:	68070713          	addi	a4,a4,1664 # 80206018 <task>
    802009a0:	fec42783          	lw	a5,-20(s0)
    802009a4:	00379793          	slli	a5,a5,0x3
    802009a8:	00f707b3          	add	a5,a4,a5
    802009ac:	0007b783          	ld	a5,0(a5)
    802009b0:	0007b783          	ld	a5,0(a5)
    802009b4:	06079063          	bnez	a5,80200a14 <schedule+0xb8>
                if(c == 0 || task[i]->counter > c){
    802009b8:	fe043783          	ld	a5,-32(s0)
    802009bc:	02078463          	beqz	a5,802009e4 <schedule+0x88>
    802009c0:	00005717          	auipc	a4,0x5
    802009c4:	65870713          	addi	a4,a4,1624 # 80206018 <task>
    802009c8:	fec42783          	lw	a5,-20(s0)
    802009cc:	00379793          	slli	a5,a5,0x3
    802009d0:	00f707b3          	add	a5,a4,a5
    802009d4:	0007b783          	ld	a5,0(a5)
    802009d8:	0087b703          	ld	a4,8(a5)
    802009dc:	fe043783          	ld	a5,-32(s0)
    802009e0:	02e7fa63          	bgeu	a5,a4,80200a14 <schedule+0xb8>
                    c = task[i]->counter;
    802009e4:	00005717          	auipc	a4,0x5
    802009e8:	63470713          	addi	a4,a4,1588 # 80206018 <task>
    802009ec:	fec42783          	lw	a5,-20(s0)
    802009f0:	00379793          	slli	a5,a5,0x3
    802009f4:	00f707b3          	add	a5,a4,a5
    802009f8:	0007b783          	ld	a5,0(a5)
    802009fc:	0087b783          	ld	a5,8(a5)
    80200a00:	fef43023          	sd	a5,-32(s0)
                    next = i;
    80200a04:	fec42783          	lw	a5,-20(s0)
    80200a08:	fef42423          	sw	a5,-24(s0)
    80200a0c:	0080006f          	j	80200a14 <schedule+0xb8>
                continue;
    80200a10:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
    80200a14:	fec42783          	lw	a5,-20(s0)
    80200a18:	0017879b          	addiw	a5,a5,1
    80200a1c:	fef42623          	sw	a5,-20(s0)
    80200a20:	fec42783          	lw	a5,-20(s0)
    80200a24:	0007871b          	sext.w	a4,a5
    80200a28:	01f00793          	li	a5,31
    80200a2c:	f4e7d8e3          	bge	a5,a4,8020097c <schedule+0x20>
        //printk("selected: task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
        //printk("next: %d, c: %d\n", next, c);

        // 找到可以调度的程序，那么退出循环

        if(c > 0){
    80200a30:	fe043783          	ld	a5,-32(s0)
    80200a34:	02f05463          	blez	a5,80200a5c <schedule+0x100>
            //printk("schedule: found task[%d] (pid=%d) with counter=%ld\n", next, task[next]->pid, c);
            switch_to(task[next]);
    80200a38:	00005717          	auipc	a4,0x5
    80200a3c:	5e070713          	addi	a4,a4,1504 # 80206018 <task>
    80200a40:	fe842783          	lw	a5,-24(s0)
    80200a44:	00379793          	slli	a5,a5,0x3
    80200a48:	00f707b3          	add	a5,a4,a5
    80200a4c:	0007b783          	ld	a5,0(a5)
    80200a50:	00078513          	mv	a0,a5
    80200a54:	dc1ff0ef          	jal	80200814 <switch_to>
            return;
    80200a58:	0ec0006f          	j	80200b44 <schedule+0x1e8>
        }

        // 没有找到可以调度的进程，那么重新分配时间片，然后重新进行调度

        for(i = 0; i < NR_TASKS; i++){
    80200a5c:	fe042623          	sw	zero,-20(s0)
    80200a60:	0d00006f          	j	80200b30 <schedule+0x1d4>
            if(!task[i]) continue;
    80200a64:	00005717          	auipc	a4,0x5
    80200a68:	5b470713          	addi	a4,a4,1460 # 80206018 <task>
    80200a6c:	fec42783          	lw	a5,-20(s0)
    80200a70:	00379793          	slli	a5,a5,0x3
    80200a74:	00f707b3          	add	a5,a4,a5
    80200a78:	0007b783          	ld	a5,0(a5)
    80200a7c:	0a078263          	beqz	a5,80200b20 <schedule+0x1c4>
            task[i]->counter = task[i]->priority;
    80200a80:	00005717          	auipc	a4,0x5
    80200a84:	59870713          	addi	a4,a4,1432 # 80206018 <task>
    80200a88:	fec42783          	lw	a5,-20(s0)
    80200a8c:	00379793          	slli	a5,a5,0x3
    80200a90:	00f707b3          	add	a5,a4,a5
    80200a94:	0007b703          	ld	a4,0(a5)
    80200a98:	00005697          	auipc	a3,0x5
    80200a9c:	58068693          	addi	a3,a3,1408 # 80206018 <task>
    80200aa0:	fec42783          	lw	a5,-20(s0)
    80200aa4:	00379793          	slli	a5,a5,0x3
    80200aa8:	00f687b3          	add	a5,a3,a5
    80200aac:	0007b783          	ld	a5,0(a5)
    80200ab0:	01073703          	ld	a4,16(a4)
    80200ab4:	00e7b423          	sd	a4,8(a5)
            printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n",task[i]->pid, task[i]->priority, task[i]->counter);
    80200ab8:	00005717          	auipc	a4,0x5
    80200abc:	56070713          	addi	a4,a4,1376 # 80206018 <task>
    80200ac0:	fec42783          	lw	a5,-20(s0)
    80200ac4:	00379793          	slli	a5,a5,0x3
    80200ac8:	00f707b3          	add	a5,a4,a5
    80200acc:	0007b783          	ld	a5,0(a5)
    80200ad0:	0187b583          	ld	a1,24(a5)
    80200ad4:	00005717          	auipc	a4,0x5
    80200ad8:	54470713          	addi	a4,a4,1348 # 80206018 <task>
    80200adc:	fec42783          	lw	a5,-20(s0)
    80200ae0:	00379793          	slli	a5,a5,0x3
    80200ae4:	00f707b3          	add	a5,a4,a5
    80200ae8:	0007b783          	ld	a5,0(a5)
    80200aec:	0107b603          	ld	a2,16(a5)
    80200af0:	00005717          	auipc	a4,0x5
    80200af4:	52870713          	addi	a4,a4,1320 # 80206018 <task>
    80200af8:	fec42783          	lw	a5,-20(s0)
    80200afc:	00379793          	slli	a5,a5,0x3
    80200b00:	00f707b3          	add	a5,a4,a5
    80200b04:	0007b783          	ld	a5,0(a5)
    80200b08:	0087b783          	ld	a5,8(a5)
    80200b0c:	00078693          	mv	a3,a5
    80200b10:	00002517          	auipc	a0,0x2
    80200b14:	63050513          	addi	a0,a0,1584 # 80203140 <_srodata+0x140>
    80200b18:	378010ef          	jal	80201e90 <printk>
    80200b1c:	0080006f          	j	80200b24 <schedule+0x1c8>
            if(!task[i]) continue;
    80200b20:	00000013          	nop
        for(i = 0; i < NR_TASKS; i++){
    80200b24:	fec42783          	lw	a5,-20(s0)
    80200b28:	0017879b          	addiw	a5,a5,1
    80200b2c:	fef42623          	sw	a5,-20(s0)
    80200b30:	fec42783          	lw	a5,-20(s0)
    80200b34:	0007871b          	sext.w	a4,a5
    80200b38:	01f00793          	li	a5,31
    80200b3c:	f2e7d4e3          	bge	a5,a4,80200a64 <schedule+0x108>
        next = 0;
    80200b40:	e2dff06f          	j	8020096c <schedule+0x10>
        }
    }
}
    80200b44:	01813083          	ld	ra,24(sp)
    80200b48:	01013403          	ld	s0,16(sp)
    80200b4c:	02010113          	addi	sp,sp,32
    80200b50:	00008067          	ret

0000000080200b54 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
    80200b54:	f9010113          	addi	sp,sp,-112
    80200b58:	06813423          	sd	s0,104(sp)
    80200b5c:	07010413          	addi	s0,sp,112
    80200b60:	fca43423          	sd	a0,-56(s0)
    80200b64:	fcb43023          	sd	a1,-64(s0)
    80200b68:	fac43c23          	sd	a2,-72(s0)
    80200b6c:	fad43823          	sd	a3,-80(s0)
    80200b70:	fae43423          	sd	a4,-88(s0)
    80200b74:	faf43023          	sd	a5,-96(s0)
    80200b78:	f9043c23          	sd	a6,-104(s0)
    80200b7c:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
    80200b80:	fc843783          	ld	a5,-56(s0)
    80200b84:	fc043703          	ld	a4,-64(s0)
    80200b88:	fb843683          	ld	a3,-72(s0)
    80200b8c:	fb043603          	ld	a2,-80(s0)
    80200b90:	fa843583          	ld	a1,-88(s0)
    80200b94:	fa043503          	ld	a0,-96(s0)
    80200b98:	f9843803          	ld	a6,-104(s0)
    80200b9c:	f9043883          	ld	a7,-112(s0)
    80200ba0:	00078893          	mv	a7,a5
    80200ba4:	00070813          	mv	a6,a4
    80200ba8:	00068513          	mv	a0,a3
    80200bac:	00060593          	mv	a1,a2
    80200bb0:	00058613          	mv	a2,a1
    80200bb4:	00050693          	mv	a3,a0
    80200bb8:	00080713          	mv	a4,a6
    80200bbc:	00088793          	mv	a5,a7
    80200bc0:	00000073          	ecall
    80200bc4:	00050513          	mv	a0,a0
    80200bc8:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
    80200bcc:	00050793          	mv	a5,a0
    80200bd0:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
    80200bd4:	00058793          	mv	a5,a1
    80200bd8:	fcf43c23          	sd	a5,-40(s0)
    return ret;
    80200bdc:	fd043783          	ld	a5,-48(s0)
    80200be0:	fef43023          	sd	a5,-32(s0)
    80200be4:	fd843783          	ld	a5,-40(s0)
    80200be8:	fef43423          	sd	a5,-24(s0)
    80200bec:	fe043703          	ld	a4,-32(s0)
    80200bf0:	fe843783          	ld	a5,-24(s0)
    80200bf4:	00070313          	mv	t1,a4
    80200bf8:	00078393          	mv	t2,a5
    80200bfc:	00030713          	mv	a4,t1
    80200c00:	00038793          	mv	a5,t2
}
    80200c04:	00070513          	mv	a0,a4
    80200c08:	00078593          	mv	a1,a5
    80200c0c:	06813403          	ld	s0,104(sp)
    80200c10:	07010113          	addi	sp,sp,112
    80200c14:	00008067          	ret

0000000080200c18 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value){
    80200c18:	fc010113          	addi	sp,sp,-64
    80200c1c:	02113c23          	sd	ra,56(sp)
    80200c20:	02813823          	sd	s0,48(sp)
    80200c24:	03213423          	sd	s2,40(sp)
    80200c28:	03313023          	sd	s3,32(sp)
    80200c2c:	04010413          	addi	s0,sp,64
    80200c30:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
    80200c34:	00000893          	li	a7,0
    80200c38:	00000813          	li	a6,0
    80200c3c:	00000793          	li	a5,0
    80200c40:	00000713          	li	a4,0
    80200c44:	00000693          	li	a3,0
    80200c48:	fc843603          	ld	a2,-56(s0)
    80200c4c:	00000593          	li	a1,0
    80200c50:	54495537          	lui	a0,0x54495
    80200c54:	d4550513          	addi	a0,a0,-699 # 54494d45 <_skernel-0x2bd6b2bb>
    80200c58:	efdff0ef          	jal	80200b54 <sbi_ecall>
    80200c5c:	00050713          	mv	a4,a0
    80200c60:	00058793          	mv	a5,a1
    80200c64:	fce43823          	sd	a4,-48(s0)
    80200c68:	fcf43c23          	sd	a5,-40(s0)
    80200c6c:	fd043703          	ld	a4,-48(s0)
    80200c70:	fd843783          	ld	a5,-40(s0)
    80200c74:	00070913          	mv	s2,a4
    80200c78:	00078993          	mv	s3,a5
    80200c7c:	00090713          	mv	a4,s2
    80200c80:	00098793          	mv	a5,s3
}
    80200c84:	00070513          	mv	a0,a4
    80200c88:	00078593          	mv	a1,a5
    80200c8c:	03813083          	ld	ra,56(sp)
    80200c90:	03013403          	ld	s0,48(sp)
    80200c94:	02813903          	ld	s2,40(sp)
    80200c98:	02013983          	ld	s3,32(sp)
    80200c9c:	04010113          	addi	sp,sp,64
    80200ca0:	00008067          	ret

0000000080200ca4 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    80200ca4:	fc010113          	addi	sp,sp,-64
    80200ca8:	02113c23          	sd	ra,56(sp)
    80200cac:	02813823          	sd	s0,48(sp)
    80200cb0:	03213423          	sd	s2,40(sp)
    80200cb4:	03313023          	sd	s3,32(sp)
    80200cb8:	04010413          	addi	s0,sp,64
    80200cbc:	00050793          	mv	a5,a0
    80200cc0:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
    80200cc4:	fcf44603          	lbu	a2,-49(s0)
    80200cc8:	00000893          	li	a7,0
    80200ccc:	00000813          	li	a6,0
    80200cd0:	00000793          	li	a5,0
    80200cd4:	00000713          	li	a4,0
    80200cd8:	00000693          	li	a3,0
    80200cdc:	00200593          	li	a1,2
    80200ce0:	44424537          	lui	a0,0x44424
    80200ce4:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200ce8:	e6dff0ef          	jal	80200b54 <sbi_ecall>
    80200cec:	00050713          	mv	a4,a0
    80200cf0:	00058793          	mv	a5,a1
    80200cf4:	fce43823          	sd	a4,-48(s0)
    80200cf8:	fcf43c23          	sd	a5,-40(s0)
    80200cfc:	fd043703          	ld	a4,-48(s0)
    80200d00:	fd843783          	ld	a5,-40(s0)
    80200d04:	00070913          	mv	s2,a4
    80200d08:	00078993          	mv	s3,a5
    80200d0c:	00090713          	mv	a4,s2
    80200d10:	00098793          	mv	a5,s3
}
    80200d14:	00070513          	mv	a0,a4
    80200d18:	00078593          	mv	a1,a5
    80200d1c:	03813083          	ld	ra,56(sp)
    80200d20:	03013403          	ld	s0,48(sp)
    80200d24:	02813903          	ld	s2,40(sp)
    80200d28:	02013983          	ld	s3,32(sp)
    80200d2c:	04010113          	addi	sp,sp,64
    80200d30:	00008067          	ret

0000000080200d34 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
    80200d34:	fc010113          	addi	sp,sp,-64
    80200d38:	02113c23          	sd	ra,56(sp)
    80200d3c:	02813823          	sd	s0,48(sp)
    80200d40:	03213423          	sd	s2,40(sp)
    80200d44:	03313023          	sd	s3,32(sp)
    80200d48:	04010413          	addi	s0,sp,64
    80200d4c:	fca43423          	sd	a0,-56(s0)
    80200d50:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
    80200d54:	fc843603          	ld	a2,-56(s0)
    80200d58:	00000893          	li	a7,0
    80200d5c:	00000813          	li	a6,0
    80200d60:	00000793          	li	a5,0
    80200d64:	00000713          	li	a4,0
    80200d68:	fc043683          	ld	a3,-64(s0)
    80200d6c:	00000593          	li	a1,0
    80200d70:	44424537          	lui	a0,0x44424
    80200d74:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200d78:	dddff0ef          	jal	80200b54 <sbi_ecall>
    80200d7c:	00050713          	mv	a4,a0
    80200d80:	00058793          	mv	a5,a1
    80200d84:	fce43823          	sd	a4,-48(s0)
    80200d88:	fcf43c23          	sd	a5,-40(s0)
    80200d8c:	fd043703          	ld	a4,-48(s0)
    80200d90:	fd843783          	ld	a5,-40(s0)
    80200d94:	00070913          	mv	s2,a4
    80200d98:	00078993          	mv	s3,a5
    80200d9c:	00090713          	mv	a4,s2
    80200da0:	00098793          	mv	a5,s3
}
    80200da4:	00070513          	mv	a0,a4
    80200da8:	00078593          	mv	a1,a5
    80200dac:	03813083          	ld	ra,56(sp)
    80200db0:	03013403          	ld	s0,48(sp)
    80200db4:	02813903          	ld	s2,40(sp)
    80200db8:	02013983          	ld	s3,32(sp)
    80200dbc:	04010113          	addi	sp,sp,64
    80200dc0:	00008067          	ret

0000000080200dc4 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
    80200dc4:	fc010113          	addi	sp,sp,-64
    80200dc8:	02113c23          	sd	ra,56(sp)
    80200dcc:	02813823          	sd	s0,48(sp)
    80200dd0:	03213423          	sd	s2,40(sp)
    80200dd4:	03313023          	sd	s3,32(sp)
    80200dd8:	04010413          	addi	s0,sp,64
    80200ddc:	fca43423          	sd	a0,-56(s0)
    80200de0:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
    80200de4:	fc843603          	ld	a2,-56(s0)
    80200de8:	00000893          	li	a7,0
    80200dec:	00000813          	li	a6,0
    80200df0:	00000793          	li	a5,0
    80200df4:	00000713          	li	a4,0
    80200df8:	fc043683          	ld	a3,-64(s0)
    80200dfc:	00100593          	li	a1,1
    80200e00:	44424537          	lui	a0,0x44424
    80200e04:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200e08:	d4dff0ef          	jal	80200b54 <sbi_ecall>
    80200e0c:	00050713          	mv	a4,a0
    80200e10:	00058793          	mv	a5,a1
    80200e14:	fce43823          	sd	a4,-48(s0)
    80200e18:	fcf43c23          	sd	a5,-40(s0)
    80200e1c:	fd043703          	ld	a4,-48(s0)
    80200e20:	fd843783          	ld	a5,-40(s0)
    80200e24:	00070913          	mv	s2,a4
    80200e28:	00078993          	mv	s3,a5
    80200e2c:	00090713          	mv	a4,s2
    80200e30:	00098793          	mv	a5,s3
}
    80200e34:	00070513          	mv	a0,a4
    80200e38:	00078593          	mv	a1,a5
    80200e3c:	03813083          	ld	ra,56(sp)
    80200e40:	03013403          	ld	s0,48(sp)
    80200e44:	02813903          	ld	s2,40(sp)
    80200e48:	02013983          	ld	s3,32(sp)
    80200e4c:	04010113          	addi	sp,sp,64
    80200e50:	00008067          	ret

0000000080200e54 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
    80200e54:	fc010113          	addi	sp,sp,-64
    80200e58:	02113c23          	sd	ra,56(sp)
    80200e5c:	02813823          	sd	s0,48(sp)
    80200e60:	03213423          	sd	s2,40(sp)
    80200e64:	03313023          	sd	s3,32(sp)
    80200e68:	04010413          	addi	s0,sp,64
    80200e6c:	00050793          	mv	a5,a0
    80200e70:	00058713          	mv	a4,a1
    80200e74:	fcf42623          	sw	a5,-52(s0)
    80200e78:	00070793          	mv	a5,a4
    80200e7c:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
    80200e80:	fcc46603          	lwu	a2,-52(s0)
    80200e84:	fc846683          	lwu	a3,-56(s0)
    80200e88:	00000893          	li	a7,0
    80200e8c:	00000813          	li	a6,0
    80200e90:	00000793          	li	a5,0
    80200e94:	00000713          	li	a4,0
    80200e98:	00000593          	li	a1,0
    80200e9c:	53525537          	lui	a0,0x53525
    80200ea0:	35450513          	addi	a0,a0,852 # 53525354 <_skernel-0x2ccdacac>
    80200ea4:	cb1ff0ef          	jal	80200b54 <sbi_ecall>
    80200ea8:	00050713          	mv	a4,a0
    80200eac:	00058793          	mv	a5,a1
    80200eb0:	fce43823          	sd	a4,-48(s0)
    80200eb4:	fcf43c23          	sd	a5,-40(s0)
    80200eb8:	fd043703          	ld	a4,-48(s0)
    80200ebc:	fd843783          	ld	a5,-40(s0)
    80200ec0:	00070913          	mv	s2,a4
    80200ec4:	00078993          	mv	s3,a5
    80200ec8:	00090713          	mv	a4,s2
    80200ecc:	00098793          	mv	a5,s3
    80200ed0:	00070513          	mv	a0,a4
    80200ed4:	00078593          	mv	a1,a5
    80200ed8:	03813083          	ld	ra,56(sp)
    80200edc:	03013403          	ld	s0,48(sp)
    80200ee0:	02813903          	ld	s2,40(sp)
    80200ee4:	02013983          	ld	s3,32(sp)
    80200ee8:	04010113          	addi	sp,sp,64
    80200eec:	00008067          	ret

0000000080200ef0 <trap_handler>:
//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc){
    80200ef0:	fd010113          	addi	sp,sp,-48
    80200ef4:	02113423          	sd	ra,40(sp)
    80200ef8:	02813023          	sd	s0,32(sp)
    80200efc:	03010413          	addi	s0,sp,48
    80200f00:	fca43c23          	sd	a0,-40(s0)
    80200f04:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    80200f08:	fd843783          	ld	a5,-40(s0)
    80200f0c:	03f7d793          	srli	a5,a5,0x3f
    80200f10:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
    80200f14:	fd843703          	ld	a4,-40(s0)
    80200f18:	000017b7          	lui	a5,0x1
    80200f1c:	fff78793          	addi	a5,a5,-1 # fff <_skernel-0x801ff001>
    80200f20:	00f777b3          	and	a5,a4,a5
    80200f24:	fef43023          	sd	a5,-32(s0)

    //printk("is_interrupt = %lu cause = %lu",(unsigned long)is_interrupt,(unsigned long)cause);
    // is_interrupt == 1 & cause == 5 说明是时钟中断异常
    if(is_interrupt){
    80200f28:	fe843783          	ld	a5,-24(s0)
    80200f2c:	02078e63          	beqz	a5,80200f68 <trap_handler+0x78>
        if (is_interrupt && cause == 5) {
    80200f30:	fe843783          	ld	a5,-24(s0)
    80200f34:	00078e63          	beqz	a5,80200f50 <trap_handler+0x60>
    80200f38:	fe043703          	ld	a4,-32(s0)
    80200f3c:	00500793          	li	a5,5
    80200f40:	00f71863          	bne	a4,a5,80200f50 <trap_handler+0x60>
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            clock_set_next_event();
    80200f44:	ad0ff0ef          	jal	80200214 <clock_set_next_event>
            do_timer();
    80200f48:	995ff0ef          	jal	802008dc <do_timer>
    80200f4c:	0340006f          	j	80200f80 <trap_handler+0x90>
        } else {
            printk("[trap] unhandled: scause = %lx, sepc = %lx\n", scause, sepc);
    80200f50:	fd043603          	ld	a2,-48(s0)
    80200f54:	fd843583          	ld	a1,-40(s0)
    80200f58:	00002517          	auipc	a0,0x2
    80200f5c:	21850513          	addi	a0,a0,536 # 80203170 <_srodata+0x170>
    80200f60:	731000ef          	jal	80201e90 <printk>
    80200f64:	01c0006f          	j	80200f80 <trap_handler+0x90>
        }
    }else {
        printk("[trap] unknown exception: scause = %lx, stval = %lx\n",scause, sepc);
    80200f68:	fd043603          	ld	a2,-48(s0)
    80200f6c:	fd843583          	ld	a1,-40(s0)
    80200f70:	00002517          	auipc	a0,0x2
    80200f74:	23050513          	addi	a0,a0,560 # 802031a0 <_srodata+0x1a0>
    80200f78:	719000ef          	jal	80201e90 <printk>
        return;
    80200f7c:	00000013          	nop
    }
    80200f80:	02813083          	ld	ra,40(sp)
    80200f84:	02013403          	ld	s0,32(sp)
    80200f88:	03010113          	addi	sp,sp,48
    80200f8c:	00008067          	ret

0000000080200f90 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
    80200f90:	ff010113          	addi	sp,sp,-16
    80200f94:	00113423          	sd	ra,8(sp)
    80200f98:	00813023          	sd	s0,0(sp)
    80200f9c:	01010413          	addi	s0,sp,16
    //printk("Before test():\n");
    //print_csrs_all();   // 打印当前 CSR 值（初始化后）

    test();             // 在 test() 中会修改 sscratch 并循环打印
    80200fa0:	01c000ef          	jal	80200fbc <test>

    //printk("After test():\n");
    //print_csrs_all();   // 如果 test() 期间有改动，也会显示变化
    return 0;
    80200fa4:	00000793          	li	a5,0
}
    80200fa8:	00078513          	mv	a0,a5
    80200fac:	00813083          	ld	ra,8(sp)
    80200fb0:	00013403          	ld	s0,0(sp)
    80200fb4:	01010113          	addi	sp,sp,16
    80200fb8:	00008067          	ret

0000000080200fbc <test>:
// }




void test() {
    80200fbc:	fe010113          	addi	sp,sp,-32
    80200fc0:	00813c23          	sd	s0,24(sp)
    80200fc4:	02010413          	addi	s0,sp,32
    // uint64_t val = csr_read(sstatus);
    // printk("sstatus: %lx\n", val);
    // csr_write(sscratch, 0x12345678);
    // printk("sscratch: %lx\n", csr_read(sscratch));
    //decode_sstatus(val);
    int i = 0;
    80200fc8:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
    80200fcc:	fec42783          	lw	a5,-20(s0)
    80200fd0:	0017879b          	addiw	a5,a5,1
    80200fd4:	fef42623          	sw	a5,-20(s0)
    80200fd8:	fec42783          	lw	a5,-20(s0)
    80200fdc:	00078713          	mv	a4,a5
    80200fe0:	1dcd67b7          	lui	a5,0x1dcd6
    80200fe4:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <_skernel-0x62529b00>
    80200fe8:	02f767bb          	remw	a5,a4,a5
    80200fec:	0007879b          	sext.w	a5,a5
    80200ff0:	fc079ee3          	bnez	a5,80200fcc <test+0x10>
            //printk("kernel is running!\n");
            i = 0;
    80200ff4:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
    80200ff8:	fd5ff06f          	j	80200fcc <test+0x10>

0000000080200ffc <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
    80200ffc:	fe010113          	addi	sp,sp,-32
    80201000:	00113c23          	sd	ra,24(sp)
    80201004:	00813823          	sd	s0,16(sp)
    80201008:	02010413          	addi	s0,sp,32
    8020100c:	00050793          	mv	a5,a0
    80201010:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
    80201014:	fec42783          	lw	a5,-20(s0)
    80201018:	0ff7f793          	zext.b	a5,a5
    8020101c:	00078513          	mv	a0,a5
    80201020:	c85ff0ef          	jal	80200ca4 <sbi_debug_console_write_byte>
    return (char)c;
    80201024:	fec42783          	lw	a5,-20(s0)
    80201028:	0ff7f793          	zext.b	a5,a5
    8020102c:	0007879b          	sext.w	a5,a5
}
    80201030:	00078513          	mv	a0,a5
    80201034:	01813083          	ld	ra,24(sp)
    80201038:	01013403          	ld	s0,16(sp)
    8020103c:	02010113          	addi	sp,sp,32
    80201040:	00008067          	ret

0000000080201044 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
    80201044:	fe010113          	addi	sp,sp,-32
    80201048:	00813c23          	sd	s0,24(sp)
    8020104c:	02010413          	addi	s0,sp,32
    80201050:	00050793          	mv	a5,a0
    80201054:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
    80201058:	fec42783          	lw	a5,-20(s0)
    8020105c:	0007871b          	sext.w	a4,a5
    80201060:	02000793          	li	a5,32
    80201064:	02f70263          	beq	a4,a5,80201088 <isspace+0x44>
    80201068:	fec42783          	lw	a5,-20(s0)
    8020106c:	0007871b          	sext.w	a4,a5
    80201070:	00800793          	li	a5,8
    80201074:	00e7de63          	bge	a5,a4,80201090 <isspace+0x4c>
    80201078:	fec42783          	lw	a5,-20(s0)
    8020107c:	0007871b          	sext.w	a4,a5
    80201080:	00d00793          	li	a5,13
    80201084:	00e7c663          	blt	a5,a4,80201090 <isspace+0x4c>
    80201088:	00100793          	li	a5,1
    8020108c:	0080006f          	j	80201094 <isspace+0x50>
    80201090:	00000793          	li	a5,0
}
    80201094:	00078513          	mv	a0,a5
    80201098:	01813403          	ld	s0,24(sp)
    8020109c:	02010113          	addi	sp,sp,32
    802010a0:	00008067          	ret

00000000802010a4 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
    802010a4:	fb010113          	addi	sp,sp,-80
    802010a8:	04113423          	sd	ra,72(sp)
    802010ac:	04813023          	sd	s0,64(sp)
    802010b0:	05010413          	addi	s0,sp,80
    802010b4:	fca43423          	sd	a0,-56(s0)
    802010b8:	fcb43023          	sd	a1,-64(s0)
    802010bc:	00060793          	mv	a5,a2
    802010c0:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
    802010c4:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
    802010c8:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
    802010cc:	fc843783          	ld	a5,-56(s0)
    802010d0:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
    802010d4:	0100006f          	j	802010e4 <strtol+0x40>
        p++;
    802010d8:	fd843783          	ld	a5,-40(s0)
    802010dc:	00178793          	addi	a5,a5,1
    802010e0:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
    802010e4:	fd843783          	ld	a5,-40(s0)
    802010e8:	0007c783          	lbu	a5,0(a5)
    802010ec:	0007879b          	sext.w	a5,a5
    802010f0:	00078513          	mv	a0,a5
    802010f4:	f51ff0ef          	jal	80201044 <isspace>
    802010f8:	00050793          	mv	a5,a0
    802010fc:	fc079ee3          	bnez	a5,802010d8 <strtol+0x34>
    }

    if (*p == '-') {
    80201100:	fd843783          	ld	a5,-40(s0)
    80201104:	0007c783          	lbu	a5,0(a5)
    80201108:	00078713          	mv	a4,a5
    8020110c:	02d00793          	li	a5,45
    80201110:	00f71e63          	bne	a4,a5,8020112c <strtol+0x88>
        neg = true;
    80201114:	00100793          	li	a5,1
    80201118:	fef403a3          	sb	a5,-25(s0)
        p++;
    8020111c:	fd843783          	ld	a5,-40(s0)
    80201120:	00178793          	addi	a5,a5,1
    80201124:	fcf43c23          	sd	a5,-40(s0)
    80201128:	0240006f          	j	8020114c <strtol+0xa8>
    } else if (*p == '+') {
    8020112c:	fd843783          	ld	a5,-40(s0)
    80201130:	0007c783          	lbu	a5,0(a5)
    80201134:	00078713          	mv	a4,a5
    80201138:	02b00793          	li	a5,43
    8020113c:	00f71863          	bne	a4,a5,8020114c <strtol+0xa8>
        p++;
    80201140:	fd843783          	ld	a5,-40(s0)
    80201144:	00178793          	addi	a5,a5,1
    80201148:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
    8020114c:	fbc42783          	lw	a5,-68(s0)
    80201150:	0007879b          	sext.w	a5,a5
    80201154:	06079c63          	bnez	a5,802011cc <strtol+0x128>
        if (*p == '0') {
    80201158:	fd843783          	ld	a5,-40(s0)
    8020115c:	0007c783          	lbu	a5,0(a5)
    80201160:	00078713          	mv	a4,a5
    80201164:	03000793          	li	a5,48
    80201168:	04f71e63          	bne	a4,a5,802011c4 <strtol+0x120>
            p++;
    8020116c:	fd843783          	ld	a5,-40(s0)
    80201170:	00178793          	addi	a5,a5,1
    80201174:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
    80201178:	fd843783          	ld	a5,-40(s0)
    8020117c:	0007c783          	lbu	a5,0(a5)
    80201180:	00078713          	mv	a4,a5
    80201184:	07800793          	li	a5,120
    80201188:	00f70c63          	beq	a4,a5,802011a0 <strtol+0xfc>
    8020118c:	fd843783          	ld	a5,-40(s0)
    80201190:	0007c783          	lbu	a5,0(a5)
    80201194:	00078713          	mv	a4,a5
    80201198:	05800793          	li	a5,88
    8020119c:	00f71e63          	bne	a4,a5,802011b8 <strtol+0x114>
                base = 16;
    802011a0:	01000793          	li	a5,16
    802011a4:	faf42e23          	sw	a5,-68(s0)
                p++;
    802011a8:	fd843783          	ld	a5,-40(s0)
    802011ac:	00178793          	addi	a5,a5,1
    802011b0:	fcf43c23          	sd	a5,-40(s0)
    802011b4:	0180006f          	j	802011cc <strtol+0x128>
            } else {
                base = 8;
    802011b8:	00800793          	li	a5,8
    802011bc:	faf42e23          	sw	a5,-68(s0)
    802011c0:	00c0006f          	j	802011cc <strtol+0x128>
            }
        } else {
            base = 10;
    802011c4:	00a00793          	li	a5,10
    802011c8:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
    802011cc:	fd843783          	ld	a5,-40(s0)
    802011d0:	0007c783          	lbu	a5,0(a5)
    802011d4:	00078713          	mv	a4,a5
    802011d8:	02f00793          	li	a5,47
    802011dc:	02e7f863          	bgeu	a5,a4,8020120c <strtol+0x168>
    802011e0:	fd843783          	ld	a5,-40(s0)
    802011e4:	0007c783          	lbu	a5,0(a5)
    802011e8:	00078713          	mv	a4,a5
    802011ec:	03900793          	li	a5,57
    802011f0:	00e7ee63          	bltu	a5,a4,8020120c <strtol+0x168>
            digit = *p - '0';
    802011f4:	fd843783          	ld	a5,-40(s0)
    802011f8:	0007c783          	lbu	a5,0(a5)
    802011fc:	0007879b          	sext.w	a5,a5
    80201200:	fd07879b          	addiw	a5,a5,-48
    80201204:	fcf42a23          	sw	a5,-44(s0)
    80201208:	0800006f          	j	80201288 <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
    8020120c:	fd843783          	ld	a5,-40(s0)
    80201210:	0007c783          	lbu	a5,0(a5)
    80201214:	00078713          	mv	a4,a5
    80201218:	06000793          	li	a5,96
    8020121c:	02e7f863          	bgeu	a5,a4,8020124c <strtol+0x1a8>
    80201220:	fd843783          	ld	a5,-40(s0)
    80201224:	0007c783          	lbu	a5,0(a5)
    80201228:	00078713          	mv	a4,a5
    8020122c:	07a00793          	li	a5,122
    80201230:	00e7ee63          	bltu	a5,a4,8020124c <strtol+0x1a8>
            digit = *p - ('a' - 10);
    80201234:	fd843783          	ld	a5,-40(s0)
    80201238:	0007c783          	lbu	a5,0(a5)
    8020123c:	0007879b          	sext.w	a5,a5
    80201240:	fa97879b          	addiw	a5,a5,-87
    80201244:	fcf42a23          	sw	a5,-44(s0)
    80201248:	0400006f          	j	80201288 <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
    8020124c:	fd843783          	ld	a5,-40(s0)
    80201250:	0007c783          	lbu	a5,0(a5)
    80201254:	00078713          	mv	a4,a5
    80201258:	04000793          	li	a5,64
    8020125c:	06e7f863          	bgeu	a5,a4,802012cc <strtol+0x228>
    80201260:	fd843783          	ld	a5,-40(s0)
    80201264:	0007c783          	lbu	a5,0(a5)
    80201268:	00078713          	mv	a4,a5
    8020126c:	05a00793          	li	a5,90
    80201270:	04e7ee63          	bltu	a5,a4,802012cc <strtol+0x228>
            digit = *p - ('A' - 10);
    80201274:	fd843783          	ld	a5,-40(s0)
    80201278:	0007c783          	lbu	a5,0(a5)
    8020127c:	0007879b          	sext.w	a5,a5
    80201280:	fc97879b          	addiw	a5,a5,-55
    80201284:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
    80201288:	fd442783          	lw	a5,-44(s0)
    8020128c:	00078713          	mv	a4,a5
    80201290:	fbc42783          	lw	a5,-68(s0)
    80201294:	0007071b          	sext.w	a4,a4
    80201298:	0007879b          	sext.w	a5,a5
    8020129c:	02f75663          	bge	a4,a5,802012c8 <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
    802012a0:	fbc42703          	lw	a4,-68(s0)
    802012a4:	fe843783          	ld	a5,-24(s0)
    802012a8:	02f70733          	mul	a4,a4,a5
    802012ac:	fd442783          	lw	a5,-44(s0)
    802012b0:	00f707b3          	add	a5,a4,a5
    802012b4:	fef43423          	sd	a5,-24(s0)
        p++;
    802012b8:	fd843783          	ld	a5,-40(s0)
    802012bc:	00178793          	addi	a5,a5,1
    802012c0:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
    802012c4:	f09ff06f          	j	802011cc <strtol+0x128>
            break;
    802012c8:	00000013          	nop
    }

    if (endptr) {
    802012cc:	fc043783          	ld	a5,-64(s0)
    802012d0:	00078863          	beqz	a5,802012e0 <strtol+0x23c>
        *endptr = (char *)p;
    802012d4:	fc043783          	ld	a5,-64(s0)
    802012d8:	fd843703          	ld	a4,-40(s0)
    802012dc:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
    802012e0:	fe744783          	lbu	a5,-25(s0)
    802012e4:	0ff7f793          	zext.b	a5,a5
    802012e8:	00078863          	beqz	a5,802012f8 <strtol+0x254>
    802012ec:	fe843783          	ld	a5,-24(s0)
    802012f0:	40f007b3          	neg	a5,a5
    802012f4:	0080006f          	j	802012fc <strtol+0x258>
    802012f8:	fe843783          	ld	a5,-24(s0)
}
    802012fc:	00078513          	mv	a0,a5
    80201300:	04813083          	ld	ra,72(sp)
    80201304:	04013403          	ld	s0,64(sp)
    80201308:	05010113          	addi	sp,sp,80
    8020130c:	00008067          	ret

0000000080201310 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
    80201310:	fd010113          	addi	sp,sp,-48
    80201314:	02113423          	sd	ra,40(sp)
    80201318:	02813023          	sd	s0,32(sp)
    8020131c:	03010413          	addi	s0,sp,48
    80201320:	fca43c23          	sd	a0,-40(s0)
    80201324:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
    80201328:	fd043783          	ld	a5,-48(s0)
    8020132c:	00079863          	bnez	a5,8020133c <puts_wo_nl+0x2c>
        s = "(null)";
    80201330:	00002797          	auipc	a5,0x2
    80201334:	ea878793          	addi	a5,a5,-344 # 802031d8 <_srodata+0x1d8>
    80201338:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
    8020133c:	fd043783          	ld	a5,-48(s0)
    80201340:	fef43423          	sd	a5,-24(s0)
    while (*p) {
    80201344:	0240006f          	j	80201368 <puts_wo_nl+0x58>
        putch(*p++);
    80201348:	fe843783          	ld	a5,-24(s0)
    8020134c:	00178713          	addi	a4,a5,1
    80201350:	fee43423          	sd	a4,-24(s0)
    80201354:	0007c783          	lbu	a5,0(a5)
    80201358:	0007871b          	sext.w	a4,a5
    8020135c:	fd843783          	ld	a5,-40(s0)
    80201360:	00070513          	mv	a0,a4
    80201364:	000780e7          	jalr	a5
    while (*p) {
    80201368:	fe843783          	ld	a5,-24(s0)
    8020136c:	0007c783          	lbu	a5,0(a5)
    80201370:	fc079ce3          	bnez	a5,80201348 <puts_wo_nl+0x38>
    }
    return p - s;
    80201374:	fe843703          	ld	a4,-24(s0)
    80201378:	fd043783          	ld	a5,-48(s0)
    8020137c:	40f707b3          	sub	a5,a4,a5
    80201380:	0007879b          	sext.w	a5,a5
}
    80201384:	00078513          	mv	a0,a5
    80201388:	02813083          	ld	ra,40(sp)
    8020138c:	02013403          	ld	s0,32(sp)
    80201390:	03010113          	addi	sp,sp,48
    80201394:	00008067          	ret

0000000080201398 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
    80201398:	f9010113          	addi	sp,sp,-112
    8020139c:	06113423          	sd	ra,104(sp)
    802013a0:	06813023          	sd	s0,96(sp)
    802013a4:	07010413          	addi	s0,sp,112
    802013a8:	faa43423          	sd	a0,-88(s0)
    802013ac:	fab43023          	sd	a1,-96(s0)
    802013b0:	00060793          	mv	a5,a2
    802013b4:	f8d43823          	sd	a3,-112(s0)
    802013b8:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
    802013bc:	f9f44783          	lbu	a5,-97(s0)
    802013c0:	0ff7f793          	zext.b	a5,a5
    802013c4:	02078663          	beqz	a5,802013f0 <print_dec_int+0x58>
    802013c8:	fa043703          	ld	a4,-96(s0)
    802013cc:	fff00793          	li	a5,-1
    802013d0:	03f79793          	slli	a5,a5,0x3f
    802013d4:	00f71e63          	bne	a4,a5,802013f0 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
    802013d8:	00002597          	auipc	a1,0x2
    802013dc:	e0858593          	addi	a1,a1,-504 # 802031e0 <_srodata+0x1e0>
    802013e0:	fa843503          	ld	a0,-88(s0)
    802013e4:	f2dff0ef          	jal	80201310 <puts_wo_nl>
    802013e8:	00050793          	mv	a5,a0
    802013ec:	2a00006f          	j	8020168c <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
    802013f0:	f9043783          	ld	a5,-112(s0)
    802013f4:	00c7a783          	lw	a5,12(a5)
    802013f8:	00079a63          	bnez	a5,8020140c <print_dec_int+0x74>
    802013fc:	fa043783          	ld	a5,-96(s0)
    80201400:	00079663          	bnez	a5,8020140c <print_dec_int+0x74>
        return 0;
    80201404:	00000793          	li	a5,0
    80201408:	2840006f          	j	8020168c <print_dec_int+0x2f4>
    }

    bool neg = false;
    8020140c:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
    80201410:	f9f44783          	lbu	a5,-97(s0)
    80201414:	0ff7f793          	zext.b	a5,a5
    80201418:	02078063          	beqz	a5,80201438 <print_dec_int+0xa0>
    8020141c:	fa043783          	ld	a5,-96(s0)
    80201420:	0007dc63          	bgez	a5,80201438 <print_dec_int+0xa0>
        neg = true;
    80201424:	00100793          	li	a5,1
    80201428:	fef407a3          	sb	a5,-17(s0)
        num = -num;
    8020142c:	fa043783          	ld	a5,-96(s0)
    80201430:	40f007b3          	neg	a5,a5
    80201434:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
    80201438:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
    8020143c:	f9f44783          	lbu	a5,-97(s0)
    80201440:	0ff7f793          	zext.b	a5,a5
    80201444:	02078863          	beqz	a5,80201474 <print_dec_int+0xdc>
    80201448:	fef44783          	lbu	a5,-17(s0)
    8020144c:	0ff7f793          	zext.b	a5,a5
    80201450:	00079e63          	bnez	a5,8020146c <print_dec_int+0xd4>
    80201454:	f9043783          	ld	a5,-112(s0)
    80201458:	0057c783          	lbu	a5,5(a5)
    8020145c:	00079863          	bnez	a5,8020146c <print_dec_int+0xd4>
    80201460:	f9043783          	ld	a5,-112(s0)
    80201464:	0047c783          	lbu	a5,4(a5)
    80201468:	00078663          	beqz	a5,80201474 <print_dec_int+0xdc>
    8020146c:	00100793          	li	a5,1
    80201470:	0080006f          	j	80201478 <print_dec_int+0xe0>
    80201474:	00000793          	li	a5,0
    80201478:	fcf40ba3          	sb	a5,-41(s0)
    8020147c:	fd744783          	lbu	a5,-41(s0)
    80201480:	0017f793          	andi	a5,a5,1
    80201484:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
    80201488:	fa043703          	ld	a4,-96(s0)
    8020148c:	00a00793          	li	a5,10
    80201490:	02f777b3          	remu	a5,a4,a5
    80201494:	0ff7f713          	zext.b	a4,a5
    80201498:	fe842783          	lw	a5,-24(s0)
    8020149c:	0017869b          	addiw	a3,a5,1
    802014a0:	fed42423          	sw	a3,-24(s0)
    802014a4:	0307071b          	addiw	a4,a4,48
    802014a8:	0ff77713          	zext.b	a4,a4
    802014ac:	ff078793          	addi	a5,a5,-16
    802014b0:	008787b3          	add	a5,a5,s0
    802014b4:	fce78423          	sb	a4,-56(a5)
        num /= 10;
    802014b8:	fa043703          	ld	a4,-96(s0)
    802014bc:	00a00793          	li	a5,10
    802014c0:	02f757b3          	divu	a5,a4,a5
    802014c4:	faf43023          	sd	a5,-96(s0)
    } while (num);
    802014c8:	fa043783          	ld	a5,-96(s0)
    802014cc:	fa079ee3          	bnez	a5,80201488 <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
    802014d0:	f9043783          	ld	a5,-112(s0)
    802014d4:	00c7a783          	lw	a5,12(a5)
    802014d8:	00078713          	mv	a4,a5
    802014dc:	fff00793          	li	a5,-1
    802014e0:	02f71063          	bne	a4,a5,80201500 <print_dec_int+0x168>
    802014e4:	f9043783          	ld	a5,-112(s0)
    802014e8:	0037c783          	lbu	a5,3(a5)
    802014ec:	00078a63          	beqz	a5,80201500 <print_dec_int+0x168>
        flags->prec = flags->width;
    802014f0:	f9043783          	ld	a5,-112(s0)
    802014f4:	0087a703          	lw	a4,8(a5)
    802014f8:	f9043783          	ld	a5,-112(s0)
    802014fc:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
    80201500:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80201504:	f9043783          	ld	a5,-112(s0)
    80201508:	0087a703          	lw	a4,8(a5)
    8020150c:	fe842783          	lw	a5,-24(s0)
    80201510:	fcf42823          	sw	a5,-48(s0)
    80201514:	f9043783          	ld	a5,-112(s0)
    80201518:	00c7a783          	lw	a5,12(a5)
    8020151c:	fcf42623          	sw	a5,-52(s0)
    80201520:	fd042783          	lw	a5,-48(s0)
    80201524:	00078593          	mv	a1,a5
    80201528:	fcc42783          	lw	a5,-52(s0)
    8020152c:	00078613          	mv	a2,a5
    80201530:	0006069b          	sext.w	a3,a2
    80201534:	0005879b          	sext.w	a5,a1
    80201538:	00f6d463          	bge	a3,a5,80201540 <print_dec_int+0x1a8>
    8020153c:	00058613          	mv	a2,a1
    80201540:	0006079b          	sext.w	a5,a2
    80201544:	40f707bb          	subw	a5,a4,a5
    80201548:	0007871b          	sext.w	a4,a5
    8020154c:	fd744783          	lbu	a5,-41(s0)
    80201550:	0007879b          	sext.w	a5,a5
    80201554:	40f707bb          	subw	a5,a4,a5
    80201558:	fef42023          	sw	a5,-32(s0)
    8020155c:	0280006f          	j	80201584 <print_dec_int+0x1ec>
        putch(' ');
    80201560:	fa843783          	ld	a5,-88(s0)
    80201564:	02000513          	li	a0,32
    80201568:	000780e7          	jalr	a5
        ++written;
    8020156c:	fe442783          	lw	a5,-28(s0)
    80201570:	0017879b          	addiw	a5,a5,1
    80201574:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80201578:	fe042783          	lw	a5,-32(s0)
    8020157c:	fff7879b          	addiw	a5,a5,-1
    80201580:	fef42023          	sw	a5,-32(s0)
    80201584:	fe042783          	lw	a5,-32(s0)
    80201588:	0007879b          	sext.w	a5,a5
    8020158c:	fcf04ae3          	bgtz	a5,80201560 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
    80201590:	fd744783          	lbu	a5,-41(s0)
    80201594:	0ff7f793          	zext.b	a5,a5
    80201598:	04078463          	beqz	a5,802015e0 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
    8020159c:	fef44783          	lbu	a5,-17(s0)
    802015a0:	0ff7f793          	zext.b	a5,a5
    802015a4:	00078663          	beqz	a5,802015b0 <print_dec_int+0x218>
    802015a8:	02d00793          	li	a5,45
    802015ac:	01c0006f          	j	802015c8 <print_dec_int+0x230>
    802015b0:	f9043783          	ld	a5,-112(s0)
    802015b4:	0057c783          	lbu	a5,5(a5)
    802015b8:	00078663          	beqz	a5,802015c4 <print_dec_int+0x22c>
    802015bc:	02b00793          	li	a5,43
    802015c0:	0080006f          	j	802015c8 <print_dec_int+0x230>
    802015c4:	02000793          	li	a5,32
    802015c8:	fa843703          	ld	a4,-88(s0)
    802015cc:	00078513          	mv	a0,a5
    802015d0:	000700e7          	jalr	a4
        ++written;
    802015d4:	fe442783          	lw	a5,-28(s0)
    802015d8:	0017879b          	addiw	a5,a5,1
    802015dc:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    802015e0:	fe842783          	lw	a5,-24(s0)
    802015e4:	fcf42e23          	sw	a5,-36(s0)
    802015e8:	0280006f          	j	80201610 <print_dec_int+0x278>
        putch('0');
    802015ec:	fa843783          	ld	a5,-88(s0)
    802015f0:	03000513          	li	a0,48
    802015f4:	000780e7          	jalr	a5
        ++written;
    802015f8:	fe442783          	lw	a5,-28(s0)
    802015fc:	0017879b          	addiw	a5,a5,1
    80201600:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80201604:	fdc42783          	lw	a5,-36(s0)
    80201608:	0017879b          	addiw	a5,a5,1
    8020160c:	fcf42e23          	sw	a5,-36(s0)
    80201610:	f9043783          	ld	a5,-112(s0)
    80201614:	00c7a703          	lw	a4,12(a5)
    80201618:	fd744783          	lbu	a5,-41(s0)
    8020161c:	0007879b          	sext.w	a5,a5
    80201620:	40f707bb          	subw	a5,a4,a5
    80201624:	0007871b          	sext.w	a4,a5
    80201628:	fdc42783          	lw	a5,-36(s0)
    8020162c:	0007879b          	sext.w	a5,a5
    80201630:	fae7cee3          	blt	a5,a4,802015ec <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
    80201634:	fe842783          	lw	a5,-24(s0)
    80201638:	fff7879b          	addiw	a5,a5,-1
    8020163c:	fcf42c23          	sw	a5,-40(s0)
    80201640:	03c0006f          	j	8020167c <print_dec_int+0x2e4>
        putch(buf[i]);
    80201644:	fd842783          	lw	a5,-40(s0)
    80201648:	ff078793          	addi	a5,a5,-16
    8020164c:	008787b3          	add	a5,a5,s0
    80201650:	fc87c783          	lbu	a5,-56(a5)
    80201654:	0007871b          	sext.w	a4,a5
    80201658:	fa843783          	ld	a5,-88(s0)
    8020165c:	00070513          	mv	a0,a4
    80201660:	000780e7          	jalr	a5
        ++written;
    80201664:	fe442783          	lw	a5,-28(s0)
    80201668:	0017879b          	addiw	a5,a5,1
    8020166c:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
    80201670:	fd842783          	lw	a5,-40(s0)
    80201674:	fff7879b          	addiw	a5,a5,-1
    80201678:	fcf42c23          	sw	a5,-40(s0)
    8020167c:	fd842783          	lw	a5,-40(s0)
    80201680:	0007879b          	sext.w	a5,a5
    80201684:	fc07d0e3          	bgez	a5,80201644 <print_dec_int+0x2ac>
    }

    return written;
    80201688:	fe442783          	lw	a5,-28(s0)
}
    8020168c:	00078513          	mv	a0,a5
    80201690:	06813083          	ld	ra,104(sp)
    80201694:	06013403          	ld	s0,96(sp)
    80201698:	07010113          	addi	sp,sp,112
    8020169c:	00008067          	ret

00000000802016a0 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
    802016a0:	f4010113          	addi	sp,sp,-192
    802016a4:	0a113c23          	sd	ra,184(sp)
    802016a8:	0a813823          	sd	s0,176(sp)
    802016ac:	0c010413          	addi	s0,sp,192
    802016b0:	f4a43c23          	sd	a0,-168(s0)
    802016b4:	f4b43823          	sd	a1,-176(s0)
    802016b8:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
    802016bc:	f8043023          	sd	zero,-128(s0)
    802016c0:	f8043423          	sd	zero,-120(s0)

    int written = 0;
    802016c4:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
    802016c8:	7a40006f          	j	80201e6c <vprintfmt+0x7cc>
        if (flags.in_format) {
    802016cc:	f8044783          	lbu	a5,-128(s0)
    802016d0:	72078e63          	beqz	a5,80201e0c <vprintfmt+0x76c>
            if (*fmt == '#') {
    802016d4:	f5043783          	ld	a5,-176(s0)
    802016d8:	0007c783          	lbu	a5,0(a5)
    802016dc:	00078713          	mv	a4,a5
    802016e0:	02300793          	li	a5,35
    802016e4:	00f71863          	bne	a4,a5,802016f4 <vprintfmt+0x54>
                flags.sharpflag = true;
    802016e8:	00100793          	li	a5,1
    802016ec:	f8f40123          	sb	a5,-126(s0)
    802016f0:	7700006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
    802016f4:	f5043783          	ld	a5,-176(s0)
    802016f8:	0007c783          	lbu	a5,0(a5)
    802016fc:	00078713          	mv	a4,a5
    80201700:	03000793          	li	a5,48
    80201704:	00f71863          	bne	a4,a5,80201714 <vprintfmt+0x74>
                flags.zeroflag = true;
    80201708:	00100793          	li	a5,1
    8020170c:	f8f401a3          	sb	a5,-125(s0)
    80201710:	7500006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
    80201714:	f5043783          	ld	a5,-176(s0)
    80201718:	0007c783          	lbu	a5,0(a5)
    8020171c:	00078713          	mv	a4,a5
    80201720:	06c00793          	li	a5,108
    80201724:	04f70063          	beq	a4,a5,80201764 <vprintfmt+0xc4>
    80201728:	f5043783          	ld	a5,-176(s0)
    8020172c:	0007c783          	lbu	a5,0(a5)
    80201730:	00078713          	mv	a4,a5
    80201734:	07a00793          	li	a5,122
    80201738:	02f70663          	beq	a4,a5,80201764 <vprintfmt+0xc4>
    8020173c:	f5043783          	ld	a5,-176(s0)
    80201740:	0007c783          	lbu	a5,0(a5)
    80201744:	00078713          	mv	a4,a5
    80201748:	07400793          	li	a5,116
    8020174c:	00f70c63          	beq	a4,a5,80201764 <vprintfmt+0xc4>
    80201750:	f5043783          	ld	a5,-176(s0)
    80201754:	0007c783          	lbu	a5,0(a5)
    80201758:	00078713          	mv	a4,a5
    8020175c:	06a00793          	li	a5,106
    80201760:	00f71863          	bne	a4,a5,80201770 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
    80201764:	00100793          	li	a5,1
    80201768:	f8f400a3          	sb	a5,-127(s0)
    8020176c:	6f40006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
    80201770:	f5043783          	ld	a5,-176(s0)
    80201774:	0007c783          	lbu	a5,0(a5)
    80201778:	00078713          	mv	a4,a5
    8020177c:	02b00793          	li	a5,43
    80201780:	00f71863          	bne	a4,a5,80201790 <vprintfmt+0xf0>
                flags.sign = true;
    80201784:	00100793          	li	a5,1
    80201788:	f8f402a3          	sb	a5,-123(s0)
    8020178c:	6d40006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
    80201790:	f5043783          	ld	a5,-176(s0)
    80201794:	0007c783          	lbu	a5,0(a5)
    80201798:	00078713          	mv	a4,a5
    8020179c:	02000793          	li	a5,32
    802017a0:	00f71863          	bne	a4,a5,802017b0 <vprintfmt+0x110>
                flags.spaceflag = true;
    802017a4:	00100793          	li	a5,1
    802017a8:	f8f40223          	sb	a5,-124(s0)
    802017ac:	6b40006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
    802017b0:	f5043783          	ld	a5,-176(s0)
    802017b4:	0007c783          	lbu	a5,0(a5)
    802017b8:	00078713          	mv	a4,a5
    802017bc:	02a00793          	li	a5,42
    802017c0:	00f71e63          	bne	a4,a5,802017dc <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
    802017c4:	f4843783          	ld	a5,-184(s0)
    802017c8:	00878713          	addi	a4,a5,8
    802017cc:	f4e43423          	sd	a4,-184(s0)
    802017d0:	0007a783          	lw	a5,0(a5)
    802017d4:	f8f42423          	sw	a5,-120(s0)
    802017d8:	6880006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
    802017dc:	f5043783          	ld	a5,-176(s0)
    802017e0:	0007c783          	lbu	a5,0(a5)
    802017e4:	00078713          	mv	a4,a5
    802017e8:	03000793          	li	a5,48
    802017ec:	04e7f663          	bgeu	a5,a4,80201838 <vprintfmt+0x198>
    802017f0:	f5043783          	ld	a5,-176(s0)
    802017f4:	0007c783          	lbu	a5,0(a5)
    802017f8:	00078713          	mv	a4,a5
    802017fc:	03900793          	li	a5,57
    80201800:	02e7ec63          	bltu	a5,a4,80201838 <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
    80201804:	f5043783          	ld	a5,-176(s0)
    80201808:	f5040713          	addi	a4,s0,-176
    8020180c:	00a00613          	li	a2,10
    80201810:	00070593          	mv	a1,a4
    80201814:	00078513          	mv	a0,a5
    80201818:	88dff0ef          	jal	802010a4 <strtol>
    8020181c:	00050793          	mv	a5,a0
    80201820:	0007879b          	sext.w	a5,a5
    80201824:	f8f42423          	sw	a5,-120(s0)
                fmt--;
    80201828:	f5043783          	ld	a5,-176(s0)
    8020182c:	fff78793          	addi	a5,a5,-1
    80201830:	f4f43823          	sd	a5,-176(s0)
    80201834:	62c0006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
    80201838:	f5043783          	ld	a5,-176(s0)
    8020183c:	0007c783          	lbu	a5,0(a5)
    80201840:	00078713          	mv	a4,a5
    80201844:	02e00793          	li	a5,46
    80201848:	06f71863          	bne	a4,a5,802018b8 <vprintfmt+0x218>
                fmt++;
    8020184c:	f5043783          	ld	a5,-176(s0)
    80201850:	00178793          	addi	a5,a5,1
    80201854:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
    80201858:	f5043783          	ld	a5,-176(s0)
    8020185c:	0007c783          	lbu	a5,0(a5)
    80201860:	00078713          	mv	a4,a5
    80201864:	02a00793          	li	a5,42
    80201868:	00f71e63          	bne	a4,a5,80201884 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
    8020186c:	f4843783          	ld	a5,-184(s0)
    80201870:	00878713          	addi	a4,a5,8
    80201874:	f4e43423          	sd	a4,-184(s0)
    80201878:	0007a783          	lw	a5,0(a5)
    8020187c:	f8f42623          	sw	a5,-116(s0)
    80201880:	5e00006f          	j	80201e60 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
    80201884:	f5043783          	ld	a5,-176(s0)
    80201888:	f5040713          	addi	a4,s0,-176
    8020188c:	00a00613          	li	a2,10
    80201890:	00070593          	mv	a1,a4
    80201894:	00078513          	mv	a0,a5
    80201898:	80dff0ef          	jal	802010a4 <strtol>
    8020189c:	00050793          	mv	a5,a0
    802018a0:	0007879b          	sext.w	a5,a5
    802018a4:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
    802018a8:	f5043783          	ld	a5,-176(s0)
    802018ac:	fff78793          	addi	a5,a5,-1
    802018b0:	f4f43823          	sd	a5,-176(s0)
    802018b4:	5ac0006f          	j	80201e60 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    802018b8:	f5043783          	ld	a5,-176(s0)
    802018bc:	0007c783          	lbu	a5,0(a5)
    802018c0:	00078713          	mv	a4,a5
    802018c4:	07800793          	li	a5,120
    802018c8:	02f70663          	beq	a4,a5,802018f4 <vprintfmt+0x254>
    802018cc:	f5043783          	ld	a5,-176(s0)
    802018d0:	0007c783          	lbu	a5,0(a5)
    802018d4:	00078713          	mv	a4,a5
    802018d8:	05800793          	li	a5,88
    802018dc:	00f70c63          	beq	a4,a5,802018f4 <vprintfmt+0x254>
    802018e0:	f5043783          	ld	a5,-176(s0)
    802018e4:	0007c783          	lbu	a5,0(a5)
    802018e8:	00078713          	mv	a4,a5
    802018ec:	07000793          	li	a5,112
    802018f0:	30f71263          	bne	a4,a5,80201bf4 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
    802018f4:	f5043783          	ld	a5,-176(s0)
    802018f8:	0007c783          	lbu	a5,0(a5)
    802018fc:	00078713          	mv	a4,a5
    80201900:	07000793          	li	a5,112
    80201904:	00f70663          	beq	a4,a5,80201910 <vprintfmt+0x270>
    80201908:	f8144783          	lbu	a5,-127(s0)
    8020190c:	00078663          	beqz	a5,80201918 <vprintfmt+0x278>
    80201910:	00100793          	li	a5,1
    80201914:	0080006f          	j	8020191c <vprintfmt+0x27c>
    80201918:	00000793          	li	a5,0
    8020191c:	faf403a3          	sb	a5,-89(s0)
    80201920:	fa744783          	lbu	a5,-89(s0)
    80201924:	0017f793          	andi	a5,a5,1
    80201928:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
    8020192c:	fa744783          	lbu	a5,-89(s0)
    80201930:	0ff7f793          	zext.b	a5,a5
    80201934:	00078c63          	beqz	a5,8020194c <vprintfmt+0x2ac>
    80201938:	f4843783          	ld	a5,-184(s0)
    8020193c:	00878713          	addi	a4,a5,8
    80201940:	f4e43423          	sd	a4,-184(s0)
    80201944:	0007b783          	ld	a5,0(a5)
    80201948:	01c0006f          	j	80201964 <vprintfmt+0x2c4>
    8020194c:	f4843783          	ld	a5,-184(s0)
    80201950:	00878713          	addi	a4,a5,8
    80201954:	f4e43423          	sd	a4,-184(s0)
    80201958:	0007a783          	lw	a5,0(a5)
    8020195c:	02079793          	slli	a5,a5,0x20
    80201960:	0207d793          	srli	a5,a5,0x20
    80201964:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
    80201968:	f8c42783          	lw	a5,-116(s0)
    8020196c:	02079463          	bnez	a5,80201994 <vprintfmt+0x2f4>
    80201970:	fe043783          	ld	a5,-32(s0)
    80201974:	02079063          	bnez	a5,80201994 <vprintfmt+0x2f4>
    80201978:	f5043783          	ld	a5,-176(s0)
    8020197c:	0007c783          	lbu	a5,0(a5)
    80201980:	00078713          	mv	a4,a5
    80201984:	07000793          	li	a5,112
    80201988:	00f70663          	beq	a4,a5,80201994 <vprintfmt+0x2f4>
                    flags.in_format = false;
    8020198c:	f8040023          	sb	zero,-128(s0)
    80201990:	4d00006f          	j	80201e60 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
    80201994:	f5043783          	ld	a5,-176(s0)
    80201998:	0007c783          	lbu	a5,0(a5)
    8020199c:	00078713          	mv	a4,a5
    802019a0:	07000793          	li	a5,112
    802019a4:	00f70a63          	beq	a4,a5,802019b8 <vprintfmt+0x318>
    802019a8:	f8244783          	lbu	a5,-126(s0)
    802019ac:	00078a63          	beqz	a5,802019c0 <vprintfmt+0x320>
    802019b0:	fe043783          	ld	a5,-32(s0)
    802019b4:	00078663          	beqz	a5,802019c0 <vprintfmt+0x320>
    802019b8:	00100793          	li	a5,1
    802019bc:	0080006f          	j	802019c4 <vprintfmt+0x324>
    802019c0:	00000793          	li	a5,0
    802019c4:	faf40323          	sb	a5,-90(s0)
    802019c8:	fa644783          	lbu	a5,-90(s0)
    802019cc:	0017f793          	andi	a5,a5,1
    802019d0:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
    802019d4:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
    802019d8:	f5043783          	ld	a5,-176(s0)
    802019dc:	0007c783          	lbu	a5,0(a5)
    802019e0:	00078713          	mv	a4,a5
    802019e4:	05800793          	li	a5,88
    802019e8:	00f71863          	bne	a4,a5,802019f8 <vprintfmt+0x358>
    802019ec:	00002797          	auipc	a5,0x2
    802019f0:	80c78793          	addi	a5,a5,-2036 # 802031f8 <upperxdigits.1>
    802019f4:	00c0006f          	j	80201a00 <vprintfmt+0x360>
    802019f8:	00002797          	auipc	a5,0x2
    802019fc:	81878793          	addi	a5,a5,-2024 # 80203210 <lowerxdigits.0>
    80201a00:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
    80201a04:	fe043783          	ld	a5,-32(s0)
    80201a08:	00f7f793          	andi	a5,a5,15
    80201a0c:	f9843703          	ld	a4,-104(s0)
    80201a10:	00f70733          	add	a4,a4,a5
    80201a14:	fdc42783          	lw	a5,-36(s0)
    80201a18:	0017869b          	addiw	a3,a5,1
    80201a1c:	fcd42e23          	sw	a3,-36(s0)
    80201a20:	00074703          	lbu	a4,0(a4)
    80201a24:	ff078793          	addi	a5,a5,-16
    80201a28:	008787b3          	add	a5,a5,s0
    80201a2c:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
    80201a30:	fe043783          	ld	a5,-32(s0)
    80201a34:	0047d793          	srli	a5,a5,0x4
    80201a38:	fef43023          	sd	a5,-32(s0)
                } while (num);
    80201a3c:	fe043783          	ld	a5,-32(s0)
    80201a40:	fc0792e3          	bnez	a5,80201a04 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
    80201a44:	f8c42783          	lw	a5,-116(s0)
    80201a48:	00078713          	mv	a4,a5
    80201a4c:	fff00793          	li	a5,-1
    80201a50:	02f71663          	bne	a4,a5,80201a7c <vprintfmt+0x3dc>
    80201a54:	f8344783          	lbu	a5,-125(s0)
    80201a58:	02078263          	beqz	a5,80201a7c <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
    80201a5c:	f8842703          	lw	a4,-120(s0)
    80201a60:	fa644783          	lbu	a5,-90(s0)
    80201a64:	0007879b          	sext.w	a5,a5
    80201a68:	0017979b          	slliw	a5,a5,0x1
    80201a6c:	0007879b          	sext.w	a5,a5
    80201a70:	40f707bb          	subw	a5,a4,a5
    80201a74:	0007879b          	sext.w	a5,a5
    80201a78:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201a7c:	f8842703          	lw	a4,-120(s0)
    80201a80:	fa644783          	lbu	a5,-90(s0)
    80201a84:	0007879b          	sext.w	a5,a5
    80201a88:	0017979b          	slliw	a5,a5,0x1
    80201a8c:	0007879b          	sext.w	a5,a5
    80201a90:	40f707bb          	subw	a5,a4,a5
    80201a94:	0007871b          	sext.w	a4,a5
    80201a98:	fdc42783          	lw	a5,-36(s0)
    80201a9c:	f8f42a23          	sw	a5,-108(s0)
    80201aa0:	f8c42783          	lw	a5,-116(s0)
    80201aa4:	f8f42823          	sw	a5,-112(s0)
    80201aa8:	f9442783          	lw	a5,-108(s0)
    80201aac:	00078593          	mv	a1,a5
    80201ab0:	f9042783          	lw	a5,-112(s0)
    80201ab4:	00078613          	mv	a2,a5
    80201ab8:	0006069b          	sext.w	a3,a2
    80201abc:	0005879b          	sext.w	a5,a1
    80201ac0:	00f6d463          	bge	a3,a5,80201ac8 <vprintfmt+0x428>
    80201ac4:	00058613          	mv	a2,a1
    80201ac8:	0006079b          	sext.w	a5,a2
    80201acc:	40f707bb          	subw	a5,a4,a5
    80201ad0:	fcf42c23          	sw	a5,-40(s0)
    80201ad4:	0280006f          	j	80201afc <vprintfmt+0x45c>
                    putch(' ');
    80201ad8:	f5843783          	ld	a5,-168(s0)
    80201adc:	02000513          	li	a0,32
    80201ae0:	000780e7          	jalr	a5
                    ++written;
    80201ae4:	fec42783          	lw	a5,-20(s0)
    80201ae8:	0017879b          	addiw	a5,a5,1
    80201aec:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201af0:	fd842783          	lw	a5,-40(s0)
    80201af4:	fff7879b          	addiw	a5,a5,-1
    80201af8:	fcf42c23          	sw	a5,-40(s0)
    80201afc:	fd842783          	lw	a5,-40(s0)
    80201b00:	0007879b          	sext.w	a5,a5
    80201b04:	fcf04ae3          	bgtz	a5,80201ad8 <vprintfmt+0x438>
                }

                if (prefix) {
    80201b08:	fa644783          	lbu	a5,-90(s0)
    80201b0c:	0ff7f793          	zext.b	a5,a5
    80201b10:	04078463          	beqz	a5,80201b58 <vprintfmt+0x4b8>
                    putch('0');
    80201b14:	f5843783          	ld	a5,-168(s0)
    80201b18:	03000513          	li	a0,48
    80201b1c:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
    80201b20:	f5043783          	ld	a5,-176(s0)
    80201b24:	0007c783          	lbu	a5,0(a5)
    80201b28:	00078713          	mv	a4,a5
    80201b2c:	05800793          	li	a5,88
    80201b30:	00f71663          	bne	a4,a5,80201b3c <vprintfmt+0x49c>
    80201b34:	05800793          	li	a5,88
    80201b38:	0080006f          	j	80201b40 <vprintfmt+0x4a0>
    80201b3c:	07800793          	li	a5,120
    80201b40:	f5843703          	ld	a4,-168(s0)
    80201b44:	00078513          	mv	a0,a5
    80201b48:	000700e7          	jalr	a4
                    written += 2;
    80201b4c:	fec42783          	lw	a5,-20(s0)
    80201b50:	0027879b          	addiw	a5,a5,2
    80201b54:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
    80201b58:	fdc42783          	lw	a5,-36(s0)
    80201b5c:	fcf42a23          	sw	a5,-44(s0)
    80201b60:	0280006f          	j	80201b88 <vprintfmt+0x4e8>
                    putch('0');
    80201b64:	f5843783          	ld	a5,-168(s0)
    80201b68:	03000513          	li	a0,48
    80201b6c:	000780e7          	jalr	a5
                    ++written;
    80201b70:	fec42783          	lw	a5,-20(s0)
    80201b74:	0017879b          	addiw	a5,a5,1
    80201b78:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
    80201b7c:	fd442783          	lw	a5,-44(s0)
    80201b80:	0017879b          	addiw	a5,a5,1
    80201b84:	fcf42a23          	sw	a5,-44(s0)
    80201b88:	f8c42703          	lw	a4,-116(s0)
    80201b8c:	fd442783          	lw	a5,-44(s0)
    80201b90:	0007879b          	sext.w	a5,a5
    80201b94:	fce7c8e3          	blt	a5,a4,80201b64 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
    80201b98:	fdc42783          	lw	a5,-36(s0)
    80201b9c:	fff7879b          	addiw	a5,a5,-1
    80201ba0:	fcf42823          	sw	a5,-48(s0)
    80201ba4:	03c0006f          	j	80201be0 <vprintfmt+0x540>
                    putch(buf[i]);
    80201ba8:	fd042783          	lw	a5,-48(s0)
    80201bac:	ff078793          	addi	a5,a5,-16
    80201bb0:	008787b3          	add	a5,a5,s0
    80201bb4:	f807c783          	lbu	a5,-128(a5)
    80201bb8:	0007871b          	sext.w	a4,a5
    80201bbc:	f5843783          	ld	a5,-168(s0)
    80201bc0:	00070513          	mv	a0,a4
    80201bc4:	000780e7          	jalr	a5
                    ++written;
    80201bc8:	fec42783          	lw	a5,-20(s0)
    80201bcc:	0017879b          	addiw	a5,a5,1
    80201bd0:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
    80201bd4:	fd042783          	lw	a5,-48(s0)
    80201bd8:	fff7879b          	addiw	a5,a5,-1
    80201bdc:	fcf42823          	sw	a5,-48(s0)
    80201be0:	fd042783          	lw	a5,-48(s0)
    80201be4:	0007879b          	sext.w	a5,a5
    80201be8:	fc07d0e3          	bgez	a5,80201ba8 <vprintfmt+0x508>
                }

                flags.in_format = false;
    80201bec:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    80201bf0:	2700006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201bf4:	f5043783          	ld	a5,-176(s0)
    80201bf8:	0007c783          	lbu	a5,0(a5)
    80201bfc:	00078713          	mv	a4,a5
    80201c00:	06400793          	li	a5,100
    80201c04:	02f70663          	beq	a4,a5,80201c30 <vprintfmt+0x590>
    80201c08:	f5043783          	ld	a5,-176(s0)
    80201c0c:	0007c783          	lbu	a5,0(a5)
    80201c10:	00078713          	mv	a4,a5
    80201c14:	06900793          	li	a5,105
    80201c18:	00f70c63          	beq	a4,a5,80201c30 <vprintfmt+0x590>
    80201c1c:	f5043783          	ld	a5,-176(s0)
    80201c20:	0007c783          	lbu	a5,0(a5)
    80201c24:	00078713          	mv	a4,a5
    80201c28:	07500793          	li	a5,117
    80201c2c:	08f71063          	bne	a4,a5,80201cac <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
    80201c30:	f8144783          	lbu	a5,-127(s0)
    80201c34:	00078c63          	beqz	a5,80201c4c <vprintfmt+0x5ac>
    80201c38:	f4843783          	ld	a5,-184(s0)
    80201c3c:	00878713          	addi	a4,a5,8
    80201c40:	f4e43423          	sd	a4,-184(s0)
    80201c44:	0007b783          	ld	a5,0(a5)
    80201c48:	0140006f          	j	80201c5c <vprintfmt+0x5bc>
    80201c4c:	f4843783          	ld	a5,-184(s0)
    80201c50:	00878713          	addi	a4,a5,8
    80201c54:	f4e43423          	sd	a4,-184(s0)
    80201c58:	0007a783          	lw	a5,0(a5)
    80201c5c:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
    80201c60:	fa843583          	ld	a1,-88(s0)
    80201c64:	f5043783          	ld	a5,-176(s0)
    80201c68:	0007c783          	lbu	a5,0(a5)
    80201c6c:	0007871b          	sext.w	a4,a5
    80201c70:	07500793          	li	a5,117
    80201c74:	40f707b3          	sub	a5,a4,a5
    80201c78:	00f037b3          	snez	a5,a5
    80201c7c:	0ff7f793          	zext.b	a5,a5
    80201c80:	f8040713          	addi	a4,s0,-128
    80201c84:	00070693          	mv	a3,a4
    80201c88:	00078613          	mv	a2,a5
    80201c8c:	f5843503          	ld	a0,-168(s0)
    80201c90:	f08ff0ef          	jal	80201398 <print_dec_int>
    80201c94:	00050793          	mv	a5,a0
    80201c98:	fec42703          	lw	a4,-20(s0)
    80201c9c:	00f707bb          	addw	a5,a4,a5
    80201ca0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201ca4:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201ca8:	1b80006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
    80201cac:	f5043783          	ld	a5,-176(s0)
    80201cb0:	0007c783          	lbu	a5,0(a5)
    80201cb4:	00078713          	mv	a4,a5
    80201cb8:	06e00793          	li	a5,110
    80201cbc:	04f71c63          	bne	a4,a5,80201d14 <vprintfmt+0x674>
                if (flags.longflag) {
    80201cc0:	f8144783          	lbu	a5,-127(s0)
    80201cc4:	02078463          	beqz	a5,80201cec <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
    80201cc8:	f4843783          	ld	a5,-184(s0)
    80201ccc:	00878713          	addi	a4,a5,8
    80201cd0:	f4e43423          	sd	a4,-184(s0)
    80201cd4:	0007b783          	ld	a5,0(a5)
    80201cd8:	faf43823          	sd	a5,-80(s0)
                    *n = written;
    80201cdc:	fec42703          	lw	a4,-20(s0)
    80201ce0:	fb043783          	ld	a5,-80(s0)
    80201ce4:	00e7b023          	sd	a4,0(a5)
    80201ce8:	0240006f          	j	80201d0c <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
    80201cec:	f4843783          	ld	a5,-184(s0)
    80201cf0:	00878713          	addi	a4,a5,8
    80201cf4:	f4e43423          	sd	a4,-184(s0)
    80201cf8:	0007b783          	ld	a5,0(a5)
    80201cfc:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
    80201d00:	fb843783          	ld	a5,-72(s0)
    80201d04:	fec42703          	lw	a4,-20(s0)
    80201d08:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
    80201d0c:	f8040023          	sb	zero,-128(s0)
    80201d10:	1500006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
    80201d14:	f5043783          	ld	a5,-176(s0)
    80201d18:	0007c783          	lbu	a5,0(a5)
    80201d1c:	00078713          	mv	a4,a5
    80201d20:	07300793          	li	a5,115
    80201d24:	02f71e63          	bne	a4,a5,80201d60 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
    80201d28:	f4843783          	ld	a5,-184(s0)
    80201d2c:	00878713          	addi	a4,a5,8
    80201d30:	f4e43423          	sd	a4,-184(s0)
    80201d34:	0007b783          	ld	a5,0(a5)
    80201d38:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
    80201d3c:	fc043583          	ld	a1,-64(s0)
    80201d40:	f5843503          	ld	a0,-168(s0)
    80201d44:	dccff0ef          	jal	80201310 <puts_wo_nl>
    80201d48:	00050793          	mv	a5,a0
    80201d4c:	fec42703          	lw	a4,-20(s0)
    80201d50:	00f707bb          	addw	a5,a4,a5
    80201d54:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201d58:	f8040023          	sb	zero,-128(s0)
    80201d5c:	1040006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
    80201d60:	f5043783          	ld	a5,-176(s0)
    80201d64:	0007c783          	lbu	a5,0(a5)
    80201d68:	00078713          	mv	a4,a5
    80201d6c:	06300793          	li	a5,99
    80201d70:	02f71e63          	bne	a4,a5,80201dac <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
    80201d74:	f4843783          	ld	a5,-184(s0)
    80201d78:	00878713          	addi	a4,a5,8
    80201d7c:	f4e43423          	sd	a4,-184(s0)
    80201d80:	0007a783          	lw	a5,0(a5)
    80201d84:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
    80201d88:	fcc42703          	lw	a4,-52(s0)
    80201d8c:	f5843783          	ld	a5,-168(s0)
    80201d90:	00070513          	mv	a0,a4
    80201d94:	000780e7          	jalr	a5
                ++written;
    80201d98:	fec42783          	lw	a5,-20(s0)
    80201d9c:	0017879b          	addiw	a5,a5,1
    80201da0:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201da4:	f8040023          	sb	zero,-128(s0)
    80201da8:	0b80006f          	j	80201e60 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
    80201dac:	f5043783          	ld	a5,-176(s0)
    80201db0:	0007c783          	lbu	a5,0(a5)
    80201db4:	00078713          	mv	a4,a5
    80201db8:	02500793          	li	a5,37
    80201dbc:	02f71263          	bne	a4,a5,80201de0 <vprintfmt+0x740>
                putch('%');
    80201dc0:	f5843783          	ld	a5,-168(s0)
    80201dc4:	02500513          	li	a0,37
    80201dc8:	000780e7          	jalr	a5
                ++written;
    80201dcc:	fec42783          	lw	a5,-20(s0)
    80201dd0:	0017879b          	addiw	a5,a5,1
    80201dd4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201dd8:	f8040023          	sb	zero,-128(s0)
    80201ddc:	0840006f          	j	80201e60 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
    80201de0:	f5043783          	ld	a5,-176(s0)
    80201de4:	0007c783          	lbu	a5,0(a5)
    80201de8:	0007871b          	sext.w	a4,a5
    80201dec:	f5843783          	ld	a5,-168(s0)
    80201df0:	00070513          	mv	a0,a4
    80201df4:	000780e7          	jalr	a5
                ++written;
    80201df8:	fec42783          	lw	a5,-20(s0)
    80201dfc:	0017879b          	addiw	a5,a5,1
    80201e00:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201e04:	f8040023          	sb	zero,-128(s0)
    80201e08:	0580006f          	j	80201e60 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
    80201e0c:	f5043783          	ld	a5,-176(s0)
    80201e10:	0007c783          	lbu	a5,0(a5)
    80201e14:	00078713          	mv	a4,a5
    80201e18:	02500793          	li	a5,37
    80201e1c:	02f71063          	bne	a4,a5,80201e3c <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
    80201e20:	f8043023          	sd	zero,-128(s0)
    80201e24:	f8043423          	sd	zero,-120(s0)
    80201e28:	00100793          	li	a5,1
    80201e2c:	f8f40023          	sb	a5,-128(s0)
    80201e30:	fff00793          	li	a5,-1
    80201e34:	f8f42623          	sw	a5,-116(s0)
    80201e38:	0280006f          	j	80201e60 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
    80201e3c:	f5043783          	ld	a5,-176(s0)
    80201e40:	0007c783          	lbu	a5,0(a5)
    80201e44:	0007871b          	sext.w	a4,a5
    80201e48:	f5843783          	ld	a5,-168(s0)
    80201e4c:	00070513          	mv	a0,a4
    80201e50:	000780e7          	jalr	a5
            ++written;
    80201e54:	fec42783          	lw	a5,-20(s0)
    80201e58:	0017879b          	addiw	a5,a5,1
    80201e5c:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
    80201e60:	f5043783          	ld	a5,-176(s0)
    80201e64:	00178793          	addi	a5,a5,1
    80201e68:	f4f43823          	sd	a5,-176(s0)
    80201e6c:	f5043783          	ld	a5,-176(s0)
    80201e70:	0007c783          	lbu	a5,0(a5)
    80201e74:	84079ce3          	bnez	a5,802016cc <vprintfmt+0x2c>
        }
    }

    return written;
    80201e78:	fec42783          	lw	a5,-20(s0)
}
    80201e7c:	00078513          	mv	a0,a5
    80201e80:	0b813083          	ld	ra,184(sp)
    80201e84:	0b013403          	ld	s0,176(sp)
    80201e88:	0c010113          	addi	sp,sp,192
    80201e8c:	00008067          	ret

0000000080201e90 <printk>:

int printk(const char* s, ...) {
    80201e90:	f9010113          	addi	sp,sp,-112
    80201e94:	02113423          	sd	ra,40(sp)
    80201e98:	02813023          	sd	s0,32(sp)
    80201e9c:	03010413          	addi	s0,sp,48
    80201ea0:	fca43c23          	sd	a0,-40(s0)
    80201ea4:	00b43423          	sd	a1,8(s0)
    80201ea8:	00c43823          	sd	a2,16(s0)
    80201eac:	00d43c23          	sd	a3,24(s0)
    80201eb0:	02e43023          	sd	a4,32(s0)
    80201eb4:	02f43423          	sd	a5,40(s0)
    80201eb8:	03043823          	sd	a6,48(s0)
    80201ebc:	03143c23          	sd	a7,56(s0)
    int res = 0;
    80201ec0:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
    80201ec4:	04040793          	addi	a5,s0,64
    80201ec8:	fcf43823          	sd	a5,-48(s0)
    80201ecc:	fd043783          	ld	a5,-48(s0)
    80201ed0:	fc878793          	addi	a5,a5,-56
    80201ed4:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
    80201ed8:	fe043783          	ld	a5,-32(s0)
    80201edc:	00078613          	mv	a2,a5
    80201ee0:	fd843583          	ld	a1,-40(s0)
    80201ee4:	fffff517          	auipc	a0,0xfffff
    80201ee8:	11850513          	addi	a0,a0,280 # 80200ffc <putc>
    80201eec:	fb4ff0ef          	jal	802016a0 <vprintfmt>
    80201ef0:	00050793          	mv	a5,a0
    80201ef4:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
    80201ef8:	fec42783          	lw	a5,-20(s0)
}
    80201efc:	00078513          	mv	a0,a5
    80201f00:	02813083          	ld	ra,40(sp)
    80201f04:	02013403          	ld	s0,32(sp)
    80201f08:	07010113          	addi	sp,sp,112
    80201f0c:	00008067          	ret

0000000080201f10 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
    80201f10:	fe010113          	addi	sp,sp,-32
    80201f14:	00813c23          	sd	s0,24(sp)
    80201f18:	02010413          	addi	s0,sp,32
    80201f1c:	00050793          	mv	a5,a0
    80201f20:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
    80201f24:	fec42783          	lw	a5,-20(s0)
    80201f28:	fff7879b          	addiw	a5,a5,-1
    80201f2c:	0007879b          	sext.w	a5,a5
    80201f30:	02079713          	slli	a4,a5,0x20
    80201f34:	02075713          	srli	a4,a4,0x20
    80201f38:	00004797          	auipc	a5,0x4
    80201f3c:	1e078793          	addi	a5,a5,480 # 80206118 <seed>
    80201f40:	00e7b023          	sd	a4,0(a5)
}
    80201f44:	00000013          	nop
    80201f48:	01813403          	ld	s0,24(sp)
    80201f4c:	02010113          	addi	sp,sp,32
    80201f50:	00008067          	ret

0000000080201f54 <rand>:

int rand(void) {
    80201f54:	ff010113          	addi	sp,sp,-16
    80201f58:	00813423          	sd	s0,8(sp)
    80201f5c:	01010413          	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
    80201f60:	00004797          	auipc	a5,0x4
    80201f64:	1b878793          	addi	a5,a5,440 # 80206118 <seed>
    80201f68:	0007b703          	ld	a4,0(a5)
    80201f6c:	00001797          	auipc	a5,0x1
    80201f70:	2bc78793          	addi	a5,a5,700 # 80203228 <lowerxdigits.0+0x18>
    80201f74:	0007b783          	ld	a5,0(a5)
    80201f78:	02f707b3          	mul	a5,a4,a5
    80201f7c:	00178713          	addi	a4,a5,1
    80201f80:	00004797          	auipc	a5,0x4
    80201f84:	19878793          	addi	a5,a5,408 # 80206118 <seed>
    80201f88:	00e7b023          	sd	a4,0(a5)
    return seed >> 33;
    80201f8c:	00004797          	auipc	a5,0x4
    80201f90:	18c78793          	addi	a5,a5,396 # 80206118 <seed>
    80201f94:	0007b783          	ld	a5,0(a5)
    80201f98:	0217d793          	srli	a5,a5,0x21
    80201f9c:	0007879b          	sext.w	a5,a5
}
    80201fa0:	00078513          	mv	a0,a5
    80201fa4:	00813403          	ld	s0,8(sp)
    80201fa8:	01010113          	addi	sp,sp,16
    80201fac:	00008067          	ret

0000000080201fb0 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
    80201fb0:	fc010113          	addi	sp,sp,-64
    80201fb4:	02813c23          	sd	s0,56(sp)
    80201fb8:	04010413          	addi	s0,sp,64
    80201fbc:	fca43c23          	sd	a0,-40(s0)
    80201fc0:	00058793          	mv	a5,a1
    80201fc4:	fcc43423          	sd	a2,-56(s0)
    80201fc8:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
    80201fcc:	fd843783          	ld	a5,-40(s0)
    80201fd0:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
    80201fd4:	fe043423          	sd	zero,-24(s0)
    80201fd8:	0280006f          	j	80202000 <memset+0x50>
        s[i] = c;
    80201fdc:	fe043703          	ld	a4,-32(s0)
    80201fe0:	fe843783          	ld	a5,-24(s0)
    80201fe4:	00f707b3          	add	a5,a4,a5
    80201fe8:	fd442703          	lw	a4,-44(s0)
    80201fec:	0ff77713          	zext.b	a4,a4
    80201ff0:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
    80201ff4:	fe843783          	ld	a5,-24(s0)
    80201ff8:	00178793          	addi	a5,a5,1
    80201ffc:	fef43423          	sd	a5,-24(s0)
    80202000:	fe843703          	ld	a4,-24(s0)
    80202004:	fc843783          	ld	a5,-56(s0)
    80202008:	fcf76ae3          	bltu	a4,a5,80201fdc <memset+0x2c>
    }
    return dest;
    8020200c:	fd843783          	ld	a5,-40(s0)
}
    80202010:	00078513          	mv	a0,a5
    80202014:	03813403          	ld	s0,56(sp)
    80202018:	04010113          	addi	sp,sp,64
    8020201c:	00008067          	ret
