const ADC0_BASE = 0x40012400;
const ADC1_BASE = 0x40012800;
const ADC2_BASE = 0x40013C00;

pub const Adc0Stat = bitpack struct(u32) {
    wde: bool = false,
    eoc: bool = false,
    eoic: bool = false,
    stic: bool = false,
    strc: bool = false,
    reserved0: u27 = 0,
};

pub const AdcSyncm = enum(u4) {
    free = 0,
    parallel = 6,
    followup_fast = 7,
    followup_slow = 8,
};

pub const Adc0Ctl0 = bitpack struct(u32) {
    wdchsel: u5 = 0,
    eocie: bool = false,
    wdeie: bool = false,
    eoicie: bool = false,
    sm: bool = false,
    wdsc: bool = false,
    ica: bool = false,
    disrc: bool = false,
    disic: bool = false,
    disnum: u3 = 0,
    syncm: AdcSyncm = .free,
    reserved0: u2 = 0,
    iwden: bool = false,
    rwden: bool = false,
    reserved1: u8 = 0,
};

pub const AdcEtsrc1 = enum(u3) {
    timer0_ch0 = 0,
    timer0_ch1 = 1,
    timer0_ch2 = 2,
    timer1_ch1 = 3,
    timer2_trgo = 4,
    timer3_ch3 = 5,
    timer7_trgo_exti11 = 6,
    swrcst = 7,
};

pub const AdcEtsrc2 = enum(u3) {
    timer2_ch0 = 0,
    timer1_ch2 = 1,
    timer0_ch2 = 2,
    timer7_ch0 = 3,
    timer7_trgo = 4,
    timer4_ch0 = 5,
    timer4_ch2 = 6,
    swrcst = 7,
};

pub const Adc0Ctl1 = bitpack struct(u32) {
    adcon: bool = false,
    ctn: bool = false,
    clb: bool = false,
    rstclb: bool = false,
    reserved0: u4 = 0,
    dma: bool = false,
    reserved1: u2 = 0,
    dal: bool = false,
    etsic: u3 = 0,
    reserved2: u2 = 0,
    etsrc: u3 = 0,
    eterc: bool = false,
    swicst: bool = false,
    swrcst: bool = false,
    tsvren: bool = false,
    reserved3: u8 = 0,
};

pub const AdcSampt = enum(u3) {
    cycles1_5 = 0,
    cycles7_5 = 1,
    cycles13_5 = 2,
    cycles28_5 = 3,
    cycles41_5 = 4,
    cycles55_5 = 5,
    cycles71_5 = 6,
    cycles239_5 = 7,
};

pub const Adc0Rdata = bitpack struct(u32) {
    rdata: u16,
    adc1rdtr: u16,
};

pub const AdcDres = enum(u2) {
    _12 = 0,
    _10 = 1,
    _8 = 2,
    _6 = 3,
};

pub const AdcOvsr = enum(u3) {
    x2 = 0,
    x4 = 1,
    x8 = 2,
    x16 = 3,
    x32 = 4,
    x64 = 5,
    x128 = 6,
    x256 = 7,
};

pub const Adc0Ovsampctl = bitpack struct(u32) {
    ovsen: bool = false,
    reserved0: u1 = 0,
    ovsr: AdcOvsr = .x2,
    ovss: u4 = 0,
    tovs: bool = false,
    reserved1: u2 = 0,
    dres: AdcDres = ._12,
    reserved2: u18 = 0,
};

pub const Adc = extern struct {
    stat: Adc0Stat,
    ctl0: Adc0Ctl0,
    ctl1: Adc0Ctl1,
    sampt0: u32,
    sampt1: u32,
    ioff0: u32,
    ioff1: u32,
    ioff2: u32,
    ioff3: u32,
    wdht: u32,
    wdlt: u32,
    rsq0: u32,
    rsq1: u32,
    rsq2: u32,
    isq: u32,
    idata0: u32,
    idata1: u32,
    idata2: u32,
    idata3: u32,
    rdata: Adc0Rdata,
    reserved0: [12]u32,
    ovsampctl: Adc0Ovsampctl,
};

pub const adc0: *volatile Adc = @ptrFromInt(ADC0_BASE);
pub const adc1: *volatile Adc = @ptrFromInt(ADC1_BASE);
pub const adc2: *volatile Adc = @ptrFromInt(ADC2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x84, @sizeOf(Adc));
}
