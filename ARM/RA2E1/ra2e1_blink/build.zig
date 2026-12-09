const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .thumb,
        .os_tag = .freestanding,
        .abi = .eabi,
        .cpu_model = .{ .explicit = &std.Target.arm.cpu.cortex_m23 }
    });

    const optimize = b.standardOptimizeOption(.{});

    const cpu = b.addModule("cpu", .{
        .root_source_file = b.path("../lib/cpu.zig"),
        .target = target,
        .optimize = optimize
    });

    const sysc = b.addModule("sysc", .{
        .root_source_file = b.path("../lib/sysc.zig"),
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

    const gpt = b.addModule("gpt", .{
        .root_source_file = b.path("../lib/gpt.zig"),
        .target = target,
        .optimize = optimize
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

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("../../lib/system_timer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu }
        },
    });

    const usart_writer = b.addModule("usart_writer", .{
        .root_source_file = b.path("../../../common_lib/usart_writer.zig"),
        .target = target,
        .optimize = optimize
    });

    const board = b.addModule("board", .{
        .root_source_file = b.path("../lib/fpb_ra2e1.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "icu", .module = icu },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "cpu", .module = cpu },
            .{ .name = "port", .module = port },
            .{ .name = "gpt", .module = gpt },
            .{ .name = "agt", .module = agt },
            .{ .name = "nvic", .module = nvic },
            .{ .name = "sysc", .module = sysc },
            .{ .name = "sci", .module = sci },
            .{ .name = "mstp", .module = mstp },
            .{ .name = "usart_writer", .module = usart_writer },
        },
    });

    const exe = b.addExecutable(.{
        .name = "ra2e1_blink.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "board", .module = board },
                .{ .name = "icu", .module = icu },
                .{ .name = "cpu", .module = cpu },
                .{ .name = "gpt", .module = gpt },
                .{ .name = "agt", .module = agt },
                .{ .name = "nvic", .module = nvic },
                .{ .name = "sysc", .module = sysc },
                .{ .name = "mstp", .module = mstp },
                .{ .name = "system_timer", .module = system_timer },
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
