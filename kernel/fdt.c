#include "fdt.h"

#define FDT_MAGIC      0xd00dfeed
#define FDT_BEGIN_NODE 1
#define FDT_END_NODE   2
#define FDT_PROP       3
#define FDT_NOP        4
#define FDT_END        9

#define FDT_MAX_DEPTH  16

struct fdt_header {
    uint32_t magic;
    uint32_t totalsize;
    uint32_t off_dt_struct;
    uint32_t off_dt_strings;
    uint32_t off_mem_rsvmap;
    uint32_t version;
    uint32_t last_comp_version;
    uint32_t boot_cpuid_phys;
    uint32_t size_dt_strings;
    uint32_t size_dt_struct;
};

static inline uint32_t be32(uint32_t v) { return __builtin_bswap32(v); }

static int str_eq(const char *a, const char *b)
{
    while (*a && *a == *b)
        a++, b++;
    return *a == *b;
}

static unsigned long str_len(const char *s)
{
    unsigned long n = 0;
    while (s[n])
        n++;
    return n;
}

/* Does node name `node` match path component comp[0..len)? */
static int name_matches(const char *node, const char *comp, unsigned long len)
{
    for (unsigned long i = 0; i < len; i++)
        if (node[i] != comp[i])
            return 0;
    return node[len] == '\0' || node[len] == '@';
}

int fdt_valid(const void *fdt)
{
    const struct fdt_header *h = fdt;
    return fdt && be32(h->magic) == FDT_MAGIC && be32(h->version) >= 17;
}

const void *fdt_getprop(const void *fdt, const char *path, const char *name, uint32_t *lenp)
{
    if (!fdt_valid(fdt) || path[0] != '/')
        return 0;

    const struct fdt_header *h = fdt;
    const char *base = fdt;
    const char *strings = base + be32(h->off_dt_strings);
    const uint32_t *p = (const uint32_t *)(base + be32(h->off_dt_struct));
    const uint32_t *end = (const uint32_t *)((const char *)p + be32(h->size_dt_struct));

    /* Split the path into components. The root node is depth 1. */
    const char *comp[FDT_MAX_DEPTH];
    unsigned long comp_len[FDT_MAX_DEPTH];
    int ncomp = 0;
    for (const char *s = path + 1; *s;) {
        const char *e = s;
        while (*e && *e != '/')
            e++;
        if (e > s) {
            if (ncomp == FDT_MAX_DEPTH)
                return 0;
            comp[ncomp] = s;
            comp_len[ncomp++] = (unsigned long)(e - s);
        }
        s = *e ? e + 1 : e;
    }

    int target = ncomp + 1;
    int depth = 0;   /* depth of the current node */
    int matched = 0; /* deepest level along the current branch that matches the path */

    while (p < end) {
        uint32_t token = be32(*p++);

        switch (token) {
        case FDT_BEGIN_NODE: {
            const char *node = (const char *)p;
            depth++;
            if (depth == 1)
                matched = 1;
            else if (matched == depth - 1 && depth <= target &&
                     name_matches(node, comp[depth - 2], comp_len[depth - 2]))
                matched = depth;
            p += (str_len(node) + 1 + 3) / 4;
            break;
        }
        case FDT_END_NODE:
            if (matched == depth)
                matched = depth - 1;
            depth--;
            break;
        case FDT_PROP: {
            uint32_t len = be32(p[0]);
            uint32_t nameoff = be32(p[1]);
            const void *value = p + 2;
            if (depth == target && matched == target && str_eq(strings + nameoff, name)) {
                if (lenp)
                    *lenp = len;
                return value;
            }
            p += 2 + (len + 3) / 4;
            break;
        }
        case FDT_NOP:
            break;
        case FDT_END:
        default:
            return 0;
        }
    }
    return 0;
}

int fdt_get_u64(const void *fdt, const char *path, const char *name, uint64_t *out)
{
    uint32_t len;
    const uint32_t *v = fdt_getprop(fdt, path, name, &len);

    if (!v)
        return -1;
    if (len == 4)
        *out = be32(v[0]);
    else if (len == 8)
        *out = ((uint64_t)be32(v[0]) << 32) | be32(v[1]);
    else
        return -1;
    return 0;
}
