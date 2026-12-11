#include "sbi.h"

struct sbiret sbi_ecall(long ext, long fid, unsigned long arg0,
                        unsigned long arg1, unsigned long arg2)
{
    register unsigned long a0 __asm__("a0") = arg0;
    register unsigned long a1 __asm__("a1") = arg1;
    register unsigned long a2 __asm__("a2") = arg2;
    register unsigned long a6 __asm__("a6") = (unsigned long)fid;
    register unsigned long a7 __asm__("a7") = (unsigned long)ext;

    __asm__ volatile("ecall"
                     : "+r"(a0), "+r"(a1)
                     : "r"(a2), "r"(a6), "r"(a7)
                     : "memory");

    return (struct sbiret){ .error = (long)a0, .value = (long)a1 };
}

long sbi_spec_version(void)    { return sbi_ecall(SBI_EXT_BASE, 0, 0, 0, 0).value; }
long sbi_impl_id(void)         { return sbi_ecall(SBI_EXT_BASE, 1, 0, 0, 0).value; }
long sbi_impl_version(void)    { return sbi_ecall(SBI_EXT_BASE, 2, 0, 0, 0).value; }
int  sbi_probe_extension(long ext)
{
    return sbi_ecall(SBI_EXT_BASE, 3, (unsigned long)ext, 0, 0).value != 0;
}

/*
 * Prefer the SBI 2.0 debug console (DBCN). Fall back to the legacy
 * putchar call, which is deprecated but still provided by OpenSBI.
 */
static int have_dbcn;

void sbi_console_init(void)
{
    have_dbcn = sbi_probe_extension(SBI_EXT_DBCN);
}

void sbi_console_putchar(char c)
{
    if (have_dbcn)
        sbi_ecall(SBI_EXT_DBCN, 2 /* write_byte */, (unsigned char)c, 0, 0);
    else
        sbi_ecall(SBI_EXT_LEGACY_PUTCHAR, 0, (unsigned char)c, 0, 0);
}

/* Prefer the TIME extension; fall back to the legacy set_timer call. */
static int have_time_ext;

void sbi_timer_init(void)
{
    have_time_ext = sbi_probe_extension(SBI_EXT_TIME);
}

void sbi_set_timer(unsigned long stime_value)
{
    if (have_time_ext)
        sbi_ecall(SBI_EXT_TIME, 0, stime_value, 0, 0);
    else
        sbi_ecall(SBI_EXT_LEGACY_SET_TIMER, 0, stime_value, 0, 0);
}
