const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{});
    const target = b.standardTargetOptions(.{});

    const hal = b.addModule("hal", .{
        .root_source_file = b.path("mock_hal.zig"),
        .target = target,
        .optimize = optimize,
    });

    const hub75_pins = b.addModule("hub75_pins", .{
        .root_source_file = b.path("hub75_pins.zig"),
        .target = target,
        .optimize = optimize
    });

    const hub75 = b.addModule("hub75", .{
        .root_source_file = b.path("../hub75.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "hub75_pins", .module = hub75_pins },
        },
    });

    const init_image = b.addModule("init_image", .{
        .root_source_file = b.path("../init_image64x64.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "hub75", .module = hub75 },
        },
    });

    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("../hub75_commands.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "hal", .module = hal },
                .{ .name = "hub75", .module = hub75 },
                .{ .name = "init_image", .module = init_image },
            },
        }),
    });

    const run = b.addRunArtifact(tests);
    b.step("test", "Run hub75_commands unit tests").dependOn(&run.step);
}
