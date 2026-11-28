    .section .text.boot, "ax"

// noreturn void boot(void)
    .global boot
boot:
    la sp, __stack_top
    j kernel_main

    .text

// void *memset(void *buf, u8 c, u32 n)
    .global memset
memset:
    mv t0, a0
    add t1, a0, a2
.Lmemset_loop:
    beq t0, t1, .Lmemset_done
    sb a1, 0(t0)
    addi t0, t0, 1
    j .Lmemset_loop
.Lmemset_done:
    ret

// struct sbiret { i32 error; i32 value; }
// struct sbiret sbi_call(i32 arg0, i32 arg1, i32 arg2, i32 arg3, i32 arg4, i32 arg5, i32 fid, i32 eid)
sbi_call:
    ecall
    ret

// void putchar(char ch)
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

// noreturn void kernel_main(void)
//   s0 = pointer into the message
kernel_main:
    // void *memset(void *buf, u8 c, u32 n)
    la a0, __bss
    li a1, 0
    la a2, __bss_end
    sub a2, a2, a0
    call memset

    la s0, .Lhello
.Lkernel_main_print:
    // void putchar(char ch)
    lbu a0, 0(s0)
    beqz a0, .Lkernel_main_halt
    call putchar
    addi s0, s0, 1
    j .Lkernel_main_print

.Lkernel_main_halt:
    wfi
    j .Lkernel_main_halt

    .section .rodata

.Lhello:
    .asciz "\n\nHello World!\n"
