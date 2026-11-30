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

// void kernel_entry(void)
    .balign 4
kernel_entry:
    csrw sscratch, sp
    addi sp, sp, -TRAP_FRAME_SIZE
    sw ra, TF_RA(sp)
    sw gp, TF_GP(sp)
    sw tp, TF_TP(sp)
    sw t0, TF_T0(sp)
    sw t1, TF_T1(sp)
    sw t2, TF_T2(sp)
    sw t3, TF_T3(sp)
    sw t4, TF_T4(sp)
    sw t5, TF_T5(sp)
    sw t6, TF_T6(sp)
    sw a0, TF_A0(sp)
    sw a1, TF_A1(sp)
    sw a2, TF_A2(sp)
    sw a3, TF_A3(sp)
    sw a4, TF_A4(sp)
    sw a5, TF_A5(sp)
    sw a6, TF_A6(sp)
    sw a7, TF_A7(sp)
    sw s0, TF_S0(sp)
    sw s1, TF_S1(sp)
    sw s2, TF_S2(sp)
    sw s3, TF_S3(sp)
    sw s4, TF_S4(sp)
    sw s5, TF_S5(sp)
    sw s6, TF_S6(sp)
    sw s7, TF_S7(sp)
    sw s8, TF_S8(sp)
    sw s9, TF_S9(sp)
    sw s10, TF_S10(sp)
    sw s11, TF_S11(sp)

    // store the interrupted sp, parked in sscratch
    csrr a0, sscratch
    sw a0, TF_SP(sp)

    // void handle_trap(struct trap_frame *f)
    mv a0, sp
    call handle_trap

    lw ra, TF_RA(sp)
    lw gp, TF_GP(sp)
    lw tp, TF_TP(sp)
    lw t0, TF_T0(sp)
    lw t1, TF_T1(sp)
    lw t2, TF_T2(sp)
    lw t3, TF_T3(sp)
    lw t4, TF_T4(sp)
    lw t5, TF_T5(sp)
    lw t6, TF_T6(sp)
    lw a0, TF_A0(sp)
    lw a1, TF_A1(sp)
    lw a2, TF_A2(sp)
    lw a3, TF_A3(sp)
    lw a4, TF_A4(sp)
    lw a5, TF_A5(sp)
    lw a6, TF_A6(sp)
    lw a7, TF_A7(sp)
    lw s0, TF_S0(sp)
    lw s1, TF_S1(sp)
    lw s2, TF_S2(sp)
    lw s3, TF_S3(sp)
    lw s4, TF_S4(sp)
    lw s5, TF_S5(sp)
    lw s6, TF_S6(sp)
    lw s7, TF_S7(sp)
    lw s8, TF_S8(sp)
    lw s9, TF_S9(sp)
    lw s10, TF_S10(sp)
    lw s11, TF_S11(sp)
    lw sp, TF_SP(sp)
    sret

// void handle_trap(struct trap_frame *f)
handle_trap:
    // noreturn void PANIC(const char *fmt, ...)
    csrr a1, scause
    csrr a2, stval
    csrr a3, sepc
    PANIC("unexpected trap scause=%x, stval=%x, sepc=%x")

// u32 alloc_pages(u32 n)
alloc_pages:
    li t1, PAGE_SIZE
    mul a2, a0, t1
    la t0, next_paddr
    lw a0, 0(t0)
    add t2, a0, a2
    sw t2, 0(t0)

    la t3, __free_ram_end
    bleu t2, t3, .Lalloc_pages_zero
    // noreturn void PANIC(const char *fmt, ...)
    PANIC("out of memory")

.Lalloc_pages_zero:
    // void *memset(void *buf, u8 c, u32 n)
    li a1, 0
    tail memset

// noreturn void kernel_main(void)
//   s0 = paddr0, s1 = paddr1
kernel_main:
    // void *memset(void *buf, u8 c, u32 n)
    la a0, __bss
    li a1, 0
    la a2, __bss_end
    sub a2, a2, a0
    call memset

    la t0, kernel_entry
    csrw stvec, t0

    // u32 alloc_pages(u32 n)
    li a0, 2
    call alloc_pages
    mv s0, a0

    // u32 alloc_pages(u32 n)
    li a0, 1
    call alloc_pages
    mv s1, a0

    // void printf(const char *fmt, ...)
    la a0, .Lpaddr0_fmt
    mv a1, s0
    call printf

    // void printf(const char *fmt, ...)
    la a0, .Lpaddr1_fmt
    mv a1, s1
    call printf

    // noreturn void PANIC(const char *fmt, ...)
    PANIC("booted!")

.Lkernel_main_halt:
    wfi
    j .Lkernel_main_halt

    .section .rodata

.Lpaddr0_fmt:
    .asciz "alloc_pages test: paddr0=%x\n"
.Lpaddr1_fmt:
    .asciz "alloc_pages test: paddr1=%x\n"

    .data

// u32 next_paddr
next_paddr:
    .word __free_ram

