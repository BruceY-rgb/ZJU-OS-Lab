// debug.c
#include "printk.h"
#include <stdint.h>
#include "defs.h"


// print single reg hex
static void print_hex64(const char *name, uint64_t v) {
    printk("%s = 0x%016lx\n", name, (unsigned long)v);
}

// print stvec/sie/sstatus
void print_csrs_all(void) {
    uint64_t stv = csr_read(stvec);
    uint64_t siev = csr_read(sie);
    uint64_t sst = csr_read(sstatus);
    print_hex64("stvec", stv);
    print_hex64("sie", siev);
    print_hex64("sstatus", sst);
}

// write sscratch & verify
void test_sscratch_rw(uint64_t v) {
    csr_write(sscratch, v);
    uint64_t read = csr_read(sscratch);
    printk("sscratch write 0x%lx read back 0x%lx\n", (unsigned long)v, (unsigned long)read);
}
