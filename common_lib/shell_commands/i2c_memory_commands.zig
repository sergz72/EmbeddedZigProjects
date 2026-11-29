const std = @import("std");
const shell = @import("shell");
const utils = @import("utils");
const i2c_memory = @import("i2c_memory");

const read_command = shell.ShellCommand{
    .name = "i2c_mem_read",
    .help = "i2c_mem_read address size",
    .parameter_mask = 4,
    .handler = readHandler
};

const write_command = shell.ShellCommand{
    .name = "i2c_mem_write",
    .help = "i2c_mem_write address data",
    .parameter_mask = 4,
    .handler = writeHandler
};

var chip: i2c_memory.I2cMemory = undefined;

fn readHandler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const address = std.fmt.parseInt(u16, parameters.argv[0], 0) catch {
        try parameters.writer.print("invalid address {s}\n", .{parameters.argv[0]});
        return 1;
    };
    const size = std.fmt.parseInt(usize, parameters.argv[1], 0) catch {
        try parameters.writer.print("invalid size {s}\n", .{parameters.argv[1]});
        return 3;
    };
    const data = parameters.allocator.alloc(u8, size) catch {
        _ = try parameters.writer.write("could not allocate memory\n");
        return 4;
    };
    defer parameters.allocator.free(data);
    if (!chip.read(address, data)) {
        _ = try parameters.writer.write("read error\n");
        return 5;
    }
    try utils.printHex(data, parameters.writer);
    return 0;
}

fn writeHandler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const address = std.fmt.parseInt(u16, parameters.argv[0], 0) catch {
        try parameters.writer.print("invalid address {s}\n", .{parameters.argv[0]});
        return 1;
    };
    if (parameters.argv[1].len & 1 != 0) {
        _ = try parameters.writer.write("invalid data length\n");
        return 2;
    }
    const write_buffer = parameters.allocator.alloc(u8, parameters.argv[1].len / 2) catch {
        _ = try parameters.writer.write("could not allocate memory\n");
        return 3;
    };
    defer parameters.allocator.free(write_buffer);
    const bytes = std.fmt.hexToBytes(write_buffer, parameters.argv[1]) catch {
        _ = try parameters.writer.write("invalid data\n");
        return 4;
    };
    if (!chip.write(address, bytes)) {
        _ = try parameters.writer.write("write error\n");
        return 6;
    }
    return 0;
}

pub fn registerCommands(sh: *shell.Shell, i2c_chip_init: *const i2c_memory.I2cMemoryInit) shell.ShellError!void {
    chip.init(i2c_chip_init);
    try sh.registerCommand(&read_command);
    try sh.registerCommand(&write_command);
}
