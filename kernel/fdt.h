/* Minimal read-only access to the flattened device tree passed in by OpenSBI. */
#ifndef AAROHAN_FDT_H
#define AAROHAN_FDT_H

#include <stdint.h>

/* 1 if blob starts with a valid FDT header. */
int fdt_valid(const void *fdt);

/*
 * Find property `name` of the node at `path` (e.g. "/cpus", "/memory").
 * A path component without '@' matches a node name with any unit address.
 * Returns a pointer to the big-endian value and stores its length in *lenp,
 * or NULL if not found.
 */
const void *fdt_getprop(const void *fdt, const char *path, const char *name, uint32_t *lenp);

/* Read a 32- or 64-bit integer property. Returns 0 on success. */
int fdt_get_u64(const void *fdt, const char *path, const char *name, uint64_t *out);

#endif
