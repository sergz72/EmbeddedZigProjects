pub const OS_CONTEXT_SIZE = 36;
pub const OS_CONTEXT_PC_OFFSET = 32;

pub const Cpu = struct {
    current_frequency: usize,
    apb1_frequency: usize,
    apb2_frequency: usize,
    apb3_frequency: usize,
    apb4_frequency: usize,
};

pub fn setAll(frequency: usize) void {
    cpu.current_frequency = frequency;
    cpu.apb1_frequency = frequency;
    cpu.apb2_frequency = frequency;
    cpu.apb3_frequency = frequency;
    cpu.apb4_frequency = frequency;
}

pub const LSI_FREQUENCY = 32000;

pub var cpu = Cpu{
    .current_frequency = 64000000,
    .apb1_frequency = 64000000,
    .apb2_frequency = 64000000,
    .apb3_frequency = 64000000,
    .apb4_frequency = 64000000
};
