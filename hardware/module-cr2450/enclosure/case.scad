// Case for the module-cr2450 board (ESP32-H2 Matter button, CR2450 on the back), 3D printed.
//
// Three parts:
//   shell   front: top plate with the button, side walls; ribs hold the board from the top
//   cover   back: removable, snaps into the shell; posts hold the board from below; off for a battery change
//   button  separate cap through the top plate onto SW1; print it in white or natural PLA/PETG: the LED (D1)
//           sits under the cap and lights a ring through 0.8 mm of plastic
// Walls and plates 1.6 mm (wall). No metal anywhere (antenna).
//
// Render one part:  openscad -D 'part="shell"' -o shell.stl case.scad   (part = shell | cover | button | all)
// Board coordinates (README of the board): mm from the top left corner of the PCB, y down, seen from the top
// side; the model uses x = board x, y = -board y, z = 0 at the bottom face of the PCB.

part = "all";          // shell | cover | button | all (assembly) | exploded | section

// ---------------------------------------------------------------- board (hardware/module-cr2450)
board_w   = 37.4;      // PCB width
board_h   = 30.5;      // PCB height
board_t   = 1.6;       // PCB thickness
ant       = 6.0;       // module antenna overhang above the top edge
top_parts = 3.2;       // tallest part on the top side: ESP32-H2-WROOM-02C (C1/C2 2.7, SW1 2.5)
holder_h  = 5.85;      // Keystone 3008 above the bottom face (DigiKey: 0.230 in)
sw_xy     = [20.9, 17.4];  // SW1 centre (PTS810, 4.2 x 3.2 mm, 2.5 mm tall)
sw_h      = 2.5;
led_xy    = [25.4, 16.8];  // D1 centre (0603 LED)

// ---------------------------------------------------------------- case
wall      = 1.6;       // walls, top plate, back plate
gap       = 0.25;      // PCB edge to inner wall, each side
r_in      = 1.2;       // inner corner radius (fits the R0.5 PCB corners)
part_clr  = 0.3;       // tallest top part to the button flange
holder_clr= 0.5;       // battery holder to the back plate
skirt     = 3.0;       // overlap of shell and cover (left, right and antenna side)
fit       = 0.1;       // clearance of the cover tongue in the shell skirt
snap      = 0.3;       // snap bump height
chamfer   = 0.6;       // outer edges

// button cap
btn_r     = 6.5;       // visible cap radius (hole: + btn_play)
btn_play  = 0.2;
btn_proud = 1.0;       // above the top surface at rest
csk       = 0.8;       // 45 degree countersink under the hole, the cap's cone seats in it
flange_t  = 1.0;
travel    = 0.3;       // PTS810 travel 0.25 mm
stem_r    = 1.5;
stem_gap  = 0.05;      // stem to SW1 at rest (no preload)
ring_in   = 3.4;       // light ring over D1 (4.5 mm from SW1): inner and outer radius
ring_out  = 5.6;
ring_skin = 0.8;       // plastic left over the ring

$fn = 72;

// ---------------------------------------------------------------- derived heights (z = PCB bottom face)
// the cap rests with its cone in the countersink, btn_play above z_in: the flange bottom is flange_t - btn_play
// below the plate
z_in  = board_t + top_parts + part_clr + travel + flange_t - btn_play;  // under side of the top plate
z_top = z_in + wall;
z_bi  = -(holder_h + holder_clr);                            // inside of the back plate
z_bo  = z_bi - wall;
y_cut = -(board_h + gap) + r_in;  // the skirt stops here: no shell below the PCB at the bottom edge,
                                  // where the cell slides out of the Keystone 3008

function P(b) = [b[0], -b[1]];    // board coordinates -> model

// cavity outline grown by d (d = 0: inner wall, d = wall: outside)
module outline(d = 0)
    translate([-gap, -(board_h + gap)])
        offset(r = r_in + d) offset(delta = -r_in)
            square([board_w + 2 * gap, board_h + ant + 2 * gap]);

module ring(d_out, d_in) difference() { outline(d_out); outline(d_in); }

// prism with a chamfer c on its top (or bottom) edge
module slab(z0, h, d, c = 0, at_top = true) {
    hull() {
        translate([0, 0, at_top ? z0 : z0 + c]) linear_extrude(h - c) outline(d);
        translate([0, 0, at_top ? z0 : z0]) linear_extrude(at_top ? h : c) outline(d - c);
    }
}

// rectangle in board coordinates, as a block from z0 to z1
module bblock(x0, y0, x1, y1, z0, z1) translate([x0, -y1, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);

// triangular bump along a straight wall face: centre c (model xy), along "dir" ("x" or "y"), outward n (+1/-1)
module bump(c, len, z, h, dir, n) {
    pts = [[0, -h - 0.1], [h, -0.1], [h, 0.1], [0, h + 0.1], [-0.2, h + 0.1], [-0.2, -h - 0.1]];
    if (dir == "y")   // face normal along x
        translate([c[0], c[1] - len / 2, z]) rotate([-90, 0, 0]) linear_extrude(len)
            mirror([n < 0 ? 1 : 0, 0]) polygon(pts);
    else              // face normal along y
        translate([c[0] - len / 2, c[1], z]) rotate([90, 0, 90]) linear_extrude(len)
            mirror([n < 0 ? 1 : 0, 0]) polygon(pts);
}

snaps = [  // [centre (model xy) on the shell's inner skirt face, direction along the face, outward normal]
    [[-gap - 0.8, -12], "y", -1],
    [[board_w + gap + 0.8, -12], "y", 1],
    [[board_w / 2, ant + gap + 0.8], "x", 1],
];
snap_z = -skirt / 2;

// ---------------------------------------------------------------- shell (front)
module shell() {
    difference() {
        union() {
            slab(0, z_top, wall, chamfer, true);
            // skirt: outer half of the wall below the PCB, left, right and antenna side
            intersection() {
                translate([0, 0, -skirt]) linear_extrude(skirt) ring(wall, 0.8);
                translate([-50, y_cut, -skirt - 1]) cube([200, 200, skirt + 2]);
            }
        }
        translate([0, 0, -1]) linear_extrude(z_in + 1) outline(0);
        // button hole, 45 degree countersink on the inside
        translate([each P(sw_xy), z_in - 0.01]) {
            cylinder(r = btn_r + btn_play, h = wall + 1);
            cylinder(r1 = btn_r + btn_play + csk + 0.01, r2 = btn_r + btn_play, h = csk + 0.01);
        }
        translate([each P(sw_xy), z_top - 0.4]) cylinder(r1 = btn_r + btn_play, r2 = btn_r + btn_play + 0.6, h = 0.41);
        // snap grooves
        for (s = snaps) bump(s[0], 9, snap_z, snap + 0.05, s[1], s[2]);
    }
    // ribs hanging from the top plate onto free strips of the PCB top side
    // (left, right and bottom edge; the top edge left of the module)
    intersection() {
        translate([0, 0, board_t]) linear_extrude(z_in - board_t + 0.01) outline(0.01);
        union() {
            bblock(-1, 0, 1.0, board_h, board_t, z_in + 0.01);
            bblock(36.4, 0, board_w + 1, board_h, board_t, z_in + 0.01);
            bblock(-1, 29.6, board_w + 1, board_h + 1, board_t, z_in + 0.01);
            bblock(-1, -0.6, 14.5, 0.5, board_t, z_in + 0.01);
        }
    }
}

// ---------------------------------------------------------------- cover (back)
posts = [[2.5, 8.0], [35.0, 8.0], [2.5, 27.8], [35.0, 27.8], [10.0, 1.9], [25.0, 1.9]];  // free spots, bottom side

module cover() {
    difference() {
        union() {
            slab(z_bo, wall, wall, 0.4, false);
            translate([0, 0, z_bi - 0.01]) linear_extrude(-skirt - z_bi + 0.01) ring(wall, 0);
            translate([0, 0, -skirt - 0.01]) linear_extrude(skirt + 0.01) union() {
                intersection() { ring(0.8 - fit, 0); translate([-50, y_cut]) square([200, 200]); }  // tongue
                intersection() { ring(wall, 0); translate([-50, y_cut - fit - 200]) square([200, 200]); }
            }
            for (p = posts) translate([each P(p), z_bi - 0.01]) cylinder(r = 1.25, h = -z_bi + 0.01, $fn = 32);
            for (s = snaps) bump([s[0][0] - (s[1] == "y" ? s[2] * fit : 0), s[0][1] - (s[1] == "x" ? s[2] * fit : 0)],
                                 8, snap_z, snap, s[1], s[2]);
        }
        // fingernail notch at the bottom edge, between cover and shell
        translate([board_w / 2 - 5, -(board_h + gap) - wall - 1, -1.2]) cube([10, 1 + wall - 0.8, 1.21]);
        // label on the outside of the back
        translate([board_w / 2, -(board_h - ant) / 2, z_bo - 0.01]) linear_extrude(0.41) mirror([1, 0])
            text("CR2450", size = 4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// ---------------------------------------------------------------- button cap, at its rest position
// The 45 degree cone is btn_play smaller than the countersink, so it seats btn_play higher; the stem then just
// touches SW1 (stem_gap), the switch spring keeps the cone in its seat.
module button() {
    z0 = z_in + btn_play;                 // flange top (cone base) at rest
    zf = z0 - flange_t;                   // flange bottom
    z_cap = z_top + btn_proud;
    translate([each P(sw_xy), 0]) difference() {
        union() {
            translate([0, 0, zf]) cylinder(r = btn_r + csk, h = flange_t);
            translate([0, 0, z0 - 0.01]) cylinder(r1 = btn_r + csk, r2 = btn_r, h = csk + 0.01);
            hull() {
                translate([0, 0, z0]) cylinder(r = btn_r, h = z_cap - z0 - 0.5);
                translate([0, 0, z0]) cylinder(r = btn_r - 0.5, h = z_cap - z0);
            }
            translate([0, 0, board_t + sw_h + stem_gap]) cylinder(r = stem_r, h = zf - board_t - sw_h - stem_gap + 0.01);
        }
        // light ring over the LED
        translate([0, 0, zf - 0.01]) difference() {
            cylinder(r = ring_out, h = z_cap - ring_skin - zf + 0.01);
            translate([0, 0, -1]) cylinder(r = ring_in, h = 50);
        }
    }
}

// ---------------------------------------------------------------- board, for the views only
module pcb() {
    color("darkgreen") translate([0, -board_h, 0]) linear_extrude(board_t)
        offset(r = 0.5) offset(delta = -0.5) square([board_w, board_h]);  // R0.5 corners
    color("silver") translate([17, -14, board_t]) cube([18, 20, top_parts]);                   // module
    color("gold") translate([each P([18.7, 17.0]), -5.0]) cylinder(r = 12.25, h = 5.0);       // CR2450
    color("dimgray") translate([each P([18.7, 17.0]), -holder_h]) cube([31, 6, 0.3], center = true);  // clip
    color("black") translate([sw_xy[0] - 2.1, -sw_xy[1] - 1.6, board_t]) cube([4.2, 3.2, sw_h]);
    color("red") translate([led_xy[0] - 0.8, -led_xy[1] - 0.4, board_t]) cube([1.6, 0.8, 0.8]);
}

module print_shell()  translate([0, 0, z_top]) rotate([180, 0, 0]) shell();   // top plate on the bed
module print_cover()  translate([0, 0, -z_bo]) cover();                         // back plate on the bed
module print_button() translate([0, 0, z_top + btn_proud]) rotate([180, 0, 0])  // cap top on the bed
                          translate([-sw_xy[0], sw_xy[1], 0]) button();

if (part == "shell") print_shell();
else if (part == "cover") print_cover();
else if (part == "button") print_button();
else if (part == "exploded") {
    color("lightgray", 0.9) translate([0, 0, 14]) shell();
    color("white") translate([0, 0, 24]) button();
    pcb();
    color("steelblue") translate([0, 0, -14]) cover();
}
else if (part == "section") difference() {
    union() { color("lightgray") shell(); color("white") button(); pcb(); color("steelblue") cover(); }
    translate([-50, -sw_xy[1], -50]) cube([200, 100, 100]);
}
else if (part == "all") { color("lightgray", 0.6) shell(); color("white") button(); pcb(); color("steelblue") cover(); }

echo(str("outside ", board_w + 2 * gap + 2 * wall, " x ", board_h + ant + 2 * gap + 2 * wall, " x ",
         z_top - z_bo, " mm (+ ", btn_proud, " mm button); z_in ", z_in, ", back inside ", z_bi));
