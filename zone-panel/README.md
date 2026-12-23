# Zone panel: the other half of the old alarm system

Before the wall panel, the alarm system's main board was replaced the same way. The wired door,
window and motion sensors all still run back to the old panel's cabinet, so a D1 Mini with an
MCP23017 port expander sits there now and reports every zone to Home Assistant.

That one was designed, wired and written by hand, with no AI involved, and dates from
2024 or earlier. [zone-panel.yaml](zone-panel.yaml) is its config; for publication it was tidied
(generic room names, shared includes folded into one file, credentials moved to a secrets file with
API encryption added); the pins and the logic are as built:

- **Twelve zone inputs** on MCP23017 pins A4 to A7 and B0 to B7, read as active-low.
- **Siren output** on pin A3, active-low, exposed as a switch.
- **Piezo buzzer** on D7: a chirp whenever a door or window opens, three notes when Home Assistant
  connects, and a `play_rtttl` action so Home Assistant can play any tune (entry delay beeps, a
  door chime).
- Arming, entry delays and alerts are Home Assistant automations, not firmware.

This folder is the config only. The circuit is not drawn up here: how each zone loop is pulled up,
how the siren is driven and how the board is powered depend on the old system's sensors and
supply. As a starting point, the inputs are plain `INPUT` (no internal pull-up), so each zone
needs its own pull-up resistor to 3.3 V with the sensor loop switching it to ground, and a siren
needs a relay or transistor between pin A3 and its 12 V supply.

The wall panel's "garage entry door" and the zone panel are separate devices; they only meet in
Home Assistant.
