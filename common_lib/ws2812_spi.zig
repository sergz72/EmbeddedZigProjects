pub const std = @import("std");

const BYTES_PER_LED = 9;

pub const Ws2812Rgb = struct {
    r: u8,
    g: u8,
    b: u8,
};

const Ws2812Data = extern union {
    i: u32,
    c: [4]u8,
};

pub const Ws2812Spi = struct {
    spi_send: *const fn([]u8) bool,
    led_count: usize,
    buffer: []u8 = undefined,
    start_pause: usize = 0,
    end_pause: usize = 0,
    buffer_idx: usize = 0,

    pub fn init(self: *Ws2812Spi, allocator: std.mem.Allocator) error{OutOfMemory}!void {
        self.buffer = try allocator.alloc(u8, self.led_count * BYTES_PER_LED + self.start_pause + self.end_pause);
        @memset(self.buffer, 0);
    }

    fn prepareBuffer(self: *Ws2812Spi, color: u8) void
    {
        var data: Ws2812Data = .{ .i = 0 };
        var c = color;
        for (0..8) |_| {
            data.i <<= 3;
            if (c & 0x80 != 0) {
                data.i |= 6;
            } else {
                data.i |= 4;
            }
            c <<= 1;
        }
        self.buffer[self.buffer_idx] = data.c[2];
        self.buffer_idx += 1;
        self.buffer[self.buffer_idx] = data.c[1];
        self.buffer_idx += 1;
        self.buffer[self.buffer_idx] = data.c[0];
        self.buffer_idx += 1;
    }

    pub fn send(self: *Ws2812Spi, data: []const Ws2812Rgb) bool {
        if (data.len != self.led_count) {
            return false;
        }
        self.buffer_idx = self.start_pause;
        for (data) |color| {
            self.prepareBuffer(color.g);
            self.prepareBuffer(color.r);
            self.prepareBuffer(color.b);
        }
        return self.spi_send(self.buffer);
    }
};
