const ADC_BASE = 0x42003800;

pub const AdcCtrla = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    reserved0: u4 = 0,
    runstdby: bool = false,
    ondemand: bool = false,
};

pub const AdcPrescaler = enum(u8) {
    div2 = 0,
    div4 = 1,
    div8 = 2,
    div16 = 3,
    div32 = 4,
    div64 = 5,
    div128 = 6,
    div256 = 7,
};

pub const AdcRefsel = enum(u4) {
    intref = 0,
    intvcc0 = 1,
    intvcc1 = 2,
    vreffa = 3,
    vreffb = 4,
    intvcc2 = 5,
};

pub const AdcRefctrl = bitpack struct(u8) {
    refsel: AdcRefsel = .intref,
    reserved0: u3 = 0,
    refcomp: bool = false,
};

pub const AdcEvctrl = bitpack struct(u8) {
    flushei: bool = false,
    startei: bool = false,
    flushinv: bool = false,
    startinv: bool = false,
    resrdyeo: bool = false,
    winmoneo: bool = false,
    reserved0: u2 = 0,
};

pub const AdcInt = bitpack struct(u8) {
    resrdy: bool = false,
    overrun: bool = false,
    winmon: bool = false,
    reserved0: u5 = 0,
};

pub const AdcSeqstatus = bitpack struct(u8) {
    seqstate: u5,
    reserved0: u2,
    seqbusy: bool,
};

pub const AdcMuxpos = enum(u5) {
    ain0 = 0,
    ain1 = 1,
    ain2 = 2,
    ain3 = 3,
    ain4 = 4,
    ain5 = 5,
    ain6 = 6,
    ain7 = 7,
    ain8 = 8,
    ain9 = 9,
    ain10 = 10,
    ain11 = 11,
    ain12 = 12,
    ain13 = 13,
    ain14 = 14,
    ain15 = 15,
    ain16 = 16,
    ain17 = 17,
    ain18 = 18,
    ain19 = 19,
    ain20 = 20,
    ain21 = 21,
    ain22 = 22,
    ain23 = 23,
    bandgap = 25,
    scaledvddcore = 26,
    scaledavdd = 27,
    dac0 = 28,
    scaledvdd = 29,
    opamp01 = 30,
    opamp2 = 31,
};

pub const AdcMuxneg = enum(u5) {
    ain0 = 0,
    ain1 = 1,
    ain2 = 2,
    ain3 = 3,
    ain4 = 4,
    ain5 = 5,
    ain6 = 6,
    ain7 = 7,
    avss = 24,
};

pub const AdcInputctrl = bitpack struct(u16) {
    muxpos: AdcMuxpos = .ain0,
    reserved0: u3 = 0,
    muxneg: AdcMuxneg = .ain0,
    reserved1: u3 = 0,
};

pub const AdcRessel = enum(u2) {
    _12bit = 0,
    _16bit = 1,
    _10bit = 2,
    _8bit = 3,
};

pub const AdcWinmode = enum(u3) {
    disable = 0,
    mode1 = 1,
    mode2 = 2,
    mode3 = 3,
    mode4 = 4,
};

pub const AdcCtrlc = bitpack struct(u16) {
    diffmode: bool = false,
    leftadj: bool = false,
    freerun: bool = false,
    corren: bool = false,
    ressel: AdcRessel = ._12bit,
    reserved0: u2 = 0,
    winmode: AdcWinmode = .disable,
    reserved1: u5 = 0,
};

pub const AdcSamplenum = enum(u4) {
    _1 = 0,
    _2 = 1,
    _4 = 2,
    _8 = 3,
    _16 = 4,
    _32 = 5,
    _64 = 6,
    _128 = 7,
    _256 = 8,
    _512 = 9,
    _1024 = 10,
};

pub const AdcAvgctrl = bitpack struct(u8) {
    samplenum: AdcSamplenum = ._1,
    adjres: u3 = 0,
    reserved0: u1 = 0,
};

pub const AdcSampctrl = bitpack struct(u8) {
    samplen: u6 = 0,
    reserved0: u1 = 0,
    offcomp: bool = false,
};

pub const AdcSwtrig = bitpack struct(u8) {
    flush: bool = false,
    start: bool = false,
    reserved0: u6 = 0,
};

pub const AdcDbgctrl = bitpack struct(u8) {
    dbgrun: bool = false,
    reserved0: u7 = 0,
};

pub const AdcSyncbusy = bitpack struct(u16) {
    swrst: bool,
    enable: bool,
    inputctrl: bool,
    ctrlc: bool,
    avgctrl: bool,
    sampctrl: bool,
    winlt: bool,
    winut: bool,
    gaincorr: bool,
    offsetcorr: bool,
    swtrig: bool,
    reserved0: u5,
};

pub const AdcCalib = bitpack struct(u16) {
    biascomp: u3 = 0,
    reserved0: u5 = 0,
    biasrefbuf: u3 = 0,
    reserved1: u5 = 0,
};

pub const Adc = extern struct {
    ctrla: AdcCtrla,
    ctrlb: AdcPrescaler,
    refctrl: AdcRefctrl,
    evctrl: AdcEvctrl,
    intenclr: AdcInt,
    intenset: AdcInt,
    intflag: AdcInt,
    seqstatus: AdcSeqstatus,
    inputctrl: AdcInputctrl,
    ctrlc: AdcCtrlc,
    avgctrl: AdcAvgctrl,
    sampctrl: AdcSampctrl,
    winlt: u16,
    winut: u16,
    gaincorr: u16,
    offsetcorr: u16,
    reserved0: u16,
    swtrig: AdcSwtrig,
    reserved1: [3]u8,
    dbgctrl: AdcDbgctrl,
    reserved2: [3]u8,
    syncbusy: AdcSyncbusy,
    reserved3: u16,
    result: u16,
    reserved4: u16,
    seqctrl: u32,
    calib: AdcCalib,
    reserved5: u16,
};

pub const adc: *volatile Adc = @ptrFromInt(ADC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x30, @sizeOf(Adc));
}
