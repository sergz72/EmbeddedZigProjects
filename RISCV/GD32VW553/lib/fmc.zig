const std = @import("std");

const FMC_BASE = 0x40022000;

const FLASH_UNLOCK_KEY1 = 0x45670123;
const FLASH_UNLOCK_KEY2 = 0xCDEF89AB;

const ERASE_TIMEOUT = 0x40000000; // internal flash erase operation timeout
const PROGRAMMING_TIMEOUT = 0x00100000; // internal flash program operation timeout
const OPERATION_TIMEOUT = 0x10000000; // flash common operation timeout

pub const FmcStat = bitpack struct(u32) {
    busy: bool = false,
    reserved0: u3 = 0,
    wperr: bool = false,
    endf: bool = false,
    reserved1: u26 = 0,
};

pub const FmcCtl = bitpack struct(u32) {
    pg: bool = false,
    per: bool = false,
    mer: bool = false,
    wtpg: bool = false,
    reserved0: u2 = 2,
    start: bool = false,
    lk: bool = true,
    reserved1: u1 = 0,
    obwen: bool = false,
    errie: bool = false,
    reserved2: u1 = 0,
    endie: bool = false,
    reserved3: u1 = 0,
    obstart: bool = false,
    obrld: bool = false,
    reserved4: u16 = 0,
};

pub const FmcObstat = bitpack struct(u32) {
    reserved0: u1 = 0,
    spc: bool = false,
    wp: bool = false,
    reserved1: u29 = 0,
};

pub const FmcObr = bitpack struct(u32) {
    spc: u8 = 0,
    reserved0: u1 = 0,
    nwdg_hw: bool = false,
    nrst_stdby: bool = false,
    nrst_stop: bool = false,
    sram1_rst: bool = false,
    reserved1: u19 = 0,
};

pub const FmcPage = bitpack struct(u32) {
    spage: u10 = 0,
    reserved0: u6 = 0,
    epage: u10 = 0,
    reserved1: u6 = 0,
};

pub const FmcOfrg = bitpack struct(u32) {
    of_spage: u13 = 8191,
    reserved0: u3 = 0,
    of_epage: u13 = 0,
    reserved1: u3 = 0,
};

pub const FmcOfvr = bitpack struct(u32) {
    of_value: u13 = 0,
    reserved0: u19 = 0,
};

pub const FmcRft0 = bitpack struct(u32) {
    pabiast0: u4 = 0,
    pabiast1: u4 = 0,
    thecal: u8 = 0,
    wifitxcal: u8 = 0,
    bletxcal: u8 = 0,
};

pub const FmcRft1 = bitpack struct(u32) {
    wifirxgcal: u4 = 0,
    efuseid: u4 = 0,
    reserved0: u24 = 0,
};

pub const FmcError = error {
    Timeout,
    ProgramError,
    ProgramAlignmentError,
    ProtectionError,
    InvalidAddress
};

pub const Fmc = extern struct {
    reserved0: u32,
    key: u32,
    obkey: u32,
    stat: FmcStat,
    ctl: FmcCtl,
    addr: u32,
    reserved1: u32,
    obstat: FmcObstat,
    reserved2: [8]u32,
    obr: FmcObr,
    obuser: u32,
    obwrp0: FmcPage,
    obwrp1: FmcPage,
    reserved3: [8]u32,
    nodec0: FmcPage,
    nodec1: FmcPage,
    nodec2: FmcPage,
    nodec3: FmcPage,
    ofrg: FmcOfrg,
    ofvr: FmcOfvr,
    reserved4: [30]u32,
    pid0: u32,
    pid1: u32,
    rft0: FmcRft0,
    rft1: FmcRft1,
    reserved5: [60]u32,
    wft: [16]u32,
};

pub fn flashUnlock() void {
    fmc.key = FLASH_UNLOCK_KEY1;
    fmc.key = FLASH_UNLOCK_KEY2;
}

pub fn flashLock() void {
    fmc.ctl.lk = true;
}

pub fn wait(timeout: usize) FmcError!void {
    for (0..timeout) |_| {
        const sts = fmc.stat;
        if (sts.pgerr) {
            return FmcError.ProgramError;
        }
        if (sts.pgaerr) {
            return FmcError.ProgramAlignmentError;
        }
        if (sts.wperr) {
            return FmcError.ProtectionError;
        }
        if (!sts.busy) {
            return;
        }
    }
    return FmcError.Timeout;
}

pub fn pageErase(address: usize) FmcError!void {
    fmc.ctl.per = true;
    fmc.addr = address;
    fmc.ctl.start = true;
    defer fmc.ctl.per = false;
    try wait(ERASE_TIMEOUT);
}

pub fn wordProgram(address: usize, data: u32) FmcError!void {
    if (address & 3 != 0) {
        return FmcError.InvalidAddress;
    }
    fmc.ctl.pg = true;
    const p: *u32 = @ptrFromInt(address);
    p.* = data;
    defer fmc.ctl.pg = false;
    try wait(PROGRAMMING_TIMEOUT);
}

pub fn write32(address: usize, data: []u32) FmcError!void {
    var a = address;
    for (data) |word| {
        try wordProgram(a, word);
        a += 4;
    }
}

pub fn write(address: usize, data: []const u8) FmcError!void {
    var a = address;
    var l = data.len;
    var idx: usize = 0;
    while (l >= 4) {
        const word = std.mem.readInt(u32, data[idx..][0..4], .little);
        try wordProgram(a, word);
        a += 4;
        idx += 4;
        l -= 4;
    }
    if (l != 0) {
        var v: [4]u8 = .{0xFF, 0xFF, 0xFF, 0xFF};
        @memcpy(v[0..l], data[idx..]);
        const d = std.mem.readInt(u32, &v, .little);
        try wordProgram(a, d);
    }
}

pub const fmc: *volatile Fmc = @ptrFromInt(FMC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x240, @sizeOf(Fmc));
}
