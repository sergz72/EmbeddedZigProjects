const USART0_BASE = 0x40013800;
const USART1_BASE = 0x40004400;
const USART2_BASE = 0x40004800;

pub const UsartStat0 = bitpack struct(u32) {
    perr: bool,
    ferr: bool,
    nerr: bool,
    orerr: bool,
    idlef: bool,
    rbne: bool,
    tc: bool,
    tbe: bool,
    lbdf: bool,
    ctsf: bool,
    reserved0: u22,
};

pub const UsartCtl0 = bitpack struct(u32) {
    sbkcmd: bool = false,
    rwu: bool = false,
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
    uen: bool = false,
    reserved0: u18 = 0,
};

pub const UsartCtl1 = bitpack struct(u32) {
    addr: u4 = 0,
    reserved0: u1 = 0,
    lblen: bool = false,
    lbdie: bool = false,
    reserved1: u1 = 0,
    clen: bool = false,
    cph: bool = false,
    cpl: bool = false,
    cken: bool = false,
    stb: u2 = 0,
    lmen: bool = false,
    reserved2: u17 = 0,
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
    reserved0: u21 = 0,
};

pub const UsartGp = bitpack struct(u32) {
    psc: u8 = 0,
    guat: u8 = 0,
    reserved0: u16 = 0,
};

pub const UsartCtl3 = bitpack struct(u32) {
    rten: bool = false,
    scrtnum: u3 = 0,
    rtie: bool = false,
    ebie: bool = false,
    reserved0: u2 = 0,
    rinv: bool = false,
    tinv: bool = false,
    dinv: bool = false,
    msbf: bool = false,
    reserved1: u20 = 0,
};

pub const UsartRt = bitpack struct(u32) {
    rt: u24 = 0,
    bl: u8 = 0,
};

pub const UsartStat1 = bitpack struct(u32) {
    reserved0: u11 = 192,
    rtf: bool = false,
    ebf: bool = false,
    reserved1: u3 = 0,
    bsy: bool = false,
    reserved2: u15 = 0,
};

const UsartData = extern union {
    b: u8,
    h: u16,
    w: u32
};

pub const Usart = extern struct {
    stat0: UsartStat0,
    data: UsartData,
    baud: u32,
    ctl0: UsartCtl0,
    ctl1: UsartCtl1,
    ctl2: UsartCtl2,
    gp: UsartGp,
    reserved1: [25]u32,
    ctl3: UsartCtl3,
    rt: UsartRt,
    stat1: UsartStat1,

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
pub const usart1: *volatile Usart = @ptrFromInt(USART1_BASE);
pub const usart2: *volatile Usart = @ptrFromInt(USART2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x8C, @sizeOf(Usart));
}
