#ifndef AAROHAN_TIMER_H
#define AAROHAN_TIMER_H

#include <stdint.h>

#define TICK_HZ 100

/* Read the timebase from the device tree and start the periodic tick. */
void timer_init(const void *dtb);

/* Called from the trap handler on a supervisor timer interrupt. */
void timer_handle_irq(void);

uint64_t timer_ticks(void);        /* tick periods since timer_init */
uint64_t timer_irq_count(void);    /* timer interrupts taken; below ticks if some came late */
uint64_t timer_timebase_hz(void);  /* rdtime frequency */
uint64_t timer_uptime_ms(void);

#endif
