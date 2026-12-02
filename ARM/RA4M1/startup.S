  .syntax unified
  .cpu cortex-m4
  .fpu fpv4-sp-d16
  .thumb
  
.global  Default_Handler

/* necessary symbols defined in linker script to initialize data */
.word  _sidata
.word  _sdata
.word  _edata
.word  _sbss
.word  _ebss

  .section  .text.Reset_Handler
  .weak  _start
  .type  _start, %function

/* reset Handler */
_start:
  movs r1, #0
  b DataInit

CopyData:
  ldr r3, =_sidata
  ldr r3, [r3, r1]
  str r3, [r0, r1]
  adds r1, r1, #4
    
DataInit:
  ldr r0, =_sdata
  ldr r3, =_edata
  adds r2, r0, r1
  cmp r2, r3
  bcc CopyData
  ldr r2, =_sbss
  b Zerobss

FillZerobss:
  movs r3, #0
  str r3, [r2], #4
    
Zerobss:
  ldr r3, = _ebss
  cmp r2, r3
  bcc FillZerobss
  /* Call SystemInit function */
  bl  SystemInit
  /*Call the main function */
  bl main
loop:
  b loop
.size _start, .-_start

    .section .text.Default_Handler,"ax",%progbits
Default_Handler:
Infinite_Loop:
  b Infinite_Loop
  .size Default_Handler, .-Default_Handler

   .section  .vectors,"a",%progbits
   .global __gVectors

__gVectors:
                    .word _sp                                     /* Top of Stack */
                    .word _start                                  /* Reset Handler */
                    .word NMI_Handler                             /* NMI Handler */
                    .word HardFault_Handler                       /* Hard Fault Handler */
                    .word MemManage_Handler                       /* MPU Fault Handler */
                    .word BusFault_Handler                        /* Bus Fault Handler */
                    .word UsageFault_Handler                      /* Usage Fault Handler */
                    .word SecureFault_Handler                     /* Secure Fault Handler */
                    .word 0                                       /* Reserved */
                    .word 0                                       /* Reserved */
                    .word 0                                       /* Reserved */
                    .word SVC_Handler                             /* SVCall Handler */
                    .word DebugMon_Handler                        /* Debug Monitor Handler */
                    .word 0                                       /* Reserved */
                    .word PendSV_Handler                          /* PendSV Handler */
                    .word SysTick_Handler                         /* SysTick Handler */
                    .word ApplicationInterrupt0Handler
                    .word ApplicationInterrupt1Handler
                    .word ApplicationInterrupt2Handler
                    .word ApplicationInterrupt3Handler
                    .word ApplicationInterrupt4Handler
                    .word ApplicationInterrupt5Handler
                    .word ApplicationInterrupt6Handler
                    .word ApplicationInterrupt7Handler
                    .word ApplicationInterrupt8Handler
                    .word ApplicationInterrupt9Handler
                    .word ApplicationInterrupt10Handler
                    .word ApplicationInterrupt11Handler
                    .word ApplicationInterrupt12Handler
                    .word ApplicationInterrupt13Handler
                    .word ApplicationInterrupt14Handler
                    .word ApplicationInterrupt15Handler
                    .word ApplicationInterrupt16Handler
                    .word ApplicationInterrupt17Handler
                    .word ApplicationInterrupt18Handler
                    .word ApplicationInterrupt19Handler
                    .word ApplicationInterrupt20Handler
                    .word ApplicationInterrupt21Handler
                    .word ApplicationInterrupt22Handler
                    .word ApplicationInterrupt23Handler
                    .word ApplicationInterrupt24Handler
                    .word ApplicationInterrupt25Handler
                    .word ApplicationInterrupt26Handler
                    .word ApplicationInterrupt27Handler
                    .word ApplicationInterrupt28Handler
                    .word ApplicationInterrupt29Handler
                    .word ApplicationInterrupt30Handler
                    .word ApplicationInterrupt31Handler

  .size   __gVectors, . - __gVectors

  .weak NMI_Handler
  .thumb_set NMI_Handler,Default_Handler

  .weak HardFault_Handler
  .thumb_set HardFault_Handler,Default_Handler

  .weak MemManage_Handler
  .thumb_set MemManage_Handler,Default_Handler

  .weak BusFault_Handler
  .thumb_set BusFault_Handler,Default_Handler

  .weak UsageFault_Handler
  .thumb_set UsageFault_Handler,Default_Handler

  .weak SecureFault_Handler
  .thumb_set SecureFault_Handler,Default_Handler

  .weak SVC_Handler
  .thumb_set SVC_Handler,Default_Handler

  .weak DebugMon_Handler
  .thumb_set DebugMon_Handler,Default_Handler

  .weak PendSV_Handler
  .thumb_set PendSV_Handler,Default_Handler

  .weak SysTick_Handler
  .thumb_set SysTick_Handler,Default_Handler

  .section .text.ApplicationInterruptHandlers,"ax",%progbits

.thumb_func
ApplicationInterrupt0Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt1Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #4]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt2Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #8]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt3Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #12]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt4Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #16]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt5Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #20]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt6Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #24]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt7Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #28]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt8Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #32]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt9Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #36]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt10Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #40]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt11Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #44]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt12Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #48]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt13Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #52]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt14Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #56]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt15Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #60]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt16Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #64]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt17Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #68]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt18Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #72]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt19Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #76]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt20Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #80]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt21Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #84]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt22Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #88]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt23Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #92]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt24Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #96]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt25Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #100]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt26Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #104]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt27Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #108]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt28Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #112]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt29Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #116]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt30Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #120]
  blx r0
  pop {r4, pc}

.thumb_func
ApplicationInterrupt31Handler:
  push {r4, lr}
  ldr r0, =handler_table
  ldr r0, [r0, #124]
  blx r0
  pop {r4, pc}

   .section  .data
   .align 4
   .global handler_table
handler_table:
    .rept 32
    .word Default_Handler
    .endr
