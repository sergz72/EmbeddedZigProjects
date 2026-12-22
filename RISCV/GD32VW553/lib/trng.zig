const rcu = @import("rcu");

const TRNG_BASE = 0x4C060800;

pub const TrngCtl = bitpack struct(u32) {
    reserved0: u2 = 0,
    trngen: bool = false,
    ie: bool = false,
    reserved1: u28 = 0,
};

pub const TrngStat = bitpack struct(u32) {
    drdy: bool = false,
    cecs: bool = false,
    secs: bool = false,
    reserved0: u2 = 0,
    ceif: bool = false,
    seif: bool = false,
    reserved1: u25 = 0,
};

pub const Trng = extern struct {
    ctl: TrngCtl,
    stat: TrngStat,
    data: u32,
};

pub fn init() void {
    rcu.rcu.ahb2en.trngen = true;
    trng.ctl.trngen = true;
}

pub fn generate(result: []u32) bool {
    for (result) |*value| {
        while (true) {
            while (!trng.stat.drdy) {
                if (trng.stat.cecs)
                    return false;
                if (trng.stat.secs) {
                    trng.ctl.trngen = false;
                    trng.ctl.trngen = true;
                }
            }
            if (trng.stat.cecs)
                return false;
            if (!trng.stat.secs)
                break;
            trng.ctl.trngen = false;
            trng.ctl.trngen = true;
        }
        value.* = trng.data;
    }
    return true;
}

pub const trng: *volatile Trng = @ptrFromInt(TRNG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Trng));
}
