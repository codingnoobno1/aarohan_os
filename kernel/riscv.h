/* RISC-V supervisor CSR helpers and bit definitions. */
#ifndef AAROHAN_RISCV_H
#define AAROHAN_RISCV_H

#include <stdint.h>

#define csr_read(csr) ({                                        \
    unsigned long __v;                                          \
    __asm__ volatile("csrr %0, " #csr : "=r"(__v) :: "memory"); \
    __v; })

#define csr_write(csr, val) \
    __asm__ volatile("csrw " #csr ", %0" :: "rK"(val) : "memory")

#define csr_set(csr, bits) \
    __asm__ volatile("csrs " #csr ", %0" :: "rK"(bits) : "memory")

#define csr_clear(csr, bits) \
    __asm__ volatile("csrc " #csr ", %0" :: "rK"(bits) : "memory")

/* sstatus */
#define SSTATUS_SIE   (1UL << 1)
#define SSTATUS_SPIE  (1UL << 5)
#define SSTATUS_SPP   (1UL << 8)

/* sie / sip */
#define SIE_SSIE      (1UL << 1)   /* software */
#define SIE_STIE      (1UL << 5)   /* timer */
#define SIE_SEIE      (1UL << 9)   /* external */

/* scause */
#define SCAUSE_INTERRUPT (1UL << 63)
#define SCAUSE_CODE(c)   ((c) & ~SCAUSE_INTERRUPT)

#define IRQ_S_SOFT    1
#define IRQ_S_TIMER   5
#define IRQ_S_EXT     9

#define EXC_INST_MISALIGNED   0
#define EXC_INST_ACCESS       1
#define EXC_ILLEGAL_INST      2
#define EXC_BREAKPOINT        3
#define EXC_LOAD_MISALIGNED   4
#define EXC_LOAD_ACCESS       5
#define EXC_STORE_MISALIGNED  6
#define EXC_STORE_ACCESS      7
#define EXC_ECALL_U           8
#define EXC_ECALL_S           9
#define EXC_INST_PAGE_FAULT   12
#define EXC_LOAD_PAGE_FAULT   13
#define EXC_STORE_PAGE_FAULT  15

static inline uint64_t rdtime(void)
{
    uint64_t t;
    __asm__ volatile("csrr %0, time" : "=r"(t)); /* rdtime; needs only Zicsr */
    return t;
}

static inline void irq_enable(void)  { csr_set(sstatus, SSTATUS_SIE); }
static inline void irq_disable(void) { csr_clear(sstatus, SSTATUS_SIE); }

#endif
