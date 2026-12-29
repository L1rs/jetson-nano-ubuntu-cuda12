#!/bin/sh
# SPDX-License-Identifier: MIT
# I2S4 on the 40-pin header (pins 12 SCLK, 35 FS, 38 DIN, 40 DOUT): adds the DAP4 pin configuration
# (function i2s4b, values from NVIDIA's L4T header overlays) as I2S4's default pinctrl state.
# The bootloader leaves these pins on function RSVD1, so without it nothing reaches the header.
# Usage: hdr40-i2s-dtb.sh <dtb>   (only adds what is missing; prints "changed" if it changed the file)
set -eu
D=$1
P=/pinmux@700008d4/hdr40-i2s4
I=/aconnect@702c0000/ahub@702d0800/i2s@702d1300
fdtget "$D" $I status >/dev/null
if ! fdtget "$D" $P phandle >/dev/null 2>&1; then
  max=$(dtc -q -I dtb -O dts "$D" | sed -n 's/.*phandle = <\(0x[0-9a-f]*\)>;.*/\1/p' | sort -u |
        while read -r p; do echo $((p)); done | sort -n | tail -1)
  fdtput -c "$D" $P $P/dap4
  fdtput -t s "$D" $P/dap4 nvidia,pins dap4_fs_pj4 dap4_din_pj5 dap4_dout_pj6 dap4_sclk_pj7
  fdtput -t s "$D" $P/dap4 nvidia,function i2s4b
  fdtput -t u "$D" $P/dap4 nvidia,pull 1
  fdtput -t u "$D" $P/dap4 nvidia,tristate 0
  fdtput -t u "$D" $P/dap4 nvidia,enable-input 1
  fdtput -t u "$D" $P phandle $((max + 1))
  echo changed
fi
ph=$(fdtget -t u "$D" $P phandle)
if [ "$(fdtget -t u "$D" $I pinctrl-0 2>/dev/null || true)" != "$ph" ]; then
  fdtput -t s "$D" $I pinctrl-names default
  fdtput -t u "$D" $I pinctrl-0 "$ph"
  echo changed
fi
