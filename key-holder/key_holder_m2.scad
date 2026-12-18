// Round key holder held together by a steel M2 bolt and hex nut.
//
// Plate A carries a hollow sleeve the keys turn on, a hex pocket that traps
// the nut, and a loop for the car key ring. Plate B has a counterbore that
// hides the bolt head. The steel bolt runs through the sleeve and takes the
// bending load, so the plastic only has to locate the keys.
//
// Assembly: drop the nut into plate A's hex pocket, slide the keys onto the
// sleeve, lay plate B on top, then pass the bolt through plate B and tighten
// it into the nut with a hex key or screwdriver.
//
// All dimensions in millimetres. Open in OpenSCAD, pick `part`, F6, export STL.

/* [What to render] */
part = "print"; // ["print", "assembled", "plate_a", "plate_b"]

/* [Main dimensions] */
plate_r    = 13;    // plate radius
rod_len    = 15;    // clear space between the plates (key stack height)
rod_d      = 5;     // sleeve outer diameter - must pass through your key holes

/* [Hardware] */
bolt_len   = 21;    // bolt length measured under the head
bolt_hole  = 2.4;   // clearance hole for the M2 shank
head_d     = 4.4;   // counterbore for the head (M2 socket or pan head, with play)
head_h     = 2.2;   // counterbore depth
nut_af     = 4.0;   // nut width across flats (M2 = 4.0)
nut_h      = 1.6;   // nut thickness (M2 = 1.6)
nut_play   = 0.3;   // extra width so the nut drops in

/* [Plates] */
plate_b_t  = 3.5;   // thickness of the head-side plate
floor_a    = 1.5;   // plastic between the nut pocket and the sleeve

/* [Keyring loop] */
loop_hole_d = 5;    // hole for the car key ring
loop_wall   = 2.5;  // material around the hole

/* [Quality] */
$fn = 96;

eps = 0.01;

// Plate A is as thick as it needs to be for the bolt tip to end flush with
// its outer face, so nothing sharp sticks out.
plate_a_t    = bolt_len - (plate_b_t - head_h) - rod_len;
nut_pocket_h = plate_a_t - floor_a;

assert(nut_pocket_h >= nut_h + 0.2,
       "Bolt too short for these settings: reduce rod_len or plate_b_t");

// Disc with chamfered top and bottom edges.
module disc(r, t, c = 0.6) {
    hull() {
        cylinder(r1 = r - c, r2 = r, h = c);
        translate([0, 0, t - c]) cylinder(r1 = r, r2 = r - c, h = c);
    }
}

module plate_a() {
    loop_r = loop_hole_d / 2 + loop_wall;
    loop_x = plate_r + loop_hole_d / 2 + 0.8;

    difference() {
        union() {
            disc(plate_r, plate_a_t);
            // key ring tab, blended into the plate
            hull() {
                translate([plate_r - loop_r - 1, 0, 0]) cylinder(r = loop_r, h = plate_a_t);
                translate([loop_x, 0, 0])               cylinder(r = loop_r, h = plate_a_t);
            }
            // sleeve, with a fillet at the root
            translate([0, 0, plate_a_t - eps]) {
                cylinder(d1 = rod_d + 2, d2 = rod_d, h = 1);
                cylinder(d = rod_d, h = rod_len + eps);
            }
        }
        translate([loop_x, 0, -eps]) cylinder(d = loop_hole_d, h = plate_a_t + 2 * eps);
        // bolt hole through plate and sleeve
        translate([0, 0, -eps]) cylinder(d = bolt_hole, h = plate_a_t + rod_len + 2 * eps, $fn = 32);
        // hex pocket trapping the nut, open on the outer face
        translate([0, 0, -eps])
            cylinder(d = (nut_af + nut_play) / cos(30), h = nut_pocket_h + eps, $fn = 6);
    }
}

// Modelled in its assembled orientation: the inner face is at z = 0 and the
// counterbore opens on the top (outer) face.
module plate_b() {
    difference() {
        disc(plate_r, plate_b_t);
        translate([0, 0, -eps]) cylinder(d = bolt_hole, h = plate_b_t + 2 * eps, $fn = 32);
        translate([0, 0, plate_b_t - head_h]) cylinder(d = head_d, h = head_h + eps, $fn = 48);
    }
}

if (part == "plate_a") plate_a();
else if (part == "plate_b") translate([0, 0, plate_b_t]) rotate([180, 0, 0]) plate_b();
else if (part == "assembled") {
    color("SteelBlue") plate_a();
    color("Orange") translate([0, 0, plate_a_t + rod_len]) plate_b();
    // hardware, for checking the fit
    %translate([0, 0, plate_a_t + rod_len + plate_b_t - head_h]) {
        cylinder(d = 3.8, h = 2);
        translate([0, 0, -bolt_len]) cylinder(d = 2, h = bolt_len);
    }
    %translate([0, 0, nut_pocket_h - nut_h]) cylinder(d = nut_af / cos(30), h = nut_h, $fn = 6);
}
else { // print layout: both plates flat with their outer faces on the bed
    plate_a();
    translate([-(2 * plate_r + 6), 0, plate_b_t]) rotate([180, 0, 0]) plate_b();
}

echo(str("Plate A thickness: ", plate_a_t, " mm, nut pocket depth: ", nut_pocket_h, " mm"));
