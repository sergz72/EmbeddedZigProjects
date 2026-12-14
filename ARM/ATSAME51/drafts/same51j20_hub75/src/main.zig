const std = @import("std");
const allocator = @import("allocator");
const hub75_commands = @import("hub75_commands");

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    hub75_commands.mainLoop(a);
}
