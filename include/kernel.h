#pragma once

#include "common.h"

#define STRINGIFY(x) #x
#define TOSTRING(x)  STRINGIFY(x)

// struct trap_frame { u32 ra, gp, tp, t0, t1, t2, t3, t4, t5, t6, a0, a1, a2, a3, a4, a5, a6, a7, s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, sp; }
#define TF_RA           0
#define TF_GP           4
#define TF_TP           8
#define TF_T0           12
#define TF_T1           16
#define TF_T2           20
#define TF_T3           24
#define TF_T4           28
#define TF_T5           32
#define TF_T6           36
#define TF_A0           40
#define TF_A1           44
#define TF_A2           48
#define TF_A3           52
#define TF_A4           56
#define TF_A5           60
#define TF_A6           64
#define TF_A7           68
#define TF_S0           72
#define TF_S1           76
#define TF_S2           80
#define TF_S3           84
#define TF_S4           88
#define TF_S5           92
#define TF_S6           96
#define TF_S7           100
#define TF_S8           104
#define TF_S9           108
#define TF_S10          112
#define TF_S11          116
#define TF_SP           120
#define TRAP_FRAME_SIZE 128

#define SATP_SV32       (1 << 31)
#define PAGE_V          (1 << 0)
#define PAGE_R          (1 << 1)
#define PAGE_W          (1 << 2)
#define PAGE_X          (1 << 3)
#define PAGE_U          (1 << 4)

#define PROCS_MAX       8
#define PROC_UNUSED     0
#define PROC_RUNNABLE   1
#define PROC_STACK_SIZE 8192

// struct process { i32 pid; i32 state; u32 sp; u32 reserved; u8 stack[8192]; }
#define PROC_PID        0
#define PROC_STATE      4
#define PROC_SP         8
#define PROC_PAGE_TABLE 12
#define PROC_STACK      16
#define PROC_SIZE       (PROC_STACK + PROC_STACK_SIZE)

// noreturn void PANIC(const char *fmt, ...)
#define PANIC(fmt)                                                            \
    .pushsection .rodata;                                                     \
1:  .ascii "PANIC: ", __FILE__, ":", TOSTRING(__LINE__), ": ", fmt, "\n";     \
    .byte 0;                                                                  \
    .popsection;                                                              \
    la a0, 1b;                                                                \
    call panic
    
