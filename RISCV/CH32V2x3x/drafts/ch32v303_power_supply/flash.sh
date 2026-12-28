#! /bin/sh

/opt/MRS_Toolchain/OpenOCD/OpenOCD/bin/openocd -f /opt/MRS_Toolchain/OpenOCD/OpenOCD/bin/wch-riscv.cfg \
  -c "init; reset halt;" \
  -c "program zig-out/bin/ch32v303_power_supply.elf verify;" \
  -c "reset run; shutdown"
