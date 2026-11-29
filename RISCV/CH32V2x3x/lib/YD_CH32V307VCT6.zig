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

var usart_callback: *const fn(u8) void = undefined;

fn UART4IRQHandler() callconv(.c) void {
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

pub fn initUsart(baud: usize, callback: *const fn(u8) void) void {
    usart_callback = callback;
    rcc.rcc.apb1pcenr.usart4en = true;
    afio.afio.pcfr2.usart4_rm = 3; // remap to PE0:PE1
    USART_TX_PORT.init(USART_TX_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternatePushPull);
    USART_RX_PORT.bshr = USART_RX_PIN_MASK; // pullup
    USART_RX_PORT.init(USART_RX_PIN_MASK, gpio.GpioCnfInputPullupPulldown);
    USART_INSTANCE.init(baud, cpu.cpu.current_frequency);
    pfic.interruptEnable(interrupts.Interrupt.UART4.toU8());
    usart_writer.usart_writer.writeCharFunc = usartWrite;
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
