const std = @import("std");
const hal = @import("hal");
const shell = @import("shell");
const allocator = @import("allocator");
const usb_cdc_impl = @import("usb_cdc_impl");
const system_commands = @import("system_commands");
const usb_writer = @import("usb_writer");
const system_timer = @import("system_timer");
const ui = @import("ui");
const i2c_commands = @import("i2c_commands");
const ws2812_commands = @import("ws2812_commands");
const adc_commands = @import("adc_commands");
const dac_commands = @import("dac_commands");

pub const panic = std.debug.FullPanic(myPanic);

const shell_init = shell.ShellInit{
    .max_commands = 50,
    .max_parameters = 10,
    .max_parameter_length = 50,
    .max_command_length = 100,
    .history_length = 20,
    .source_init = &.{
        shell.ShellSourceInit{
            .writer = &usb_writer.usb_writer.writer,
            .echo_func = cdcWriteChar
        }
    }
};

var led_counter: usize = undefined;

fn myPanic(msg: []const u8, first_trace_addr: ?usize) noreturn {
    _ = msg;
    _ = first_trace_addr;
    hal.disableOutput();
    while (true){
        system_timer.delayms(200);
        hal.ledToggle();
    }
}

fn timerHandler() void {
    if (!hal.timer_interrupt)
        return;
    hal.timer_interrupt = false;
    ui.processTimerEvent() catch {
       hal.disableOutput();
       while (true) {
           system_timer.delayms(2000);
           hal.ledToggle();
       }
    };
    if (led_counter == 9) {
        led_counter = 0;
        hal.ledToggle();
    } else {
        led_counter += 1;
    }
}

fn cdcWriteChar(c: u8) void {
    usb_cdc_impl.txChar(c);
    usb_cdc_impl.flush();
}

fn cdcRxCallback(data: []const u8) void {
    for (data) |c| {
        hal.sh.processChar(0, c);
    }
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    hal.ws2812_instance.init(a) catch { 
        while (true){
            system_timer.delayms(50);
            hal.ledToggle();
        }
    };

    const ok = usb_cdc_impl.init(&cdcRxCallback, 10240, a, false) catch {
        while (true){
            system_timer.delayms(100);
            hal.ledToggle();
        }
    };
    if (!ok) {
        while (true) {
            system_timer.delayms(300);
            hal.ledToggle();
        }
    }

    ui.init(a) catch {
       while (true) {
           system_timer.delayms(500);
           hal.ledToggle();
       }
    };

    usb_writer.usb_writer.writeCharFunc = usb_cdc_impl.txChar;
    usb_writer.usb_writer.writeFlushFunc = usb_cdc_impl.flush;

    hal.sh = shell.Shell.init(&shell_init, a) catch { @trap(); };
    system_commands.registerCommands(hal.sh, system_timer.delayms) catch { @trap(); };
    i2c_commands.registerCommands(hal.sh, hal.i2cScan) catch { @trap(); };
    ws2812_commands.registerCommands(hal.sh) catch { @trap(); };
    adc_commands.registerCommands(hal.sh) catch { @trap(); };
    dac_commands.registerCommands(hal.sh) catch { @trap(); };

    led_counter = 0;
    hal.startTimer();

    while (true) {
        asm volatile ("wfi");
        hal.wdtReset();
        hal.sh.handler() catch {
            hal.disableOutput();
            while (true) {
                system_timer.delayms(3000);
                hal.ledToggle();
            }
        };
        timerHandler();
    }
}
