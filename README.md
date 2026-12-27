# ESPHome wall panel in an old alarm keypad's spot

A touchscreen wall panel for Home Assistant that goes where a wired security keypad used to be.
It reuses the keypad's cable for 12 V power and talks to Home Assistant over WiFi with ESPHome.
The case is 3D printed and mounts on a standard single-gang box.

<p>
<img src="docs/img/installed.jpg" width="420" alt="The panel on the wall, showing two door tiles and four light buttons">
<img src="docs/img/shell_front.png" width="380" alt="Render of the front shell">
</p>

What it does:

- **Two garage door tiles.** Each shows open, closed, opening or closing, and toggles the door on a
  press and hold (0.8 s), so a brush against the screen does not move a door.
- **Five light buttons.** Tap to toggle; the button shows the light's real state.
- **Status bar.** Time, date and two temperatures.
- **Status LED.** Shines through a thin spot in the front of the case: dim green when both doors
  are closed, amber when one is open, pulsing amber while one moves, violet when a door's state is
  unknown, and pulsing red when the panel has lost Home Assistant.

All of the logic stays in Home Assistant. The panel shows states and sends actions.

## Parts

| Part | Notes |
|---|---|
| YD-ESP32-S3 (ESP32-S3-WROOM-1 N8R2) | 8 MB flash, 2 MB quad PSRAM, two USB-C ports, onboard WS2812 |
| 3.5" "RPi Display" LCD hat, 480 x 320 | ILI9486 behind SPI-to-parallel shift registers, XPT2046 resistive touch |
| LM2596 buck converter module | 12 V in, set to 5.0 V out |
| 4 x M2.5 x 8 self-tapping screws | Display clamp frame |
| 2 x 6-32 device screws | Base plate to the electrical box |
| Dupont jumpers | Right-angle pins on the display's header |
| A resistive-screen stylus (optional) | The case has a holder for one, 5 mm diameter, 87 mm long |

## Wiring

Eight signal wires from the display to the ESP32, and 5 V and ground from the buck converter to both. The full table, a diagram and the power warnings are in
[docs/wiring.md](docs/wiring.md). The two that cost time on the bench:

- The display's reset is header **pin 22**, which a Raspberry Pi breakout labels GPIO25. Wiring
  it to the pin labelled GPIO22 gives a plain white screen.
- Never feed the ESP32's 5V pin from the buck converter while the board's IN-OUT jumper is
  bridged and USB is plugged in.

## Firmware

[firmware/wall-panel.yaml](firmware/wall-panel.yaml) is one self-contained ESPHome config
(written on ESPHome 2026.12, ESP-IDF framework, LVGL for the screen).

1. Copy `firmware/secrets.example.yaml` to `firmware/secrets.yaml` and fill it in.
2. Edit the `substitutions:` at the top: your two cover entities, five light or switch entities,
   two temperature sensors and the button labels.
3. `esphome run firmware/wall-panel.yaml` (USB the first time, over WiFi after that).
4. In Home Assistant, open the ESPHome integration, choose the device's **Configure**, and turn
   on **Allow the device to perform Home Assistant actions**. Without it the buttons do nothing.
5. Calibrate the touchscreen: see [docs/wiring.md](docs/wiring.md#touch-calibration).

Things in the config that are there for a reason:

- **`spi_16: true` and 10 MHz.** The hat's shift registers want 16-bit words. 20 MHz was not tried.
- **Rotation is set in `lvgl:`, not on the display.** ESPHome's LVGL refuses a rotated display,
  and the touchscreen transform has to be given for the unrotated panel.
- **Scripts with `mode: single` and an 0.8 s delay.** A resistive screen can report one press as
  two clicks. A second pulse reverses a moving garage door, so repeats inside 0.8 s are dropped.
- **Powering off within a minute of an over-the-air update boots the previous firmware.** That is
  ESPHome's safe-mode rollback, and it looks exactly like the update not taking.

## Case

Four printed parts, in [case/stl](case/stl), generated from the OpenSCAD sources in [case](case):

| File | What | Print |
|---|---|---|
| `shell.stl` | Front shell, 127.6 x 148.9 x 36 mm | Front face on the bed, no supports. About 3 h 40 min, 94 g |
| `display_frame.stl` | Ring that clamps the display into the shell | Flat. 12 min, 4 g |
| `base_plate.stl` | Plate that screws to the box | Wall side down. 1 h 20 min, 41 g |
| `latch.stl` | Springy latch arm for the base plate | On its side, as exported, so the layers run along the arm. Print a spare |

All were printed in PETG at 0.2 mm layers.

<p>
<img src="docs/img/plate_room.png" width="380" alt="Base plate with the latch arm, room side">
<img src="docs/img/shell_inside.png" width="380" alt="Inside of the front shell">
</p>

How it goes together:

1. Push the latch arm into its pocket from the wall side of the base plate. The wall holds it in.
2. Screw the base plate to the box with the cable through the opening.
3. Fit the display into the shell from behind, glass into its recess, and screw the clamp frame
   over it. The ESP32 and the buck converter drop into their guides.
4. Hook the shell's tongue into the slot at the top of the plate, swing the bottom in, and the
   latch snaps into the window in the shell's bottom edge. To remove it, push the hook up
   through that window.

<img src="docs/img/section.png" width="760" alt="Cross-section showing the latch hook in the shell's window and the tongue in the plate's slot">

The base plate is derived from the shell: `base_plate.scad` includes `shell.scad` and builds
the outline, top slot and latch from the shell's own numbers, then intersects the two to check
that nothing collides. Change the shell and the plate follows.

<img src="docs/img/plate_dims.png" width="420" alt="Base plate dimensions">

To regenerate the parts:

```
openscad -o shell.stl         -D 'part="shell_print"' case/shell.scad
openscad -o display_frame.stl -D 'part="frame"'       case/shell.scad
openscad -o base_plate.stl    -D 'bp_part="plate"'    case/base_plate.scad
openscad -o latch.stl         -D 'bp_part="latch"'    case/base_plate.scad
```

### Using the original keypad's wall plate instead

The shell's outline, top slot and latch window were first measured from the wall plate of a
GE/Interlogix 60-820 keypad, and the shell clips onto that plate too. Two cautions: the shell's
bottom inside corners had to be filed to seat on it (`bot_extra = 1` in `shell.scad` is the
untested fix), and that plate has moulded posts that hit the ESP32 and the buck converter. The
printed plate has neither problem and leaves the original untouched.

## The motion sensor that did not make it

The first build had an AM312 PIR in the round hole below the display, wired to GPIO5. It was
never stable. A few centimetres from the ESP32's antenna it false-triggered on WiFi transmit
bursts: about three false pulses a minute at default transmit power, and one in five minutes
with `wifi: output_power: 8.5dB`. It stayed unreliable on the wall and was disconnected. The
hole is still in the published shell; set `pir_type = "none"` in `shell.scad` to print without
it, or put a better-shielded sensor there.

## What was and was not tested

- Built, printed, installed and in daily use: the shell, clamp frame, base plate and latch as
  published, and the firmware's display, touch, door tiles and status LED.
- The latch took four tries. The first arm was too short and its 1.6 mm hook did not hold; the
  third (1.5 mm longer, 3 mm hook) held with a little play. The published arm has a 4 mm hook and
  has been printed but not yet confirmed on the wall.
- The public config adds API encryption and an OTA password and uses placeholder entity names;
  otherwise it is the installed config. It compiles; it has not been flashed in that form.
- Not tried: SPI at 20 MHz, a dimmed idle screen, a second page.

## Companion: the zone panel

The keypad was the last piece of the old alarm system to go. Its main board had already been
replaced by a D1 Mini and an MCP23017 that read the original wired door, window and motion
sensors and drive the siren. That one was built by hand, without AI; its config is in
[zone-panel](zone-panel/).

## How it was built

The hardware choice and first case came out of one Claude Code session; the bring-up, firmware,
case fixes, base plate and this write-up came out of another, working over WiFi against the real
device with the owner doing the soldering, measuring and wall work. The case files are the ones that were printed; the YAML is the installed config with the
house-specific names replaced.

## Licence

- Firmware and everything else not listed below: [MIT](LICENSE).
- Case design (`case/`) and the documents and images under `docs/`:
  [CC BY 4.0](case/LICENSE.md).
