const GPIOA_BASE: usize = 0x40010800;
const GPIOB_BASE: usize = 0x40010C00;
const GPIOC_BASE: usize = 0x40011000;
const GPIOD_BASE: usize = 0x40011400;
const GPIOE_BASE: usize = 0x40011800;
const GPIOF_BASE: usize = 0x40011C00;
const GPIOG_BASE: usize = 0x40012000;

pub const GpioMode = enum(u3) {
    analog = 0,
    input_floating = 1,
    input_pullup_pulldown = 2,
    output_push_pull = 3,
    output_open_drain = 4,
    alternate_push_pull = 5,
    alternate_open_drain = 6,
};

pub const GpioSpeed = enum(u2) {
    very_high = 0,
    medium = 1,
    low = 2,
    high = 3,
};

pub const Gpio = extern struct {
    ctl: [2]u32,
    istat: u32,
    octl: u32,
    bop: u32,
    bc: u32,
    lock: u32,
    reserved0: [8]u32,
    spd: u32,

    pub fn init(self: *volatile Gpio, pins: u16, mode: GpioMode, speed: GpioSpeed) void {
        var pin_mask = pins;
        var cfgr_mask: u32 = 0x0F;
        var cfgr = self.ctl;
        var cfgr_idx: usize = 0;
        var spd = self.spd;
        var shift: u5 = 0;
        const sp: u32 = switch (speed) {
            .medium => 1,
            .low => 2,
            .high, .very_high => 3,
        };
        var spd_val: u32 = if (speed == .very_high) 1 else 0;
        const mode_and_speed: u32 = switch (mode) {
            .analog => 0,
            .input_floating => 4,
            .input_pullup_pulldown => 8,
            .output_push_pull => sp,
            .output_open_drain => sp | 4,
            .alternate_push_pull => sp | 8,
            .alternate_open_drain => sp | 0x0C,
        };
        while (pin_mask != 0) {
            if (pin_mask & 1 != 0) {
                cfgr[cfgr_idx] &= ~cfgr_mask;
                cfgr[cfgr_idx] |= mode_and_speed << shift;
                if (spd_val != 0) {
                    spd |= spd_val;
                } else {
                    spd &= ~spd_val;
                }
            }
            pin_mask >>= 1;
            spd_val <<= 1;
            if (pin_mask == 0)
                break;
            if (shift == 28) {
                cfgr_idx += 1;
                shift = 0;
                cfgr_mask = 0x0F;
            } else {
                cfgr_mask <<= 4;
                shift += 4;
            }
        }
        self.ctl = cfgr;
        self.spd = spd;
    }

    pub fn set(self: *volatile Gpio, pins: u16) void {
        self.bop = pins;
    }

    pub fn clear(self: *volatile Gpio, pins: u16) void {
        self.bc = pins;
    }
};

pub const gpioa: *volatile Gpio = @ptrFromInt(GPIOA_BASE);
pub const gpiob: *volatile Gpio = @ptrFromInt(GPIOB_BASE);
pub const gpioc: *volatile Gpio = @ptrFromInt(GPIOC_BASE);
pub const gpiod: *volatile Gpio = @ptrFromInt(GPIOD_BASE);
pub const gpioe: *volatile Gpio = @ptrFromInt(GPIOE_BASE);
pub const gpiof: *volatile Gpio = @ptrFromInt(GPIOF_BASE);
pub const gpiog: *volatile Gpio = @ptrFromInt(GPIOG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x40, @sizeOf(Gpio));
}
