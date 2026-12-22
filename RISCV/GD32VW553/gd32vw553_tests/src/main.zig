const hal = @import("hal");
const board = @import("board");
const shell = @import("shell");
const allocator = @import("allocator");
const usart_writer = @import("usart_writer");
const system_commands = @import("system_commands");
const flash_commands = @import("flash_commands");
const usb_writer = @import("usb_writer");
const trng = @import("trng");
const trng_commands = @import("trng_commands");

const shell_init = shell.ShellInit{
    .max_commands = 50,
    .max_parameters = 10,
    .max_parameter_length = 50,
    .max_command_length = 100,
    .history_length = 20,
    .source_init = &.{
        shell.ShellSourceInit{
            .writer = &usart_writer.usart_writer.writer,
            .echo_func = board.usartWrite
        }
    }
};

const rng: trng_commands.Rng = .{
    .gen = &trngGen,
    .init = &trngInit
};

fn trngGen(data: []u32) bool {
    return trng.generate(data);
}

fn trngInit(seed: usize) void {
    _ = seed;
}

inline fn timerHandler() void {
    if (!hal.timer_interrupt)
        return;
    hal.timer_interrupt = false;
    board.ledToggle();
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    hal.sh = shell.Shell.init(&shell_init, a) catch { while (true){} };
    system_commands.registerCommands(hal.sh) catch { while (true){} };
    flash_commands.registerCommands(hal.sh, &trngGen) catch { while (true){} };
    trng_commands.registerCommands(hal.sh, &rng) catch { while (true){} };

    _ = usart_writer.usart_writer.writer.write(hal.getResetCause()) catch { while (true){} };

    hal.startTimer();

    while (true) {
        asm volatile("wfi");
        hal.wdtReset();
        hal.sh.handler() catch { while (true){} };
        timerHandler();
    }
}
