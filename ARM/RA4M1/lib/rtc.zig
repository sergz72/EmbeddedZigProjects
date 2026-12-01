const RTC_BASE = 0x40044000;

pub const RtcRseccntr = bitpack struct(u8) {
    sec1: u4,
    sec10: u3,
    reserved0: u1 = 0,
};

pub const RtcRseccnt = extern union {
    cntr: RtcRseccntr,
    binary: u8,
};

pub const RtcRmincntr = bitpack struct(u8) {
    min1: u4,
    min10: u3,
    reserved0: u1 = 0,
};

pub const RtcRmincnt = extern union {
    cntr: RtcRmincntr,
    binary: u8,
};

pub const RtcRhrcntr = bitpack struct(u8) {
    hr1: u4,
    hr10: u2,
    pm: bool,
    reserved0: u1 = 0,
};

pub const RtcRhrcnt = extern union {
    cntr: RtcRhrcntr,
    binary: u8,
};

pub const RtcDayw = enum(u3) {
    sunday = 0,
    monday = 1,
    tuesday = 2,
    wednesday = 3,
    thursday = 4,
    friday = 5,
    saturday = 6,
};

pub const RtcRwkcntr = bitpack struct(u8) {
    dayw: RtcDayw,
    reserved0: u5 = 0,
};

pub const RtcRwkcnt = extern union {
    cntr: RtcRwkcntr,
    binary: u8,
};

pub const RtcRdaycnt = bitpack struct(u8) {
    date1: u4,
    date10: u2,
    reserved0: u2 = 0,
};

pub const RtcRmoncnt = bitpack struct(u8) {
    mon1: u4,
    mon10: u1,
    reserved: u3 = 0,
};

pub const RtcRyrcnt = bitpack struct(u16) {
    yr1: u4,
    yr10: u4,
    reserved: u8 = 0,
};

pub const RtcRsecarr = bitpack struct(u8) {
    sec1: u4,
    sec10: u3,
    enb: bool,
};

pub const RtcRsecar = extern union {
    cntr: RtcRsecarr,
    binary: u8,
};

pub const RtcRminarr = bitpack struct(u8) {
    min1: u4,
    min10: u3,
    enb: bool,
};

pub const RtcRminar = extern union {
    cntr: RtcRminarr,
    binary: u8,
};

pub const RtcRhrarr = bitpack struct(u8) {
    hr1: u4,
    hr10: u2,
    pm: bool,
    enb: bool,
};

pub const RtcRhrar = extern union {
    cntr: RtcRhrarr,
    binary: u8,
};

pub const RtcRwkarr = bitpack struct(u8) {
    dayw: RtcDayw,
    reserved: u4 = 0,
    enb: bool,
};

pub const RtcRwkar = extern union {
    cntr: RtcRwkarr,
    binary: u8,
};

pub const RtcRdayarr = bitpack struct(u8) {
    date1: u4,
    date10: u2,
    reserved: u1 = 0,
    enb: bool,
};

pub const RtcRdayar = extern union {
    cntr: RtcRdayarr,
    enb: u8,
};

pub const RtcRmonarr = bitpack struct(u8) {
    mon1: u4,
    mon10: u1,
    reserved: u2 = 0,
    enb: bool,
};

pub const RtcRmonar = extern union {
    cntr: RtcRmonarr,
    enb: u8,
};

pub const RtcRyrarr = bitpack struct(u16) {
    yr1: u4,
    yr10: u4,
    reserved: u8 = 0,
};

pub const RtcRyrar = extern union {
    cntr: RtcRyrarr,
    enb: u16,
};

pub const RtcRyrarenr = bitpack struct(u8) {
    reserved: u7 = 0,
    enb: bool,
};

pub const RtcRyraren = extern union {
    cntr: RtcRyrarenr,
    enb: u8,
};

pub const RtcPes = enum(u4) {
    _256Hz = 6,
    _128Hz = 7,
    _64Hz = 8,
    _32Hz = 9,
    _16Hz = 10,
    _8Hz = 11,
    _4Hz = 12,
    _2Hz = 13,
    _1Hz = 14,
    _0p5Hz = 15
};

pub const RtcRcr1 = bitpack struct(u8) {
    aie: bool,
    cie: bool = false,
    pie: bool,
    rtcos: bool = false,
    pes: RtcPes,
};

pub const RtcRcr2 = bitpack struct(u8) {
    start: bool,
    reset: bool = false,
    adj30: bool = false,
    rtcoe: bool = false,
    aadje: bool,
    aadjp: bool,
    hr24: bool,
    cntmd: bool,
};

pub const RtcRcr4 = bitpack struct(u8) {
    rcksel: bool,
    reserved: u7 = 0,
};

pub const RtcRfrh = bitpack struct(u16) {
    rfc16: bool,
    reserved: u15 = 0,
};

pub const RtcPmadj = enum(u2) {
    none = 0,
    addition = 1,
    subtraction = 2,
};

pub const RtcRadj = bitpack struct(u8) {
    adj: u6 = 0,
    pmadj: RtcPmadj = .none,
};

pub const RtcTcct = enum(u2) {
    no_event = 0,
    rising_edge = 1,
    falling_edge = 2,
    both_edges = 3,
};

pub const RtcTcnf = enum(u2) {
    noise_filter_off = 0,
    noise_filter_on = 2,
    noise_filter_on_div32 = 3,
};

pub const Rtccrr = bitpack struct(u8) {
    tcct: RtcTcct = .no_event,
    tcst: bool = false,
    reserved: u1 = 0,
    tcnf: RtcTcnf = .noise_filter_off,
    reserved2: u2 = 0,
};

pub const Rtccr = extern struct {
    cr: Rtccrr,
    reserved: u8
};

pub const RtcRcp = extern struct {
    rseccp: RtcRseccnt,
    reserved: u8,
    rmincp: RtcRmincnt,
    reserved2: u8,
    rhrcp: RtcRhrcnt,
    reserved3: [3]u8,
    rdaycp: RtcRdaycnt,
    reserved4: u8,
    rmoncp: RtcRmoncnt,
    reserved5: [5]u8,
};

pub const Rtc = extern struct {
    r64cnt: u8,
    reserved0: u8,
    rseccnt: RtcRseccnt,
    reserved2: u8,
    rmincnt: RtcRmincnt,
    reserved4: u8,
    rhrcnt: RtcRhrcnt,
    reserved6: u8,
    rwkcnt: RtcRwkcnt,
    reserved8: u8,
    rdaycnt: RtcRdaycnt,
    reserved9: u8,
    rmoncnt: RtcRmoncnt,
    reserved10: u8,
    ryrcnt: RtcRyrcnt,
    rsecar: RtcRsecar,
    reserved12: u8,
    rminar: RtcRminar,
    reserved14: u8,
    rhrar: RtcRhrar,
    reserved16: u8,
    rwkar: RtcRwkar,
    reserved18: u8,
    rdayar: RtcRdayar,
    reserved20: u8,
    rmonar: RtcRmonar,
    reserved22: u8,
    ryrar: RtcRyrar,
    ryraren: RtcRyraren,
    reserved25: [3]u8,
    rcr1: RtcRcr1,
    reserved26: u8,
    rcr2: RtcRcr2,
    reserved27: [3]u8,
    rcr4: RtcRcr4,
    reserved28: u8,
    rfrh: RtcRfrh,
    rfrl: u16,
    radj: RtcRadj,
    reserved29: [17]u8,
    rtccr: [3]Rtccr,
    reserved30: [12]u8,
    rcp: [3]RtcRcp,
};

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x82, @sizeOf(Rtc));
}
