// Wall panel: printed base plate. It screws to a single-gang electrical box and the
// front shell (shell.scad) clips onto it. It is the inverse of the shell: the outline,
// the top slot and the bottom latch are all taken from the shell's own dimensions.
//
// Same axes as the shell: X = width, Y = up, Z = out from the wall (wall at z = 0).
//
// Two printed pieces:
//   bp_part = "plate"  the plate. Print wall side down, no supports.
//   bp_part = "latch"  the springy latch arm. It prints lying on its side, so the
//                      layers run along the arm and it can flex. Push it into the
//                      plate from the wall side before the plate is screwed on; the
//                      wall then holds it in. A drop of glue is optional.
//   bp_part = "check"  plate + latch, in place (for an interference test with the shell)
//   bp_part = "preview" plate, latch and a ghost of the shell
//
// Screws: two 6-32 device screws into a single-gang box, 83.34 mm apart, on the
// plate's centre, with a box-sized opening between
// them. The holes are slots to take up a few mm.

include <shell.scad>
part = "none";            // stop the included file drawing the shell

bp_part = "plate";

/* ---------- Plate ---------- */
bp_shrink = 0.2;   // plate outline drawn this much smaller than the nominal plate, per side (print tolerance)
bp_t      = 2.4;   // back panel thickness
bp_rim_h  = 6;     // rim height from the wall (the original lip was 7.06)
bp_rim_t  = 1.6;

/* ---------- Top slot (takes the shell's tongue) ---------- */
bp_slot_depth = 5 + 1;      // the shell tongue is up to 5 long; 1 mm spare
bp_top_blk    = [hook_w + 8, bp_slot_depth + 2.5, 6];   // block that the slot is cut into

/* ---------- Single-gang box screws ---------- */
box_x     = 0;   // the plate is centred on the box
box_y     = 0;
box_pitch = 83.34;   // 3.281 in, standard device mounting
screw_d   = 4.2;     // 6-32 clearance
screw_slot = 4;      // slot length added to the hole, vertical
box_open  = [46, 66]; // wire opening sized for a single-gang box (inside about 51 x 76), between the screws

/* ---------- Latch (matches the shell's channel, ridge and window) ---------- */
la_w    = latch_w - 0.4;                              // arm width (channel is latch_w + 0.6)
la_bot  = in_bot - latch_recess + ridge_h + 0.1;      // arm underside: just clears the catch ridge
la_extra = 1.5;    // extra reach out from the wall: the first arm (0) fell short of the window
la_t    = 1.6;                                        // arm thickness
la_drop = 4.0;                                        // how far the hook hangs below the arm (1.6 did not hold; 3.0 held with play)
la_flex = 2.0;                                        // room above the arm for it to lift
la_fl_t = 2.0;                                        // foot flange thickness (sits in a pocket on the wall side)
la_fl_h = 14;                                         // flange height above the arm underside
la_nub  = [2.0, 3.0];                                 // key at the flange top (out from the wall, height): stops it sliding down
la_blk_t = 5.4;                                       // thickness of the plate's block around the latch
la_clr  = 0.25;
la_top  = la_bot + la_fl_h;

module bp_outline() { offset(delta = -bp_shrink) plate2d(); }

module latch() {
  reach = latch_reach + la_extra;
  hb = reach - latch_hook;   // hook's catching face
  rotate([0, -90, 0]) linear_extrude(la_w, center = true) polygon([
    [0, la_bot], [hb, la_bot], [hb, la_bot - la_drop], [hb + 0.6, la_bot - la_drop],
    [reach, la_bot + 0.3], [reach, la_bot + la_t],
    [la_fl_t + 1.5, la_bot + la_t], [la_fl_t, la_bot + la_t + 1.5],
    [la_fl_t, la_top - la_nub[1]], [la_fl_t + la_nub[0], la_top - la_nub[1]],
    [la_fl_t + la_nub[0], la_top], [0, la_top]]);
}

module plate() {
  difference() {
    union() {
      linear_extrude(bp_t) bp_outline();
      // rim
      linear_extrude(bp_rim_h) difference() { bp_outline(); offset(delta = -bp_rim_t) bp_outline(); }
      // block behind the top slot, and block around the latch
      intersection() {
        linear_extrude(bp_rim_h) bp_outline();
        union() {
          translate([-bp_top_blk.x / 2, plate_h / 2 - bp_top_blk.y, 0]) cube(bp_top_blk);
          translate([-la_w / 2 - 4, -plate_h / 2 - 1, 0]) cube([la_w + 8, la_top + 3 + plate_h / 2 + 1, la_blk_t]);
        }
      }
    }
    // wire opening
    translate([box_x, box_y, -1]) linear_extrude(bp_rim_h + 2) rrect(box_open.x, box_open.y, 4);
    // box screws
    for (s = [-1, 1]) translate([box_x, box_y + s * box_pitch / 2, -1]) linear_extrude(bp_rim_h + 2) hull()
      for (d = [-1, 1]) translate([0, d * screw_slot / 2]) circle(d = screw_d);
    // top slot: open at the top edge and at the wall
    translate([-hook_w / 2, plate_h / 2 - bp_slot_depth, -0.01]) cube([hook_w, bp_slot_depth + 5, hook_t + 0.01]);
    // latch: notch for the arm (through), pocket for the flange (wall side), recess for the key
    translate([-la_w / 2 - la_clr, -plate_h / 2 - 5, -1]) cube([la_w + 2 * la_clr, la_bot + la_t + la_flex + plate_h / 2 + 5, bp_rim_h + 2]);
    translate([-la_w / 2 - la_clr, -plate_h / 2 - 5, -0.01]) cube([la_w + 2 * la_clr, la_top + la_clr + plate_h / 2 + 5, la_fl_t + 0.2]);
    translate([-la_w / 2 - la_clr, la_top - la_nub[1] - la_clr, 0]) cube([la_w + 2 * la_clr, la_nub[1] + 2 * la_clr, la_fl_t + la_nub[0] + 0.3]);
  }
}

if (bp_part == "plate") plate();
else if (bp_part == "latch") rotate([0, 90, 0]) latch();   // on its side, for printing
else if (bp_part == "check") { plate(); latch(); }
else if (bp_part == "hit") intersection() { shell(); union() { plate(); latch(); } }   // must come out empty
else if (bp_part == "preview") { plate(); color("orange") latch(); %shell(); }
else if (bp_part == "latch_inplace") latch();
else if (bp_part == "shell") shell();
