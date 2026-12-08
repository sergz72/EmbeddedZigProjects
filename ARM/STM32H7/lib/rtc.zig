const RTC_BASE = 0x58004000;

pub const RtcTr = bitpack struct(u32) {
    su: u4 = 0,
    st: u3 = 0,
    reserved0: u1 = 0,
    mnu: u4 = 0,
    mnt: u3 = 0,
    reserved1: u1 = 0,
    hu: u4 = 0,
    ht: u2 = 0,
    pm: bool = false,
    reserved2: u9 = 0,
};

pub const RtcWeekday = enum(u3) {
    unknown = 0,
    monday = 1,
    tuesday = 2,
    wednesday = 3,
    thursday = 4,
    friday = 5,
    saturday = 6,
    sunday = 7
};

pub const RtcDr = bitpack struct(u32) {
    du: u4 = 1,
    dt: u2 = 0,
    reserved0: u2 = 0,
    mu: u4 = 1,
    mt: bool = false,
    wdu: RtcWeekday = .monday,
    yu: u4 = 0,
    yt: u4 = 0,
    reserved1: u8 = 0,
};

pub const RtcWucksel = enum(u3) {
    rtc_clock_div16 = 0,
    rtc_clock_div8 = 1,
    rtc_clock_div4 = 2,
    rtc_clock_div2 = 3,
    ck_spre1 = 4,
    ck_spre2 = 6
};

pub const RtcOsel = enum(u2) {
    disabled = 0,
    alarm_a = 1,
    alarm_b = 2,
    wakeup = 3
};

pub const RtcCr = bitpack struct(u32) {
    wucksel: RtcWucksel = .rtc_clock_div16,
    tsedge: bool = false,
    refckon: bool = false,
    bypshad: bool = false,
    fmt: bool = false,
    reserved0: u1 = 0,
    alrae: bool = false,
    alrbe: bool = false,
    wute: bool = false,
    tse: bool = false,
    alraie: bool = false,
    alrbie: bool = false,
    wutie: bool = false,
    tsie: bool = false,
    add1h: bool = false,
    sub1h: bool = false,
    bkp: bool = false,
    cosel: bool = false,
    pol: bool = false,
    osel: RtcOsel = .disabled,
    coe: bool = false,
    itse: bool = false,
    reserved1: u7 = 0,
};

pub const RtcIsr = bitpack struct(u32) {
    alrawf: bool = true,
    alrbwf: bool = true,
    wutwf: bool = true,
    shpf: bool = false,
    inits: bool = false,
    rsf: bool = false,
    initf: bool = false,
    init: bool = false,
    alraf: bool = false,
    alrbf: bool = false,
    wutf: bool = false,
    tsf: bool = false,
    tsovf: bool = false,
    tamp1f: bool = false,
    tamp2f: bool = false,
    tamp3f: bool = false,
    recalpf: bool = false,
    itsf: bool = false,
    reserved0: u14 = 0,
};

pub const RtcPrer = bitpack struct(u32) {
    prediv_s: u15 = 255,
    reserved0: u1 = 1,
    prediv_a: u7 = 127,
    reserved1: u9 = 0,
};

pub const RtcAlrmr = bitpack struct(u32) {
    su: u4 = 0,
    st: u3 = 0,
    msk1: bool = false,
    mnu: u4 = 0,
    mnt: u3 = 0,
    msk2: bool = false,
    hu: u4 = 0,
    ht: u2 = 0,
    pm: bool = false,
    msk3: bool = false,
    du: u4 = 0,
    dt: u2 = 0,
    wdsel: bool = false,
    msk4: bool = false,
};

pub const RtcShiftr = bitpack struct(u32) {
    subfs: u15 = 0,
    reserved0: u16 = 0,
    add1s: bool = false,
};

pub const RtcCalr = bitpack struct(u32) {
    calm: u9 = 0,
    reserved0: u4 = 0,
    calw16: bool = false,
    calw8: bool = false,
    calp: bool = false,
    reserved1: u16 = 0,
};

pub const RtcTampcr = bitpack struct(u32) {
    tamp1e: bool = false,
    tamp1trg: bool = false,
    tampie: bool = false,
    tamp2e: bool = false,
    tamp2trg: bool = false,
    tamp3e: bool = false,
    tamp3trg: bool = false,
    tampts: bool = false,
    tampfreq: u3 = 0,
    tampflt: u2 = 0,
    tampprch: u2 = 0,
    tamppudis: bool = false,
    tamp1ie: bool = false,
    tamp1noerase: bool = false,
    tamp1mf: bool = false,
    tamp2ie: bool = false,
    tamp2noerase: bool = false,
    tamp2mf: bool = false,
    tamp3ie: bool = false,
    tamp3noerase: bool = false,
    tamp3mf: bool = false,
    reserved0: u7 = 0,
};

pub const RtcAlrmssr = bitpack struct(u32) {
    ss: u15 = 0,
    reserved0: u9 = 0,
    maskss: u4 = 0,
    reserved1: u4 = 0,
};

pub const RtcOrr = bitpack struct(u32) {
    rtc_alarm_type: bool = false,
    rtc_out_rmp: bool = false,
    reserved0: u30 = 0,
};

pub const Rtc = extern struct {
    tr: RtcTr,
    dr: RtcDr,
    cr: RtcCr,
    isr: RtcIsr,
    prer: RtcPrer,
    wutr: u32,
    reserved0: u32,
    alrmar: RtcAlrmr,
    alrmbr: RtcAlrmr,
    wpr: u32,
    ssr: u32,
    shiftr: RtcShiftr,
    tstr: RtcTr,
    tsdr: RtcDr,
    tsssr: u32,
    calr: RtcCalr,
    tampcr: RtcTampcr,
    alrmassr: RtcAlrmssr,
    alrmbssr: RtcAlrmssr,
    orr: RtcOrr,
    bkpr: [32]u32,
};

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD0, @sizeOf(Rtc));
}
