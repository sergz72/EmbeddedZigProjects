const DAC_BASE: usize = 0x40007400;

pub const VREF = 3300;

pub const DacRd12bdhr = bitpack struct(u32) {
    dacc1dhr: u12 = 0,
    reserved0: u4 = 0,
    dacc2dhr: u12 = 0,
    reserved1: u4 = 0,
};

pub const DacLd12bdhr = bitpack struct(u32) {
    reserved0: u4 = 0,
    dacc1dhr: u12 = 0,
    reserved1: u4 = 0,
    dacc2dhr: u12 = 0,
};

pub const DacRd8bdhr = bitpack struct(u32) {
    dacc1dhr: u8 = 0,
    dacc2dhr: u8 = 0,
    reserved0: u16 = 0,
};

pub const DacChannel = extern struct {
    r12bdhr: u32,
    l12bdhr: u32,
    r8bdhr: u32,

    pub fn setValueMv(self: *volatile DacChannel, value: u16) void {
        const v = if (value > VREF) VREF else value;
        const r12 = (@as(u32, v) * 4095) / VREF;
        self.r12bdhr = r12;
    }
};

pub const DacChannel12 = extern struct {
    r12bdhr: DacRd12bdhr,
    l12bdhr: DacLd12bdhr,
    r8bdhr: DacRd8bdhr,

    pub fn setValueMv(self: *volatile DacChannel12, value1: u16, value2: u16) void {
        const v1 = if (value1 > VREF) VREF else value1;
        const v2 = if (value2 > VREF) VREF else value2;
        const r12 = (@as(u32, v1) * 4095) / VREF;
        const r12_2 = (@as(u32, v2) * 4095) / VREF;
        self.r12bdhr = DacRd12bdhr{
            .dacc1dhr = @truncate(r12),
            .dacc2dhr = @truncate(r12_2)
        };
    }
};

pub const DacCtlrChannel = bitpack struct(u13) {
    en: bool = false,
    boff: bool = false,
    ten: bool = false,
    tsel: u3 = 0,
    wave: u2 = 0,
    mamp: u4 = 0,
    dmaen: bool = false
};

pub const DacCtlr = bitpack struct(u32) {
    ch1: DacCtlrChannel = DacCtlrChannel{},
    reserved: u3 = 0,
    ch2: DacCtlrChannel = DacCtlrChannel{},
    reserved2: u3 = 0
};

pub const Dac = extern struct {
    ctlr: DacCtlr,
    swtr: u32,
    ch1: DacChannel,
    ch2: DacChannel,
    ch12: DacChannel12,
    dor: [2]u32
};

pub fn enable(channel1: bool, channel2: bool) void {
    dac.ctlr = DacCtlr{.ch1 = DacCtlrChannel{.en = channel1}, .ch2 = DacCtlrChannel{.en = channel2}};
}

pub const dac: *volatile Dac = @ptrFromInt(DAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x34, @sizeOf(Dac));
}
