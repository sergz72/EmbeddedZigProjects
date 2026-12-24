const hal = @import("hal");
const board = @import("board");
const shell = @import("shell");
const allocator = @import("allocator");
const usart_writer = @import("usart_writer");
const system_commands = @import("system_commands");
const cpu_timer = @import("cpu_timer");
const os = @import("os");

const shell_init = shell.ShellInit{
    .max_commands = 50,
    .max_parameters = 10,
    .max_parameter_length = 50,
    .max_command_length = 100,
    .history_length = 20,
    .source_init = &.{
        shell.ShellSourceInit{
            .writer = &usart_writer.usart_writer.writer,
            .echo_func = board.shellWriteCharDma
        }
    }
};

fn ledTask() void {
    while (true) {
        board.ledToggle();
        os.osDelay(1000);
    }
}

fn delayms(ms: usize) void {
    os.osDelay(ms);
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    board.usartDmaInit(10240, a) catch { while (true){} };

    hal.sh = shell.Shell.init(&shell_init, a) catch { while (true){} };
    system_commands.registerCommands(hal.sh, delayms) catch { while (true){} };

    _ = usart_writer.usart_writer.writer.write(hal.getResetCause()) catch { while (true){} };

    os.init(cpu_timer.getTimems, cpu_timer.sleepmsUntil);

    os.createTask(4096, a, &ledTask) catch { while (true){} };

    while (true) {
        os.osDelay(100);
        hal.wdtReset();
        hal.sh.handler() catch { while (true){} };
    }
}
