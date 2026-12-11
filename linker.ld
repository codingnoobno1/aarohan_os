/*
 * AAROHAN OS kernel linker script.
 *
 * OpenSBI (fw_dynamic) occupies the start of RAM at 0x80000000 on QEMU virt
 * and jumps to the next stage at 0x80200000 in S-mode, so the kernel is
 * linked there.
 */
OUTPUT_ARCH(riscv)
ENTRY(_start)

KERNEL_BASE = 0x80200000;
BOOT_STACK_SIZE = 16K;

SECTIONS
{
    . = KERNEL_BASE;
    __kernel_start = .;

    .text : {
        KEEP(*(.text.boot))     /* _start must be first */
        *(.text .text.*)
    }

    . = ALIGN(4K);
    .rodata : {
        *(.srodata .srodata.*)
        *(.rodata .rodata.*)
    }

    . = ALIGN(4K);
    .data : {
        *(.sdata .sdata.*)
        *(.data .data.*)
    }

    . = ALIGN(16);
    .bss (NOLOAD) : {
        __bss_start = .;
        *(.sbss .sbss.*)
        *(.bss .bss.*)
        *(COMMON)
        . = ALIGN(16);
        __bss_end = .;
    }

    .stack (NOLOAD) : {
        . = ALIGN(16);
        . += BOOT_STACK_SIZE;
        __stack_top = .;
    }

    . = ALIGN(4K);
    __kernel_end = .;

    /DISCARD/ : {
        *(.eh_frame .eh_frame_hdr)
    }
}
