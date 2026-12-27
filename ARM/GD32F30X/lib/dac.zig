const DAC_BASE = 0x40007400;

pub const DacDwm = enum(u2) {
    disabled = 0,
    lfsr_noise = 1,
    triangle_noise = 2
};

pub const DacDtsel = enum(u3) {
    timer5_trgo = 0,
    timer2_or_7_trg0 = 1,
    timer6_trgo = 2,
    timer4_trgo = 3,
    timer1_trg0 = 4,
    timer3_trg0 = 5,
    exti9 = 6,
    software = 7
};

pub const DacCtl = bitpack struct(u32) {
    den0: bool = false,
    dboff0: bool = false,
    dten0: bool = false,
    dtsel0: DacDtsel = .timer5_trgo,
    dwm0: DacDwm = .disabled,
    dwbw0: u4 = 0,
    ddmaen0: bool = false,
    reserved0: u3 = 0,
    den1: bool = false,
    dboff1: bool = false,
    dten1: bool = false,
    dtsel1: DacDtsel = .timer5_trgo,
    dwm1: DacDwm = .disabled,
    dwbw1: u4 = 0,
    ddmaen1: bool = false,
    reserved1: u3 = 0,
};

pub const DacSwt = bitpack struct(u32) {
    swtr0: bool = false,
    swtr1: bool = false,
    reserved0: u30 = 0,
};

pub const DacR12dh = bitpack struct(u32) {
    dh: u12 = 0,
    reserved0: u20 = 0,
};

pub const DacL12dh = bitpack struct(u32) {
    reserved0: u4 = 0,
    dh: u12 = 0,
    reserved1: u16 = 0,
};

pub const DacR8dh = bitpack struct(u32) {
    dh: u8 = 0,
    reserved0: u24 = 0,
};

pub const DaccR12dh = bitpack struct(u32) {
    dac0_dh: u12 = 0,
    reserved0: u4 = 0,
    dac1_dh: u12 = 0,
    reserved1: u4 = 0,
};

pub const DaccL12dh = bitpack struct(u32) {
    reserved0: u4 = 0,
    dac0_dh: u12 = 0,
    reserved1: u4 = 0,
    dac1_dh: u12 = 0,
};

pub const DaccR8dh = bitpack struct(u32) {
    dac0_dh: u8 = 0,
    dac1_dh: u8 = 0,
    reserved0: u16 = 0,
};

pub const DacDo = bitpack struct(u32) {
    do: u12,
    reserved0: u20,
};

pub const Dac = extern struct {
    ctl: DacCtl,
    swt: DacSwt,
    r12dh0: DacR12dh,
    l12dh0: DacL12dh,
    r8dh0: DacR8dh,
    r12dh1: DacR12dh,
    l12dh1: DacL12dh,
    r8dh1: DacR8dh,
    r12dh: DaccR12dh,
    l12dh: DaccL12dh,
    r8dh: DaccR8dh,
    do0: DacDo,
    do1: DacDo,
};

pub const dac: *volatile Dac = @ptrFromInt(DAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x34, @sizeOf(Dac));
}
