const RSTC_BASE = 0x4400A000;

pub const RstcRcause = bitpack struct(u16) {
    por: bool,
    porcore: bool,
    borvddreg: bool,
    borvdda: bool,
    borvddio: bool,
    ext: bool,
    wdt: bool,
    syst: bool,
    backup: bool,
    lockup: bool,
    reserved0: u6,
};

pub const RstcBkupexit = bitpack struct(u8) {
    reserved0: u1,
    rtc: bool,
    reserved1: u5,
    hib0: bool,
};

pub const RstcDbgctrl = bitpack struct(u32) {
    lckupdis: bool = false,
    reserved0: u31 = 0,
};

pub const Rstc = extern struct {
    rcause: RstcRcause,
    bkupexit: RstcBkupexit,
    reserved0: u8,
    dbgctrl: RstcDbgctrl,
};

pub fn getResetCause() []const u8 {
    const cause = rstc.rcause;
    if (cause.por) return "Power-on Reset";
    if (cause.porcore) return "Power-on Core Reset";
    if (cause.borvddreg) return "Brown-out VDDREG Reset";
    if (cause.borvdda) return "Brown-out VDDA Reset";
    if (cause.borvddio) return "Brown-out VDDIO Reset";
    if (cause.ext) return "External Reset";
    if (cause.wdt) return "Watchdog Timer Reset";
    if (cause.syst) return "System Reset";
    if (cause.backup) return "Backup Reset";
    if (cause.lockup) return "Lockup Reset";
    return "Unknown Reset cause";
}

pub const rstc: *volatile Rstc = @ptrFromInt(RSTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x8, @sizeOf(Rstc));
}
