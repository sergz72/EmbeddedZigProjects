const std = @import("std");
const rv = std.Target.riscv;

pub fn build(b: *std.Build) !void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .riscv32,
        .os_tag = .freestanding,
        .abi = .eabi,
        .cpu_model = .{ .explicit = &rv.cpu.rv32imc },
        .cpu_features_add = rv.featureSet(&.{ .i, .m, .c, .zicsr, .zifencei }),
    });

    const optimize = b.standardOptimizeOption(.{});

    const cpu = b.addModule("cpu", .{
        .root_source_file = b.path("../../ch32lib/cpu.zig"),
        .target = target,
        .optimize = optimize
    });

    const gpio = b.addModule("gpio", .{
        .root_source_file = b.path("../lib/gpio.zig"),
        .target = target,
        .optimize = optimize
    });

    const io_mux = b.addModule("io_mux", .{
        .root_source_file = b.path("../lib/io_mux.zig"),
        .target = target,
        .optimize = optimize
    });

    const rtc_ctrl = b.addModule("rtc_ctrl", .{
        .root_source_file = b.path("../lib/rtc_cntl.zig"),
        .target = target,
        .optimize = optimize
    });

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("../lib/systimer.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "cpu", .module = cpu },
        },
    });

    const timg = b.addModule("timg", .{
        .root_source_file = b.path("../lib/timg.zig"),
        .target = target,
        .optimize = optimize
    });

    const riscv_exe = b.addExecutable(.{
        .name = "esp32c3_blink.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "gpio", .module = gpio },
                .{ .name = "io_mux", .module = io_mux },
                .{ .name = "system_timer", .module = system_timer },
                .{ .name = "timg", .module = timg },
                .{ .name = "rtc_ctrl", .module = rtc_ctrl },
            },
        }),
    });

    riscv_exe.link_gc_sections = true;
    riscv_exe.function_sections = true;
    riscv_exe.data_sections = true;
    //riscv_exe.lto = .full;                     // Whole-program optimization & inlining

    riscv_exe.root_module.addAssemblyFile(b.path("../start.S"));

    riscv_exe.setLinkerScript(b.path("../Link.ld"));

    b.installArtifact(riscv_exe);

    const riscv_size_report = b.addSystemCommand(&.{ "llvm-size-22" });
    riscv_size_report.addArtifactArg(riscv_exe);

    const riscv_bin_create = b.addSystemCommand(&.{ "llvm-objcopy-22" });
    riscv_bin_create.addArg("-Obinary");
    riscv_bin_create.addArtifactArg(riscv_exe);
    riscv_bin_create.addFileArg(b.path("zig-out/bin/esp32c3_blink.bin"));

    b.getInstallStep().dependOn(&riscv_size_report.step);
    b.getInstallStep().dependOn(&riscv_bin_create.step);
}
