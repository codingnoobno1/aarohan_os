#ifndef CGEOM_H
#define CGEOM_H
#include <stddef.h>
#include <stdint.h>

int64_t cgeom_dot(const int64_t *a, const int64_t *b, size_t n);
/* Calls cb(value, ctx) for each element: exercises a Rust callback through C. */
void cgeom_for_each(const int64_t *xs, size_t n, void (*cb)(int64_t, void *), void *ctx);
#endif
