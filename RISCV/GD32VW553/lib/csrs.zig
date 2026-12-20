const CSR_MCACHE_CTL_IE = 0x00000001;
const CSR_MCACHE_CTL_DE = 0x00010000;

// === TEE CSR Registers === 
const CSR_SPMPCFG0            = 0x1A0;
const CSR_SPMPCFG1            = 0x1A1;
const CSR_SPMPCFG2            = 0x1A2;
const CSR_SPMPCFG3            = 0x1A3;
const CSR_SPMPADDR0           = 0x1B0;
const CSR_SPMPADDR1           = 0x1B1;
const CSR_SPMPADDR2           = 0x1B2;
const CSR_SPMPADDR3           = 0x1B3;
const CSR_SPMPADDR4           = 0x1B4;
const CSR_SPMPADDR5           = 0x1B5;
const CSR_SPMPADDR6           = 0x1B6;
const CSR_SPMPADDR7           = 0x1B7;
const CSR_SPMPADDR8           = 0x1B8;
const CSR_SPMPADDR9           = 0x1B9;
const CSR_SPMPADDR10          = 0x1BA;
const CSR_SPMPADDR11          = 0x1BB;
const CSR_SPMPADDR12          = 0x1BC;
const CSR_SPMPADDR13          = 0x1BD;
const CSR_SPMPADDR14          = 0x1BE;
const CSR_SPMPADDR15          = 0x1BF;

const CSR_JALSNXTI            = 0x947;
const CSR_STVT2               = 0x948;
const CSR_PUSHSCAUSE          = 0x949;
const CSR_PUSHSEPC            = 0x94A;


// === CLIC CSR Registers === 
const CSR_MTVT                = 0x307;
const CSR_MNXTI               = 0x345;
const CSR_MINTSTATUS          = 0x346;
const CSR_MSCRATCHCSW         = 0x348;
const CSR_MSCRATCHCSWL        = 0x349;
const CSR_MCLICBASE           = 0x350;

// === P-Extension Registers === 
const CSR_UCODE               = 0x801;

// === Nuclei custom CSR Registers === 
const CSR_MCOUNTINHIBIT       = 0x320;
const CSR_MILM_CTL            = 0x7C0;
const CSR_MDLM_CTL            = 0x7C1;
const CSR_MECC_CODE           = 0x7C2;
const CSR_MNVEC               = 0x7C3;
const CSR_MSUBM               = 0x7C4;
const CSR_MDCAUSE             = 0x7C9;
const CSR_MCACHE_CTL          = 0x7CA;
const CSR_MMISC_CTL           = 0x7D0;
const CSR_MSAVESTATUS         = 0x7D6;
const CSR_MSAVEEPC1           = 0x7D7;
const CSR_MSAVECAUSE1         = 0x7D8;
const CSR_MSAVEEPC2           = 0x7D9;
const CSR_MSAVECAUSE2         = 0x7DA;
const CSR_MSAVEDCAUSE1        = 0x7DB;
const CSR_MSAVEDCAUSE2        = 0x7DC;
const CSR_MTLB_CTL            = 0x7DD;
const CSR_MECC_LOCK           = 0x7DE;
const CSR_MFP16MODE           = 0x7E2;
const CSR_LSTEPFORC           = 0x7E9;
const CSR_PUSHMSUBM           = 0x7EB;
const CSR_MTVT2               = 0x7EC;
const CSR_JALMNXTI            = 0x7ED;
const CSR_PUSHMCAUSE          = 0x7EE;
const CSR_PUSHMEPC            = 0x7EF;
const CSR_MPPICFG_INFO        = 0x7F0;
const CSR_MFIOCFG_INFO        = 0x7F1;
const CSR_MSMPCFG_INFO        = 0x7F7;
const CSR_SLEEPVALUE          = 0x811;
const CSR_TXEVT               = 0x812;
const CSR_WFE                 = 0x810;
const CSR_MICFG_INFO          = 0xFC0;
const CSR_MDCFG_INFO          = 0xFC1;
const CSR_MCFG_INFO           = 0xFC2;
const CSR_MTLBCFG_INFO        = 0xFC3;

// === Nuclei CCM Registers === 
const CSR_CCM_MBEGINADDR      = 0x7CB;
const CSR_CCM_MCOMMAND        = 0x7CC;
const CSR_CCM_MDATA           = 0x7CD;
const CSR_CCM_SUEN            = 0x7CE;
const CSR_CCM_SBEGINADDR      = 0x5CB;
const CSR_CCM_SCOMMAND        = 0x5CC;
const CSR_CCM_SDATA           = 0x5CD;
const CSR_CCM_UBEGINADDR      = 0x4CB;
const CSR_CCM_UCOMMAND        = 0x4CC;
const CSR_CCM_UDATA           = 0x4CD;
const CSR_CCM_FPIPE           = 0x4CF;

pub fn enableICache() void {
    asm volatile(
        "csrs 0x7CA, %[ie]"
        :
        : [ie] "r" (CSR_MCACHE_CTL_IE)
    );
}

pub fn disableAllCounters() void {
    asm volatile(
        "csrs mcountinhibit, %[val]"
        :
        : [val] "r" (5)
    );
}