const std = @import("std");
const gtk = @import("gtk");
const Io = std.Io;


fn activate(app: *gtk.GtkApplication, _: gtk.gpointer) callconv(.c) void {
    const window: *gtk.GtkWidget = gtk.gtk_application_window_new(app);

    const w: *gtk.GtkWindow = @ptrCast(window);
    gtk.gtk_window_set_title(w, "Window");
    gtk.gtk_window_present(w);
}

pub fn main(init: std.process.Init) !void {
    _ = init;
    const app = gtk.gtk_application_new("org.sz.power_supply_emulator", gtk.G_APPLICATION_DEFAULT_FLAGS);
    defer gtk.g_object_unref(app);

    _ = gtk.g_signal_connect_data(app, "activate", @ptrCast(&activate), null, null, 0);
    _ = gtk.g_application_run(@ptrCast(app), 0, null);
}
