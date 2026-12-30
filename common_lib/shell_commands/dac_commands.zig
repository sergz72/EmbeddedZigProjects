const std = @import("std");
const shell = @import("shell");
const hal = @import("hal");

const set_command = shell.ShellCommand{
    .name = "dac",
    .help = "dac channel value",
    .parameter_mask = 4,
    .handler = setHandler
};

fn setHandler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const channel = std.fmt.parseInt(usize, parameters.argv[0], 10) catch {
        _ = try parameters.writer.write("invalid channel\n");
        return 1;
    };

    const value = std.fmt.parseInt(u16, parameters.argv[1], 10) catch {
        _ = try parameters.writer.write("invalid value\n");
        return 1;
    };

    if (!hal.setDacValueMv(channel, value)) {
        _ = try parameters.writer.write("failed to set dac value\n");
        return 1;
    }
    
    return 0;
}

pub fn registerCommands(sh: *shell.Shell) shell.ShellError!void {
    try sh.registerCommand(&set_command);
}
