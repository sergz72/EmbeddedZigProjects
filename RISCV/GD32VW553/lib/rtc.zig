const RTC_BASE = 0x40002800;

pub const RtcTime = bitpack struct(u32) {
    scu: u4 = 0,
    sct: u3 = 0,
    reserved0: u1 = 0,
    mnu: u4 = 0,
    mnt: u3 = 0,
    reserved1: u1 = 0,
    hru: u4 = 0,
    hrt: u2 = 0,
    pm: bool = false,
    reserved2: u9 = 0,
};

pub const RtcDate = bitpack struct(u32) {
    dayu: u4 = 1,
    dayt: u2 = 0,
    reserved0: u2 = 0,
    monu: u4 = 1,
    mont: bool = false,
    dow: u3 = 1,
    yru: u4 = 0,
    yrt: u4 = 0,
    reserved1: u8 = 0,
};

pub const RtcCtl = bitpack struct(u32) {
    wtcs: u3 = 0,
    tseg: bool = false,
    refen: bool = false,
    bpshad: bool = false,
    cs: bool = false,
    ccen: bool = false,
    alrm0en: bool = false,
    alrm1en: bool = false,
    wten: bool = false,
    tsen: bool = false,
    alrm0ie: bool = false,
    alrm1ie: bool = false,
    wtie: bool = false,
    tsie: bool = false,
    a1h: bool = false,
    s1h: bool = false,
    dsm: bool = false,
    cos: bool = false,
    opol: bool = false,
    os: u2 = 0,
    coen: bool = false,
    reserved0: u7 = 0,
    out2en: bool = false,
};

pub const RtcStat = bitpack struct(u32) {
    alrm0wf: bool = true,
    alrm1wf: bool = true,
    wtwf: bool = true,
    sopf: bool = false,
    ycm: bool = false,
    rsynf: bool = false,
    initf: bool = false,
    initm: bool = false,
    alrm0f: bool = false,
    alrm1f: bool = false,
    wtf: bool = false,
    tsf: bool = false,
    tsovrf: bool = false,
    tp0f: bool = false,
    tp1f: bool = false,
    reserved0: u1 = 0,
    scpf: bool = false,
    reserved1: u15 = 0,
};

pub const RtcPsc = bitpack struct(u32) {
    factor_s: u15 = 255,
    reserved0: u1 = 0,
    factor_a: u7 = 127,
    reserved1: u9 = 0,
};

pub const RtcCosc = bitpack struct(u32) {
    coss: u5 = 0,
    reserved0: u2 = 0,
    cosd: bool = false,
    reserved1: u24 = 0,
};

pub const RtcAlrmtd = bitpack struct(u32) {
    scu: u4 = 0,
    sct: u3 = 0,
    msks: bool = false,
    mnu: u4 = 0,
    mnt: u3 = 0,
    mskm: bool = false,
    hru: u4 = 0,
    hrt: u2 = 0,
    pm: bool = false,
    mskh: bool = false,
    dayu: u4 = 0,
    dayt: u2 = 0,
    dows: bool = false,
    mskd: bool = false,
};

pub const RtcShiftctl = bitpack struct(u32) {
    sfs: u15 = 0,
    reserved0: u16 = 0,
    a1s: bool = false,
};

pub const RtcDts = bitpack struct(u32) {
    dayu: u4 = 0,
    dayt: u2 = 0,
    reserved0: u2 = 0,
    monu: u4 = 0,
    mont: bool = false,
    dow: u3 = 0,
    reserved1: u16 = 0,
};

pub const RtcHrfc = bitpack struct(u32) {
    cmsk: u9 = 0,
    reserved0: u4 = 0,
    cwnd16: bool = false,
    cwnd8: bool = false,
    freqi: bool = false,
    reserved1: u16 = 0,
};

pub const RtcTamp = bitpack struct(u32) {
    tp0en: bool = false,
    tp0eg: bool = false,
    tpie: bool = false,
    tp1en: bool = false,
    tp1eg: bool = false,
    reserved0: u2 = 0,
    tpts: bool = false,
    freq: u3 = 0,
    flt: u2 = 0,
    prch: u2 = 0,
    dispu: bool = false,
    reserved1: u2 = 0,
    aot: bool = false,
    tp0noer: bool = false,
    tp1noer: bool = false,
    reserved2: u10 = 0,
    bkerase: bool = false,
};

pub const RtcAlrmss = bitpack struct(u32) {
    ssc: u15 = 0,
    reserved0: u9 = 0,
    mskssc: u4 = 0,
    reserved1: u4 = 0,
};

pub const Rtc = extern struct {
    time: RtcTime,
    date: RtcDate,
    ctl: RtcCtl,
    stat: RtcStat,
    psc: RtcPsc,
    wut: u32,
    cosc: RtcCosc,
    alrm0td: RtcAlrmtd,
    alrm1td: RtcAlrmtd,
    wpk: u32,
    ss: u32,
    shiftctl: RtcShiftctl,
    tts: RtcTime,
    dts: RtcDts,
    ssts: u32,
    hrfc: RtcHrfc,
    tamp: RtcTamp,
    alrm0ss: RtcAlrmss,
    alrm1ss: RtcAlrmss,
    reserved0: [36]u8,
    bkp: [20]u32,
};

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xC0, @sizeOf(Rtc));
}
