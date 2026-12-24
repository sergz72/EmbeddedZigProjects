const cpu_timer = @import("cpu_timer");
const board = @import("board");
const timer = @import("timer");
const cpu = @import("cpu");
const eclic = @import("eclic");
const interrupts = @import("interrupts");
const rcu = @import("rcu");
const shell = @import("shell");
const fmc = @import("fmc");
const trng = @import("trng");
const rtc = @import("rtc");
const i2c = @import("i2c");
const spi = @import("spi");
const gpio = @import("gpio");
const fwdgt = @import("fwdgt");

const TIMER_INSTANCE = timer.bctm5;

const I2C_INSTANCE = i2c.i2c0;
//--------------------------
const I2C_PORT = gpio.gpioa;
const I2C_SCL_PIN = 2;
const I2C_SCL_PIN_MASK = 1 << I2C_SCL_PIN;
const I2C_SDA_PIN = 3;
const I2C_SDA_PIN_MASK = 1 << I2C_SDA_PIN;
const I2C_PINS_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .pud = .pullup,
    .output_speed = 3,
    .open_drain = true,
    .alternate = 4
};
//------------------------------
const I2C_SPEED = 100000;
const I2C_TIMEOUT = 100000;

const SPI_PORT = gpio.gpioa;
//--------------------------
const SPI_RX_PIN = 10;
const SPI_RX_PIN_MASK = 1 << SPI_RX_PIN;
const SPI_RX_PIN_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .pud = .pullup,
    .output_speed = 3,
    .alternate = 0
};
//--------------------------
const SPI_TX_PIN = 9;
const SPI_TX_PIN_MASK = 1 << SPI_TX_PIN;
const SPI_OUT_PINS_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .output_speed = 3,
    .alternate = 0
};
//--------------------------
const SPI_CLK_PIN = 11;
const SPI_CLK_PIN_MASK = 1 << SPI_CLK_PIN;
//--------------------------
const SPI_CS_PORT = gpio.gpioa;
const SPI_CS_PIN = 12;
const SPI_CS_PIN_MASK = 1 << SPI_CS_PIN;
const SPI_CS_PIN_INIT: gpio.GpioInit = .{
    .mode = .output,
    .output_speed = 3
};

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;

fn usart_callback(c: u8) void {
    sh.processChar(0, c);
}

inline fn initClock() void {
    rcu.enableIrc32k();
}

fn initTimer() void {
    rcu.rcu.apb1en.timer5en = true;
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.apb1_frequency / 10000 - 1);
    TIMER_INSTANCE.car = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dmainten = .{.upie = true};
    eclic.enableIrq(interrupts.Interrupt.TIMER5);
    timer_interrupt = false;
}

inline fn initI2C() void {
    rcu.rcu.apb1en.i2c0en = true;
    I2C_PORT.init(I2C_SCL_PIN_MASK|I2C_SDA_PIN_MASK, I2C_PINS_INIT);
    I2C_INSTANCE.initMaster(I2C_SPEED) catch @trap();
}

inline fn initSPI() void {
    rcu.rcu.apb2en.spien = true;
    SPI_PORT.init(SPI_TX_PIN_MASK|SPI_CLK_PIN_MASK, SPI_OUT_PINS_INIT);
    SPI_PORT.init(SPI_RX_PIN_MASK, SPI_RX_PIN_INIT);
    spi.initMasterSoftwareCs(1000000);
    SPI_CS_PORT.bop = SPI_CS_PIN_MASK; // cs is 1
    SPI_CS_PORT.init(SPI_CS_PIN_MASK, SPI_CS_PIN_INIT);
}

export fn SystemInit() callconv(.c) void {
    board.init();
    rcu.enableHxtal();
    if (!rcu.pllInit(true, 40000000, 80000000)) {
        @trap();
    }
    cpu_timer.delayInit();
    board.initUsart(115200, &usart_callback, true);
    initTimer();
    trng.init();
    initI2C();
    initSPI();
    rcu.rcu.ahb1en.crcen = true;
    rcu.rcu.ahb2en.cauen = true;
    rtc.init(3);
    if (!fwdgt.init(10000)) {
        while (true) {}
    }
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.ctl0 = .{.cen = true, .arse = true};
}

pub fn flashWrite(address: usize, data: []const u8) fmc.FmcError!void {
    fmc.flashUnlock();
    defer fmc.flashLock();
    try fmc.write(address, data);
}

pub fn flashSectorErase(address: usize) fmc.FmcError!void {
    fmc.flashUnlock();
    defer fmc.flashLock();
    try fmc.pageErase(address);
}

pub fn reboot() void {
    cpu_timer.softwareReset();
}

pub fn wdtReset() void {
    fwdgt.reload();
}

pub fn getResetCause() []const u8 {
    return rcu.getResetCause();
}

pub fn i2cScan(channel: usize, address: u10) [2]u8 {
    if (channel != 0)
        return [2]u8{'e', 'c'};
    I2C_INSTANCE.scan(address, I2C_TIMEOUT) catch |err| {
        const e: []const u8 = @errorName(err);
        return [2]u8{e[0], e[1]};
    };
    return [2]u8{0,0};
} 

inline fn spiCsSet() void {
    SPI_CS_PORT.set(SPI_CS_PIN_MASK);
}

inline fn spiCsClear() void {
    SPI_CS_PORT.clear(SPI_CS_PIN_MASK);
}

pub fn spiSendReceive(channel: usize, wdata: []const u8, rdata: []u8) bool {
    _ = channel;
    spiCsClear();
    spi.sendReceivePoll8(wdata, rdata);
    spiCsSet();
    return true;
}

export fn TIMER5_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.intf.upif) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.intf = timer.TimerIntf{};
    }
}
