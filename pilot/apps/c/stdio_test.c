/*
 * libc foundation test: stdio, stdlib, string, errno, time, unistd.
 * Expects stdin: "42 aarohan\nline two\nZ"
 */
#include <errno.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#include "check.h"

static int format(char *buf, size_t n, const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);
    int r = vsnprintf(buf, n, fmt, ap);
    va_end(ap);
    return r;
}

int main(void)
{
    puts("stdio_test: hello from puts");
    printf("stdio_test: printf %d %s %.2f %lx\n", -7, "str", 3.25, 0xabcUL);

    /* stdin */
    int n = 0;
    char word[32] = "";
    CHECK(scanf("%d %31s", &n, word) == 2 && n == 42 && strcmp(word, "aarohan") == 0, "scanf");
    CHECK(getchar() == '\n', "getchar newline");
    char line[64];
    CHECK(fgets(line, sizeof line, stdin) && strcmp(line, "line two\n") == 0, "fgets");
    CHECK(getchar() == 'Z', "getchar");
    CHECK(getchar() == EOF, "stdin EOF");

    /* stdarg + string */
    char buf[64];
    CHECK(format(buf, sizeof buf, "%s-%d", "va", 9) == 4 && strcmp(buf, "va-9") == 0, "vsnprintf");

    /* heap */
    char *p = malloc(100);
    CHECK(p != NULL, "malloc");
    memset(p, 'a', 99);
    p[99] = '\0';
    CHECK(strlen(p) == 99, "memset/strlen");
    char *q = realloc(p, 1 << 20); /* large: forces mmap-backed growth in musl */
    CHECK(q && q[0] == 'a' && q[98] == 'a', "realloc 1 MiB");
    q[(1 << 20) - 1] = 'z';
    uint64_t *z = calloc(4096, sizeof *z);
    int zeroed = z != NULL;
    for (int i = 0; zeroed && i < 4096; i++)
        zeroed = z[i] == 0;
    CHECK(zeroed, "calloc zeroed");
    char src[16] = "aarohan-memcpy", dst[16];
    memcpy(dst, src, sizeof src);
    CHECK(memcmp(dst, src, sizeof src) == 0, "memcpy");
    free(q);
    free(z);
    int churn_ok = 1;
    for (int i = 0; i < 2000; i++) {
        void *t = malloc((size_t)(16 + i * 7));
        churn_ok &= t != NULL;
        free(t);
    }
    CHECK(churn_ok, "malloc/free churn x2000");

    /* files */
    const char *path = "/tmp/aarohan_pilot_stdio.txt";
    const char msg[] = "written by fwrite\n";
    FILE *f = fopen(path, "w");
    CHECK(f != NULL, "fopen w");
    CHECK(f && fwrite(msg, 1, sizeof msg - 1, f) == sizeof msg - 1, "fwrite");
    CHECK(f && fclose(f) == 0, "fclose");
    char rb[64] = "";
    f = fopen(path, "r");
    CHECK(f && fread(rb, 1, sizeof rb - 1, f) == sizeof msg - 1 && strcmp(rb, msg) == 0, "fread");
    if (f)
        fclose(f);
    CHECK(remove(path) == 0, "remove");

    errno = 0;
    CHECK(fopen("/nonexistent-dir/x", "r") == NULL && errno == ENOENT, "errno ENOENT");

    /* time + unistd */
    struct timespec t0, t1, d = { 0, 20 * 1000 * 1000 };
    clock_gettime(CLOCK_MONOTONIC, &t0);
    nanosleep(&d, NULL);
    clock_gettime(CLOCK_MONOTONIC, &t1);
    long ms = (t1.tv_sec - t0.tv_sec) * 1000 + (t1.tv_nsec - t0.tv_nsec) / 1000000;
    CHECK(ms >= 20 && ms < 2000, "nanosleep 20 ms (monotonic)");
    CHECK(time(NULL) > 1600000000, "time() after 2020");
    CHECK(getpid() > 0, "getpid");
    CHECK(write(1, "stdio_test: raw write\n", 22) == 22, "write(2)");

    return PILOT_RESULT("stdio_test");
}
