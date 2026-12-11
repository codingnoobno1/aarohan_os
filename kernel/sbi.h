/* Calls into OpenSBI through the RISC-V Supervisor Binary Interface (SBI). */
#ifndef AAROHAN_SBI_H
#define AAROHAN_SBI_H

struct sbiret {
    long error;
    long value;
};

/* Extension ids */
#define SBI_EXT_LEGACY_PUTCHAR 0x01
#define SBI_EXT_BASE           0x10
#define SBI_EXT_DBCN           0x4442434E /* "DBCN": debug console, SBI 2.0 */

#define SBI_IMPL_OPENSBI       1

struct sbiret sbi_ecall(long ext, long fid, unsigned long arg0,
                        unsigned long arg1, unsigned long arg2);

long sbi_spec_version(void);
long sbi_impl_id(void);
long sbi_impl_version(void);
int  sbi_probe_extension(long ext);

void sbi_console_init(void);
void sbi_console_putchar(char c);

#endif
