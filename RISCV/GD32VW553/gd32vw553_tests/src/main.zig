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
const aes_commands = @import("aes_commands");
const cau = @import("cau");
const crc = @import("crc");
const crc_commands = @import("crc_commands");
const rtc_commands = @import("rtc_commands");
const i2c_commands = @import("i2c_commands");
const spi_commands = @import("spi_commands");
const cpu_timer = @import("cpu_timer");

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

const crc_generators: crc_commands.Generators = .{
    .crc8 = null,
    .crc16 = null,
    .crc32 = &crc32
};

const aes_engines: aes_commands.Engines = .{
    .gen_random = &trngGen,
    .implementations = &.{
        .{
            .encrypt = &aesEncrypt,
            .decrypt = &aesDecrypt
        }
    }
};

const rng: trng_commands.Rng = .{
    .gen = &trngGen,
    .init = &trngInit
};

fn crc32(data: []const u8) u32 {
    return crc.crc32(data) orelse return 0;
}

fn trngGen(data: []u32) bool {
    return trng.generate(data);
}

fn trngInit(seed: usize) void {
    _ = seed;
}

fn aesEncrypt(key: []const u8, iv: []const u8, in: []const u8, out: []u8) bool {
    cau.config(.aes_cbc, if (key.len == 32) ._256bit else ._128bit, false);
    if (!cau.setKey(key)) return false;
    if (!cau.setIv(iv)) return false;
    return cau.processBlocks(in, out);
}

fn aesDecrypt(key: []const u8, iv: []const u8, in: []const u8, out: []u8) bool {
    if (!cau.key_derivation(key)) return false;
    cau.setAlgorithm(.aes_cbc);
    if (!cau.setIv(iv)) return false;
    return cau.processBlocks(in, out);
}

inline fn timerHandler() void {
    if (!hal.timer_interrupt)
        return;
    hal.timer_interrupt = false;
    board.ledToggle();
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    board.usartDmaInit(1024, a) catch { while (true){} };

    hal.sh = shell.Shell.init(&shell_init, a) catch { while (true){} };
    system_commands.registerCommands(hal.sh, cpu_timer.delayms) catch { while (true){} };
    flash_commands.registerCommands(hal.sh, &trngGen) catch { while (true){} };
    trng_commands.registerCommands(hal.sh, &rng) catch { while (true){} };
    aes_commands.registerCommands(hal.sh, &aes_engines) catch { while (true){} };
    crc_commands.registerCommands(hal.sh, &crc_generators) catch { while (true){} };
    rtc_commands.registerCommands(hal.sh) catch { while (true){} };
    i2c_commands.registerCommands(hal.sh, hal.i2cScan) catch { while (true){} };
    spi_commands.registerCommands(hal.sh, hal.spiSendReceive) catch { while (true){} };

    _ = usart_writer.usart_writer.writer.write(hal.getResetCause()) catch { while (true){} };

    hal.startTimer();

    while (true) {
        asm volatile("wfi");
        hal.wdtReset();
        hal.sh.handler() catch { while (true){} };
        timerHandler();
    }
}
