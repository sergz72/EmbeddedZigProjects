const std = @import("std");

const TWO_LINE_COUNT = 32; 
const EXTRA_CLOCKS = 2;

pub const Config = struct {
    width: u8,
    colors: u5,
    brightness: u8,
};

const Rgb565 = bitpack struct(u16) {
    b: u5,
    g: u6,
    r: u5
};

const Pins = bitpack struct(u16) {
    r0: bool = false,
    g0: bool = false,
    b0: bool = false,
    r1: bool = false,
    g1: bool = false,
    b1: bool = false,
    row_number: u5 = 0,
    clk: bool = false,
    latch: bool = false,
    oe: bool = true,
    reserved: u2 = 0
};

pub fn convert(bytes: []const u8, data: []u16, config: *const Config) bool {
    const color_bits: u5 = switch (config.colors) {
        16 => 4,
        8 => 3,
        4 => 2,
        2 => 1,
        1 => 0,
        else => return false
    };
    const color_shift = 4 - color_bits;
    const color_shift_g = 5 - color_bits;
    const colors = std.mem.bytesAsSlice(Rgb565, bytes);
    const oe_counter_init = @as(usize, config.width) * @as(usize, config.brightness) / 100;
    var pins = Pins{.row_number = 0x1F};
    var color_min: usize = 1;
    var data_idx: usize = 0;
    for (0..config.colors) |_| {
        var line1: usize = 0;
        var line2: usize = 32;
        var colors_idx: usize = 0;
        for (0..32) |_| {
            pins.oe = false;
            var oe_counter = oe_counter_init;
            for (0..config.width) |_| {
                const color0 = colors[colors_idx];
                const rv0 = @as(usize, color0.r) >> color_shift;
                const gv0 = @as(usize, color0.g) >> color_shift_g;
                const bv0 = @as(usize, color0.b) >> color_shift;
                pins.r0 = rv0 >= color_min;
                pins.g0 = gv0 >= color_min;
                pins.b0 = bv0 >= color_min;

                const color1 = colors[colors_idx + @as(usize, config.width) * 32];
                const rv1 = @as(usize, color1.r) >> color_shift;
                const gv1 = @as(usize, color1.g) >> color_shift_g;
                const bv1 = @as(usize, color1.b) >> color_shift;
                pins.r1 = rv1 >= color_min;
                pins.g1 = gv1 >= color_min;
                pins.b1 = bv1 >= color_min;

                if (oe_counter == 0) {
                    pins.row_number = @truncate(line1);
                    pins.oe = true;
                } else {
                    oe_counter -= 1;
                }
                data[data_idx] = @backingInt(pins);
                data_idx += 1;
                pins.clk = true;
                data[data_idx] = @backingInt(pins);
                data_idx += 1;
                pins.clk = false;
                colors_idx += 1;
            }
            pins.latch = true;
            data[data_idx] = @backingInt(pins);
            data_idx += 1;
            pins.latch = false;
            data[data_idx] = @backingInt(pins);
            data_idx += 1;
            line1 += 1;
            line2 += 1;
        }
        color_min += 1;
    }
    return data_idx == data.len;
}

pub fn getArraySize(config: *const Config) usize {
    return (@as(usize, config.width) * 2 + EXTRA_CLOCKS) * TWO_LINE_COUNT * @as(usize, config.colors);
}

test "convert function test" {
    var config = Config{
        .width = 64,
        .colors = 16,
        .brightness = 10,
    };
    const data_in = try std.testing.allocator.alloc(u8, 8192);
    const data_out = try std.testing.allocator.alloc(u16, getArraySize(&config));
    const result = convert(data_in, data_out, &config);
    try std.testing.expect(result);
    std.testing.allocator.free(data_in);
    std.testing.allocator.free(data_out);
}