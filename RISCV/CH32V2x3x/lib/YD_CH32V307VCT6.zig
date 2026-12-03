const std = @import("std");
const gpio = @import("gpio");
const usart = @import("usart");
const cpu = @import("cpu");
const pfic = @import("pfic");
const interrupts = @import("interrupts");
const usart_writer = @import("usart_writer");
const rcc = @import("rcc");
const afio = @import("afio");
const spi = @import("spi");
const i2c = @import("i2c");
const spi_memory = @import("spi_memory");
const i2c_memory = @import("i2c_memory");
const dma_sender = @import("dma_sender");
const dma = @import("dma");
const system_timer = @import("system_timer");

const LED_BLUE_PORT = gpio.gpiob;
const LED_BLUE_PIN = 4;
const LED_BLUE_PIN_MASK = 1 << LED_BLUE_PIN;
//----------------------------------
const LED_RED_PORT = gpio.gpioa;
const LED_RED_PIN = 15;
const LED_RED_PIN_MASK = 1 << LED_RED_PIN;

const USART_TX_PIN = 0;
const USART_TX_PIN_MASK = 1 << USART_TX_PIN;
const USART_TX_PORT = gpio.gpioe;
//----------------------------------
const USART_RX_PIN = 1;
const USART_RX_PIN_MASK = 1 << USART_RX_PIN;
const USART_RX_PORT = gpio.gpioe;
//----------------------------------
pub const USART_INSTANCE = usart.usart4;
const USART_DMA_CHANNEL = 5 - 1;
const USART_DMA_INSTANCE = dma.dma2;

const FLASH_SPI_PORT = gpio.gpioa;
const FLASH_SPI_RX_PIN = 6;
const FLASH_SPI_RX_PIN_MASK = 1 << FLASH_SPI_RX_PIN;
//----------------------------------
const FLASH_SPI_TX_PIN = 7;
const FLASH_SPI_TX_PIN_MASK = 1 << FLASH_SPI_TX_PIN;
//----------------------------------
const FLASH_SPI_CLK_PIN = 5;
const FLASH_SPI_CLK_PIN_MASK = 1 << FLASH_SPI_CLK_PIN;
//----------------------------------
const FLASH_SPI_CS_PIN = 2;
const FLASH_SPI_CS_PIN_MASK = 1 << FLASH_SPI_CS_PIN;
//----------------------------------
pub const FLASH_SPI_INSTANCE = spi.spi1;

pub const EEPROM_I2C_INSTANCE = i2c.i2c2;
const EEPROM_I2C_PORT = gpio.gpiob;
//--------------------------
const EEPROM_I2C_SCL_PIN = 10;
const EEPROM_I2C_SCL_PIN_MASK = 1 << EEPROM_I2C_SCL_PIN;
//--------------------------
const EEPROM_I2C_SDA_PIN = 11;
const EEPROM_I2C_SDA_PIN_MASK = 1 << EEPROM_I2C_SDA_PIN;
//--------------------------
pub const I2C_EEPROM_ADDRESS = 0x50;
pub const I2C_TIMEOUT = 10000;

pub const spi_chip_init: spi_memory.SpiMemoryInit = .{.memory_type = .flash, .address_size = ._3bytes, .spi_transfer = spiFlashTransfer};
pub const i2c_chip_init: i2c_memory.I2cMemoryInit = .{.address_size = ._2bytes, .write = i2cMemoryWrite, .read = i2cMemoryRead};

var usart_callback: *const fn(u8) void = undefined;
var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usartDmaStart,
    .delayms = system_timer.delayms,
};

fn UART4IRQHandler() callconv(.c) void {
    @setRuntimeSafety(false);
    if (USART_INSTANCE.statr.rxne) {
        usart_callback(USART_INSTANCE.datar);
    }
}

export fn UART4_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&UART4IRQHandler)
    );
}

fn DMA2_Channel5IRQHandler() callconv(.c) void {
    USART_DMA_INSTANCE.clearInterruptFlags5();
    USART_DMA_INSTANCE.channels[USART_DMA_CHANNEL].cfgr.en = false;
    dma_sender_instance.dmaDone();
}

export fn DMA2_Channel5_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&DMA2_Channel5IRQHandler)
    );
}

pub fn usartDmaInit(buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    try dma_sender_instance.init(buffer_size, allocator);
    rcc.rcc.ahbpcenr.dma2en = true;
    USART_DMA_INSTANCE.clearInterruptFlags5();
    USART_DMA_INSTANCE.channels[USART_DMA_CHANNEL].initMemoryToPeripheral8(@intFromPtr(&USART_INSTANCE.datar));
    pfic.interruptEnable(interrupts.Interrupt.DMA2_Channel5.toU8());
}

pub fn initUsart(baud: usize, callback: *const fn(u8) void, use_dma: bool) void {
    usart_callback = callback;
    rcc.rcc.apb1pcenr.usart4en = true;
    afio.afio.pcfr2.usart4_rm = 3; // remap to PE0:PE1
    USART_TX_PORT.init(USART_TX_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternatePushPull);
    USART_RX_PORT.bshr = USART_RX_PIN_MASK; // pullup
    USART_RX_PORT.init(USART_RX_PIN_MASK, gpio.GpioCnfInputPullupPulldown);
    USART_INSTANCE.init(baud, cpu.cpu.current_frequency, use_dma);
    pfic.interruptEnable(interrupts.Interrupt.UART4.toU8());
    if (use_dma) {
        usart_writer.usart_writer.writeCharFunc = usartWrite;
    } else {
        usart_writer.usart_writer.writeCharFunc = usartWriteDma;
        usart_writer.usart_writer.writeFlushFunc = usartFlushDma;
    }
}

inline fn initLeds() void {
    LED_BLUE_PORT.init(LED_BLUE_PIN_MASK, gpio.GpioModeOutputSlowSpeed | gpio.GpioCnfOutputPushPull);
    LED_RED_PORT.init(LED_RED_PIN_MASK, gpio.GpioModeOutputSlowSpeed | gpio.GpioCnfOutputPushPull);
}

pub fn initEepromI2c(speed: usize) void {
    rcc.rcc.apb1pcenr.i2c2en = true;
    EEPROM_I2C_PORT.init(EEPROM_I2C_SCL_PIN_MASK|EEPROM_I2C_SDA_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternateOpenDrain);
    EEPROM_I2C_INSTANCE.initMaster(speed);
}

pub fn initFlashSpi(br: spi.SpiBr) void {
    rcc.rcc.apb2pcenr.spi1en = true;
    FLASH_SPI_PORT.init(FLASH_SPI_TX_PIN_MASK|FLASH_SPI_CLK_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternatePushPull);
    FLASH_SPI_PORT.bshr = FLASH_SPI_RX_PIN_MASK; // pullup
    FLASH_SPI_PORT.init(FLASH_SPI_RX_PIN_MASK, gpio.GpioCnfInputPullupPulldown);
    FLASH_SPI_PORT.bshr = FLASH_SPI_CS_PIN_MASK;
    FLASH_SPI_PORT.init(FLASH_SPI_CS_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfOutputPushPull);
    const ctlr1 = spi.SpiCtlr1{.mstr = true, .spe = true, .br = br, .ssi = true, .ssm = true};
    FLASH_SPI_INSTANCE.ctlr1 = ctlr1;
}

pub fn init() void {
    rcc.rcc.apb2pcenr = rcc.RccCfgrApb2pcEnr{
        .iopaen = true, .iopben = true, .iopeen = true, .afioen = true
    };
    initLeds();
}

pub fn flashCsSet(state: bool) void {
    if (state) {
        FLASH_SPI_PORT.bshr = FLASH_SPI_CS_PIN_MASK;
    } else {
        FLASH_SPI_PORT.bcr = FLASH_SPI_CS_PIN_MASK;
    }
}

pub fn usartWrite(byte: u8) void {
    USART_INSTANCE.write(byte);
}

pub inline fn ledBlueOn() void {
    LED_BLUE_PORT.bshr = LED_BLUE_PIN_MASK;
}

pub inline fn ledBlueOff() void {
    LED_BLUE_PORT.bcr = LED_BLUE_PIN_MASK;
}

pub inline fn ledRedOn() void {
    LED_RED_PORT.bshr = LED_RED_PIN_MASK;
}

pub inline fn ledRedOff() void {
    LED_RED_PORT.bcr = LED_RED_PIN_MASK;
}

pub fn spiFlashTransfer(write_data: []const u8, read_data: ?[]u8, set_cs: bool) bool {
    flashCsSet(false);
    FLASH_SPI_INSTANCE.transferPoll8(write_data, read_data);
    if (set_cs) flashCsSet(true);
    return true;
}

pub fn i2cMemoryWrite(address: []const u8, write_data: []const u8) bool {
    EEPROM_I2C_INSTANCE.write(I2C_EEPROM_ADDRESS, address, I2C_TIMEOUT, false) catch {
        return false;
    };
    EEPROM_I2C_INSTANCE.sendData(write_data, I2C_TIMEOUT) catch {
        return false;
    };
    EEPROM_I2C_INSTANCE.stop();
    return true;
}

pub fn i2cMemoryRead(address: []const u8, read_data: []u8) bool {
    EEPROM_I2C_INSTANCE.transfer(I2C_EEPROM_ADDRESS, address, read_data, I2C_TIMEOUT) catch {
        return false;
    };
    return true;
}

pub fn shellWriteCharDma(byte: u8) void {
    usartWriteDma(byte);
    usartFlushDma();
}

pub fn usartWriteDma(byte: u8) void {
    dma_sender_instance.sendChar(byte);
}

pub fn usartFlushDma() void {
    dma_sender_instance.start();
}

fn usartDmaStart(data: []const u8) usize {
    USART_DMA_INSTANCE.channels[USART_DMA_CHANNEL].startTransferMemoryToPeripheral8(data);
    return data.len;
}
