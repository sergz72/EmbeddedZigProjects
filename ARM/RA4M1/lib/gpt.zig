const GPT_BASE: usize = 0x40078000;
const GPT_OPS_BASE: usize = 0x40078FF0;

pub const GptWp = bitpack struct(u32) {
    wp: bool = false,
    reserved: u7 = 0,
    prkey: u8 = 0xA5,
    reserved2: u16 = 0
};

pub const GptDuty = enum(u2) {
    from_compare_match = 0,
    _0 = 2,
    _100 = 3
};

pub const GptUddtyc = bitpack struct(u32) {
    ud: bool = true,
    udf: bool = false,
    reserved: u14 = 0,
    oadty: GptDuty = .from_compare_match,
    oadtyf: bool = false,
    oadtyr: bool = false,
    reserved2: u4 = 0,
    obdty: GptDuty = .from_compare_match,
    obdtyf: bool = false,
    obdtyr: bool = false,
    reserved3: u4 = 0
};

pub const GptTpcs = enum(u3) {
    div1 = 0,
    div4 = 1,
    div16 = 2,
    div64 = 3,
    div256 = 4,
    div1024 = 5
};

pub const GptMode = enum(u3) {
    saw_wave_pwm = 0,
    saw_wave_one_shot = 1,
    triangle_wave_pwm1 = 4,
    triangle_wave_pwm2 = 5,
    triangle_wave_pwm3 = 6,
};

pub const GptCr = bitpack struct(u32) {
    cst: bool = false,
    reserved: u15 = 0,
    md: GptMode = .saw_wave_pwm,
    reserved2: u5 = 0,
    tpcs: GptTpcs = .div1,
    reserved3: u5 = 0
};

pub const GptGtssr = bitpack struct(u32) {
    ssgtrgar: bool = false,
    ssgtrgaf: bool = false,
    ssgtrgbr: bool = false,
    ssgtrgbf: bool = false,
    reserved: u4 = 0,
    sscarbl: bool = false,
    sscarbh: bool = false,
    sscafbl: bool = false,
    sscafbh: bool = false,
    sscbral: bool = false,
    sscbrah: bool = false,
    sscbfal: bool = false,
    sscbfah: bool = false,
    sselca: bool = false,
    sselcb: bool = false,
    sselcc: bool = false,
    sselcd: bool = false,
    sselce: bool = false,
    sselcf: bool = false,
    sselcg: bool = false,
    sselch: bool = false,
    reserved2: u7 = 0,
    cstrt: bool = false,
};

pub const GptGtpsr = bitpack struct(u32) {
    psgtrgar: bool = false,
    psgtrgaf: bool = false,
    psgtrgbr: bool = false,
    psgtrgbf: bool = false,
    reserved: u4 = 0,
    pscarbl: bool = false,
    pscarbh: bool = false,
    pscafbl: bool = false,
    pscafbh: bool = false,
    pscbral: bool = false,
    pscbrah: bool = false,
    pscbfal: bool = false,
    pscbfah: bool = false,
    pselca: bool = false,
    pselcb: bool = false,
    pselcc: bool = false,
    pselcd: bool = false,
    pselce: bool = false,
    pselcf: bool = false,
    pselcg: bool = false,
    pselch: bool = false,
    reserved2: u7 = 0,
    cstop: bool = false,
};

pub const GptGtcsr = bitpack struct(u32) {
    csgtrgar: bool = false,
    csgtrgaf: bool = false,
    csgtrgbr: bool = false,
    csgtrgbf: bool = false,
    reserved: u4 = 0,
    cscarbl: bool = false,
    cscarbh: bool = false,
    cscafbl: bool = false,
    cscafbh: bool = false,
    cscbral: bool = false,
    cscbrah: bool = false,
    cscbfal: bool = false,
    cscbfah: bool = false,
    cselca: bool = false,
    cselcb: bool = false,
    cselcc: bool = false,
    cselcd: bool = false,
    cselce: bool = false,
    cselcf: bool = false,
    cselcg: bool = false,
    cselch: bool = false,
    reserved2: u7 = 0,
    cclr: bool = false,
};

pub const GptGtupsr = bitpack struct(u32) {
    usgtrgar: bool = false,
    usgtrgaf: bool = false,
    usgtrgbr: bool = false,
    usgtrgbf: bool = false,
    reserved0: u4 = 0,
    uscarbl: bool = false,
    uscarbh: bool = false,
    uscafbl: bool = false,
    uscafbh: bool = false,
    uscbral: bool = false,
    uscbrah: bool = false,
    uscbfal: bool = false,
    uscbfah: bool = false,
    uselca: bool = false,
    uselcb: bool = false,
    uselcc: bool = false,
    uselcd: bool = false,
    uselce: bool = false,
    uselcf: bool = false,
    uselcg: bool = false,
    uselch: bool = false,
    reserved1: u8 = 0,
};

pub const GptGtdnsr = bitpack struct(u32) {
    dsgtrgar: bool = false,
    dsgtrgaf: bool = false,
    dsgtrgbr: bool = false,
    dsgtrgbf: bool = false,
    reserved0: u4 = 0,
    dscarbl: bool = false,
    dscarbh: bool = false,
    dscafbl: bool = false,
    dscafbh: bool = false,
    dscbral: bool = false,
    dscbrah: bool = false,
    dscbfal: bool = false,
    dscbfah: bool = false,
    dselca: bool = false,
    dselcb: bool = false,
    dselcc: bool = false,
    dselcd: bool = false,
    dselce: bool = false,
    dselcf: bool = false,
    dselcg: bool = false,
    dselch: bool = false,
    reserved1: u8 = 0,
};

pub const GptGticasr = bitpack struct(u32) {
    asgtrgar: bool = false,
    asgtrgaf: bool = false,
    asgtrgbr: bool = false,
    asgtrgbf: bool = false,
    reserved0: u4 = 0,
    ascarbl: bool = false,
    ascarbh: bool = false,
    ascafbl: bool = false,
    ascafbh: bool = false,
    ascbral: bool = false,
    ascbrah: bool = false,
    ascbfal: bool = false,
    ascbfah: bool = false,
    aselca: bool = false,
    aselcb: bool = false,
    aselcc: bool = false,
    aselcd: bool = false,
    aselce: bool = false,
    aselcf: bool = false,
    aselcg: bool = false,
    aselch: bool = false,
    reserved1: u8 = 0,
};

pub const GptGticbsr = bitpack struct(u32) {
    bsgtrgar: bool = false,
    bsgtrgaf: bool = false,
    bsgtrgbr: bool = false,
    bsgtrgbf: bool = false,
    reserved0: u4 = 0,
    bscarbl: bool = false,
    bscarbh: bool = false,
    bscafbl: bool = false,
    bscafbh: bool = false,
    bscbral: bool = false,
    bscbrah: bool = false,
    bscbfal: bool = false,
    bscbfah: bool = false,
    bselca: bool = false,
    bselcb: bool = false,
    bselcc: bool = false,
    bselcd: bool = false,
    bselce: bool = false,
    bselcf: bool = false,
    bselcg: bool = false,
    bselch: bool = false,
    reserved1: u8 = 0,
};

pub const GptOdf = enum(u2) {
    none = 0,
    hi_z = 1,
    low = 2,
    high = 3,
};

pub const GptNfcs = enum(u2) {
    div1 = 0,
    div4 = 1,
    div16 = 2,
    div64 = 3,
};

pub const GptGtior = bitpack struct(u32) {
    gtioa: u5 = 0,
    reserved: u1 = 0,
    oadflt: bool = false,
    oahld: bool = false,
    oae: bool = false,
    oadf: GptOdf = .none,
    reserved2: u2 = 0,
    nfaen: bool = false,
    nfcsa: GptNfcs = .div1,
    gtiob: u5 = 0,
    reserved3: bool = false,
    obdflt: bool = false,
    obhld: bool = false,
    obe: bool = false,
    obdf: GptOdf = .none,
    reserved4: u2 = 0,
    nfben: bool = false,
    nfcsb: GptNfcs = .div1,
};

pub const GptGrp = enum(u2) {
    A = 0,
    B = 1,
};

pub const GptGtintad = bitpack struct(u32) {
    reserved: u24 = 0,
    grp: GptGrp = .A,
    reserved2: u3 = 0,
    grpabh: bool = false,
    grpabl: bool = false,
    reserved0: u1 = 0,
};

pub const GptGtst = bitpack struct(u32) {
    tcfa: bool = false,
    tcfb: bool = false,
    tcfc: bool = false,
    tcfd: bool = false,
    tcfe: bool = false,
    tcff: bool = false,
    tcfpo: bool = false,
    tcfpu: bool = false,
    reserved: u7 = 0,
    tucf: bool = true,
    reserved1: u8 = 0,
    odf: bool = false,
    reserved2: u4 = 0,
    oabhf: bool = false,
    oablf: bool = false,
    reserved0: u1 = 0,
};

pub const GptCcr = enum(u2) {
    none = 0,
    siggle = 1,
    double = 2,
};

pub const GptPr = enum(u2) {
    none = 0,
    siggle = 1,
};

pub const GptGtber = bitpack struct(u32) {
    gtccr_buffer_disable: bool = false,
    gtpr_buffer_disable: bool = false,
    reserved0: u14 = 0,
    ccra: GptCcr = .none,
    ccrb: GptCcr = .none,
    pr: GptPr = .none,
    ccrswt: bool = false,
    reserved1: u9 = 0,
};

pub const GptGtdtcr = bitpack struct(u32) {
    tde: bool = false,
    reserved: u31 = 0,
};

pub const Gpt = extern struct {
    gtwp: GptWp,
    gtstr: u32,
    gtstp: u32,
    gtclr: u32,
    gtssr: GptGtssr,
    gtpsr: GptGtpsr,
    gtcsr: GptGtcsr,
    gtupsr: GptGtupsr,
    gtdnsr: GptGtdnsr,
    gticasr: GptGticasr,
    gticbsr: GptGticbsr,
    gtcr: GptCr,
    gtuddtyc: GptUddtyc,
    gtior: GptGtior,
    gtintad: GptGtintad,
    gtst: GptGtst,
    gtber: GptGtber,
    reserved: u32,
    gtcnt: u32,
    gtccr: [6]u32,
    gtpr: u32,
    gtpbr: u32,
    reserved2: [7]u32,
    gtdtcr: GptGtdtcr,
    gtdvu: u32,
    reserved3: [28]u32
};

pub const gpt32: *volatile [2]Gpt = @ptrFromInt(GPT_BASE);
pub const gpt16: *volatile [6]Gpt = @ptrFromInt(GPT_BASE + 0x200);
pub const gpt_ops: *volatile u32 = @ptrFromInt(GPT_OPS_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Gpt));
}
