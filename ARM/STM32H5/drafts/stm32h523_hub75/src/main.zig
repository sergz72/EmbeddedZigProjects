const std = @import("std");
const hal = @import("hal");
const allocator = @import("allocator");
const usb_cdc_impl = @import("usb_cdc_impl");
const hub75_commands = @import("hub75_commands");

fn cdcRxCallback(data: []const u8) void {
    hub75_commands.processChars(data);
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    usb_cdc_impl.init(.pll1q, &cdcRxCallback, 64, a) catch {
        hal.ledErrorOn();
        while (true){}
    };

    hub75_commands.mainLoop(a, 10, usb_cdc_impl.tx);
}
