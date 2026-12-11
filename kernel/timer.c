#include "timer.h"
#include "fdt.h"
#include "kernel.h"
#include "riscv.h"
#include "sbi.h"

/* Used only when the device tree has no /cpus/timebase-frequency. */
#define DEFAULT_TIMEBASE_HZ 10000000UL /* QEMU virt */

static uint64_t timebase_hz;
static uint64_t interval;      /* rdtime ticks per kernel tick */
static uint64_t next_deadline;
static uint64_t start_time;
static volatile uint64_t ticks; /* tick periods elapsed since timer_init */
static volatile uint64_t irqs;  /* timer interrupts taken */

void timer_init(const void *dtb)
{
    if (fdt_get_u64(dtb, "/cpus", "timebase-frequency", &timebase_hz) != 0 || !timebase_hz) {
        kprintf("timer: no timebase-frequency in device tree, assuming %lu Hz\n",
                DEFAULT_TIMEBASE_HZ);
        timebase_hz = DEFAULT_TIMEBASE_HZ;
    }

    interval = timebase_hz / TICK_HZ;
    sbi_timer_init();

    start_time = rdtime();
    next_deadline = start_time + interval;
    sbi_set_timer(next_deadline);

    csr_set(sie, SIE_STIE);
}

void timer_handle_irq(void)
{
    uint64_t now = rdtime();

    irqs++;

    /*
     * The interrupt can arrive well after its deadline (an emulator's host
     * timer, or interrupts left disabled for a while). Count every tick
     * period that has passed, so `ticks` follows the timebase, and keep the
     * deadlines on a fixed grid so they do not drift.
     */
    if (now >= next_deadline) {
        uint64_t elapsed = 1 + (now - next_deadline) / interval;
        ticks += elapsed;
        next_deadline += elapsed * interval;
    }

    /* Programming a new deadline also clears the pending timer interrupt. */
    sbi_set_timer(next_deadline);
}

uint64_t timer_ticks(void)       { return ticks; }
uint64_t timer_irq_count(void)   { return irqs; }
uint64_t timer_timebase_hz(void) { return timebase_hz; }

uint64_t timer_uptime_ms(void)
{
    return (rdtime() - start_time) * 1000 / timebase_hz;
}
