const USART0_BASE = 0x40004800;
const UART1_BASE = 0x40004400;
const UART2_BASE = 0x40011000;

pub const UsartCtl0 = bitpack struct(u32) {
    uen: bool = false,
    uesm: bool = false,
    ren: bool = false,
    ten: bool = false,
    idleie: bool = false,
    rbneie: bool = false,
    tcie: bool = false,
    tbeie: bool = false,
    perrie: bool = false,
    pm: bool = false,
    pcen: bool = false,
    wm: bool = false,
    wl: bool = false,
    men: bool = false,
    amie: bool = false,
    ovsmod: bool = false,
    ded: u5 = 0,
    dea: u5 = 0,
    rtie: bool = false,
    ebie: bool = false,
    reserved0: u4 = 0,
};

pub const UsartCtl1 = bitpack struct(u32) {
    reserved0: u4 = 0,
    addm: bool = false,
    lblen: bool = false,
    lbdie: bool = false,
    reserved1: u1 = 0,
    clen: bool = false,
    cph: bool = false,
    cpl: bool = false,
    cken: bool = false,
    stb: u2 = 0,
    lmen: bool = false,
    strp: bool = false,
    rinv: bool = false,
    tinv: bool = false,
    dinv: bool = false,
    msbf: bool = false,
    reserved2: u3 = 0,
    rten: bool = false,
    addr: u8 = 0,
};

pub const UsartCtl2 = bitpack struct(u32) {
    errie: bool = false,
    iren: bool = false,
    irlp: bool = false,
    hden: bool = false,
    nken: bool = false,
    scen: bool = false,
    denr: bool = false,
    dent: bool = false,
    rtsen: bool = false,
    ctsen: bool = false,
    ctsie: bool = false,
    osb: bool = false,
    ovrd: bool = false,
    ddre: bool = false,
    dem: bool = false,
    dep: bool = false,
    reserved0: u1 = 0,
    scrtnum: u3 = 0,
    wum: u2 = 0,
    wuie: bool = false,
    reserved1: u9 = 0,
};

pub const UsartGp = bitpack struct(u32) {
    psc: u8 = 0,
    guat: u8 = 0,
    reserved0: u16 = 0,
};

pub const UsartRt = bitpack struct(u32) {
    rt: u24 = 0,
    bl: u8 = 0,
};

pub const UsartCmd = bitpack struct(u32) {
    reserved0: u1 = 0,
    sbkcmd: bool = false,
    mmcmd: bool = false,
    rxfcmd: bool = false,
    txfcmd: bool = false,
    reserved1: u27 = 0,
};

pub const UsartStat = bitpack struct(u32) {
    perr: bool = false,
    ferr: bool = false,
    nerr: bool = false,
    orerr: bool = false,
    idlef: bool = false,
    rbne: bool = false,
    tc: bool = true,
    tbe: bool = true,
    lbdf: bool = false,
    ctsf: bool = false,
    cts: bool = false,
    rtf: bool = false,
    ebf: bool = false,
    reserved0: u3 = 0,
    bsy: bool = false,
    amf: bool = false,
    sbf: bool = false,
    rwu: bool = false,
    wuf: bool = false,
    tea: bool = false,
    rea: bool = false,
    reserved1: u9 = 0,
};

pub const UsartIntc = bitpack struct(u32) {
    pec: bool = false,
    fec: bool = false,
    nec: bool = false,
    orec: bool = false,
    idlec: bool = false,
    reserved0: u1 = 0,
    tcc: bool = false,
    reserved1: u1 = 0,
    lbdc: bool = false,
    ctsc: bool = false,
    reserved2: u1 = 0,
    rtc: bool = false,
    ebc: bool = false,
    reserved3: u4 = 0,
    amc: bool = false,
    reserved4: u2 = 0,
    wuc: bool = false,
    reserved5: u11 = 0,
};

pub const UsartChc = bitpack struct(u32) {
    hcm: bool = false,
    reserved0: u7 = 0,
    eperr: bool = false,
    reserved1: u23 = 0,
};

pub const UsartRfcs = bitpack struct(u32) {
    elnack: bool = false,
    reserved0: u7 = 4,
    rfen: bool = false,
    rffie: bool = false,
    rfe: bool = true,
    rff: bool = false,
    rfcnt: u3 = 0,
    rffint: bool = false,
    reserved1: u16 = 0,
};

pub const UsartDr = extern union {
    b: u8,
    w: u32,
};

pub const Usart = extern struct {
    ctl0: UsartCtl0,
    ctl1: UsartCtl1,
    ctl2: UsartCtl2,
    baud: u32,
    gp: UsartGp,
    rt: UsartRt,
    cmd: UsartCmd,
    stat: UsartStat,
    intc: UsartIntc,
    rdata: UsartDr,
    tdata: UsartDr,
    reserved0: [37]u32,
    chc: UsartChc,
    reserved1: [3]u32,
    rfcs: UsartRfcs,

    pub fn init(self: *volatile Usart, baud_rate: u32, apbclock: u32) void {
        self.baud = apbclock / baud_rate;
        self.ctl0 = UsartCtl0{.ten = true, .ren = true, .uen = true, .rbneie = true};
    }

    pub fn write(self: *volatile Usart, byte: u8) void {
        while (!self.stat.tbe) {
            asm volatile ("nop");
        }
        self.tdata.b = byte;
    }
};

pub const usart0: *volatile Usart = @ptrFromInt(USART0_BASE);
pub const uart1: *volatile Usart = @ptrFromInt(UART1_BASE);
pub const uart2: *volatile Usart = @ptrFromInt(UART2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD4, @sizeOf(Usart));
}
