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
    csrrw sp, sscratch, sp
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

    // reset sscratch to the top of the kernel stack
    addi a0, sp, TRAP_FRAME_SIZE
    csrw sscratch, a0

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

// void switch_context(u32 *prev_sp, u32 *next_sp)
switch_context:
    addi sp, sp, -13 * 4
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)
    sw s7, 32(sp)
    sw s8, 36(sp)
    sw s9, 40(sp)
    sw s10, 44(sp)
    sw s11, 48(sp)

    // swap stacks
    sw sp, 0(a0)
    lw sp, 0(a1)
    
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    lw s6, 28(sp)
    lw s7, 32(sp)
    lw s8, 36(sp)
    lw s9, 40(sp)
    lw s10, 44(sp)
    lw s11, 48(sp)
    addi sp, sp, 13 * 4
    ret

// void map_page(u32 *table1, u32 vaddr, u32 paddr, u32 flags)
//   s0 = &table1[vpn1]
//   s1 = vaddr
//   s2 = paddr
//   s3 = flags
map_page:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)

    mv s1, a1
    mv s2, a2
    mv s3, a3

    li t0, PAGE_SIZE - 1
    and t1, s1, t0
    beqz t1, .Lmap_page_vaddr_aligned
    // noreturn void PANIC(const char *fmt, ...)
    mv a1, s1
    PANIC("unaligned vaddr %x")

.Lmap_page_vaddr_aligned:
    and t1, s2, t0
    beqz t1, .Lmap_page_paddr_aligned
    // noreturn void PANIC(const char *fmt, ...)
    mv a1, s2
    PANIC("unaligned paddr %x")

.Lmap_page_paddr_aligned:
    srli t0, s1, 22
    slli t0, t0, 2
    add s0, a0, t0

    lw t0, 0(s0)
    andi t0, t0, PAGE_V
    bnez t0, .Lmap_page_leaf

    // u32 alloc_pages(u32 n)
    li a0, 1
    call alloc_pages

    // link the new second-level table into table1[vpn1]
    srli a0, a0, 12
    slli a0, a0, 10
    ori a0, a0, PAGE_V
    sw a0, 0(s0)

.Lmap_page_leaf:
    // locate table0[vpn0]
    lw t0, 0(s0)
    srli t0, t0, 10
    slli t0, t0, 12
    srli t1, s1, 12
    andi t1, t1, 0x3ff
    slli t1, t1, 2
    add t0, t0, t1

    srli t1, s2, 12
    slli t1, t1, 10
    or t1, t1, s3
    ori t1, t1, PAGE_V
    sw t1, 0(t0)

    lw ra, 28(sp)
    lw s0, 24(sp)
    lw s1, 20(sp)
    lw s2, 16(sp)
    lw s3, 12(sp)
    addi sp, sp, 32
    ret

// struct process *create_process(u32 pc)
//   s0 = proc
//   s1 = page_table
//   s2 = paddr
//   s3 = __free_ram_end
create_process:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)

    la t0, procs
    li t1, 0
    li t2, PROCS_MAX
    li t3, PROC_SIZE
    li t5, PROC_UNUSED
.Lcreate_process_find:
    beq t1, t2, .Lcreate_process_full
    lw t4, PROC_STATE(t0)
    beq t4, t5, .Lcreate_process_found
    add t0, t0, t3
    addi t1, t1, 1
    j .Lcreate_process_find

.Lcreate_process_full:
    // noreturn void PANIC(const char *fmt, ...)
    PANIC("no free process slots")

.Lcreate_process_found:
    // build the initial switch_context frame: ra = pc, s0-s11 = 0
    add t4, t0, t3
    addi t4, t4, -13 * 4
    sw a0, 0(t4)
    sw zero, 4(t4)
    sw zero, 8(t4)
    sw zero, 12(t4)
    sw zero, 16(t4)
    sw zero, 20(t4)
    sw zero, 24(t4)
    sw zero, 28(t4)
    sw zero, 32(t4)
    sw zero, 36(t4)
    sw zero, 40(t4)
    sw zero, 44(t4)
    sw zero, 48(t4)

    addi t1, t1, 1
    sw t1, PROC_PID(t0)
    li t5, PROC_RUNNABLE
    sw t5, PROC_STATE(t0)
    sw t4, PROC_SP(t0)
    mv s0, t0

    // u32 alloc_pages(u32 n)
    li a0, 1
    call alloc_pages
    mv s1, a0

    // identity-map the kernel and free ram
    la s2, __kernel_base
    la s3, __free_ram_end
.Lcreate_process_map:
    bgeu s2, s3, .Lcreate_process_mapped
    // void map_page(u32 *table1, u32 vaddr, u32 paddr, u32 flags)
    mv a0, s1
    mv a1, s2
    mv a2, s2
    li a3, PAGE_R | PAGE_W | PAGE_X
    call map_page
    li t0, PAGE_SIZE
    add s2, s2, t0
    j .Lcreate_process_map

.Lcreate_process_mapped:
    sw s1, PROC_PAGE_TABLE(s0)
    mv a0, s0

    lw ra, 28(sp)
    lw s0, 24(sp)
    lw s1, 20(sp)
    lw s2, 16(sp)
    lw s3, 12(sp)
    addi sp, sp, 32
    ret

// void yield(void)
yield:
    la t0, current_proc
    lw t1, 0(t0)
    la t2, idle_proc
    lw t2, 0(t2)

    // round-robin search for a runnable process after the current one
    lw a5, PROC_PID(t1)
    la a3, procs
    li a2, PROC_SIZE
    li a4, PROC_RUNNABLE
    li t4, PROCS_MAX
    li t3, 0
.Lyield_find:
    beq t3, t4, .Lyield_switch
    add t5, a5, t3
    remu t5, t5, t4
    mul t5, t5, a2
    add t5, t5, a3
    lw t6, PROC_STATE(t5)
    bne t6, a4, .Lyield_next
    lw t6, PROC_PID(t5)
    bgtz t6, .Lyield_take
.Lyield_next:
    addi t3, t3, 1
    j .Lyield_find
.Lyield_take:
    mv t2, t5

.Lyield_switch:
    beq t2, t1, .Lyield_return
    sw t2, 0(t0)

    // point sscratch at the top of the next process's kernel stack
    li t3, PROC_SIZE
    add t3, t2, t3
    csrw sscratch, t3

    // void switch_context(u32 *prev_sp, u32 *next_sp)
    addi a0, t1, PROC_SP
    addi a1, t2, PROC_SP
    tail switch_context

.Lyield_return:
    ret

// void delay(void)
delay:
    li t0, 30000000
.Ldelay_loop:
    nop
    addi t0, t0, -1
    bnez t0, .Ldelay_loop
    ret

// noreturn void proc_a_entry(void)
proc_a_entry:
    // void printf(const char *fmt, ...)
    la a0, .Lstarting_a
    call printf

.Lproc_a_entry_loop:
    // void putchar(char ch)
    li a0, 'A'
    call putchar

    // void yield(void)
    call yield

    // void delay(void)
    call delay
    j .Lproc_a_entry_loop

// noreturn void proc_b_entry(void)
proc_b_entry:
    // void printf(const char *fmt, ...)
    la a0, .Lstarting_b
    call printf

.Lproc_b_entry_loop:
    // void putchar(char ch)
    li a0, 'B'
    call putchar
    
    // void yield(void)
    call yield

    // void delay(void)
    call delay
    j .Lproc_b_entry_loop

// noreturn void kernel_main(void)
kernel_main:
    // void *memset(void *buf, u8 c, u32 n)
    la a0, __bss
    li a1, 0
    la a2, __bss_end
    sub a2, a2, a0
    call memset

    la t0, kernel_entry
    csrw stvec, t0

    // struct process *create_process(u32 pc)
    li a0, 0
    call create_process
    sw zero, PROC_PID(a0)
    la t0, idle_proc
    sw a0, 0(t0)
    la t0, current_proc
    sw a0, 0(t0)

    // struct process *create_process(u32 pc)
    la a0, proc_a_entry
    call create_process

    // struct process *create_process(u32 pc)
    la a0, proc_b_entry
    call create_process

    // void yield(void)
    call yield

    // noreturn void PANIC(const char *fmt, ...)
    PANIC("switched to idle process")

    .section .rodata

.Lstarting_a:
    .asciz "starting process A\n"
.Lstarting_b:
    .asciz "starting process B\n"

    .data

// u32 next_paddr
next_paddr:
    .word __free_ram

    .bss

// struct process procs[PROCS_MAX]
    .balign 16
procs:
    .space PROCS_MAX * PROC_SIZE

// struct process *current_proc
current_proc:
    .space 4

// struct process *idle_proc
idle_proc:
    .space 4

