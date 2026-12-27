const cpu = @import("cpu");

const I2C_BASE = 0x40004800;

pub const I2cError = error {
    TimeoutWaitNotBusy,
    TimeoutWaitMasterModeSelect,
    TimeoutWaitMasterTransmitterModeSelected,
    TimeoutWaitMasterReceiverModeSelected,
    TimeoutWaitTxe,
    TimeoutWaitRxne,
    TimeoutWaitMasterByteTransitted
};

pub const I2cCtlr1 = bitpack struct(u16) {
    pe: bool = false,
    smbus: bool = false,
    reserved: u1 = 0,
    smbtype_master: bool = false,
    enarp: bool = false,
    enpec: bool = false,
    engc: bool = false,
    nostretch: bool = false,
    start: bool = false,
    stop: bool = false,
    ack: bool = false,
    pos: bool = false,
    pec: bool = false,
    alert: bool = false,
    reserved2: u1 = 0,
    swrst: bool = false
};

pub const I2cCtlr2 = bitpack struct(u16) {
    freq: u6 = 0,
    reserved: u2 = 0,
    iterren: bool = false,
    iteven: bool = false,
    itbufen: bool = false,
    dmaen: bool = false,
    last: bool = false,
    reserved2: u3 = 0
};

pub const I2cOaddr1 = bitpack struct(u16) {
    address: u10 = 0,
    reserved: u5 = 0,
    addmode_10bit: bool = false
};

pub const I2cOaddr2 = bitpack struct(u16) {
    endual: bool = false,
    address2: u7 = 0,
    reserved: u8 = 0
};

pub const I2cStar1 = bitpack struct(u16) {
    sb: bool,
    addr: bool,
    btf: bool,
    add10: bool,
    stopf: bool,
    reserved: u1,
    rxne: bool,
    txe: bool,
    verr: bool,
    arrlo: bool,
    af: bool,
    ovr: bool,
    pecerr: bool,
    reserved2: u1,
    timeout: bool,
    smbalert: bool
};

pub const I2cStar2 = bitpack struct(u16) {
    msl: bool,
    busy: bool,
    tra: bool,
    reserved: u1,
    gencall: bool,
    smbdefault: bool,
    smbhost: bool,
    dualf: bool,
    pec: u8
};

pub const I2cCkCfgr = bitpack struct(u16) {
    ccr: u12 = 0,
    reserved: u2 = 0,
    duty_16_9: bool = false,
    fast_mode: bool = false
};

pub const I2cCkRtr = bitpack struct(u16) {
    trise: u6 = 2,
    reserved: u10 = 0
};

pub const I2c = extern struct {
    ctlr1: I2cCtlr1,
    reserved0: u16,
    ctlr2: I2cCtlr2,
    reserved1: u16,
    oaddr1:  I2cOaddr1,
    reserved2: u16,
    oaddr2: I2cOaddr2,
    reserved3: u16,
    datar: u16,
    reserved4: u16,
    star1: I2cStar1,
    reserved5: u16,
    star2: I2cStar2,
    reserved6: u16,
    ckcfgr: I2cCkCfgr,
    reserved7: u16,
    rtr: I2cCkRtr,
};

pub fn initMaster(speed: usize) void {
    i2c.ctlr1 = .{};
    var freq = cpu.cpu.pclk1_frequency / 1000000;
    if (freq < 4) {
        freq = 4;
    } else if (freq > 60) {
        freq = 60;
    }
    i2c.ctlr2 = .{.freq = @truncate(freq)};
    if (speed <= 100000) {
        i2c.rtr = .{.trise = @truncate(freq+1)};
        var ccr = cpu.cpu.pclk1_frequency / (speed << 1);
        if (ccr < 4)
            ccr = 4;
        i2c.ckcfgr = .{.ccr = @truncate(ccr)};
    } else {
        var ccr = cpu.cpu.pclk1_frequency / (speed * 3);
        if (ccr == 0)
            ccr = 1;
        i2c.rtr = .{.trise = @truncate(freq * 3 / 10 + 1)};
        i2c.ckcfgr = .{.ccr = @truncate(ccr), .fast_mode = true};
    }
    i2c.ctlr1 = .{.pe = true};
}

fn checkNotBusy() bool {
    return !i2c.star2.busy;
}

fn checkTxe() bool {
    return i2c.star1.txe;
}

fn checkRxne() bool {
    return i2c.star1.rxne;
}

fn checkMasterModeSelect() bool {
    const s1 = i2c.star1;
    const s2 = i2c.star2;
    return s1.sb and s2.busy and s2.msl;
}

fn checkMasterTransmitterModeSelected() bool {
    const s1 = i2c.star1;
    const s2 = i2c.star2;
    return s1.addr and s1.txe and s2.busy and s2.msl and s2.tra;
}

fn checkMasterReceiverModeSelected() bool {
    const s1 = i2c.star1;
    const s2 = i2c.star2;
    return s1.addr and s2.busy and s2.msl;
}

fn checkMasterByteTransmitted() bool {
    const s1 = i2c.star1;
    const s2 = i2c.star2;
    return s1.btf and s1.txe and s2.busy and s2.msl and s2.tra;
}

fn waitEvent(event_fn: *const fn() bool, timeout: usize) bool {
    var t = timeout;
    while (t != 0) {
        if (event_fn())
            break;
        t -= 1;
    }
    return t != 0;
}

fn waitEventOrStop(event_fn: *const fn() bool, timeout: usize) bool {
    var t = timeout;
    while (t != 0) {
        if (event_fn())
            break;
        t -= 1;
    }
    if (t == 0) {
        i2c.ctlr1.stop = true;
    }
    return t != 0;
}

fn sendAddress(address: u10, timeout: usize, transmitter_mode: bool, check_not_busy: bool) I2cError!void {
    if (check_not_busy) {
        // wait until bus is free
        if (!waitEvent(checkNotBusy, timeout))
            return I2cError.TimeoutWaitNotBusy;
    }

    // generating start
    i2c.ctlr1.start = true;


    if (!waitEvent(checkMasterModeSelect, timeout))
        return I2cError.TimeoutWaitMasterModeSelect;

    // sending address
    var addr = address << 1;
    if (!transmitter_mode)
        addr |= 1;
    i2c.datar = addr;

    // waiting until transmitter/receiver flag is set
    if (transmitter_mode) {
        if (!waitEventOrStop(checkMasterTransmitterModeSelected, timeout))
            return I2cError.TimeoutWaitMasterTransmitterModeSelected;
    } else {
        if (!waitEventOrStop(checkMasterReceiverModeSelected, timeout))
            return I2cError.TimeoutWaitMasterReceiverModeSelected;
    }
}

pub fn sendData(data: []const u8, timeout: usize) I2cError!void {
    for (data) |d| {
        if (!waitEventOrStop(checkTxe, timeout))
            return I2cError.TimeoutWaitTxe;
        i2c.datar = d;
        if (!waitEventOrStop(checkMasterByteTransmitted, timeout))
            return I2cError.TimeoutWaitMasterByteTransitted;
    }
}

fn receiveData(data: []u8, timeout: usize) I2cError!void {
    for (0..data.len) |idx| {
        if (idx == data.len - 1)
            i2c.ctlr1.ack = false;
        if (!waitEventOrStop(checkRxne, timeout))
            return I2cError.TimeoutWaitRxne;
        data[idx] = @truncate(i2c.datar);
    }
}

pub inline fn stop() void {
    i2c.ctlr1.stop = true;
}

pub fn write(address: u10, data: []const u8, timeout: usize, stp: bool) I2cError!void {
    try sendAddress(address, timeout, true, true);
    try sendData(data, timeout);
    if (stp) i2c.ctlr1.stop = true;
}

pub fn transfer(address: u10, wdata: []const u8, rdata: []u8, timeout: usize) I2cError!void {
    i2c.ctlr1.ack = true;
    try sendAddress(address, timeout, true, true);
    try sendData(wdata, timeout);
    try sendAddress(address, timeout, false, false);
    try receiveData(rdata, timeout);
    i2c.ctlr1.stop = true;
}

pub fn scan(address: u10, timeout: usize) I2cError!void {
    try sendAddress(address, timeout, true, true);
    i2c.ctlr1.stop = true;
}

pub fn read(address: u10, data: []u8, timeout: usize) I2cError!void {
    i2c.ctlr1.ack = true;
    try sendAddress(address, timeout, false, true);
    try receiveData(data, timeout);
    i2c.ctlr1.stop = true;
}

pub const i2c: *volatile I2c = @ptrFromInt(I2C_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x22, @sizeOf(I2c));
}
