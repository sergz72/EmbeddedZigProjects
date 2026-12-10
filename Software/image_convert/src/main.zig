const std = @import("std");
const zigimg = @import("zigimg");
const hub75 = @import("hub75");

var buffer: [zigimg.io.DEFAULT_BUFFER_SIZE]u8 = undefined;

fn resize(allocator: std.mem.Allocator, src: *zigimg.Image, new_w: usize, new_h: usize) !zigimg.Image {
    defer src.deinit(allocator);
    try src.convert(allocator, .rgb24);

    var dst = try zigimg.Image.create(allocator, new_w, new_h, .rgb24);
    for (0..new_h) |y| {
        const y1 = (y * src.height) / new_h;
        const y2 = ((y + 1) * src.height) / new_h;
        for (0..new_w) |x| {
            var r: usize = 0;
            var g: usize = 0;
            var b: usize = 0;
            var cnt: usize = 0;
            for (y1..y2) |src_y| {
                const x1 = (x * src.width) / new_w;
                const x2 = ((x + 1) * src.width) / new_w;
                for (x1..x2) |src_x| {
                    if (src_x < src.width and src_y < src.height) {
                        const pixel = &src.pixels.rgb24[src_y * src.width + src_x];
                        r += pixel.r;
                        g += pixel.g;
                        b += pixel.b;
                    }
                    cnt += 1;
                }
            }
            r /= cnt;
            if (r > 0xFF)
                r = 0xFF;
            g /= cnt;
            if (g > 0xFF)
                g = 0xFF;
            b /= cnt;
            if (b > 0xFF)
                b = 0xFF;
            dst.pixels.rgb24[y * new_w + x] = zigimg.color.Rgb24{
                .r = @truncate(r),
                .g = @truncate(g),
                .b = @truncate(b)
            };
        }
    }
    return dst;
}

fn readConfig(dir: std.Io.Dir, io: std.Io, allocator: std.mem.Allocator, path: []const u8) !std.json.Parsed(hub75.Config) {
    const data = try dir.readFileAlloc(io, path, allocator, .unlimited);
    defer allocator.free(data);
    return std.json.parseFromSlice(hub75.Config, allocator, data, .{.allocate = .alloc_always});
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(allocator);

    if (args.len != 6) {
        std.debug.print("Usage: image_convert config_file_name input_file resized_file|- binary_file|- hub75_file|-\n", .{});
        return;
    }

    const io = init.io;
    const dir = std.Io.Dir.cwd();

    const config = try readConfig(dir, io, allocator, args[1]);
    const input_file = args[2];
    const resized_file = args[3];
    const binary_file = args[4];
    const hub75_file = args[5];

    var image = try zigimg.Image.fromFilePath(allocator, io, input_file, &buffer);

    var resized = try resize(allocator, &image, config.value.width, 64);
    defer resized.deinit(allocator);

    if (!std.mem.eql(u8, resized_file, "-")) {
        const file = try dir.createFile(io, resized_file, .{});
        defer file.close(io);
        try resized.writeToFile(allocator, io, file, &buffer, zigimg.Image.EncoderOptions{
            .jpeg = .{},
        });
    }

    try resized.convert(allocator, .rgb565);

    const bytes = std.mem.sliceAsBytes(resized.pixels.rgb565);
    if (!std.mem.eql(u8, binary_file, "-")) {
        const file = try dir.createFile(io, binary_file, .{});
        defer file.close(io);
        var writer = file.writer(io, &buffer);
        if (std.mem.endsWith(u8, binary_file, ".zig")) {
            _ = try writer.interface.write("pub const init_image = [_] align(2) u8{\n    ");
            for (bytes, 0..) |b, i| {
                try writer.interface.print("0x{x:0>2},", .{b});
                if (i & 0x0F == 0x0F) {
                    _ = try writer.interface.write("\n    ");
                }
            }
            _ = try writer.interface.write("};\n");
            try writer.interface.flush();
        } else {
            try writer.interface.writeAll(bytes);
        }
    }

    if (!std.mem.eql(u8, hub75_file, "-")) {
        const data = try allocator.alloc(u16, hub75.getArraySize(&config.value));
        defer allocator.free(data);
        _ = hub75.convert(bytes, data, &config.value);
        const file = try dir.createFile(io, hub75_file, .{});
        defer file.close(io);
        var writer = file.writer(io, &buffer);
        const hub75_bytes = std.mem.sliceAsBytes(data);
        try writer.interface.writeAll(hub75_bytes);
    }
}
