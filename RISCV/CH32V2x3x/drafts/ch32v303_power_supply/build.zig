const std = @import("std");
const rv = std.Target.riscv;

pub fn build(b: *std.Build) !void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .riscv32,
        .os_tag = .freestanding,
        .abi = .eabi,
        .cpu_model = .{ .explicit = &rv.cpu.rv32imafc },
        .cpu_features_add = rv.featureSet(&.{ .i, .m, .a, .c, .f, .xwchc, .zicsr, .zifencei }),
    });

    const optimize = b.standardOptimizeOption(.{});

    const cpu = b.addModule("cpu", .{
        .root_source_file = b.path("../lib/cpu.zig"),
        .target = target,
        .optimize = optimize
    });

    const rcc = b.addModule("rcc", .{
        .root_source_file = b.path("../lib/rcc.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const gpio_common = b.addModule("gpio_common", .{
        .root_source_file = b.path("../../ch32lib/gpio_common.zig"),
        .target = target,
        .optimize = optimize
    });

    const gpio = b.addModule("gpio", .{
        .root_source_file = b.path("../lib/gpio.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "gpio_common", .module = gpio_common }
        },
    });

    const afio = b.addModule("afio", .{
        .root_source_file = b.path("../lib/afio.zig"),
        .target = target,
        .optimize = optimize
    });

    const pfic = b.addModule("pfic", .{
        .root_source_file = b.path("../../ch32lib/pfic.zig"),
        .target = target,
        .optimize = optimize
    });

    const interrupts = b.addModule("interrupts", .{
        .root_source_file = b.path("../lib/interrupts.zig"),
        .target = target,
        .optimize = optimize
    });

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("../../ch32lib/system_timer64.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
            .{ .name = "pfic", .module = pfic }
        },
    });

    const timer = b.addModule("timer", .{
        .root_source_file = b.path("../lib/timer.zig"),
        .target = target,
        .optimize = optimize
    });

    const flash = b.addModule("flash", .{
        .root_source_file = b.path("../lib/flash.zig"),
        .target = target,
        .optimize = optimize
    });

    const iwdg = b.addModule("iwdg", .{
        .root_source_file = b.path("../lib/iwdg.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const adc = b.addModule("adc", .{
        .root_source_file = b.path("../lib/adc.zig"),
        .target = target,
        .optimize = optimize
    });

    const dac = b.addModule("dac", .{
        .root_source_file = b.path("../lib/dac.zig"),
        .target = target,
        .optimize = optimize
    });

    const opamp = b.addModule("opa", .{
        .root_source_file = b.path("../lib/opa.zig"),
        .target = target,
        .optimize = optimize
    });

    const spi = b.addModule("spi", .{
        .root_source_file = b.path("../lib/spi.zig"),
        .target = target,
        .optimize = optimize
    });

    const dma = b.addModule("dma", .{
        .root_source_file = b.path("../lib/dma.zig"),
        .target = target,
        .optimize = optimize
    });

    const board = b.addModule("board", .{
        .root_source_file = b.path("../lib/weact_board.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "gpio", .module = gpio },
            .{ .name = "rcc", .module = rcc },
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
            .{ .name = "rcc", .module = rcc },
            .{ .name = "gpio", .module = gpio },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "pfic", .module = pfic },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "usb_device", .module = usb_device },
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
        .root_source_file = b.path("../lib/usb/usb_cdc_impl_fs.zig"),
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

    const usb_writer = b.addModule("usb_writer", .{
        .root_source_file = b.path("../../../common_lib/usb_writer.zig"),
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

    const font = b.addModule("font", .{
        .root_source_file = b.path("../../../common_lib/display/font.zig"),
        .target = target,
        .optimize = optimize
    });

    const font20 = b.addModule("font20", .{
        .root_source_file = b.path("../../../common_lib/display/fonts/jbMonoBold20.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "font", .module = font },
        }
    });

    const spi_lcd = b.addModule("spi_lcd", .{
        .root_source_file = b.path("../../../common_lib/display/spi_lcd.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "font", .module = font },
        }
    });

    const lcd = b.addModule("lcd", .{
        .root_source_file = b.path("../../../common_lib/display/lcd_st7789.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "spi_lcd", .module = spi_lcd },
            .{ .name = "system_timer", .module = system_timer },
        }
    });

    const ws2812 = b.addModule("ws2812", .{
        .root_source_file = b.path("../../../common_lib/ws2812_gpio_dma.zig"),
        .target = target,
        .optimize = optimize
    });

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("src/hal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "rcc", .module = rcc },
            .{ .name = "gpio", .module = gpio },
            .{ .name = "afio", .module = afio },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "timer", .module = timer },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "pfic", .module = pfic },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "shell", .module = shell },
            .{ .name = "iwdg", .module = iwdg },
            .{ .name = "flash", .module = flash },
            .{ .name = "board", .module = board },
            .{ .name = "adc", .module = adc },
            .{ .name = "dac", .module = dac },
            .{ .name = "opa", .module = opamp },
            .{ .name = "spi", .module = spi },
            .{ .name = "dma", .module = dma },
            .{ .name = "ws2812", .module = ws2812 },
        },
    });

    const display = b.addModule("display", .{
        .root_source_file = b.path("../../../common_lib/display/display.zig"),
        .target = target,
        .optimize = optimize
    });

    const ui = b.addModule("ui", .{
        .root_source_file = b.path("src/ui.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "lcd", .module = lcd },
            .{ .name = "font20", .module = font20 },
            .{ .name = "hal", .module = hal },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "display", .module = display },
            .{ .name = "spi_lcd", .module = spi_lcd },
        }
    });

    const utils = b.addModule("utils", .{
        .root_source_file = b.path("../../../common_lib/utils.zig"),
        .target = target,
        .optimize = optimize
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

    const spi_commands = b.addModule("spi_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/spi_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "utils", .module = utils },
        }
    });

    const ws2812_commands = b.addModule("ws2812_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/ws2812_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "ws2812", .module = ws2812 },
            .{ .name = "hal", .module = hal }
        }
    });

    const adc_commands = b.addModule("adc_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/adc_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "hal", .module = hal }
        }
    });

    const dac_commands = b.addModule("dac_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/dac_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "hal", .module = hal }
        }
    });

    const riscv_exe = b.addExecutable(.{
        .name = "ch32v303_power_supply.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "hal", .module = hal },
                .{ .name = "shell", .module = shell },
                .{ .name = "allocator", .module = allocator },
                .{ .name = "system_commands", .module = system_commands },
                .{ .name = "usb_cdc_impl", .module = usb_cdc_impl },
                .{ .name = "usb_writer", .module = usb_writer },
                .{ .name = "system_timer", .module = system_timer },
                .{ .name = "lcd", .module = lcd },
                .{ .name = "ui", .module = ui },
                .{ .name = "spi_commands", .module = spi_commands },
                .{ .name = "ws2812_commands", .module = ws2812_commands },
                .{ .name = "adc_commands", .module = adc_commands },
                .{ .name = "dac_commands", .module = dac_commands },
            },
        }),
    });

    riscv_exe.link_gc_sections = true;
    riscv_exe.function_sections = true;
    riscv_exe.data_sections = true;
    //riscv_exe.lto = .full;                     // Whole-program optimization & inlining

    riscv_exe.root_module.addAssemblyFile(b.path("../startup_ch32v30x_D8.S"));

    riscv_exe.setLinkerScript(b.path("../Link_3x_cb.ld"));

    b.installArtifact(riscv_exe);

    const riscv_size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    riscv_size_report.addArtifactArg(riscv_exe);

    b.getInstallStep().dependOn(&riscv_size_report.step);
}
