# AAROHAN OS - LLVM / RISC-V64 build
#
# Needs: clang, ld.lld, qemu-system-riscv64 (QEMU ships OpenSBI as -bios default).
# Works with GNU make on Linux, macOS, WSL and MSYS2.
# On plain Windows without make, use build.ps1 instead.

TARGET  := build/aarohan.elf

CC      := clang
LD      := ld.lld
QEMU    ?= qemu-system-riscv64

ARCH    := --target=riscv64-unknown-elf -march=rv64imac -mabi=lp64 -mcmodel=medany -mno-relax
CFLAGS  := $(ARCH) -std=c11 -ffreestanding -fno-stack-protector -fno-pic \
           -fno-asynchronous-unwind-tables -Wall -Wextra -O2 -g -Ikernel
ASFLAGS := $(ARCH) -g
LDFLAGS := -T linker.ld --no-relax -nostdlib

SRCS := boot/start.S \
        kernel/trap_entry.S \
        kernel/main.c \
        kernel/sbi.c \
        kernel/printf.c \
        kernel/trap.c \
        kernel/timer.c \
        kernel/fdt.c \
        kernel/memory.c \
        kernel/scheduler.c

OBJS := $(patsubst %,build/%.o,$(basename $(SRCS)))

QEMU_FLAGS := -machine virt -nographic -bios default -m 128M -kernel $(TARGET)

.PHONY: all run debug clean

all: $(TARGET)

$(TARGET): $(OBJS) linker.ld
	$(LD) $(LDFLAGS) -o $@ $(OBJS)

build/%.o: %.c kernel/*.h
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

build/%.o: %.S
	@mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c $< -o $@

# Exit QEMU with Ctrl-A then X
run: $(TARGET)
	$(QEMU) $(QEMU_FLAGS)

# Waits for gdb on :1234 (e.g. gdb-multiarch build/aarohan.elf -ex 'target remote :1234')
debug: $(TARGET)
	$(QEMU) $(QEMU_FLAGS) -s -S

clean:
	rm -rf build
