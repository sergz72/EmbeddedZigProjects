const std = @import("std");
const pac = @import("pac");

const FCW_BASE = 0x44004000;

const PAGE_SIZE: usize  = 4096;
const ROW_SIZE: usize = 1024;

pub const FcwNvmop = enum(u4) {
    nop = 0,
    program_64bit = 1,
    program_256bit = 2,
    program_row = 3,
    page_erase = 4,
    lower_pfm_erase = 5,
    upper_pfm_erase = 6,
    pfm_erase = 7,
    set_dal = 10
};

pub const FcwCtrla = bitpack struct(u32) {
    nvmop: FcwNvmop = .nop,
    reserved0: u3 = 0,
    prepg: bool = false,
    reserved1: u24 = 0,
};

pub const FcwCtrlb = bitpack struct(u32) {
    sdalcpu0: u2 = 3,
    sdalcpu1: u2 = 3,
    reserved0: u28 = 15,
};

pub const FcwMutex = bitpack struct(u32) {
    lock: bool = false,
    owner: u2 = 0,
    reserved0: u29 = 0,
};

pub const FcwInt = bitpack struct(u32) {
    done: bool = false,
    keyerr: bool = false,
    cfgerr: bool = false,
    fifoerr: bool = false,
    buserr: bool = false,
    wperr: bool = false,
    operr: bool = false,
    secerr: bool = false,
    reserved0: u4 = 0,
    rsterr: bool = false,
    wrerr: bool = false,
    reserved1: u18 = 0,
};

pub const FcwStatus = bitpack struct(u32) {
    busy: bool = false,
    reserved0: u31 = 0,
};

pub const FcwKey = bitpack struct(u32) {
    keyvalue: u8 = 0,
    keycode: u24 = 0,
};

pub const FcwSwap = bitpack struct(u32) {
    bfswap: bool = false,
    bfslock: bool = false,
    reserved0: u6 = 0,
    pfswap: bool = false,
    pfslock: bool = false,
    reserved1: u22 = 0,
};

pub const FcwPwp = bitpack struct(u32) {
    pwpsize: u12 = 0,
    reserved0: u1 = 0,
    pwpmir: bool = false,
    pwplock: bool = false,
    pwpen: bool = false,
    pwpbase: u12 = 0,
    reserved1: u4 = 0,
};

pub const FcwBwp = bitpack struct(u32) {
    bwp: u16 = 65535,
    reserved0: u15 = 0,
    bwplock: bool = false,
};

pub const FcwUowp = bitpack struct(u32) {
    uo1wp: u4 = 15,
    reserved0: u4 = 15,
    uo2wp: u4 = 15,
    reserved1: u4 = 0,
    uo1wprlock: u4 = 0,
    reserved2: u4 = 0,
    uo2wprlock: u4 = 0,
    reserved3: u4 = 0,
};

pub const FcwCwp = bitpack struct(u32) {
    uc1wp: bool = true,
    reserved0: u1 = 1,
    bc1wp: bool = true,
    reserved1: u5 = 5,
    uc2wp: bool = true,
    reserved2: u1 = 1,
    bc2wp: bool = true,
    reserved3: u5 = 0,
    uc1wplock: bool = false,
    reserved4: u1 = 0,
    bc1wplock: bool = false,
    reserved5: u5 = 0,
    uc2wplock: bool = false,
    reserved6: u1 = 0,
    bc2wplock: bool = false,
    reserved7: u5 = 0,
};

pub const FcwError = error {
    Timeout,
    KeyError,
    ConfigError,
    FifoError,
    BusError,
    WriteProtectError,
    OperationError,
    SecurityError,
    ResetError,
    WriteError,
    AddressError
};

pub const Fcw = extern struct {
    ctrla: FcwCtrla,
    ctrlb: FcwCtrlb,
    mutex: FcwMutex,
    intenclr: FcwInt,
    intenset: FcwInt,
    intflag: FcwInt,
    status: FcwStatus,
    key: FcwKey,
    addr: u32,
    srcaddr: u32,
    data: [8]u32,
    swap: FcwSwap,
    pwp: [8]FcwPwp,
    lbwp: FcwBwp,
    ubwp: FcwBwp,
    uowp: FcwUowp,
    cwp: FcwCwp,
};

pub fn pacUnlock() void {
    pac.pac.wrctrl = pac.PacWrctrl{.key = .clr, .perid = .fcw};
}

fn lock() void {
    fcw.key = FcwKey{};
}

fn unlockWrite() void {
    fcw.key = FcwKey{.keycode = 0x91c32c, .keyvalue = 1};
}

fn unlockSwap() void {
    fcw.key = FcwKey{.keycode = 0x91c32c, .keyvalue = 2};
}

fn unlockCfg() void {
    fcw.key = FcwKey{.keycode = 0x91c32c, .keyvalue = 4};
}

fn waitForReady() void {
    while (fcw.status.busy) {
        asm volatile ("nop");
    }
}

fn clearInterruptFlags() void {
    fcw.intflag = FcwInt{
        .buserr = true,
        .cfgerr = true,
        .done = true,
        .fifoerr = true,
        .keyerr = true,
        .operr = true,
        .rsterr = true,
        .secerr = true,
        .wperr = true,
        .wrerr = true
    };
}

fn command(address: usize, op: FcwNvmop) FcwError!void {
    waitForReady();
    unlockWrite();
    defer lock();
    clearInterruptFlags();
    fcw.addr = address;
    fcw.ctrla = FcwCtrla{.nvmop = op};
    waitForReady();
    const flags = fcw.intflag;
    if (flags.wrerr) return FcwError.WriteError;
    if (flags.rsterr) return FcwError.ResetError;
    if (flags.secerr) return FcwError.SecurityError;
    if (flags.operr) return FcwError.OperationError;
    if (flags.wperr) return FcwError.WriteProtectError;
    if (flags.buserr) return FcwError.BusError;
    if (flags.fifoerr) return FcwError.FifoError;
    if (flags.cfgerr) return FcwError.ConfigError;
    if (flags.keyerr) return FcwError.KeyError;
}

pub fn pageErase(address: usize) FcwError!void {
    if (address & (PAGE_SIZE-1) != 0) {
        return FcwError.AddressError;
    }
    try command(address, .page_erase);
}

pub fn write(address: usize, data: []const u8) FcwError!void {
    if (address & 0x1F != 0) {
        return FcwError.AddressError;
    }

    if (data.len == 0) {
        return;
    }

    var l = data.len;
    var idx: usize = 0;
    var a = address;
    while (l >= 32) {
        for (0..8) |i| {
            const d: u32 = std.mem.readInt(u32, data[idx..][0..4], .little);
            fcw.data[i] = d;
            idx += 4;
        }
        try command(a, .program_256bit);
        l -= 32;
        a += 32;
    }
    while (l >= 8) {
        const d1: u32 = std.mem.readInt(u32, data[idx..][0..4], .little);
        fcw.data[0] = d1;
        idx += 4;
        const d2: u32 = std.mem.readInt(u32, data[idx..][0..4], .little);
        fcw.data[1] = d2;
        idx += 4;
        try command(a, .program_64bit);
        l -= 8;
        a += 8;
    }
    if (l != 0) {
        var v: [8]u8 = .{0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};
        @memcpy(v[0..l], data[idx..]);
        const d1 = std.mem.readInt(u32, v[0..4], .little);
        fcw.data[0] = d1;
        const d2 = std.mem.readInt(u32, v[4..8], .little);
        fcw.data[1] = d2;
        try command(a, .program_64bit);
    }
}

pub const fcw: *volatile Fcw = @ptrFromInt(FCW_BASE);

test "sizeof test" {
    try std.testing.expectEqual(0x7C, @sizeOf(Fcw));
}
