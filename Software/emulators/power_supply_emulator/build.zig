const std = @import("std");
const Translator = @import("translate_c").Translator;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const translate_c = b.dependency("translate_c", .{});

    const t: Translator = .init(b, translate_c, .{
         .c_source_file = b.path("src/gtk_include.h"),
         .target = target,
         .optimize = optimize,
    });

    const cflags = b.run(&.{ "pkg-config", "--cflags", "gtk4" });
    var it = std.mem.tokenizeAny(u8, cflags, " \n\r\t");
    while (it.next()) |flag| {
        if (std.mem.startsWith(u8, flag, "-I")) {
            t.addIncludePath(b.graph.cwdRelativePath(flag[2..]));
        }
    }

    const system_timer = b.addModule("system_timer", .{
        .root_source_file = b.path("src/system_timer.zig"),
        .target = target,
        .optimize = optimize
    });

    const font = b.addModule("font", .{
        .root_source_file = b.path("../../Embedded/common_lib/display/font.zig"),
        .target = target,
        .optimize = optimize
    });

    const font23 = b.addModule("font23", .{
        .root_source_file = b.path("../../Embedded/common_lib/display/fonts/jbMonoBold23.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "font", .module = font },
        }
    });

    const spi_lcd = b.addModule("spi_lcd", .{
        .root_source_file = b.path("../../Embedded/common_lib/display/spi_lcd.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "font", .module = font },
        }
    });

    const lcd = b.addModule("lcd", .{
        .root_source_file = b.path("../../Embedded/common_lib/display/lcd_st7789.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "spi_lcd", .module = spi_lcd },
            .{ .name = "system_timer", .module = system_timer },
        }
    });

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("src/hal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "lcd", .module = lcd },
        }
    });

    const display = b.addModule("display", .{
        .root_source_file = b.path("../../Embedded/common_lib/display/display.zig"),
        .target = target,
        .optimize = optimize
    });

    const ui = b.addModule("ui", .{
        .root_source_file = b.path("src/ui.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "lcd", .module = lcd },
            .{ .name = "font23", .module = font23 },
            .{ .name = "hal", .module = hal },
            .{ .name = "system_timer", .module = system_timer },
            .{ .name = "display", .module = display },
            .{ .name = "spi_lcd", .module = spi_lcd },
        }
    });

    const exe = b.addExecutable(.{
        .name = "power_supply_emulator",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "gtk", .module = t.mod },
                .{ .name = "ui", .module = ui },
                .{ .name = "hal", .module = hal },
            },
        }),
    });

    exe.root_module.link_libc = true;
    exe.root_module.linkSystemLibrary("gtk-4", .{});
    exe.root_module.linkSystemLibrary("gobject-2.0", .{});
    exe.root_module.linkSystemLibrary("gio-2.0", .{});
    exe.root_module.linkSystemLibrary("cairo", .{});

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    // A run step that will run the second test executable.
    const run_exe_tests = b.addRunArtifact(exe_tests);

    // A top level step for running all tests. dependOn can be called multiple
    // times and since the two run steps do not depend on one another, this will
    // make the two of them run in parallel.
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}
