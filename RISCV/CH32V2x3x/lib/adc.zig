const ADC1_BASE = 0x40012400;
const ADC2_BASE = 0x40012800;

pub const MAX_CHANNEL = 17;
pub const VREF = 3300;
pub const VREFINT = 1200;
pub const TEMPERATURE_CHANNEL = 16;
pub const VREFINT_CHANNEL = 17;

pub const AdcStatr = bitpack struct(u32) {
    awd: bool = false,
    eoc: bool = false,
    jeoc: bool = false,
    jstrt: bool = false,
    strt: bool = false,
    reserved0: u27 = 0,
};

pub const AdcPga = enum(u2) {
    x1 = 0,
    x4 = 1,
    x16 = 2,
    x64 = 3,
};

pub const AdcDualmod = enum(u4) {
    independent = 0,
    regular_and_injected = 1,
    regular_and_alternate_trigger = 2,
    injected_and_fast_interleaved = 3,
    injected_and_slow_interleaved = 4,
    injected = 5,
    regular = 6,
    fast_interleaved = 7,
    slow_interleaved = 8,
    alternate_trigger = 9,
};

pub const AdcCtlr1 = bitpack struct(u32) {
    awdch: u5 = 0,
    eocie: bool = false,
    awdie: bool = false,
    jeocie: bool = false,
    scan: bool = false,
    awdsgl: bool = false,
    jauto: bool = false,
    discen: bool = false,
    jdiscen: bool = false,
    discnum: u3 = 0,
    dualmod: AdcDualmod = .independent,
    reserved0: u2 = 0,
    jawden: bool = false,
    awden: bool = false,
    tkeyen: bool = false,
    tkitune: bool = false,
    bufen: bool = false,
    pga: AdcPga = .x1,
    reserved1: u3 = 0,
};

pub const AdcExtsel = enum(u3) {
    tim1_cc1 = 0,
    tim1_cc2 = 1,
    tim1_cc3 = 2,
    tim2_cc2 = 3,
    tim3_trgo = 4,
    tim4_cc4 = 5,
    exti11_tim8_trgo = 6,
    swstart = 7,
};

pub const AdcJextsel = enum(u3) {
    tim1_trgo = 0,
    tim1_cc4 = 1,
    tim2_trgo = 2,
    tim2_cc1 = 3,
    tim3_cc4 = 4,
    tim4_trgo = 5,
    exti15_tim9_cc4 = 6,
    jswstart = 7,
};

pub const AdcCtlr2 = bitpack struct(u32) {
    adon: bool = false,
    cont: bool = false,
    cal: bool = false,
    rstcal: bool = false,
    reserved0: u4 = 0,
    dma: bool = false,
    reserved1: u2 = 0,
    alignm: bool = false,
    jextsel: AdcJextsel = .tim1_trgo,
    jexttrig: bool = false,
    reserved2: u1 = 0,
    extsel: AdcExtsel = .tim1_cc1,
    exttrig: bool = false,
    jswstart: bool = false,
    swstart: bool = false,
    tsvrefe: bool = false,
    reserved3: u8 = 0,
};

pub const AdcSampt = enum(u32) {
    cycles1_5 = 0,
    cycles7_5 = 1,
    cycles13_5 = 2,
    cycles28_5 = 3,
    cycles41_5 = 4,
    cycles55_5 = 5,
    cycles71_5 = 6,
    cycles239_5 = 7,
};

pub const AdcRsqr1 = bitpack struct(u32) {
    sq13: u5 = 0,
    sq14: u5 = 0,
    sq15: u5 = 0,
    sq16: u5 = 0,
    l: u4 = 0,
    reserved0: u8 = 0,
};

pub const AdcRsqr2 = bitpack struct(u32) {
    sq7: u5 = 0,
    sq8: u5 = 0,
    sq9: u5 = 0,
    sq10: u5 = 0,
    sq11: u5 = 0,
    sq12: u5 = 0,
    reserved0: u2 = 0,
};

pub const AdcRsqr3 = bitpack struct(u32) {
    sq1: u5 = 0,
    sq2: u5 = 0,
    sq3: u5 = 0,
    sq4: u5 = 0,
    sq5: u5 = 0,
    sq6: u5 = 0,
    reserved0: u2 = 0,
};

pub const AdcIsqr = bitpack struct(u32) {
    jsq1: u5 = 0,
    jsq2: u5 = 0,
    jsq3: u5 = 0,
    jsq4: u5 = 0,
    jl: u2 = 0,
    reserved0: u10 = 0,
};

pub const Adc = extern struct {
    statr: AdcStatr,
    ctlr1: AdcCtlr1,
    ctlr2: AdcCtlr2,
    samptr: [2]u32,
    iofr: [4]u32,
    wdhtr: u32,
    wdltr: u32,
    rsqr1: AdcRsqr1,
    rsqr2: AdcRsqr2,
    rsqr3: AdcRsqr3,
    isqr: AdcIsqr,
    idatar: [4]u32,
    rdatar: u32,
    reserved: u32,
    aux: u32,

    pub fn enable(self: *volatile Adc) void {
        self.ctlr2 = AdcCtlr2{ .adon = true };
        for (0..100) |_| { // startup delay
            asm volatile ("nop");
        }
        self.ctlr2 = AdcCtlr2{.adon = true, .rstcal = true};
        while (self.ctlr2.rstcal) {
            asm volatile ("nop");
        }
        self.ctlr2 = AdcCtlr2{.adon = true, .cal = true};
        while (self.ctlr2.cal) {
            asm volatile ("nop");
        }
        self.ctlr2 = AdcCtlr2{ .adon = true, .tsvrefe = true, .extsel = .swstart, .exttrig = true };
    }

    pub fn getValueMv(self: *volatile Adc, channel: usize, pga: AdcPga) usize {
        if (channel > MAX_CHANNEL) return 0;
        self.ctlr1 = AdcCtlr1{ .pga = .x1 };
        self.rsqr3 = AdcRsqr3{ .sq1 = VREFINT_CHANNEL };
        self.rsqr1 = AdcRsqr1{ .l = 1 };
        self.ctlr2.swstart = true;
        while (!self.statr.eoc) {
            asm volatile ("nop");
        }
        const vrefint = self.rdatar;
        if (vrefint == 0) return 0;
        self.ctlr1 = AdcCtlr1{ .pga = pga };
        self.rsqr3 = AdcRsqr3{ .sq1 = @truncate(channel) };
        self.rsqr1 = AdcRsqr1{ .l = 1 };
        self.ctlr2.swstart = true;
        while (!self.statr.eoc) {
            asm volatile ("nop");
        }
        const adc_value = self.rdatar;
        const multiplier: u32 = switch (pga) {
            .x1 => 1,
            .x4 => 4,
            .x16 => 16,
            .x64 => 64,
        };
        return adc_value * VREFINT * multiplier / vrefint;
    }

    pub fn channelSetup(self: *volatile Adc, channel: usize, sampt: AdcSampt) void {
        if (channel > MAX_CHANNEL) return;
        if (channel < 10) {
            const shift: u5 = @truncate(channel * 3);
            const mask = @as(u32, 0b111) << shift;
            const value = @backingInt(sampt) << shift;
            self.samptr[1] = (self.samptr[1] & ~mask) | value;
        } else {
            const shift: u5 = @truncate((channel - 10) * 3);
            const mask = @as(u32, 0b111) << shift;
            const value = @backingInt(sampt) << shift;
            self.samptr[0] = (self.samptr[0] & ~mask) | value;
        }
    }
};

pub const adc1: *volatile Adc = @ptrFromInt(ADC1_BASE);
pub const adc2: *volatile Adc = @ptrFromInt(ADC2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x58, @sizeOf(Adc));
}
