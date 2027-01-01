const std = @import("std");
const rcc = @import("rcc");
const gpio = @import("gpio");
const afio = @import("afio");
const cpu = @import("cpu");
const system_timer = @import("system_timer");
const pfic = @import("pfic");
const interrupts = @import("interrupts");
const timer = @import("timer");
const shell = @import("shell");
const iwdg = @import("iwdg");
const flash = @import("flash");
const board = @import("board");
const adc = @import("adc");
const dac = @import("dac");
const opa = @import("opa");
const spi = @import("spi");
const ws2812 = @import("ws2812");
const dma = @import("dma");

const FLASH_PAGE_ADDRESS = flash.START_ADDRESS + 128 * 1024 - flash.PAGE_SIZE;

pub const VMAX = 5000; // in mV
pub const IMAX = 3300; // scale is 0.1 mA

pub const AdcError = error{
    InvalidAdcNumber,
    InvalidAdcChannel
};

pub const Settings = extern struct {
    vset: usize,
    iset: usize,
    vdiv_multipler: usize,
    vdiv_divider: usize
};

pub const KeyboardStatus = enum(usize) {
    none,
    k1,
    k2,
    k3,
    k4
};

const PERIODIC_TIMER_INSTANCE = timer.gptm4;

const SPI_INSTANCE = spi.spi2;
const SPI_PORT = gpio.gpiob;
//-----------------------------------------------
const SPI_TX_PIN = 15;
const SPI_TX_PIN_MASK: u16 = 1 << SPI_TX_PIN;
//-----------------------------------------------
const SPI_CLK_PIN = 13;
const SPI_CLK_PIN_MASK: u16 = 1 << SPI_CLK_PIN;
//-----------------------------------------------
const LCD_RESET_PIN = 8;
const LCD_RESET_PIN_MASK: u16 = 1 << LCD_RESET_PIN;
const LCD_RESET_PORT = gpio.gpioa;
//-----------------------------------------------
const LCD_DC_PIN = 9;
const LCD_DC_PIN_MASK: u16 = 1 << LCD_DC_PIN;
const LCD_DC_PORT = gpio.gpioa;
//-----------------------------------------------
const LCD_CS_PIN = 10;
const LCD_CS_PIN_MASK: u16 = 1 << LCD_CS_PIN;
const LCD_CS_PORT = gpio.gpioa;

const ENABLE_PIN = 10;
const ENABLE_PIN_MASK = 1 << ENABLE_PIN;
const ENABLE_PORT = gpio.gpiob;
//-----------------------------------------------
const KEY1_PIN = 5;
const KEY1_PIN_MASK = 1 << KEY1_PIN;
const KEY2_PIN = 6;
const KEY2_PIN_MASK = 1 << KEY2_PIN;
const KEY3_PIN = 7;
const KEY3_PIN_MASK = 1 << KEY3_PIN;
const KEY4_PIN = 8;
const KEY4_PIN_MASK = 1 << KEY4_PIN;
const KEY_PORT = gpio.gpiob;
//-----------------------------------------------
// current op amp
//also ADC_IN8
const OPA1_CH1P_PIN = 0;
const OPA1_CH1P_PIN_MASK = 1 << OPA1_CH1P_PIN;
const OPA1_CH1P_PORT = gpio.gpiob;
//-----------------------------------------------
//also ADC_IN6
const OPA1_CH1N_PIN = 6;
const OPA1_CH1N_PIN_MASK = 1 << OPA1_CH1N_PIN;
const OPA1_CH1N_PORT = gpio.gpioa;
//-----------------------------------------------
//also ADC_IN3
const OPA1_OUT_PIN = 3;
const OPA1_OUT_PIN_MASK = 1 << OPA1_OUT_PIN;
const OPA1_OUT_PORT = gpio.gpioa;
//-----------------------------------------------
//voltage op amp
//also ADC_IN7
const OPA2_CH1P_PIN = 7;
const OPA2_CH1P_PIN_MASK = 1 << OPA2_CH1P_PIN;
const OPA2_CH1P_PORT = gpio.gpioa;
//-----------------------------------------------
//also DAC2_OUT, ADC_IN5
const OPA2_CH1N_PIN = 5;
const OPA2_CH1N_PIN_MASK = 1 << OPA2_CH1N_PIN;
const OPA2_CH1N_PORT = gpio.gpioa;
//-----------------------------------------------
//also ADC_IN2
const OPA2_OUT_PIN = 2;
const OPA2_OUT_PIN_MASK = 1 << OPA2_OUT_PIN;
const OPA2_OUT_PORT = gpio.gpioa;
//-----------------------------------------------
//also ADC_IN4
const DAC1_OUT_PIN = 4;
const DAC1_OUT_PIN_MASK = 1 << DAC1_OUT_PIN;
const DAC1_OUT_PORT = gpio.gpioa;
//-----------------------------------------------
const VDIV_CHANNEL = 7;
const I_CHANNEL = 8;

//-----------------------------------------------
const RGB_LED_PIN = 9;
const RGB_LED_PIN_MASK = 1 << RGB_LED_PIN;
const RGB_LED_PORT = gpio.gpiob;
//-----------------------------------------------
const RGB_LED_DMA_CHANNEL = 3 - 1;
const RGB_LED_DMA_INSTANCE = dma.dma1;
//-----------------------------------------------
const RGB_LED_TIMER_INSTANCE = timer.gptm3;
//-----------------------------------------------
const RGB_LED_MAX_BRIGHTNESS = 10;
const RGB_GREEN_COLOR: [1]ws2812.Ws2812Rgb = .{
    .{ .r = 0, .g = RGB_LED_MAX_BRIGHTNESS, .b = 0 }
};
const RGB_YELLOW_COLOR: [1]ws2812.Ws2812Rgb = .{
    .{ .r = RGB_LED_MAX_BRIGHTNESS, .g = RGB_LED_MAX_BRIGHTNESS, .b = 0 }
};
const RGB_OFF: [1]ws2812.Ws2812Rgb = .{
    .{ .r = 0, .g = 0, .b = 0 }
};

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;
var led_status: bool = undefined;
pub var ws2812_instance = ws2812.Ws2812GpioDma{
    .dma_start = ws2812DmaStart,
    .dma_busy = ws2812DmaBusy,
    .delayms = system_timer.delayms,
    .led_count = 1,
    .dout_bit = RGB_LED_PIN
};
pub var settings = Settings{ .vset = 3300, .iset = 500, .vdiv_multipler = 51, .vdiv_divider = 33 };

fn TIM4IRQHandler() callconv(.c) void {
    if (PERIODIC_TIMER_INSTANCE.intfr.uif) {
        timer_interrupt = true;
        // clear interrupt flag
        PERIODIC_TIMER_INSTANCE.intfr = timer.TimerIntfr{};
    }
}

export fn TIM4_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&TIM4IRQHandler)
    );
}

fn DMA1_Channel3IRQHandler() callconv(.c) void {
    setRGBLedDoutLow();
    stopRGBLedTimer();
    RGB_LED_DMA_INSTANCE.clearInterruptFlags3();
    RGB_LED_DMA_INSTANCE.channels[RGB_LED_DMA_CHANNEL].cfgr.en = false;
}

export fn DMA1_Channel3_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&DMA1_Channel3IRQHandler)
    );
}

fn initPeriodicTimer() void {
    PERIODIC_TIMER_INSTANCE.psc = @truncate(cpu.cpu.current_frequency / 10000 - 1);
    PERIODIC_TIMER_INSTANCE.atrlr.value16 = 1000 - 1; //0.1 second interval
    PERIODIC_TIMER_INSTANCE.dmaintenr = timer.TimerDmaIntEnr{.uie = true};
    pfic.interruptEnable(interrupts.Interrupt.TIM4.toU8());
    timer_interrupt = false;
}

fn initClock() void {
    rcc.setSystemClockTo48MHz();
    rcc.enableLsi();
    rcc.rcc.apb2pcenr.adc1en = true;
    rcc.rcc.apb1pcenr = rcc.RccCfgrApb1pcEnr{.tim3en = true, .tim4en = true, .dacen = true, .spi2en = true};
}

inline fn initSpi() void {
    SPI_PORT.init(SPI_TX_PIN_MASK|SPI_CLK_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternatePushPull);
    SPI_INSTANCE.ctlr1 = spi.SpiCtlr1{.mstr = true, .spe = true, .br = .div8, .ssi = true, .ssm = true};
}

fn initGpio() void {
    //keys
    KEY_PORT.set(KEY1_PIN_MASK|KEY2_PIN_MASK|KEY3_PIN_MASK|KEY4_PIN_MASK); // pullups
    KEY_PORT.init(KEY1_PIN_MASK|KEY2_PIN_MASK|KEY3_PIN_MASK|KEY4_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputPullupPulldown);
    //output pins
    disableOutput();
    ENABLE_PORT.init(ENABLE_PIN_MASK, gpio.GpioModeOutputSlowSpeed | gpio.GpioCnfOutputOpenDrain);
    RGB_LED_PORT.init(RGB_LED_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfOutputPushPull);
    //lcd
    LCD_CS_PORT.set(LCD_CS_PIN_MASK);
    LCD_CS_PORT.init(LCD_CS_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfOutputPushPull);
    LCD_RESET_PORT.set(LCD_RESET_PIN_MASK);
    LCD_RESET_PORT.init(LCD_RESET_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfOutputPushPull);
    LCD_DC_PORT.init(LCD_DC_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfOutputPushPull);
    // analog pins
    DAC1_OUT_PORT.init(DAC1_OUT_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputAnalog);
    OPA1_CH1P_PORT.init(OPA1_CH1P_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputAnalog);
    OPA1_CH1N_PORT.init(OPA1_CH1N_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputAnalog);
    OPA1_OUT_PORT.init(OPA1_OUT_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputFloating);
    OPA2_CH1P_PORT.init(OPA2_CH1P_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputAnalog);
    OPA2_CH1N_PORT.init(OPA2_CH1N_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputAnalog);
    OPA2_OUT_PORT.init(OPA2_OUT_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputFloating);
}

fn initAdc() void {
    rcc.rcc.cfgr0.adcpre = .div8; // 6 MHz ADC clock
    adc.adc1.enable();
}

inline fn initOpa() void {
    opa.opa.cr = opa.OpaCr{
        .ch1 = opa.OpaChannel{.en = true, .psel = true, .nsel = true},
        .ch2 = opa.OpaChannel{.en = true, .psel = true, .nsel = true}
    };
}

inline fn initDac() void {
    dac.enable(true, true);
}

pub fn initDma() void {
    rcc.rcc.ahbpcenr.dma1en = true;
    RGB_LED_DMA_INSTANCE.clearInterruptFlags3();
    RGB_LED_DMA_INSTANCE.channels[RGB_LED_DMA_CHANNEL].initMemoryToPeripheral32(@intFromPtr(&RGB_LED_PORT.bshr));
    pfic.interruptEnable(interrupts.Interrupt.DMA1_Channel3.toU8());
}

fn initDmaTimer() void {
    RGB_LED_TIMER_INSTANCE.psc = 0;
    RGB_LED_TIMER_INSTANCE.atrlr.value16 = @truncate(cpu.cpu.current_frequency / 2500000 - 1);
    RGB_LED_TIMER_INSTANCE.dmaintenr = timer.TimerDmaIntEnr{.ude = true};
}

export fn SystemInit() callconv(.c) void {
    led_status = false;
    board.init();
    initClock();
    system_timer.delayInit();
    initGpio();
    initPeriodicTimer();
    initSpi();
    initAdc();
    initOpa();
    initDac();
    initDma();
    initDmaTimer();
    readSettings();
    if (!iwdg.init(10000)) {
        while (true) {}
    }
}

pub inline fn startTimer() void {
    PERIODIC_TIMER_INSTANCE.ctlr1 = timer.TimerCtlr1{.cen = true, .apre = true};
}

pub inline fn startRGBLedTimer() void {
    RGB_LED_TIMER_INSTANCE.ctlr1 = timer.TimerCtlr1{.cen = true, .apre = true};
}

pub inline fn stopRGBLedTimer() void {
    RGB_LED_TIMER_INSTANCE.ctlr1 = timer.TimerCtlr1{.apre = true};
}

pub fn getIOpaOutValue() bool {
    return OPA1_OUT_PORT.in() & OPA1_OUT_PIN_MASK != 0;
}

pub fn getVOpaOutValue() bool {
    return OPA2_OUT_PORT.in() & OPA2_OUT_PIN_MASK != 0;
}

pub fn ledToggle() void {
    led_status = !led_status;
    if (led_status) {
        board.ledOn();
    } else {
        board.ledOff();
    }
}

pub fn flashWrite(address: usize, data: []const u8) flash.FlashError!void {
    flash.flashUnlock();
    defer flash.flashLock();
    try flash.write(address, data);
}

pub fn flashSectorErase(address: usize) flash.FlashError!void {
    flash.flashUnlock();
    defer flash.flashLock();
    try flash.pageErase(address);
}

pub inline fn reboot() void {
    pfic.systemReset();
}

pub inline fn wdtReset() void {
    iwdg.reload();
}

pub inline fn disableOutput() void {
    ENABLE_PORT.set(ENABLE_PIN_MASK);
}

pub inline fn enableOutput() void {
    ENABLE_PORT.clear(ENABLE_PIN_MASK);
}

pub fn ws2812Set(channel: usize, colors: []ws2812.Ws2812Rgb) bool {
    _ = channel;
    return ws2812_instance.send(colors);
}

pub fn rgbLedOff() void {
    _ = ws2812_instance.send(&RGB_OFF);
}

pub fn rgbLedSetGreen() void {
    _ = ws2812_instance.send(&RGB_GREEN_COLOR);
}

pub fn rgbLedSetYellow() void {
    _ = ws2812_instance.send(&RGB_YELLOW_COLOR);
}

pub fn getV() usize {
    return adc.adc1.getValueMv(VDIV_CHANNEL, .x1) * settings.vdiv_multipler / settings.vdiv_divider;
}

pub fn getI() usize {
    return adc.adc1.getValueMv(I_CHANNEL, .x1);
}

pub fn setIV() void {
    dac.dac.ch2.setValueMv(@truncate(settings.vset * settings.vdiv_divider / settings.vdiv_multipler));
    dac.dac.ch1.setValueMv(@truncate(settings.iset));
}

pub fn saveSettings() void {
    flashSectorErase(FLASH_PAGE_ADDRESS) catch {return;};
    const data = std.mem.asBytes(&settings);
    flashWrite(FLASH_PAGE_ADDRESS, data) catch {};
}

fn readSettings() void {
    const dst = std.mem.asBytes(&settings);
    const ptr: [*]u8 = @ptrFromInt(FLASH_PAGE_ADDRESS);
    const src: []u8 = ptr[0..dst.len];
    @memcpy(dst, src);
    if (settings.vset > VMAX or settings.iset > IMAX or settings.vdiv_divider == 0 or
        settings.vdiv_multipler == settings.vdiv_divider or settings.vdiv_multipler / settings.vdiv_divider != 1) {
        settings = Settings{ .vset = 3300, .iset = 500, .vdiv_multipler = 51, .vdiv_divider = 33 };
    }
}


pub fn getAdcValueMv(adc_no: usize, channel: usize) AdcError!usize {
    if (adc_no != 1) return AdcError.InvalidAdcNumber;
    if (channel > adc.MAX_CHANNEL) return AdcError.InvalidAdcChannel;
    return adc.adc1.getValueMv(channel, .x1);
}

pub fn setDacValueMv(channel: usize, value: u16) bool {
    if (value > dac.VREF or channel > 1) {
        return false;
    }
    if (channel == 0) {
        dac.dac.ch1.setValueMv(value);
    } else {
        dac.dac.ch2.setValueMv(value);
    }
    return true;
}

pub fn getKeyboardStatus() KeyboardStatus {
    const status = KEY_PORT.in();
    if ((status & KEY1_PIN_MASK) == 0) return .k1;
    if ((status & KEY2_PIN_MASK) == 0) return .k2;
    if ((status & KEY3_PIN_MASK) == 0) return .k3;
    if ((status & KEY4_PIN_MASK) == 0) return .k4;
    return .none;
}

pub fn lcdWriter(data: []const u8) void {
    SPI_INSTANCE.sendPoll8(data);
    SPI_INSTANCE.waitForTransferComplete();
}

pub fn lcdResetSet(state: bool) void {
    if (state) {
        LCD_RESET_PORT.set(LCD_RESET_PIN_MASK);
    } else {
        LCD_RESET_PORT.clear(LCD_RESET_PIN_MASK);
    }
}

pub fn lcdDcSet(state: bool) void {
    if (state) {
        LCD_DC_PORT.set(LCD_DC_PIN_MASK);
    } else {
        LCD_DC_PORT.clear(LCD_DC_PIN_MASK);
    }
}

pub fn lcdCsSet(state: bool) void {
    if (state) {
        LCD_CS_PORT.set(LCD_CS_PIN_MASK);
    } else {
        LCD_CS_PORT.clear(LCD_CS_PIN_MASK);
    }
}

pub fn spiSendReceive(channel: usize, wdata: []const u8, rdata: []u8) bool {
    _ = channel;
    lcdCsSet(false);
    SPI_INSTANCE.sendReceivePoll8(wdata, rdata);
    lcdCsSet(true);
    return true;
}

inline fn setRGBLedDoutLow() void {
    RGB_LED_PORT.clear(RGB_LED_PIN_MASK);
}

fn ws2812DmaStart(data: []const u32) void {
    RGB_LED_DMA_INSTANCE.channels[RGB_LED_DMA_CHANNEL].startTransferMemoryToPeripheral32(data);
    startRGBLedTimer();
}

fn ws2812DmaBusy() bool {
    return RGB_LED_DMA_INSTANCE.channels[RGB_LED_DMA_CHANNEL].isEnabled();
}
