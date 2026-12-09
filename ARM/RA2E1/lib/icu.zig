const nvic = @import("nvic");

const ICU_BASE: usize = 0x40006000;

pub const IcuCr = bitpack struct(u8) {
    irqmd: u2 = 0,
    reserved: u2 = 0,
    fscksel: u2 = 0,
    reserved2: u1 = 0,
    flten: bool = false
};

pub const IcuIelsr = bitpack struct(u32) {
    iels: u8 = 0,
    reserved: u8 = 0,
    ir: bool = false,
    reserved2: u7 = 0,
    dtce: bool = false,
    reserved3: u7 = 0
};

pub const IcuSelsr = bitpack struct(u16) {
    sels: u8 = 0,
    reserved: u8 = 0
};

pub const IcuNfclksel = enum(u2) {
    div1 = 0,
    div8 = 1,
    div32 = 2,
    div64 = 3,
};

pub const IcuNmicr = bitpack struct(u8) {
    nmimd: bool = false,
    reserved0: u3 = 0,
    nfclksel: IcuNfclksel = .div1,
    reserved1: u1 = 0,
    nflten: bool = false,
};

pub const IcuNmier = bitpack struct(u16) {
    iwdten: bool = false,
    wdten: bool = false,
    lvd1en: bool = false,
    lvd2en: bool = false,
    reserved0: u2 = 0,
    osten: bool = false,
    nmien: bool = false,
    rpeen: bool = false,
    reserved1: u1 = 0,
    bussen: bool = false,
    busmen: bool = false,
    speen: bool = false,
    reserved2: u3 = 0,
};

pub const IcuNmiclr = bitpack struct(u16) {
    iwdtclr: bool = false,
    wdtclr: bool = false,
    lvd1clr: bool = false,
    lvd2clr: bool = false,
    reserved0: u2 = 0,
    ostclr: bool = false,
    nmiclr: bool = false,
    rpeclr: bool = false,
    reserved1: u1 = 0,
    bussclr: bool = false,
    busmclr: bool = false,
    speclr: bool = false,
    reserved2: u3 = 0,
};

pub const IcuNmisr = bitpack struct(u16) {
    iwdtst: bool,
    wdtst: bool,
    lvd1st: bool,
    lvd2st: bool,
    reserved0: u2,
    ostst: bool,
    nmist: bool,
    rpest: bool,
    reserved1: u1,
    bussst: bool,
    busmst: bool,
    spest: bool,
    reserved2: u3,
};

pub const IcuWupen = bitpack struct(u32) {
    irqwupen: u8 = 0,
    reserved0: u8 = 0,
    iwdtwupen: bool = false,
    keywupen: bool = false,
    lvd1wupen: bool = false,
    lvd2wupen: bool = false,
    reserved1: u3 = 0,
    acmplp0wupen: bool = false,
    rtcalmwupen: bool = false,
    rtcprdwupen: bool = false,
    reserved2: u2 = 0,
    agt1udwupen: bool = false,
    agt1cawupen: bool = false,
    agt1cbwupen: bool = false,
    iic0wupen: bool = false,
};

pub const IcuIelen = bitpack struct(u8) {
    rtcinten: bool = false,
    ielen: bool = false,
    reserved0: u6 = 0,
};

pub const Icu = extern struct {
    //6000
    cr: [16]IcuCr,
    reserved: [240]u8,
    //6100
    nmicr: IcuNmicr,
    reserved4: [31]u8,
    //6120
    nmier: IcuNmier,
    reserved2: [7]u16,
    //6130
    nmiclr: IcuNmiclr,
    reserved3: [7]u16,
    //6140
    nmisr: IcuNmisr,
    reserved5: [94]u8,
    //61A0
    wupen: IcuWupen,
    reserved9: [28]u8,
    ielen: IcuIelen,
    reserved6: [63]u8,
    //6200
    selsr: IcuSelsr,
    reserved7: [254]u8,
    //6300
    ielsr: [32]IcuIelsr
};

extern var handler_table: [48]*const fn() callconv(.c) void;

pub fn registerInterrupt(interrupt_no: u5, event: u8, handler: *const fn() callconv(.c) void, dtce: bool) void {
    @setRuntimeSafety(false);
    handler_table[@as(usize, interrupt_no)+16] = handler;
    icu.ielsr[interrupt_no] = IcuIelsr{.iels = event, .dtce = dtce};
    nvic.enableInterrupt(interrupt_no);
}

pub inline fn interruptFinished(interrupt_no: u8) void {
    @setRuntimeSafety(false);
    icu.ielsr[interrupt_no].ir = false;
}

pub const icu: *volatile Icu = @ptrFromInt(ICU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x380, @sizeOf(Icu));
}
