const GPIOA_BASE = 0x40020000;
const GPIOB_BASE = 0x40020400;
const GPIOC_BASE = 0x40020800;

pub const Gpio = extern struct {
    ctl: u32,
    omode: u32,
    ospd: u32,
    pud: u32,
    istat: u32,
    octl: u32,
    bop: u32,
    lock: u32,
    afsel0: u32,
    afsel1: u32,
    bc: u32,
    tg: u32,
};

pub const gpioa: *volatile Gpio = @ptrFromInt(GPIOA_BASE);
pub const gpiob: *volatile Gpio = @ptrFromInt(GPIOB_BASE);
pub const gpioc: *volatile Gpio = @ptrFromInt(GPIOC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x30, @sizeOf(Gpio));
}
