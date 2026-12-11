#include "trap.h"
#include "kernel.h"
#include "riscv.h"
#include "timer.h"

extern void trap_vector(void);

static const char *const exception_names[] = {
    [EXC_INST_MISALIGNED]  = "instruction address misaligned",
    [EXC_INST_ACCESS]      = "instruction access fault",
    [EXC_ILLEGAL_INST]     = "illegal instruction",
    [EXC_BREAKPOINT]       = "breakpoint",
    [EXC_LOAD_MISALIGNED]  = "load address misaligned",
    [EXC_LOAD_ACCESS]      = "load access fault",
    [EXC_STORE_MISALIGNED] = "store/AMO address misaligned",
    [EXC_STORE_ACCESS]     = "store/AMO access fault",
    [EXC_ECALL_U]          = "environment call from U-mode",
    [EXC_ECALL_S]          = "environment call from S-mode",
    [EXC_INST_PAGE_FAULT]  = "instruction page fault",
    [EXC_LOAD_PAGE_FAULT]  = "load page fault",
    [EXC_STORE_PAGE_FAULT] = "store/AMO page fault",
};

static const char *exception_name(unsigned long code)
{
    if (code < sizeof(exception_names) / sizeof(exception_names[0]) && exception_names[code])
        return exception_names[code];
    return "reserved";
}

void trap_init(void)
{
    csr_write(sscratch, 0);
    csr_write(stvec, (unsigned long)trap_vector); /* MODE = 0: direct */
}

static const char *const reg_names[32] = {
    "zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2",
    "s0", "s1", "a0", "a1", "a2", "a3", "a4", "a5",
    "a6", "a7", "s2", "s3", "s4", "s5", "s6", "s7",
    "s8", "s9", "s10", "s11", "t3", "t4", "t5", "t6",
};

void trap_dump_frame(const struct trap_frame *tf)
{
    kprintf("  sepc    %p  stval  %p\n", (void *)tf->sepc, (void *)tf->stval);
    kprintf("  sstatus %p  scause %p\n", (void *)tf->sstatus, (void *)tf->scause);
    for (int i = 1; i < 32; i++) {
        const char *name = reg_names[i];
        kprintf("  %s%s%p", name, name[2] ? "  " : "   ", (void *)tf->regs[i]);
        if (i % 3 == 0 || i == 31)
            kputs("\n");
    }
}

/* Length of the instruction at addr: 2 bytes if compressed, otherwise 4. */
static unsigned long insn_len(unsigned long addr)
{
    return (*(const volatile uint16_t *)addr & 0x3) == 0x3 ? 4 : 2;
}

static void handle_interrupt(struct trap_frame *tf, unsigned long code)
{
    switch (code) {
    case IRQ_S_TIMER:
        timer_handle_irq();
        break;
    default:
        panic("unexpected interrupt %lu at %p", code, (void *)tf->sepc);
    }
}

static void handle_exception(struct trap_frame *tf, unsigned long code)
{
    if (code == EXC_BREAKPOINT) {
        kprintf("trap: breakpoint at %p, continuing\n", (void *)tf->sepc);
        tf->sepc += insn_len(tf->sepc);
        return;
    }

    kprintf("\ntrap: %s (scause %lu)\n", exception_name(code), code);
    trap_dump_frame(tf);
    panic("unhandled exception in %s-mode",
          (tf->sstatus & SSTATUS_SPP) ? "S" : "U");
}

void trap_handler(struct trap_frame *tf)
{
    unsigned long code = SCAUSE_CODE(tf->scause);

    if (tf->scause & SCAUSE_INTERRUPT)
        handle_interrupt(tf, code);
    else
        handle_exception(tf, code);
}
