/* ESP32-C3 direct boot: two magic words at flash offset 0, entry at offset 8 */
    .section .header, "a"
    .word 0xaedb041d
    .word 0xaedb041d

    .section .text.start, "ax",@progbits
    .globl _start
_start:
.option push 
.option norelax 
    la gp, __global_pointer$
.option pop 
    la sp, _estack

/* Load data section from flash to RAM */
    la a0, _data_lma
    la a1, _data_vma
    la a2, _edata
    bgeu a1, a2, 2f
1:
    lw t0, (a0)
    sw t0, (a1)
    addi a0, a0, 4
    addi a1, a1, 4
    bltu a1, a2, 1b
2:
/* Clear bss section */
    la a0, _sbss
    la a1, _ebss
    bgeu a0, a1, 2f
1:
    sw zero, (a0)
    addi a0, a0, 4
    bltu a0, a1, 1b
2:

    jal  SystemInit
    jal  main
1:  j    1b
