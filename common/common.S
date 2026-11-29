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

// void *memcpy(void *dst, const void *src, u32 n)
    .global memcpy
memcpy:
    mv t0, a0
    add t1, a0, a2
.Lmemcpy_loop:
    beq t0, t1, .Lmemcpy_done
    lbu t2, 0(a1)
    sb t2, 0(t0)
    addi a1, a1, 1
    addi t0, t0, 1
    j .Lmemcpy_loop
.Lmemcpy_done:
    ret

// char *strcpy(char *dst, const char *src)
    .global strcpy
strcpy:
    mv t0, a0
.Lstrcpy_loop:
    lbu t1, 0(a1)
    sb t1, 0(t0)
    addi a1, a1, 1
    addi t0, t0, 1
    bnez t1, .Lstrcpy_loop
    ret

// i32 strcmp(const char *s1, const char *s2)
    .global strcmp
strcmp:
.Lstrcmp_loop:
    lbu t0, 0(a0)
    lbu t1, 0(a1)
    beqz t0, .Lstrcmp_done
    bne t0, t1, .Lstrcmp_done
    addi a0, a0, 1
    addi a1, a1, 1
    j .Lstrcmp_loop
.Lstrcmp_done:
    sub a0, t0, t1
    ret
    
// void printf(const char *fmt, ...)
//   s0 = fmt cursor
//   s1 = next variadic argument
//   s2/s3 = conversion scratch
    .global printf
printf:
    addi sp, sp, -64
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)

    // spill a1-a7 directly below the caller's stack arguments
    sw a1, 36(sp)
    sw a2, 40(sp)
    sw a3, 44(sp)
    sw a4, 48(sp)
    sw a5, 52(sp)
    sw a6, 56(sp)
    sw a7, 60(sp)

    mv s0, a0
    addi s1, sp, 36

.Lprintf_loop:
    lbu t0, 0(s0)
    beqz t0, .Lprintf_done
    li t1, '%'
    beq t0, t1, .Lprintf_spec

    // void putchar(char ch)
    mv a0, t0
    call putchar
    j .Lprintf_next

.Lprintf_spec:
    addi s0, s0, 1
    lbu t0, 0(s0)
    beqz t0, .Lprintf_trailing
    li t1, '%'
    beq t0, t1, .Lprintf_percent
    li t1, 's'
    beq t0, t1, .Lprintf_string
    li t1, 'd'
    beq t0, t1, .Lprintf_decimal
    li t1, 'x'
    beq t0, t1, .Lprintf_hex
    j .Lprintf_next

.Lprintf_trailing:
    // void putchar(char ch)
    li a0, '%'
    call putchar
    j .Lprintf_done

.Lprintf_percent:
    // void putchar(char ch)
    li a0, '%'
    call putchar
    j .Lprintf_next

.Lprintf_string:
    lw s2, 0(s1)
    addi s1, s1, 4
.Lprintf_string_loop:
    // void putchar(char ch)
    lbu a0, 0(s2)
    beqz a0, .Lprintf_next
    call putchar
    addi s2, s2, 1
    j .Lprintf_string_loop

.Lprintf_decimal:
    lw s2, 0(s1)
    addi s1, s1, 4
    bgez s2, .Lprintf_decimal_scale_init

    // void putchar(char ch)
    li a0, '-'
    call putchar
    neg s2, s2

    // find the largest power of ten not above the magnitude
.Lprintf_decimal_scale_init:
    li s3, 1
.Lprintf_decimal_scale:
    divu t0, s2, s3
    li t1, 9
    bleu t0, t1, .Lprintf_decimal_digit
    li t1, 10
    mul s3, s3, t1
    j .Lprintf_decimal_scale

.Lprintf_decimal_digit:
    // void putchar(char ch)
    divu a0, s2, s3
    addi a0, a0, '0'
    call putchar
    remu s2, s2, s3
    li t0, 10
    divu s3, s3, t0
    bnez s3, .Lprintf_decimal_digit
    j .Lprintf_next

.Lprintf_hex:
    lw s2, 0(s1)
    addi s1, s1, 4
    li s3, 28
.Lprintf_hex_digit:
    // void putchar(char ch)
    srl t0, s2, s3
    andi t0, t0, 0xf
    la t1, .Lhex_digits
    add t1, t1, t0
    lbu a0, 0(t1)
    call putchar
    addi s3, s3, -4
    bgez s3, .Lprintf_hex_digit

.Lprintf_next:
    addi s0, s0, 1
    j .Lprintf_loop

.Lprintf_done:
    lw ra, 28(sp)
    lw s0, 24(sp)
    lw s1, 20(sp)
    lw s2, 16(sp)
    lw s3, 12(sp)
    addi sp, sp, 64
    ret

    .section .rodata

.Lhex_digits:
    .ascii "0123456789abcdef"
    
