/*
 * Supervisor trap entry (stvec, direct mode).
 *
 * The kernel only runs in S-mode for now, so traps arrive on the current
 * kernel stack and no stack switch through sscratch is needed. That changes
 * once user mode exists (M5).
 */
#define TF_SIZE   (36 * 8)
#define TF_SEPC   (32 * 8)
#define TF_SSTATUS (33 * 8)
#define TF_SCAUSE (34 * 8)
#define TF_STVAL  (35 * 8)

    .section .text
    .globl trap_vector
    .balign 4                   /* stvec requires 4-byte alignment */
trap_vector:
    addi    sp, sp, -TF_SIZE

    /* Save x1, x3..x31; x0 is zero and x2 (sp) is stored below. */
    .irp n, 1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
    sd      x\n, (\n * 8)(sp)
    .endr

    addi    t0, sp, TF_SIZE     /* sp before the trap */
    sd      t0, (2 * 8)(sp)

    csrr    t0, sepc
    sd      t0, TF_SEPC(sp)
    csrr    t0, sstatus
    sd      t0, TF_SSTATUS(sp)
    csrr    t0, scause
    sd      t0, TF_SCAUSE(sp)
    csrr    t0, stval
    sd      t0, TF_STVAL(sp)

    mv      a0, sp
    call    trap_handler

    /* The handler may change sepc (e.g. to step over ebreak). */
    ld      t0, TF_SEPC(sp)
    csrw    sepc, t0
    ld      t0, TF_SSTATUS(sp)
    csrw    sstatus, t0

    .irp n, 1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
    ld      x\n, (\n * 8)(sp)
    .endr

    addi    sp, sp, TF_SIZE
    sret
