const cpu = @import("cpu");

const I2C0_BASE = 0x40005400;
const I2C1_BASE = 0x40005800;

pub const I2cError = error {
    TimeoutWaitNotBusy,
    TimeoutWaitMasterModeSelect,
    TimeoutWaitMasterTransmitterModeSelected,
    TimeoutWaitMasterReceiverModeSelected,
    TimeoutWaitTxe,
    TimeoutWaitRxne,
    TimeoutWaitMasterByteTransitted
};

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

    pub fn initMaster(self: *volatile I2c, speed: usize) void {
        self.ctl0 = .{};
        var freq = cpu.cpu.apb1_frequency / 1000000;
        if (freq < 2) {
            freq = 2;
        } else if (freq > 72) {
            freq = 72;
        }
        self.ctl1 = .{.i2cclk = @truncate(freq)};
        if (speed <= 100000) {
            self.rt = .{.risetime = @truncate(freq+1)};
            var ccr = cpu.cpu.apb1_frequency / (speed << 1);
            if (ccr < 4)
                ccr = 4;
            self.ckcfg = .{.clkc = @truncate(ccr)};
        } else {
            var ccr = cpu.cpu.apb1_frequency / (speed * 3);
            if (ccr == 0)
                ccr = 1;
            self.rt = .{.risetime = @truncate(freq * 3 / 10 + 1)};
            self.ckcfg = .{.clkc = @truncate(ccr), .fast = true};
        }
        self.ctl0 = .{.i2cen = true};
    }

    fn checkNotBusy(self: *volatile I2c) bool {
        return !self.stat1.i2cbsy;
    }

    fn checkTxe(self: *volatile I2c) bool {
        return self.stat0.tbe;
    }

    fn checkRxne(self: *volatile I2c) bool {
        return self.stat0.rbne;
    }

    fn checkMasterModeSelect(self: *volatile I2c) bool {
        const s1 = self.stat0;
        const s2 = self.stat1;
        return s1.sbsend and s2.i2cbsy and s2.master;
    }

    fn checkMasterTransmitterModeSelected(self: *volatile I2c) bool {
        const s1 = self.stat0;
        const s2 = self.stat1;
        return s1.addsend and s1.tbe and s2.i2cbsy and s2.master and s2.tr;
    }

    fn checkMasterReceiverModeSelected(self: *volatile I2c) bool {
        const s1 = self.stat0;
        const s2 = self.stat1;
        return s1.addsend and s2.i2cbsy and s2.master;
    }

    fn checkMasterByteTransmitted(self: *volatile I2c) bool {
        const s1 = self.stat0;
        const s2 = self.stat1;
        return s1.btc and s1.tbe and s2.i2cbsy and s2.master and s2.tr;
    }

    fn waitEvent(self: *volatile I2c, event_fn: *const fn(*volatile I2c) bool, timeout: usize) bool {
        var t = timeout;
        while (t != 0) {
            if (event_fn(self))
                break;
            t -= 1;
        }
        return t != 0;
    }

    fn waitEventOrStop(self: *volatile I2c, event_fn: *const fn(*volatile I2c) bool, timeout: usize) bool {
        var t = timeout;
        while (t != 0) {
            if (event_fn(self))
                break;
            t -= 1;
        }
        if (t == 0) {
            self.ctl0.stop = true;
        }
        return t != 0;
    }

    fn sendAddress(self: *volatile I2c, address: u10, timeout: usize, transmitter_mode: bool, check_not_busy: bool) I2cError!void {
        if (check_not_busy) {
            // wait until bus is free
            if (!self.waitEvent(checkNotBusy, timeout))
                return I2cError.TimeoutWaitNotBusy;
        }

        // generating start
        self.ctl0.start = true;


        if (!self.waitEvent(checkMasterModeSelect, timeout))
            return I2cError.TimeoutWaitMasterModeSelect;

        // sending address
        var addr = address << 1;
        if (!transmitter_mode)
            addr |= 1;
        self.data = addr;

        // waiting until transmitter/receiver flag is set
        if (transmitter_mode) {
            if (!self.waitEventOrStop(checkMasterTransmitterModeSelected, timeout))
                return I2cError.TimeoutWaitMasterTransmitterModeSelected;
        } else {
            if (!self.waitEventOrStop(checkMasterReceiverModeSelected, timeout))
                return I2cError.TimeoutWaitMasterReceiverModeSelected;
        }
    }

    fn sendData(self: *volatile I2c, data: []const u8, timeout: usize) I2cError!void {
        for (data) |d| {
            if (!self.waitEventOrStop(checkTxe, timeout))
                return I2cError.TimeoutWaitTxe;
            self.data = d;
            if (!self.waitEventOrStop(checkMasterByteTransmitted, timeout))
                return I2cError.TimeoutWaitMasterByteTransitted;
        }
    }

    fn receiveData(self: *volatile I2c, data: []u8, timeout: usize) I2cError!void {
        for (0..data.len) |idx| {
            if (idx == data.len - 1)
                self.ctl0.acken = false;
            if (!self.waitEventOrStop(checkRxne, timeout))
                return I2cError.TimeoutWaitRxne;
            data[idx] = @truncate(self.data);
        }
    }

    pub fn write(self: *volatile I2c, address: u10, data: []const u8, timeout: usize) I2cError!void {
        try self.sendAddress(address, timeout, true, true);
        try self.sendData(data, timeout);
        self.ctl0.stop = true;
    }

    pub fn transfer(self: *volatile I2c, address: u10, wdata: []const u8, rdata: []u8, timeout: usize) I2cError!void {
        self.ctl0.acken = true;
        try self.sendAddress(address, timeout, true, true);
        try self.sendData(wdata, timeout);
        try self.sendAddress(address, timeout, false, false);
        try self.receiveData(rdata, timeout);
        self.ctl0.stop = true;
    }

    pub fn scan(self: *volatile I2c, address: u10, timeout: usize) I2cError!void {
        try self.sendAddress(address, timeout, true, true);
        self.ctl0.stop = true;
    }

    pub fn read(self: *volatile I2c, address: u10, data: []u8, timeout: usize) I2cError!void {
        self.ctl0.acken = true;
        try self.sendAddress(address, timeout, false, true);
        try self.receiveData(data, timeout);
        self.ctl0.stop = true;
    }
};

pub const i2c0: *volatile I2c = @ptrFromInt(I2C0_BASE);
pub const i2c1: *volatile I2c = @ptrFromInt(I2C1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x94, @sizeOf(I2c));
}
