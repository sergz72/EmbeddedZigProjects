pub const std = @import("std");

const WORDS_PER_LED = 3 * 24;

pub const Ws2812Rgb = struct {
    r: u8,
    g: u8,
    b: u8,
};

pub const Ws2812GpioDma = struct {
    dma_start: *const fn(data: []const u32) void,
    dma_busy: *const fn() bool,
    delayms: *const fn(ms: usize) void,
    led_count: usize,
    dout_bit: u4,
    set_mask: u32 = undefined,
    clear_mask: u32 = undefined,
    //word structure: 16bit set mask+16bit clear mask
    buffer: []u32 = undefined,
    buffer_idx: usize = 0,

    pub fn init(self: *Ws2812GpioDma, allocator: std.mem.Allocator) error{OutOfMemory}!void {
        self.buffer = try allocator.alloc(u32, self.led_count * WORDS_PER_LED);
        self.set_mask = @as(u32, 1) << self.dout_bit;
        self.clear_mask = self.set_mask << 16;
    }

    fn prepareBuffer(self: *Ws2812GpioDma, color: u8) void
    {
        var c = color;
        for (0..8) |_| {
            self.buffer[self.buffer_idx] = self.set_mask;
            self.buffer_idx += 1;
            if (c & 0x80 != 0) {
                self.buffer[self.buffer_idx] = 0; //stay high for '1' bit
            } else {
                self.buffer[self.buffer_idx] = self.clear_mask;
            }
            self.buffer_idx += 1;
            self.buffer[self.buffer_idx] = self.clear_mask;
            self.buffer_idx += 1;
            c <<= 1;
        }
    }

    pub fn send(self: *Ws2812GpioDma, data: []const Ws2812Rgb) bool {
        if (data.len != self.led_count) {
            return false;
        }
        while (self.dma_busy()) {
            self.delayms(1);
        }
        self.buffer_idx = 0;
        for (data) |color| {
            self.prepareBuffer(color.g);
            self.prepareBuffer(color.r);
            self.prepareBuffer(color.b);
        }
        self.dma_start(self.buffer);
        return true;
    }
};
