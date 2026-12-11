/* Tiny test helper shared by the pilot C programs. */
#ifndef PILOT_CHECK_H
#define PILOT_CHECK_H
#include <stdio.h>

static int pilot_failures;

#define CHECK(cond, name)                                  \
    do {                                                   \
        if (cond) {                                        \
            printf("PASS %s\n", name);                     \
        } else {                                           \
            printf("FAIL %s\n", name);                     \
            pilot_failures++;                              \
        }                                                  \
        fflush(stdout);                                    \
    } while (0)

#define PILOT_RESULT(prog)                                                   \
    (printf("RESULT %s failures=%d\n", prog, pilot_failures), fflush(stdout), \
     pilot_failures ? 1 : 0)
#endif
