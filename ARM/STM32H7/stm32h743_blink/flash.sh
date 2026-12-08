#! /bin/sh

/opt/openocd/openocd_st/bin/openocd -f board/st_nucleo_h743zi.cfg \
  -c "init; reset halt;" \
  -c "program zig-out/bin/stm32h743_blink.elf verify;" \
  -c "reset run; shutdown"
