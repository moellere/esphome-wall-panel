# Wiring and power

The panel reuses the cable that ran to an old wired security keypad: 12 V and ground, usually
with two spare conductors that are left unconnected. Everything else is inside the case.

```mermaid
flowchart LR
  subgraph wall["Existing keypad cable"]
    V12["+12 V"]
    G["GND"]
  end
  BUCK["LM2596 buck<br/>set to 5.0 V"]
  ESP["YD-ESP32-S3 (N8R2)"]
  LCD["3.5in RPi LCD hat<br/>ILI9486 + XPT2046"]
  LED["WS2812 on the ESP32 board"]

  V12 --> BUCK
  G --> BUCK
  BUCK -- "5 V to the 5V pin" --> ESP
  BUCK -- "5 V to hat pin 2" --> LCD
  ESP -- "SPI: GPIO11, 12, 13" --> LCD
  ESP -- "LCD CS 10, DC 9, RST 8" --> LCD
  ESP -- "touch CS 7, IRQ 6" --> LCD
  ESP -- "GPIO48" --> LED
```

## Display hat to ESP32

The hat has a Raspberry Pi 26-pin socket. Pin numbers are the Pi header's physical numbers.
Use right-angle Dupont pins on the hat so the plugs lie flat behind the board.

| Hat pin | Signal | ESP32 |
|---|---|---|
| 2 | 5 V | 5 V rail |
| 6 | GND | GND |
| 19 | MOSI | GPIO11 |
| 21 | MISO (touch only) | GPIO13 |
| 23 | SCLK | GPIO12 |
| 24 | LCD chip select | GPIO10 |
| 18 | LCD data/command (RS) | GPIO9 |
| 22 | LCD reset | GPIO8 |
| 26 | Touch chip select | GPIO7 |
| 11 | Touch interrupt | GPIO6 |

Pin 22 is the one to watch. On a Pi breakout it is labelled GPIO25, and pin 15 is labelled
GPIO22. Wiring reset to the "GPIO22" label gives a plain white screen.

## Other connections

| Part | Connection |
|---|---|
| Status LED | The board's own WS2812 on GPIO48. On the YD-ESP32-S3 the "RGB" solder jumper must be bridged or the LED stays dark. Colour order is GRB. |
| Buck converter | IN+ and IN- to the cable's 12 V and ground. Set the output to 5.0 V before connecting anything. OUT+ to the ESP32's 5V pin and the hat's pin 2; OUT- to both grounds. |

GPIO5 is free: the first build had a PIR's output on it (see the README for why it was removed),
and GPIO4 is unused as well.

## Power: read this before plugging in USB

The YD-ESP32-S3 has a solder jumper marked IN-OUT that joins the USB 5 V line to the 5V pin.

- **On the bench, powered from USB only:** bridge IN-OUT, or the 5V pin (and so the display
  backlight) may get nothing.
- **Installed, powered from the buck:** leave IN-OUT open.
- **Never** feed 5 V from the buck into the 5V pin while IN-OUT is bridged and a USB cable is
  plugged in. That connects the buck's output to your computer's USB port.

The 12 V on an alarm keypad bus comes from the alarm panel's auxiliary output, which is current
limited (often 0.5 to 1 A, shared with every other device on the bus). This panel draws well under
that, but check what else is on the supply.

## Touch calibration

The touch layer's axes do not line up with the display's, and each panel's raw range differs a
little. The config logs every touch with its raw values:

```
touch x=310 y=22 raw_x=3695 raw_y=402
```

Tap the four corners, note the smallest and largest `raw_x` and `raw_y`, and put them in
`calibration:`. If a tap lands mirrored, flip `mirror_x` or `mirror_y` in the touchscreen's
`transform:`. With LVGL doing the screen rotation, the touch transform is set for the display's
native portrait orientation; LVGL rotates the touch points with the screen.
