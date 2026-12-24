const struct_modify = @import("struct_modify");
const cpu = @import("cpu");

const I2C0_BASE = 0x40005400;
const I2C1_BASE = 0x40005800;

pub const I2cCtl0 = bitpack struct(u32) {
    i2cen: bool = false,
    tie: bool = false,
    rbneie: bool = false,
    addmie: bool = false,
    nackie: bool = false,
    stpdetie: bool = false,
    tcie: bool = false,
    errie: bool = false,
    dnf: u4 = 0,
    anoff: bool = false,
    reserved0: u1 = 0,
    dent: bool = false,
    denr: bool = false,
    sbctl: bool = false,
    ss: bool = false,
    wuen: bool = false,
    gcen: bool = false,
    smbhaen: bool = false,
    smbdaen: bool = false,
    smbalten: bool = false,
    pecen: bool = false,
    reserved1: u8 = 0,
};

pub const I2cCtl1 = bitpack struct(u32) {
    saddress: u10 = 0,
    trdir: bool = false,
    add10en: bool = false,
    head10r: bool = false,
    start: bool = false,
    stop: bool = false,
    nacken: bool = false,
    bytenum: u8 = 0,
    reload: bool = false,
    autoend: bool = false,
    pectrans: bool = false,
    reserved0: u5 = 0,
};

pub const I2cSaddr0 = bitpack struct(u32) {
    address: u10 = 0,
    addformat: bool = false,
    reserved0: u4 = 0,
    addressen: bool = false,
    reserved1: u16 = 0,
};

pub const I2cSaddr1 = bitpack struct(u32) {
    address2: u8 = 0,
    addmsk2: u3 = 0,
    reserved1: u4 = 0,
    address2en: bool = false,
    reserved2: u16 = 0,
};

pub const I2cTiming = bitpack struct(u32) {
    scll: u8 = 0,
    sclh: u8 = 0,
    sdadely: u4 = 0,
    scldely: u4 = 0,
    reserved0: u4 = 0,
    psc: u4 = 0,
};

pub const I2cTimeout = bitpack struct(u32) {
    bustoa: u12 = 0,
    toidle: bool = false,
    reserved0: u2 = 0,
    toen: bool = false,
    bustob: u12 = 0,
    reserved1: u3 = 0,
    extoen: bool = false,
};

pub const I2cStat = bitpack struct(u32) {
    tbe: bool = true,
    ti: bool = false,
    rbne: bool = false,
    addsend: bool = false,
    nack: bool = false,
    stpdet: bool = false,
    tc: bool = false,
    tcr: bool = false,
    berr: bool = false,
    lostarb: bool = false,
    ouerr: bool = false,
    pecerr: bool = false,
    timeout: bool = false,
    smbalt: bool = false,
    reserved0: u1 = 0,
    i2cbsy: bool = false,
    tr: bool = false,
    readdr: u7 = 0,
    reserved1: u8 = 0,
};

pub const I2cStatc = bitpack struct(u32) {
    reserved0: u3 = 0,
    addsendc: bool = false,
    nackc: bool = false,
    stpdetc: bool = false,
    reserved1: u2 = 0,
    berrc: bool = false,
    lostarbc: bool = false,
    ouerrc: bool = false,
    pecerrc: bool = false,
    timeoutc: bool = false,
    smbaltc: bool = false,
    reserved2: u18 = 0,
};

pub const I2cCtl2 = bitpack struct(u32) {
    reserved0: u9 = 0,
    addm: u7 = 0,
    reserved1: u16 = 0,
};

pub const I2cError = error {
    TimeoutWaitStopf,
    TimeoutWaitTxis,
    TimeoutWaitRxne,
    TimeoutWaitNotBusy,
    TimeoutWaitTc,
    AcknowledgeFailure,
    UnsupportedSpeed,
    InvalidClock,
    NoValidTiming,
    DataIsTooLarge
};

pub const I2c = extern struct {
    ctl0: I2cCtl0,
    ctl1: I2cCtl1,
    saddr0: I2cSaddr0,
    saddr1: I2cSaddr1,
    timing: I2cTiming,
    timeout: I2cTimeout,
    stat: I2cStat,
    statc: I2cStatc,
    pec: u32,
    rdata: u32,
    tdata: u32,
    reserved0: [25]u32,
    ctl2: I2cCtl2,

    pub inline fn enable(self: *volatile I2c) void {
        self.ctl0.i2cen = true;
    }

    pub inline fn disable(self: *volatile I2c) void {
        self.ctl0.i2cen = false;
    }

    pub fn initMaster(self: *volatile I2c, speed: usize) I2cError!void {
        self.timing = try calcTimingr(speed);
        self.ctl1 = I2cCtl1{.nacken = true, .autoend = true};
        self.ctl0.i2cen = true;
    }

    fn waitEvent(self: *volatile I2c, event_fn: *const fn(*volatile I2c) bool, timeout: usize, check_af: bool) I2cError!bool {
        var t = timeout;
        while (t != 0) {
            if (check_af and self.isAcknowledgeFailed(timeout))
                return I2cError.AcknowledgeFailure;
            if (event_fn(self))
                break;
            t -= 1;
        }
        return t != 0;
    }

    fn flushTxdr(self: *volatile I2c) void {
        // If a pending TXIS flag is set
        // Write a dummy data in TXDR to clear it
        if(self.stat.ti)
            self.tdata = 0;

        // Flush TX register if not empty
        if (!self.stat.tbe)
            self.stat.tbe = true;
    }

    fn resetCtl1(self: *volatile I2c) void {
        struct_modify.struct_modify(&self.ctl1, .{
            .saddress = 0,
            .bytenum = 0,
            .trdir = false,
            .reload = false,
            .head10r = false
        });
    }

    inline fn clearNackStopFlags(self: *volatile I2c) void {
        self.statc = I2cStatc{.nackc = true, .stpdetc = true};
    }

    fn isAcknowledgeFailed(self: *volatile I2c, timeout: usize) bool {
        if (self.stat.nack) {
            var t = timeout;
            while (t != 0) {
                if (self.stat.stpdet)
                    break;
                t -= 1;
            }
            if (t == 0) {
                return true;
            }
            self.clearNackStopFlags();
            self.flushTxdr();
            self.resetCtl1();
            return true;
        }
        return false;
    }

    fn transferConfig(self: *volatile I2c, dev_address: u10, size: u8, rd_wrn: bool, autoend: bool, start: bool, reload: bool) void {
        var ctl1 = self.ctl1;
        ctl1.saddress = dev_address << 1;
        ctl1.bytenum = size;
        ctl1.trdir = rd_wrn;
        ctl1.autoend = autoend;
        ctl1.reload = reload;
        ctl1.start = start;
        ctl1.stop = false;
        self.ctl1 = ctl1;
    }

    fn waitNotBusy(self: *volatile I2c, timeout: usize) I2cError!void {
        if (!try self.waitEvent(checkNotBusy, timeout, false)) {
            return I2cError.TimeoutWaitNotBusy;
        }
    }

    pub fn write(self: *volatile I2c, address: u10, data: []const u8, timeout: usize) I2cError!void {
        if (data.len > 255) return I2cError.DataIsTooLarge;
        try self.waitNotBusy(timeout);
        self.transferConfig(address, @truncate(data.len), false, true, true, false);
        for (data) |byte| {
            if (!try self.waitEvent(checkTxis, timeout, true)) {
                return I2cError.TimeoutWaitTxis;
            }
            self.tdata = byte;
        }
        if (!try self.waitEvent(checkStopf, timeout, true)) {
            return I2cError.TimeoutWaitStopf;
        }
        self.clearNackStopFlags();
    }

    pub fn transfer(self: *volatile I2c, address: u10, wdata: []const u8, rdata: []u8, timeout: usize) I2cError!void {
        if (wdata.len > 255 or rdata.len > 255) return I2cError.DataIsTooLarge;
        try self.waitNotBusy(timeout);
        self.transferConfig(address, @truncate(wdata.len), false, false, true, false);
        for (wdata) |byte| {
            if (!try self.waitEvent(checkTxis, timeout, true)) {
                return I2cError.TimeoutWaitTxis;
            }
            self.tdata = byte;
        }
        if (!try self.waitEvent(checkTc, timeout, true)) {
            return I2cError.TimeoutWaitTc;
        }
        self.transferConfig(address, @truncate(rdata.len), true, true, true, false);
        for (rdata) |*byte| {
            if (!try self.waitEvent(checkRxne, timeout, false)) {
                return I2cError.TimeoutWaitRxne;
            }
            byte.* = @truncate(self.rdata);
        }
        if (!try self.waitEvent(checkStopf, timeout, true)) {
            return I2cError.TimeoutWaitStopf;
        }
        self.clearNackStopFlags();
    }

    pub fn scan(self: *volatile I2c, address: u10, timeout: usize) I2cError!void {
        try self.waitNotBusy(timeout);
        self.transferConfig(address, 0, false, true, true, false);
        if (!try self.waitEvent(checkStopf, timeout, true)) {
            return I2cError.TimeoutWaitStopf;
        }
        self.clearNackStopFlags();
    }

    pub fn read(self: *volatile I2c, address: u10, data: []u8, timeout: usize) I2cError!void {
        if (data.len > 255) return I2cError.DataIsTooLarge;
        try self.waitNotBusy(timeout);
        self.transferConfig(address, @truncate(data.len), true, true, true, false);
        for (data) |*byte| {
            if (!try self.waitEvent(checkRxne, timeout, false)) {
                return I2cError.TimeoutWaitRxne;
            }
            byte.* = @truncate(self.rxdr);
        }
        if (!try self.waitEvent(checkStopf, timeout, true)) {
            return I2cError.TimeoutWaitStopf;
        }
        self.clearNackStopFlags();
    }

    fn checkTxis(self: *volatile I2c) bool {
        return self.stat.txis;
    }

    fn checkRxne(self: *volatile I2c) bool {
        return self.stat.rxne;
    }

    fn checkStopf(self: *volatile I2c) bool {
        return self.stat.stpdet;
    }

    fn checkTc(self: *volatile I2c) bool {
        return self.stat.tc;
    }

    fn checkNotBusy(self: *volatile I2c) bool {
        return !self.stat.i2cbsy;
    }
};

pub const TimingConfig = struct {
    rise_ns: u64 = 100, // SCL/SDA rise time (real board value, not the spec max)
    fall_ns: u64 = 50, // SCL/SDA fall time
    analog_filter_ns: u64 = 50, // 0 if ANFOFF = 1
    dnf: u64 = 0, // digital filter length in I2CCLK cycles (0..15)
};

const DEFAULT_TIMING_CONFIG = TimingConfig{};

const Spec = struct {
    t_low_ns: u64,
    t_high_ns: u64,
    t_su_dat_ns: u64,
    t_hd_dat_ns: u64,
};

fn specFor(bus_hz: usize) ?Spec {
    if (bus_hz == 0) return null;
    if (bus_hz <= 100_000) return .{ .t_low_ns = 4700, .t_high_ns = 4000, .t_su_dat_ns = 250, .t_hd_dat_ns = 0 };
    if (bus_hz <= 400_000) return .{ .t_low_ns = 1300, .t_high_ns = 600, .t_su_dat_ns = 100, .t_hd_dat_ns = 0 };
    if (bus_hz <= 1_000_000) return .{ .t_low_ns = 500, .t_high_ns = 260, .t_su_dat_ns = 50, .t_hd_dat_ns = 0 };
    return null;
}

const ps_per_ns: u64 = 1000;
const ps_per_s: u64 = 1_000_000_000_000;

fn ceilDiv(a: u64, b: u64) u64 {
    return (a + b - 1) / b;
}

/// bus_hz: desired SCL frequency (e.g. 100_000, 400_000, 1_000_000)
fn calcTimingr(bus_hz: usize) I2cError!I2cTiming {
    return calcTimingrCfg(bus_hz, cpu.cpu.apb1_frequency, &DEFAULT_TIMING_CONFIG);
}

fn calcTimingrCfg(bus_hz: usize, i2cclk_hz: usize, cfg: *const TimingConfig) I2cError!I2cTiming {
    if (i2cclk_hz < bus_hz * 10) return I2cError.InvalidClock;
    const spec = specFor(bus_hz) orelse return I2cError.UnsupportedSpeed;

    const t_clk_ps = ps_per_s / i2cclk_hz;
    const t_scl_ps = ps_per_s / bus_hz;

    // t_sync1 + t_sync2 ~= tf + tr + 2*tI2CCLK + analog filter + DNF*tI2CCLK
    const sync_ps = (cfg.fall_ns + cfg.rise_ns + cfg.analog_filter_ns) * ps_per_ns + (2 + cfg.dnf) * t_clk_ps;
    if (t_scl_ps <= sync_ps) return I2cError.NoValidTiming;
    const avail_ps = t_scl_ps - sync_ps; // time available for (SCLL+1) + (SCLH+1)

    const low_min_ps = spec.t_low_ns * ps_per_ns;
    const high_min_ps = spec.t_high_ns * ps_per_ns;

    var presc: u64 = 0;
    while (presc < 16) : (presc += 1) {
        const t_presc = (presc + 1) * t_clk_ps;

        // Minimum number of steps for each phase.
        const low_min = ceilDiv(low_min_ps, t_presc);
        const high_min = ceilDiv(high_min_ps, t_presc);

        // Total steps available at the requested frequency.
        const total = avail_ps / t_presc;
        if (total < low_min + high_min) continue; // can't meet spec at this speed
        if (total > 512) continue; // doesn't fit 2 x 8 bit, use a bigger prescaler

        // Split proportionally to the spec's low/high ratio, then enforce minimums.
        var n_low = total * low_min_ps / (low_min_ps + high_min_ps);
        if (n_low < low_min) n_low = low_min;
        var n_high = total - n_low;
        if (n_high < high_min) {
            n_high = high_min;
            n_low = total - n_high;
        }
        if (n_low < 1 or n_high < 1 or n_low > 256 or n_high > 256) continue;

        // SCLDEL: (SCLDEL+1)*tPRESC >= tr + tSU;DAT
        const scldel_ps = (cfg.rise_ns + spec.t_su_dat_ns) * ps_per_ns;
        const scldel_steps = ceilDiv(scldel_ps, t_presc);
        if (scldel_steps < 1 or scldel_steps - 1 > 15) continue;

        // SDADEL: SDADEL*tPRESC >= tHD;DAT (min). Upper limit tVD;DAT(max) is easily met
        // for sane values, but check roughly against the data valid time budget.
        const sdadel_steps = ceilDiv(spec.t_hd_dat_ns * ps_per_ns, t_presc);
        if (sdadel_steps > 15) continue;

        return I2cTiming{
            .scll = @truncate(n_low - 1),
            .sclh = @truncate(n_high - 1),
            .sdadely = @truncate(sdadel_steps),
            .scldely = @truncate(scldel_steps - 1),
            .psc = @truncate(presc),
        };
    }
    return I2cError.NoValidTiming;
}

pub const i2c0: *volatile I2c = @ptrFromInt(I2C0_BASE);
pub const i2c1: *volatile I2c = @ptrFromInt(I2C1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x94, @sizeOf(I2c));
}
