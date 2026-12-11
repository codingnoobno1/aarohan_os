# AAROHAN OS - LLVM / RISC-V64 build
#
# Needs: clang, ld.lld, qemu-system-riscv64 (QEMU ships OpenSBI as -bios default).
# Works with GNU make on Linux, macOS, WSL and MSYS2.
# On plain Windows without make, use build.ps1 instead.
#
#   make                         build $(BUILD)/aarohan.elf
#   make EXTRA_CFLAGS=-Werror    build with extra compiler flags (CI uses this)
#   make run                     boot in QEMU (quit with Ctrl-A then X)
#   make check                   boot in QEMU for a few seconds and check the output
#   make check-fault             boot a build that faults on purpose and check that it panics
#   make debug                   boot in QEMU and wait for gdb on :1234

BUILD   ?= build
TARGET  := $(BUILD)/aarohan.elf

CC      := clang
LD      := ld.lld
QEMU    ?= qemu-system-riscv64
QEMU_BIOS ?= default
EXTRA_CFLAGS ?=

# Newer clang wants the CSR instructions' Zicsr extension named explicitly;
# clang 16 and older reject the name. Use it only if the compiler accepts it.
MARCH := $(shell $(CC) --target=riscv64-unknown-elf -march=rv64imac_zicsr_zifencei \
           -x c -c /dev/null -o /dev/null 2>/dev/null && echo rv64imac_zicsr_zifencei || echo rv64imac)

ARCH    := --target=riscv64-unknown-elf -march=$(MARCH) -mabi=lp64 -mcmodel=medany -mno-relax
CFLAGS  := $(ARCH) -std=c11 -ffreestanding -fno-stack-protector -fno-pic \
           -fno-asynchronous-unwind-tables -Wall -Wextra -O2 -g -Ikernel $(EXTRA_CFLAGS)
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

OBJS := $(patsubst %,$(BUILD)/%.o,$(basename $(SRCS)))

QEMU_FLAGS := -machine virt -nographic -bios $(QEMU_BIOS) -m 128M -kernel $(TARGET)

.PHONY: all run debug check check-fault clean

all: $(TARGET)

$(TARGET): $(OBJS) linker.ld
	$(LD) $(LDFLAGS) -o $@ $(OBJS)

$(BUILD)/%.o: %.c kernel/*.h
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/%.o: %.S
	@mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c $< -o $@

run: $(TARGET)
	$(QEMU) $(QEMU_FLAGS)

debug: $(TARGET)
	$(QEMU) $(QEMU_FLAGS) -s -S

check: $(TARGET)
	QEMU="$(QEMU)" QEMU_BIOS="$(QEMU_BIOS)" scripts/qemu-smoke.sh $(TARGET) 6 \
		--expect "AAROHAN OS - Prototype 0.1" \
		--expect "trap: returned from breakpoint" \
		--expect "uptime: 1 s" \
		--reject "KERNEL PANIC"

# Build into $(BUILD)/fault with AAROHAN_TEST_FAULT: the kernel reads address 0 at boot.
check-fault:
	$(MAKE) BUILD=$(BUILD)/fault EXTRA_CFLAGS="$(EXTRA_CFLAGS) -DAAROHAN_TEST_FAULT"
	QEMU="$(QEMU)" QEMU_BIOS="$(QEMU_BIOS)" scripts/qemu-smoke.sh $(BUILD)/fault/aarohan.elf 5 \
		--expect "trap: load access fault" \
		--expect "KERNEL PANIC" \
		--reject "uptime:"

clean:
	rm -rf $(BUILD)
