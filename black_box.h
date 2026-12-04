#ifndef BENCH_BLACK_BOX_H
#define BENCH_BLACK_BOX_H
#include <stdint.h>
static inline void bench_black_box(uint64_t x) {
    __asm__ __volatile__("" : : "r"(x) : "memory");
}
#endif
