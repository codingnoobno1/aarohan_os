# AAROHAN OS Build - LLVM / RISC-V64 (Windows + OpenSBI)

TARGET = aarohan.elf
CC     = clang
LD     = ld.lld
CFLAGS = --target=riscv64-unknown-elf -march=rv64imac -mabi=lp64 -ffreestanding -nostdlib -O2

OBJS = boot/start.o \
       kernel/main.o \
       kernel/scheduler.o \
       kernel/memory.o

# Path to QEMU
QEMU = "C:\Program Files\qemu\qemu-system-riscv64.exe"

# Path to OpenSBI firmware (download fw_dynamic.bin and place in boot/)
OPEN_SBI = boot/opensbi.bin

# Linker text address (must be after OpenSBI memory)
KERNEL_BASE = 0x80200000

# Default target
all: $(TARGET)

# Link kernel
$(TARGET): $(OBJS)
	$(LD) -Ttext=$(KERNEL_BASE) -o $@ $(OBJS)

# Compile C source
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# Compile Assembly source
%.o: %.S
	$(CC) $(CFLAGS) -c $< -o $@

# Run in QEMU with OpenSBI
run: $(TARGET)
	@echo "Starting QEMU..."
	$(QEMU) -machine virt -nographic -bios $(OPEN_SBI) -kernel $(TARGET)

# Clean build artifacts
clean:
	del /Q $(OBJS) $(TARGET) 2>nul
