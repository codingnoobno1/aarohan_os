#ifndef AAROHAN_KERNEL_H
#define AAROHAN_KERNEL_H

#include <stdarg.h>

/* Console output through SBI. Supports %c %s %d %u %x %p %% with an optional l. */
void kputs(const char *s);
int  kprintf(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
int  vkprintf(const char *fmt, va_list ap);

/* Print a message, disable interrupts and halt this hart. */
void panic(const char *fmt, ...) __attribute__((noreturn, format(printf, 1, 2)));

#endif
