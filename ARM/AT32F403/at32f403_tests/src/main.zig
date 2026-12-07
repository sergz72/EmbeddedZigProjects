const std = @import("std");
const hal = @import("hal");
const shell = @import("shell");
const allocator = @import("allocator");
const i2c_commands = @import("i2c_commands");
const spi_commands = @import("spi_commands");
const usart_writer = @import("usart_writer");
const veml7700_commands = @import("veml7700_commands");
const scd4x_commands = @import("scd4x_commands");
const bme280_commands = @import("bme280_commands");
const tsl2591_commands = @import("tsl2591_commands");
const system_commands = @import("system_commands");
const flash_commands = @import("flash_commands");
const trng_commands = @import("trng_commands");
const aes_commands = @import("aes_commands");
const crc_commands = @import("crc_commands");
const rtc_commands = @import("rtc_commands");
const prng = @import("prng");
const aes128 = @import("aes128");
const crc = @import("crc");
const usb_cdc_impl = @import("usb_cdc_impl");
const usb_writer = @import("usb_writer");

const shell_init = shell.ShellInit{
    .max_commands = 50,
    .max_parameters = 10,
    .max_parameter_length = 50,
    .max_command_length = 100,
    .history_length = 20,
    .source_init = &.{
        shell.ShellSourceInit{
            .writer = &usart_writer.usart_writer.writer,
            .echo_func = hal.shellWriteCharDma
        },
        shell.ShellSourceInit{
            .writer = &usb_writer.usb_writer.writer,
            .echo_func = cdcWriteChar
        }
    }
};

const aes_engines: aes_commands.Engines = .{
    .gen_random = &prng.prngGen,
    .implementations = &.{
        .{
            .encrypt = &aesEncrypt,
            .decrypt = &aesDecrypt
        }
    }
};

const rng: trng_commands.Rng = .{
    .gen = &prng.prngGen,
    .init = &prng.prngInit
};

const crc_generators: crc_commands.Generators = .{
    .crc8 = null,
    .crc16 = null,
    .crc32 = &crc32
};

fn crc32(data:[]const u8) u32 {
    return crc.crc32(data);
}

fn aesEncrypt(key: []const u8, iv: []const u8, in: []const u8, out: []u8) bool {
    @setRuntimeSafety(false);
    if (key.len != 16 or iv.len != 16) return false;
    var aes: aes128.Aes128 = undefined;
    aes.setKey(key[0..16]);
    return aes.encryptCbc(iv[0..16], in, out);
}

fn aesDecrypt(key: []const u8, iv: []const u8, in: []const u8, out: []u8) bool {
    @setRuntimeSafety(false);
    if (key.len != 16 or iv.len != 16) return false;
    var aes: aes128.Aes128 = undefined;
    aes.setKey(key[0..16]);
    return aes.decryptCbc(iv[0..16], in, out);
}

fn cdcWriteChar(c: u8) void {
    usb_cdc_impl.txChar(c);
    usb_cdc_impl.flush();
}

fn cdcRxCallback(data: []const u8) void {
    for (data) |c| {
        hal.sh.processChar(1, c);
    }
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    const ok = usb_cdc_impl.init(&cdcRxCallback, 10240, a) catch { while (true){} };
    if (!ok) {
        while (true){}
    }

    usb_writer.usb_writer.writeCharFunc = usb_cdc_impl.txChar;
    usb_writer.usb_writer.writeFlushFunc = usb_cdc_impl.flush;

    hal.usartDmaInit(10*1024, a) catch { while (true){} };

    hal.sh = shell.Shell.init(&shell_init, a) catch { while (true){} };
    i2c_commands.registerCommands(hal.sh, hal.i2cScan) catch { while (true){} };
    spi_commands.registerCommands(hal.sh, hal.spiSendReceive) catch { while (true){} };
    veml7700_commands.registerCommands(hal.sh, &hal.veml_device) catch { while (true){} };
    scd4x_commands.registerCommands(hal.sh, &hal.scd_device) catch { while (true){} };
    bme280_commands.registerCommands(hal.sh, &hal.bme_device) catch { while (true){} };
    tsl2591_commands.registerCommands(hal.sh, &hal.tsl_device) catch { while (true){} };
    system_commands.registerCommands(hal.sh) catch { while (true){} };
    flash_commands.registerCommands(hal.sh) catch { while (true){} };
    trng_commands.registerCommands(hal.sh, &rng) catch { while (true){} };
    aes_commands.registerCommands(hal.sh, &aes_engines) catch { while (true){} };
    crc_commands.registerCommands(hal.sh, &crc_generators) catch { while (true){} };
    rtc_commands.registerCommands(hal.sh) catch { while (true){} };

    _ = usart_writer.usart_writer.writer.write(hal.getResetCause()) catch { while (true){} };

    hal.startTimer();

    while (true) {
        asm volatile("wfi");
        hal.wdtReset();
        hal.sh.handler() catch { while (true){} };
        if (hal.timer_interrupt) {
            hal.timer_interrupt = false;
            hal.ledToggle();
        }
    }
}
