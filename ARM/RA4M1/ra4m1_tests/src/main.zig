const hal = @import("hal");
const board = @import("board");
const shell = @import("shell");
const allocator = @import("allocator");
const cac_commands = @import("cac_commands");
const system_commands = @import("system_commands");
const usart_writer = @import("usart_writer");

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
        },
    }
};

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    board.uartDmaInit(1024, a) catch { while (true){} };

    hal.sh = shell.Shell.init(&shell_init, a) catch { while (true){} };
    system_commands.registerCommands(hal.sh) catch { while (true){} };
    cac_commands.registerCommands(hal.sh) catch { while (true){} };

    _ = usart_writer.usart_writer.writer.write(hal.getResetCause()) catch { while (true){} };

    var led_state = false;

    hal.startTimer();

    while (true) {
        asm volatile ("wfi");
        hal.wdtReset();
        hal.sh.handler() catch { while (true){} };
        if (!hal.timer_interrupt)
            continue;
        hal.timer_interrupt = false;
        led_state = !led_state;
        if (led_state) {
            board.ledOn();
        } else {
            board.ledOff();
        }
    }
}
