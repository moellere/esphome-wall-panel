// Wall panel: front shell. Holds a 3.5" RPi LCD hat (ILI9486 + XPT2046), an AM312
// PIR, a YD-ESP32-S3 and a 12V->5V buck converter. It clips onto a base plate:
// either the printed one in base_plate.scad, or the wall plate of a GE/Interlogix
// 60-820 keypad, whose outline, top slot and latch arm this was measured from.
//
// Axes: X = width, Y = height (up), Z = out from the wall (wall at z = 0).
// Origin = centre of the base plate. All units mm.
//
// Print face-down (part = "shell_print"), PETG, 0.2 mm layers, no supports.
// Other parts: "frame" (display clamp ring), "latchtest", "basering" (fit tests).

part = "shell";          // "shell" | "shell_print" | "frame" | "tabs" | "preview" | "latchtest" | "basering"
$fn = 48;

/* ---------- Base plate outline (the part on the wall) ---------- */
plate_w     = 120;   // measured: outer width
plate_h     = 141.61; // measured: height at the centre (top and bottom edges are arcs)
plate_sag   = (141.61 - 128.74) / 2;   // measured: 128.74 tall at the sides, so each arc drops 6.44
plate_r     = 8;     // outer corner radius
// The cavity copies the plate's outline.
cav_sag     = plate_sag;      // drop of the cavity's top and bottom arcs
cav_r       = plate_r + 0.6;  // inside corner radius of the cavity (plate radius + fit)
// Bottom catch: a springy arm along the plate's bottom edge, sticking straight out
// from the wall, with a downward hook at its tip. The hook snaps into a window in
// the case's bottom wall. To release it, push the hook up through the window.
latch_w     = 13.72; // measured: arm width at the wall (12.6 at its tip)
latch_reach = 19.4;  // measured: wall to the arm's tip (12.3 past the rim)
latch_arm   = 1.93;  // measured: arm thickness up to the hook
latch_recess = 3.2 - 2.22;  // measured on the old cover: its bottom wall is 2.22 under the arm, 3.2 elsewhere
latch_hook  = 2.8;   // measured: front-to-back depth of the hook lip
latch_win_back  = 0.6;  // window clearance behind the hook's catching face: how far the case can pull forward
latch_win_front = 1.8;  // window clearance in front of the hook tip (1.0 was too tight on the first test print)
latch_win_shift = 0.5;  // whole window moved away from the wall (test print 2)
ridge_h   = 0.7;        // catch ridge on the recess floor just behind the window: height above the floor
ridge_len = 2.5;        // its length toward the wall; the wall side is rounded so the hook rides over it
hook_w      = 10.47; // measured: slot in the plate's top rim, centred
hook_t      = 2.5;   // measured: slot height, sits against the wall
hook_len    = 5;     // how far the tongue reaches down into the slot (as printed; 2.1 is easier to hook on)

hole_w      = 44;    // measured: wire cutout in the plate (rounded square)
hole_h      = 44;    // measured
hole_left   = 19.54; // CONFIRM: plate's left outer edge to the cutout's left edge
hole_top    = 42;    // measured: plate's top outer edge to the cutout's top edge

/* ---------- Tamper microswitch ---------- */
use_tamper    = false;  // not used: no tamper switch on this plate
tamper_x      = 0;     // MEASURE centre of the tamper post, from plate centre
tamper_y      = -56;   // MEASURE
tamper_post_z = 7;     // MEASURE how far the post's tip stands off the wall
switch_h      = 7;     // switch height including lever, in the press direction

/* ---------- Shell ---------- */
depth = 36;    // overall, wall to front face (the old cover was 29-30)
wall  = 3.2;   // measured on the old cover
front = 2.4;
fit   = 0.6;   // clearance around the plate on each side
// The wall plate's sides slope: it is wider at the wall than at the front of its lip.
// The cavity's mouth can flare to match: base_extra more clearance per side at the wall,
// tapering to nothing base_taper out from the wall. 0 = straight sides.
base_extra = 0;          // MEASURE: (plate width at the wall - plate width at the lip front) / 2, plus any extra slack
base_taper = 7.06;       // the plate's lip depth
edge  = 3;     // front edge chamfer
// Extra cavity height, added at the bottom. 0 is what was printed and fits the printed base
// plate. On the original 60-820 wall plate the bottom inside corners bound and had to be filed;
// 1 gives that plate room (untested in print). The floor keeps its height on a land under the
// latch arm, so the latch geometry does not move.
bot_extra = 0;
land_w    = 13.72 + 8;   // width of that land: the latch arm plus 4 mm each side

/* ---------- 3.5" display hat (landscape) ---------- */
// Measured: 20.7 mm from the front of the glass to the back of the 26-pin header.
// Use right-angle Dupont pins on the header so the plugs run along the back of the PCB.
// Mount landscape with the ribbon-cable edge (the wide border) on the LEFT, seen from the front.
// The header is at the opposite end, so it lands bottom-right.
pcb        = [85.86, 55.63]; // measured PCB outline
glass      = [83.4, 54.76]; // measured glass/touch outline
active     = [83.4 - 5.69 - 1.7, 54.76 - 2 * 2.37];  // measured borders: 5.69 cable side, 1.7 opposite, 2.37 long edges
cable_left = true;         // wide border on the left; set false if you mount it the other way round
active_off = [(cable_left ? 1 : -1) * (5.69 - 1.7) / 2, 0];  // visible area offset from the glass centre
disp_y     = 32.5;         // display centre height
lcd_stack  = 7.55;         // measured: glass front to PCB back (PCB is 1.7 thick)
glass_recess = 0.8;        // how deep the glass sits into the front plate

/* ---------- PIR ---------- */
pir_type      = "am312";  // "am312" (mini 3-pin PIR) or "hcsr501"
// AM312: the dome pokes out through the front, and the flange stops against the inside face.
am_dome_d     = 12.52;  // measured
am_flange_d   = 14.17;  // measured
am_body_d     = 10.23;  // measured: flat PCB width behind the flange
am_sleeve     = 8;     // sleeve behind the front that holds the body; glue it in
// HC-SR501 (used when pir_type = "hcsr501")
pir_pcb       = [32.4, 24.3];
pir_hole      = 23.6;  // the lens pokes through this
pir_hole_dx   = 14;    // half of the mounting-hole spacing (28 mm)
pir_standoff  = 3;     // a bigger value sinks the lens deeper
pir_y         = -28;

/* ---------- Optional separate status LED: 5 mm through-hole WS2812 ---------- */
use_ext_led = false;  // off: the ESP32's onboard RGB LED is used instead
led_x      = 0;
led_y      = -52;   // under the PIR: nothing behind it, short wire run
led_hole   = 5.3;   // pocket for the LED dome, stops short of the front face
led_skin   = 0.6;   // plastic left in front of the LED: the diffuser (3 layers at 0.2 mm)
led_flange = 6.2;   // sleeve bore for the 5.8 mm base flange; push the LED in until its tip touches the skin
led_sleeve = 5;     // sleeve depth behind the front; glue the LED in

/* ---------- ESP32: YD-ESP32-S3 (N8R2), stood upright, both USB-C ports facing down ---------- */
// Mounted component side FRONT, so the onboard RGB LED shines through the face.
// The pins point at the wall, with Dupont jumpers on them.
esp          = [28.5, 57.1]; // measured: PCB (w, h)
esp_ant      = 8;            // measured: module antenna overhang past the PCB (top end)
esp_x        = -40.5;        // keeps the PCB corner clear of the case's inner corner radius
esp_gap      = 6.4;          // front plate to PCB face: clears the module can and keeps the USB slot off the front chamfer
usb_slot     = [26.6, 8];      // one opening spanning both USB-C ports, big enough for a 13 x 8 plug overmould at either
                               // port: the ports sit 5-7 mm inside the curved bottom wall, so the plug body goes in
ob_led       = [8.55, 18.55]; // measured: 4.9 mm LED, far edges 11 from the left and 21 from the USB-C front -> centre
ob_led_skin  = 0.6;          // diffuser thickness over the onboard LED

/* ---------- Buck converter (default: LM2596 module, stood vertical) ---------- */
buck          = [21.4, 43.39]; // measured LM2596 module (w, h) as installed; 13.2 mm tall at the trim pot
buck_x        = 42;
buck_y        = -41.5;   // clears the floor, which curves up toward the sides
buck_standoff = 3;

/* ---------- Stylus holder (drop-in from the top) ---------- */
use_stylus   = true;
stylus_d     = 5.0;     // measured
stylus_len   = 87.2;    // measured, overall
stylus_tab   = [5.0, 7.8, 11.3]; // measured: width, thickness incl. the stylus, length along the stylus
stylus_x     = 55.5;    // right of the display; clears the display frame's screw lobe
stylus_z     = depth - front - 5; // bore axis: 5 mm behind the front plate
stylus_proud = 4;       // the tab end sticks up this far to grab
stylus_clr   = 0.6;     // diametral clearance

/* ---------- Derived values ---------- */
in_w   = plate_w + 2 * fit;
in_top = plate_h / 2 + fit;
in_bot = -(plate_h / 2 + 0.3);   // floor sits against the plate's bottom edge, as on the old cover
ch     = in_top - in_bot;
arc_r_ = (plate_w * plate_w / 4 + cav_sag * cav_sag) / (2 * cav_sag);   // cavity arcs
cy     = (in_top + in_bot) / 2;
ow     = in_w + 2 * wall;
oh     = ch + 2 * wall;
ri     = cav_r;
ro     = ri + wall;
zi     = depth - front;         // inner face of the front plate
latch_win_z = latch_reach - latch_hook - latch_win_back + latch_win_shift;   // window's back edge (the catch)
st_top = in_top + wall - (arc_r_ - sqrt(arc_r_ * arc_r_ - stylus_x * stylus_x));   // outer top surface above the stylus
rib    = 1.2;
plate_rim = 7.06;   // base plate lip depth (preview ghost only)
boss_d = 6;
boss_off = pcb.x / 2 + 0.4 + rib + boss_d / 2;   // centre of the side bosses
boss_offy = pcb.y / 2 + 0.4 + rib + boss_d / 2;  // centre of the top/bottom bosses
// Top and bottom edges are arcs: radius from the chord (plate width) and the drop.
arc_r  = arc_r_;   // the case's walls follow the cavity arcs
plate_arc_r = (pow(plate_w, 2) / 4 + pow(plate_sag, 2)) / (2 * plate_sag);   // the plate's own arcs (preview ghost only)
function sag(x) = arc_r - sqrt(pow(arc_r, 2) - pow(min(abs(x), plate_w / 2), 2));   // drop at x
esp_usb_y = in_bot + 0.8 + sag(esp_x - esp.x / 2);  // USB edge: clears the floor at the board's outer corner
esp_cy = esp_usb_y + esp.y / 2;                      // PCB centre

module rrect(w, h, r) { offset(r) square([w - 2 * r, h - 2 * r], center = true); }

// Inside outline of the shell: the plate's outline plus the fit clearance, with arced top and bottom.
module cav2d() {
  offset(r = ri) offset(delta = -ri) intersection() {
    translate([-in_w / 2, in_bot - bot_extra]) square([in_w, in_top - in_bot + bot_extra]);
    translate([0, plate_h / 2 - arc_r]) circle(r = arc_r + fit, $fn = 1440);
    translate([0, -plate_h / 2 + arc_r]) circle(r = arc_r + 0.3 + bot_extra, $fn = 1440);
  }
}
// The wall plate's own outline (for the preview ghost).
module plate2d() {
  offset(r = plate_r) offset(delta = -plate_r) intersection() {
    square([plate_w, plate_h], center = true);
    translate([0, plate_h / 2 - plate_arc_r]) circle(r = plate_arc_r, $fn = 1440);
    translate([0, -plate_h / 2 + plate_arc_r]) circle(r = plate_arc_r, $fn = 1440);
  }
}

// Rectangular frame wall: outline of size s, thickness t, height h, built back from z_top.
module frame(s, t, h, z_top, gap = 0) {
  translate([0, 0, z_top - h]) linear_extrude(h) difference() {
    square([s.x + 2 * t, s.y + 2 * t], center = true);
    square(s, center = true);
    if (gap > 0) {
      square([gap, s.y + 4 * t], center = true);   // gaps at the top/bottom midpoints
      square([s.x + 4 * t, gap], center = true);   // gaps at the left/right midpoints
    }
  }
}

module boss(d, h, hole, z_top) {
  translate([0, 0, z_top - h]) difference() {
    cylinder(d = d, h = h);
    translate([0, 0, -1]) cylinder(d = hole, h = h + 1 - 0.8 + 0.8);  // blind: stops at z_top
  }
}

module shell_solid() {
  hull() {
    linear_extrude(depth - edge) offset(r = wall) cav2d();
    linear_extrude(depth) offset(r = wall - edge) cav2d();
  }
}

module cavity() {
  translate([0, 0, -1]) linear_extrude(zi + 1) cav2d();
  // flared mouth, sides only (the top and bottom edges carry the tongue and the latch)
  if (base_extra > 0) hull() {
    translate([0, 0, -1]) linear_extrude(1.01) scale([(in_w + 2 * base_extra) / in_w, 1]) cav2d();
    translate([0, 0, base_taper]) linear_extrude(0.01) cav2d();
  }
}

module internals() {
  // top tongue: hooks into the slot in the plate's top rim (hook in, swing down, screw at the bottom)
  translate([-(hook_w - 0.6) / 2, in_top - hook_len, 0.25]) cube([hook_w - 0.6, hook_len + 0.5, hook_t - 0.5]);
  // display: locating ribs and four clamp bosses
  translate([0, disp_y, 0]) {
    frame([pcb.x + 0.8, pcb.y + 0.8], rib, lcd_stack - glass_recess, zi, gap = 12);   // flush with the PCB back: the header overhangs the board edge
    for (p = [[boss_off, 0], [-boss_off, 0], [0, boss_offy], [0, -boss_offy]])
      translate([p.x, p.y, 0]) boss(boss_d, lcd_stack - glass_recess, 2.2, zi);   // flush with the PCB back
  }
  // PIR: standoffs, plus a heat shield wall with a notch for the wires
  if (pir_type == "am312")
    translate([0, pir_y, zi - am_sleeve]) cylinder(d = am_flange_d + 4, h = am_sleeve);
  if (pir_type == "hcsr501") translate([0, pir_y, 0]) {
    for (s = [-1, 1]) translate([s * pir_hole_dx, 0, 0]) boss(5, pir_standoff, 1.8, zi);
    difference() {
      frame([pir_pcb.x + 6, pir_pcb.y + 6], rib, 16, zi);
      translate([-4, pir_pcb.y / 2, zi - 17]) cube([8, 10, 18]);
    }
  }
  // status LED sleeve
  if (use_ext_led)
    translate([led_x, led_y, zi - led_sleeve]) cylinder(d = led_flange + 3, h = led_sleeve);
  // onboard LED: short light tube from the front plate toward the LED (stops light leaking sideways)
  translate([esp_x - esp.x / 2 + ob_led.x, esp_usb_y + ob_led.y, zi - (esp_gap - 2)])
    cylinder(d = 9.5, h = esp_gap - 2);
  // ESP32: corner guides and standoff pads
  translate([esp_x, esp_cy, 0]) {
    // guide walls around the PCB plus the antenna overhang
    translate([0, esp_ant / 2, 0])
      frame([esp.x + 0.6, esp.y + esp_ant + 0.6], rib, esp_gap + 1.6 + 1.5, zi, gap = 8);
    // Three pads press on flat metal, not on the board's edges, where the header solder joints are:
    // one on the module's shield can, one on each USB-C shell. Positions are from the PCB's
    // bottom-left corner (USB end down, parts side facing you).
    for (p = [[esp.x / 2, 48, esp_gap - 3.7, 6],     // module can (3.7 mm tall)
              [7.6, 3.5, esp_gap - 3.2, 4],          // left USB-C shell (3.2 mm tall)
              [21.0, 3.5, esp_gap - 3.2, 4]])        // right USB-C shell
      translate([p[0] - esp.x / 2, p[1] - esp.y / 2, zi - p[2]]) cylinder(d = p[3], h = p[2]);
  }
  // buck converter: guides and standoff pads
  translate([buck_x, buck_y, 0]) {
    frame([buck.x + 0.6, buck.y + 0.6], rib, buck_standoff + 4, zi, gap = 10);
    for (sx = [-1, 1], sy = [-1, 1])
      translate([sx * (buck.x / 2 - 2.5), sy * (buck.y / 2 - 2.5), zi - buck_standoff])
        cylinder(d = 3.5, h = buck_standoff);
  }
  // stylus tube: a solid block from the front plate back, so it prints without supports face-down
  if (use_stylus) {
    sy0 = st_top + stylus_proud - stylus_len - 1.5;   // 1.5 mm closed bottom
    translate([stylus_x, sy0, 0]) hull() {
      translate([0, 0, stylus_z]) rotate([-90, 0, 0]) cylinder(d = stylus_d + stylus_clr + 2.4, h = in_top - sy0 + 0.1);
      translate([-(stylus_d + stylus_clr + 2.4) / 2, 0, zi - 0.1]) cube([stylus_d + stylus_clr + 2.4, in_top - sy0 + 0.1, 0.1]);
    }
  }
  // tamper switch pillar: glue or screw a microswitch to its back face
  if (use_tamper) {
    pz = tamper_post_z + switch_h + 0.5;   // back face of the pillar
    translate([tamper_x - 8, tamper_y - 6, pz]) cube([16, 12, zi - pz]);
  }
}

module cutouts() {
  // display window, chamfered toward the front
  translate([active_off.x, disp_y + active_off.y, 0]) hull() {
    translate([-active.x / 2, -active.y / 2, zi - 1]) cube([active.x, active.y, 0.1]);
    translate([-active.x / 2 - front, -active.y / 2 - front, depth])
      cube([active.x + 2 * front, active.y + 2 * front, 0.1]);
  }
  // shallow recess that locates the glass (keep it clear of the touch area)
  translate([-(glass.x + 0.6) / 2, disp_y - (glass.y + 0.6) / 2, zi - 1])
    cube([glass.x + 0.6, glass.y + 0.6, 1 + glass_recess]);
  // status LED: blind pocket that leaves a thin diffuser skin, flange pocket behind it
  if (use_ext_led) {
    translate([led_x, led_y, zi - 1]) cylinder(d = led_hole, h = 1 + front - led_skin);
    translate([led_x, led_y, zi - led_sleeve - 1]) cylinder(d = led_flange, h = led_sleeve + 1);
  }
  // onboard LED light well: through the tube and front plate, leaving a thin diffuser skin
  translate([esp_x - esp.x / 2 + ob_led.x, esp_usb_y + ob_led.y, zi - esp_gap])
    cylinder(d = 7, h = esp_gap + front - ob_led_skin);   // wider than the LED: 1 mm of slack each way
  // PIR lens hole
  if (pir_type == "hcsr501")
    translate([0, pir_y, zi - 1]) cylinder(d = pir_hole, h = front + 2);
  if (pir_type == "am312") {
    translate([0, pir_y, zi - 1]) cylinder(d = am_dome_d + 0.4, h = front + 2);   // dome through the face
    translate([0, pir_y, zi - am_sleeve - 1]) cylinder(d = am_flange_d + 0.4, h = am_sleeve + 1); // flange and body
  }
  // stylus bore through the top wall, plus a key slot for the tab (tab points toward the wall)
  if (use_stylus) {
    by = st_top + stylus_proud - stylus_len;
    translate([stylus_x, by, stylus_z]) rotate([-90, 0, 0]) cylinder(d = stylus_d + stylus_clr, h = stylus_len);
    kl = stylus_tab[2] - stylus_proud + 0.5;            // tab length below the top surface
    translate([stylus_x - (stylus_tab[0] + stylus_clr) / 2, st_top - kl, stylus_z - (stylus_tab[1] - stylus_d / 2) - stylus_clr / 2])
      cube([stylus_tab[0] + stylus_clr, kl + 1, stylus_tab[1] - stylus_d / 2 + stylus_clr / 2]);
    // chamfered mouth
    translate([stylus_x, st_top - 1.2, stylus_z]) rotate([-90, 0, 0]) cylinder(d1 = stylus_d + stylus_clr, d2 = stylus_d + stylus_clr + 2.4, h = 1.21);
  }
  // USB-C slot in the bottom wall, lined up with the ESP's connector
  usb_z = zi - esp_gap + 1.6;   // USB-C centre: 1.6 mm in front of the PCB face
  translate([esp_x - usb_slot.x / 2, in_bot - bot_extra - wall - 1, usb_z - usb_slot.y / 2])
    cube([usb_slot.x, esp_usb_y - (in_bot - bot_extra - wall - 1) + 0.01, usb_slot.y]);
  // vents: bottom wall under the buck and ESP, top wall across. None near the PIR.
  for (x = [buck_x - 6, buck_x, buck_x + 6, esp_x + 17])
    translate([x - 1, in_bot - bot_extra - wall - 1, 12]) cube([2, wall + 2 + bot_extra + sag(x), 12]);
  for (x = [-30 : 6 : 30])
    translate([x - 1, in_top - 1 - sag(x), 12]) cube([2, wall + 2, 12]);
  // channel the latch arm rides in, from the wall to the window (copies the old cover)
  translate([-(latch_w + 0.6) / 2, in_bot - latch_recess, -1])
    cube([latch_w + 0.6, latch_recess + 0.01, latch_reach + 1]);
  // latch window: the hook drops in here, and its back face catches the window's back edge
  translate([-(latch_w + 1) / 2, in_bot - bot_extra - wall - 1, latch_win_z])
    cube([latch_w + 1, wall + 2 + bot_extra + sag(latch_w / 2), latch_hook + latch_win_back + latch_win_front]);
}

// Catch ridge: rounded on the wall side, sheer face at the window's back edge.
module catch_ridge() {
  R = (ridge_len * ridge_len + ridge_h * ridge_h) / (2 * ridge_h);
  fl = in_bot - latch_recess;   // recess floor
  translate([-latch_w / 2, 0, 0]) intersection() {
    translate([0, fl, latch_win_z - ridge_len]) cube([latch_w, ridge_h, ridge_len]);
    translate([0, fl + ridge_h - R, latch_win_z]) rotate([0, 90, 0]) cylinder(r = R, h = latch_w, $fn = 360);
  }
}

// Land under the latch arm: keeps the floor height there when bot_extra lowers the rest of the floor.
module latch_land() {
  if (bot_extra > 0) linear_extrude(zi) difference() {
    translate([-land_w / 2, in_bot - bot_extra - 0.5]) square([land_w, bot_extra + 1.5]);
    translate([0, -plate_h / 2 + arc_r]) circle(r = arc_r + 0.3, $fn = 1440);   // the unlowered floor
  }
}

module shell() {
  difference() {
    union() {
      difference() { shell_solid(); cavity(); }
      latch_land();
      intersection() { internals(); linear_extrude(zi) cav2d(); }
    }
    cutouts();
  }
  catch_ridge();   // added after the cutouts so the recess doesn't remove it
}

// Display clamp frame: one flat ring that screws into the four display bosses
// and presses the PCB edge all the way round (replaces the four tabs).
// Notch at the bottom-right clears the header, which overhangs the PCB edge, and its right-angle pins.
frame_t    = 2.4;   // thickness
frame_lap  = 3;     // how far it overlaps onto the PCB
hdr_notch  = [7, 45];   // x range of the notch, from the display centre (header is about 8.4 to 41.4)
module disp_frame() {
  ox = pcb.x / 2 + 0.4 + rib;  oy = pcb.y / 2 + 0.4 + rib;   // outside of the locating ribs
  linear_extrude(frame_t) difference() {
    union() {
      offset(r = 1) offset(delta = -1) square([2 * ox, 2 * oy], center = true);
      for (p = [[boss_off, 0], [-boss_off, 0], [0, boss_offy], [0, -boss_offy]])
        hull() {
          translate(p) circle(d = boss_d + 1);
          translate([p.x * 0.9, p.y * 0.9]) square(p.x == 0 ? [boss_d + 4, 0.1] : [0.1, boss_d + 4], center = true);
        }
    }
    square([pcb.x - 2 * frame_lap, pcb.y - 2 * frame_lap], center = true);   // window: leaves frame_lap on the PCB
    for (p = [[boss_off, 0], [-boss_off, 0], [0, boss_offy], [0, -boss_offy]])
      translate(p) circle(d = 2.8);                                           // M2.5 clearance
    translate([hdr_notch[0], -oy - 5]) square([hdr_notch[1] - hdr_notch[0], frame_lap + 5 + 1.6 + 0.01]);
  }
}

// Clamp tab: screws into a display boss and presses on the PCB edge by about 3 mm.
module tab() {
  difference() {
    hull() {
      cylinder(d = 7, h = 2);
      translate([boss_d / 2 + 0.4 + rib + 3, -4, 0]) cube([0.1, 8, 2]);
    }
    translate([0, 0, -1]) cylinder(d = 2.7, h = 4);
  }
}

if (part == "shell") shell();
else if (part == "shell_print") translate([0, 0, depth]) rotate([180, 0, 0]) shell();   // front face on the bed
// Quick fit test: just the bottom 14 mm of the shell, to check the latch before the full print.
else if (part == "latchtest")
  intersection() { shell(); translate([-100, in_bot - bot_extra - 10, -1]) cube([200, 14 + 10 + bot_extra, depth + 2]); }
// Outline fit test: the first 8 mm of the case from the wall, to try on the plate. Print wall side down.
else if (part == "basering")
  intersection() { shell(); translate([-100, -100, -1]) cube([200, 200, 9]); }
else if (part == "frame") disp_frame();
else if (part == "tabs") for (i = [0 : 3]) translate([0, i * 12, 0]) tab();
else if (part == "preview") {
  shell();
  // ghost of the wall plate, for checking clearances
  %difference() {
    linear_extrude(plate_rim) plate2d();
    translate([-plate_w / 2 + hole_left + hole_w / 2, plate_h / 2 - hole_top - hole_h / 2, -1])
      linear_extrude(plate_rim + 2) rrect(hole_w, hole_h, 4);
  }
}
