const FCW_BASE = 0x44004000;

pub const FcwNvmop = enum(u4) {
    nop = 0,
    program_dword = 1,
    program_qword = 2,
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
    ProgramError,
    LockError,
    NvmeError,
    AddressError,
    EccDoubleError,
    SeesOverflow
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

pub fn blockErase(address: usize) FcwError!void {
    _ = address;
}

pub fn writePage(address: usize, data: []const u8) FcwError!void {
    _ = address;
    _ = data;
}

pub const fcw: *volatile Fcw = @ptrFromInt(FCW_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x7C, @sizeOf(Fcw));
}
