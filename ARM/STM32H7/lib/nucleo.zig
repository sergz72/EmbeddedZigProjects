const std = @import("std");
const gpio = @import("gpio");
const rcc = @import("rcc");
const usart = @import("usart");
const i2c = @import("i2c");
const spi = @import("spi");
const dma_sender = @import("dma_sender");
const system_timer = @import("system_timer");
const dma = @import("dma");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const cpu = @import("cpu");
const usart_writer = @import("usart_writer");
const dmamux = @import("dmamux");

const LED_GREEN_PB0_PIN = 0;
const LED_GREEN_PB0_PIN_MASK = 1 << LED_GREEN_PB0_PIN;
const LED_GREEN_PB0_PIN_CLR_MASK = 0x10000 << LED_GREEN_PB0_PIN;
const LED_GREEN_PB0_PORT = gpio.gpiob;

const LED_GREEN_PA5_PIN = 5;
const LED_GREEN_PA5_PIN_MASK = 1 << LED_GREEN_PA5_PIN;
const LED_GREEN_PA5_PIN_CLR_MASK = 0x10000 << LED_GREEN_PA5_PIN;
const LED_GREEN_PA5_PORT = gpio.gpioa;

const LED_YELLOW_PIN = 1;
const LED_YELLOW_PIN_MASK = 1 << LED_YELLOW_PIN;
const LED_YELLOW_PIN_CLR_MASK = 0x10000 << LED_YELLOW_PIN;
const LED_YELLOW_PORT = gpio.gpioe;

const LED_RED_PIN = 14;
const LED_RED_PIN_MASK = 1 << LED_RED_PIN;
const LED_RED_PIN_CLR_MASK = 0x10000 << LED_RED_PIN;
const LED_RED_PORT = gpio.gpiob;

const LED_GPIO_INIT: gpio.GpioInit = .{
    .mode = .output,
    .speed = .low
};

const BUTTON_PIN = 13;
const BUTTON_PIN_MASK = 1 << BUTTON_PIN;
const BUTTON_PORT = gpio.gpioc;

const BUTTON_GPIO_INIT: gpio.GpioInit = .{
    .mode = .input
};

const USART_PORT = gpio.gpiod;
pub const USART_INSTANCE = usart.usart3;
//--------------------------------
const USART_TX_PIN = 8;
const USART_TX_PIN_MASK = 1 << USART_TX_PIN;
//--------------------------------
const USART_RX_PIN = 9;
const USART_RX_PIN_MASK = 1 << USART_RX_PIN;

pub const I2C_INSTANCE = i2c.i2c1;
//--------------------------
const I2C_PORT = gpio.gpiob;
const I2C_SCL_PIN = 8;
const I2C_SCL_PIN_MASK = (1 << I2C_SCL_PIN);
const I2C_SDA_PIN = 9;
const I2C_SDA_PIN_MASK = (1 << I2C_SDA_PIN);
const I2C_PINS_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .pull = .pullup,
    .open_drain = true,
    .speed = .low,
    .alternate = 4
};
//------------------------------
pub const I2C_TIMEOUT = 10000;
const I2C_SPEED = 100000;

pub const SPI_INSTANCE = spi.spi1;
//--------------------------
const SPI_RX_PORT = gpio.gpiog;
const SPI_RX_PIN = 9;
const SPI_RX_PIN_MASK = 1 << SPI_RX_PIN;
const SPI_RX_PIN_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .pull = .pullup,
    .speed = .very_high,
    .alternate = 5
};
//--------------------------
const SPI_TX_PORT = gpio.gpiob;
const SPI_TX_PIN = 5;
const SPI_TX_PIN_MASK = 1 << SPI_TX_PIN;
const SPI_OUT_PINS_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .speed = .very_high,
    .alternate = 5
};
//--------------------------
const SPI_CLK_PORT = gpio.gpioa;
const SPI_CLK_PIN = 5;
const SPI_CLK_PIN_MASK = 1 << SPI_CLK_PIN;
//--------------------------
const SPI_CS_PORT = gpio.gpiod;
const SPI_CS_PIN = 14;
const SPI_CS_PIN_MASK = 1 << SPI_CS_PIN;
const SPI_CS_PIN_INIT: gpio.GpioInit = .{
    .mode = .output,
    .speed = .very_high
};

pub const HSE_FREQUENCY = 8000000; // 8 MHz external crystal frequency

var led_green_alternate: bool = undefined;
var rcc_init = rcc.RccInit{};
var usart_callback: *const fn(u8) void = undefined;
var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usartDmaStart,
    .delayms = system_timer.delayms,
    .get_transfer_length = &dma_sender.getTransferLength,
};

pub inline fn ledGreenOn() void {
    if (led_green_alternate) {
        LED_GREEN_PA5_PORT.bsrr = @as(u32, LED_GREEN_PA5_PIN_MASK);
    } else {
        LED_GREEN_PB0_PORT.bsrr = @as(u32, LED_GREEN_PB0_PIN_MASK);
    }
}

pub inline fn ledGreenOff() void {
    if (led_green_alternate) {
        LED_GREEN_PA5_PORT.bsrr = LED_GREEN_PA5_PIN_CLR_MASK;
    } else {
        LED_GREEN_PB0_PORT.bsrr = LED_GREEN_PB0_PIN_CLR_MASK;
    }
}

pub inline fn ledYellowOn() void {
    LED_YELLOW_PORT.bsrr = @as(u32, LED_YELLOW_PIN_MASK);
}

pub inline fn ledYellowOff() void {
    LED_YELLOW_PORT.bsrr = LED_YELLOW_PIN_CLR_MASK;
}

pub inline fn ledRedOn() void {
    LED_RED_PORT.bsrr = @as(u32, LED_RED_PIN_MASK);
}

pub inline fn ledRedOff() void {
    LED_RED_PORT.bsrr = LED_RED_PIN_CLR_MASK;
}

pub fn initLeds(led_green_pa5: bool) void {
    if (led_green_pa5)
        rcc.rcc.enr[0].hp.ahb4.gpioa = true;
    rcc.rcc.enr[0].hp.ahb4.gpiob = true;
    rcc.rcc.enr[0].hp.ahb4.gpioe = true;
    led_green_alternate = led_green_pa5;
    if (led_green_pa5)
        LED_GREEN_PA5_PORT.init(LED_GREEN_PA5_PIN_MASK, &LED_GPIO_INIT)
    else
        LED_GREEN_PB0_PORT.init(LED_GREEN_PB0_PIN_MASK, &LED_GPIO_INIT);
    LED_YELLOW_PORT.init(LED_YELLOW_PIN_MASK, &LED_GPIO_INIT);
    LED_RED_PORT.init(LED_RED_PIN_MASK, &LED_GPIO_INIT);
}

pub fn initButton() void {
    rcc.rcc.enr[0].hp.ahb2.gpiocen = true;
    BUTTON_PORT.init(BUTTON_PIN_MASK, &BUTTON_GPIO_INIT);
}

pub fn usartDmaInit(buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    try dma_sender_instance.init(buffer_size, allocator);
    rcc.rcc.enr[0].hp.ahb1.dma1 = true;
    dma.dma1.initMemoryToPeripheral8(0, @intFromPtr(&USART_INSTANCE.tdr));
    dmamux.initDmamux1(0, .usart3_tx_dma);
    nvic.enableInterrupt(interrupts.Interrupt.DMA1_Stream0.toU8());
}

pub fn initUsart(baud: u32, callback: *const fn(u8) void, use_dma: bool) void {
    usart_callback = callback;
    rcc.rcc.enr[0].hp.ahb4.gpiod = true;
    rcc.rcc.enr[0].hp.apb1l.usart3 = true;
    var init_data: gpio.GpioInit = .{
        .mode = .alternate,
        .speed = .very_high,
        .alternate = 7
    };
    USART_PORT.init(USART_TX_PIN_MASK, &init_data); // TX
    init_data.pull = .pullup;
    USART_PORT.init(USART_RX_PIN_MASK, &init_data); // RX
    if (use_dma) {
        USART_INSTANCE.initDma(baud, cpu.cpu.apb1_frequency);
        usart_writer.usart_writer.writeCharFunc = usartWriteDma;
        usart_writer.usart_writer.writeFlushFunc = usartFlushDma;
    } else {
        USART_INSTANCE.init(baud, cpu.cpu.apb1_frequency);
        usart_writer.usart_writer.writeCharFunc = usartWrite;
    }
    nvic.enableInterrupt(interrupts.Interrupt.USART3.toU8());
}

pub fn initArduinoI2c() void {
    rcc.rcc.enr[0].hp.ahb2.gpioben = true;
    rcc.rcc.enr[0].hp.apb1l.i2c1en = true;
    I2C_PORT.init(I2C_SCL_PIN_MASK | I2C_SDA_PIN_MASK, I2C_PINS_INIT);
    I2C_INSTANCE.initMaster(I2C_SPEED, cpu.cpu.apb1_frequency) catch {
        while (true) {}
    };
}

pub fn initArduinoSPI(spi_baud: usize, comm: spi.Comm) void {
    rcc.rcc.enr[0].hp.ahb2.gpioaen = true;
    rcc.rcc.enr[0].hp.ahb2.gpioben = true;
    rcc.rcc.enr[0].hp.ahb2.gpioden = true;
    rcc.rcc.enr[0].hp.ahb2.gpiogen = true;
    rcc.rcc.enr[0].hp.apb2.spi1en = true;
    SPI_TX_PORT.init(SPI_TX_PIN_MASK, SPI_OUT_PINS_INIT);
    SPI_CLK_PORT.init(SPI_CLK_PIN_MASK, SPI_OUT_PINS_INIT);
    SPI_RX_PORT.init(SPI_RX_PIN_MASK, SPI_RX_PIN_INIT);
    SPI_INSTANCE.initMasterSoftwareCs(spi_baud, cpu.cpu.apb2_frequency, comm);
    SPI_CS_PORT.setPins(SPI_CS_PIN_MASK); // cs is 1
    SPI_CS_PORT.init(SPI_CS_PIN_MASK, SPI_CS_PIN_INIT);
}

pub fn arduinoSpiCsSet(state: bool) void {
    if (state) {
        SPI_CS_PORT.setPins(SPI_CS_PIN_MASK);
    } else {
        SPI_CS_PORT.clearPins(SPI_CS_PIN_MASK);
    }
}

pub fn initClock(cpu_frequency: usize, pll_characteristics: rcc.PllCharacteristics) void {
    rcc_init.pll1_init.pllp_frequency = cpu_frequency;
    rcc_init.pll1_init.pll_characteristics = pll_characteristics;
    rcc.init(&rcc_init) catch {
        while (true) {}
    };
    cpu.setAll(cpu_frequency);
} 

pub fn init(led_green_pa5: bool, cpu_frequency: usize, pll_characteristics: rcc.PllCharacteristics) void {
    initClock(cpu_frequency, pll_characteristics);
    system_timer.delayInit(system_timer.init_div8);
    initLeds(led_green_pa5);
    initButton();
}

pub fn usartWrite(byte: u8) void {
    USART_INSTANCE.write(byte);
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

fn usartDmaStart(data: []const u8) void {
    dma.dma1.startTransferMemoryToPeripheral8(0, data);
}

export fn USART3_IRQHandler() callconv(.c) void {
    if (USART_INSTANCE.isr.ore) {
        _ = USART_INSTANCE.rdr;
        return;
    }
    while (USART_INSTANCE.isr.rxne) {
        usart_callback(@truncate(USART_INSTANCE.rdr));
    }
}

export fn DMA1_Stream0_IRQHandler() callconv(.c) void {
    dma.dma1.clearInterruptFlags(0);
    dma_sender_instance.dmaDone();
}
