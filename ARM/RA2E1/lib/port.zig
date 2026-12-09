const PORT_BASE: usize = 0x40040000;
const PFS_BASE: usize = 0x40040800;
const PMISC_BASE = 0x40040D00;

const Port = extern struct {
    podr: u16,
    pdr: u16,
    eidr: u16,
    pidr: u16,
    porr: u16,
    posr: u16,
    eorr: u16,
    eosr: u16,
    reserved: [8]u16,

    pub inline fn in(self: *volatile Port) u16 {
        return self.pidr;
    }

    pub inline fn out(self: *volatile Port, data: u16) void {
        self.podr = data;
    }

    pub inline fn setBits(self: *volatile Port, mask: u16) void {
        self.posr = mask;
    }

    pub inline fn clearBits(self: *volatile Port, mask: u16) void {
        self.porr = mask;
    }

    pub inline fn setAsOutput(self: *volatile Port, mask: u16) void {
        self.pdr = mask;
    }
};

pub const Pfs = bitpack struct(u32) {
    podr: bool = false,
    pidr: bool = false,
    pdr: bool = false,
    reserved: u1 = 0,
    pcr: bool = false,
    reserved2: u1 = 0,
    ncodr: bool = false,
    reserved3: u5 = 0,
    eor: bool = false,
    eof: bool = false,
    isel: bool = false,
    asel: bool = false,
    pmr: bool = false,
    reserved4: u7 = 0,
    psel: u5 = 0,
    reserved5: u3 = 0
};

pub const PmiscPwpr = bitpack struct(u8) {
    reserved: u6 = 0,
    pfswe: bool = false,
    b0wi: bool = true,
};

pub const PmiscPrwcntr = bitpack struct(u8) {
    wait: u2 = 1,
    reserved0: u6 = 0,
};

pub const Pmisc = extern struct {
    reserved0: [3]u8,
    pwpr: PmiscPwpr,
    reserved43: [11]u8,
    prwcntr: PmiscPrwcntr,
};

pub const pmisc: *volatile Pmisc = @ptrFromInt(PMISC_BASE);

pub const port: *volatile [10]Port = @ptrFromInt(PORT_BASE);
pub const pfs: *volatile [10][16]Pfs = @ptrFromInt(PFS_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x20, @sizeOf(Port));
    try std.testing.expectEqual(0x10, @sizeOf(Pmisc));
    const base_addr = @intFromPtr(pfs);
    const elem_addr = @intFromPtr(&pfs[1][0]);
    const offset = elem_addr - base_addr;
    try std.testing.expectEqual(0x40, offset);
}
