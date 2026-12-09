const cpu = @import("cpu");

const SCI0_BASE = 0x40070000;
const SCI1_BASE = 0x40070020;
const SCI2_BASE = 0x40070040;
const SCI9_BASE = 0x40070120;

pub const SciDiv = enum(u2) {
    div1 = 0,
    div4 = 1,
    div16 = 2,
    div64 = 3,
};

pub const SciSmr = bitpack struct(u8) {
    cks: SciDiv = .div1,
    mp: bool = false,
    stop: bool = false,
    pm: bool = false,
    pe: bool = false,
    chr: bool = false,
    cm: bool = false,
};

pub const Sci0SmrSmci = bitpack struct(u8) {
    cks: SciDiv = .div1,
    bcp: u2 = 0,
    pm: bool = false,
    pe: bool = false,
    blk: bool = false,
    gm: bool = false,
};

pub const SciScr = bitpack struct(u8) {
    cke: u2 = 0,
    teie: bool = false,
    mpie: bool = false,
    re: bool = false,
    te: bool = false,
    rie: bool = false,
    tie: bool = false,
};

pub const SciSsr = bitpack struct(u8) {
    mpbt_dr: bool = false,
    mpb: bool = false,
    tend: bool = true,
    per: bool = false,
    fer_ers: bool = false,
    orer: bool = false,
    rdrf: bool = false,
    tdre: bool = true,
};

pub const SciScmr = bitpack struct(u8) {
    smif: bool = false,
    reserved: u1 = 1,
    sinv: bool = false,
    sdir: bool = false,
    chr1: bool = true,
    reserved2: u2 = 3,
    bcp2: bool = true,
};

pub const SciSemr = bitpack struct(u8) {
    reserved: u2 = 0,
    brme: bool = false,
    abcse: bool = false,
    abcs: bool = false,
    nfen: bool = false,
    bgdm: bool = false,
    rxdesel: bool = false,
};

pub const SciSnfr = enum(u8) {
    div1 = 0,
    div2 = 2,
    div4 = 3,
    div8 = 4
};

pub const SciSimr1 = bitpack struct(u8) {
    iicm: bool = false,
    reserved: u2 = 0,
    iicdl: u5 = 0
};

pub const SciSimr2 = bitpack struct(u8) {
    iicintm: bool = false,
    iiccsc: bool = false,
    reserved: u3 = 0,
    iicackt: bool = false,
    reserved2: u2 = 0,
};

pub const SciIics = enum(u2) {
    out = 0,
    start_restart_stop = 1,
    low = 2,
    hiz = 3,
};

pub const SciSimr3 = bitpack struct(u8) {
    iicstareq: bool = false,
    iicrstareq: bool = false,
    iicstpreq: bool = false,
    iicstif: bool = false,
    iicsdas: SciIics = .out,
    iicscls: SciIics = .out,
};

pub const SciSisr = bitpack struct(u8) {
    iicackr: bool,
    reserved: u7,
};

pub const SciSpmr = bitpack struct(u8) {
    sse: bool = false,
    ctse: bool = false,
    mss: bool = false,
    reserved: u1 = 0,
    mff: bool = false,
    reserved2: u1 = 0,
    ckpol: bool = false,
    ckph: bool = false,
};

pub const SciFtdrhl = bitpack struct(u16) {
    tdat: u9 = 511,
    mpbt: bool = true,
    reserved: u6 = 63,
};

pub const SciFrdrhl = bitpack struct(u16) {
    rdat: u9,
    mpb: bool,
    dr: bool,
    per: bool,
    fer: bool,
    orer: bool,
    rdf: bool,
    reserved: bool,
};

pub const SciDccr = bitpack struct(u8) {
    dcmf: bool = false,
    reserved: u2 = 0,
    dper: bool = false,
    dfer: bool = false,
    reserved2: u1 = 0,
    idsel: bool = true,
    dcme: bool = false,
};

pub const SciFcr = bitpack struct(u16) {
    fm: bool = false,
    rfrst: bool = false,
    tfrst: bool = false,
    dres: bool = false,
    ttrg: u4 = 0,
    rtrg: u4 = 8,
    rstrg: u4 = 0x0F,
};

pub const SciFdr = bitpack struct(u16) {
    r: u5,
    reserved: u3,
    t: u5,
    reserved2: u3,
};

pub const SciLsr = bitpack struct(u16) {
    orer: bool,
    reserved: u1,
    fnum: u5,
    reserved2: u1,
    pnum: u5,
    reserved3: u3,
};

pub const SciSptr = bitpack struct(u8) {
    rxdmon: bool = true,
    spb2dt: bool = true,
    spb2io: bool = false,
    reserved: u5 = 0,
};

pub const SciTdrhl = extern union {
    d8: u8,
    d16: u16,
    ftdrhl: SciFtdrhl,
};

pub const SciRdrhl = extern union {
    d8: u8,
    d16: u16,
    rdrhl: SciFrdrhl,
};

pub const Sci = extern struct {
    smr: SciSmr,
    brr: u8,
    scr: SciScr,
    tdr: u8,
    ssr: SciSsr,
    rdr: u8,
    scmr: SciScmr,
    semr: SciSemr,
    snfr: SciSnfr,
    simr1: SciSimr1,
    simr2: SciSimr2,
    simr3: SciSimr3,
    sisr: SciSisr,
    spmr: SciSpmr,
    tdrhl: SciTdrhl,
    rdrhl: SciRdrhl,
    mddr: u8,
    dccr: SciDccr,
    fcr: SciFcr,
    fdr: SciFdr,
    lsr: SciLsr,
    cdr: u16,
    sptr: SciSptr,
    reserved: [3]u8,

    pub fn init(self: *volatile Sci, baud_rate: usize) void {
        _ = baud_rate;
        //const divider = cpu.clock_freq / baud_rate / 64;
        self.brr = 12; // 115200 baud rate, 8 MHz clock
        //self.mddr = 236; // 115200 baud rate, 8 MHz clock
        //self.semr = SciSemr{.brme = true};
        //self.brr = @truncate(divider);
        self.scr = SciScr{.rie = true, .re = true, .te = true};
    }

    pub fn write(self: *volatile Sci, byte: u8) void {
        while (!self.ssr.tdre) {
            asm volatile ("nop");
        }
        self.tdr = byte;
    }

    pub inline fn enableTie(self: *volatile Sci, enable: bool) void {
        self.scr.tie = enable;
    }
};

pub const sci0: *volatile Sci = @ptrFromInt(SCI0_BASE);
pub const sci1: *volatile Sci = @ptrFromInt(SCI1_BASE);
pub const sci2: *volatile Sci = @ptrFromInt(SCI2_BASE);
pub const sci9: *volatile Sci = @ptrFromInt(SCI9_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x20, @sizeOf(Sci));
}
