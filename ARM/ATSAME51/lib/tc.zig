const TC0_BASE = 0x40003800;
const TC1_BASE = 0x40003C00;
const TC2_BASE = 0x4101A000;
const TC3_BASE = 0x4101C000;
const TC4_BASE = 0x42001400;
const TC5_BASE = 0x42001800;

pub const TcMode = enum(u2) {
    count16 = 0,
    count8 = 1,
    count32 = 2
};

pub const TcPresync = enum(u2) {
    gclk = 0,
    presc = 1,
    resync = 2
};

pub const TcPrescaler = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div64 = 5,
    div256 = 6,
    div1024 = 7
};

pub const TcCaptMode = enum(u2) {
    default = 0,
    capmin = 1,
    capmax = 2
};

pub const TcCtrla = bitpack struct(u32) {
    swrst: bool = false,
    enable: bool = false,
    mode: TcMode = .count16,
    presync: TcPresync = .gclk,
    runstdby: bool = false,
    ondemand: bool = false,
    prescaler: TcPrescaler = .div1,
    alock: bool = false,
    reserved: u4 = 0,
    capten0: bool = false,
    capten1: bool = false,
    reserved2: u2 = 0,
    copen0: bool = false,
    copen1: bool = false,
    reserved3: u2 = 0,
    captmode0: TcCaptMode = .default,
    reserved4: u1 = 0,
    captmode1: TcCaptMode = .default,
    reserved5: u3 = 0
};

pub const TcCmd = enum(u3) {
    none = 0,
    retrigger = 1,
    stop = 2,
    update = 3,
    readsync = 4
};

pub const TcCtrlB = bitpack struct(u8) {
    dir: bool = false,
    lupd: bool = false,
    oneshot: bool = false,
    reserved: u2 = 0,
    cmd: TcCmd = .none
};

pub const TcEvAct = enum(u3) {
    off = 0,
    retrigger = 1,
    count = 2,
    start = 3,
    stamp = 4,
    ppw = 5,
    pwp = 6,
    pw = 7
};

pub const TcEvCtrl = bitpack struct(u16) {
    evact: TcEvAct = .off,
    reserved: u1 = 0,
    tcinv: bool = false,
    tcei: bool = false,
    reserved2: u2 = 0,
    ovfeo: bool = false,
    reserved3: u3 = 0,
    mce0: bool = false,
    mce1: bool = false,
    reserved4: u2 = 0
};

pub const TcInt = bitpack struct(u8) {
    ovf: bool = false,
    err: bool = false,
    reserved: u2 = 0,
    mc0: bool = false,
    mc1: bool = false,
    reserved2: u2 = 0
};

pub const TcStatus = bitpack struct(u8) {
    stop: bool,
    slave: bool,
    reserved: u1,
    perbufv: bool,
    ccbufv0: bool,
    ccbufv1: bool,
    reserved2: u2
};

pub const TcWave = enum(u8) {
    normal_frequency = 0,
    match_frequency = 1,
    normal_pwm = 2,
    match_pwm = 3
};

pub const TcDrvCtrl = bitpack struct(u8) {
    inven0: bool = false,
    inven1: bool = false,
    reserved: u6 = 0
};

pub const TcSyncBusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    ctrlb: bool,
    status: bool,
    count: bool,
    per: bool,
    cc0: bool,
    cc1: bool,
    reserved: u24
};

pub const Tc8 = extern struct {
    ctrla: TcCtrla,
    ctrlbclr: TcCtrlB,
    ctrlbset: TcCtrlB,
    evctrl: TcEvCtrl,
    intenclr: TcInt,
    intenset: TcInt,
    intflag: TcInt,
    status: TcStatus,
    wave: TcWave,
    drvctrl: TcDrvCtrl,
    reserved1: u8,
    dbgctrl: u8,
    syncbusy: TcSyncBusy,
    count: u8,
    reserved: [6]u8,
    per: u8,
    cc: [2]u8,
    reserved2: [17]u8,
    perbuf: u8,
    ccbuf: [2]u8,
    reserved3: u16
};

pub const Tc16 = extern struct {
    ctrla: TcCtrla,
    ctrlbclr: TcCtrlB,
    ctrlbset: TcCtrlB,
    evctrl: TcEvCtrl,
    intenclr: TcInt,
    intenset: TcInt,
    intflag: TcInt,
    status: TcStatus,
    wave: TcWave,
    drvctrl: TcDrvCtrl,
    reserved1: u8,
    dbgctrl: u8,
    syncbusy: TcSyncBusy,
    count: u16,
    reserved2: [3]u16,
    cc: [2]u16,
    reserved3: [8]u16,
    ccbuf: [2]u16,

    pub fn initTimerInterrupt(self: *volatile Tc16, cc0: u16, div: TcPrescaler) void {
        self.wave = .match_frequency;
        self.cc[0] = cc0;
        while (self.syncbusy.cc0) {
            asm volatile("nop");
        }
        self.intenset = TcInt{.mc0 = true};
        self.ctrla = TcCtrla{.runstdby = true, .presync = .presc, .prescaler = div};
    }

    pub fn initTimerForDma(self: *volatile Tc16, cc0: u16, div: TcPrescaler) void {
        self.wave = .match_frequency;
        self.cc[0] = cc0;
        while (self.syncbusy.cc0) {
            asm volatile("nop");
        }
        self.evctrl = TcEvCtrl{.mce0 = true};
        self.ctrla = TcCtrla{.runstdby = true, .presync = .presc, .prescaler = div};
    }
};

pub const Tc32 = extern struct {
    ctrla: TcCtrla,
    ctrlbclr: TcCtrlB,
    ctrlbset: TcCtrlB,
    evctrl: TcEvCtrl,
    intenclr: TcInt,
    intenset: TcInt,
    intflag: TcInt,
    status: TcStatus,
    wave: TcWave,
    drvctrl: TcDrvCtrl,
    reserved1: u8,
    dbgctrl: u8,
    syncbusy: TcSyncBusy,
    count: u32,
    reserved: u32,
    cc: [2]u32,
    reserved2: [3]u32,
    ccbuf: [2]u32,
};

pub const tc0_8: *volatile Tc8 = @ptrFromInt(TC0_BASE);
pub const tc1_8: *volatile Tc8 = @ptrFromInt(TC1_BASE);
pub const tc2_8: *volatile Tc8 = @ptrFromInt(TC2_BASE);
pub const tc3_8: *volatile Tc8 = @ptrFromInt(TC3_BASE);
pub const tc4_8: *volatile Tc8 = @ptrFromInt(TC4_BASE);
pub const tc5_8: *volatile Tc8 = @ptrFromInt(TC5_BASE);
pub const tc0_16: *volatile Tc16 = @ptrFromInt(TC0_BASE);
pub const tc1_16: *volatile Tc16 = @ptrFromInt(TC1_BASE);
pub const tc2_16: *volatile Tc16 = @ptrFromInt(TC2_BASE);
pub const tc3_16: *volatile Tc16 = @ptrFromInt(TC3_BASE);
pub const tc4_16: *volatile Tc16 = @ptrFromInt(TC4_BASE);
pub const tc5_16: *volatile Tc16 = @ptrFromInt(TC5_BASE);
pub const tc0_32: *volatile Tc32 = @ptrFromInt(TC0_BASE);
pub const tc2_32: *volatile Tc32 = @ptrFromInt(TC2_BASE);
pub const tc4_32: *volatile Tc32 = @ptrFromInt(TC4_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x34, @sizeOf(Tc8));
    try std.testing.expectEqual(0x34, @sizeOf(Tc16));
    try std.testing.expectEqual(0x38, @sizeOf(Tc32));
}
