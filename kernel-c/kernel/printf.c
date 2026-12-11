#include <stdarg.h>

#include "kernel.h"
#include "riscv.h"
#include "sbi.h"

static int putc_crlf(char c)
{
    if (c == '\n')
        sbi_console_putchar('\r');
    sbi_console_putchar(c);
    return 1;
}

void kputs(const char *s)
{
    while (*s)
        putc_crlf(*s++);
}

static int put_str(const char *s)
{
    int n = 0;
    if (!s)
        s = "(null)";
    while (*s)
        n += putc_crlf(*s++);
    return n;
}

static int put_uint(unsigned long v, unsigned base, int min_digits)
{
    char buf[24];
    int i = 0, n = 0;

    do {
        unsigned d = v % base;
        buf[i++] = (char)(d < 10 ? '0' + d : 'a' + d - 10);
        v /= base;
    } while (v);
    while (i < min_digits)
        buf[i++] = '0';
    while (i)
        n += putc_crlf(buf[--i]);
    return n;
}

int vkprintf(const char *fmt, va_list ap)
{
    int n = 0;

    for (; *fmt; fmt++) {
        if (*fmt != '%') {
            n += putc_crlf(*fmt);
            continue;
        }

        int is_long = 0;
        if (*++fmt == 'l') {
            is_long = 1;
            fmt++;
        }

        switch (*fmt) {
        case 'c':
            n += putc_crlf((char)va_arg(ap, int));
            break;
        case 's':
            n += put_str(va_arg(ap, const char *));
            break;
        case 'd': {
            long v = is_long ? va_arg(ap, long) : va_arg(ap, int);
            unsigned long u = (unsigned long)v;
            if (v < 0) {
                n += putc_crlf('-');
                u = -u;
            }
            n += put_uint(u, 10, 1);
            break;
        }
        case 'u':
            n += put_uint(is_long ? va_arg(ap, unsigned long) : va_arg(ap, unsigned), 10, 1);
            break;
        case 'x':
            n += put_uint(is_long ? va_arg(ap, unsigned long) : va_arg(ap, unsigned), 16, 1);
            break;
        case 'p':
            n += put_str("0x");
            n += put_uint((unsigned long)va_arg(ap, void *), 16, 16);
            break;
        case '%':
            n += putc_crlf('%');
            break;
        case '\0':
            fmt--; /* lone '%' at the end of the string */
            break;
        default:
            n += putc_crlf('%');
            n += putc_crlf(*fmt);
            break;
        }
    }
    return n;
}

int kprintf(const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);
    int n = vkprintf(fmt, ap);
    va_end(ap);
    return n;
}

void panic(const char *fmt, ...)
{
    va_list ap;

    irq_disable();
    kputs("\n*** KERNEL PANIC: ");
    va_start(ap, fmt);
    vkprintf(fmt, ap);
    va_end(ap);
    kputs("\n*** System halted.\n");

    for (;;)
        __asm__ volatile("wfi");
}
