const bpr = @import("bpr");
const generic_rtc = @import("generic_rtc");
const crm = @import("crm");
const pwc = @import("pwc");

const RTC_BASE = 0x40002800;

const BPR_CODE = 0x5A5A;

pub const RtcCtrlh = bitpack struct(u16) {
    tsien: bool = false,
    taien: bool = false,
    ovfien: bool = false,
    reserved: u13 = 0
};

pub const RtcCtrll = bitpack struct(u16) {
    tsf: bool = false,
    taf: bool = false,
    ovff: bool = false,
    updf: bool = false,
    cfgen: bool = false,
    cfgf: bool = false,
    reserved: u10 = 0
};

pub const Rtc = extern struct {
    ctrlh: RtcCtrlh,
    reserved: u16,
    ctrll: RtcCtrll,
    reserved2: u16,
    divh: u16,
    reserved3: u16,
    divl: u16,
    reserved4: u16,
    divcnth: u16,
    reserved5: u16,
    divcntl: u16,
    reserved6: u16,
    cnth: u16,
    reserved7: u16,
    cntl: u16,
    reserved8: u16,
    tah: u16,
    reserved9: u16,
    tal: u16,
};

pub fn init() void {
    pwc.enable();
    bpr.enable();
    crm.crm.bpdc.rtcen = true;
    if (bpr.bpr.data[0].data != BPR_CODE) {
        pwc.setBatteryPoweredDomainWriteAccess(true);
        bpr.reset();
        crm.rtcEnable();
        waitUpdateFinish();
        waitConfigFinish();
        setDivider(32768);
        bpr.bpr.data[0].data = BPR_CODE;
        pwc.setBatteryPoweredDomainWriteAccess(false);
    }
}

pub fn setTime(data: *generic_rtc.RtcData) generic_rtc.RtcDataError!void {
    try data.validate();
    const time = data.toBinary();
    pwc.setBatteryPoweredDomainWriteAccess(true);
    waitUpdateFinish();
    waitConfigFinish();
    setCounter(@truncate(time));
    pwc.setBatteryPoweredDomainWriteAccess(false);
}

pub fn getCounter() u32 {
    while (true) {
        const cnth = rtc.cnth;
        const cntl = rtc.cntl;
        const cnth2 = rtc.cnth;
        if (cnth == cnth2) {
            return (@as(u32, cnth) << 16) | @as(u32, cntl);
        }
    }
}

pub fn getTime(rtc_data: *generic_rtc.RtcData) void {
    const time = getCounter();
    rtc_data.fromBinary(time);
}

fn setCounter(cnt: u32) void {
    enterConfigMode();
    rtc.cnth = @truncate(cnt >> 16);
    rtc.cntl = @truncate(cnt);
    exitConfigMode();
}

fn enterConfigMode() void {
    rtc.ctrll = RtcCtrll{
        .cfgen = true,
        .updf = true,
        .ovff = true,
        .taf = true,
        .tsf = true,
    };
}

fn exitConfigMode() void {
    rtc.ctrll = RtcCtrll{
        .updf = true,
        .ovff = true,
        .taf = true,
        .tsf = true,
    };
    waitConfigFinish();
}

pub fn setDivider(div: u20) void {
    if (div == 0) {
        while (true) {
            asm volatile ("wfi");
        }
    }
    const divm1 = div - 1;
    enterConfigMode();
    rtc.divh = @truncate(divm1 >> 16);
    rtc.divl = @truncate(divm1);
    exitConfigMode();
}

pub fn waitUpdateFinish()void {
    while (!rtc.ctrll.updf) {
        asm volatile ("nop");
    }
}

pub fn waitConfigFinish() void {
    while (!rtc.ctrll.cfgf) {
        asm volatile ("nop");
    }
}

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x26, @sizeOf(Rtc));
}
