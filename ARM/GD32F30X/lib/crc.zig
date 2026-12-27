const std = @import("std");

const CRC_BASE = 0x40023000;

pub const CrcCtl = bitpack struct(u32) {
    rst: bool = false,
    reserved0: u31 = 0,
};

pub const Crc = extern struct {
    data: u32,
    fdata: u32,
    ctl: CrcCtl,
};

pub fn reset() void {
    crc.ctl = CrcCtl{ .rst = true };
    crc.ctl = CrcCtl{};
}

pub fn crc32(data: []const u8) ?u32 {
    if (data.len == 0) return 0;
    if (data.len & 3 != 0) return null;
    reset();
    var idx: usize = 0;
    var l = data.len;
    while (l != 0) {
        const d: u32 = std.mem.readInt(u32, data[idx..][0..4], .big);
        crc.data = d;
        l -= 4;
        idx += 4;
    }
    return crc.data;
}

pub const crc: *volatile Crc = @ptrFromInt(CRC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Crc));
}
