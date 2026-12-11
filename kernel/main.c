#include "kernel.h"
#include "sbi.h"

/* Defined in linker.ld */
extern char __kernel_start[], __kernel_end[];

void kmain(unsigned long hartid, unsigned long dtb)
{
    sbi_console_init();

    kputs("\nAAROHAN OS - Prototype 0.1\n");
    kputs("--------------------------\n");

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

    kputs("\nkmain reached. Idling.\n");

    for (;;)
        __asm__ volatile("wfi");
}
