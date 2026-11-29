#pragma once

#define STRINGIFY(x) #x
#define TOSTRING(x)  STRINGIFY(x)

// noreturn void PANIC(const char *fmt, ...)
#define PANIC(fmt)                                                            \
    .pushsection .rodata;                                                     \
1:  .ascii "PANIC: ", __FILE__, ":", TOSTRING(__LINE__), ": ", fmt, "\n";     \
    .byte 0;                                                                  \
    .popsection;                                                              \
    la a0, 1b;                                                                \
    call panic
    
