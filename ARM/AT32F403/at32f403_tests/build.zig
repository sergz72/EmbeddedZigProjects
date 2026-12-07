const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .thumb,
        .os_tag = .freestanding,
        .abi = .eabihf,
        .cpu_model = .{ .explicit = &std.Target.arm.cpu.cortex_m4 }
    });

    const optimize = b.standardOptimizeOption(.{});

    const cpu = b.addModule("cpu", .{
        .root_source_file = b.path("../lib/cpu.zig"),
        .target = target,
        .optimize = optimize
    });

    const gpio = b.addModule("gpio", .{
        .root_source_file = b.path("../lib/gpio.zig"),
        .target = target,
        .optimize = optimize
    });

    const iomux = b.addModule("iomux", .{
        .root_source_file = b.path("../lib/iomux.zig"),
        .target = target,
        .optimize = optimize
    });

    const crm = b.addModule("crm", .{
        .root_source_file = b.path("../lib/crm.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const nvic = b.addModule("nvic", .{
        .root_source_file = b.path("../../lib/nvic.zig"),
        .target = target,
        .optimize = optimize
    });

    const usart = b.addModule("usart", .{
        .root_source_file = b.path("../lib/usart.zig"),
        .target = target,
        .optimize = optimize
    });

    const tmr = b.addModule("tmr", .{
        .root_source_file = b.path("../lib/tmr.zig"),
        .target = target,
        .optimize = optimize
    });

    const i2c = b.addModule("i2c", .{
        .root_source_file = b.path("../lib/i2c.zig"),
        .target = target,
        .optimize = optimize
    });

    const spi= b.addModule("spi", .{
        .root_source_file = b.path("../lib/spi.zig"),
        .target = target,
        .optimize = optimize
    });

    const flash= b.addModule("flash", .{
        .root_source_file = b.path("../lib/flash.zig"),
        .target = target,
        .optimize = optimize
    });

    const interrupts = b.addModule("interrupts", .{
        .root_source_file = b.path("../lib/interrupts.zig"),
        .target = target,
        .optimize = optimize
    });

    const wdt = b.addModule("wdt", .{
        .root_source_file = b.path("../lib/wdt.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const crc = b.addModule("crc", .{
        .root_source_file = b.path("../lib/crc.zig"),
        .target = target,
        .optimize = optimize
    });

    const dma = b.addModule("dma", .{
        .root_source_file = b.path("../lib/dma.zig"),
        .target = target,
        .optimize = optimize
    });

    const bpr = b.addModule("bpr", .{
        .root_source_file = b.path("../lib/bpr.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "crm", .module = crm }
        },
    });

    const pwc = b.addModule("pwc", .{
        .root_source_file = b.path("../lib/pwc.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "crm", .module = crm }
        },
    });

    const generic_rtc = b.addModule("generic_rtc", .{
        .root_source_file = b.path("../../../common_lib/rtc/generic_rtc.zig"),
        .target = target,
        .optimize = optimize
    });

    const rtc = b.addModule("rtc", .{
        .root_source_file = b.path("../lib/rtc.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "crm", .module = crm },
            .{ .name = "bpr", .module = bpr },
            .{ .name = "pwc", .module = pwc },
            .{ .name = "generic_rtc", .module = generic_rtc }
        },
    });

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("../../lib/system_timer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const usb_device = b.addModule("usb_device", .{
        .root_source_file = b.path("../../../common_lib/usb/usb_device.zig"),
        .target = target,
        .optimize = optimize
    });

    const usbfs = b.addModule("usbfs", .{
        .root_source_file = b.path("../lib/usbfs.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "usb_device", .module = usb_device },
            .{ .name = "crm", .module = crm },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "interrupts", .module = interrupts },
        },
    });

    const usb_cdc = b.addModule("usb_cdc", .{
        .root_source_file = b.path("../../../common_lib/usb/usb_cdc.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "usb_device", .module = usb_device }
        },
    });

    const dma_sender = b.addModule("dma_sender", .{
        .root_source_file = b.path("../../../common_lib/dma_sender.zig"),
        .target = target,
        .optimize = optimize
    });

    const usb_cdc_impl = b.addModule("usb_cdc_impl", .{
        .root_source_file = b.path("../lib/usb/usb_cdc_impl.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "usbfs", .module = usbfs },
            .{ .name = "usb_device", .module = usb_device },
            .{ .name = "usb_cdc", .module = usb_cdc },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "dma_sender", .module = dma_sender },
        },
    });

    const scb = b.addModule("scb", .{
        .root_source_file = b.path("../../lib/scb.zig"),
        .target = target,
        .optimize = optimize
    });

    const scd4x = b.addModule("scd4x", .{
        .root_source_file = b.path("../../../common_lib/sensor/scd4x.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "system_timer", .module = system_timer }
        }
    });

    const veml7700 = b.addModule("veml7700", .{
        .root_source_file = b.path("../../../common_lib/sensor/veml7700.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "system_timer", .module = system_timer }
        }
    });

    const bme280 = b.addModule("bme280", .{
        .root_source_file = b.path("../../../common_lib/sensor/bme280.zig"),
        .target = target,
        .optimize = optimize
    });

    const tsl2591 = b.addModule("tsl2591", .{
        .root_source_file = b.path("../../../common_lib/sensor/tsl2591.zig"),
        .target = target,
        .optimize = optimize
    });

    const allocator = b.addModule("allocator", .{
        .root_source_file = b.path("../../lib/fb_allocator.zig"),
        .target = target,
        .optimize = optimize
    });

    const shell = b.addModule("shell", .{
        .root_source_file = b.path("../../../common_lib/shell.zig"),
        .target = target,
        .optimize = optimize
    });

    const utils = b.addModule("utils", .{
        .root_source_file = b.path("../../../common_lib/utils.zig"),
        .target = target,
        .optimize = optimize
    });

    const prng = b.addModule("prng", .{
        .root_source_file = b.path("../../lib/prng.zig"),
        .target = target,
        .optimize = optimize
    });

    const aes128 = b.addModule("aes128", .{
        .root_source_file = b.path("../../../common_lib/crypto/aes128.zig"),
        .target = target,
        .optimize = optimize
    });

    const i2c_commands = b.addModule("i2c_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/i2c_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell }
        }
    });

    const spi_commands = b.addModule("spi_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/spi_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "utils", .module = utils }
        }
    });

    const scd4x_commands = b.addModule("scd4x_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/scd4x_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "scd4x", .module = scd4x }
        }
    });

    const veml7700_commands = b.addModule("veml7700_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/veml7700_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "veml7700", .module = veml7700 }
        }
    });

    const bme280_commands = b.addModule("bme280_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/bme280_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "bme280", .module = bme280 }
        }
    });

    const tsl2591_commands = b.addModule("tsl2591_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/tsl2591_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "tsl2591", .module = tsl2591 }
        }
    });

    const trng_commands = b.addModule("trng_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/trng_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell }
        }
    });

    const crc_commands = b.addModule("crc_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/crc_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "utils", .module = utils }
        }
    });

    const rtc_commands = b.addModule("rtc_commands", .{
        .root_source_file = b.path("../lib/shell_commands/rtc_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "generic_rtc", .module = generic_rtc },
            .{ .name = "rtc", .module = rtc }
        }
    });

    const usart_writer = b.addModule("usart_writer", .{
        .root_source_file = b.path("../../../common_lib/usart_writer.zig"),
        .target = target,
        .optimize = optimize
    });

    const usb_writer = b.addModule("usb_writer", .{
        .root_source_file = b.path("../../../common_lib/usb_writer.zig"),
        .target = target,
        .optimize = optimize
    });

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("src/hal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "usart", .module = usart },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "usart_writer", .module = usart_writer },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "crm", .module = crm },
            .{ .name = "gpio", .module = gpio },
            .{ .name = "iomux", .module = iomux },
            .{ .name = "tmr", .module = tmr },
            .{ .name = "i2c", .module = i2c },
            .{ .name = "spi", .module = spi },
            .{ .name = "flash", .module = flash },
            .{ .name = "scd4x", .module = scd4x },
            .{ .name = "veml7700", .module = veml7700 },
            .{ .name = "bme280", .module = bme280 },
            .{ .name = "tsl2591", .module = tsl2591 },
            .{ .name = "shell", .module = shell },
            .{ .name = "scb", .module = scb },
            .{ .name = "wdt", .module = wdt },
            .{ .name = "rtc", .module = rtc },
            .{ .name = "dma", .module = dma },
            .{ .name = "dma_sender", .module = dma_sender },
        },
    });

    const system_commands = b.addModule("system_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/system_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "allocator", .module = allocator },
            .{ .name = "hal", .module = hal },
            .{ .name = "system_timer", .module = system_timer },
        }
    });

    const flash_commands = b.addModule("flash_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/flash_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "hal", .module = hal },
            .{ .name = "utils", .module = utils },
        }
    });

    const aes_commands = b.addModule("aes_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/aes_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "utils", .module = utils }
        }
    });

    const exe = b.addExecutable(.{
        .name = "at32f426_tests.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "hal", .module = hal },
                .{ .name = "shell", .module = shell },
                .{ .name = "i2c_commands", .module = i2c_commands },
                .{ .name = "scd4x_commands", .module = scd4x_commands },
                .{ .name = "veml7700_commands", .module = veml7700_commands },
                .{ .name = "bme280_commands", .module = bme280_commands },
                .{ .name = "tsl2591_commands", .module = tsl2591_commands },
                .{ .name = "spi_commands", .module = spi_commands },
                .{ .name = "trng_commands", .module = trng_commands },
                .{ .name = "prng", .module = prng },
                .{ .name = "system_commands", .module = system_commands },
                .{ .name = "flash_commands", .module = flash_commands },
                .{ .name = "aes_commands", .module = aes_commands },
                .{ .name = "crc_commands", .module = crc_commands },
                .{ .name = "rtc_commands", .module = rtc_commands },
                .{ .name = "aes128", .module = aes128 },
                .{ .name = "crc", .module = crc },
                .{ .name = "allocator", .module = allocator },
                .{ .name = "usart_writer", .module = usart_writer },
                .{ .name = "usb_cdc_impl", .module = usb_cdc_impl },
                .{ .name = "usb_writer", .module = usb_writer }
            },
        }),
    });

    exe.entry = .{ .symbol_name = "Reset_Handler" };
    exe.link_gc_sections = true;
    exe.function_sections = true;
    exe.data_sections = true;
    exe.link_gc_sections = true;
    //exe.lto = .full;                     // Whole-program optimization & inlining

    exe.root_module.addAssemblyFile(b.path("../startup_at32f403a_407.s"));
    exe.root_module.addAssemblyFile(b.path("../../lib/usb_utils.s"));

    exe.setLinkerScript(b.path("../AT32F403AxG_FLASH.ld"));

    b.installArtifact(exe);

    const size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    size_report.addArtifactArg(exe);

    b.getInstallStep().dependOn(&size_report.step);
}
