#include "cgeom.h"

int64_t cgeom_dot(const int64_t *a, const int64_t *b, size_t n)
{
    int64_t s = 0;
    for (size_t i = 0; i < n; i++)
        s += a[i] * b[i];
    return s;
}

void cgeom_for_each(const int64_t *xs, size_t n, void (*cb)(int64_t, void *), void *ctx)
{
    for (size_t i = 0; i < n; i++)
        cb(xs[i], ctx);
}
