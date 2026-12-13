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

    const port = b.addModule("port", .{
        .root_source_file = b.path("../lib/port.zig"),
        .target = target,
        .optimize = optimize
    });

    const gclk = b.addModule("gclk", .{
        .root_source_file = b.path("../lib/gclk.zig"),
        .target = target,
        .optimize = optimize
    });

    const mclk = b.addModule("mclk", .{
        .root_source_file = b.path("../lib/mclk.zig"),
        .target = target,
        .optimize = optimize
    });

    const pm = b.addModule("pm", .{
        .root_source_file = b.path("../lib/pm.zig"),
        .target = target,
        .optimize = optimize
    });

    const sercom = b.addModule("sercom", .{
        .root_source_file = b.path("../lib/sercom.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "port", .module = port }
        },
    });

    const tc = b.addModule("tc", .{
        .root_source_file = b.path("../lib/tc.zig"),
        .target = target,
        .optimize = optimize
    });

    const dmac = b.addModule("dmac", .{
        .root_source_file = b.path("../lib/dmac.zig"),
        .target = target,
        .optimize = optimize
    });

    const cmcc = b.addModule("cmcc", .{
        .root_source_file = b.path("../lib/cmcc.zig"),
        .target = target,
        .optimize = optimize
    });

    const osc32kctrl = b.addModule("osc32kctrl", .{
        .root_source_file = b.path("../lib/osc32kctrl.zig"),
        .target = target,
        .optimize = optimize
    });

    const oscctrl = b.addModule("oscctrl", .{
        .root_source_file = b.path("../lib/oscctrl.zig"),
        .target = target,
        .optimize = optimize
    });

    const nvic = b.addModule("nvic", .{
        .root_source_file = b.path("../../lib/nvic.zig"),
        .target = target,
        .optimize = optimize
    });

    const interrupts = b.addModule("interrupts", .{
        .root_source_file = b.path("../lib/interrupts.zig"),
        .target = target,
        .optimize = optimize
    });

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("../../lib/system_timer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
            .{ .name = "nvic", .module = nvic }
        },
    });

    const dma_sender = b.addModule("dma_sender", .{
        .root_source_file = b.path("../../../common_lib/dma_sender.zig"),
        .target = target,
        .optimize = optimize
    });

    const usart_writer = b.addModule("usart_writer", .{
        .root_source_file = b.path("../../../common_lib/usart_writer.zig"),
        .target = target,
        .optimize = optimize
    });

    const board = b.addModule("board", .{
        .root_source_file = b.path("../lib/curiosity_nano.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "gclk", .module = gclk },
            .{ .name = "pm", .module = pm },
            .{ .name = "sercom", .module = sercom },
            .{ .name = "port", .module = port },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "interrupts", .module = interrupts },
            .{ .name = "mclk", .module = mclk },
            .{ .name = "dmac", .module = dmac },
            .{ .name = "cmcc", .module = cmcc },
            .{ .name = "dma_sender", .module = dma_sender },
            .{ .name = "osc32kctrl", .module = osc32kctrl },
            .{ .name = "oscctrl", .module = oscctrl },
            .{ .name = "usart_writer", .module = usart_writer }
        },
    });

    const exe = b.addExecutable(.{
        .name = "atsame51j20_blink.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "gclk", .module = gclk },
                .{ .name = "tc", .module = tc },
                .{ .name = "cpu", .module = cpu },
                .{ .name = "nvic", .module = nvic },
                .{ .name = "interrupts", .module = interrupts },
                .{ .name = "board", .module = board },
                .{ .name = "mclk", .module = mclk }
            },
        }),
    });

    exe.entry = .{ .symbol_name = "Reset_Handler" };
    exe.link_gc_sections = true;
    exe.function_sections = true;
    exe.data_sections = true;
    //exe.lto = .full;                     // Whole-program optimization & inlining

    exe.root_module.addAssemblyFile(b.path("../startup_same51j20a.s"));

    exe.setLinkerScript(b.path("../same51j20a_flash.ld"));

    b.installArtifact(exe);

    const size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    size_report.addArtifactArg(exe);

    b.getInstallStep().dependOn(&size_report.step);
}
