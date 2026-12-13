const std = @import("std");
const shell = @import("shell");
const hal = @import("hal");
const ws2812 = @import("ws2812");

const ws2812_command = shell.ShellCommand{
    .name = "ws2812",
    .help = "ws2812 channel r,g,b[,r,g,b,...]",
    .parameter_mask = 4,
    .handler = ws2812Handler
};

var colors: [8]ws2812.Ws2812Rgb = undefined;

fn ws2812Handler(parameters: shell.ShellHandlerParameters) std.Io.Writer.Error!isize {
    const channel = std.fmt.parseInt(usize, parameters.argv[0], 10) catch {
        _ = try parameters.writer.write("invalid channel\n");
        return 1;
    };
    var it = std.mem.splitSequence(u8, parameters.argv[1], ",");
    var idx: usize = 0;
    while (true) {
        if (idx >= colors.len) {
            _ = try parameters.writer.write("too many colors\n");
            return 8;
        }
        const sr = it.next() orelse {
            if (idx == 0) {
                _ = try parameters.writer.write("missing r\n");
                return 2;
            }
            break;
        };
        const r = std.fmt.parseInt(u8, sr, 10) catch {
            _ = try parameters.writer.write("invalid r\n");
            return 5;
        };
        const sg = it.next() orelse {
            _ = try parameters.writer.write("missing g\n");
            return 3;
        };
        const g = std.fmt.parseInt(u8, sg, 10) catch {
            _ = try parameters.writer.write("invalid g\n");
            return 6;
        };
        const sb = it.next() orelse {
            _ = try parameters.writer.write("missing b\n");
            return 4;
        };
        const b = std.fmt.parseInt(u8, sb, 10) catch {
            _ = try parameters.writer.write("invalid b\n");
            return 7;
        };
        colors[idx] = ws2812.Ws2812Rgb{
            .r = r,
            .g = g,
            .b = b,
        };
        idx += 1;
    }
    if (!hal.ws2812Set(channel, colors[0..idx])) {
        _ = try parameters.writer.write("failed to set ws2812\n");
        return 9;
    }
    return 0;
}

pub fn registerCommands(sh: *shell.Shell) shell.ShellError!void {
    try sh.registerCommand(&ws2812_command);
}
