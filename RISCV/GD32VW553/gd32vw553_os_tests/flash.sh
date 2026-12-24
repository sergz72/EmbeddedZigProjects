#! /bin/sh

/opt/openocd/openocd_riscv/bin/openocd -f ../openocd_gdlink.cfg \
  -c "init; reset halt;" \
  -c "program zig-out/bin/gd32vw553_os_tests.elf verify;" \
  -c "reset run; shutdown"
