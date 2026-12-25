const PWR_BASE = 0x58024800;

pub const PwrAls = enum(u2) {
    _1p7v = 0,
    _2p1v = 1,
    _2p5v = 2,
    _2p8v = 3,
};

pub const PwrSvos = enum(u2) {
    scale5 = 1,
    scale4 = 2,
    scale3 = 3,
};

pub const PwrPls = enum(u3) {
    _1p95v = 0,
    _2p1v = 1,
    _2p25v = 2,
    _2p4v = 3,
    _2p55v = 4,
    _2p7v = 5,
    _2p85v = 6,
    pvd_in = 7,
};

pub const PwrCr1 = bitpack struct(u32) {
    lpds: bool = false,
    reserved0: u3 = 0,
    pvde: bool = false,
    pls: PwrPls = ._1p95v,
    dbp: bool = false,
    flps: bool = false,
    reserved1: u4 = 3,
    svos: PwrSvos = .scale3,
    avden: bool = false,
    als: PwrAls = ._1p7v,
    reserved2: u13 = 0x1E00,
};

pub const PwrCsr1 = bitpack struct(u32) {
    reserved0: u4,
    pvdo: bool,
    reserved1: u8,
    actvosrdy: bool,
    actvos: u2,
    avdo: bool,
    reserved2: u15,
};

pub const PwrCr2 = bitpack struct(u32) {
    bren: bool = false,
    reserved0: u3 = 0,
    monen: bool = false,
    reserved1: u11 = 0,
    brrdy: bool = false,
    reserved2: u3 = 0,
    vbatl: bool = false,
    vbath: bool = false,
    templ: bool = false,
    temph: bool = false,
    reserved3: u8 = 0,
};

pub const PwrCr3 = bitpack struct(u32) {
    bypass: bool = false,
    ldoen: bool = true,
    sden: bool = true,
    reserved0: u5 = 0,
    vbe: bool = false,
    vbrs: bool = false,
    reserved1: u14 = 0,
    usb33den: bool = false,
    usbregen: bool = false,
    usb33rdy: bool = false,
    reserved2: u5 = 0,
};

pub const PwrCpucr = bitpack struct(u32) {
    pdds_d1: bool = false,
    pdds_d2: bool = false,
    pdds_d3: bool = false,
    reserved0: u2 = 0,
    stopf: bool = false,
    sbf: bool = false,
    sbf_d1: bool = false,
    sbf_d2: bool = false,
    cssf: bool = false,
    reserved1: u1 = 0,
    run_d3: bool = false,
    reserved2: u20 = 0,
};

pub const PwrD3crVos = enum(u2) {
    scale3 = 1,
    scale2 = 2,
    scale1 = 3,
};

pub const PwrD3cr = bitpack struct(u32) {
    reserved0: u13 = 0,
    vosrdy: bool = false,
    vos: PwrD3crVos = .scale3,
    reserved1: u16 = 0,
};

pub const PwrWkupcr = bitpack struct(u32) {
    wkupc: u6 = 0,
    reserved0: u26 = 0,
};

pub const PwrWkupfr = bitpack struct(u32) {
    wkupf1: bool = false,
    wkupf2: bool = false,
    wkupf3: bool = false,
    wkupf4: bool = false,
    wkupf5: bool = false,
    wkupf6: bool = false,
    reserved0: u26 = 0,
};

pub const PwrWkupPupd = enum(u2) {
    none = 0,
    pull_up = 1,
    pull_down = 2,
};

pub const PwrWkupepr = bitpack struct(u32) {
    wkupen1: bool = false,
    wkupen2: bool = false,
    wkupen3: bool = false,
    wkupen4: bool = false,
    wkupen5: bool = false,
    wkupen6: bool = false,
    reserved0: u2 = 0,
    wkupp1: bool = false,
    wkupp2: bool = false,
    wkupp3: bool = false,
    wkupp4: bool = false,
    wkupp5: bool = false,
    wkupp6: bool = false,
    reserved1: u2 = 0,
    wkuppupd1: PwrWkupPupd = .none,
    wkuppupd2: PwrWkupPupd = .none,
    wkuppupd3: PwrWkupPupd = .none,
    wkuppupd4: PwrWkupPupd = .none,
    wkuppupd5: PwrWkupPupd = .none,
    wkuppupd6: PwrWkupPupd = .none,
    reserved2: u4 = 0,
};

pub const Pwr = extern struct {
    cr1: PwrCr1,
    csr1: PwrCsr1,
    cr2: PwrCr2,
    cr3: PwrCr3,
    cpucr: PwrCpucr,
    reserved0: [4]u8,
    d3cr: PwrD3cr,
    reserved1: [4]u8,
    wkupcr: PwrWkupcr,
    wkupfr: PwrWkupfr,
    wkupepr: PwrWkupepr,
};

pub fn setVos(value: PwrD3crVos) void {
    pwr.d3cr = PwrD3cr{.vos = value};
}

pub fn unlockBackupDomain() void {
    pwr.cr1.dbp = true;
}

pub fn lockBackupDomain() void {
    pwr.cr1.dbp = false;
}

pub const pwr: *volatile Pwr = @ptrFromInt(PWR_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x2C, @sizeOf(Pwr));
}
