    .syntax unified
    .thumb

    .section .text.osDelay,"ax",%progbits
    .global osDelay
    .type   osDelay, %function
    .thumb_func
osDelay:
    push {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    ldr r4, =current_task
    ldr r5, [r4]
    str sp, [r5]
    call taskSwitch
    ldr r5, [r4]
    ldr sp, [r5]
    pop {r4, r5, r6, r7, r8, r9, r10, r11, pc}
