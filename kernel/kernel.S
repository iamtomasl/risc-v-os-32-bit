#include "kernel.h"

    .section .text.boot, "ax"

// noreturn void boot(void)
    .global boot
boot:
    la sp, __stack_top
    j kernel_main

    .text

// struct sbiret { i32 error; i32 value; }
// struct sbiret sbi_call(i32 arg0, i32 arg1, i32 arg2, i32 arg3, i32 arg4, i32 arg5, i32 fid, i32 eid)
sbi_call:
    ecall
    ret

// void putchar(char ch)
    .global putchar
putchar:
    addi sp, sp, -16
    sw ra, 12(sp)

    // struct sbiret sbi_call(i32 arg0, i32 arg1, i32 arg2, i32 arg3, i32 arg4, i32 arg5, i32 fid, i32 eid)
    li a1, 0
    li a2, 0
    li a3, 0
    li a4, 0
    li a5, 0
    li a6, 0
    li a7, 1
    call sbi_call

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

// noreturn void panic(const char *fmt, ...)
    .global panic
panic:
    // void printf(const char *fmt, ...)
    call printf
.Lpanic_halt:
    wfi
    j .Lpanic_halt

// noreturn void kernel_main(void)
kernel_main:
    // void *memset(void *buf, u8 c, u32 n)
    la a0, __bss
    li a1, 0
    la a2, __bss_end
    sub a2, a2, a0
    call memset

    // noreturn void PANIC(const char *fmt, ...)
    PANIC("booted!")

    // void printf(const char *fmt, ...)
    la a0, .Lunreachable
    call printf

.Lkernel_main_halt:
    wfi
    j .Lkernel_main_halt

    .section .rodata

.Lunreachable:
    .asciz "unreachable here!\n"
