const mstp = @import("mstp");
const icu = @import("icu");
const nvic = @import("nvic");

const USBFS_BASE = 0x40090000;

pub const UsbfsSyscfg = bitpack struct(u16) {
    usbe: bool = false,
    reserved0: u2 = 0,
    dmrpu: bool = false,
    dprpu: bool = false,
    drpd: bool = false,
    dcfm: bool = false,
    reserved: u1 = 0,
    cnen: bool = false,
    reserved2: u1 = 0,
    scke: bool = false,
    reserved3: u5 = 0,
};

pub const UsbfsSyssts0 = bitpack struct(u16) {
    lnst: u2 = 0,
    idmon: bool,
    reserved: u3,
    htact: bool,
    reserved2: u7,
    ovcmon: u2,
};

pub const UsbfsRhstDevice = enum(u3) {
    speed_indeterminate = 0,
    bus_reset_low_speed = 1,
    bus_reset_full_speed = 2
};

pub const UsbfsDvstctr0 = bitpack struct(u16) {
    rhst: UsbfsRhstDevice = .speed_indeterminate,
    reserved: u1 = 0,
    uact: bool = false,
    resum: bool = false,
    usbrst: bool = false,
    rwupe: bool = false,
    wkup: bool = false,
    vbusen: bool = false,
    exicen: bool = false,
    hnpbtoa: bool = false,
    reserved2: u4 = 0,
};

pub const UsbfsFifosel = bitpack struct(u16) {
    curpipe: u4 = 0,
    reserved: u1 = 0,
    isel: bool = false,
    reserved2: u2 = 0,
    bigend: bool = false,
    reserved3: u1 = 0,
    mbw: bool = false,
    reserved4: u1 = 0,
    dreqe: bool = false,
    dclrm: bool = false,
    rew: bool = false,
    rcnt: bool = false,
};

pub const UsbfsFifoctr = bitpack struct(u16) {
    dtln: u9 = 0,
    reserved: u4 = 0,
    frdy: bool = false,
    bclr: bool = false,
    bval: bool = false,
};

pub const UsbfsIntenb0 = bitpack struct(u16) {
    reserved: u8 = 0,
    brdye: bool = false,
    nrdye: bool = false,
    bempe: bool = false,
    ctre: bool = false,
    dvse: bool = false,
    sofe: bool = false,
    rsme: bool = false,
    vbse: bool = false,
};

pub const UsbfsIntenb1 = bitpack struct(u16) {
    pddetinte0: bool = false,
    reserved: u3 = 0,
    sacke: bool = false,
    signe: bool = false,
    eoferre: bool = false,
    reserved3: u4 = 0,
    attche: bool = false,
    dtche: bool = false,
    reserved2: u1 = 0,
    bchge: bool = false,
    ovrcre: bool = false,
};

pub const UsbfsSofcfg = bitpack struct(u16) {
    reserved: u4 = 0,
    edgests: bool = false,
    reserved4: u1 = 0,
    brdym: bool = false,
    reserved2: u1 = 0,
    trnensel: bool = false,
    reserved3: u7 = 0,
};

pub const UsbfsCtsq = enum(u3) {
    idle_or_setup = 0,
    control_read_data = 1,
    control_read_status = 2,
    control_write_data = 3,
    control_write_status = 4,
    control_write_nodata_status = 5,
    control_transfer_error = 6,
};

pub const UsbfsDvsq = enum(u2) {
    powered = 0,
    default = 1,
    address = 2,
    configured = 3,
};

pub const UsbfsIntsts0 = bitpack struct(u16) {
    ctsq: UsbfsCtsq = .idle_or_setup,
    valid: bool = false,
    dvsq: UsbfsDvsq = .powered,
    suspended: bool = false,
    vbsts: bool = false,
    brdy: bool = false,
    nrdy: bool = false,
    bemp: bool = false,
    ctrt: bool = false,
    dvst: bool = false,
    sofr: bool = false,
    resm: bool = false,
    vbint: bool = false,
};

pub const UsbfsIntsts1 = bitpack struct(u16) {
    pddetint0: bool = false,
    reserved: u3 = 0,
    sack: bool = false,
    sign: bool = false,
    eoferr: bool = false,
    reserved2: u4 = 0,
    attch: bool = false,
    dtch: bool = false,
    reserved3: u1 = 0,
    bchg: bool = false,
    ovrcr: bool = false,
};

pub const UsbfsFrmnum = bitpack struct(u16) {
    frnm: u11 = 0,
    reserved: u3 = 0,
    crce: bool = false,
    ovrn: bool = false,
};

pub const UsbfsUsbreq = bitpack struct(u16) {
    bmrequesttype: u8 = 0,
    brequest: u8 = 0,
};

pub const UsbfsDcpcfg = bitpack struct(u16) {
    reserved: u4 = 0,
    dir: bool = false,
    reserved3: u2 = 0,
    shtnak: bool = false,
    reserved2: u8 = 0,
};

pub const UsbfsMxps = enum(u7) {
    _8 = 8,
    _16 = 16,
    _24 = 24,
    _32 = 32,
    _40 = 40,
    _48 = 48,
    _56 = 56,
    _64 = 64,
    _72 = 72,
    _80 = 80,
    _88 = 88,
    _96 = 96,
    _104 = 104,
    _112 = 112,
    _120 = 120
};

pub const UsbfsDcpmaxp = bitpack struct(u16) {
    mxps: UsbfsMxps = ._64,
    reserved: u5 = 0,
    devsel: u4 = 0,
};

pub const UsbfsPid = enum(u2) {
    nak = 0,
    buf = 1,
    stall = 2,
};

pub const UsbfsDcpctr = bitpack struct(u16) {
    pid: UsbfsPid = .nak,
    ccpl: bool = false,
    reserved: u2 = 0,
    pbusy: bool = false,
    sqmon: bool = true,
    sqset: bool = false,
    sqclr: bool = false,
    reserved2: u2 = 0,
    sureqclr: bool = false,
    reserved3: u2 = 0,
    sureq: bool = false,
    bsts: bool = false,
};

pub const UsbfsType = enum(u2) {
    disabled = 0,
    bulk = 1,
    interrupt = 2,
    isochronous = 3,
};

pub const UsbfsPipecfg = bitpack struct(u16) {
    epnum: u4 = 0,
    dir: bool = false,
    reserved: u2 = 0,
    shtnak: bool = false,
    reserved2: u1 = 0,
    dblb: bool = false,
    bfre: bool = false,
    reserved3: u3 = 0,
    type: UsbfsType = .disabled,
};

pub const UsbfsPipemaxp = bitpack struct(u16) {
    mxps: u9 = 0,
    reserved: u3 = 0,
    devsel: u4 = 0,
};

pub const UsbfsPipeperi = bitpack struct(u16) {
    iitv: u3 = 0,
    reserved: u9 = 0,
    ifis: bool = false,
    reserved2: u3 = 0,
};

pub const UsbfsPipeSctr = bitpack struct(u16) {
    pid: UsbfsPid = .nak,
    reserved: u3 = 0,
    pbusy: bool = false,
    sqmon: bool = false,
    sqset: bool = false,
    sqclr: bool = false,
    aclrm: bool = false,
    atrepm: bool = false,
    reserved2: u3 = 0,
    inbufm: bool = false,
    bsts: bool = false,
};

pub const UsbfsPipeStre = bitpack struct(u16) {
    reserved: u8 = 0,
    trclr: bool = false,
    trenb: bool = false,
    reserved2: u6 = 0,
};

pub const UsbfsUsbbcctrl0 = bitpack struct(u16) {
    rpdme0: bool = false,
    idpsrce0: bool = false,
    idmsinke0: bool = false,
    vdpsrce0: bool = false,
    idpsinke0: bool = false,
    vdmsrce0: bool = false,
    reserved: u1 = 0,
    batchge0: bool = false,
    chgdetsts0: bool = false,
    pddetsts0: bool = false,
    reserved2: u6 = 0,
};

pub const UsbfsUsbmc = bitpack struct(u16) {
    vddusbe: bool = false,
    reserved: u1 = 1,
    reserved3: u5 = 0,
    vdcen: bool = false,
    reserved2: u8 = 0,
};

pub const UsbfsUsbspd = enum(u2) {
    not_used = 0,
    low_speed = 1,
    full_speed = 2,
};

pub const UsbfsDevadd = bitpack struct(u16) {
    reserved: u6 = 0,
    usbspd: UsbfsUsbspd = .not_used,
    reserved2: u8 = 0,
};

pub const UsbfsPipeS = extern struct {
    stre: UsbfsPipeStre,
    strn: u16,
};

pub const UsbfsFifo = extern union {
    d16: u16,
    d8: u8
};

pub const Usbfs = extern struct {
    syscfg: UsbfsSyscfg,
    reserved0: u16,
    syssts0: UsbfsSyssts0,
    reserved1: u16,
    dvstctr0: UsbfsDvstctr0,
    reserved2: [5]u16,
    cfifo: UsbfsFifo,
    reserved4: u16,
    d0fifo: UsbfsFifo,
    reserved6: u16,
    d1fifo: UsbfsFifo,
    reserved8: u16,
    cfifosel: UsbfsFifosel,
    cfifoctr: UsbfsFifoctr,
    reserved9: [2]u16,
    d0fifosel: UsbfsFifosel,
    d0fifoctr: UsbfsFifoctr,
    d1fifosel: UsbfsFifosel,
    d1fifoctr: UsbfsFifoctr,
    intenb0: UsbfsIntenb0,
    intenb1: UsbfsIntenb1,
    reserved10: u16,
    brdyenb: u16,
    nrdyenb: u16,
    bempenb: u16,
    sofcfg: UsbfsSofcfg,
    reserved11: u16,
    intsts0: UsbfsIntsts0,
    intsts1: UsbfsIntsts1,
    reserved12: u16,
    brdysts: u16,
    nrdysts: u16,
    bempsts: u16,
    frmnum: UsbfsFrmnum,
    reserved13: [3]u16,
    usbreq: UsbfsUsbreq,
    usbval: u16,
    usbindx: u16,
    usbleng: u16,
    dcpcfg: UsbfsDcpcfg,
    dcpmaxp: UsbfsDcpmaxp,
    dcpctr: UsbfsDcpctr,
    reserved14: u16,
    pipesel: u16,
    reserved15: u16,
    pipecfg: UsbfsPipecfg,
    reserved16: u16,
    pipemaxp: UsbfsPipemaxp,
    pipeperi: UsbfsPipeperi,
    pipe_sctr: [9]UsbfsPipeSctr,
    reserved18: [7]u16,
    pipe_s: [5]UsbfsPipeS,
    reserved19: [6]u16,
    usbbcctrl0: UsbfsUsbbcctrl0,
    reserved20: [13]u16,
    usbmc: UsbfsUsbmc,
    reserved21: u16,
    devadd: [6]UsbfsDevadd,
};

pub fn preInit() void {
    mstp.mstp.mstpcrb.usbfs = false; // Clear the module stop bit for USBFS
    usbfs.syscfg = UsbfsSyscfg{.scke = true};
    while (!usbfs.syscfg.scke) {
        asm volatile ("nop");
    }
    usbfs.syscfg = UsbfsSyscfg{.scke = true, .usbe = true};
    usbfs.dcpmaxp = UsbfsDcpmaxp{.mps = 64}; // Set the maximum packet size for the DCP
    usbfs.intsts0 = UsbfsIntsts0{}; // Clear any pending interrupts
    enableEndpoint(0, true, true);
    ep0Reset();
}

pub fn init(handler: *const fn() callconv(.c) void) u8 {
    usbfs.intenb0 = UsbfsIntenb0{.dvse = true, .ctre = true, .brdye = true, .bempe = true};
    usbfs.syscfg = UsbfsSyscfg{.scke = true, .usbe = true, .dprpu = true};
    return icu.registerInterrupt(.USBFS, handler);
}

pub fn ep0Reset() void {
    //self.epReset(0, .valid, .nak, .control);
}

pub fn enableEndpoint(ep_no: u3, rx_enable: bool, tx_enable: bool) void {
    //todo
}

pub const usbfs: *volatile Usbfs = @ptrFromInt(USBFS_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xDC, @sizeOf(Usbfs));
}
