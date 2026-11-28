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

// noreturn void kernel_main(void)
kernel_main:
    // void *memset(void *buf, u8 c, u32 n)
    la a0, __bss
    li a1, 0
    la a2, __bss_end
    sub a2, a2, a0
    call memset

.Lkernel_main_halt:
    j .Lkernel_main_halt
    
