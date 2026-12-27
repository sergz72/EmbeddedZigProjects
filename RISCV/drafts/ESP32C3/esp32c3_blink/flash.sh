#! /bin/sh

/opt/openocd/openocd_esp32/bin/openocd \
  -c "set ESP_RTOS none" \
  -f board/esp32c3-builtin.cfg \
  -c "init; reset halt;" \
  -c "program_esp zig-out/bin/esp32c3_blink.bin 0x0 verify;" \
  -c "reset run; shutdown"
