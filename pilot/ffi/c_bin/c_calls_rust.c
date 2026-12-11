/* C program calling into a Rust static library through the C ABI. */
#include <string.h>

#include "../../apps/c/check.h"
#include "aarohan_ffi.h"

int main(void)
{
    int64_t xs[] = { 1, 2, 3, 4, 5, -15, 100 };
    CHECK(aarohan_sum(xs, sizeof xs / sizeof xs[0]) == 100, "C->Rust sum(int64*)");
    CHECK(aarohan_sum(NULL, 0) == 0, "C->Rust NULL handled");

    AarohanPoint p = { 3.0, 4.0 };
    CHECK(aarohan_point_len(p) == 5.0, "C->Rust struct-by-value f64 ABI");

    char buf[64];
    ssize_t n = aarohan_greet("aarohan", buf, sizeof buf);
    CHECK(n > 0 && strcmp(buf, "hello aarohan, from Rust") == 0, "C->Rust string into caller buffer");
    CHECK(aarohan_greet("x", buf, 4) == 3 && strcmp(buf, "hel") == 0, "C->Rust truncation respects cap");
    return PILOT_RESULT("c_calls_rust");
}
