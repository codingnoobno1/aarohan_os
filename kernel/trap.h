#ifndef AAROHAN_TRAP_H
#define AAROHAN_TRAP_H

/*
 * Saved state of a trapped context. regs[n] holds register xn (regs[0] is
 * unused, regs[2] is the sp at the time of the trap). Offsets must match
 * kernel/trap_entry.S.
 */
struct trap_frame {
    unsigned long regs[32];
    unsigned long sepc;
    unsigned long sstatus;
    unsigned long scause;
    unsigned long stval;
};

#define TRAP_FRAME_SIZE (36 * 8)

void trap_init(void);
void trap_handler(struct trap_frame *tf);
void trap_dump_frame(const struct trap_frame *tf);

#endif
