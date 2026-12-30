const OPA_BASE = 0x40023804;

pub const OpaChannel = bitpack struct(u4) {
    en: bool = false,
    mode: bool = false,
    nsel: bool = false,
    psel: bool = false,
};

pub const OpaCr = bitpack struct(u32) {
    ch1: OpaChannel = OpaChannel{},
    ch2: OpaChannel = OpaChannel{},
    ch3: OpaChannel = OpaChannel{},
    ch4: OpaChannel = OpaChannel{},
    reserved0: u16 = 0,
};

pub const Opa = extern struct {
    cr: OpaCr,
};

pub const opa: *volatile Opa = @ptrFromInt(OPA_BASE);
