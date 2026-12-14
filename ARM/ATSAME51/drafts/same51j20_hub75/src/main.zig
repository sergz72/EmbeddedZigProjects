const std = @import("std");
const allocator = @import("allocator");
const hub75_commands = @import("hub75_commands");
const hal = @import("hal");
const board = @import("board");

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    hal.ws2812_instance.init(a) catch { while (true){} };

    hal.usart_callback = &hub75_commands.processChar;

    hub75_commands.mainLoop(a, 2, board.usartWriteCharsDma);
}
