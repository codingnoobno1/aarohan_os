#ifndef AAROHAN_KERNEL_H
#define AAROHAN_KERNEL_H

/* Console output through SBI. Supports %c %s %d %u %x %p %% with an optional l. */
void kputs(const char *s);
int  kprintf(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

#endif
