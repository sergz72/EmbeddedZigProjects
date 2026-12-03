const system = @import("system");
const icu = @import("icu");

const DMAC0_BASE = 0x40005000;
const DMAST_BASE = 0x40005200;

pub const DmacDctg = enum(u2) {
    software = 0,
    from_peripheral = 1,
};

pub const DmacSz = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2,
};

pub const DmacDts = enum(u2) {
    dest = 0,
    source = 1,
    none = 2,
};

pub const DmacMd = enum(u2) {
    normal = 0,
    repeat = 1,
    block = 2,
};

pub const DmacDmtmd = bitpack struct(u16) {
    dctg: DmacDctg = .software,
    reserved: u6 = 0,
    sz: DmacSz = ._8,
    reserved2: u2 = 0,
    dts: DmacDts = .dest,
    md: DmacMd = .normal,
};

pub const DmacDmint = bitpack struct(u8) {
    darie: bool = false,
    sarie: bool = false,
    rptie: bool = false,
    esie: bool = false,
    dtie: bool = false,
    reserved: u3 = 0,
};

pub const DmacUm = enum(u2) {
    fixed = 0,
    offset_add = 1,
    increment = 2,
    decrement = 3,
};

pub const DmacDmamd = bitpack struct(u16) {
    dara: u5 = 0,
    reserved: u1 = 0,
    dm: DmacUm = .fixed,
    sara: u5 = 0,
    reserved2: u1 = 0,
    sm: DmacUm = .fixed,
};

pub const DmacDmcnt = bitpack struct(u8) {
    dte: bool = false,
    reserved: u7 = 0,
};

pub const DmacDmreq = bitpack struct(u8) {
    swreq: bool = false,
    reserved: u3 = 0,
    clrs: bool = false,
    reserved2: u3 = 0,
};

pub const DmacDmsts = bitpack struct(u8) {
    esif: bool = false,
    reserved: u3 = 0,
    dtif: bool = false,
    reserved2: u2 = 0,
    act: bool = false,
};

pub const Dmac= extern struct {
    dmsar: u32,
    dmdar: u32,
    dmcra: u32,
    dmcrb: u16,
    reserved0: u16,
    dmtmd: DmacDmtmd,
    reserved1: u8,
    dmint: DmacDmint,
    dmamd: DmacDmamd,
    reserved2: u16,
    dmofr: u32,
    dmcnt: DmacDmcnt,
    dmreq: DmacDmreq,
    dmsts: DmacDmsts,
    reserved: [33]u8,

    pub fn startTransferMemoryToPeripheral8(self: *volatile Dmac, data: []const u8) void {
        self.dmsar = @intFromPtr(data.ptr);
        self.dmcra = data.len;
        self.dmcnt = DmacDmcnt{ .dte = true };
        dmast.* = Dmast{ .dmst = true };
    }
};

pub const Dmast = bitpack struct(u8) {
    dmst: bool = false,
    reserved: u7 = 0,
};

pub fn init() void {
    system.system.mstpcra.dmac_dtc = false;
}

pub fn initMemoryToPeripheral8(dmac_no: u2, peripheral_address: u32, source: icu.ElcEvent,
    interrupt_handler: *const fn() callconv(.c) void) u8 {
    const dm = &dmac[dmac_no];
    dm.dmcnt = DmacDmcnt{};
    icu.icu.delsr[dmac_no] = icu.IcuDelsr{ .dels = source };
    dm.dmdar = peripheral_address;
    dm.dmtmd = DmacDmtmd{
        .dctg = .from_peripheral,
        .sz = ._8,
        .md = .normal
    };
    dm.dmamd = DmacDmamd{
        .dm = .fixed,
        .sm = .increment
    };
    dm.dmofr = 0;
    dm.dmint = DmacDmint{
        .esie = true,
        .dtie = true
    };
    const int_no: icu.ElcEvent = @bitCast(@backingInt(icu.ElcEvent.DMAC0_INT) + dmac_no);
    return icu.registerInterrupt(int_no, interrupt_handler, true);
}

pub const dmast: *volatile Dmast = @ptrFromInt(DMAST_BASE);

pub const dmac: *volatile [4]Dmac = @ptrFromInt(DMAC0_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x40, @sizeOf(Dmac));
}
