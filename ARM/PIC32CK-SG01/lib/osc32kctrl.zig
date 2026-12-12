const OSC32KCTRL_BASE = 0x4400E000;

pub const Osc32kInt = bitpack struct(u32) {
    xosc32krdy: bool = false,
    reserved0: u1 = 0,
    xosc32kfail: bool = false,
    reserved1: u29 = 0,
};

pub const Osc32kStatus = bitpack struct(u32) {
    xosc32krdy: bool,
    reserved0: u1,
    xosc32kfail: bool,
    xosc32ksw: bool,
    reserved1: u28,
};

pub const Osc32kRtcsel = enum(u2) {
    ulp32k = 0,
    ulp1k = 1,
    xosc32k = 2,
    xosc1k = 3,
};

pub const Osc32kHsmsel = enum(u2) {
    ulp32k = 0,
    xosc32k = 2,
};

pub const Osc32kClkselctrl = bitpack struct(u32) {
    rtcsel: Osc32kRtcsel = .ulp32k,
    reserved0: u2 = 0,
    hsmsel: Osc32kHsmsel = .ulp32k,
    reserved1: u26 = 0,
};

pub const Osc32kCfdctrl = bitpack struct(u32) {
    cfden: bool = false,
    swback: bool = false,
    cfdpresc: bool = false,
    reserved0: u29 = 0,
};

pub const Osc32kEvctrl = bitpack struct(u32) {
    cfdeo: bool = false,
    reserved0: u31 = 0,
};

pub const Osc32kStartup = enum(u4) {
    _1cycle = 0,
    _16cycles = 1,
    _32cycles = 2,
    _2048cycles = 3,
    _4096cycles = 4,
    _8192cycles = 5,
    _16384cycles = 6,
    _32768cycles = 7,
    _65536cycles = 8,
    _131072cycles = 9,
    _262144cycles = 10,
};

pub const Osc32kXosc32k = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    xtalen: bool = false,
    reserved1: u4 = 0,
    ondemand: bool = true,
    startup: Osc32kStartup = ._1cycle,
    reserved2: u6 = 0,
    cgm: u4 = 8,
    reserved3: u10 = 0,
};

pub const Osc32kctrl = extern struct {
    intenclr: Osc32kInt,
    intenset: Osc32kInt,
    intflag: Osc32kInt,
    status: Osc32kStatus,
    clkselctrl: Osc32kClkselctrl,
    cfdctrl: Osc32kCfdctrl,
    evctrl: Osc32kEvctrl,
    xosc32k: Osc32kXosc32k,
};

pub fn enableXosc32k() void {
    osc32kctrl.xosc32k = Osc32kXosc32k{
        .enable = true,
        .xtalen = true,
        .ondemand = false,
        .startup = ._2048cycles
    };
    while (!osc32kctrl.status.xosc32krdy) {
        asm volatile ("nop");
    }
}

pub const osc32kctrl: *volatile Osc32kctrl = @ptrFromInt(OSC32KCTRL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x20, @sizeOf(Osc32kctrl));
}
