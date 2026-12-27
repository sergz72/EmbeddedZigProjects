const UART0_BASE = 0x40003000;
const UART1_BASE = 0x40003400;
const UART2_BASE = 0x40003800;
const UART3_BASE = 0x40003C00;

pub const UartMcr = bitpack struct(u8) {
    dtr: bool = false,
    rts: bool = false,
    out1: bool = false,
    out2_int_oe: bool = false,
    loop: bool = false,
    au_flow_en: bool = false,
    tnow: bool = false,
    half: bool = false,
};

pub const UartIer = bitpack struct(u8) {
    recv_rdy: bool = false,
    thr_empty: bool = false,
    line_stat: bool = false,
    modem_chg: bool = false,
    dtr_en: bool = false,
    rts_en: bool = false,
    txd_en: bool = false,
    reset: bool = false,
};

pub const UartFcr = bitpack struct(u8) {
    fifo_en: bool = false,
    rx_fifo_clr: bool = false,
    tx_fifo_clr: bool = false,
    reserved0: u3 = 0,
    fifo_trig: u2 = 0,
};

pub const UartLcr = bitpack struct(u8) {
    word_sz: u2 = 0,
    stop_bit: bool = false,
    par_en: bool = false,
    par_mod: u2 = 0,
    break_en: bool = false,
    gp_bit_dlab: bool = false,
};

pub const UartIir = bitpack struct(u8) {
    int_mask: u4,
    reserved0: u2,
    fifo_id: u2,
};

pub const UartLsr = bitpack struct(u8) {
    data_rdy: bool,
    over_err: bool,
    par_err: bool,
    frame_err: bool,
    break_err: bool,
    tx_fifo_emp: bool,
    tx_all_emp: bool,
    err_rx_fifo: bool,
};

pub const UartMsr = bitpack struct(u8) {
    cts_chg: bool,
    dsr_chg: bool,
    ri_chg: bool,
    dcd_chg: bool,
    cts: bool,
    dsr: bool,
    ri: bool,
    dcd: bool,
};

pub const Uart = extern struct {
    mcr: UartMcr,
    ier: UartIer,
    fcr: UartFcr,
    lcr: UartLcr,
    iir: UartIir,
    lsr: UartLsr,
    msr: UartMsr,
    reserved0: u8,
    rbr_thr: u8,
    reserved2: u8,
    rfc: u8,
    tfc: u8,
    dl: u16,
    div: u8,
    adr: u8,
};

pub const uart0: *volatile Uart = @ptrFromInt(UART0_BASE);
pub const uart1: *volatile Uart = @ptrFromInt(UART1_BASE);
pub const uart2: *volatile Uart = @ptrFromInt(UART2_BASE);
pub const uart3: *volatile Uart = @ptrFromInt(UART3_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Uart));
}
