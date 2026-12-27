const AFIO_BASE = 0x40010000;

pub const AfioEc = bitpack struct(u32) {
    pin: u4 = 0,
    port: u3 = 0,
    eoe: bool = false,
    reserved0: u24 = 0,
};

pub const AfioPcf0 = bitpack struct(u32) {
    spi0_remap: bool = false,
    i2c0_remap: bool = false,
    usart0_remap: bool = false,
    usart1_remap: bool = false,
    usart2_remap: u2 = 0,
    timer0_remap: u2 = 0,
    timer1_remap: u2 = 0,
    timer2_remap: u2 = 0,
    timer3_remap: bool = false,
    can0_remap: u2 = 0,
    pd01_remap: bool = false,
    timer4ch3_iremap: bool = false,
    reserved0: u4 = 0,
    enet_remap: bool = false,
    can1_remap: bool = false,
    enet_phy_sel: bool = false,
    swj_cfg: u3 = 0,
    reserved1: u1 = 0,
    spi2_remap: bool = false,
    timer1itr0_remap: bool = false,
    ptp_pps_remap: bool = false,
    reserved2: u1 = 0,
};

pub const AfioExtiss0 = bitpack struct(u32) {
    exti0_ss: u4 = 0,
    exti1_ss: u4 = 0,
    exti2_ss: u4 = 0,
    exti3_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const AfioExtiss1 = bitpack struct(u32) {
    exti4_ss: u4 = 0,
    exti5_ss: u4 = 0,
    exti6_ss: u4 = 0,
    exti7_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const AfioExtiss2 = bitpack struct(u32) {
    exti8_ss: u4 = 0,
    exti9_ss: u4 = 0,
    exti10_ss: u4 = 0,
    exti11_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const AfioExtiss3 = bitpack struct(u32) {
    exti12_ss: u4 = 0,
    exti13_ss: u4 = 0,
    exti14_ss: u4 = 0,
    exti15_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const AfioPcf1 = bitpack struct(u32) {
    reserved0: u5 = 0,
    timer8_remap: bool = false,
    timer9_remap: bool = false,
    timer10_remap: bool = false,
    timer12_remap: bool = false,
    timer13_remap: bool = false,
    fsmc_nadv: bool = false,
    ctc_remap: u2 = 0,
    reserved1: u19 = 0,
};

pub const AfioCpsctl = bitpack struct(u32) {
    cps_en: bool = false,
    reserved0: u7 = 0,
    cps_rdy: bool = false,
    reserved1: u23 = 0,
};

pub const Afio = extern struct {
    ec: AfioEc,
    pcf0: AfioPcf0,
    extiss0: AfioExtiss0,
    extiss1: AfioExtiss1,
    extiss2: AfioExtiss2,
    extiss3: AfioExtiss3,
    reserved0: u32,
    pcf1: AfioPcf1,
    cpsctl: AfioCpsctl,
};

pub const afio: *volatile Afio = @ptrFromInt(AFIO_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x24, @sizeOf(Afio));
}
