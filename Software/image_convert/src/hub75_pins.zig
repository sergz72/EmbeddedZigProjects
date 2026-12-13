pub const Pins = bitpack struct(u16) {
    r0: bool = false,
    g0: bool = false,
    b0: bool = false,
    r1: bool = false,
    g1: bool = false,
    b1: bool = false,
    row_number: u5 = 0,
    clk: bool = false,
    latch: bool = false,
    oe: bool = true,
    reserved: u2 = 0
};
