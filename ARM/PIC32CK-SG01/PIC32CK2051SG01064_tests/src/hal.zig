const std = @import("std");
const board = @import("board");
const tcc = @import("tcc");
const cpu = @import("cpu");
const gclk = @import("gclk");
const mclk = @import("mclk");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const sercom = @import("sercom");
const scd4x = @import("scd4x");
const veml = @import("veml7700");
const shell = @import("shell");
const scb = @import("scb");
const wdt = @import("wdt");
const fcw = @import("fcw");
const trng = @import("trng");
const rstc = @import("rstc");
const rtc = @import("rtc");
const i2c = @import("i2c");
const port = @import("port");
const pac = @import("pac");
const cmcc = @import("cmcc");
const dma = @import("dma");

const TIMER_INSTANCE = tcc.tcc7;

const I2C_INSTANCE = sercom.sercom4;
const I2C_PORT = 1;
const I2C_PMUX = 2;
//--------------------------
//PAD1
const I2C_SCL_PIN = 5;
const I2C_SCL_PIN_MASK = 1 << I2C_SCL_PIN;
//PAD0
const I2C_SDA_PIN = 4;
const I2C_SDA_PIN_MASK = 1 << I2C_SDA_PIN;
//------------------------------
const I2C_SCLSM = false;
const I2C_SPEED = 100000;

const SPI_INSTANCE = sercom.sercom3;
const SPI_PORT = 2;
//--------------------------
//PAD3
const SPI_RX_PIN = 5;
const SPI_RX_PIN_MASK = 1 << SPI_RX_PIN;
const SPI_DIPO = 3;
const SPI_RX_PMUX = 2;
//--------------------------
//PAD0
const SPI_TX_PIN = 7;
const SPI_TX_PIN_MASK = 1 << SPI_TX_PIN;
const SPI_DOPO = 0;
const SPI_TX_PMUX = 3;
//--------------------------
//PAD1
const SPI_CLK_PIN = 6;
const SPI_CLK_PIN_MASK = 1 << SPI_CLK_PIN;
const SPI_CLK_PMUX = 3;
//--------------------------
//PD00
const SPI_CS_PORT = 3;
const SPI_CS_PIN = 0;
const SPI_CS_PIN_MASK = 1 << SPI_CS_PIN;

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;
pub var scd_device: scd4x.SCD4x = .{.i2c_read = scdRead, .i2c_write = scdWrite};
pub var veml_device: veml.VEML7700 = .{.i2c_read = vemlRead, .i2c_write = vemlWrite};
var i2c_instance: i2c.I2cMaster = .{.instance = I2C_INSTANCE, .sclsm = I2C_SCLSM};

export fn TCC7_OTHER_Handler() callconv(.c) void {
    TIMER_INSTANCE.intflag = .{ .ovf = true };
    timer_interrupt = true;
}

export fn SERCOM4_0_Handler() callconv(.c) void {
    i2c_instance.mbHandler();
}

export fn SERCOM4_1_Handler() callconv(.c) void {
    i2c_instance.sbHandler();
}

export fn SERCOM4_56_Handler() callconv(.c) void {
    i2c_instance.errorHandler();
}

inline fn clocksInit() void {
    //SPI
    mclk.mclk.clkmsk_apb2.sercom3 = true;
    gclk.channelEnable(.sercom3_core, 0);
    //I2C
    mclk.mclk.clkmsk_apb3.sercom4 = true;
    gclk.channelEnable(.sercom4_core, 0);
    //Timer
    mclk.mclk.clkmsk_apb3.tcc7 = true;
    gclk.channelEnable(.tcc7, 0);
    mclk.mclk.clkmsk_apb3.trng = true;
    mclk.mclk.clkmsk_apb1.rtc = true;
    mclk.mclk.clkmsk_ahb.dma0 = true;
}

inline fn timerInit() void {
    timer_interrupt = false;
    TIMER_INSTANCE.setPer(@truncate(cpu.cpu.current_frequency / 1024));
    TIMER_INSTANCE.intenset = .{.ovf = true};
    TIMER_INSTANCE.ctrla = .{.runstdby = true, .prescsync = .presc, .prescaler = .div1024};
    nvic.enableInterrupt(interrupts.Interrupt.TCC7_OTHER.toU8());
}

inline fn i2cInit() void {
    const parameters: sercom.I2CHostInitParameters = .{
        .baud = I2C_SPEED,
        .clock_frequency = cpu.cpu.current_frequency,
        .scl_pin = I2C_SCL_PIN,
        .sda_pin = I2C_SDA_PIN,
        .pmux = I2C_PMUX,
        .port = I2C_PORT,
        .sclsm = I2C_SCLSM
    };
    _ = I2C_INSTANCE.i2cm.init(parameters);
    nvic.enableInterrupt(interrupts.Interrupt.SERCOM4_0.toU8());
    nvic.enableInterrupt(interrupts.Interrupt.SERCOM4_1.toU8());
    nvic.enableInterrupt(interrupts.Interrupt.SERCOM4_56.toU8());
}

inline fn spiInit() void {
    const parameters: sercom.SpiHostInitParameters = .{
        .baud = 1000000,
        .clock_frequency = cpu.cpu.current_frequency,
        .dipo = SPI_DIPO,
        .dopo = SPI_DOPO,
        .tx_pin = SPI_TX_PIN,
        .tx_pmux = SPI_TX_PMUX,
        .rx_pin = SPI_RX_PIN,
        .rx_pmux = SPI_RX_PMUX,
        .sck_pin = SPI_CLK_PIN,
        .sck_pmux = SPI_CLK_PMUX,
        .ss_pin = null,
        .ss_pmux = 0,
        .port = SPI_PORT,
        .cpol = false,
        .cpha = false
    };
    _ = SPI_INSTANCE.spi.initHost(parameters);
    spiCsSet();
    port.ports_sec[SPI_CS_PORT].dirset = SPI_CS_PIN_MASK;
}

inline fn dsuInit() void {
    pac.pac.wrctrl = pac.PacWrctrl{.key = .clr, .perid = .dsu};
}

fn usartCallback(data: u8) void {
    sh.processChar(0, data);
}

export fn SystemInit() callconv(.c) void {
    scb.scb.cpacr = scb.ScbCpacr{.cp10 = .full_access, .cp11 = .full_access};
    dma.dma0.enable();
    board.init(&usartCallback, false);
    clocksInit();
    timerInit();
    i2cInit();
    spiInit();
    trng.init();
    rtc.init(.count32);
    dsuInit();
    fcw.pacUnlock();
    wdt.init(10000);
}

pub inline fn timerStart() void {
    TIMER_INSTANCE.ctrla.enable = true;
}

pub fn flashWrite(address: usize, data: []const u8) fcw.FcwError!void {
    try fcw.write(address, data);
}

pub fn flashSectorErase(address: usize) fcw.FcwError!void {
    try fcw.pageErase(address);
}

pub fn reboot() void {
    scb.reboot();
}

pub fn wdtReset() void {
    wdt.reset();
}

pub fn getResetCause() []const u8 {
    return rstc.getResetCause();
}

pub fn i2cScan(channel: usize, address: u10) [2]u8 {
    if (channel != 0)
        return [2]u8{'e', 'c'};
    i2c_instance.scan(address) catch |err| {
        const e: []const u8 = @errorName(err);
        return [2]u8{e[0], e[1]};
    };
    return [2]u8{0,0};
}

pub fn scdRead(data: []u8) bool {
    i2c_instance.read(scd4x.SCD4X_SENSOR_ADDR, data) catch |err| {
        scd_device.i2c_error_name = @errorName(err);
        return false;
    };
    return true;
}

pub fn scdWrite(data: []const u8) bool {
    i2c_instance.write(scd4x.SCD4X_SENSOR_ADDR, data) catch |err| {
        scd_device.i2c_error_name = @errorName(err);
        return false;
    };
    return true;
}

pub fn vemlRead(reg: u8) ?u16 {
    var rdata: [2]u8 = undefined;
    i2c_instance.transfer(veml.VEML7700_I2C_ADDRESS, &[_]u8{ reg }, &rdata) catch |err| {
        veml_device.i2c_error_name = @errorName(err);
        return null;
    };
    return std.mem.readInt(u16, &rdata, .little);
}

pub fn vemlWrite(reg: u8, data: u16) bool {
    const wdata: []const u8 = &.{reg, @truncate(data), @truncate(data >> 8)};
    i2c_instance.write(veml.VEML7700_I2C_ADDRESS, wdata) catch |err| {
        veml_device.i2c_error_name = @errorName(err);
        return false;
    };
    return true;
}

fn spiCsSet() void {
    port.ports_sec[SPI_CS_PORT].outset = SPI_CS_PIN_MASK;
}

fn spiCsClr() void {
    port.ports_sec[SPI_CS_PORT].outclr = SPI_CS_PIN_MASK;
}

pub fn spiSendReceive(channel: usize, wdata: []const u8, rdata: []u8) bool {
    _ = channel;
    spiCsClr();
    SPI_INSTANCE.spi.sendReceivePoll8(wdata, rdata);
    spiCsSet();
    return true;
}
