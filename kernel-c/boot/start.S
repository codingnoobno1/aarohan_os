/*
 * AAROHAN OS entry point.
 *
 * OpenSBI (fw_dynamic) jumps here in S-mode on the boot hart with:
 *   a0 = hart id
 *   a1 = physical address of the flattened device tree
 * Other harts stay parked in OpenSBI until started through the SBI HSM extension.
 */
    .section .text.boot, "ax"
    .globl _start
_start:
    /* No interrupts until a trap vector exists (M2). */
    csrw    sie, zero

    /* Boot stack, reserved by linker.ld. */
    la      sp, __stack_top

    /* Zero .bss. Uses only t0/t1 so a0/a1 survive for kmain. */
    la      t0, __bss_start
    la      t1, __bss_end
1:
    bgeu    t0, t1, 2f
    sd      zero, 0(t0)
    addi    t0, t0, 8
    j       1b
2:
    /* kmain(hartid, dtb) */
    call    kmain

    /* kmain should not return; idle if it does. */
3:
    wfi
    j       3b
