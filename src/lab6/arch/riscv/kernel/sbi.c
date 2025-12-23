#include "stdint.h"
#include "sbi.h"

#define SBI_EXT_TIME 0x54494d45UL
#define SBI_EXT_CONSOLE 0x4442434eUL
#define SBI_EXT_SRST 0x53525354UL

/*
GCC 不支持在内联汇编中使用 . 分隔的符号名称（如 [ret.error]），这是非法的操作数命名方式。
将结构体成员通过临时变量分别处理，避免使用带点号的命名；或改用合法命名并手动拆分赋值。
*/
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
    //#error Unimplemented
    struct sbiret ret;
    uint64_t error;
    uint64_t value;

    asm volatile(
        "mv a7, %[eid]\n"
        "mv a6, %[fid]\n"
        "mv a0, %[arg0]\n"
        "mv a1, %[arg1]\n"
        "mv a2, %[arg2]\n"
        "mv a3, %[arg3]\n"
        "mv a4, %[arg4]\n"
        "mv a5, %[arg5]\n"
        "ecall\n"
        "mv %[error], a0\n"
        "mv %[value], a1\n"
        : [error] "=r" (error), [value] "=r" (value)
        : [eid] "r" (eid), [fid] "r" (fid),
        [arg0] "r" (arg0), [arg1] "r" (arg1),
        [arg2] "r" (arg2), [arg3] "r" (arg3),
        [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory", "a2", "a3", "a4", "a5", "a6", "a7"
    );

    ret.error = error;
    ret.value = value;
    return ret;
}

static inline uint64_t r_sstatus()
{
    uint64_t x;
    asm volatile("csrr %0, sstatus" : "=r" (x));
    return x;
}

struct sbiret sbi_set_timer(uint64_t stime_value){
    return sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0, 0, 0, 0);
}


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    return sbi_ecall(SBI_EXT_CONSOLE, 2, byte, 0, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
    return sbi_ecall(SBI_EXT_CONSOLE, 0, (uint64_t)str, len, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
    return sbi_ecall(SBI_EXT_CONSOLE, 1, (uint64_t)buf, len, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
    return sbi_ecall(SBI_EXT_CONSOLE, 1, num_bytes, base_addr_lo, base_addr_hi, 0, 0, 0);
}

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
    return sbi_ecall(SBI_EXT_SRST, 0, reset_type, reset_reason, 0, 0, 0, 0);
}