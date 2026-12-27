const USBFS_GLOBAL_BASE = 0x50000000;

pub const UsbfsGlobalGotgcs = bitpack struct(u32) {
    srps: bool = false,
    srpreq: bool = false,
    reserved0: u6 = 0,
    hnps: bool = false,
    hnpreq: bool = false,
    hhnpen: bool = false,
    dhnpen: bool = true,
    reserved1: u4 = 0,
    idps: bool = false,
    di: bool = false,
    asv: bool = false,
    bsv: bool = false,
    reserved2: u12 = 0,
};

pub const UsbfsGlobalGotgintf = bitpack struct(u32) {
    reserved0: u2 = 0,
    sesend: bool = false,
    reserved1: u5 = 0,
    srpend: bool = false,
    hnpend: bool = false,
    reserved2: u7 = 0,
    hnpdet: bool = false,
    adto: bool = false,
    df: bool = false,
    reserved3: u12 = 0,
};

pub const UsbfsGlobalGahbcs = bitpack struct(u32) {
    ginten: bool = false,
    reserved0: u6 = 0,
    txfth: bool = false,
    ptxfth: bool = false,
    reserved1: u23 = 0,
};

pub const UsbfsGlobalGusbcs = bitpack struct(u32) {
    toc: u3 = 0,
    reserved0: u5 = 16,
    srpcen: bool = false,
    hnpcen: bool = true,
    utt: u4 = 2,
    reserved1: u15 = 0,
    fhm: bool = false,
    fdm: bool = false,
    reserved2: u1 = 0,
};

pub const UsbfsGlobalGrstctl = bitpack struct(u32) {
    csrst: bool = false,
    hcsrst: bool = false,
    hfcrst: bool = false,
    reserved0: u1 = 0,
    rxff: bool = false,
    txff: bool = false,
    txfnum: u5 = 0,
    reserved1: u21,
};

pub const UsbfsGlobalGintf = bitpack struct(u32) {
    copm: bool = true,
    mfif: bool = false,
    otgif: bool = false,
    sof: bool = false,
    rxfneif: bool = false,
    nptxfeif: bool = true,
    gnpinak: bool = false,
    gonak: bool = false,
    reserved0: u2 = 0,
    esp: bool = false,
    sp: bool = false,
    rst: bool = false,
    enumf: bool = false,
    isoopdif: bool = false,
    eopfif: bool = false,
    reserved1: u2 = 0,
    iepif: bool = false,
    oepif: bool = false,
    isoincif: bool = false,
    pxncif_isooncif: bool = false,
    reserved2: u2 = 0,
    hpif: bool = false,
    hcif: bool = false,
    ptxfeif: bool = true,
    reserved3: u1 = 0,
    idpsc: bool = false,
    discif: bool = false,
    sesif: bool = false,
    wkupif: bool = false,
};

pub const UsbfsGlobalGinten = bitpack struct(u32) {
    reserved0: u1 = 0,
    mfie: bool = false,
    otgie: bool = false,
    sofie: bool = false,
    rxfneie: bool = false,
    nptxfeie: bool = false,
    gnpinakie: bool = false,
    gonakie: bool = false,
    reserved1: u2 = 0,
    espie: bool = false,
    spie: bool = false,
    rstie: bool = false,
    enumfie: bool = false,
    isoopdie: bool = false,
    eopfie: bool = false,
    reserved2: u2 = 0,
    iepie: bool = false,
    oepie: bool = false,
    isoincie: bool = false,
    pxncie_isooncie: bool = false,
    reserved3: u2 = 0,
    hpie: bool = false,
    hcie: bool = false,
    ptxfeie: bool = false,
    reserved4: u1 = 0,
    idpscie: bool = false,
    discie: bool = false,
    sesie: bool = false,
    wkupie: bool = false,
};

pub const UsbfsGlobalGrstat = bitpack struct(u32) {
    epcnum: u4,
    bcount: u11,
    dpid: u2,
    rpckst: u4,
    reserved0: u11,
};

pub const UsbfsGlobalFlen = bitpack struct(u32) {
    sar: u16,
    fd: u16,
};

pub const UsbfsGlobalHnptfqstat = bitpack struct(u32) {
    nptxfs: u16,
    nptxrqs: u8,
    nptxrqtop: u7,
    reserved0: u1,
};

pub const UsbfsGlobalGccfg = bitpack struct(u32) {
    reserved0: u16 = 0,
    pwron: bool = false,
    reserved1: u1 = 0,
    vbusacen: bool = false,
    vbusbcen: bool = false,
    sofoen: bool = false,
    vbusig: bool = false,
    reserved2: u10 = 0,
};

pub const UsbfsGlobal = extern struct {
    gotgcs: UsbfsGlobalGotgcs,
    gotgintf: UsbfsGlobalGotgintf,
    gahbcs: UsbfsGlobalGahbcs,
    gusbcs: UsbfsGlobalGusbcs,
    grstctl: UsbfsGlobalGrstctl,
    gintf: UsbfsGlobalGintf,
    ginten: UsbfsGlobalGinten,
    grstatr: UsbfsGlobalGrstat,
    grstatp: UsbfsGlobalGrstat,
    grflen: u32,
    diep0flen: UsbfsGlobalFlen,
    hnptfqstat: UsbfsGlobalHnptfqstat,
    reserved3: [2]u32,
    gccfg: UsbfsGlobalGccfg,
    cid: u32,
    reserved4: [48]u32,
    hptflen: UsbfsGlobalFlen,
    diep1tflen: UsbfsGlobalFlen,
    diep2tflen: UsbfsGlobalFlen,
    diep3tflen: UsbfsGlobalFlen,
};

pub const usbfsglobal: *volatile UsbfsGlobal = @ptrFromInt(USBFS_GLOBAL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x110, @sizeOf(UsbfsGlobal));
}
