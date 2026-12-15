pub const Cpu = struct {
    current_frequency: usize,
    pclk1_frequency: usize,
    pclk2_frequency: usize,
    pclk3_frequency: usize
};

pub fn setAll(frequency: usize) void {
    cpu.current_frequency = frequency;
    cpu.pclk1_frequency = frequency;
    cpu.pclk2_frequency = frequency;
    cpu.pclk3_frequency = frequency;
}

pub const LSI_FREQUENCY = 32000;

pub var cpu = Cpu{
    .current_frequency = 32000000,
    .pclk1_frequency = 32000000,
    .pclk2_frequency = 32000000,
    .pclk3_frequency = 32000000
};
