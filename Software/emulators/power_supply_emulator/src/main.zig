const std = @import("std");
const gtk = @import("gtk");
const ui = @import("ui");
const hal = @import("hal");

const LED_SIZE = 40;
const ZOOM = 4;
const TIMER_DELAY = 100; // in milliseconds

var led_area: *gtk.GtkWidget = undefined;

fn drawCb (area: [*c]gtk.GtkDrawingArea,
            cr: ?*gtk.cairo_t,
            width: c_int,
            height: c_int,
            data: gtk.gpointer) callconv(.c) void {
    _ = area;
    _ = width;
    _ = height;
    _ = data;
    gtk.cairo_set_source_rgb (cr, 0, 0, 0);
    gtk.cairo_paint (cr);
    for (0..hal.LCD_HEIGHT) |y| {
        for (0..hal.LCD_WIDTH) |x| {
            const color = hal.getLcdBufferColor(x, y);
            const r = (color >> 3) & 0x1F;
            const g = ((color & 7) << 3) | (color >> 13);
            const b = (color >> 8) & 0x1F;
            //std.debug.print("Color: {}, r: {}, g: {}, b: {}\n", .{color, r, g, b});
            gtk.cairo_set_source_rgb (cr, @as(f64, @floatFromInt(r)) / 31.0, @as(f64, @floatFromInt(g)) / 63.0, @as(f64, @floatFromInt(b)) / 31.0);
            gtk.cairo_rectangle (cr, @floatFromInt(x * ZOOM + ZOOM/2), @floatFromInt(y * ZOOM + ZOOM/2), ZOOM, ZOOM);
            gtk.cairo_fill(cr);
        }
    }
    gtk.cairo_fill(cr);
}

fn drawLedsCb (area: [*c]gtk.GtkDrawingArea,
            cr: ?*gtk.cairo_t,
            width: c_int,
            height: c_int,
            data: gtk.gpointer) callconv(.c) void {
    _ = area;
    _ = width;
    _ = height;
    _ = data;
    gtk.cairo_set_source_rgb (cr, 1, 1, 1);
    gtk.cairo_paint (cr);
    gtk.cairo_set_source_rgb (cr, hal.led_r, hal.led_g,  0);
    gtk.cairo_rectangle (cr, 0, 0, LED_SIZE, LED_SIZE);
    gtk.cairo_fill(cr);
}

fn timeHandler(widget: *gtk.GtkWidget) callconv(.c) gtk.gboolean {
    ui.processTimerEvent();
    gtk.gtk_widget_queue_draw(widget);
    gtk.gtk_widget_queue_draw(led_area);
    return 1;
}

fn button1Event(widget: *gtk.GtkWidget, data: gtk.gpointer) callconv(.c) void {
    _ = widget;
    _ = data;
    hal.keyboard_status = .k1;
}

fn button2Event(widget: *gtk.GtkWidget, data: gtk.gpointer) callconv(.c) void {
    _ = widget;
    _ = data;
    hal.keyboard_status = .k2;
}

fn button3Event(widget: *gtk.GtkWidget, data: gtk.gpointer) callconv(.c) void {
    _ = widget;
    _ = data;
    hal.keyboard_status = .k3;
}

fn button4Event(widget: *gtk.GtkWidget, data: gtk.gpointer) callconv(.c) void {
    _ = widget;
    _ = data;
    hal.keyboard_status = .k4;
}

fn activate(app: *gtk.GtkApplication, _: gtk.gpointer) callconv(.c) void {
    const window: *gtk.GtkWidget = gtk.gtk_application_window_new(app);
    const w: *gtk.GtkWindow = @ptrCast(window);

    gtk.gtk_window_set_title(w, "Window");

    gtk.gtk_window_set_resizable(w, gtk.FALSE);
    gtk.gtk_widget_set_size_request (window, ZOOM * hal.LCD_WIDTH + 100, ZOOM * hal.LCD_HEIGHT);

    const hbox = gtk.gtk_box_new (gtk.GTK_ORIENTATION_HORIZONTAL, 0);
    const hb: *gtk.GtkBox = @ptrCast(hbox);
    gtk.gtk_window_set_child (w, hbox);

    const drawing_area = gtk.gtk_drawing_area_new ();
    const da: *gtk.GtkDrawingArea = @ptrCast(drawing_area);
    gtk.gtk_widget_set_size_request (drawing_area, ZOOM * hal.LCD_WIDTH, ZOOM * hal.LCD_HEIGHT);

    gtk.gtk_box_append (hb, drawing_area);

    gtk.gtk_drawing_area_set_draw_func (da, drawCb, null, null);

    const vbox = gtk.gtk_box_new (gtk.GTK_ORIENTATION_VERTICAL, 0);
    const vb: *gtk.GtkBox = @ptrCast(vbox);
    gtk.gtk_box_append (hb, vbox);

    const vbox_up = gtk.gtk_box_new (gtk.GTK_ORIENTATION_VERTICAL, 0);
    const vbu: *gtk.GtkBox = @ptrCast(vbox_up);
    gtk.gtk_box_append (vb, vbox_up);

    led_area = gtk.gtk_drawing_area_new ();
    const la: *gtk.GtkDrawingArea = @ptrCast(led_area);
    gtk.gtk_widget_set_size_request (led_area, LED_SIZE * 2, LED_SIZE * 2);
    gtk.gtk_box_append (vbu, led_area);
    gtk.gtk_widget_set_vexpand (vbox_up, 1);
    gtk.gtk_drawing_area_set_draw_func (la, drawLedsCb, null, null);

    const vbox_down = gtk.gtk_box_new (gtk.GTK_ORIENTATION_VERTICAL, 0);
    const vbd: *gtk.GtkBox = @ptrCast(vbox_down);
    gtk.gtk_box_append (vb, vbox_down);
    gtk.gtk_widget_set_hexpand (vbox_down, 1);
    gtk.gtk_widget_set_valign (vbox_down, gtk.GTK_ALIGN_END);

    const button1 = gtk.gtk_button_new_with_label ("1");
    _ = gtk.g_signal_connect_data (button1, "clicked", @ptrCast(&button1Event), null, null, 0);
    gtk.gtk_box_append (vbd, button1);
    const button2 = gtk.gtk_button_new_with_label ("2");
    _ = gtk.g_signal_connect_data (button2, "clicked", @ptrCast(&button2Event), null, null, 0);
    gtk.gtk_box_append (vbd, button2);
    const button3 = gtk.gtk_button_new_with_label ("3");
    _ = gtk.g_signal_connect_data (button3, "clicked", @ptrCast(&button3Event), null, null, 0);
    gtk.gtk_box_append (vbd, button3);
    const button4 = gtk.gtk_button_new_with_label ("4");
    _ = gtk.g_signal_connect_data (button4, "clicked", @ptrCast(&button4Event), null, null, 0);
    gtk.gtk_box_append (vbd, button4);

    gtk.gtk_window_present(w);

    _ = gtk.g_timeout_add(TIMER_DELAY, @ptrCast(&timeHandler), drawing_area);
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    
    try ui.init(a);

    const app = gtk.gtk_application_new("org.sz.power_supply_emulator", gtk.G_APPLICATION_DEFAULT_FLAGS);
    defer gtk.g_object_unref(app);

    _ = gtk.g_signal_connect_data(app, "activate", @ptrCast(&activate), null, null, 0);
    _ = gtk.g_application_run(@ptrCast(app), 0, null);
}
