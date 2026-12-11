/* C header for the aarohan_ffi Rust static library (hand-written; keep in step with src/lib.rs). */
#ifndef AAROHAN_FFI_H
#define AAROHAN_FFI_H
#include <stddef.h>
#include <stdint.h>
#include <sys/types.h>

typedef struct {
    double x;
    double y;
} AarohanPoint;

int64_t aarohan_sum(const int64_t *xs, size_t len);
double aarohan_point_len(AarohanPoint p);
ssize_t aarohan_greet(const char *name, char *buf, size_t cap);

#endif
