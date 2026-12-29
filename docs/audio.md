# I2S on the 40-pin header

Pins 12 (SCLK), 35 (FS), 38 (DIN) and 40 (DOUT) carry I2S4, for an I2S amplifier, DAC or microphone (5 V on pin 2 or 4, GND on pin 6). The Tegra is the clock master; no MCLK.

NVIDIA's board defaults, applied by the bootloader, put these pins on an unused function and in GPIO mode. Two fixes:

- device tree: DAP4 pinmux `i2s4b` as I2S4's default state (`kernel/nano-hdr40-i2s.dtsi`, values from NVIDIA's L4T header overlays)
- `hdr40-i2s.service`: requests and releases PJ4..PJ7 at boot, which takes them out of GPIO mode

Systems installed before this change keep their device tree (it holds the board's EMC table), so they only get the service.

Play through the header (sound card `APE`, I2S4 fed from ADMAIF1):

```sh
amixer -c APE cset name="I2S4 Mux" ADMAIF1
aplay -D hw:APE,0 file.wav          # S16_LE, 48 kHz, stereo
```

Tested with a MAX98357A amplifier (BCLK pin 12, LRC pin 35, DIN pin 40).
