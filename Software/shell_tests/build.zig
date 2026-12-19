const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    const optimize = b.standardOptimizeOption(.{});

    const shell = b.addModule("shell", .{
        .root_source_file = b.path("src/shell.zig"),
        .target = target,
        .optimize = optimize
    });

    const exe = b.addExecutable(.{
        .name = "shell_tests",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "shell", .module = shell }
            },
        }),
        .use_llvm = true
    });

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    const shell_tests = b.addTest(.{
        .root_module = shell
    });

    const run_shell_tests = b.addRunArtifact(shell_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_shell_tests.step);
}
