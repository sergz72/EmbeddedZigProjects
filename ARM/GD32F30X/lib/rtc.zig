const RTC_BASE = 0x40002800;

pub const RtcInten = bitpack struct(u32) {
    scie: bool = false,
    alrmie: bool = false,
    ovie: bool = false,
    reserved0: u29 = 0,
};

pub const RtcCtl = bitpack struct(u32) {
    scif: bool = false,
    alrmif: bool = false,
    ovif: bool = false,
    rsynf: bool = false,
    cmf: bool = false,
    lwoff: bool = true,
    reserved0: u26 = 0,
};

pub const Rtc = extern struct {
    inten: RtcInten,
    ctl: RtcCtl,
    psch: u32,
    pscl: u32,
    divh: u32,
    divl: u32,
    cnth: u32,
    cntl: u32,
    alrmh: u32,
    alrml: u32,
};

pub fn init() void {
    pwr.enable();
    bkp.enable();
    if (bkp.bkp.data[0].data != BPR_CODE) {
        pwr.setBatteryPoweredDomainWriteAccess(true);
        bkp.reset();
        rcc.rtcEnable();
        waitUpdateFinish();
        waitConfigFinish();
        setDivider(32768);
        bkp.bkp.data[0].data = BPR_CODE;
        pwr.setBatteryPoweredDomainWriteAccess(false);
    }
}

pub fn setTime(data: *generic_rtc.RtcData) generic_rtc.RtcDataError!void {
    try data.validate();
    const time = data.toBinary();
    pwr.setBatteryPoweredDomainWriteAccess(true);
    waitUpdateFinish();
    waitConfigFinish();
    setCounter(@truncate(time));
    pwr.setBatteryPoweredDomainWriteAccess(false);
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
    rtc.ctlrl = RtcCtrll{
        .cnf = true,
        .secf = true,
        .alrf = true,
        .owf = true,
        .rsf = true,
    };
}

fn exitConfigMode() void {
    rtc.ctlrl = RtcCtrll{
        .secf = true,
        .alrf = true,
        .owf = true,
        .rsf = true,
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
    while (!rtc.ctlrl.rtoff) {
        asm volatile ("nop");
    }
}

pub fn waitConfigFinish() void {
    while (!rtc.ctlrl.rsf) {
        asm volatile ("nop");
    }
}

pub const rtc: *volatile Rtc = @ptrFromInt(RTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x400, @sizeOf(Rtc));
}
