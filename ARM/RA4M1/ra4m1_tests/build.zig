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

    const system = b.addModule("system", .{
        .root_source_file = b.path("../lib/system.zig"),
        .target = target,
        .optimize = optimize
    });

    const mstp = b.addModule("mstp", .{
        .root_source_file = b.path("../lib/mstp.zig"),
        .target = target,
        .optimize = optimize
    });

    const port = b.addModule("port", .{
        .root_source_file = b.path("../lib/port.zig"),
        .target = target,
        .optimize = optimize
    });

    const nvic = b.addModule("nvic", .{
        .root_source_file = b.path("../../lib/nvic.zig"),
        .target = target,
        .optimize = optimize
    });

    const icu = b.addModule("icu", .{
        .root_source_file = b.path("../lib/icu.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "nvic", .module = nvic }
        },
    });

    const agt = b.addModule("agt", .{
        .root_source_file = b.path("../lib/agt.zig"),
        .target = target,
        .optimize = optimize
    });

    const sci = b.addModule("sci", .{
        .root_source_file = b.path("../lib/sci.zig"),
        .target = target,
        .optimize = optimize
    });

    const cac = b.addModule("cac", .{
        .root_source_file = b.path("../lib/cac.zig"),
        .target = target,
        .optimize = optimize
    });

    const dmac = b.addModule("dmac", .{
        .root_source_file = b.path("../lib/dmac.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "system", .module = system },
            .{ .name = "icu", .module = icu }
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

    const scb = b.addModule("scb", .{
        .root_source_file = b.path("../../lib/scb.zig"),
        .target = target,
        .optimize = optimize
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
        .root_source_file = b.path("../lib/weact_board.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "icu", .module = icu },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "port", .module = port },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "system", .module = system },
            .{ .name = "sci", .module = sci },
            .{ .name = "mstp", .module = mstp },
            .{ .name = "usart_writer", .module = usart_writer },
            .{ .name = "dmac", .module = dmac },
            .{ .name = "dma_sender", .module = dma_sender }
        },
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

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("src/hal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "board", .module = board },
            .{ .name = "icu", .module = icu },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "agt", .module = agt },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "system", .module = system },
            .{ .name = "mstp", .module = mstp },
            .{ .name = "shell", .module = shell },
            .{ .name = "scb", .module = scb },
            .{ .name = "dmac", .module = dmac },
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

    const cac_commands = b.addModule("cac_commands", .{
        .root_source_file = b.path("../lib/shell_commands/cac_commands.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "shell", .module = shell },
            .{ .name = "cac", .module = cac }
        }
    });

    const exe = b.addExecutable(.{
        .name = "ra4m1_tests.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "board", .module = board },
                .{ .name = "hal", .module = hal },
                .{ .name = "usart_writer", .module = usart_writer },
                .{ .name = "allocator", .module = allocator },
                .{ .name = "shell", .module = shell },
                .{ .name = "cac_commands", .module = cac_commands },
                .{ .name = "system_commands", .module = system_commands }
            },
        }),
    });

    exe.link_gc_sections = true;
    exe.function_sections = true;
    exe.data_sections = true;
    //exe.lto = .full;                     // Whole-program optimization & inlining

    exe.root_module.addAssemblyFile(b.path("../startup.S"));

    exe.setLinkerScript(b.path("../Link.ld"));

    b.installArtifact(exe);

    const size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    size_report.addArtifactArg(exe);

    b.getInstallStep().dependOn(&size_report.step);
}
