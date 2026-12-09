const DBG_BASE = 0x4001B000;

pub const Dbgstr = bitpack struct(u32) {
    reserved0: u28,
    cdbgpwrupreq: bool,
    cdbgpwrupack: bool,
    reserved1: u2,
};

pub const Dbgstopcr = bitpack struct(u32) {
    dbgstop_iwdt: bool = true,
    dbgstop_wdt: bool = true,
    reserved0: u14 = 0,
    dbgstop_lvd0: bool = false,
    dbgstop_lvd1: bool = false,
    dbgstop_lvd2: bool = false,
    reserved1: u5 = 0,
    dbgstop_rper: bool = false,
    reserved2: u7 = 0,
};

pub const Dbg = extern struct {
    dbgstr: Dbgstr,
    reserved0: [3]u32,
    dbgstopcr: Dbgstopcr,
};

pub const dbg: *volatile Dbg = @ptrFromInt(DBG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x14, @sizeOf(Dbg));
}
