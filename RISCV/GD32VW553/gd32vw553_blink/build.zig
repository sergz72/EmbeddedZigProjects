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
        .optimize = optimize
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
        }
    });

    const riscv_exe = b.addExecutable(.{
        .name = "gd32vw553_blink.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "cpu_timer", .module = cpu_timer },
                .{ .name = "board", .module = board },
                .{ .name = "timer", .module = timer },
                .{ .name = "cpu", .module = cpu },
                .{ .name = "eclic", .module = eclic },
                .{ .name = "interrupts", .module = interrupts },
                .{ .name = "rcu", .module = rcu },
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
