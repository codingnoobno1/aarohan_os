     .section .text
    .globl _start
_start:
    la a0, msg         # Load address of message
    call print_string  # Call our simple print routine

loop:
    j loop             # Infinite loop

# Simple routine to print string using a0
print_string:
    # Normally this would write to UART/console
    ret

msg:
    .asciz "AAROHAN OS running on VEGA QEMU via LLVM!\n"
