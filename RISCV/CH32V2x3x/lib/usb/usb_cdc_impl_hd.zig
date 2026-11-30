const std = @import("std");
const usbhd = @import("usbhd");
const usb_device = @import("usb_device");
const usb_cdc = @import("usb_cdc");
const system_timer = @import("system_timer");
const dma_sender = @import("dma_sender");

const device_init = usb_cdc.buildDeviceInit(&endpointStatus, &haltEp);

var device = usb_device.Device{
    .init = &device_init
};

var rx_callback: *const fn (data: []const u8) void = undefined;

var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usbDmaStart,
    .delayms = system_timer.delayms,
};

pub var ep1_buffer: [usb_device.USB_FS_MAX_PACKET_SIZE]u8 align(4) = undefined;
pub var ep2_buffer: [usb_device.USB_FS_MAX_PACKET_SIZE]u8 align(4) = undefined;
pub var ep3_buffer: [usb_device.USB_FS_MAX_PACKET_SIZE]u8 align(4) = undefined;

fn endpointStatus(endpoint: u8) usb_device.EndpointStatus {
    return switch (endpoint) {
        0x80 + usb_cdc.INTERRUPT_ENDPOINT => usbhd.getEndpointTxStatus(usb_cdc.INTERRUPT_ENDPOINT),
        usb_cdc.DATA_IN_ENDPOINT => usbhd.getEndpointRxStatus(usb_cdc.DATA_IN_ENDPOINT),
        0x80 + usb_cdc.DATA_OUT_ENDPOINT => usbhd.getEndpointTxStatus(usb_cdc.DATA_OUT_ENDPOINT),
        else => .invalid_request
    };
}

fn haltEp(endpoint: u8, halt: bool) bool {
    switch (endpoint) {
        0x80 + usb_cdc.INTERRUPT_ENDPOINT => usbhd.haltEndpointTx(usb_cdc.INTERRUPT_ENDPOINT, halt),
        usb_cdc.DATA_IN_ENDPOINT => usbhd.haltEndpointRx(usb_cdc.DATA_IN_ENDPOINT, halt),
        0x80 + usb_cdc.DATA_OUT_ENDPOINT => usbhd.haltEndpointTx(usb_cdc.DATA_OUT_ENDPOINT, halt),
        else => return false
    }
    return true;
}

fn epReset() void {
    usbhd.setEndpointRxAuto(usb_cdc.DATA_IN_ENDPOINT, .ack);
    usbhd.setEndpointTxAuto(usb_cdc.INTERRUPT_ENDPOINT, .nak);
    usbhd.setEndpointTxLength(usb_cdc.INTERRUPT_ENDPOINT, 0);
    usbhd.setEndpointTxAuto(usb_cdc.DATA_OUT_ENDPOINT, .nak);
    usbhd.setEndpointTxLength(usb_cdc.DATA_OUT_ENDPOINT, 0);
}

pub fn init(callback: *const fn (data: []const u8) void, buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    try dma_sender_instance.init(buffer_size, allocator);
    usbhd.devicePreinit();
    rx_callback = callback;
    usbhd.enableEndpoint(usb_cdc.INTERRUPT_ENDPOINT, false, true);
    usbhd.enableEndpoint(usb_cdc.DATA_IN_ENDPOINT, true, false);
    usbhd.enableEndpoint(usb_cdc.DATA_OUT_ENDPOINT, false, true);
    usbhd.setEndpointTxDma(usb_cdc.INTERRUPT_ENDPOINT, @intFromPtr(&ep1_buffer));
    usbhd.setEndpointRxDma(usb_cdc.DATA_IN_ENDPOINT, @intFromPtr(&ep2_buffer));
    usbhd.setEndpointTxDma(usb_cdc.DATA_OUT_ENDPOINT, @intFromPtr(&ep3_buffer));
    epReset();
    usbhd.deviceInit();
}

pub fn tx(data: []const u8) void {
    dma_sender_instance.send(data);
    dma_sender_instance.start();
}

pub fn txChar(c: u8) void {
    dma_sender_instance.sendChar(c);
    dma_sender_instance.start();
}

pub fn flush() void {
    dma_sender_instance.start();
}

fn usbDmaStart(data: []const u8) usize {
    @setRuntimeSafety(false);
    if (data.len <= usb_device.USB_FS_MAX_PACKET_SIZE) {
        @memcpy(ep3_buffer[0..data.len], data);
        usbhd.setTxLenAndAck(usb_cdc.DATA_OUT_ENDPOINT, @truncate(data.len));
        return data.len;
    } else {
        @memcpy(&ep3_buffer, data[0..usb_device.USB_FS_MAX_PACKET_SIZE]);
        usbhd.setTxLenAndAck(usb_cdc.DATA_OUT_ENDPOINT, usb_device.USB_FS_MAX_PACKET_SIZE);
        return usb_device.USB_FS_MAX_PACKET_SIZE;
    }
}

fn USBHSIRQHandler() callconv(.c) void {
    @setRuntimeSafety(false);
    const intflag = usbhd.usbhd.int_fg;
    const intst = usbhd.usbhd.int_st;

    if (intflag.transfer) {
        const token: usbhd.UsbhdToken = @bitCast(intst.token);
        switch (token) {
            .in => {
                switch (intst.h_res_or_endp) {
                    usb_cdc.CONTROL_ENDPOINT => {
                        const result = device.inPacket();
                        if (result.tx) |tx_data| {
                            @memcpy(usbhd.ep0_buffer[0..tx_data.len], tx_data);
                            usbhd.tTogAndSetTxLen(usb_cdc.CONTROL_ENDPOINT, @truncate(tx_data.len));
                        }
                        if (result.set_address != 0) {
                            usbhd.setAddress(result.set_address);
                        }
                        usbhd.rTogAndAck(usb_cdc.CONTROL_ENDPOINT);
                    },
                    // data endpoint
                    usb_cdc.DATA_OUT_ENDPOINT => {
                        usbhd.setEndpointTxStatus(usb_cdc.DATA_OUT_ENDPOINT, .nak);
                        dma_sender_instance.dmaDone();
                    },
                    else => {}
                }
            },
            .out => {
                switch (intst.h_res_or_endp) {
                    usb_cdc.CONTROL_ENDPOINT => {
                        if (device.outPacket()) {
                            usbhd.tTogAndSendZeroPacket(usb_cdc.CONTROL_ENDPOINT);
                        }
                    },
                    usb_cdc.DATA_IN_ENDPOINT => {
                        usbhd.setEndpointRxStatus(usb_cdc.DATA_IN_ENDPOINT, .nak);
                        rx_callback(ep2_buffer[0..usbhd.usbhd.rx_len]);
                        usbhd.setEndpointRxStatus(usb_cdc.DATA_IN_ENDPOINT, .ack);
                    },
                    else => {}
                }
            },
            else => {}
        }
        usbhd.usbhd.int_fg = usbhd.UsbhdIntFg{.transfer = true};
        return;
    }
    if (intflag.setup_act) {
        const ep = &usbhd.usbhd.ep[usb_cdc.CONTROL_ENDPOINT];
        ep.tx_ctrl = usbhd.UsbhdUepCtrl{.tog = .data1, .res = .nak};
        ep.rx_ctrl = usbhd.UsbhdUepCtrl{.tog = .data1, .res = .nak};
        const setup_packet: *const usb_device.SetupPacket = @ptrCast(&usbhd.ep0_buffer);
        const result = device.setup(setup_packet);
        if (result.tx) |tx_data| {
            @memcpy(usbhd.ep0_buffer[0..tx_data.len], tx_data);
            ep.t_len = @truncate(tx_data.len);
            ep.tx_ctrl = usbhd.UsbhdUepCtrl{.tog = .data1, .res = .ack};
        }
        else if (result.invalid_request) {
            ep.tx_ctrl = usbhd.UsbhdUepCtrl{.tog = .data1, .res = .stall};
        }
        ep.rx_ctrl = usbhd.UsbhdUepCtrl{.tog = .data1, .res = .ack};
        usbhd.usbhd.int_fg = usbhd.UsbhdIntFg{.setup_act = true};
        return;
    }

    if (intflag.bus_rst) {
        usbhd.setAddress(0);
        usbhd.ep0Reset();
        epReset();
        usbhd.usbhd.int_fg = usbhd.UsbhdIntFg{.bus_rst = true};
        return;
    }

    if (intflag.suspen) {
        usbhd.usbhd.int_fg = usbhd.UsbhdIntFg{.suspen = true};
        system_timer.delayLoopus(10);
        device.suspendWakeup(usbhd.usbhd.mis_st.suspen);
        return;
    }

    usbhd.usbhd.int_fg = @bitCast(intflag);
}

export fn USBHS_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&USBHSIRQHandler)
    );
}
