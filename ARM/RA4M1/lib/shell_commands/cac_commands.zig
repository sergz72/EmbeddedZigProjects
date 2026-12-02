const std = @import("std");
const shell = @import("shell");
const cac = @import("cac");

const get_frequency_command = shell.ShellCommand{
    .name = "get_frequency",
    .help = "get_frequency main|sub|hoco|moco|loco|pclkb|iwdtclk",
    .parameter_mask = 2,
    .handler = getFrequencyHandler
};

fn getFrequencyHandler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const source: cac.CacCs = if (std.mem.eql(u8, parameters.argv[0], "main"))
        .main_clock
    else if (std.mem.eql(u8, parameters.argv[0], "sub"))
        .sub_clock
    else if (std.mem.eql(u8, parameters.argv[0], "hoco"))
        .hoco
    else if (std.mem.eql(u8, parameters.argv[0], "moco"))
        .moco
    else if (std.mem.eql(u8, parameters.argv[0], "loco"))
        .loco
    else if (std.mem.eql(u8, parameters.argv[0], "pclkb"))
        .pclkb
    else if (std.mem.eql(u8, parameters.argv[0], "iwdtclk"))
        .iwdtclk
    else {
        _ = try parameters.writer.write("Invalid source\n");
        return 1;
    };
    const f = cac.measure(source, .div1, .main_clock, 16_000_000, .div8192) orelse {
        _ = try parameters.writer.write("Measurement failed\n");
        return 2;
    };
    try parameters.writer.print("Frequency: {}\n", .{f});
    return 0;
}

pub fn registerCommands(sh: *shell.Shell) shell.ShellError!void {
    try sh.registerCommand(&get_frequency_command);
}
