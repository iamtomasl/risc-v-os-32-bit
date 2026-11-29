#!/bin/bash
set -xue

QEMU=qemu-system-riscv32
CC=clang
ASFLAGS="--target=riscv32-unknown-elf -march=rv32ima -mabi=ilp32 -g -nostdlib -ffreestanding -fuse-ld=lld -Iinclude"

$CC $ASFLAGS -Wl,-Tkernel.ld -Wl,-Map=kernel.map -o kernel.elf \
    kernel/kernel.S common/common.S

$QEMU -machine virt -bios default -nographic -serial mon:stdio --no-reboot \
    -kernel kernel.elf
    
