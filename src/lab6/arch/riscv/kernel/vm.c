#include "defs.h"
#include "mm.h"
#include <string.h>
#include "printk.h"
#include "virtio.h"


/* PTE flags */
#define PTE_V (1UL << 0)
#define PTE_R (1UL << 1)
#define PTE_W (1UL << 2)
#define PTE_X (1UL << 3)
#define PTE_U (1UL << 4)
#define PTE_G (1UL << 5)
#define PTE_A (1UL << 6)
#define PTE_D (1UL << 7)

extern char _stext[];
extern char _etext[];
extern char _srodata[];
extern char _erodata[];
extern char _sdata[];
extern char _edata[];

uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));
uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));

// static inline uint64_t pg_round_up(uint64_t addr) {
//     return (addr + PGSIZE - 1) & ~(PGSIZE - 1);
// }

/* setup_vm: 建立 early 1GiB 映射（根页表的每项对应 1GiB） */
void setup_vm() {

    /* 清零根页表 */
    for (int i = 0; i < 512; i++) early_pgtbl[i] = 0;

    /* 注意：使用 0x80000000 而不是十进制 */
    uint64_t pa_base = 0x80000000UL; /* PHY_START */

    /* identity mapping: VA == PA for the kernel physical region (one 1GiB slot) */
    {
        uint64_t va = PHY_START;
        uint64_t idx = (va >> 30) & 0x1FF; /* 9 bits */
        uint64_t ppn = (pa_base >> 12);
        early_pgtbl[idx] = (ppn << 10) | 0xF;
    }

    /* direct mapping at VM_START: VA = VM_START -> PA = PHY_START */
    {
        uint64_t va = PHY_START+PA2VA_OFFSET;
        uint64_t idx = (va >> 30) & 0x1FF;
        uint64_t ppn = (pa_base >> 12);
        early_pgtbl[idx] = (ppn << 10) | 0xF;
    }
}

/* 创建多级页表映射关系 */
/* 不要修改该接口的参数和返回值 */

/* ---------------- create_mapping 实现 ----------------
 * 将 [va, va+sz) 映射到 [pa, pa+sz) (4KiB 叶子页)
 * pgtbl: 指向根页表的虚拟地址
 *
 * 三级页表索引（Sv39）：
 *  level 2 index = (va >> 30) & 0x1ff
 *  level 1 index = (va >> 21) & 0x1ff
 *  level 0 index = (va >> 12) & 0x1ff
 *
 * 若遍历发现中间页表项无效（V=0），则分配一页作为下一级页表（使用 kalloc）
 * 注意：写入页表项时需要写物理 PPN（physical >> 12）
 */

/* create_mapping: 将 [va, va+sz) 映射到 [pa, pa+sz), 使用 4KiB 叶子页 */
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
    /*
     * pgtbl 为根页表的基地址
     * va, pa 为需要映射的虚拟地址、物理地址
     * sz 为映射的大小，单位为字节
     * perm 为映射的权限（即页表项的低 8 位）
     *
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
    // printk("[vm.c,52,create_mapping] root: %lx, [%lx, %lx) -> [%lx, %lx), perm: %lx\n",
    //        (uint64_t)pgtbl, pa, pa + sz, va, va + sz, perm);

    uint64_t start  = PGROUNDDOWN(va);
    uint64_t last   = PGROUNDDOWN(va + sz - 1);

    for (; start <= last; start += PGSIZE, pa += PGSIZE) {
        //为每一页建立页表项
        uint64_t vpn2 = (start >> 30) & 0x1FF;
        uint64_t vpn1 = (start >> 21) & 0x1FF;
        uint64_t vpn0 = (start >> 12) & 0x1FF;

        if(!(pgtbl[vpn2] & 0x1)){
            uint64_t *new_table = (uint64_t*)kalloc();
            pgtbl[vpn2] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
        }

        uint64_t *table1 = (uint64_t*)(((pgtbl[vpn2]>>10)<<12)+PA2VA_OFFSET);
        if(!(table1[vpn1] & 0x1)){
            uint64_t *new_table = (uint64_t*)kalloc();
            table1[vpn1] = ((((uint64_t)new_table - PA2VA_OFFSET)>>12)<<10) | 0x1;//转化为物理地址
        }
        uint64_t *table0 = (uint64_t*)(((table1[vpn1]>>10)<<12)+PA2VA_OFFSET);

        table0[vpn0] = (((uint64_t)pa >>12)<<10) | perm; //设置PTE
    }
}

void setup_vm_final() {
    memset(swapper_pg_dir, 0x0, PGSIZE);
    //printk("setup_vm_final\n");
    // mm_init();

    // No OpenSBI mapping required

    // kernel text: X | R | V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_stext,
                   (uint64_t)_stext - PA2VA_OFFSET,
                   (uint64_t)_etext - (uint64_t)_stext,
                   PTE_X | PTE_R | PTE_V);

    // kernel rodata: R | V
    create_mapping(swapper_pg_dir,
                   (uint64_t)_srodata,
                   (uint64_t)_srodata - PA2VA_OFFSET,
                   (uint64_t)_erodata - (uint64_t)_srodata,
                   PTE_R | PTE_V);

    // kernel data + bss: W | R | V
    /*
    // 错误
        PHY_END - ((uint64_t)_sdata - PA2VA_OFFSET)

        // 正确：PHY_END 是物理地址，_sdata 是虚拟地址
        uint64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
        create_mapping(swapper_pg_dir,
                    (uint64_t)_sdata,
                    pa_sdata,
                    PHY_END - pa_sdata,  // 正确大小
                    PTE_W | PTE_R | PTE_V);
    */
    int64_t pa_sdata = (uint64_t)_sdata - PA2VA_OFFSET;
    create_mapping(swapper_pg_dir,
                   (uint64_t)_sdata,
                   pa_sdata,
                   PHY_END - pa_sdata,
                   PTE_W | PTE_R | PTE_V);

    // VirtIO 外设映射
    create_mapping(swapper_pg_dir,
                   io_to_virt(VIRTIO_START),
                   VIRTIO_START,
                   VIRTIO_SIZE * VIRTIO_COUNT,
                   PTE_W | PTE_R | PTE_V);

    // 写入 satp
    uint64_t root_ppn = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12;
    uint64_t satp_val = (8UL << 60) | root_ppn; // MODE=SV39
    asm volatile("csrw satp, %0" :: "r"(satp_val));
    // flush TLB
    asm volatile("sfence.vma zero, zero");
    return;
}

/**
   * get_pte - 获取页表中指定虚拟地址的PTE
   * @pgd: 页表基址
   * @va: 虚拟地址
   *
   * 返回指定虚拟地址对应的页表项(PTE)
   * 如果页表项不存在，返回0
   */
  uint64_t get_pte(uint64_t *pgd, uint64_t va) {
      uint64_t vpn2 = (va >> 30) & 0x1FF;  // 第39-31位
      uint64_t vpn1 = (va >> 21) & 0x1FF;  // 第30-22位
      uint64_t vpn0 = (va >> 12) & 0x1FF;  // 第21-12位

      // 检查二级页表是否存在
      uint64_t *table1 = (uint64_t*)(((pgd[vpn2] >> 10) << 12)
   + PA2VA_OFFSET);
      if (!(pgd[vpn2] & PTE_V)) {
          return 0;  // 页表不存在
      }

      // 检查一级页表是否存在
      uint64_t *table0 = (uint64_t*)(((table1[vpn1] >> 10) <<
  12) + PA2VA_OFFSET);
      if (!(table1[vpn1] & PTE_V)) {
          return 0;  // 页表不存在
      }

      // 返回PTE
      return table0[vpn0];
  }