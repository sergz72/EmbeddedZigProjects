const std = @import("std");
const rv = std.Target.riscv;

pub fn build(b: *std.Build) !void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .riscv32,
        .os_tag = .freestanding,
        .abi = .eabi,
        .cpu_model = .{ .explicit = &rv.cpu.rv32imafdc },
        .cpu_features_add = rv.featureSet(&.{ .i, .m, .a, .c, .f, .d, .zicsr, .zifencei, .zba, .zbb, .zbc, .zbs }),
    });

    const optimize = b.standardOptimizeOption(.{});

    const struct_modify = b.addModule("modify_struct", .{
        .root_source_file = b.path("../../../common_lib/struct_modify.zig"),
        .target = target,
        .optimize = optimize
    });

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

    const handlers = b.addModule("handlers", .{
        .root_source_file = b.path("../lib/handlers.zig"),
        .target = target,
        .optimize = optimize
    });

    const interrupts = b.addModule("interrupts", .{
        .root_source_file = b.path("../lib/interrupts.zig"),
        .target = target,
        .optimize = optimize
    });

    const eclic = b.addModule("eclic", .{
        .root_source_file = b.path("../lib/eclic.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "interrupts", .module = interrupts },
        },
    });

    const rcu = b.addModule("rcu", .{
        .root_source_file = b.path("../lib/rcu.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
        },
    });

    const csrs = b.addModule("csrs", .{
        .root_source_file = b.path("../lib/csrs.zig"),
        .target = target,
        .optimize = optimize
    });

    const usart = b.addModule("usart", .{
        .root_source_file = b.path("../lib/usart.zig"),
        .target = target,
        .optimize = optimize
    });

    const timer = b.addModule("timer", .{
        .root_source_file = b.path("../lib/timer.zig"),
        .target = target,
        .optimize = optimize
    });

    const fmc = b.addModule("fmc", .{
        .root_source_file = b.path("../lib/fmc.zig"),
        .target = target,
        .optimize = optimize
    });

    const trng = b.addModule("trng", .{
        .root_source_file = b.path("../lib/trng.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "rcu", .module = rcu },
        },
    });

    const cau = b.addModule("cau", .{
        .root_source_file = b.path("../lib/cau.zig"),
        .target = target,
        .optimize = optimize
    });

    const crc = b.addModule("crc", .{
        .root_source_file = b.path("../lib/crc.zig"),
        .target = target,
        .optimize = optimize
    });

    const dma = b.addModule("dma", .{
        .root_source_file = b.path("../lib/dma.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "interrupts", .module = interrupts },
        },
    });

    const pmu = b.addModule("pmu", .{
        .root_source_file = b.path("../lib/pmu.zig"),
        .target = target,
        .optimize = optimize
    });

    const i2c = b.addModule("i2c", .{
        .root_source_file = b.path("../lib/i2c.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
            .{ .name = "struct_modify", .module = struct_modify }
        },
    });

    const spi = b.addModule("spi", .{
        .root_source_file = b.path("../lib/spi.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const fwdgt = b.addModule("fwdgt", .{
        .root_source_file = b.path("../lib/fwdgt.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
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
            .{ .name = "rcu", .module = rcu },
            .{ .name = "pmu", .module = pmu },
            .{ .name = "generic_rtc", .module = generic_rtc }
        },
    });

    const cpu_timer = b.addModule("cpu_timer", .{
        .root_source_file = b.path("../lib/cpu_timer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "eclic", .module = eclic },
            .{ .name = "cpu", .module = cpu },
        },
    });

    const usart_writer = b.addModule("usart_writer", .{
        .root_source_file = b.path("../../../common_lib/usart_writer.zig"),
        .target = target,
        .optimize = optimize
    });

    const dma_sender = b.addModule("dma_sender", .{
        .root_source_file = b.path("../../../common_lib/dma_sender.zig"),
        .target = target,
        .optimize = optimize
    });

    const board = b.addModule("board", .{
        .root_source_file = b.path("../lib/board_aliexpress.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "gpio", .module = gpio },
            .{ .name = "handlers", .module = handlers },
            .{ .name = "eclic", .module = eclic },
            .{ .name = "csrs", .module = csrs },
            .{ .name = "rcu", .module = rcu },
            .{ .name = "usart", .module = usart },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "usart_writer", .module = usart_writer },
            .{ .name = "dma_sender", .module = dma_sender },
            .{ .name = "dma", .module = dma },
            .{ .name = "system_timer", .module = cpu_timer },
        }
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

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("src/hal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "eclic", .module = eclic },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "board", .module = board },
            .{ .name = "timer", .module = timer },
            .{ .name = "rcu", .module = rcu },
            .{ .name = "cpu_timer", .module = cpu_timer },
            .{ .name = "shell", .module = shell },
            .{ .name = "fmc", .module = fmc },
            .{ .name = "trng", .module = trng },
            .{ .name = "rtc", .module = rtc },
            .{ .name = "i2c", .module = i2c },
            .{ .name = "spi", .module = spi },
            .{ .name = "fwdgt", .module = fwdgt },
            .{ .name = "gpio", .module = gpio },
        }
    });

    const system_commands = b.addModule("system_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/system_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "allocator", .module = allocator },
            .{ .name = "hal", .module = hal },
            .{ .name = "system_timer", .module = cpu_timer },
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

    const trng_commands = b.addModule("trng_commands", .{
        .root_source_file = b.path("../../../common_lib/shell_commands/trng_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell }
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
            .{ .name = "rtc", .module = rtc },
            .{ .name = "generic_rtc", .module = generic_rtc }
        }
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

    const riscv_exe = b.addExecutable(.{
        .name = "gd32vw553_tests.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "board", .module = board },
                .{ .name = "hal", .module = hal },
                .{ .name = "shell", .module = shell },
                .{ .name = "allocator", .module = allocator },
                .{ .name = "usart_writer", .module = usart_writer },
                .{ .name = "system_commands", .module = system_commands },
                .{ .name = "flash_commands", .module = flash_commands },
                .{ .name = "trng_commands", .module = trng_commands },
                .{ .name = "trng", .module = trng },
                .{ .name = "cau", .module = cau },
                .{ .name = "aes_commands", .module = aes_commands },
                .{ .name = "crc", .module = crc },
                .{ .name = "crc_commands", .module = crc_commands },
                .{ .name = "rtc_commands", .module = rtc_commands },
                .{ .name = "i2c_commands", .module = i2c_commands },
                .{ .name = "spi_commands", .module = spi_commands }
            },
        }),
    });

    riscv_exe.link_gc_sections = true;
    riscv_exe.function_sections = true;
    riscv_exe.data_sections = true;
    //riscv_exe.lto = .full;                     // Whole-program optimization & inlining

    riscv_exe.root_module.addAssemblyFile(b.path("../start.S"));
    riscv_exe.root_module.addAssemblyFile(b.path("../entry.S"));

    riscv_exe.setLinkerScript(b.path("../GD32VW553xM.lds"));

    b.installArtifact(riscv_exe);

    const riscv_size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    riscv_size_report.addArtifactArg(riscv_exe);

    b.getInstallStep().dependOn(&riscv_size_report.step);
}
