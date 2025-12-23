# 0 "arch/riscv/kernel/sbi.c"
# 1 "/home/yang/OSLab/os-25fall-main/src/lab1//"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "arch/riscv/kernel/sbi.c"
# 1 "/home/yang/OSLab/os-25fall-main/src/lab1/include/stdint.h" 1



typedef signed char int8_t;
typedef short int16_t;
typedef int int32_t;
typedef long long int64_t;

typedef int8_t int_fast8_t;
typedef int16_t int_fast16_t;
typedef int32_t int_fast32_t;
typedef int64_t int_fast64_t;

typedef int8_t int_least8_t;
typedef int16_t int_least16_t;
typedef int32_t int_least32_t;
typedef int64_t int_least64_t;

typedef int64_t intmax_t;

typedef int64_t intptr_t;

typedef unsigned char uint8_t;
typedef unsigned short uint16_t;
typedef unsigned int uint32_t;
typedef unsigned long long uint64_t;

typedef uint8_t uint_fast8_t;
typedef uint16_t uint_fast16_t;
typedef uint32_t uint_fast32_t;
typedef uint64_t uint_fast64_t;

typedef uint8_t uint_least8_t;
typedef uint16_t uint_least16_t;
typedef uint32_t uint_least32_t;
typedef uint64_t uint_least64_t;

typedef uint64_t uintmax_t;

typedef uint64_t uintptr_t;
# 2 "arch/riscv/kernel/sbi.c" 2
# 1 "/home/yang/OSLab/os-25fall-main/src/lab1/arch/riscv/include/sbi.h" 1





struct sbiret {
    uint64_t error;
    uint64_t value;
};

struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5);

struct sbiret sbi_set_timer(uint64_t stime_value);
struct sbiret sbi_debug_console_write_byte(uint8_t byte);






struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason);
# 3 "arch/riscv/kernel/sbi.c" 2
# 12 "arch/riscv/kernel/sbi.c"
struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {

    struct sbiret ret;
    register uint64_t error asm("a0");
    register uint64_t value asm("a1");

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
        : "memory"
    );

    ret.error = error;
    ret.value = value;
    return ret;
}

struct sbiret sbi_set_timer(uint64_t stime_value){
    return sbi_ecall(0x54494d45UL, 0, stime_value, 0, 0, 0, 0, 0);
}


struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    return sbi_ecall(0x4442434eUL, 2, byte, 0, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_write(char *str, uint64_t len){
    return sbi_ecall(0x4442434eUL, 0, (uint64_t)str, len, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_read_byte(char* buf, uint64_t len) {
    return sbi_ecall(0x4442434eUL, 1, (uint64_t)buf, len, 0, 0, 0, 0);
}

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
    return sbi_ecall(0x53525354UL, 0, reset_type, reset_reason, 0, 0, 0, 0);
}
