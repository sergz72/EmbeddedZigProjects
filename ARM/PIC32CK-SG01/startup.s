  .syntax unified
	.cpu cortex-m33
	.fpu softvfp
	.thumb

.global g_pfnVectors
.global Default_Handler

/* start address for the initialization values of the .data section.
defined in linker script */
.word _sidata
/* start address for the .data section. defined in linker script */
.word _sdata
/* end address for the .data section. defined in linker script */
.word _edata
/* start address for the .bss section. defined in linker script */
.word _sbss
/* end address for the .bss section. defined in linker script */
.word _ebss

/**
  * @brief  This is the code that gets called when the processor first
  *          starts execution following a reset event. Only the absolutely
  *          necessary set is performed, after which the application
  *          supplied main() routine is called.
  * @param  None
  * @retval : None
  */

    .section	.text.Reset_Handler
	.weak	Reset_Handler
	.type	Reset_Handler, %function
Reset_Handler:
  ldr   r0, =_estack
  mov   sp, r0          /* set stack pointer */

/* Copy the data segment initializers from flash to SRAM */
  ldr r0, =_sdata
  ldr r1, =_edata
  ldr r2, =_sidata
  movs r3, #0
  b LoopCopyDataInit

CopyDataInit:
  ldr r4, [r2, r3]
  str r4, [r0, r3]
  adds r3, r3, #4

LoopCopyDataInit:
  adds r4, r0, r3
  cmp r4, r1
  bcc CopyDataInit

/* Zero fill the bss segment. */
  ldr r2, =_sbss
  ldr r4, =_ebss
  movs r3, #0
  b LoopFillZerobss

FillZerobss:
  str  r3, [r2]
  adds r2, r2, #4

LoopFillZerobss:
  cmp r2, r4
  bcc FillZerobss

/* Call the clock system initialization function.*/
  bl  SystemInit
/* Call static constructors */
  //bl __libc_init_array
/* Call the application's entry point.*/
  bl main

LoopForever:
    b LoopForever

  .size Reset_Handler, .-Reset_Handler

/**
 * @brief  This is the code that gets called when the processor receives an
 *         unexpected interrupt.  This simply enters an infinite loop, preserving
 *         the system state for examination by a debugger.
 *
 * @param  None
 * @retval : None
*/
  .section .text.Default_Handler,"ax",%progbits
Default_Handler:
Infinite_Loop:
  b Infinite_Loop
  .size Default_Handler, .-Default_Handler

/******************************************************************************
*
* The STM32H563xx vector table.  Note that the proper constructs
* must be placed on this to ensure that it ends up at physical address
* 0x0000.0000.
*
******************************************************************************/
  .section .isr_vector,"a",%progbits
  .type g_pfnVectors, %object

g_pfnVectors:
	.word	_estack
	.word	Reset_Handler
  .word   NMI_Handler
  .word   HardFault_Handler
  .word   MemManage_Handler
  .word   BusFault_Handler
  .word   UsageFault_Handler
  .word   SecureFaultMonitor_Handler
  .word   0
  .word   0
  .word   0
  .word   SVC_Handler
  .word   DebugMon_Handler
  .word   0
  .word   PendSV_Handler
  .word   SysTick_Handler
  .word   FCR_ERR_Handler
  .word   FCR_FLT_Handler
  .word   FCW_Handler
  .word   PM_Handler
  .word   SUPC_Handler
  .word   OSCCTRL_XOSC_Handler
  .word   OSCCTRL_DFLL_Handler
  .word   OSCCTRL_PLL0_Handler
  .word   OSC32KCTRL_Handler
  .word   MCLK_Handler
  .word   FREQM_Handler
  .word   WDT_Handler
  .word   RTC_Handler
  .word   EIC_EXTINT_0_Handler
  .word   EIC_EXTINT_1_Handler
  .word   EIC_EXTINT_2_Handler
  .word   EIC_EXTINT_3_Handler
  .word   EIC_EXTINT_4_Handler
  .word   EIC_EXTINT_5_Handler
  .word   EIC_EXTINT_6_Handler
  .word   EIC_EXTINT_7_Handler
  .word   EIC_EXTINT_8_Handler
  .word   EIC_EXTINT_9_Handler
  .word   EIC_EXTINT_10_Handler
  .word   EIC_EXTINT_11_Handler
  .word   EIC_EXTINT_12_Handler
  .word   EIC_EXTINT_13_Handler
  .word   EIC_EXTINT_14_Handler
  .word   EIC_EXTINT_15_Handler
  .word   EIC_NSCHK_Handler
  .word   PAC_Handler
  .word   TRAM_Handler
  .word   PORT_Handler
  .word   DMA0_PRI0_Handler
  .word   DMA0_PRI1_Handler
  .word   DMA0_PRI2_Handler
  .word   DMA1_PRI0_Handler
  .word   DMA1_PRI1_Handler
  .word   HMATRIX_Handler
  .word   EVSYS_0_Handler
  .word   EVSYS_1_Handler
  .word   EVSYS_2_Handler
  .word   EVSYS_3_Handler
  .word   EVSYS_OTHER_Handler
  .word   SERCOM0_56_Handler
  .word   SERCOM0_0_Handler
  .word   SERCOM0_1_Handler
  .word   SERCOM0_2_Handler
  .word   SERCOM0_3_Handler
  .word   SERCOM0_4_Handler
  .word   SERCOM1_56_Handler
  .word   SERCOM1_0_Handler
  .word   SERCOM1_1_Handler
  .word   SERCOM1_2_Handler
  .word   SERCOM1_3_Handler
  .word   SERCOM1_4_Handler
  .word   SERCOM2_56_Handler
  .word   SERCOM2_0_Handler
  .word   SERCOM2_1_Handler
  .word   SERCOM2_2_Handler
  .word   SERCOM2_3_Handler
  .word   SERCOM2_4_Handler
  .word   SERCOM3_56_Handler
  .word   SERCOM3_0_Handler
  .word   SERCOM3_1_Handler
  .word   SERCOM3_2_Handler
  .word   SERCOM3_3_Handler
  .word   SERCOM3_4_Handler
  .word   TCC0_OTHER_Handler
  .word   TCC0_MC0_Handler
  .word   TCC0_MC1_Handler
  .word   TCC0_MC2_Handler
  .word   TCC0_MC3_Handler
  .word   TCC0_MC4_Handler
  .word   TCC0_MC5_Handler
  .word   TCC1_OTHER_Handler
  .word   TCC1_MC0_Handler
  .word   TCC1_MC1_Handler
  .word   TCC1_MC2_Handler
  .word   TCC1_MC3_Handler
  .word   TCC1_MC4_Handler
  .word   TCC1_MC5_Handler
  .word   TCC2_OTHER_Handler
  .word   TCC2_MC0_Handler
  .word   TCC2_MC1_Handler
  .word   TCC2_MC2_Handler
  .word   TCC2_MC3_Handler
  .word   TCC2_MC4_Handler
  .word   TCC2_MC5_Handler
  .word   TCC3_OTHER_Handler
  .word   TCC3_MC0_Handler
  .word   TCC3_MC1_Handler
  .word   TCC3_MC2_Handler
  .word   TCC3_MC3_Handler
  .word   TCC3_MC4_Handler
  .word   TCC3_MC5_Handler
  .word   SERCOM4_56_Handler
  .word   SERCOM4_0_Handler
  .word   SERCOM4_1_Handler
  .word   SERCOM4_2_Handler
  .word   SERCOM4_3_Handler
  .word   SERCOM4_4_Handler
  .word   SERCOM5_56_Handler
  .word   SERCOM5_0_Handler
  .word   SERCOM5_1_Handler
  .word   SERCOM5_2_Handler
  .word   SERCOM5_3_Handler
  .word   SERCOM5_4_Handler
  .word   SERCOM6_56_Handler
  .word   SERCOM6_0_Handler
  .word   SERCOM6_1_Handler
  .word   SERCOM6_2_Handler
  .word   SERCOM6_3_Handler
  .word   SERCOM6_4_Handler
  .word   SERCOM7_56_Handler
  .word   SERCOM7_0_Handler
  .word   SERCOM7_1_Handler
  .word   SERCOM7_2_Handler
  .word   SERCOM7_3_Handler
  .word   SERCOM7_4_Handler
  .word   TCC4_OTHER_Handler
  .word   TCC4_MC0_Handler
  .word   TCC4_MC1_Handler
  .word   TCC5_OTHER_Handler
  .word   TCC5_MC0_Handler
  .word   TCC5_MC1_Handler
  .word   TCC6_OTHER_Handler
  .word   TCC6_MC0_Handler
  .word   TCC6_MC1_Handler
  .word   TCC7_OTHER_Handler
  .word   TCC7_MC0_Handler
  .word   TCC7_MC1_Handler
  .word   ADC_GLOBAL_Handler
  .word   ADC_CORE1_Handler
  .word   Reserved2_Handler
  .word   Reserved3_Handler
  .word   Reserved4_Handler
  .word   Reserved5_Handler
  .word   AC_Handler
  .word   PTC_Handler
  .word   SPI_IXS_Handler
  .word   PCC_Handler
  .word   PDEC_Handler
  .word   CAN0_Handler
  .word   CAN1_Handler
  .word   ETH_Handler
  .word   SQI_Handler
  .word   TRNG_Handler
  .word   SDMMC0_Handler
  .word   SDMMC1_Handler
  .word   USB_OTHER_Handler
  .word   USB_SOF_Handler
  .word   USB_TRCPT0_Handler
  .word   USB_TRCPT1_Handler
  .word   0
  .word   HSM_ERROR_Handler
  .word   HSM_TXINT_Handler
  .word   HSM_RXINT_Handler

  .size g_pfnVectors, .-g_pfnVectors

/*******************************************************************************
*
* Provide weak aliases for each Exception handler to the Default_Handler.
* As they are weak aliases, any function with the same name will override
* this definition.
*
*******************************************************************************/

  .weak   NMI_Handler
  .thumb_set NMI_Handler,Default_Handler

  .weak   HardFault_Handler
  .thumb_set HardFault_Handler,Default_Handler

  .weak   MemManage_Handler
  .thumb_set MemManage_Handler,Default_Handler

  .weak   BusFault_Handler
  .thumb_set BusFault_Handler,Default_Handler

  .weak   UsageFault_Handler
  .thumb_set UsageFault_Handler,Default_Handler

  .weak   SecureFaultMonitor_Handler
  .thumb_set SecureFaultMonitor_Handler,Default_Handler

  .weak   SVC_Handler
  .thumb_set SVC_Handler,Default_Handler

  .weak   DebugMon_Handler
  .thumb_set DebugMon_Handler,Default_Handler

  .weak   PendSV_Handler
  .thumb_set PendSV_Handler,Default_Handler

  .weak   SysTick_Handler
  .thumb_set SysTick_Handler,Default_Handler

  .weak   FCR_ERR_Handler
  .thumb_set FCR_ERR_Handler,Default_Handler

  .weak   FCR_FLT_Handler
  .thumb_set FCR_FLT_Handler,Default_Handler

  .weak   FCW_Handler
  .thumb_set FCW_Handler,Default_Handler

  .weak   PM_Handler
  .thumb_set PM_Handler,Default_Handler

  .weak   SUPC_Handler
  .thumb_set SUPC_Handler,Default_Handler

  .weak   OSCCTRL_XOSC_Handler
  .thumb_set OSCCTRL_XOSC_Handler,Default_Handler

  .weak   OSCCTRL_DFLL_Handler
  .thumb_set OSCCTRL_DFLL_Handler,Default_Handler

  .weak   OSCCTRL_PLL0_Handler
  .thumb_set OSCCTRL_PLL0_Handler,Default_Handler

  .weak   OSC32KCTRL_Handler
  .thumb_set OSC32KCTRL_Handler,Default_Handler

  .weak   MCLK_Handler
  .thumb_set MCLK_Handler,Default_Handler

  .weak   FREQM_Handler
  .thumb_set FREQM_Handler,Default_Handler

  .weak   WDT_Handler
  .thumb_set WDT_Handler,Default_Handler

  .weak   RTC_Handler
  .thumb_set RTC_Handler,Default_Handler

  .weak   EIC_EXTINT_0_Handler
  .thumb_set EIC_EXTINT_0_Handler,Default_Handler

  .weak   EIC_EXTINT_1_Handler
  .thumb_set EIC_EXTINT_1_Handler,Default_Handler

  .weak   EIC_EXTINT_2_Handler
  .thumb_set EIC_EXTINT_2_Handler,Default_Handler

  .weak   EIC_EXTINT_3_Handler
  .thumb_set EIC_EXTINT_3_Handler,Default_Handler

  .weak   EIC_EXTINT_4_Handler
  .thumb_set EIC_EXTINT_4_Handler,Default_Handler

  .weak   EIC_EXTINT_5_Handler
  .thumb_set EIC_EXTINT_5_Handler,Default_Handler

  .weak   EIC_EXTINT_6_Handler
  .thumb_set EIC_EXTINT_6_Handler,Default_Handler

  .weak   EIC_EXTINT_7_Handler
  .thumb_set EIC_EXTINT_7_Handler,Default_Handler

  .weak   EIC_EXTINT_8_Handler
  .thumb_set EIC_EXTINT_8_Handler,Default_Handler

  .weak   EIC_EXTINT_9_Handler
  .thumb_set EIC_EXTINT_9_Handler,Default_Handler

  .weak   EIC_EXTINT_10_Handler
  .thumb_set EIC_EXTINT_10_Handler,Default_Handler

  .weak   EIC_EXTINT_11_Handler
  .thumb_set EIC_EXTINT_11_Handler,Default_Handler

  .weak   EIC_EXTINT_12_Handler
  .thumb_set EIC_EXTINT_12_Handler,Default_Handler

  .weak   EIC_EXTINT_13_Handler
  .thumb_set EIC_EXTINT_13_Handler,Default_Handler

  .weak   EIC_EXTINT_14_Handler
  .thumb_set EIC_EXTINT_14_Handler,Default_Handler

  .weak   EIC_EXTINT_15_Handler
  .thumb_set EIC_EXTINT_15_Handler,Default_Handler

  .weak   EIC_NSCHK_Handler
  .thumb_set EIC_NSCHK_Handler,Default_Handler

  .weak   PAC_Handler
  .thumb_set PAC_Handler,Default_Handler

  .weak   TRAM_Handler
  .thumb_set TRAM_Handler,Default_Handler

  .weak   PORT_Handler
  .thumb_set PORT_Handler,Default_Handler

  .weak   DMA0_PRI0_Handler
  .thumb_set DMA0_PRI0_Handler,Default_Handler

  .weak   DMA0_PRI1_Handler
  .thumb_set DMA0_PRI1_Handler,Default_Handler

  .weak   DMA0_PRI2_Handler
  .thumb_set DMA0_PRI2_Handler,Default_Handler

  .weak   DMA1_PRI0_Handler
  .thumb_set DMA1_PRI0_Handler,Default_Handler

  .weak   DMA1_PRI1_Handler
  .thumb_set DMA1_PRI1_Handler,Default_Handler

  .weak   HMATRIX_Handler
  .thumb_set HMATRIX_Handler,Default_Handler

  .weak   EVSYS_0_Handler
  .thumb_set EVSYS_0_Handler,Default_Handler

  .weak   EVSYS_1_Handler
  .thumb_set EVSYS_1_Handler,Default_Handler

  .weak   EVSYS_2_Handler
  .thumb_set EVSYS_2_Handler,Default_Handler

  .weak   EVSYS_3_Handler
  .thumb_set EVSYS_3_Handler,Default_Handler

  .weak   EVSYS_OTHER_Handler
  .thumb_set EVSYS_OTHER_Handler,Default_Handler

  .weak   SERCOM0_56_Handler
  .thumb_set SERCOM0_56_Handler,Default_Handler

  .weak   SERCOM0_0_Handler
  .thumb_set SERCOM0_0_Handler,Default_Handler

  .weak   SERCOM0_1_Handler
  .thumb_set SERCOM0_1_Handler,Default_Handler

  .weak   SERCOM0_2_Handler
  .thumb_set SERCOM0_2_Handler,Default_Handler

  .weak   SERCOM0_3_Handler
  .thumb_set SERCOM0_3_Handler,Default_Handler

  .weak   SERCOM0_4_Handler
  .thumb_set SERCOM0_4_Handler,Default_Handler

  .weak   SERCOM1_56_Handler
  .thumb_set SERCOM1_56_Handler,Default_Handler

  .weak   SERCOM1_0_Handler
  .thumb_set SERCOM1_0_Handler,Default_Handler

  .weak   SERCOM1_1_Handler
  .thumb_set SERCOM1_1_Handler,Default_Handler

  .weak   SERCOM1_2_Handler
  .thumb_set SERCOM1_2_Handler,Default_Handler

  .weak   SERCOM1_3_Handler
  .thumb_set SERCOM1_3_Handler,Default_Handler

  .weak   SERCOM1_4_Handler
  .thumb_set SERCOM1_4_Handler,Default_Handler

  .weak   SERCOM2_56_Handler
  .thumb_set SERCOM2_56_Handler,Default_Handler

  .weak   SERCOM2_0_Handler
  .thumb_set SERCOM2_0_Handler,Default_Handler

  .weak   SERCOM2_1_Handler
  .thumb_set SERCOM2_1_Handler,Default_Handler

  .weak   SERCOM2_2_Handler
  .thumb_set SERCOM2_2_Handler,Default_Handler

  .weak   SERCOM2_3_Handler
  .thumb_set SERCOM2_3_Handler,Default_Handler

  .weak   SERCOM2_4_Handler
  .thumb_set SERCOM2_4_Handler,Default_Handler

  .weak   SERCOM3_56_Handler
  .thumb_set SERCOM3_56_Handler,Default_Handler

  .weak   SERCOM3_0_Handler
  .thumb_set SERCOM3_0_Handler,Default_Handler

  .weak   SERCOM3_1_Handler
  .thumb_set SERCOM3_1_Handler,Default_Handler

  .weak   SERCOM3_2_Handler
  .thumb_set SERCOM3_2_Handler,Default_Handler

  .weak   SERCOM3_3_Handler
  .thumb_set SERCOM3_3_Handler,Default_Handler

  .weak   SERCOM3_4_Handler
  .thumb_set SERCOM3_4_Handler,Default_Handler

  .weak   TCC0_OTHER_Handler
  .thumb_set TCC0_OTHER_Handler,Default_Handler

  .weak   TCC0_MC0_Handler
  .thumb_set TCC0_MC0_Handler,Default_Handler

  .weak   TCC0_MC1_Handler
  .thumb_set TCC0_MC1_Handler,Default_Handler

  .weak   TCC0_MC2_Handler
  .thumb_set TCC0_MC2_Handler,Default_Handler

  .weak   TCC0_MC3_Handler
  .thumb_set TCC0_MC3_Handler,Default_Handler

  .weak   TCC0_MC4_Handler
  .thumb_set TCC0_MC4_Handler,Default_Handler

  .weak   TCC0_MC5_Handler
  .thumb_set TCC0_MC5_Handler,Default_Handler

  .weak   TCC1_OTHER_Handler
  .thumb_set TCC1_OTHER_Handler,Default_Handler

  .weak   TCC1_MC0_Handler
  .thumb_set TCC1_MC0_Handler,Default_Handler

  .weak   TCC1_MC1_Handler
  .thumb_set TCC1_MC1_Handler,Default_Handler

  .weak   TCC1_MC2_Handler
  .thumb_set TCC1_MC2_Handler,Default_Handler

  .weak   TCC1_MC3_Handler
  .thumb_set TCC1_MC3_Handler,Default_Handler

  .weak   TCC1_MC4_Handler
  .thumb_set TCC1_MC4_Handler,Default_Handler

  .weak   TCC1_MC5_Handler
  .thumb_set TCC1_MC5_Handler,Default_Handler

  .weak   TCC2_OTHER_Handler
  .thumb_set TCC2_OTHER_Handler,Default_Handler

  .weak   TCC2_MC0_Handler
  .thumb_set TCC2_MC0_Handler,Default_Handler

  .weak   TCC2_MC1_Handler
  .thumb_set TCC2_MC1_Handler,Default_Handler

  .weak   TCC2_MC2_Handler
  .thumb_set TCC2_MC2_Handler,Default_Handler

  .weak   TCC2_MC3_Handler
  .thumb_set TCC2_MC3_Handler,Default_Handler

  .weak   TCC2_MC4_Handler
  .thumb_set TCC2_MC4_Handler,Default_Handler

  .weak   TCC2_MC5_Handler
  .thumb_set TCC2_MC5_Handler,Default_Handler

  .weak   TCC3_OTHER_Handler
  .thumb_set TCC3_OTHER_Handler,Default_Handler

  .weak   TCC3_MC0_Handler
  .thumb_set TCC3_MC0_Handler,Default_Handler

  .weak   TCC3_MC1_Handler
  .thumb_set TCC3_MC1_Handler,Default_Handler

  .weak   TCC3_MC2_Handler
  .thumb_set TCC3_MC2_Handler,Default_Handler

  .weak   TCC3_MC3_Handler
  .thumb_set TCC3_MC3_Handler,Default_Handler

  .weak   TCC3_MC4_Handler
  .thumb_set TCC3_MC4_Handler,Default_Handler

  .weak   TCC3_MC5_Handler
  .thumb_set TCC3_MC5_Handler,Default_Handler

  .weak   SERCOM4_56_Handler
  .thumb_set SERCOM4_56_Handler,Default_Handler

  .weak   SERCOM4_0_Handler
  .thumb_set SERCOM4_0_Handler,Default_Handler

  .weak   SERCOM4_1_Handler
  .thumb_set SERCOM4_1_Handler,Default_Handler

  .weak   SERCOM4_2_Handler
  .thumb_set SERCOM4_2_Handler,Default_Handler

  .weak   SERCOM4_3_Handler
  .thumb_set SERCOM4_3_Handler,Default_Handler

  .weak   SERCOM4_4_Handler
  .thumb_set SERCOM4_4_Handler,Default_Handler

  .weak   SERCOM5_56_Handler
  .thumb_set SERCOM5_56_Handler,Default_Handler

  .weak   SERCOM5_0_Handler
  .thumb_set SERCOM5_0_Handler,Default_Handler

  .weak   SERCOM5_1_Handler
  .thumb_set SERCOM5_1_Handler,Default_Handler

  .weak   SERCOM5_2_Handler
  .thumb_set SERCOM5_2_Handler,Default_Handler

  .weak   SERCOM5_3_Handler
  .thumb_set SERCOM5_3_Handler,Default_Handler

  .weak   SERCOM5_4_Handler
  .thumb_set SERCOM5_4_Handler,Default_Handler

  .weak   SERCOM6_56_Handler
  .thumb_set SERCOM6_56_Handler,Default_Handler

  .weak   SERCOM6_0_Handler
  .thumb_set SERCOM6_0_Handler,Default_Handler

  .weak   SERCOM6_1_Handler
  .thumb_set SERCOM6_1_Handler,Default_Handler

  .weak   SERCOM6_2_Handler
  .thumb_set SERCOM6_2_Handler,Default_Handler

  .weak   SERCOM6_3_Handler
  .thumb_set SERCOM6_3_Handler,Default_Handler

  .weak   SERCOM6_4_Handler
  .thumb_set SERCOM6_4_Handler,Default_Handler

  .weak   SERCOM7_56_Handler
  .thumb_set SERCOM7_56_Handler,Default_Handler

  .weak   SERCOM7_0_Handler
  .thumb_set SERCOM7_0_Handler,Default_Handler

  .weak   SERCOM7_1_Handler
  .thumb_set SERCOM7_1_Handler,Default_Handler

  .weak   SERCOM7_2_Handler
  .thumb_set SERCOM7_2_Handler,Default_Handler

  .weak   SERCOM7_3_Handler
  .thumb_set SERCOM7_3_Handler,Default_Handler

  .weak   SERCOM7_4_Handler
  .thumb_set SERCOM7_4_Handler,Default_Handler

  .weak   TCC4_OTHER_Handler
  .thumb_set TCC4_OTHER_Handler,Default_Handler

  .weak   TCC4_MC0_Handler
  .thumb_set TCC4_MC0_Handler,Default_Handler

  .weak   TCC4_MC1_Handler
  .thumb_set TCC4_MC1_Handler,Default_Handler

  .weak   TCC5_OTHER_Handler
  .thumb_set TCC5_OTHER_Handler,Default_Handler

  .weak   TCC5_MC0_Handler
  .thumb_set TCC5_MC0_Handler,Default_Handler

  .weak   TCC5_MC1_Handler
  .thumb_set TCC5_MC1_Handler,Default_Handler

  .weak   TCC6_OTHER_Handler
  .thumb_set TCC6_OTHER_Handler,Default_Handler

  .weak   TCC6_MC0_Handler
  .thumb_set TCC6_MC0_Handler,Default_Handler

  .weak   TCC6_MC1_Handler
  .thumb_set TCC6_MC1_Handler,Default_Handler

  .weak   TCC7_OTHER_Handler
  .thumb_set TCC7_OTHER_Handler,Default_Handler

  .weak   TCC7_MC0_Handler
  .thumb_set TCC7_MC0_Handler,Default_Handler

  .weak   TCC7_MC1_Handler
  .thumb_set TCC7_MC1_Handler,Default_Handler

  .weak   ADC_GLOBAL_Handler
  .thumb_set ADC_GLOBAL_Handler,Default_Handler

  .weak   ADC_CORE1_Handler
  .thumb_set ADC_CORE1_Handler,Default_Handler

  .weak   Reserved2_Handler
  .thumb_set Reserved2_Handler,Default_Handler

  .weak   Reserved3_Handler
  .thumb_set Reserved3_Handler,Default_Handler

  .weak   Reserved4_Handler
  .thumb_set Reserved4_Handler,Default_Handler

  .weak   Reserved5_Handler
  .thumb_set Reserved5_Handler,Default_Handler

  .weak   AC_Handler
  .thumb_set AC_Handler,Default_Handler

  .weak   PTC_Handler
  .thumb_set PTC_Handler,Default_Handler

  .weak   SPI_IXS_Handler
  .thumb_set SPI_IXS_Handler,Default_Handler

  .weak   PCC_Handler
  .thumb_set PCC_Handler,Default_Handler

  .weak   PDEC_Handler
  .thumb_set PDEC_Handler,Default_Handler

  .weak   CAN0_Handler
  .thumb_set CAN0_Handler,Default_Handler

  .weak   CAN1_Handler
  .thumb_set CAN1_Handler,Default_Handler

  .weak   ETH_Handler
  .thumb_set ETH_Handler,Default_Handler

  .weak   SQI_Handler
  .thumb_set SQI_Handler,Default_Handler

  .weak   TRNG_Handler
  .thumb_set TRNG_Handler,Default_Handler

  .weak   SDMMC0_Handler
  .thumb_set SDMMC0_Handler,Default_Handler

  .weak   SDMMC1_Handler
  .thumb_set SDMMC1_Handler,Default_Handler

  .weak   USB_OTHER_Handler
  .thumb_set USB_OTHER_Handler,Default_Handler

  .weak   USB_SOF_Handler
  .thumb_set USB_SOF_Handler,Default_Handler

  .weak   USB_TRCPT0_Handler
  .thumb_set USB_TRCPT0_Handler,Default_Handler

  .weak   USB_TRCPT1_Handler
  .thumb_set USB_TRCPT1_Handler,Default_Handler

  .weak   HSM_ERROR_Handler
  .thumb_set HSM_ERROR_Handler,Default_Handler

  .weak   HSM_TXINT_Handler
  .thumb_set HSM_TXINT_Handler,Default_Handler

  .weak   HSM_RXINT_Handler
  .thumb_set HSM_RXINT_Handler,Default_Handler
