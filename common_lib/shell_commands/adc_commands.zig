const std = @import("std");
const shell = @import("shell");
const hal = @import("hal");

const get_command = shell.ShellCommand{
    .name = "adc_get",
    .help = "adc_get adc_no channel",
    .parameter_mask = 4,
    .handler = getHandler
};

fn getHandler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const adc_no = std.fmt.parseInt(usize, parameters.argv[0], 10) catch {
        _ = try parameters.writer.write("invalid adc_no\n");
        return 1;
    };

    const channel = std.fmt.parseInt(usize, parameters.argv[1], 10) catch {
        _ = try parameters.writer.write("invalid channel\n");
        return 1;
    };

    const value = hal.getAdcValueMv(adc_no, channel) catch |err| {
        try parameters.writer.print("ADC error: {}\n", .{err});
        return 1;
    };
    try parameters.writer.print("ADC value: {d}\n", .{value});
    return 0;
}

pub fn registerCommands(sh: *shell.Shell) shell.ShellError!void {
    try sh.registerCommand(&get_command);
}
