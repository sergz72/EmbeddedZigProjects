const generic_rtc = @import("generic_rtc");
const pmu = @import("pmu");
const rcu = @import("rcu");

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

pub const RtcDate = bitpack struct(u32) {
    dayu: u4 = 1,
    dayt: u2 = 0,
    reserved0: u2 = 0,
    monu: u4 = 1,
    mont: u1 = 0,
    dow: RtcWeekday = .monday,
    yru: u4 = 0,
    yrt: u4 = 0,
    reserved1: u8 = 0,
};

pub const RtcOs = enum(u2) {
    disable = 0,
    alarm0 = 1,
    alarm1 = 2,
    wakeup = 3,
};

pub const RtcWtcs = enum(u3) {
    rtc_div16 = 0,
    rtc_div8 = 1,
    rtc_div4 = 2,
    rtc_div2 = 3,
    ck_spre = 4,
    ck_spre_and65536add = 6
};

pub const RtcCtl = bitpack struct(u32) {
    wtcs: RtcWtcs = .rtc_div16,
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
    os: RtcOs = .disable,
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
    dow: RtcWeekday = .unknown,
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

pub const InternalRtcError = error{
    Timeout
};

pub const RtcError = InternalRtcError || generic_rtc.RtcDataError;

pub const Rtc = extern struct {
    time: RtcTime,
    date: RtcDate,
    ctl: RtcCtl,
    stat: RtcStat,
    psc: RtcPsc,
    wut: u32,
    cosc: RtcCosc,
    alrmtd: [2]RtcAlrmtd,
    wpk: u32,
    ss: u32,
    shiftctl: RtcShiftctl,
    tts: RtcTime,
    dts: RtcDts,
    ssts: u32,
    hrfc: RtcHrfc,
    tamp: RtcTamp,
    alrmss: [2]RtcAlrmss,
    reserved0: [36]u8,
    bkp: [20]u32,
};

pub fn unlock() void {
    // Write the key sequence to the write protection register to unlock
    rtc.wpk = 0xCA;
    rtc.wpk = 0x53;
}

pub fn lock() void {
    // Write any value to the write protection register to lock
    rtc.wpk = 0xFF;
}

pub fn enterInit(timeout: usize) RtcError!void {
    if (rtc.stat.initf) return;
    rtc.stat.initm = true;
    for (0..timeout) |_| {
        if (rtc.stat.initf) return;
    }
    return InternalRtcError.Timeout;
}

fn exitInit() void {
    rtc.stat.initm = false;
}

fn waitSync(timeout: usize) RtcError!void {
    for (0..timeout) |_| {
        if (rtc.stat.rsynf) return;
    }
    return InternalRtcError.Timeout;
}

pub fn init(drv: u2) void {
    if (rcu.rcu.bdctl.rtcen) {
        return;
    }
    rcu.rcu.apb1en.pmuen = true;
    pmu.unlockBackupDomain();
    rcu.backupDomainReset();
    rcu.enableLxtal(drv);
    rcu.rcu.bdctl.rtcsrc = .lxtal;
    rcu.rcu.bdctl.rtcen = true;
    pmu.lockBackupDomain();
}

pub fn setTime(data: *generic_rtc.RtcData, timeout: usize) RtcError!void {
    try data.validate();
    var wd: u3 = @truncate(@backingInt(data.wday));
    if (wd == 0) {
        wd = 7;
    }
    const month = @backingInt(data.month);
    const mu = month % 10;
    const mt = month / 10;
    const year = data.year - 2000;
    pmu.unlockBackupDomain();
    defer pmu.lockBackupDomain();
    unlock();
    defer lock();
    try enterInit(timeout);
    rtc.time = RtcTime{
        .hru = @truncate(data.hours % 10),
        .hrt = @truncate(data.hours / 10),
        .mnu = @truncate(data.minutes % 10),
        .mnt = @truncate(data.minutes / 10),
        .scu = @truncate(data.seconds % 10),
        .sct = @truncate(data.seconds / 10),
    };
    rtc.date = RtcDate{
        .yru = @truncate(year % 10),
        .yrt = @truncate(year / 10),
        .monu = @truncate(mu),
        .mont = @truncate(mt),
        .dayu = @truncate(data.day % 10),
        .dayt = @truncate(data.day / 10),
        .dow = @bitCast(wd),
    };
    exitInit();
    try waitSync(timeout);
}

pub fn getTime(rtc_data: *generic_rtc.RtcData) RtcError!void {
    while (true) {
        const tr = rtc.time;
        const dr = rtc.date;
        const tr2 = rtc.time;
        const dr2 = rtc.date;
        if (tr == tr2 and dr == dr2) {
            var weekday = @as(u8, @backingInt(dr.dow));
            if (weekday == 7) {
                weekday = 0;
            }
            rtc_data.seconds = @as(u8, tr.sct) * 10 + tr.scu;
            rtc_data.minutes = @as(u8, tr.mnt) * 10 + tr.mnu;
            rtc_data.hours = @as(u8, tr.hrt) * 10 + tr.hru;
            rtc_data.day = @as(u8, dr.dayt) * 10 + dr.dayu;
            rtc_data.month = @bitCast(@as(u8, dr.mont) * 10 + dr.monu);
            rtc_data.year = @as(u32, dr.yrt) * 10 + dr.yru + 2000;
            rtc_data.wday = @bitCast(weekday);
            rtc_data.buildYDay();
            return;
        }
    }
}

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xC0, @sizeOf(Rtc));
}
