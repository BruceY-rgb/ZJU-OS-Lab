
../../vmlinux：     文件格式 elf64-littleriscv


Disassembly of section .text:

0000000080200000 <_skernel>:
    # 表示链接器和其他文件都可以引用这个符号
    # 这是程序的入口函数
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top # 让栈指针指向栈顶
    80200000:	00003117          	auipc	sp,0x3
    80200004:	01013103          	ld	sp,16(sp) # 80203010 <_GLOBAL_OFFSET_TABLE_+0x8>
    andi sp, sp, -16 # 栈顶对齐
    80200008:	ff017113          	andi	sp,sp,-16

    # 设置stvec = _traps
    la t0, _traps
    8020000c:	00003297          	auipc	t0,0x3
    80200010:	00c2b283          	ld	t0,12(t0) # 80203018 <_GLOBAL_OFFSET_TABLE_+0x10>
    csrw stvec, t0
    80200014:	10529073          	csrw	stvec,t0

    # 开启时钟中断
    # SITE是sie的第五位
    li t0, 1<<5 # 0000 0001 -> 0001 0000
    80200018:	02000293          	li	t0,32
    csrs sie, t0
    8020001c:	1042a073          	csrs	sie,t0

    # 设置第一次时钟中断
    rdtime t1 # t1 = 当前时间
    80200020:	c0102373          	rdtime	t1
    # 设置一个时间间隔
    li t0, 10000000
    80200024:	009892b7          	lui	t0,0x989
    80200028:	6802829b          	addiw	t0,t0,1664 # 989680 <_skernel-0x7f876980>
    add t1, t1, t0
    8020002c:	00530333          	add	t1,t1,t0

    # 调用sbi_set_timer,开启时钟设置
    mv a0, t1
    80200030:	00030513          	mv	a0,t1
    call sbi_set_timer
    80200034:	384000ef          	jal	802003b8 <sbi_set_timer>

    # 开启S态下的中断响应
    li t0, 1<<1
    80200038:	00200293          	li	t0,2
    csrs sstatus, t0 # 按位或，只修改sstatus[SIE]
    8020003c:	1002a073          	csrs	sstatus,t0

    j start_kernel # 无条件跳转到内核启动函数start_kernel
    80200040:	6f80006f          	j	80200738 <start_kernel>

0000000080200044 <_traps>:
    .align 2
    .global _traps 
_traps:

    # 为保存寄存器预留栈空间
    addi sp, sp, -256
    80200044:	f0010113          	addi	sp,sp,-256
 
    # 保存32个寄存器的值和sepc的值到栈中
    # 无需保存x0，因为x0的值始终是0
    sd x1, 0(sp)
    80200048:	00113023          	sd	ra,0(sp)
    sd x3, 8(sp)
    8020004c:	00313423          	sd	gp,8(sp)
    sd x4, 16(sp)
    80200050:	00413823          	sd	tp,16(sp)
    sd x5, 24(sp)
    80200054:	00513c23          	sd	t0,24(sp)
    sd x6, 32(sp)
    80200058:	02613023          	sd	t1,32(sp)
    sd x7, 40(sp)
    8020005c:	02713423          	sd	t2,40(sp)
    sd x8, 48(sp)
    80200060:	02813823          	sd	s0,48(sp)
    sd x9, 56(sp)
    80200064:	02913c23          	sd	s1,56(sp)
    sd x10, 64(sp)
    80200068:	04a13023          	sd	a0,64(sp)
    sd x11, 72(sp)
    8020006c:	04b13423          	sd	a1,72(sp)
    sd x12, 80(sp)
    80200070:	04c13823          	sd	a2,80(sp)
    sd x13, 88(sp)
    80200074:	04d13c23          	sd	a3,88(sp)
    sd x14, 96(sp)
    80200078:	06e13023          	sd	a4,96(sp)
    sd x15, 104(sp)
    8020007c:	06f13423          	sd	a5,104(sp)
    sd x16, 112(sp)
    80200080:	07013823          	sd	a6,112(sp)
    sd x17, 120(sp)
    80200084:	07113c23          	sd	a7,120(sp)
    sd x18, 128(sp)
    80200088:	09213023          	sd	s2,128(sp)
    sd x19, 136(sp)
    8020008c:	09313423          	sd	s3,136(sp)
    sd x20, 144(sp)
    80200090:	09413823          	sd	s4,144(sp)
    sd x21, 152(sp)
    80200094:	09513c23          	sd	s5,152(sp)
    sd x22, 160(sp)
    80200098:	0b613023          	sd	s6,160(sp)
    sd x23, 168(sp)
    8020009c:	0b713423          	sd	s7,168(sp)
    sd x24, 176(sp)
    802000a0:	0b813823          	sd	s8,176(sp)
    sd x25, 184(sp)
    802000a4:	0b913c23          	sd	s9,184(sp)
    sd x26, 192(sp)
    802000a8:	0da13023          	sd	s10,192(sp)
    sd x27, 200(sp)
    802000ac:	0db13423          	sd	s11,200(sp)
    sd x28, 208(sp)
    802000b0:	0dc13823          	sd	t3,208(sp)
    sd x29, 216(sp)
    802000b4:	0dd13c23          	sd	t4,216(sp)
    sd x30, 224(sp)
    802000b8:	0fe13023          	sd	t5,224(sp)
    sd x31, 232(sp)
    802000bc:	0ff13423          	sd	t6,232(sp)
    # 读取scause和sepc的值
    # 这会改变原有寄存器的值，但是我们已经将
    csrr t0, scause //->为什么发生异常 
    802000c0:	142022f3          	csrr	t0,scause
    
    # |       63 bit        |   62 - 0 bit |
    # |中断标志(1:中断,0:异常) |    异常类型    |
    
    csrr t1, sepc # ->异常发生位置:记录 异常发生时的PC值
    802000c4:	14102373          	csrr	t1,sepc
    # RISC-V要保持16字节对齐，所以要在栈顶指针中保存sepc的值
    sd t1, 248(sp)
    802000c8:	0e613c23          	sd	t1,248(sp)
    # ld a0, t0
    # ld a1, t1
    # 上面的写法存在问题，ld指令是从内存中加载数据
    

    mv a0, t0
    802000cc:	00028513          	mv	a0,t0
    mv a1, t1
    802000d0:	00030593          	mv	a1,t1
    # mv a2, sp # 保存栈寄存器
    # call trap_handler_process
    call trap_handler
    802000d4:	5bc000ef          	jal	80200690 <trap_handler>

    # 取回sepc，并写回CSR寄存器中
    ld t1, 248(sp)
    802000d8:	0f813303          	ld	t1,248(sp)
    csrw sepc, t1
    802000dc:	14131073          	csrw	sepc,t1
    # 将寄存器中的值恢复
    # 其中sp要单独处理
    # 出栈顺序与入栈顺序相反
    
    # 按照入栈的相反顺序进行出栈
    ld x31, 232(sp)
    802000e0:	0e813f83          	ld	t6,232(sp)
    ld x30, 224(sp)
    802000e4:	0e013f03          	ld	t5,224(sp)
    ld x29, 216(sp)
    802000e8:	0d813e83          	ld	t4,216(sp)
    ld x28, 208(sp)
    802000ec:	0d013e03          	ld	t3,208(sp)
    ld x27, 200(sp)
    802000f0:	0c813d83          	ld	s11,200(sp)
    ld x26, 192(sp)
    802000f4:	0c013d03          	ld	s10,192(sp)
    ld x25, 184(sp)
    802000f8:	0b813c83          	ld	s9,184(sp)
    ld x24, 176(sp)
    802000fc:	0b013c03          	ld	s8,176(sp)
    ld x23, 168(sp)
    80200100:	0a813b83          	ld	s7,168(sp)
    ld x22, 160(sp)
    80200104:	0a013b03          	ld	s6,160(sp)
    ld x21, 152(sp)
    80200108:	09813a83          	ld	s5,152(sp)
    ld x20, 144(sp)
    8020010c:	09013a03          	ld	s4,144(sp)
    ld x19, 136(sp)
    80200110:	08813983          	ld	s3,136(sp)
    ld x18, 128(sp)
    80200114:	08013903          	ld	s2,128(sp)
    ld x17, 120(sp)
    80200118:	07813883          	ld	a7,120(sp)
    ld x16, 112(sp)
    8020011c:	07013803          	ld	a6,112(sp)
    ld x15, 104(sp)
    80200120:	06813783          	ld	a5,104(sp)
    ld x14, 96(sp)
    80200124:	06013703          	ld	a4,96(sp)
    ld x13, 88(sp)
    80200128:	05813683          	ld	a3,88(sp)
    ld x12, 80(sp)
    8020012c:	05013603          	ld	a2,80(sp)
    ld x11, 72(sp)
    80200130:	04813583          	ld	a1,72(sp)
    ld x10, 64(sp)
    80200134:	04013503          	ld	a0,64(sp)
    ld x9, 56(sp)
    80200138:	03813483          	ld	s1,56(sp)
    ld x8, 48(sp)
    8020013c:	03013403          	ld	s0,48(sp)
    ld x7, 40(sp)
    80200140:	02813383          	ld	t2,40(sp)
    ld x6, 32(sp)
    80200144:	02013303          	ld	t1,32(sp)
    ld x5, 24(sp)
    80200148:	01813283          	ld	t0,24(sp)
    ld x4, 16(sp)
    8020014c:	01013203          	ld	tp,16(sp)
    ld x3, 8(sp)
    80200150:	00813183          	ld	gp,8(sp)
    ld x1, 0(sp)
    80200154:	00013083          	ld	ra,0(sp)

    # 最后恢复栈指针---通过增加栈值镇来释放frame空间
    addi sp, sp, 256
    80200158:	10010113          	addi	sp,sp,256
    
    # 使用sret返回到spec
    # 该行为在Supervisor模式下执行
    

    8020015c:	10200073          	sret

0000000080200160 <get_cycles>:
#include "sbi.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles() {
    80200160:	fe010113          	addi	sp,sp,-32
    80200164:	00813c23          	sd	s0,24(sp)
    80200168:	02010413          	addi	s0,sp,32
    // 编写内联汇编，使用 rdtime 获取 time 寄存器中（也就是 mtime 寄存器）的值并返回
    uint64_t t;
    asm volatile("rdtime %0" : "=r"(t));
    8020016c:	c01027f3          	rdtime	a5
    80200170:	fef43423          	sd	a5,-24(s0)
    return t;
    80200174:	fe843783          	ld	a5,-24(s0)
}
    80200178:	00078513          	mv	a0,a5
    8020017c:	01813403          	ld	s0,24(sp)
    80200180:	02010113          	addi	sp,sp,32
    80200184:	00008067          	ret

0000000080200188 <clock_set_next_event>:

void clock_set_next_event() {
    80200188:	fe010113          	addi	sp,sp,-32
    8020018c:	00113c23          	sd	ra,24(sp)
    80200190:	00813823          	sd	s0,16(sp)
    80200194:	02010413          	addi	s0,sp,32
    // 下一次时钟中断的时间点
    uint64_t now = get_cycles();
    80200198:	fc9ff0ef          	jal	80200160 <get_cycles>
    8020019c:	fea43423          	sd	a0,-24(s0)
    uint64_t next = now + TIMECLOCK;
    802001a0:	00003797          	auipc	a5,0x3
    802001a4:	e6078793          	addi	a5,a5,-416 # 80203000 <TIMECLOCK>
    802001a8:	0007b783          	ld	a5,0(a5)
    802001ac:	fe843703          	ld	a4,-24(s0)
    802001b0:	00f707b3          	add	a5,a4,a5
    802001b4:	fef43023          	sd	a5,-32(s0)
    //printk("clock_set_next_event now = %lu next = %lu\n", now, next);

    // 使用 sbi_set_timer 来完成对下一次时钟中断的设置
    sbi_set_timer(next);
    802001b8:	fe043503          	ld	a0,-32(s0)
    802001bc:	1fc000ef          	jal	802003b8 <sbi_set_timer>
    802001c0:	00000013          	nop
    802001c4:	01813083          	ld	ra,24(sp)
    802001c8:	01013403          	ld	s0,16(sp)
    802001cc:	02010113          	addi	sp,sp,32
    802001d0:	00008067          	ret

00000000802001d4 <print_hex64>:
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
    802001d4:	fe010113          	addi	sp,sp,-32
    802001d8:	00113c23          	sd	ra,24(sp)
    802001dc:	00813823          	sd	s0,16(sp)
    802001e0:	02010413          	addi	s0,sp,32
    802001e4:	fea43423          	sd	a0,-24(s0)
    802001e8:	feb43023          	sd	a1,-32(s0)
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
    802001ec:	fe043603          	ld	a2,-32(s0)
    802001f0:	fe843583          	ld	a1,-24(s0)
    802001f4:	00002517          	auipc	a0,0x2
    802001f8:	e0c50513          	addi	a0,a0,-500 # 80202000 <_srodata>
    802001fc:	4a8010ef          	jal	802016a4 <printk>
}
    80200200:	00000013          	nop
    80200204:	01813083          	ld	ra,24(sp)
    80200208:	01013403          	ld	s0,16(sp)
    8020020c:	02010113          	addi	sp,sp,32
    80200210:	00008067          	ret

0000000080200214 <print_csrs_all>:

// print stvec/sie/sstatus
void print_csrs_all(void) {
    80200214:	fd010113          	addi	sp,sp,-48
    80200218:	02113423          	sd	ra,40(sp)
    8020021c:	02813023          	sd	s0,32(sp)
    80200220:	03010413          	addi	s0,sp,48
    uint64_t stv = csr_read(stvec);
    80200224:	105027f3          	csrr	a5,stvec
    80200228:	00078093          	mv	ra,a5
    8020022c:	00008793          	mv	a5,ra
    80200230:	fef43423          	sd	a5,-24(s0)
    uint64_t siev = csr_read(sie);
    80200234:	104027f3          	csrr	a5,sie
    80200238:	00078093          	mv	ra,a5
    8020023c:	00008793          	mv	a5,ra
    80200240:	fef43023          	sd	a5,-32(s0)
    uint64_t sst = csr_read(sstatus);
    80200244:	100027f3          	csrr	a5,sstatus
    80200248:	00078093          	mv	ra,a5
    8020024c:	00008793          	mv	a5,ra
    80200250:	fcf43c23          	sd	a5,-40(s0)
    print_hex64("stvec", stv);
    80200254:	fe843583          	ld	a1,-24(s0)
    80200258:	00002517          	auipc	a0,0x2
    8020025c:	db850513          	addi	a0,a0,-584 # 80202010 <_srodata+0x10>
    80200260:	f75ff0ef          	jal	802001d4 <print_hex64>
    print_hex64("sie", siev);
    80200264:	fe043583          	ld	a1,-32(s0)
    80200268:	00002517          	auipc	a0,0x2
    8020026c:	db050513          	addi	a0,a0,-592 # 80202018 <_srodata+0x18>
    80200270:	f65ff0ef          	jal	802001d4 <print_hex64>
    print_hex64("sstatus", sst);
    80200274:	fd843583          	ld	a1,-40(s0)
    80200278:	00002517          	auipc	a0,0x2
    8020027c:	da850513          	addi	a0,a0,-600 # 80202020 <_srodata+0x20>
    80200280:	f55ff0ef          	jal	802001d4 <print_hex64>
}
    80200284:	00000013          	nop
    80200288:	02813083          	ld	ra,40(sp)
    8020028c:	02013403          	ld	s0,32(sp)
    80200290:	03010113          	addi	sp,sp,48
    80200294:	00008067          	ret

0000000080200298 <test_sscratch_rw>:

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
    80200298:	fd010113          	addi	sp,sp,-48
    8020029c:	02113423          	sd	ra,40(sp)
    802002a0:	02813023          	sd	s0,32(sp)
    802002a4:	03010413          	addi	s0,sp,48
    802002a8:	fca43c23          	sd	a0,-40(s0)
    csr_write(sscratch, v);
    802002ac:	fd843783          	ld	a5,-40(s0)
    802002b0:	fef43423          	sd	a5,-24(s0)
    802002b4:	fe843783          	ld	a5,-24(s0)
    802002b8:	14079073          	csrw	sscratch,a5
    uint64_t read = csr_read(sscratch);
    802002bc:	140027f3          	csrr	a5,sscratch
    802002c0:	00078093          	mv	ra,a5
    802002c4:	00008793          	mv	a5,ra
    802002c8:	fef43023          	sd	a5,-32(s0)
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
    802002cc:	fe043603          	ld	a2,-32(s0)
    802002d0:	fd843583          	ld	a1,-40(s0)
    802002d4:	00002517          	auipc	a0,0x2
    802002d8:	d5450513          	addi	a0,a0,-684 # 80202028 <_srodata+0x28>
    802002dc:	3c8010ef          	jal	802016a4 <printk>
}
    802002e0:	00000013          	nop
    802002e4:	02813083          	ld	ra,40(sp)
    802002e8:	02013403          	ld	s0,32(sp)
    802002ec:	03010113          	addi	sp,sp,48
    802002f0:	00008067          	ret

00000000802002f4 <sbi_ecall>:
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
    802002f4:	f9010113          	addi	sp,sp,-112
    802002f8:	06813423          	sd	s0,104(sp)
    802002fc:	07010413          	addi	s0,sp,112
    80200300:	fca43423          	sd	a0,-56(s0)
    80200304:	fcb43023          	sd	a1,-64(s0)
    80200308:	fac43c23          	sd	a2,-72(s0)
    8020030c:	fad43823          	sd	a3,-80(s0)
    80200310:	fae43423          	sd	a4,-88(s0)
    80200314:	faf43023          	sd	a5,-96(s0)
    80200318:	f9043c23          	sd	a6,-104(s0)
    8020031c:	f9143823          	sd	a7,-112(s0)
    //#error Unimplemented
    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

    asm volatile(
    80200320:	fc843783          	ld	a5,-56(s0)
    80200324:	fc043703          	ld	a4,-64(s0)
    80200328:	fb843683          	ld	a3,-72(s0)
    8020032c:	fb043603          	ld	a2,-80(s0)
    80200330:	fa843583          	ld	a1,-88(s0)
    80200334:	fa043503          	ld	a0,-96(s0)
    80200338:	f9843803          	ld	a6,-104(s0)
    8020033c:	f9043883          	ld	a7,-112(s0)
    80200340:	00078893          	mv	a7,a5
    80200344:	00070813          	mv	a6,a4
    80200348:	00068513          	mv	a0,a3
    8020034c:	00060593          	mv	a1,a2
    80200350:	00058613          	mv	a2,a1
    80200354:	00050693          	mv	a3,a0
    80200358:	00080713          	mv	a4,a6
    8020035c:	00088793          	mv	a5,a7
    80200360:	00000073          	ecall
    80200364:	00050513          	mv	a0,a0
    80200368:	00058593          	mv	a1,a1
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"  // ecall 可能影响内存，建议加上 memory clobber
    );

    ret.error = error;
    8020036c:	00050793          	mv	a5,a0
    80200370:	fcf43823          	sd	a5,-48(s0)
    ret.value = value;
    80200374:	00058793          	mv	a5,a1
    80200378:	fcf43c23          	sd	a5,-40(s0)
    return ret;
    8020037c:	fd043783          	ld	a5,-48(s0)
    80200380:	fef43023          	sd	a5,-32(s0)
    80200384:	fd843783          	ld	a5,-40(s0)
    80200388:	fef43423          	sd	a5,-24(s0)
    8020038c:	fe043703          	ld	a4,-32(s0)
    80200390:	fe843783          	ld	a5,-24(s0)
    80200394:	00070313          	mv	t1,a4
    80200398:	00078393          	mv	t2,a5
    8020039c:	00030713          	mv	a4,t1
    802003a0:	00038793          	mv	a5,t2
}
    802003a4:	00070513          	mv	a0,a4
    802003a8:	00078593          	mv	a1,a5
    802003ac:	06813403          	ld	s0,104(sp)
    802003b0:	07010113          	addi	sp,sp,112
    802003b4:	00008067          	ret

00000000802003b8 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value){
    802003b8:	fc010113          	addi	sp,sp,-64
    802003bc:	02113c23          	sd	ra,56(sp)
    802003c0:	02813823          	sd	s0,48(sp)
    802003c4:	03213423          	sd	s2,40(sp)
    802003c8:	03313023          	sd	s3,32(sp)
    802003cc:	04010413          	addi	s0,sp,64
    802003d0:	fca43423          	sd	a0,-56(s0)
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
    802003d4:	00000893          	li	a7,0
    802003d8:	00000813          	li	a6,0
    802003dc:	00000793          	li	a5,0
    802003e0:	00000713          	li	a4,0
    802003e4:	00000693          	li	a3,0
    802003e8:	fc843603          	ld	a2,-56(s0)
    802003ec:	00000593          	li	a1,0
    802003f0:	54495537          	lui	a0,0x54495
    802003f4:	d4550513          	addi	a0,a0,-699 # 54494d45 <_skernel-0x2bd6b2bb>
    802003f8:	efdff0ef          	jal	802002f4 <sbi_ecall>
    802003fc:	00050713          	mv	a4,a0
    80200400:	00058793          	mv	a5,a1
    80200404:	fce43823          	sd	a4,-48(s0)
    80200408:	fcf43c23          	sd	a5,-40(s0)
    8020040c:	fd043703          	ld	a4,-48(s0)
    80200410:	fd843783          	ld	a5,-40(s0)
    80200414:	00070913          	mv	s2,a4
    80200418:	00078993          	mv	s3,a5
    8020041c:	00090713          	mv	a4,s2
    80200420:	00098793          	mv	a5,s3
}
    80200424:	00070513          	mv	a0,a4
    80200428:	00078593          	mv	a1,a5
    8020042c:	03813083          	ld	ra,56(sp)
    80200430:	03013403          	ld	s0,48(sp)
    80200434:	02813903          	ld	s2,40(sp)
    80200438:	02013983          	ld	s3,32(sp)
    8020043c:	04010113          	addi	sp,sp,64
    80200440:	00008067          	ret

0000000080200444 <sbi_debug_console_write_byte>:


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    80200444:	fc010113          	addi	sp,sp,-64
    80200448:	02113c23          	sd	ra,56(sp)
    8020044c:	02813823          	sd	s0,48(sp)
    80200450:	03213423          	sd	s2,40(sp)
    80200454:	03313023          	sd	s3,32(sp)
    80200458:	04010413          	addi	s0,sp,64
    8020045c:	00050793          	mv	a5,a0
    80200460:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
    80200464:	fcf44603          	lbu	a2,-49(s0)
    80200468:	00000893          	li	a7,0
    8020046c:	00000813          	li	a6,0
    80200470:	00000793          	li	a5,0
    80200474:	00000713          	li	a4,0
    80200478:	00000693          	li	a3,0
    8020047c:	00200593          	li	a1,2
    80200480:	44424537          	lui	a0,0x44424
    80200484:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200488:	e6dff0ef          	jal	802002f4 <sbi_ecall>
    8020048c:	00050713          	mv	a4,a0
    80200490:	00058793          	mv	a5,a1
    80200494:	fce43823          	sd	a4,-48(s0)
    80200498:	fcf43c23          	sd	a5,-40(s0)
    8020049c:	fd043703          	ld	a4,-48(s0)
    802004a0:	fd843783          	ld	a5,-40(s0)
    802004a4:	00070913          	mv	s2,a4
    802004a8:	00078993          	mv	s3,a5
    802004ac:	00090713          	mv	a4,s2
    802004b0:	00098793          	mv	a5,s3
}
    802004b4:	00070513          	mv	a0,a4
    802004b8:	00078593          	mv	a1,a5
    802004bc:	03813083          	ld	ra,56(sp)
    802004c0:	03013403          	ld	s0,48(sp)
    802004c4:	02813903          	ld	s2,40(sp)
    802004c8:	02013983          	ld	s3,32(sp)
    802004cc:	04010113          	addi	sp,sp,64
    802004d0:	00008067          	ret

00000000802004d4 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
    802004d4:	fc010113          	addi	sp,sp,-64
    802004d8:	02113c23          	sd	ra,56(sp)
    802004dc:	02813823          	sd	s0,48(sp)
    802004e0:	03213423          	sd	s2,40(sp)
    802004e4:	03313023          	sd	s3,32(sp)
    802004e8:	04010413          	addi	s0,sp,64
    802004ec:	fca43423          	sd	a0,-56(s0)
    802004f0:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
    802004f4:	fc843603          	ld	a2,-56(s0)
    802004f8:	00000893          	li	a7,0
    802004fc:	00000813          	li	a6,0
    80200500:	00000793          	li	a5,0
    80200504:	00000713          	li	a4,0
    80200508:	fc043683          	ld	a3,-64(s0)
    8020050c:	00000593          	li	a1,0
    80200510:	44424537          	lui	a0,0x44424
    80200514:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    80200518:	dddff0ef          	jal	802002f4 <sbi_ecall>
    8020051c:	00050713          	mv	a4,a0
    80200520:	00058793          	mv	a5,a1
    80200524:	fce43823          	sd	a4,-48(s0)
    80200528:	fcf43c23          	sd	a5,-40(s0)
    8020052c:	fd043703          	ld	a4,-48(s0)
    80200530:	fd843783          	ld	a5,-40(s0)
    80200534:	00070913          	mv	s2,a4
    80200538:	00078993          	mv	s3,a5
    8020053c:	00090713          	mv	a4,s2
    80200540:	00098793          	mv	a5,s3
}
    80200544:	00070513          	mv	a0,a4
    80200548:	00078593          	mv	a1,a5
    8020054c:	03813083          	ld	ra,56(sp)
    80200550:	03013403          	ld	s0,48(sp)
    80200554:	02813903          	ld	s2,40(sp)
    80200558:	02013983          	ld	s3,32(sp)
    8020055c:	04010113          	addi	sp,sp,64
    80200560:	00008067          	ret

0000000080200564 <sbi_debug_console_read_byte>:

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
    80200564:	fc010113          	addi	sp,sp,-64
    80200568:	02113c23          	sd	ra,56(sp)
    8020056c:	02813823          	sd	s0,48(sp)
    80200570:	03213423          	sd	s2,40(sp)
    80200574:	03313023          	sd	s3,32(sp)
    80200578:	04010413          	addi	s0,sp,64
    8020057c:	fca43423          	sd	a0,-56(s0)
    80200580:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
    80200584:	fc843603          	ld	a2,-56(s0)
    80200588:	00000893          	li	a7,0
    8020058c:	00000813          	li	a6,0
    80200590:	00000793          	li	a5,0
    80200594:	00000713          	li	a4,0
    80200598:	fc043683          	ld	a3,-64(s0)
    8020059c:	00100593          	li	a1,1
    802005a0:	44424537          	lui	a0,0x44424
    802005a4:	34e50513          	addi	a0,a0,846 # 4442434e <_skernel-0x3bddbcb2>
    802005a8:	d4dff0ef          	jal	802002f4 <sbi_ecall>
    802005ac:	00050713          	mv	a4,a0
    802005b0:	00058793          	mv	a5,a1
    802005b4:	fce43823          	sd	a4,-48(s0)
    802005b8:	fcf43c23          	sd	a5,-40(s0)
    802005bc:	fd043703          	ld	a4,-48(s0)
    802005c0:	fd843783          	ld	a5,-40(s0)
    802005c4:	00070913          	mv	s2,a4
    802005c8:	00078993          	mv	s3,a5
    802005cc:	00090713          	mv	a4,s2
    802005d0:	00098793          	mv	a5,s3
}
    802005d4:	00070513          	mv	a0,a4
    802005d8:	00078593          	mv	a1,a5
    802005dc:	03813083          	ld	ra,56(sp)
    802005e0:	03013403          	ld	s0,48(sp)
    802005e4:	02813903          	ld	s2,40(sp)
    802005e8:	02013983          	ld	s3,32(sp)
    802005ec:	04010113          	addi	sp,sp,64
    802005f0:	00008067          	ret

00000000802005f4 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
    802005f4:	fc010113          	addi	sp,sp,-64
    802005f8:	02113c23          	sd	ra,56(sp)
    802005fc:	02813823          	sd	s0,48(sp)
    80200600:	03213423          	sd	s2,40(sp)
    80200604:	03313023          	sd	s3,32(sp)
    80200608:	04010413          	addi	s0,sp,64
    8020060c:	00050793          	mv	a5,a0
    80200610:	00058713          	mv	a4,a1
    80200614:	fcf42623          	sw	a5,-52(s0)
    80200618:	00070793          	mv	a5,a4
    8020061c:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
    80200620:	fcc46603          	lwu	a2,-52(s0)
    80200624:	fc846683          	lwu	a3,-56(s0)
    80200628:	00000893          	li	a7,0
    8020062c:	00000813          	li	a6,0
    80200630:	00000793          	li	a5,0
    80200634:	00000713          	li	a4,0
    80200638:	00000593          	li	a1,0
    8020063c:	53525537          	lui	a0,0x53525
    80200640:	35450513          	addi	a0,a0,852 # 53525354 <_skernel-0x2ccdacac>
    80200644:	cb1ff0ef          	jal	802002f4 <sbi_ecall>
    80200648:	00050713          	mv	a4,a0
    8020064c:	00058793          	mv	a5,a1
    80200650:	fce43823          	sd	a4,-48(s0)
    80200654:	fcf43c23          	sd	a5,-40(s0)
    80200658:	fd043703          	ld	a4,-48(s0)
    8020065c:	fd843783          	ld	a5,-40(s0)
    80200660:	00070913          	mv	s2,a4
    80200664:	00078993          	mv	s3,a5
    80200668:	00090713          	mv	a4,s2
    8020066c:	00098793          	mv	a5,s3
    80200670:	00070513          	mv	a0,a4
    80200674:	00078593          	mv	a1,a5
    80200678:	03813083          	ld	ra,56(sp)
    8020067c:	03013403          	ld	s0,48(sp)
    80200680:	02813903          	ld	s2,40(sp)
    80200684:	02013983          	ld	s3,32(sp)
    80200688:	04010113          	addi	sp,sp,64
    8020068c:	00008067          	ret

0000000080200690 <trap_handler>:
//     // 返回，让汇编继续 restore & sret
// }



void trap_handler(uint64_t scause, uint64_t sepc){
    80200690:	fd010113          	addi	sp,sp,-48
    80200694:	02113423          	sd	ra,40(sp)
    80200698:	02813023          	sd	s0,32(sp)
    8020069c:	03010413          	addi	s0,sp,48
    802006a0:	fca43c23          	sd	a0,-40(s0)
    802006a4:	fcb43823          	sd	a1,-48(s0)
    uint64_t is_interrupt = (scause >> 63) & 0x1ULL;
    802006a8:	fd843783          	ld	a5,-40(s0)
    802006ac:	03f7d793          	srli	a5,a5,0x3f
    802006b0:	fef43423          	sd	a5,-24(s0)
    uint64_t cause = scause & 0xfffUL;
    802006b4:	fd843703          	ld	a4,-40(s0)
    802006b8:	000017b7          	lui	a5,0x1
    802006bc:	fff78793          	addi	a5,a5,-1 # fff <_skernel-0x801ff001>
    802006c0:	00f777b3          	and	a5,a4,a5
    802006c4:	fef43023          	sd	a5,-32(s0)

    //printk("is_interrupt = %lu cause = %lu",(unsigned long)is_interrupt,(unsigned long)cause);
    // is_interrupt == 1 & cause == 5 说明是时钟中断异常
    if(is_interrupt){
    802006c8:	fe843783          	ld	a5,-24(s0)
    802006cc:	04078263          	beqz	a5,80200710 <trap_handler+0x80>
        if (is_interrupt && cause == 5) {
    802006d0:	fe843783          	ld	a5,-24(s0)
    802006d4:	02078263          	beqz	a5,802006f8 <trap_handler+0x68>
    802006d8:	fe043703          	ld	a4,-32(s0)
    802006dc:	00500793          	li	a5,5
    802006e0:	00f71c63          	bne	a4,a5,802006f8 <trap_handler+0x68>
            printk("[S] Supervisor Mode Timer Interrupt\n");
    802006e4:	00002517          	auipc	a0,0x2
    802006e8:	96c50513          	addi	a0,a0,-1684 # 80202050 <_srodata+0x50>
    802006ec:	7b9000ef          	jal	802016a4 <printk>
            clock_set_next_event();
    802006f0:	a99ff0ef          	jal	80200188 <clock_set_next_event>
    802006f4:	0340006f          	j	80200728 <trap_handler+0x98>
        } else {
            printk("[trap] unhandled: scause = %lx, sepc = %lx\n", scause, sepc);
    802006f8:	fd043603          	ld	a2,-48(s0)
    802006fc:	fd843583          	ld	a1,-40(s0)
    80200700:	00002517          	auipc	a0,0x2
    80200704:	97850513          	addi	a0,a0,-1672 # 80202078 <_srodata+0x78>
    80200708:	79d000ef          	jal	802016a4 <printk>
    8020070c:	01c0006f          	j	80200728 <trap_handler+0x98>
        }
    }else {
        printk("[trap] unknown exception: scause = %lx, stval = %lx\n",scause, sepc);
    80200710:	fd043603          	ld	a2,-48(s0)
    80200714:	fd843583          	ld	a1,-40(s0)
    80200718:	00002517          	auipc	a0,0x2
    8020071c:	99050513          	addi	a0,a0,-1648 # 802020a8 <_srodata+0xa8>
    80200720:	785000ef          	jal	802016a4 <printk>
        return;
    80200724:	00000013          	nop
    }
    80200728:	02813083          	ld	ra,40(sp)
    8020072c:	02013403          	ld	s0,32(sp)
    80200730:	03010113          	addi	sp,sp,48
    80200734:	00008067          	ret

0000000080200738 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
    80200738:	ff010113          	addi	sp,sp,-16
    8020073c:	00113423          	sd	ra,8(sp)
    80200740:	00813023          	sd	s0,0(sp)
    80200744:	01010413          	addi	s0,sp,16
    printk("Before test():\n");
    80200748:	00002517          	auipc	a0,0x2
    8020074c:	99850513          	addi	a0,a0,-1640 # 802020e0 <_srodata+0xe0>
    80200750:	755000ef          	jal	802016a4 <printk>
    //print_csrs_all();   // 打印当前 CSR 值（初始化后）

    test();             // 在 test() 中会修改 sscratch 并循环打印
    80200754:	01c000ef          	jal	80200770 <test>

    //printk("After test():\n");
    //print_csrs_all();   // 如果 test() 期间有改动，也会显示变化
    return 0;
    80200758:	00000793          	li	a5,0
}
    8020075c:	00078513          	mv	a0,a5
    80200760:	00813083          	ld	ra,8(sp)
    80200764:	00013403          	ld	s0,0(sp)
    80200768:	01010113          	addi	sp,sp,16
    8020076c:	00008067          	ret

0000000080200770 <test>:
// }




void test() {
    80200770:	fd010113          	addi	sp,sp,-48
    80200774:	02113423          	sd	ra,40(sp)
    80200778:	02813023          	sd	s0,32(sp)
    8020077c:	03010413          	addi	s0,sp,48
    uint64_t val = csr_read(sstatus);
    80200780:	100027f3          	csrr	a5,sstatus
    80200784:	00078093          	mv	ra,a5
    80200788:	00008793          	mv	a5,ra
    8020078c:	fef43023          	sd	a5,-32(s0)
    printk("sstatus: %lx\n", val);
    80200790:	fe043583          	ld	a1,-32(s0)
    80200794:	00002517          	auipc	a0,0x2
    80200798:	95c50513          	addi	a0,a0,-1700 # 802020f0 <_srodata+0xf0>
    8020079c:	709000ef          	jal	802016a4 <printk>
    csr_write(sscratch, 0x12345678);
    802007a0:	123457b7          	lui	a5,0x12345
    802007a4:	67878793          	addi	a5,a5,1656 # 12345678 <_skernel-0x6deba988>
    802007a8:	fcf43c23          	sd	a5,-40(s0)
    802007ac:	fd843783          	ld	a5,-40(s0)
    802007b0:	14079073          	csrw	sscratch,a5
    printk("sscratch: %lx\n", csr_read(sscratch));
    802007b4:	140027f3          	csrr	a5,sscratch
    802007b8:	00078093          	mv	ra,a5
    802007bc:	00008793          	mv	a5,ra
    802007c0:	00078593          	mv	a1,a5
    802007c4:	00002517          	auipc	a0,0x2
    802007c8:	93c50513          	addi	a0,a0,-1732 # 80202100 <_srodata+0x100>
    802007cc:	6d9000ef          	jal	802016a4 <printk>
    //decode_sstatus(val);
    int i = 0;
    802007d0:	fe042623          	sw	zero,-20(s0)
    while (1) {
        if ((++i) % 500000000 == 0) {
    802007d4:	fec42783          	lw	a5,-20(s0)
    802007d8:	0017879b          	addiw	a5,a5,1
    802007dc:	fef42623          	sw	a5,-20(s0)
    802007e0:	fec42783          	lw	a5,-20(s0)
    802007e4:	00078713          	mv	a4,a5
    802007e8:	1dcd67b7          	lui	a5,0x1dcd6
    802007ec:	5007879b          	addiw	a5,a5,1280 # 1dcd6500 <_skernel-0x62529b00>
    802007f0:	02f767bb          	remw	a5,a4,a5
    802007f4:	0007879b          	sext.w	a5,a5
    802007f8:	fc079ee3          	bnez	a5,802007d4 <test+0x64>
            printk("kernel is running!\n");
    802007fc:	00002517          	auipc	a0,0x2
    80200800:	91450513          	addi	a0,a0,-1772 # 80202110 <_srodata+0x110>
    80200804:	6a1000ef          	jal	802016a4 <printk>
            i = 0;
    80200808:	fe042623          	sw	zero,-20(s0)
        if ((++i) % 500000000 == 0) {
    8020080c:	fc9ff06f          	j	802007d4 <test+0x64>

0000000080200810 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
    80200810:	fe010113          	addi	sp,sp,-32
    80200814:	00113c23          	sd	ra,24(sp)
    80200818:	00813823          	sd	s0,16(sp)
    8020081c:	02010413          	addi	s0,sp,32
    80200820:	00050793          	mv	a5,a0
    80200824:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
    80200828:	fec42783          	lw	a5,-20(s0)
    8020082c:	0ff7f793          	zext.b	a5,a5
    80200830:	00078513          	mv	a0,a5
    80200834:	c11ff0ef          	jal	80200444 <sbi_debug_console_write_byte>
    return (char)c;
    80200838:	fec42783          	lw	a5,-20(s0)
    8020083c:	0ff7f793          	zext.b	a5,a5
    80200840:	0007879b          	sext.w	a5,a5
}
    80200844:	00078513          	mv	a0,a5
    80200848:	01813083          	ld	ra,24(sp)
    8020084c:	01013403          	ld	s0,16(sp)
    80200850:	02010113          	addi	sp,sp,32
    80200854:	00008067          	ret

0000000080200858 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
    80200858:	fe010113          	addi	sp,sp,-32
    8020085c:	00813c23          	sd	s0,24(sp)
    80200860:	02010413          	addi	s0,sp,32
    80200864:	00050793          	mv	a5,a0
    80200868:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
    8020086c:	fec42783          	lw	a5,-20(s0)
    80200870:	0007871b          	sext.w	a4,a5
    80200874:	02000793          	li	a5,32
    80200878:	02f70263          	beq	a4,a5,8020089c <isspace+0x44>
    8020087c:	fec42783          	lw	a5,-20(s0)
    80200880:	0007871b          	sext.w	a4,a5
    80200884:	00800793          	li	a5,8
    80200888:	00e7de63          	bge	a5,a4,802008a4 <isspace+0x4c>
    8020088c:	fec42783          	lw	a5,-20(s0)
    80200890:	0007871b          	sext.w	a4,a5
    80200894:	00d00793          	li	a5,13
    80200898:	00e7c663          	blt	a5,a4,802008a4 <isspace+0x4c>
    8020089c:	00100793          	li	a5,1
    802008a0:	0080006f          	j	802008a8 <isspace+0x50>
    802008a4:	00000793          	li	a5,0
}
    802008a8:	00078513          	mv	a0,a5
    802008ac:	01813403          	ld	s0,24(sp)
    802008b0:	02010113          	addi	sp,sp,32
    802008b4:	00008067          	ret

00000000802008b8 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
    802008b8:	fb010113          	addi	sp,sp,-80
    802008bc:	04113423          	sd	ra,72(sp)
    802008c0:	04813023          	sd	s0,64(sp)
    802008c4:	05010413          	addi	s0,sp,80
    802008c8:	fca43423          	sd	a0,-56(s0)
    802008cc:	fcb43023          	sd	a1,-64(s0)
    802008d0:	00060793          	mv	a5,a2
    802008d4:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
    802008d8:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
    802008dc:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
    802008e0:	fc843783          	ld	a5,-56(s0)
    802008e4:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
    802008e8:	0100006f          	j	802008f8 <strtol+0x40>
        p++;
    802008ec:	fd843783          	ld	a5,-40(s0)
    802008f0:	00178793          	addi	a5,a5,1
    802008f4:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
    802008f8:	fd843783          	ld	a5,-40(s0)
    802008fc:	0007c783          	lbu	a5,0(a5)
    80200900:	0007879b          	sext.w	a5,a5
    80200904:	00078513          	mv	a0,a5
    80200908:	f51ff0ef          	jal	80200858 <isspace>
    8020090c:	00050793          	mv	a5,a0
    80200910:	fc079ee3          	bnez	a5,802008ec <strtol+0x34>
    }

    if (*p == '-') {
    80200914:	fd843783          	ld	a5,-40(s0)
    80200918:	0007c783          	lbu	a5,0(a5)
    8020091c:	00078713          	mv	a4,a5
    80200920:	02d00793          	li	a5,45
    80200924:	00f71e63          	bne	a4,a5,80200940 <strtol+0x88>
        neg = true;
    80200928:	00100793          	li	a5,1
    8020092c:	fef403a3          	sb	a5,-25(s0)
        p++;
    80200930:	fd843783          	ld	a5,-40(s0)
    80200934:	00178793          	addi	a5,a5,1
    80200938:	fcf43c23          	sd	a5,-40(s0)
    8020093c:	0240006f          	j	80200960 <strtol+0xa8>
    } else if (*p == '+') {
    80200940:	fd843783          	ld	a5,-40(s0)
    80200944:	0007c783          	lbu	a5,0(a5)
    80200948:	00078713          	mv	a4,a5
    8020094c:	02b00793          	li	a5,43
    80200950:	00f71863          	bne	a4,a5,80200960 <strtol+0xa8>
        p++;
    80200954:	fd843783          	ld	a5,-40(s0)
    80200958:	00178793          	addi	a5,a5,1
    8020095c:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
    80200960:	fbc42783          	lw	a5,-68(s0)
    80200964:	0007879b          	sext.w	a5,a5
    80200968:	06079c63          	bnez	a5,802009e0 <strtol+0x128>
        if (*p == '0') {
    8020096c:	fd843783          	ld	a5,-40(s0)
    80200970:	0007c783          	lbu	a5,0(a5)
    80200974:	00078713          	mv	a4,a5
    80200978:	03000793          	li	a5,48
    8020097c:	04f71e63          	bne	a4,a5,802009d8 <strtol+0x120>
            p++;
    80200980:	fd843783          	ld	a5,-40(s0)
    80200984:	00178793          	addi	a5,a5,1
    80200988:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
    8020098c:	fd843783          	ld	a5,-40(s0)
    80200990:	0007c783          	lbu	a5,0(a5)
    80200994:	00078713          	mv	a4,a5
    80200998:	07800793          	li	a5,120
    8020099c:	00f70c63          	beq	a4,a5,802009b4 <strtol+0xfc>
    802009a0:	fd843783          	ld	a5,-40(s0)
    802009a4:	0007c783          	lbu	a5,0(a5)
    802009a8:	00078713          	mv	a4,a5
    802009ac:	05800793          	li	a5,88
    802009b0:	00f71e63          	bne	a4,a5,802009cc <strtol+0x114>
                base = 16;
    802009b4:	01000793          	li	a5,16
    802009b8:	faf42e23          	sw	a5,-68(s0)
                p++;
    802009bc:	fd843783          	ld	a5,-40(s0)
    802009c0:	00178793          	addi	a5,a5,1
    802009c4:	fcf43c23          	sd	a5,-40(s0)
    802009c8:	0180006f          	j	802009e0 <strtol+0x128>
            } else {
                base = 8;
    802009cc:	00800793          	li	a5,8
    802009d0:	faf42e23          	sw	a5,-68(s0)
    802009d4:	00c0006f          	j	802009e0 <strtol+0x128>
            }
        } else {
            base = 10;
    802009d8:	00a00793          	li	a5,10
    802009dc:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
    802009e0:	fd843783          	ld	a5,-40(s0)
    802009e4:	0007c783          	lbu	a5,0(a5)
    802009e8:	00078713          	mv	a4,a5
    802009ec:	02f00793          	li	a5,47
    802009f0:	02e7f863          	bgeu	a5,a4,80200a20 <strtol+0x168>
    802009f4:	fd843783          	ld	a5,-40(s0)
    802009f8:	0007c783          	lbu	a5,0(a5)
    802009fc:	00078713          	mv	a4,a5
    80200a00:	03900793          	li	a5,57
    80200a04:	00e7ee63          	bltu	a5,a4,80200a20 <strtol+0x168>
            digit = *p - '0';
    80200a08:	fd843783          	ld	a5,-40(s0)
    80200a0c:	0007c783          	lbu	a5,0(a5)
    80200a10:	0007879b          	sext.w	a5,a5
    80200a14:	fd07879b          	addiw	a5,a5,-48
    80200a18:	fcf42a23          	sw	a5,-44(s0)
    80200a1c:	0800006f          	j	80200a9c <strtol+0x1e4>
        } else if (*p >= 'a' && *p <= 'z') {
    80200a20:	fd843783          	ld	a5,-40(s0)
    80200a24:	0007c783          	lbu	a5,0(a5)
    80200a28:	00078713          	mv	a4,a5
    80200a2c:	06000793          	li	a5,96
    80200a30:	02e7f863          	bgeu	a5,a4,80200a60 <strtol+0x1a8>
    80200a34:	fd843783          	ld	a5,-40(s0)
    80200a38:	0007c783          	lbu	a5,0(a5)
    80200a3c:	00078713          	mv	a4,a5
    80200a40:	07a00793          	li	a5,122
    80200a44:	00e7ee63          	bltu	a5,a4,80200a60 <strtol+0x1a8>
            digit = *p - ('a' - 10);
    80200a48:	fd843783          	ld	a5,-40(s0)
    80200a4c:	0007c783          	lbu	a5,0(a5)
    80200a50:	0007879b          	sext.w	a5,a5
    80200a54:	fa97879b          	addiw	a5,a5,-87
    80200a58:	fcf42a23          	sw	a5,-44(s0)
    80200a5c:	0400006f          	j	80200a9c <strtol+0x1e4>
        } else if (*p >= 'A' && *p <= 'Z') {
    80200a60:	fd843783          	ld	a5,-40(s0)
    80200a64:	0007c783          	lbu	a5,0(a5)
    80200a68:	00078713          	mv	a4,a5
    80200a6c:	04000793          	li	a5,64
    80200a70:	06e7f863          	bgeu	a5,a4,80200ae0 <strtol+0x228>
    80200a74:	fd843783          	ld	a5,-40(s0)
    80200a78:	0007c783          	lbu	a5,0(a5)
    80200a7c:	00078713          	mv	a4,a5
    80200a80:	05a00793          	li	a5,90
    80200a84:	04e7ee63          	bltu	a5,a4,80200ae0 <strtol+0x228>
            digit = *p - ('A' - 10);
    80200a88:	fd843783          	ld	a5,-40(s0)
    80200a8c:	0007c783          	lbu	a5,0(a5)
    80200a90:	0007879b          	sext.w	a5,a5
    80200a94:	fc97879b          	addiw	a5,a5,-55
    80200a98:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
    80200a9c:	fd442783          	lw	a5,-44(s0)
    80200aa0:	00078713          	mv	a4,a5
    80200aa4:	fbc42783          	lw	a5,-68(s0)
    80200aa8:	0007071b          	sext.w	a4,a4
    80200aac:	0007879b          	sext.w	a5,a5
    80200ab0:	02f75663          	bge	a4,a5,80200adc <strtol+0x224>
            break;
        }

        ret = ret * base + digit;
    80200ab4:	fbc42703          	lw	a4,-68(s0)
    80200ab8:	fe843783          	ld	a5,-24(s0)
    80200abc:	02f70733          	mul	a4,a4,a5
    80200ac0:	fd442783          	lw	a5,-44(s0)
    80200ac4:	00f707b3          	add	a5,a4,a5
    80200ac8:	fef43423          	sd	a5,-24(s0)
        p++;
    80200acc:	fd843783          	ld	a5,-40(s0)
    80200ad0:	00178793          	addi	a5,a5,1
    80200ad4:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
    80200ad8:	f09ff06f          	j	802009e0 <strtol+0x128>
            break;
    80200adc:	00000013          	nop
    }

    if (endptr) {
    80200ae0:	fc043783          	ld	a5,-64(s0)
    80200ae4:	00078863          	beqz	a5,80200af4 <strtol+0x23c>
        *endptr = (char *)p;
    80200ae8:	fc043783          	ld	a5,-64(s0)
    80200aec:	fd843703          	ld	a4,-40(s0)
    80200af0:	00e7b023          	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
    80200af4:	fe744783          	lbu	a5,-25(s0)
    80200af8:	0ff7f793          	zext.b	a5,a5
    80200afc:	00078863          	beqz	a5,80200b0c <strtol+0x254>
    80200b00:	fe843783          	ld	a5,-24(s0)
    80200b04:	40f007b3          	neg	a5,a5
    80200b08:	0080006f          	j	80200b10 <strtol+0x258>
    80200b0c:	fe843783          	ld	a5,-24(s0)
}
    80200b10:	00078513          	mv	a0,a5
    80200b14:	04813083          	ld	ra,72(sp)
    80200b18:	04013403          	ld	s0,64(sp)
    80200b1c:	05010113          	addi	sp,sp,80
    80200b20:	00008067          	ret

0000000080200b24 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
    80200b24:	fd010113          	addi	sp,sp,-48
    80200b28:	02113423          	sd	ra,40(sp)
    80200b2c:	02813023          	sd	s0,32(sp)
    80200b30:	03010413          	addi	s0,sp,48
    80200b34:	fca43c23          	sd	a0,-40(s0)
    80200b38:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
    80200b3c:	fd043783          	ld	a5,-48(s0)
    80200b40:	00079863          	bnez	a5,80200b50 <puts_wo_nl+0x2c>
        s = "(null)";
    80200b44:	00001797          	auipc	a5,0x1
    80200b48:	5e478793          	addi	a5,a5,1508 # 80202128 <_srodata+0x128>
    80200b4c:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
    80200b50:	fd043783          	ld	a5,-48(s0)
    80200b54:	fef43423          	sd	a5,-24(s0)
    while (*p) {
    80200b58:	0240006f          	j	80200b7c <puts_wo_nl+0x58>
        putch(*p++);
    80200b5c:	fe843783          	ld	a5,-24(s0)
    80200b60:	00178713          	addi	a4,a5,1
    80200b64:	fee43423          	sd	a4,-24(s0)
    80200b68:	0007c783          	lbu	a5,0(a5)
    80200b6c:	0007871b          	sext.w	a4,a5
    80200b70:	fd843783          	ld	a5,-40(s0)
    80200b74:	00070513          	mv	a0,a4
    80200b78:	000780e7          	jalr	a5
    while (*p) {
    80200b7c:	fe843783          	ld	a5,-24(s0)
    80200b80:	0007c783          	lbu	a5,0(a5)
    80200b84:	fc079ce3          	bnez	a5,80200b5c <puts_wo_nl+0x38>
    }
    return p - s;
    80200b88:	fe843703          	ld	a4,-24(s0)
    80200b8c:	fd043783          	ld	a5,-48(s0)
    80200b90:	40f707b3          	sub	a5,a4,a5
    80200b94:	0007879b          	sext.w	a5,a5
}
    80200b98:	00078513          	mv	a0,a5
    80200b9c:	02813083          	ld	ra,40(sp)
    80200ba0:	02013403          	ld	s0,32(sp)
    80200ba4:	03010113          	addi	sp,sp,48
    80200ba8:	00008067          	ret

0000000080200bac <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
    80200bac:	f9010113          	addi	sp,sp,-112
    80200bb0:	06113423          	sd	ra,104(sp)
    80200bb4:	06813023          	sd	s0,96(sp)
    80200bb8:	07010413          	addi	s0,sp,112
    80200bbc:	faa43423          	sd	a0,-88(s0)
    80200bc0:	fab43023          	sd	a1,-96(s0)
    80200bc4:	00060793          	mv	a5,a2
    80200bc8:	f8d43823          	sd	a3,-112(s0)
    80200bcc:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
    80200bd0:	f9f44783          	lbu	a5,-97(s0)
    80200bd4:	0ff7f793          	zext.b	a5,a5
    80200bd8:	02078663          	beqz	a5,80200c04 <print_dec_int+0x58>
    80200bdc:	fa043703          	ld	a4,-96(s0)
    80200be0:	fff00793          	li	a5,-1
    80200be4:	03f79793          	slli	a5,a5,0x3f
    80200be8:	00f71e63          	bne	a4,a5,80200c04 <print_dec_int+0x58>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
    80200bec:	00001597          	auipc	a1,0x1
    80200bf0:	54458593          	addi	a1,a1,1348 # 80202130 <_srodata+0x130>
    80200bf4:	fa843503          	ld	a0,-88(s0)
    80200bf8:	f2dff0ef          	jal	80200b24 <puts_wo_nl>
    80200bfc:	00050793          	mv	a5,a0
    80200c00:	2a00006f          	j	80200ea0 <print_dec_int+0x2f4>
    }

    if (flags->prec == 0 && num == 0) {
    80200c04:	f9043783          	ld	a5,-112(s0)
    80200c08:	00c7a783          	lw	a5,12(a5)
    80200c0c:	00079a63          	bnez	a5,80200c20 <print_dec_int+0x74>
    80200c10:	fa043783          	ld	a5,-96(s0)
    80200c14:	00079663          	bnez	a5,80200c20 <print_dec_int+0x74>
        return 0;
    80200c18:	00000793          	li	a5,0
    80200c1c:	2840006f          	j	80200ea0 <print_dec_int+0x2f4>
    }

    bool neg = false;
    80200c20:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
    80200c24:	f9f44783          	lbu	a5,-97(s0)
    80200c28:	0ff7f793          	zext.b	a5,a5
    80200c2c:	02078063          	beqz	a5,80200c4c <print_dec_int+0xa0>
    80200c30:	fa043783          	ld	a5,-96(s0)
    80200c34:	0007dc63          	bgez	a5,80200c4c <print_dec_int+0xa0>
        neg = true;
    80200c38:	00100793          	li	a5,1
    80200c3c:	fef407a3          	sb	a5,-17(s0)
        num = -num;
    80200c40:	fa043783          	ld	a5,-96(s0)
    80200c44:	40f007b3          	neg	a5,a5
    80200c48:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
    80200c4c:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
    80200c50:	f9f44783          	lbu	a5,-97(s0)
    80200c54:	0ff7f793          	zext.b	a5,a5
    80200c58:	02078863          	beqz	a5,80200c88 <print_dec_int+0xdc>
    80200c5c:	fef44783          	lbu	a5,-17(s0)
    80200c60:	0ff7f793          	zext.b	a5,a5
    80200c64:	00079e63          	bnez	a5,80200c80 <print_dec_int+0xd4>
    80200c68:	f9043783          	ld	a5,-112(s0)
    80200c6c:	0057c783          	lbu	a5,5(a5)
    80200c70:	00079863          	bnez	a5,80200c80 <print_dec_int+0xd4>
    80200c74:	f9043783          	ld	a5,-112(s0)
    80200c78:	0047c783          	lbu	a5,4(a5)
    80200c7c:	00078663          	beqz	a5,80200c88 <print_dec_int+0xdc>
    80200c80:	00100793          	li	a5,1
    80200c84:	0080006f          	j	80200c8c <print_dec_int+0xe0>
    80200c88:	00000793          	li	a5,0
    80200c8c:	fcf40ba3          	sb	a5,-41(s0)
    80200c90:	fd744783          	lbu	a5,-41(s0)
    80200c94:	0017f793          	andi	a5,a5,1
    80200c98:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
    80200c9c:	fa043703          	ld	a4,-96(s0)
    80200ca0:	00a00793          	li	a5,10
    80200ca4:	02f777b3          	remu	a5,a4,a5
    80200ca8:	0ff7f713          	zext.b	a4,a5
    80200cac:	fe842783          	lw	a5,-24(s0)
    80200cb0:	0017869b          	addiw	a3,a5,1
    80200cb4:	fed42423          	sw	a3,-24(s0)
    80200cb8:	0307071b          	addiw	a4,a4,48
    80200cbc:	0ff77713          	zext.b	a4,a4
    80200cc0:	ff078793          	addi	a5,a5,-16
    80200cc4:	008787b3          	add	a5,a5,s0
    80200cc8:	fce78423          	sb	a4,-56(a5)
        num /= 10;
    80200ccc:	fa043703          	ld	a4,-96(s0)
    80200cd0:	00a00793          	li	a5,10
    80200cd4:	02f757b3          	divu	a5,a4,a5
    80200cd8:	faf43023          	sd	a5,-96(s0)
    } while (num);
    80200cdc:	fa043783          	ld	a5,-96(s0)
    80200ce0:	fa079ee3          	bnez	a5,80200c9c <print_dec_int+0xf0>

    if (flags->prec == -1 && flags->zeroflag) {
    80200ce4:	f9043783          	ld	a5,-112(s0)
    80200ce8:	00c7a783          	lw	a5,12(a5)
    80200cec:	00078713          	mv	a4,a5
    80200cf0:	fff00793          	li	a5,-1
    80200cf4:	02f71063          	bne	a4,a5,80200d14 <print_dec_int+0x168>
    80200cf8:	f9043783          	ld	a5,-112(s0)
    80200cfc:	0037c783          	lbu	a5,3(a5)
    80200d00:	00078a63          	beqz	a5,80200d14 <print_dec_int+0x168>
        flags->prec = flags->width;
    80200d04:	f9043783          	ld	a5,-112(s0)
    80200d08:	0087a703          	lw	a4,8(a5)
    80200d0c:	f9043783          	ld	a5,-112(s0)
    80200d10:	00e7a623          	sw	a4,12(a5)
    }

    int written = 0;
    80200d14:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80200d18:	f9043783          	ld	a5,-112(s0)
    80200d1c:	0087a703          	lw	a4,8(a5)
    80200d20:	fe842783          	lw	a5,-24(s0)
    80200d24:	fcf42823          	sw	a5,-48(s0)
    80200d28:	f9043783          	ld	a5,-112(s0)
    80200d2c:	00c7a783          	lw	a5,12(a5)
    80200d30:	fcf42623          	sw	a5,-52(s0)
    80200d34:	fd042783          	lw	a5,-48(s0)
    80200d38:	00078593          	mv	a1,a5
    80200d3c:	fcc42783          	lw	a5,-52(s0)
    80200d40:	00078613          	mv	a2,a5
    80200d44:	0006069b          	sext.w	a3,a2
    80200d48:	0005879b          	sext.w	a5,a1
    80200d4c:	00f6d463          	bge	a3,a5,80200d54 <print_dec_int+0x1a8>
    80200d50:	00058613          	mv	a2,a1
    80200d54:	0006079b          	sext.w	a5,a2
    80200d58:	40f707bb          	subw	a5,a4,a5
    80200d5c:	0007871b          	sext.w	a4,a5
    80200d60:	fd744783          	lbu	a5,-41(s0)
    80200d64:	0007879b          	sext.w	a5,a5
    80200d68:	40f707bb          	subw	a5,a4,a5
    80200d6c:	fef42023          	sw	a5,-32(s0)
    80200d70:	0280006f          	j	80200d98 <print_dec_int+0x1ec>
        putch(' ');
    80200d74:	fa843783          	ld	a5,-88(s0)
    80200d78:	02000513          	li	a0,32
    80200d7c:	000780e7          	jalr	a5
        ++written;
    80200d80:	fe442783          	lw	a5,-28(s0)
    80200d84:	0017879b          	addiw	a5,a5,1
    80200d88:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
    80200d8c:	fe042783          	lw	a5,-32(s0)
    80200d90:	fff7879b          	addiw	a5,a5,-1
    80200d94:	fef42023          	sw	a5,-32(s0)
    80200d98:	fe042783          	lw	a5,-32(s0)
    80200d9c:	0007879b          	sext.w	a5,a5
    80200da0:	fcf04ae3          	bgtz	a5,80200d74 <print_dec_int+0x1c8>
    }

    if (has_sign_char) {
    80200da4:	fd744783          	lbu	a5,-41(s0)
    80200da8:	0ff7f793          	zext.b	a5,a5
    80200dac:	04078463          	beqz	a5,80200df4 <print_dec_int+0x248>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
    80200db0:	fef44783          	lbu	a5,-17(s0)
    80200db4:	0ff7f793          	zext.b	a5,a5
    80200db8:	00078663          	beqz	a5,80200dc4 <print_dec_int+0x218>
    80200dbc:	02d00793          	li	a5,45
    80200dc0:	01c0006f          	j	80200ddc <print_dec_int+0x230>
    80200dc4:	f9043783          	ld	a5,-112(s0)
    80200dc8:	0057c783          	lbu	a5,5(a5)
    80200dcc:	00078663          	beqz	a5,80200dd8 <print_dec_int+0x22c>
    80200dd0:	02b00793          	li	a5,43
    80200dd4:	0080006f          	j	80200ddc <print_dec_int+0x230>
    80200dd8:	02000793          	li	a5,32
    80200ddc:	fa843703          	ld	a4,-88(s0)
    80200de0:	00078513          	mv	a0,a5
    80200de4:	000700e7          	jalr	a4
        ++written;
    80200de8:	fe442783          	lw	a5,-28(s0)
    80200dec:	0017879b          	addiw	a5,a5,1
    80200df0:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80200df4:	fe842783          	lw	a5,-24(s0)
    80200df8:	fcf42e23          	sw	a5,-36(s0)
    80200dfc:	0280006f          	j	80200e24 <print_dec_int+0x278>
        putch('0');
    80200e00:	fa843783          	ld	a5,-88(s0)
    80200e04:	03000513          	li	a0,48
    80200e08:	000780e7          	jalr	a5
        ++written;
    80200e0c:	fe442783          	lw	a5,-28(s0)
    80200e10:	0017879b          	addiw	a5,a5,1
    80200e14:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
    80200e18:	fdc42783          	lw	a5,-36(s0)
    80200e1c:	0017879b          	addiw	a5,a5,1
    80200e20:	fcf42e23          	sw	a5,-36(s0)
    80200e24:	f9043783          	ld	a5,-112(s0)
    80200e28:	00c7a703          	lw	a4,12(a5)
    80200e2c:	fd744783          	lbu	a5,-41(s0)
    80200e30:	0007879b          	sext.w	a5,a5
    80200e34:	40f707bb          	subw	a5,a4,a5
    80200e38:	0007871b          	sext.w	a4,a5
    80200e3c:	fdc42783          	lw	a5,-36(s0)
    80200e40:	0007879b          	sext.w	a5,a5
    80200e44:	fae7cee3          	blt	a5,a4,80200e00 <print_dec_int+0x254>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
    80200e48:	fe842783          	lw	a5,-24(s0)
    80200e4c:	fff7879b          	addiw	a5,a5,-1
    80200e50:	fcf42c23          	sw	a5,-40(s0)
    80200e54:	03c0006f          	j	80200e90 <print_dec_int+0x2e4>
        putch(buf[i]);
    80200e58:	fd842783          	lw	a5,-40(s0)
    80200e5c:	ff078793          	addi	a5,a5,-16
    80200e60:	008787b3          	add	a5,a5,s0
    80200e64:	fc87c783          	lbu	a5,-56(a5)
    80200e68:	0007871b          	sext.w	a4,a5
    80200e6c:	fa843783          	ld	a5,-88(s0)
    80200e70:	00070513          	mv	a0,a4
    80200e74:	000780e7          	jalr	a5
        ++written;
    80200e78:	fe442783          	lw	a5,-28(s0)
    80200e7c:	0017879b          	addiw	a5,a5,1
    80200e80:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
    80200e84:	fd842783          	lw	a5,-40(s0)
    80200e88:	fff7879b          	addiw	a5,a5,-1
    80200e8c:	fcf42c23          	sw	a5,-40(s0)
    80200e90:	fd842783          	lw	a5,-40(s0)
    80200e94:	0007879b          	sext.w	a5,a5
    80200e98:	fc07d0e3          	bgez	a5,80200e58 <print_dec_int+0x2ac>
    }

    return written;
    80200e9c:	fe442783          	lw	a5,-28(s0)
}
    80200ea0:	00078513          	mv	a0,a5
    80200ea4:	06813083          	ld	ra,104(sp)
    80200ea8:	06013403          	ld	s0,96(sp)
    80200eac:	07010113          	addi	sp,sp,112
    80200eb0:	00008067          	ret

0000000080200eb4 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
    80200eb4:	f4010113          	addi	sp,sp,-192
    80200eb8:	0a113c23          	sd	ra,184(sp)
    80200ebc:	0a813823          	sd	s0,176(sp)
    80200ec0:	0c010413          	addi	s0,sp,192
    80200ec4:	f4a43c23          	sd	a0,-168(s0)
    80200ec8:	f4b43823          	sd	a1,-176(s0)
    80200ecc:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
    80200ed0:	f8043023          	sd	zero,-128(s0)
    80200ed4:	f8043423          	sd	zero,-120(s0)

    int written = 0;
    80200ed8:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
    80200edc:	7a40006f          	j	80201680 <vprintfmt+0x7cc>
        if (flags.in_format) {
    80200ee0:	f8044783          	lbu	a5,-128(s0)
    80200ee4:	72078e63          	beqz	a5,80201620 <vprintfmt+0x76c>
            if (*fmt == '#') {
    80200ee8:	f5043783          	ld	a5,-176(s0)
    80200eec:	0007c783          	lbu	a5,0(a5)
    80200ef0:	00078713          	mv	a4,a5
    80200ef4:	02300793          	li	a5,35
    80200ef8:	00f71863          	bne	a4,a5,80200f08 <vprintfmt+0x54>
                flags.sharpflag = true;
    80200efc:	00100793          	li	a5,1
    80200f00:	f8f40123          	sb	a5,-126(s0)
    80200f04:	7700006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == '0') {
    80200f08:	f5043783          	ld	a5,-176(s0)
    80200f0c:	0007c783          	lbu	a5,0(a5)
    80200f10:	00078713          	mv	a4,a5
    80200f14:	03000793          	li	a5,48
    80200f18:	00f71863          	bne	a4,a5,80200f28 <vprintfmt+0x74>
                flags.zeroflag = true;
    80200f1c:	00100793          	li	a5,1
    80200f20:	f8f401a3          	sb	a5,-125(s0)
    80200f24:	7500006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
    80200f28:	f5043783          	ld	a5,-176(s0)
    80200f2c:	0007c783          	lbu	a5,0(a5)
    80200f30:	00078713          	mv	a4,a5
    80200f34:	06c00793          	li	a5,108
    80200f38:	04f70063          	beq	a4,a5,80200f78 <vprintfmt+0xc4>
    80200f3c:	f5043783          	ld	a5,-176(s0)
    80200f40:	0007c783          	lbu	a5,0(a5)
    80200f44:	00078713          	mv	a4,a5
    80200f48:	07a00793          	li	a5,122
    80200f4c:	02f70663          	beq	a4,a5,80200f78 <vprintfmt+0xc4>
    80200f50:	f5043783          	ld	a5,-176(s0)
    80200f54:	0007c783          	lbu	a5,0(a5)
    80200f58:	00078713          	mv	a4,a5
    80200f5c:	07400793          	li	a5,116
    80200f60:	00f70c63          	beq	a4,a5,80200f78 <vprintfmt+0xc4>
    80200f64:	f5043783          	ld	a5,-176(s0)
    80200f68:	0007c783          	lbu	a5,0(a5)
    80200f6c:	00078713          	mv	a4,a5
    80200f70:	06a00793          	li	a5,106
    80200f74:	00f71863          	bne	a4,a5,80200f84 <vprintfmt+0xd0>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
    80200f78:	00100793          	li	a5,1
    80200f7c:	f8f400a3          	sb	a5,-127(s0)
    80200f80:	6f40006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == '+') {
    80200f84:	f5043783          	ld	a5,-176(s0)
    80200f88:	0007c783          	lbu	a5,0(a5)
    80200f8c:	00078713          	mv	a4,a5
    80200f90:	02b00793          	li	a5,43
    80200f94:	00f71863          	bne	a4,a5,80200fa4 <vprintfmt+0xf0>
                flags.sign = true;
    80200f98:	00100793          	li	a5,1
    80200f9c:	f8f402a3          	sb	a5,-123(s0)
    80200fa0:	6d40006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == ' ') {
    80200fa4:	f5043783          	ld	a5,-176(s0)
    80200fa8:	0007c783          	lbu	a5,0(a5)
    80200fac:	00078713          	mv	a4,a5
    80200fb0:	02000793          	li	a5,32
    80200fb4:	00f71863          	bne	a4,a5,80200fc4 <vprintfmt+0x110>
                flags.spaceflag = true;
    80200fb8:	00100793          	li	a5,1
    80200fbc:	f8f40223          	sb	a5,-124(s0)
    80200fc0:	6b40006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == '*') {
    80200fc4:	f5043783          	ld	a5,-176(s0)
    80200fc8:	0007c783          	lbu	a5,0(a5)
    80200fcc:	00078713          	mv	a4,a5
    80200fd0:	02a00793          	li	a5,42
    80200fd4:	00f71e63          	bne	a4,a5,80200ff0 <vprintfmt+0x13c>
                flags.width = va_arg(vl, int);
    80200fd8:	f4843783          	ld	a5,-184(s0)
    80200fdc:	00878713          	addi	a4,a5,8
    80200fe0:	f4e43423          	sd	a4,-184(s0)
    80200fe4:	0007a783          	lw	a5,0(a5)
    80200fe8:	f8f42423          	sw	a5,-120(s0)
    80200fec:	6880006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt >= '1' && *fmt <= '9') {
    80200ff0:	f5043783          	ld	a5,-176(s0)
    80200ff4:	0007c783          	lbu	a5,0(a5)
    80200ff8:	00078713          	mv	a4,a5
    80200ffc:	03000793          	li	a5,48
    80201000:	04e7f663          	bgeu	a5,a4,8020104c <vprintfmt+0x198>
    80201004:	f5043783          	ld	a5,-176(s0)
    80201008:	0007c783          	lbu	a5,0(a5)
    8020100c:	00078713          	mv	a4,a5
    80201010:	03900793          	li	a5,57
    80201014:	02e7ec63          	bltu	a5,a4,8020104c <vprintfmt+0x198>
                flags.width = strtol(fmt, (char **)&fmt, 10);
    80201018:	f5043783          	ld	a5,-176(s0)
    8020101c:	f5040713          	addi	a4,s0,-176
    80201020:	00a00613          	li	a2,10
    80201024:	00070593          	mv	a1,a4
    80201028:	00078513          	mv	a0,a5
    8020102c:	88dff0ef          	jal	802008b8 <strtol>
    80201030:	00050793          	mv	a5,a0
    80201034:	0007879b          	sext.w	a5,a5
    80201038:	f8f42423          	sw	a5,-120(s0)
                fmt--;
    8020103c:	f5043783          	ld	a5,-176(s0)
    80201040:	fff78793          	addi	a5,a5,-1
    80201044:	f4f43823          	sd	a5,-176(s0)
    80201048:	62c0006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == '.') {
    8020104c:	f5043783          	ld	a5,-176(s0)
    80201050:	0007c783          	lbu	a5,0(a5)
    80201054:	00078713          	mv	a4,a5
    80201058:	02e00793          	li	a5,46
    8020105c:	06f71863          	bne	a4,a5,802010cc <vprintfmt+0x218>
                fmt++;
    80201060:	f5043783          	ld	a5,-176(s0)
    80201064:	00178793          	addi	a5,a5,1
    80201068:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
    8020106c:	f5043783          	ld	a5,-176(s0)
    80201070:	0007c783          	lbu	a5,0(a5)
    80201074:	00078713          	mv	a4,a5
    80201078:	02a00793          	li	a5,42
    8020107c:	00f71e63          	bne	a4,a5,80201098 <vprintfmt+0x1e4>
                    flags.prec = va_arg(vl, int);
    80201080:	f4843783          	ld	a5,-184(s0)
    80201084:	00878713          	addi	a4,a5,8
    80201088:	f4e43423          	sd	a4,-184(s0)
    8020108c:	0007a783          	lw	a5,0(a5)
    80201090:	f8f42623          	sw	a5,-116(s0)
    80201094:	5e00006f          	j	80201674 <vprintfmt+0x7c0>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
    80201098:	f5043783          	ld	a5,-176(s0)
    8020109c:	f5040713          	addi	a4,s0,-176
    802010a0:	00a00613          	li	a2,10
    802010a4:	00070593          	mv	a1,a4
    802010a8:	00078513          	mv	a0,a5
    802010ac:	80dff0ef          	jal	802008b8 <strtol>
    802010b0:	00050793          	mv	a5,a0
    802010b4:	0007879b          	sext.w	a5,a5
    802010b8:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
    802010bc:	f5043783          	ld	a5,-176(s0)
    802010c0:	fff78793          	addi	a5,a5,-1
    802010c4:	f4f43823          	sd	a5,-176(s0)
    802010c8:	5ac0006f          	j	80201674 <vprintfmt+0x7c0>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    802010cc:	f5043783          	ld	a5,-176(s0)
    802010d0:	0007c783          	lbu	a5,0(a5)
    802010d4:	00078713          	mv	a4,a5
    802010d8:	07800793          	li	a5,120
    802010dc:	02f70663          	beq	a4,a5,80201108 <vprintfmt+0x254>
    802010e0:	f5043783          	ld	a5,-176(s0)
    802010e4:	0007c783          	lbu	a5,0(a5)
    802010e8:	00078713          	mv	a4,a5
    802010ec:	05800793          	li	a5,88
    802010f0:	00f70c63          	beq	a4,a5,80201108 <vprintfmt+0x254>
    802010f4:	f5043783          	ld	a5,-176(s0)
    802010f8:	0007c783          	lbu	a5,0(a5)
    802010fc:	00078713          	mv	a4,a5
    80201100:	07000793          	li	a5,112
    80201104:	30f71263          	bne	a4,a5,80201408 <vprintfmt+0x554>
                bool is_long = *fmt == 'p' || flags.longflag;
    80201108:	f5043783          	ld	a5,-176(s0)
    8020110c:	0007c783          	lbu	a5,0(a5)
    80201110:	00078713          	mv	a4,a5
    80201114:	07000793          	li	a5,112
    80201118:	00f70663          	beq	a4,a5,80201124 <vprintfmt+0x270>
    8020111c:	f8144783          	lbu	a5,-127(s0)
    80201120:	00078663          	beqz	a5,8020112c <vprintfmt+0x278>
    80201124:	00100793          	li	a5,1
    80201128:	0080006f          	j	80201130 <vprintfmt+0x27c>
    8020112c:	00000793          	li	a5,0
    80201130:	faf403a3          	sb	a5,-89(s0)
    80201134:	fa744783          	lbu	a5,-89(s0)
    80201138:	0017f793          	andi	a5,a5,1
    8020113c:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
    80201140:	fa744783          	lbu	a5,-89(s0)
    80201144:	0ff7f793          	zext.b	a5,a5
    80201148:	00078c63          	beqz	a5,80201160 <vprintfmt+0x2ac>
    8020114c:	f4843783          	ld	a5,-184(s0)
    80201150:	00878713          	addi	a4,a5,8
    80201154:	f4e43423          	sd	a4,-184(s0)
    80201158:	0007b783          	ld	a5,0(a5)
    8020115c:	01c0006f          	j	80201178 <vprintfmt+0x2c4>
    80201160:	f4843783          	ld	a5,-184(s0)
    80201164:	00878713          	addi	a4,a5,8
    80201168:	f4e43423          	sd	a4,-184(s0)
    8020116c:	0007a783          	lw	a5,0(a5)
    80201170:	02079793          	slli	a5,a5,0x20
    80201174:	0207d793          	srli	a5,a5,0x20
    80201178:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
    8020117c:	f8c42783          	lw	a5,-116(s0)
    80201180:	02079463          	bnez	a5,802011a8 <vprintfmt+0x2f4>
    80201184:	fe043783          	ld	a5,-32(s0)
    80201188:	02079063          	bnez	a5,802011a8 <vprintfmt+0x2f4>
    8020118c:	f5043783          	ld	a5,-176(s0)
    80201190:	0007c783          	lbu	a5,0(a5)
    80201194:	00078713          	mv	a4,a5
    80201198:	07000793          	li	a5,112
    8020119c:	00f70663          	beq	a4,a5,802011a8 <vprintfmt+0x2f4>
                    flags.in_format = false;
    802011a0:	f8040023          	sb	zero,-128(s0)
    802011a4:	4d00006f          	j	80201674 <vprintfmt+0x7c0>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
    802011a8:	f5043783          	ld	a5,-176(s0)
    802011ac:	0007c783          	lbu	a5,0(a5)
    802011b0:	00078713          	mv	a4,a5
    802011b4:	07000793          	li	a5,112
    802011b8:	00f70a63          	beq	a4,a5,802011cc <vprintfmt+0x318>
    802011bc:	f8244783          	lbu	a5,-126(s0)
    802011c0:	00078a63          	beqz	a5,802011d4 <vprintfmt+0x320>
    802011c4:	fe043783          	ld	a5,-32(s0)
    802011c8:	00078663          	beqz	a5,802011d4 <vprintfmt+0x320>
    802011cc:	00100793          	li	a5,1
    802011d0:	0080006f          	j	802011d8 <vprintfmt+0x324>
    802011d4:	00000793          	li	a5,0
    802011d8:	faf40323          	sb	a5,-90(s0)
    802011dc:	fa644783          	lbu	a5,-90(s0)
    802011e0:	0017f793          	andi	a5,a5,1
    802011e4:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
    802011e8:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
    802011ec:	f5043783          	ld	a5,-176(s0)
    802011f0:	0007c783          	lbu	a5,0(a5)
    802011f4:	00078713          	mv	a4,a5
    802011f8:	05800793          	li	a5,88
    802011fc:	00f71863          	bne	a4,a5,8020120c <vprintfmt+0x358>
    80201200:	00001797          	auipc	a5,0x1
    80201204:	f4878793          	addi	a5,a5,-184 # 80202148 <upperxdigits.1>
    80201208:	00c0006f          	j	80201214 <vprintfmt+0x360>
    8020120c:	00001797          	auipc	a5,0x1
    80201210:	f5478793          	addi	a5,a5,-172 # 80202160 <lowerxdigits.0>
    80201214:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
    80201218:	fe043783          	ld	a5,-32(s0)
    8020121c:	00f7f793          	andi	a5,a5,15
    80201220:	f9843703          	ld	a4,-104(s0)
    80201224:	00f70733          	add	a4,a4,a5
    80201228:	fdc42783          	lw	a5,-36(s0)
    8020122c:	0017869b          	addiw	a3,a5,1
    80201230:	fcd42e23          	sw	a3,-36(s0)
    80201234:	00074703          	lbu	a4,0(a4)
    80201238:	ff078793          	addi	a5,a5,-16
    8020123c:	008787b3          	add	a5,a5,s0
    80201240:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
    80201244:	fe043783          	ld	a5,-32(s0)
    80201248:	0047d793          	srli	a5,a5,0x4
    8020124c:	fef43023          	sd	a5,-32(s0)
                } while (num);
    80201250:	fe043783          	ld	a5,-32(s0)
    80201254:	fc0792e3          	bnez	a5,80201218 <vprintfmt+0x364>

                if (flags.prec == -1 && flags.zeroflag) {
    80201258:	f8c42783          	lw	a5,-116(s0)
    8020125c:	00078713          	mv	a4,a5
    80201260:	fff00793          	li	a5,-1
    80201264:	02f71663          	bne	a4,a5,80201290 <vprintfmt+0x3dc>
    80201268:	f8344783          	lbu	a5,-125(s0)
    8020126c:	02078263          	beqz	a5,80201290 <vprintfmt+0x3dc>
                    flags.prec = flags.width - 2 * prefix;
    80201270:	f8842703          	lw	a4,-120(s0)
    80201274:	fa644783          	lbu	a5,-90(s0)
    80201278:	0007879b          	sext.w	a5,a5
    8020127c:	0017979b          	slliw	a5,a5,0x1
    80201280:	0007879b          	sext.w	a5,a5
    80201284:	40f707bb          	subw	a5,a4,a5
    80201288:	0007879b          	sext.w	a5,a5
    8020128c:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201290:	f8842703          	lw	a4,-120(s0)
    80201294:	fa644783          	lbu	a5,-90(s0)
    80201298:	0007879b          	sext.w	a5,a5
    8020129c:	0017979b          	slliw	a5,a5,0x1
    802012a0:	0007879b          	sext.w	a5,a5
    802012a4:	40f707bb          	subw	a5,a4,a5
    802012a8:	0007871b          	sext.w	a4,a5
    802012ac:	fdc42783          	lw	a5,-36(s0)
    802012b0:	f8f42a23          	sw	a5,-108(s0)
    802012b4:	f8c42783          	lw	a5,-116(s0)
    802012b8:	f8f42823          	sw	a5,-112(s0)
    802012bc:	f9442783          	lw	a5,-108(s0)
    802012c0:	00078593          	mv	a1,a5
    802012c4:	f9042783          	lw	a5,-112(s0)
    802012c8:	00078613          	mv	a2,a5
    802012cc:	0006069b          	sext.w	a3,a2
    802012d0:	0005879b          	sext.w	a5,a1
    802012d4:	00f6d463          	bge	a3,a5,802012dc <vprintfmt+0x428>
    802012d8:	00058613          	mv	a2,a1
    802012dc:	0006079b          	sext.w	a5,a2
    802012e0:	40f707bb          	subw	a5,a4,a5
    802012e4:	fcf42c23          	sw	a5,-40(s0)
    802012e8:	0280006f          	j	80201310 <vprintfmt+0x45c>
                    putch(' ');
    802012ec:	f5843783          	ld	a5,-168(s0)
    802012f0:	02000513          	li	a0,32
    802012f4:	000780e7          	jalr	a5
                    ++written;
    802012f8:	fec42783          	lw	a5,-20(s0)
    802012fc:	0017879b          	addiw	a5,a5,1
    80201300:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
    80201304:	fd842783          	lw	a5,-40(s0)
    80201308:	fff7879b          	addiw	a5,a5,-1
    8020130c:	fcf42c23          	sw	a5,-40(s0)
    80201310:	fd842783          	lw	a5,-40(s0)
    80201314:	0007879b          	sext.w	a5,a5
    80201318:	fcf04ae3          	bgtz	a5,802012ec <vprintfmt+0x438>
                }

                if (prefix) {
    8020131c:	fa644783          	lbu	a5,-90(s0)
    80201320:	0ff7f793          	zext.b	a5,a5
    80201324:	04078463          	beqz	a5,8020136c <vprintfmt+0x4b8>
                    putch('0');
    80201328:	f5843783          	ld	a5,-168(s0)
    8020132c:	03000513          	li	a0,48
    80201330:	000780e7          	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
    80201334:	f5043783          	ld	a5,-176(s0)
    80201338:	0007c783          	lbu	a5,0(a5)
    8020133c:	00078713          	mv	a4,a5
    80201340:	05800793          	li	a5,88
    80201344:	00f71663          	bne	a4,a5,80201350 <vprintfmt+0x49c>
    80201348:	05800793          	li	a5,88
    8020134c:	0080006f          	j	80201354 <vprintfmt+0x4a0>
    80201350:	07800793          	li	a5,120
    80201354:	f5843703          	ld	a4,-168(s0)
    80201358:	00078513          	mv	a0,a5
    8020135c:	000700e7          	jalr	a4
                    written += 2;
    80201360:	fec42783          	lw	a5,-20(s0)
    80201364:	0027879b          	addiw	a5,a5,2
    80201368:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
    8020136c:	fdc42783          	lw	a5,-36(s0)
    80201370:	fcf42a23          	sw	a5,-44(s0)
    80201374:	0280006f          	j	8020139c <vprintfmt+0x4e8>
                    putch('0');
    80201378:	f5843783          	ld	a5,-168(s0)
    8020137c:	03000513          	li	a0,48
    80201380:	000780e7          	jalr	a5
                    ++written;
    80201384:	fec42783          	lw	a5,-20(s0)
    80201388:	0017879b          	addiw	a5,a5,1
    8020138c:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
    80201390:	fd442783          	lw	a5,-44(s0)
    80201394:	0017879b          	addiw	a5,a5,1
    80201398:	fcf42a23          	sw	a5,-44(s0)
    8020139c:	f8c42703          	lw	a4,-116(s0)
    802013a0:	fd442783          	lw	a5,-44(s0)
    802013a4:	0007879b          	sext.w	a5,a5
    802013a8:	fce7c8e3          	blt	a5,a4,80201378 <vprintfmt+0x4c4>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
    802013ac:	fdc42783          	lw	a5,-36(s0)
    802013b0:	fff7879b          	addiw	a5,a5,-1
    802013b4:	fcf42823          	sw	a5,-48(s0)
    802013b8:	03c0006f          	j	802013f4 <vprintfmt+0x540>
                    putch(buf[i]);
    802013bc:	fd042783          	lw	a5,-48(s0)
    802013c0:	ff078793          	addi	a5,a5,-16
    802013c4:	008787b3          	add	a5,a5,s0
    802013c8:	f807c783          	lbu	a5,-128(a5)
    802013cc:	0007871b          	sext.w	a4,a5
    802013d0:	f5843783          	ld	a5,-168(s0)
    802013d4:	00070513          	mv	a0,a4
    802013d8:	000780e7          	jalr	a5
                    ++written;
    802013dc:	fec42783          	lw	a5,-20(s0)
    802013e0:	0017879b          	addiw	a5,a5,1
    802013e4:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
    802013e8:	fd042783          	lw	a5,-48(s0)
    802013ec:	fff7879b          	addiw	a5,a5,-1
    802013f0:	fcf42823          	sw	a5,-48(s0)
    802013f4:	fd042783          	lw	a5,-48(s0)
    802013f8:	0007879b          	sext.w	a5,a5
    802013fc:	fc07d0e3          	bgez	a5,802013bc <vprintfmt+0x508>
                }

                flags.in_format = false;
    80201400:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
    80201404:	2700006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    80201408:	f5043783          	ld	a5,-176(s0)
    8020140c:	0007c783          	lbu	a5,0(a5)
    80201410:	00078713          	mv	a4,a5
    80201414:	06400793          	li	a5,100
    80201418:	02f70663          	beq	a4,a5,80201444 <vprintfmt+0x590>
    8020141c:	f5043783          	ld	a5,-176(s0)
    80201420:	0007c783          	lbu	a5,0(a5)
    80201424:	00078713          	mv	a4,a5
    80201428:	06900793          	li	a5,105
    8020142c:	00f70c63          	beq	a4,a5,80201444 <vprintfmt+0x590>
    80201430:	f5043783          	ld	a5,-176(s0)
    80201434:	0007c783          	lbu	a5,0(a5)
    80201438:	00078713          	mv	a4,a5
    8020143c:	07500793          	li	a5,117
    80201440:	08f71063          	bne	a4,a5,802014c0 <vprintfmt+0x60c>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
    80201444:	f8144783          	lbu	a5,-127(s0)
    80201448:	00078c63          	beqz	a5,80201460 <vprintfmt+0x5ac>
    8020144c:	f4843783          	ld	a5,-184(s0)
    80201450:	00878713          	addi	a4,a5,8
    80201454:	f4e43423          	sd	a4,-184(s0)
    80201458:	0007b783          	ld	a5,0(a5)
    8020145c:	0140006f          	j	80201470 <vprintfmt+0x5bc>
    80201460:	f4843783          	ld	a5,-184(s0)
    80201464:	00878713          	addi	a4,a5,8
    80201468:	f4e43423          	sd	a4,-184(s0)
    8020146c:	0007a783          	lw	a5,0(a5)
    80201470:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
    80201474:	fa843583          	ld	a1,-88(s0)
    80201478:	f5043783          	ld	a5,-176(s0)
    8020147c:	0007c783          	lbu	a5,0(a5)
    80201480:	0007871b          	sext.w	a4,a5
    80201484:	07500793          	li	a5,117
    80201488:	40f707b3          	sub	a5,a4,a5
    8020148c:	00f037b3          	snez	a5,a5
    80201490:	0ff7f793          	zext.b	a5,a5
    80201494:	f8040713          	addi	a4,s0,-128
    80201498:	00070693          	mv	a3,a4
    8020149c:	00078613          	mv	a2,a5
    802014a0:	f5843503          	ld	a0,-168(s0)
    802014a4:	f08ff0ef          	jal	80200bac <print_dec_int>
    802014a8:	00050793          	mv	a5,a0
    802014ac:	fec42703          	lw	a4,-20(s0)
    802014b0:	00f707bb          	addw	a5,a4,a5
    802014b4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802014b8:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
    802014bc:	1b80006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == 'n') {
    802014c0:	f5043783          	ld	a5,-176(s0)
    802014c4:	0007c783          	lbu	a5,0(a5)
    802014c8:	00078713          	mv	a4,a5
    802014cc:	06e00793          	li	a5,110
    802014d0:	04f71c63          	bne	a4,a5,80201528 <vprintfmt+0x674>
                if (flags.longflag) {
    802014d4:	f8144783          	lbu	a5,-127(s0)
    802014d8:	02078463          	beqz	a5,80201500 <vprintfmt+0x64c>
                    long *n = va_arg(vl, long *);
    802014dc:	f4843783          	ld	a5,-184(s0)
    802014e0:	00878713          	addi	a4,a5,8
    802014e4:	f4e43423          	sd	a4,-184(s0)
    802014e8:	0007b783          	ld	a5,0(a5)
    802014ec:	faf43823          	sd	a5,-80(s0)
                    *n = written;
    802014f0:	fec42703          	lw	a4,-20(s0)
    802014f4:	fb043783          	ld	a5,-80(s0)
    802014f8:	00e7b023          	sd	a4,0(a5)
    802014fc:	0240006f          	j	80201520 <vprintfmt+0x66c>
                } else {
                    int *n = va_arg(vl, int *);
    80201500:	f4843783          	ld	a5,-184(s0)
    80201504:	00878713          	addi	a4,a5,8
    80201508:	f4e43423          	sd	a4,-184(s0)
    8020150c:	0007b783          	ld	a5,0(a5)
    80201510:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
    80201514:	fb843783          	ld	a5,-72(s0)
    80201518:	fec42703          	lw	a4,-20(s0)
    8020151c:	00e7a023          	sw	a4,0(a5)
                }
                flags.in_format = false;
    80201520:	f8040023          	sb	zero,-128(s0)
    80201524:	1500006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == 's') {
    80201528:	f5043783          	ld	a5,-176(s0)
    8020152c:	0007c783          	lbu	a5,0(a5)
    80201530:	00078713          	mv	a4,a5
    80201534:	07300793          	li	a5,115
    80201538:	02f71e63          	bne	a4,a5,80201574 <vprintfmt+0x6c0>
                const char *s = va_arg(vl, const char *);
    8020153c:	f4843783          	ld	a5,-184(s0)
    80201540:	00878713          	addi	a4,a5,8
    80201544:	f4e43423          	sd	a4,-184(s0)
    80201548:	0007b783          	ld	a5,0(a5)
    8020154c:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
    80201550:	fc043583          	ld	a1,-64(s0)
    80201554:	f5843503          	ld	a0,-168(s0)
    80201558:	dccff0ef          	jal	80200b24 <puts_wo_nl>
    8020155c:	00050793          	mv	a5,a0
    80201560:	fec42703          	lw	a4,-20(s0)
    80201564:	00f707bb          	addw	a5,a4,a5
    80201568:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    8020156c:	f8040023          	sb	zero,-128(s0)
    80201570:	1040006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == 'c') {
    80201574:	f5043783          	ld	a5,-176(s0)
    80201578:	0007c783          	lbu	a5,0(a5)
    8020157c:	00078713          	mv	a4,a5
    80201580:	06300793          	li	a5,99
    80201584:	02f71e63          	bne	a4,a5,802015c0 <vprintfmt+0x70c>
                int ch = va_arg(vl, int);
    80201588:	f4843783          	ld	a5,-184(s0)
    8020158c:	00878713          	addi	a4,a5,8
    80201590:	f4e43423          	sd	a4,-184(s0)
    80201594:	0007a783          	lw	a5,0(a5)
    80201598:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
    8020159c:	fcc42703          	lw	a4,-52(s0)
    802015a0:	f5843783          	ld	a5,-168(s0)
    802015a4:	00070513          	mv	a0,a4
    802015a8:	000780e7          	jalr	a5
                ++written;
    802015ac:	fec42783          	lw	a5,-20(s0)
    802015b0:	0017879b          	addiw	a5,a5,1
    802015b4:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802015b8:	f8040023          	sb	zero,-128(s0)
    802015bc:	0b80006f          	j	80201674 <vprintfmt+0x7c0>
            } else if (*fmt == '%') {
    802015c0:	f5043783          	ld	a5,-176(s0)
    802015c4:	0007c783          	lbu	a5,0(a5)
    802015c8:	00078713          	mv	a4,a5
    802015cc:	02500793          	li	a5,37
    802015d0:	02f71263          	bne	a4,a5,802015f4 <vprintfmt+0x740>
                putch('%');
    802015d4:	f5843783          	ld	a5,-168(s0)
    802015d8:	02500513          	li	a0,37
    802015dc:	000780e7          	jalr	a5
                ++written;
    802015e0:	fec42783          	lw	a5,-20(s0)
    802015e4:	0017879b          	addiw	a5,a5,1
    802015e8:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    802015ec:	f8040023          	sb	zero,-128(s0)
    802015f0:	0840006f          	j	80201674 <vprintfmt+0x7c0>
            } else {
                putch(*fmt);
    802015f4:	f5043783          	ld	a5,-176(s0)
    802015f8:	0007c783          	lbu	a5,0(a5)
    802015fc:	0007871b          	sext.w	a4,a5
    80201600:	f5843783          	ld	a5,-168(s0)
    80201604:	00070513          	mv	a0,a4
    80201608:	000780e7          	jalr	a5
                ++written;
    8020160c:	fec42783          	lw	a5,-20(s0)
    80201610:	0017879b          	addiw	a5,a5,1
    80201614:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
    80201618:	f8040023          	sb	zero,-128(s0)
    8020161c:	0580006f          	j	80201674 <vprintfmt+0x7c0>
            }
        } else if (*fmt == '%') {
    80201620:	f5043783          	ld	a5,-176(s0)
    80201624:	0007c783          	lbu	a5,0(a5)
    80201628:	00078713          	mv	a4,a5
    8020162c:	02500793          	li	a5,37
    80201630:	02f71063          	bne	a4,a5,80201650 <vprintfmt+0x79c>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
    80201634:	f8043023          	sd	zero,-128(s0)
    80201638:	f8043423          	sd	zero,-120(s0)
    8020163c:	00100793          	li	a5,1
    80201640:	f8f40023          	sb	a5,-128(s0)
    80201644:	fff00793          	li	a5,-1
    80201648:	f8f42623          	sw	a5,-116(s0)
    8020164c:	0280006f          	j	80201674 <vprintfmt+0x7c0>
        } else {
            putch(*fmt);
    80201650:	f5043783          	ld	a5,-176(s0)
    80201654:	0007c783          	lbu	a5,0(a5)
    80201658:	0007871b          	sext.w	a4,a5
    8020165c:	f5843783          	ld	a5,-168(s0)
    80201660:	00070513          	mv	a0,a4
    80201664:	000780e7          	jalr	a5
            ++written;
    80201668:	fec42783          	lw	a5,-20(s0)
    8020166c:	0017879b          	addiw	a5,a5,1
    80201670:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
    80201674:	f5043783          	ld	a5,-176(s0)
    80201678:	00178793          	addi	a5,a5,1
    8020167c:	f4f43823          	sd	a5,-176(s0)
    80201680:	f5043783          	ld	a5,-176(s0)
    80201684:	0007c783          	lbu	a5,0(a5)
    80201688:	84079ce3          	bnez	a5,80200ee0 <vprintfmt+0x2c>
        }
    }

    return written;
    8020168c:	fec42783          	lw	a5,-20(s0)
}
    80201690:	00078513          	mv	a0,a5
    80201694:	0b813083          	ld	ra,184(sp)
    80201698:	0b013403          	ld	s0,176(sp)
    8020169c:	0c010113          	addi	sp,sp,192
    802016a0:	00008067          	ret

00000000802016a4 <printk>:

int printk(const char* s, ...) {
    802016a4:	f9010113          	addi	sp,sp,-112
    802016a8:	02113423          	sd	ra,40(sp)
    802016ac:	02813023          	sd	s0,32(sp)
    802016b0:	03010413          	addi	s0,sp,48
    802016b4:	fca43c23          	sd	a0,-40(s0)
    802016b8:	00b43423          	sd	a1,8(s0)
    802016bc:	00c43823          	sd	a2,16(s0)
    802016c0:	00d43c23          	sd	a3,24(s0)
    802016c4:	02e43023          	sd	a4,32(s0)
    802016c8:	02f43423          	sd	a5,40(s0)
    802016cc:	03043823          	sd	a6,48(s0)
    802016d0:	03143c23          	sd	a7,56(s0)
    int res = 0;
    802016d4:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
    802016d8:	04040793          	addi	a5,s0,64
    802016dc:	fcf43823          	sd	a5,-48(s0)
    802016e0:	fd043783          	ld	a5,-48(s0)
    802016e4:	fc878793          	addi	a5,a5,-56
    802016e8:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
    802016ec:	fe043783          	ld	a5,-32(s0)
    802016f0:	00078613          	mv	a2,a5
    802016f4:	fd843583          	ld	a1,-40(s0)
    802016f8:	fffff517          	auipc	a0,0xfffff
    802016fc:	11850513          	addi	a0,a0,280 # 80200810 <putc>
    80201700:	fb4ff0ef          	jal	80200eb4 <vprintfmt>
    80201704:	00050793          	mv	a5,a0
    80201708:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
    8020170c:	fec42783          	lw	a5,-20(s0)
}
    80201710:	00078513          	mv	a0,a5
    80201714:	02813083          	ld	ra,40(sp)
    80201718:	02013403          	ld	s0,32(sp)
    8020171c:	07010113          	addi	sp,sp,112
    80201720:	00008067          	ret
