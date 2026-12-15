const std = @import("std");
const shell = @import("shell");

const test1_command = shell.ShellCommand{
    .name = "test1",
    .help = "test1",
    .parameter_mask = 1,
    .handler = test1_handler
};

const test2_command = shell.ShellCommand{
    .name = "test2",
    .help = "test2",
    .parameter_mask = 1,
    .handler = test2_handler
};

var stdout: *std.Io.Writer = undefined;

fn test1_handler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    _ = try parameters.writer.write("test1 command\n");
    return 0;
}

fn test2_handler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    _ = try parameters.writer.write("test2 command\n");
    return 0;
}

fn shellWriteChar(c: u8) void {
    _ = stdout.writeByte(c) catch {};
}

pub fn main(init: std.process.Init) !void {
    var stdout_writer = std.Io.File.stdout().writer(init.io, &.{});
    stdout = &stdout_writer.interface;
    var shell_init = shell.ShellInit{
        .max_commands = 50,
        .max_parameters = 10,
        .max_parameter_length = 50,
        .max_command_length = 100,
        .history_length = 20,
        .source_init = &.{
            shell.ShellSourceInit{
                .writer = stdout,
                .echo_func = shellWriteChar
            },
        }
    };
    var sh = try shell.Shell.init(&shell_init, init.arena.allocator());

    try sh.registerCommand(&test1_command);
    try sh.registerCommand(&test2_command);

    var stdin = std.Io.File.stdin();
    const fd = stdin.handle;

    // 1. Save original terminal attributes
    const orig_termios = try std.posix.tcgetattr(fd);
    var raw = orig_termios;

    // Input flags: stop translating \r (0x0D) into \n (0x0A)
    raw.iflag.ICRNL = false;

    // 2. Disable canonical mode (line buffering) and local echo
    raw.lflag.ICANON = false;
    raw.lflag.ECHO = false;

    // Optional: Require at least 1 byte with no timeout
    raw.cc[@intFromEnum(std.posix.V.MIN)] = 1;
    raw.cc[@intFromEnum(std.posix.V.TIME)] = 0;

    // 3. Apply new attributes and ensure restoration on exit
    try std.posix.tcsetattr(fd, .FLUSH, raw);
    defer std.posix.tcsetattr(fd, .FLUSH, orig_termios) catch {};

    var buf: [1]u8 = undefined;
    var stdin_reader = stdin.readerStreaming(init.io, &.{});
    const stdin_interface = &stdin_reader.interface;
    while (true) {
        const bytes_read = try stdin_interface.readSliceShort(&buf);
        if (bytes_read == 0) {
            try std.Io.sleep(init.io, .fromMilliseconds(100), .awake);
            continue;
        }
        for (0..bytes_read) |i| {
            sh.processChar(0, buf[i]);
        }
        try sh.handler();
    }
}
