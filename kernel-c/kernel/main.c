#include "kernel.h"
#include "riscv.h"
#include "sbi.h"
#include "timer.h"
#include "trap.h"

/* Defined in linker.ld */
extern char __kernel_start[], __kernel_end[];

static void print_boot_info(unsigned long hartid, unsigned long dtb)
{
    long spec = sbi_spec_version();
    long impl = sbi_impl_id();
    long ver  = sbi_impl_version();

    kprintf("SBI spec   : v%ld.%ld\n", (spec >> 24) & 0x7f, spec & 0xffffff);
    kprintf("SBI impl   : %s v%ld.%ld\n",
            impl == SBI_IMPL_OPENSBI ? "OpenSBI" : "unknown",
            ver >> 16, ver & 0xffff);
    kprintf("console    : %s\n",
            sbi_probe_extension(SBI_EXT_DBCN) ? "SBI DBCN" : "SBI legacy putchar");
    kprintf("boot hart  : %lu\n", hartid);
    kprintf("device tree: %p\n", (void *)dtb);
    kprintf("kernel     : %p - %p\n", (void *)__kernel_start, (void *)__kernel_end);
}

/* Check that a recoverable exception comes back through the trap path. */
static void trap_selftest(void)
{
    __asm__ volatile("ebreak");
    kputs("trap: returned from breakpoint\n");

#ifdef AAROHAN_TEST_FAULT
    /* Build with -DAAROHAN_TEST_FAULT to see the panic path: nothing is mapped at 0. */
    kprintf("trap: reading address 0 (expect a panic)\n");
    (void)*(volatile unsigned long *)0;
#endif
}

void kmain(unsigned long hartid, unsigned long dtb)
{
    sbi_console_init();

    kputs("\nAAROHAN OS - Prototype 0.1\n");
    kputs("--------------------------\n");
    print_boot_info(hartid, dtb);
    kputs("\n");

    trap_init();
    trap_selftest();

    timer_init((const void *)dtb);
    irq_enable();
    kprintf("timer: timebase %lu Hz, tick %u Hz\n",
            (unsigned long)timer_timebase_hz(), TICK_HZ);

    /* Idle; print uptime every 10 seconds. */
    uint64_t next_report = TICK_HZ;
    for (;;) {
        __asm__ volatile("wfi");
        if (timer_ticks() >= next_report) {
            kprintf("uptime: %lu s (%lu ticks, %lu timer interrupts)\n",
                    (unsigned long)(timer_uptime_ms() / 1000),
                    (unsigned long)timer_ticks(), (unsigned long)timer_irq_count());
            next_report = next_report == TICK_HZ ? 10 * TICK_HZ : next_report + 10 * TICK_HZ;
        }
    }
}
