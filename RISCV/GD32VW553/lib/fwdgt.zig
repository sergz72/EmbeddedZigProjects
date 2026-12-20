const FWDGT_BASE = 0x40003000;

pub const FwdgtCtl = enum(u32) {
    //todo
    cmd1 = 0
};

pub const FwdgtStat = bitpack struct(u32) {
    pud: bool,
    rud: bool,
    reserved0: u30,
};

pub const Fwdgt = extern struct {
    ctl: FwdgtCtl,
    psc: u32,
    rld: u32,
    stat: FwdgtStat,
};

pub const fwdgt: *volatile Fwdgt = @ptrFromInt(FWDGT_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Fwdgt));
}
