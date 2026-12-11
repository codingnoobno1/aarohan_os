/*
 * User/kernel isolation and runtime-readiness checks:
 * bad user accesses must kill only the offending process (SIGSEGV),
 * W^X via mprotect must be enforced, and JIT-style code generation
 * (write -> mprotect RX -> icache flush -> call) must work.
 */
#include <signal.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

#include "check.h"

#ifndef SYS_riscv_flush_icache
#define SYS_riscv_flush_icache 259
#endif

static int child_signal(void (*fn)(void))
{
    pid_t pid = fork();
    if (pid == 0) {
        fn();
        _exit(0); /* reached only if the access did not fault */
    }
    int status = 0;
    if (pid < 0 || waitpid(pid, &status, 0) != pid)
        return -1;
    return WIFSIGNALED(status) ? WTERMSIG(status) : 0;
}

static void write_null(void)        { *(volatile int *)0 = 1; }
static void read_kernel(void)       { (void)*(volatile uint64_t *)0xffffffc080200000UL; }
static void write_kernel_hi(void)   { *(volatile uint64_t *)0xffffffff80000000UL = 0; }
static void exec_stack(void)
{
    uint32_t code[2] = { 0x02a00513, 0x00008067 }; /* li a0,42 ; ret */
    ((long (*)(void))(uintptr_t)code)();
}

static void *rx_page;
static void write_rx(void) { *(volatile uint32_t *)rx_page = 0; }

int main(void)
{
    CHECK(child_signal(write_null) == SIGSEGV, "NULL write -> SIGSEGV");
    CHECK(child_signal(read_kernel) == SIGSEGV, "kernel-address read -> SIGSEGV");
    CHECK(child_signal(write_kernel_hi) == SIGSEGV, "high kernel write -> SIGSEGV");
    CHECK(child_signal(exec_stack) == SIGSEGV, "execute from stack (NX) -> SIGSEGV");

    /* JIT pattern: RW page, emit code, flip to RX, flush icache, call. */
    long pg = sysconf(_SC_PAGESIZE);
    void *p = mmap(NULL, (size_t)pg, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    CHECK(p != MAP_FAILED, "mmap RW");
    static const uint32_t code[2] = { 0x02a00513, 0x00008067 }; /* li a0,42 ; ret */
    memcpy(p, code, sizeof code);
    CHECK(mprotect(p, (size_t)pg, PROT_READ | PROT_EXEC) == 0, "mprotect RX");
    CHECK(syscall(SYS_riscv_flush_icache, p, (char *)p + sizeof code, 0) == 0, "riscv_flush_icache");
    long r = ((long (*)(void))(uintptr_t)p)();
    CHECK(r == 42, "call generated code (JIT pattern)");
    rx_page = p;
    CHECK(child_signal(write_rx) == SIGSEGV, "write to RX page (W^X) -> SIGSEGV");
    CHECK(munmap(p, (size_t)pg) == 0, "munmap");

    CHECK(getppid() > 0, "process still alive after faults");
    return PILOT_RESULT("isolation_test");
}
