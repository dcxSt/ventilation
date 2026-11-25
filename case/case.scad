// =====================================================================
//  case.scad : 3D-printable enclosure for the ventilation fan controller
//
//  Two printed parts plus one small optional part:
//    BASE    holds the carrier PCB on 4 standoffs. It has the USB, DC jack
//            and fan-cable openings and the side vents.
//    LID     holds the "2.4 TFT + EC11" module on 4 standoffs under its
//            top plate (screen side out). It has the screen window, the
//            encoder bushing hole, the button hole and the top vents.
//    BUTTON  a printed extender cap for the push button. It is only used when
//            the switch's own cap doesn't reach the lid surface (see btn_ext).
//
//  Layout (see README.md): the module sits above the carrier PCB with its
//  long axis along the PCB's y axis. Its 12-pin header points at the far
//  wall, straight in line with J3. The ribbon goes up out of J3, runs
//  under the module to the far end, makes a U-turn and plugs into the
//  header. Both connector rows run along x, so the ribbon doesn't twist.
//
//  Coordinates: everything below is in the carrier PCB's KiCad frame.
//  Origin is the board's top-left corner, x to the right, y DOWN (as seen
//  from the component side), z up, and z = 0 is the underside of the base.
//  The final output is mirrored in y, so a top view looks like KiCad.
//  "Near" wall = USB end (small y), "far" wall = J3 / cable end (large y).
//
//  Display-module coordinates (u, v) are measured on the module, seen from
//  the SCREEN side: u from its left edge, v from its BOTTOM end (the end
//  away from the 12-pin header).
//
//  Re-export after changing a value:   ./build.sh   (from this folder)
//  or for one part:  openscad -D 'part="lid"' -o lid.stl case.scad
//
//  All dimensions in mm.
// =====================================================================

/* [Output] */
// What to show / export. base, lid and button come out in print orientation.
part = "assembled"; // [assembled, exploded, section, base_top, lid_inside, base, lid, button]
// Exploded-view spacing
explode = 28;
// Section view: cut along x (plane x = section_at) or y (plane y = section_at), PCB frame
section_axis = "x"; // [x, y]
// Section plane position; default x = 29 runs through the encoder
section_at = 29;

/* [PCB] */
pcb_w        = 84.0;   // board outline, x
pcb_h        = 58.5;   // board outline, y
pcb_t        = 1.6;    // board thickness
pcb_r        = 2.0;    // outline corner radius
pcb_holes    = [[4, 4], [80, 4], [4, 54.5], [80, 54.5]]; // M3 holes (x, y)
pcb_hole_d   = 3.2;    // mounting hole diameter
pcb_leads    = 2.5;    // THT leads below the board
// ESP32 DevKit footprint (incl. the USB end overhang, y < 0)
devkit_x0    = 9.0;
devkit_x1    = 37.6;
devkit_y0    = -2.5;
devkit_y1    = 51.6;
// Heights: MEASURE these with the DevKit plugged in (KiCad has no heights).
// The DevKit's own pin-header plastic (devkit_spacer_h) rests on top of the
// carrier's sockets, so the DevKit PCB bottom is socket + spacer = 11 mm up.
devkit_top   = 16.1;   // DevKit top above the carrier PCB top (8.5 + 2.5 + 1.6 + 3.5)
devkit_socket_h = 8.5; // carrier's female socket height
devkit_spacer_h = 2.5; // DevKit male-header plastic between socket and DevKit PCB
devkit_board_t  = 1.6; // DevKit PCB thickness (preview model)
devkit_board_w  = 28.6;// DevKit PCB width (preview model)
devkit_board_l  = 52.0;// DevKit PCB length (preview model)
devkit_row_pitch = 25.4; // socket row spacing (preview model)
devkit_socket_w = 2.5; // socket strip width (preview model)
devkit_socket_l = 38.1;// socket strip length, 15 pins (preview model)
devkit_socket_y = 6.0; // socket strip start from the DevKit USB end (preview model)
esp_can_w    = 18.0;   // ESP32-WROOM can (preview model)
esp_can_l    = 25.5;
usb_x        = 23.3;   // DevKit USB connector centre, x
usb_z        = 14.2;   // DevKit USB connector centre above the PCB top (MEASURE; 8.5 + 2.5 + 1.6 + 1.6)
usb_conn_w   = 8.0;    // USB receptacle width (preview model)
usb_conn_h   = 3.2;    // USB receptacle height (preview model)
usb_conn_l   = 5.5;    // USB receptacle depth (preview model)
// DC barrel jack J1 on the right edge, opening faces +x
jack_y       = 16.0;   // jack pin centre, y
jack_z       = 6.5;    // jack pin centre above the PCB top
jack_body_w  = 9.0;    // body width (y)
jack_body_h  = 11.0;   // body height (z)
jack_body_d  = 14.5;   // body depth (x, back from the board edge)
jack_overhang = -0.4;  // how far the jack face sticks out past x = pcb_w (negative = inside); moves the right wall
jack_bore_d  = 6.3;    // jack bore (preview model)
// 4-pin fan header J4 (preview model; the wall slot is set in clearances)
j4_x0        = 71.2;   // body outline (KiCad F.Fab)
j4_x1        = 81.3;
j4_y0        = 30.7;
j4_y1        = 36.5;
j4_plug_h    = 13.0;   // mated fan plug top above the PCB top
// J3 1x12 2.54 mm header for the ribbon to the display module
j3_x0        = 40.0;   // first pin centre, x (pin 1)
j3_x1        = 67.94;  // last pin centre, x (pin 12)
j3_y         = 54.5;   // pin row, y
j3_pitch     = 2.54;
j3_body_h    = 2.5;    // header plastic height
j3_mate_h    = 16.5;   // top of the mated dupont housing above the PCB top
tall_parts_h = 11.0;   // other tall parts: barrel jack (the SMD 6.3 mm electrolytic is 7.7)

/* [display module] */
// ESTIMATES. Measure your module; see README "Measure these".
mod_w        = 46.0;   // module PCB width (u)
mod_l        = 100.0;  // module PCB length (v)
mod_t        = 1.6;    // module PCB thickness
mod_holes    = [[3, 3], [43, 3], [3, 97], [43, 97]]; // (u, v) hole centres
mod_hole_d   = 3.2;    // module mounting hole diameter
mod_back_h   = 3.0;    // tallest thing on the BACK (pins, header body)
// TFT
mod_tft_w    = 42.7;   // glass width (u)
mod_tft_l    = 60.0;   // glass length (v)
mod_tft_h    = 4.0;    // glass front above the module PCB front
mod_tft_top_off = 6.5; // module top (header) edge -> glass top edge
mod_tft_u_off = -1;    // module left edge -> glass left edge; -1 = centred
mod_act_w    = 36.7;   // active (visible) area width
mod_act_l    = 49.0;   // active area length
mod_act_top_off = 3.0; // glass top edge -> active area top edge
mod_act_u_off = -1;    // glass left edge -> active left edge; -1 = centred
// EC11 encoder
mod_enc_u    = 33.0;   // shaft centre from the left edge
mod_enc_v    = 34.0;   // shaft centre from the bottom end
mod_enc_body_w = 12.5; // body size along u
mod_enc_body_l = 13.5; // body size along v
mod_enc_body_h = 6.5;  // body top (metal frame) above the module PCB front
mod_enc_bush_d = 7.0;  // threaded bushing diameter (M7)
mod_enc_bush_h = 5.0;  // bushing length above the body
mod_enc_shaft_d = 6.0; // shaft diameter
mod_enc_shaft_l = 15.0;// shaft length above the bushing
// 12x12 tactile push button
mod_btn_u    = 15.0;   // centre from the left edge
mod_btn_v    = 25.0;   // centre from the bottom end
mod_btn_body = 12.0;   // square body size
mod_btn_body_h = 3.6;  // body top above the module PCB front
mod_btn_cap_d = 7.0;   // round actuator / cap diameter
mod_btn_top_h = 7.3;   // actuator top above the module PCB front
// 12-pin right-angle header on the top short edge
mod_hdr_u    = 23.0;   // header centre from the left edge
mod_hdr_len  = 30.5;   // header length (12 x 2.54)
mod_hdr_body = 2.5;    // header plastic body size
mod_hdr_out  = 20.0;   // room past the top edge: pins + dupont housing + bend
dupont_len   = 14.0;   // dupont housing length (preview model)
knob_d       = 16.0;   // knob diameter (MEASURE; checked against the window)
knob_h       = 12.0;
knob_gap     = 0.8;    // knob above the lid (preview model)
ribbon_t     = 1.3;    // ribbon / jumper wire thickness (preview + length estimate)

/* [clearances] */
clr_pcb_wall = 0.5;    // carrier PCB edge -> inner wall
clr_jack     = 0.3;    // DC jack face -> right inner wall (if the jack sticks out past the PCB)
clr_usb_wall = 1.0;    // DevKit USB end -> near inner wall
clr_devkit   = 1.0;    // DevKit top -> lowest part of the module back
cable_bend_h = 4.0;    // above the J3 housing so the ribbon can bend over
clr_enc      = 0.2;    // encoder body top -> lid inner surface
clr_front    = 0.5;    // TFT glass / button body -> lid inner surface
clr_mod_wall = 1.0;    // module edge -> inner wall
clr_hood     = 0.3;    // window hood bottom -> TFT glass
hood_inset   = 0.5;    // hood outer edge inset from the glass outline
hood_keepout = 0.5;    // hood clearance around encoder body / button flange
clr_hole     = 0.6;    // diametral clearance for bushing / plain button hole
clr_so_glass = 0.5;    // module standoff -> TFT glass edge (standoffs get a flat if needed)
fit          = 0.2;    // sliding fit (lid rebate, fan tab)
usb_w        = 13.5;   // USB cable opening (fits the plug overmould), full-width part
usb_h        = 9.0;    //   full-width height, centred on the connector
usb_r        = 1.5;    //   bottom corner radius
usb_top_ch   = 2.25;   //   45 deg chamfers above usb_h; keeps the top bridge to usb_w - 2 * this
usb_recess_w = 21.0;   // outside recess round the USB opening (thins the end wall to `wall`)
usb_recess_h = 11.0;   //   height at its back face; the roof rises 45 deg to the outside
jack_hole_d  = 11.0;   // DC plug opening (teardrop for printing)
fan_slot_w   = 8.0;    // fan cable exit, along y
fan_slot_h   = 5.0;    // fan cable exit, height
fan_slot_y   = 33.6;   // fan cable exit centre, y (level with J4)
fan_slot_z   = 15.0;   // fan slot bottom above the PCB top (just under the split line)
win_margin   = 1.0;    // window bigger than the active area, per side
btn_ext_fit  = 0.5;    // extender bore over the actuator (diametral)
btn_ext_clr  = 0.5;    // extender stem in the lid hole (diametral)
btn_ext_gap  = 0.4;    // extender flange -> lid inner surface
btn_ext_bore_clr = 0.2;// extender bore deeper than the actuator top
btn_ext_auto = 0.5;    // auto mode: use the extender if the actuator is below lid top + this
ribbon_slack = 15;     // extra ribbon wire on top of the longest path (bends, plugging in)

/* [print] */
wall         = 2.6;    // side walls (>= 2); the joint splits it into lip_t + fit + skirt
end_wall     = 6.5;    // near/far end walls; sets the plastic round the lid countersinks
floor_t      = 2.0;    // base floor
lid_t        = 2.0;    // lid top plate
corner_r     = 3.0;    // outer vertical corner radius
inner_r      = 1.0;    // inner cavity corner radius
edge_chamfer = 0.8;    // base bottom edge and lid top edge
hole_chamfer = 0.5;    // chamfer on lid holes
win_chamfer  = 2.5;    // 45 deg bevel on the outside of the window (per side, cut back near holes)
pcb_so_h     = 6.0;    // standoff height under the PCB (>= 5)
pcb_so_d     = 7.0;    // PCB standoff diameter
so_fillet    = 1.5;    // fillet (cone) at standoff roots
mod_so_d     = 6.0;    // module standoff diameter (self-tap); inserts -> min 7
boss_d       = 7.5;    // lid screw bosses (corners)
boss_protrude = 3.0;   // how far a boss sticks into the cavity from the end wall
lid_skirt    = 8.0;    // lid outer top -> base/lid split line
lip_h        = 2.5;    // locating lip on the base wall top
lip_t        = 1.2;    // lip thickness
lip_stop     = 0.5;    // lip ends this far short of the corner bosses
screw_mode   = "selftap"; // [selftap, insert]
selftap_d    = 2.7;    // pilot for M3 machine screws cut straight into plastic
mod_selftap_d = 2.7;   // pilot in the module standoffs (2.2 if the module needs M2.5)
insert_d     = 4.0;    // M3 heat-set insert hole
insert_depth = 5.7;    // M3 heat-set insert length
insert_wall  = 1.5;    // min plastic round an insert (standoffs grow to fit)
pilot_extra  = 1.0;    // blind holes this much deeper than the screw / insert
pilot_skin   = 1.0;    // solid plastic left under/over a blind pilot hole
teardrop_trunc = 1.15; // teardrop holes: flat top at this x radius
m3_clear_d   = 3.4;    // M3 clearance
csk_d        = 6.6;    // countersink for M3 flat-head (ISO 10642 / DIN 965)
lid_screw_len = 16;    // M3 countersunk lid screws
pcb_screw_len = 8;     // M3 pan-head PCB screws
mod_screw_len = 8;     // M3 pan-head module screws
btn_ext      = "auto"; // [auto, yes, no]
btn_ext_wall = 1.2;    // extender wall round the actuator
btn_ext_engage = 2.0;  // how far the actuator goes into the extender
btn_ext_flange_t = 1.0;// retaining flange thickness
btn_ext_flange_w = 2.0;// retaining flange overhang
btn_ext_proud = 1.5;   // extender top above the lid surface
btn_ext_top_ch = 0.6;  // chamfer on the extender top
btn_ext_roof = 1.0;    // minimum solid above the actuator bore
btn_ext_mouth_ch = 0.4;// 45 deg chamfer at the bore mouth (on the bed)
vent_w       = 2.0;    // side-wall vent slot width
vent_pitch   = 4.5;
vent_side_y0 = 4.0;    // left-wall vents span (y), beside the DevKit
vent_side_y1 = 50.0;
vent_side_z0 = 1.5;    // vent bottom above the PCB top
lid_vent_w   = 1.8;    // top-plate vent slots beside the module
lid_vent_pitch = 3.6;
lid_vent_y0  = 15.0;
lid_vent_y1  = 85.0;
lid_vent_margin = 2.0; // vents keep this far from the module and the walls
min_web      = 1.5;    // warn if two openings leave less than this between them
max_bridge   = 10.0;   // warn if a flat bridge is longer than this
layer_h      = 0.2;    // print layer height (hood thinner than this is dropped)
$fs = 0.4;
$fa = 4;

/* [Hidden] */
eps = 0.01;
BIG = 1000;

// ------------------------------------------------------------- derived
j3c      = (j3_x0 + j3_x1) / 2;
in_x0    = -clr_pcb_wall;
in_x1    = pcb_w + max(clr_pcb_wall, jack_overhang + clr_jack); // room for a jack nose past the edge
in_y0    = min(0, devkit_y0) - clr_usb_wall;          // near (USB) wall
mod_y0   = in_y0 + clr_mod_wall;                      // v = 0 end of module
mod_u0_x = j3c + mod_hdr_u;                           // pcb x where u = 0
in_y1    = max(pcb_h + clr_pcb_wall, mod_y0 + mod_l + mod_hdr_out);
out_x0   = in_x0 - wall;
out_x1   = in_x1 + wall;
out_y0   = in_y0 - end_wall;
out_y1   = in_y1 + end_wall;
mod_x_min = mod_u0_x - mod_w;
mod_x_max = mod_u0_x;

// z stack
pcb_bot_z   = floor_t + pcb_so_h;
pcb_top_z   = pcb_bot_z + pcb_t;
j3_top_z    = pcb_top_z + j3_mate_h;
mod_low_z   = max(pcb_top_z + devkit_top + clr_devkit,
                  j3_top_z + cable_bend_h,
                  pcb_top_z + tall_parts_h + clr_devkit);
mod_back_z  = mod_low_z + mod_back_h;
mod_front_z = mod_back_z + mod_t;
front_gap   = max(mod_enc_body_h + clr_enc, mod_tft_h + clr_front,
                  mod_btn_body_h + clr_front);
lid_in_z    = mod_front_z + front_gap;
lid_top_z   = lid_in_z + lid_t;
split_z     = lid_top_z - lid_skirt;

// module features (module coords)
tft_u0   = mod_tft_u_off < 0 ? (mod_w - mod_tft_w) / 2 : mod_tft_u_off;
tft_v1   = mod_l - mod_tft_top_off;
tft_v0   = tft_v1 - mod_tft_l;
act_u0   = tft_u0 + (mod_act_u_off < 0 ? (mod_tft_w - mod_act_w) / 2 : mod_act_u_off);
act_v1   = tft_v1 - mod_act_top_off;
act_v0   = act_v1 - mod_act_l;
win_rect = [act_u0 - win_margin, act_v0 - win_margin,
            act_u0 + mod_act_w + win_margin, act_v1 + win_margin];
tft_rect = [tft_u0, tft_v0, tft_u0 + mod_tft_w, tft_v1];
enc_rect = [mod_enc_u - mod_enc_body_w / 2, mod_enc_v - mod_enc_body_l / 2,
            mod_enc_u + mod_enc_body_w / 2, mod_enc_v + mod_enc_body_l / 2];
btn_rect = [mod_btn_u - mod_btn_body / 2, mod_btn_v - mod_btn_body / 2,
            mod_btn_u + mod_btn_body / 2, mod_btn_v + mod_btn_body / 2];
enc_hole_d = mod_enc_bush_d + clr_hole;
devkit_gap = devkit_socket_h + devkit_spacer_h;       // gap under the DevKit PCB
hood_z0  = mod_front_z + mod_tft_h + clr_hood;
hood_h   = lid_in_z - hood_z0;

// button extender
btn_top_z    = mod_front_z + mod_btn_top_h;
use_btn_ext  = btn_ext == "yes" ? true : btn_ext == "no" ? false
             : btn_top_z < lid_top_z + btn_ext_auto;
ext_od       = mod_btn_cap_d + btn_ext_fit + 2 * btn_ext_wall;
ext_flange_d = ext_od + 2 * btn_ext_flange_w;
ext_z0       = min(btn_top_z - btn_ext_engage,
                   lid_in_z - btn_ext_gap - btn_ext_flange_t);   // flange bottom
ext_z1       = lid_top_z + btn_ext_proud;
btn_hole_d   = use_btn_ext ? ext_od + btn_ext_clr : mod_btn_cap_d + clr_hole;

// window bevel: win_chamfer on each side, cut back on a side where it would
// come closer than min_web to the encoder / button hole (at the lid surface).
// Side order: 0 = left (u0), 1 = bottom (v0), 2 = right (u1), 3 = top (v1).
lid_holes = [[[mod_enc_u, mod_enc_v], enc_hole_d / 2 + hole_chamfer],
             [[mod_btn_u, mod_btn_v], btn_hole_d / 2 + hole_chamfer]];
function grow(r, c) = [r[0] - c[0], r[1] - c[1], r[2] + c[2], r[3] + c[3]];
function holes_gap(r) = min([for (h = lid_holes) circ_gap(h[0], h[1], r)]);
function best_ch(prev) =
    let(i = len(prev),
        ok = [for (k = [20 : -1 : 1]) let(c = win_chamfer * k / 20)
                if (holes_gap(grow(win_rect, concat(prev, [c], [for (j = [i + 1 : 1 : 3]) 0]))) >= min_web) c])
    len(ok) > 0 ? ok[0] : 0;
win_ch0  = best_ch([]);
win_ch1  = best_ch([win_ch0]);
win_ch2  = best_ch([win_ch0, win_ch1]);
win_ch3  = best_ch([win_ch0, win_ch1, win_ch2]);
win_ch   = [win_ch0, win_ch1, win_ch2, win_ch3];
win_top_rect = grow(win_rect, win_ch);                // window outline at the lid surface

// screws
pilot_d  = screw_mode == "insert" ? insert_d : selftap_d;
mod_pilot_d = screw_mode == "insert" ? insert_d : mod_selftap_d;
csk_h    = (csk_d - m3_clear_d) / 2;          // 90 deg countersink depth
csk_wall_y = end_wall + boss_protrude - boss_d / 2 - csk_d / 2 - edge_chamfer; // countersink rim -> end-face chamfer
csk_wall_x = wall + boss_d / 2 - csk_d / 2 - edge_chamfer;                     // countersink rim -> side-face chamfer
lid_engage = lid_screw_len - lid_skirt;
lid_pilot_depth = screw_mode == "insert" ? insert_depth + pilot_extra : lid_engage + pilot_extra;
pcb_pilot_depth = pcb_so_h + floor_t - pilot_skin;
mod_pilot_depth = front_gap + lid_t - pilot_skin;
mod_so_d_eff = screw_mode == "insert" ? max(mod_so_d, insert_d + 2 * insert_wall) : mod_so_d;

boss_pos = [[in_x0 + boss_d / 2, in_y0 + boss_protrude - boss_d / 2],
            [in_x1 - boss_d / 2, in_y0 + boss_protrude - boss_d / 2],
            [in_x0 + boss_d / 2, in_y1 - boss_protrude + boss_d / 2],
            [in_x1 - boss_d / 2, in_y1 - boss_protrude + boss_d / 2]];

usb_cz   = pcb_top_z + usb_z;
usb_rd   = max(0, end_wall - wall);            // USB recess depth
usb_top  = usb_cz + usb_h / 2 + usb_top_ch;    // top of the USB opening
jack_cz  = pcb_top_z + jack_z;
fan_z0   = pcb_top_z + fan_slot_z;

// helpers
// longest common metric screw length <= l
function std_len(l) = let(c = [for (x = [4, 5, 6, 8, 10, 12, 14, 16, 20, 25, 30]) if (x <= l) x]) c[len(c) - 1];
function rect_overlap(a, b) = a[0] < b[2] && b[0] < a[2] && a[1] < b[3] && b[1] < a[3];
function circ_rect(c, r, rc) =
    let(dx = max(rc[0] - c[0], 0, c[0] - rc[2]), dy = max(rc[1] - c[1], 0, c[1] - rc[3]))
    dx * dx + dy * dy < r * r;
function rect_gap(a, b) =
    let(dx = max(a[0] - b[2], b[0] - a[2], 0), dy = max(a[1] - b[3], b[1] - a[3], 0))
    sqrt(dx * dx + dy * dy);
function circ_gap(c, r, rc) =
    let(dx = max(rc[0] - c[0], 0, c[0] - rc[2]), dy = max(rc[1] - c[1], 0, c[1] - rc[3]))
    sqrt(dx * dx + dy * dy) - r;

// ------------------------------------------------------------- report
echo(str("CASE outer size: ", out_x1 - out_x0, " x ", out_y1 - out_y0, " x ", lid_top_z, " mm"));
echo(str("CASE split line z = ", split_z, ", PCB top z = ", pcb_top_z,
         ", module front z = ", mod_front_z, ", lid inner z = ", lid_in_z));
echo(str("CASE module standoffs: ", front_gap, " mm long; PCB standoffs: ", pcb_so_h, " mm"));
echo(str("CASE screws: lid 4x M3x", lid_screw_len, " countersunk (", lid_engage,
         " mm in base); PCB 4x M3x", pcb_screw_len, " pan; module 4x M3x", mod_screw_len, " pan"));
echo(str("CASE encoder bushing above lid: ", mod_front_z + mod_enc_body_h + mod_enc_bush_h - lid_top_z,
         " mm; shaft above lid: ",
         mod_front_z + mod_enc_body_h + mod_enc_bush_h + mod_enc_shaft_l - lid_top_z, " mm"));
echo(str("CASE button actuator top vs lid surface: ", btn_top_z - lid_top_z,
         " mm -> extender ", use_btn_ext ? "USED" : "not used"));
// ribbon: closed path, and the straight distance with the lid folded open
// 180 deg about its far bottom edge (y = out_y1, z = split_z)
rib_closed = (mod_low_z - j3_top_z) + (mod_y0 + mod_l + dupont_len + 2 * ribbon_t - j3_y)
             + PI * (mod_back_z - mod_hdr_body / 2 - mod_low_z) / 2;
rib_exit   = [mod_y0 + mod_l + dupont_len, mod_back_z - mod_hdr_body / 2];   // module housing wire end (y, z)
rib_open   = norm([2 * out_y1 - rib_exit[0] - j3_y, 2 * split_z - rib_exit[1] - j3_top_z]);
rib_need   = max(rib_closed, rib_open) + ribbon_slack;
rib_cm     = let(c = [for (l = [10, 15, 20, 30]) if (10 * l - 2 * dupont_len >= rib_need) l]) len(c) > 0 ? c[0] : 30;
echo(str("CASE ribbon J3 -> module header: ", round(rib_closed), " mm closed, ", round(rib_open),
         " mm with the lid folded open -> use a ", rib_cm, " cm F-F ribbon (",
         10 * rib_cm - 2 * dupont_len, " mm of wire between the housings)"));
echo(str("CASE window bevel per side (left, bottom, right, top): ", win_ch, " mm"));

module warn(cond, msg) { if (cond) echo(str("WARNING: ", msg)); }
warn(wall < 2, "wall thinner than 2 mm");
warn(floor_t < 1.6 || lid_t < 1.6, "floor or lid thinner than 1.6 mm");
warn(pcb_so_h < pcb_leads + 2.5, "PCB standoffs leave < 2.5 mm under the THT leads");
warn(end_wall < boss_d - boss_protrude - eps, "end_wall too thin: corner bosses stick out of the box");
warn(min(csk_wall_x, csk_wall_y) < min_web,
     str("lid countersinks leave only ", min(csk_wall_x, csk_wall_y), " mm to the outer edge chamfer; raise end_wall / wall"));
warn(min(lip_t, wall - lip_t - fit) < 1.2, "lip or lid skirt thinner than 1.2 mm at the joint; raise wall");
warn(in_y0 + boss_protrude > -clr_pcb_wall + eps, "near corner bosses reach the PCB edge");
warn(in_x0 + boss_d > devkit_x0 - 0.5, "near-left boss hits the DevKit USB end");
warn(mod_x_min < in_x0 + clr_mod_wall || mod_x_max > in_x1 - clr_mod_wall,
     "display module doesn't fit across the case; change mod_hdr_u / J3 position");
warn(mod_x_min < in_x0 + boss_d || mod_x_max > in_x1 - boss_d,
     "display module overlaps the corner bosses near the USB end");
warn(split_z < usb_cz + usb_recess_h / 2 + usb_rd + 1, "split line cuts the USB recess");
warn(usb_top > split_z - 2, "USB opening reaches the split line");
warn(usb_w - 2 * usb_top_ch > max_bridge, str("USB opening top is a ", usb_w - 2 * usb_top_ch, " mm bridge; raise usb_top_ch"));
warn(usb_recess_h < usb_h || usb_recess_w < usb_w + 2, "USB recess is smaller than the opening");
warn(usb_cz - usb_h / 2 < pcb_top_z + 1, "USB opening goes below the PCB top; check usb_z");
warn(split_z < jack_cz + jack_hole_d * 0.75 + 1, "split line cuts the DC jack hole");
warn(fan_z0 + fan_slot_h > split_z - 2, "fan slot reaches the split line");
for (i = [0:len(mod_holes) - 1]) {
    g = circ_gap(mod_holes[i], mod_pilot_d / 2, tft_rect) - clr_so_glass;   // pilot -> trimmed flat
    if (g < (mod_so_d_eff - mod_pilot_d) / 2)
        echo(str("CASE note: module standoff ", i, " at ", mod_holes[i], " gets a flat on the TFT-glass side (",
                 round(max(g, 0) * 100) / 100, " mm of plastic round the ", screw_mode == "insert" ? "insert" : "pilot", " there)"));
    warn(g < 0.8, str("module standoff ", i, " at ", mod_holes[i],
         " is too close to the TFT glass (check mod_holes / mod_tft_top_off)"));
    warn(circ_gap(mod_holes[i], mod_so_d_eff / 2, enc_rect) < 0.5 || circ_gap(mod_holes[i], mod_so_d_eff / 2, btn_rect) < 0.5,
         str("module standoff ", i, " hits the encoder or button body"));
}
warn(rect_overlap(enc_rect, tft_rect),
     "encoder body overlaps the TFT glass: the module estimates are inconsistent (measure mod_l, mod_enc_v, mod_tft_top_off)");
warn(rect_overlap(btn_rect, tft_rect), "button body overlaps the TFT glass (check estimates)");
warn(circ_gap([mod_enc_u, mod_enc_v], enc_hole_d / 2, win_rect) < min_web,
     "encoder hole is closer than min_web to the window");
warn(circ_gap([mod_btn_u, mod_btn_v], btn_hole_d / 2, win_rect) < min_web,
     "button hole is closer than min_web to the window");
warn(circ_gap([mod_enc_u, mod_enc_v], knob_d / 2, win_top_rect) < 0,
     str("a ", knob_d, " mm knob overhangs the screen window by ",
         -circ_gap([mod_enc_u, mod_enc_v], knob_d / 2, win_top_rect), " mm (measure knob_d and the encoder position)"));
warn(mod_front_z + mod_enc_body_h + mod_enc_bush_h - lid_top_z < 2,
     "encoder bushing sticks out < 2 mm: no room for the M7 nut (it's optional)");
warn(use_btn_ext && ext_z0 < mod_front_z + mod_btn_body_h + 0.2,
     "button extender flange would sit on the switch body; button geometry doesn't work, measure mod_btn_*");
warn(use_btn_ext && btn_top_z + btn_ext_bore_clr > ext_z1 - btn_ext_roof,
     "button actuator is too tall for the extender");
warn(!use_btn_ext && btn_top_z > lid_top_z + 4, "button actuator sticks out > 4 mm above the lid");
warn(lid_engage < 4, "lid screws engage < 4 mm in the base; use longer lid_screw_len");
warn(screw_mode == "insert" && lid_engage > insert_depth + 0.5,
     str("lid screws too long for the inserts; use M3x", std_len(lid_skirt + insert_depth + 0.5), " (set lid_screw_len)"));
warn(screw_mode != "insert" && lid_pilot_depth > split_z - floor_t, "lid screw pilot deeper than the boss");
warn(pcb_screw_len - pcb_t > pcb_pilot_depth, "PCB screws longer than the standoff pilot holes");
warn(mod_screw_len - mod_t > mod_pilot_depth, "module screws longer than the standoff pilot holes");

// ------------------------------------------------------------- 2D helpers
module rrect(x0, y0, x1, y1, r) {
    rr = max(0, min(r, (x1 - x0) / 2 - eps, (y1 - y0) / 2 - eps));
    if (rr > 0) translate([x0 + rr, y0 + rr]) offset(r = rr) square([x1 - x0 - 2 * rr, y1 - y0 - 2 * rr]);
    else translate([x0, y0]) square([x1 - x0, y1 - y0]);
}
module rect2d(r) translate([r[0], r[1]]) square([r[2] - r[0], r[3] - r[1]]);
module outer2d() rrect(out_x0, out_y0, out_x1, out_y1, corner_r);
module inner2d() rrect(in_x0, in_y0, in_x1, in_y1, inner_r);
// the lip stops short of each corner boss (square keep-out, no slivers)
module boss_zones(extra = 0)
    for (p = boss_pos) {
        r  = boss_d / 2 + lip_stop + extra;
        xs = p[0] < (in_x0 + in_x1) / 2 ? [out_x0 - 1, p[0] + r] : [p[0] - r, out_x1 + 1];
        ys = p[1] < (in_y0 + in_y1) / 2 ? [out_y0 - 1, p[1] + r] : [p[1] - r, out_y1 + 1];
        translate([xs[0], ys[0]]) square([xs[1] - xs[0], ys[1] - ys[0]]);
    }
module lip2d() difference() { offset(delta = lip_t) inner2d(); inner2d(); boss_zones(); }
module rebate2d() difference() {
    offset(delta = lip_t + fit) inner2d();
    offset(delta = -fit) inner2d();
    boss_zones(-fit);
}
// slot with round ends between two points
module slot2d(a, b, w) hull() { translate(a) circle(d = w); translate(b) circle(d = w); }
// teardrop (point up = +y), truncated, for horizontal holes printed without support
module teardrop2d(d) {
    r = d / 2;
    intersection() {
        hull() { circle(r = r); translate([0, r * sqrt(2)]) square(eps, center = true); }
        translate([-r, -r]) square([d, r + r * teardrop_trunc]);
    }
}
// USB opening profile, centred on the connector: rounded bottom corners,
// 45 deg chamfered top corners (short bridge, prints without support)
module usb2d() {
    hw = usb_w / 2; hh = usb_h / 2; c = usb_top_ch; r = max(eps, min(usb_r, hw - eps, hh - eps));
    hull() {
        for (s = [-1, 1]) translate([s * (hw - r), -hh + r]) circle(r = r);
        polygon([[-hw, -hh + r], [hw, -hh + r], [hw, hh], [hw - c, hh + c], [-hw + c, hh + c], [-hw, hh]]);
    }
}
// profile in (y, z), extruded along +x
module along_x(x0, len) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(len) children();
// profile in (x, z), extruded along -y from y0
module along_neg_y(y0, len) translate([0, y0, 0]) rotate([90, 0, 0]) linear_extrude(len) children();

// solid with a chamfer on the bottom (cb) and/or top (ct) edge
module shell_solid(z0, z1, cb, ct) hull() {
    translate([0, 0, z0]) linear_extrude(eps) offset(r = -cb) outer2d();
    translate([0, 0, z0 + cb]) linear_extrude(z1 - z0 - cb - ct) outer2d();
    translate([0, 0, z1 - eps]) linear_extrude(eps) offset(r = -ct) outer2d();
}

// place module-coordinate geometry (u, v, z=world) into the PCB frame
module mod_place() translate([mod_u0_x, mod_y0, 0]) mirror([1, 0, 0]) children();

// vertical screw hole going DOWN from z = 0 (local), pilot or insert
module hole_down(depth) {
    translate([0, 0, -depth]) cylinder(d = pilot_d, h = depth + 1);
    translate([0, 0, -hole_chamfer]) cylinder(d1 = pilot_d, d2 = pilot_d + 2 * hole_chamfer + eps, h = hole_chamfer + eps);
}
// vertical screw hole going UP from z = 0 (local)
module hole_up(depth, d = pilot_d) {
    translate([0, 0, -1]) cylinder(d = d, h = depth + 1);
    translate([0, 0, -eps]) cylinder(d1 = d + 2 * hole_chamfer, d2 = d, h = hole_chamfer + eps);
}

// ------------------------------------------------------------- BASE
module pcb_standoff() {
    cylinder(d = pcb_so_d, h = pcb_so_h + eps);
    cylinder(d1 = pcb_so_d + 2 * so_fillet, d2 = pcb_so_d, h = so_fillet);
}

module base() {
    difference() {
        union() {
            difference() {
                shell_solid(0, split_z, edge_chamfer, 0);
                translate([0, 0, floor_t]) linear_extrude(split_z) inner2d();
            }
            translate([0, 0, split_z - eps]) linear_extrude(lip_h + eps) lip2d();
            intersection() {
                for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = split_z);
                shell_solid(0, split_z, edge_chamfer, 0);
            }
            for (h = pcb_holes) translate([h[0], h[1], floor_t - eps]) pcb_standoff();
        }
        // lid screw pilots / inserts
        for (p = boss_pos) translate([p[0], p[1], split_z]) hole_down(lid_pilot_depth);
        // PCB screw pilots / inserts
        for (h = pcb_holes) translate([h[0], h[1], pcb_bot_z]) hole_down(pcb_pilot_depth);
        // USB opening (near wall) + outside recess; the recess roof rises
        // 45 deg towards the outside, so its full usb_recess_h is at the back
        along_neg_y(in_y0 + 1, end_wall + 2) translate([usb_x, usb_cz]) usb2d();
        if (usb_rd > 0)
            hull() {
                translate([usb_x - usb_recess_w / 2, out_y0 - 1, usb_cz - usb_recess_h / 2])
                    cube([usb_recess_w, eps, usb_recess_h + usb_rd + 1]);
                translate([usb_x - usb_recess_w / 2, out_y0 + usb_rd - eps, usb_cz - usb_recess_h / 2])
                    cube([usb_recess_w, eps, usb_recess_h]);
            }
        // DC jack opening (right wall)
        along_x(in_x1 - 1, wall + 2) translate([jack_y, jack_cz]) teardrop2d(jack_hole_d);
        // fan cable notch (right wall), open to the top; the lid tab closes it
        along_x(in_x1 - 0.5, wall + 1.5)
            translate([fan_slot_y - fan_slot_w / 2, fan_z0]) square([fan_slot_w, split_z + lip_h + 1 - fan_z0]);
        // side vents (left wall) at the height of the gap under the DevKit
        for (y = [vent_side_y0 : vent_pitch : vent_side_y1])
            along_x(out_x0 - 1, wall + 2)
                slot2d([y, pcb_top_z + vent_side_z0 + vent_w / 2],
                       [y, pcb_top_z + devkit_gap - vent_w / 2], vent_w);
    }
}

// ------------------------------------------------------------- LID
module hood2d()
    difference() {
        offset(delta = -hood_inset) rect2d(tft_rect);
        rect2d(win_rect);
        offset(delta = hood_keepout) rect2d(enc_rect);
        if (use_btn_ext) translate([mod_btn_u, mod_btn_v]) circle(d = ext_flange_d + 2 * hood_keepout);
        else offset(delta = hood_keepout) rect2d(btn_rect);
    }

module window_cut() {
    translate([0, 0, mod_front_z]) linear_extrude(lid_top_z - mod_front_z + 1) rect2d(win_rect);
    if (max(win_ch) > 0) hull() {
        translate([0, 0, lid_top_z - win_chamfer]) linear_extrude(eps) rect2d(win_rect);
        translate([0, 0, lid_top_z]) linear_extrude(1) rect2d(win_top_rect);
    }
}

module round_hole_through_lid(d) {
    translate([0, 0, lid_in_z - 1]) cylinder(d = d, h = lid_t + 2);
    translate([0, 0, lid_top_z - hole_chamfer]) cylinder(d1 = d, d2 = d + 2 * hole_chamfer + 2 * eps, h = hole_chamfer + eps);
    translate([0, 0, lid_top_z]) cylinder(d = d + 2 * hole_chamfer + 2 * eps, h = 1);
}

module lid_vents() {
    strips = [[in_x0 + lid_vent_margin, mod_x_min - lid_vent_margin],
              [mod_x_max + lid_vent_margin, in_x1 - lid_vent_margin]];
    for (s = strips) {
        span = s[1] - s[0] - lid_vent_w;
        n = span < 0 ? 0 : floor(span / lid_vent_pitch) + 1;
        x_first = (s[0] + s[1]) / 2 - (n - 1) * lid_vent_pitch / 2;
        if (n > 0) for (i = [0 : n - 1])
            translate([0, 0, lid_in_z - 1]) linear_extrude(lid_t + 2)
                slot2d([x_first + i * lid_vent_pitch, lid_vent_y0],
                       [x_first + i * lid_vent_pitch, lid_vent_y1], lid_vent_w);
    }
}

module fan_tab()
    along_x(in_x1, wall)
        translate([fan_slot_y - fan_slot_w / 2 + fit, fan_z0 + fan_slot_h])
            square([fan_slot_w - 2 * fit, split_z + lip_h + fit + eps - fan_z0 - fan_slot_h]);

module lid() {
    difference() {
        union() {
            difference() {
                shell_solid(split_z, lid_top_z, 0, edge_chamfer);
                translate([0, 0, split_z - 1]) linear_extrude(lid_in_z - split_z + 1) inner2d();
            }
            intersection() {
                for (p = boss_pos) translate([p[0], p[1], split_z]) cylinder(d = boss_d, h = lid_in_z - split_z + eps);
                shell_solid(split_z, lid_top_z, 0, edge_chamfer);
            }
            // module standoffs, with a flat where they'd come within clr_so_glass of the glass
            mod_place() difference() {
                for (h = mod_holes)
                    translate([h[0], h[1], mod_front_z]) cylinder(d = mod_so_d_eff, h = front_gap + eps);
                translate([0, 0, mod_front_z - 1]) linear_extrude(front_gap + 2)
                    offset(delta = clr_so_glass) rect2d(tft_rect);
            }
            if (hood_h > layer_h)
                mod_place() translate([0, 0, hood_z0]) linear_extrude(hood_h + eps) hood2d();
        }
        // locating rebate for the base lip
        translate([0, 0, split_z - eps]) linear_extrude(lip_h + fit + eps) rebate2d();
        // lid screws: clearance + countersink
        for (p = boss_pos) translate([p[0], p[1], 0]) {
            translate([0, 0, split_z - 1]) cylinder(d = m3_clear_d, h = lid_top_z - split_z + 2);
            translate([0, 0, lid_top_z - csk_h]) cylinder(d1 = m3_clear_d, d2 = csk_d, h = csk_h + eps);
            translate([0, 0, lid_top_z]) cylinder(d = csk_d, h = 1);
        }
        // module screw pilots (screws come up through the module from inside)
        mod_place() for (h = mod_holes) translate([h[0], h[1], mod_front_z]) hole_up(mod_pilot_depth, mod_pilot_d);
        // screen window, encoder bushing, button
        mod_place() {
            window_cut();
            translate([mod_enc_u, mod_enc_v, 0]) round_hole_through_lid(enc_hole_d);
            translate([mod_btn_u, mod_btn_v, 0]) round_hole_through_lid(btn_hole_d);
        }
        lid_vents();
    }
    fan_tab();
}

// ------------------------------------------------------------- BUTTON EXTENDER
module button_ext_local() {   // local z = world z, centred on the button
    difference() {
        union() {
            translate([0, 0, ext_z0]) cylinder(d = ext_flange_d, h = btn_ext_flange_t);
            translate([0, 0, ext_z0]) cylinder(d = ext_od, h = ext_z1 - ext_z0 - btn_ext_top_ch);
            translate([0, 0, ext_z1 - btn_ext_top_ch - eps])
                cylinder(d1 = ext_od, d2 = ext_od - 2 * btn_ext_top_ch, h = btn_ext_top_ch + eps);
        }
        bore = mod_btn_cap_d + btn_ext_fit;
        translate([0, 0, ext_z0 - 1]) cylinder(d = bore, h = btn_top_z + btn_ext_bore_clr - ext_z0 + 1);
        translate([0, 0, ext_z0 - eps])
            cylinder(d1 = bore + 2 * btn_ext_mouth_ch, d2 = bore, h = btn_ext_mouth_ch + eps);
    }
}
module button_ext() mod_place() translate([mod_btn_u, mod_btn_v, 0]) button_ext_local();

// ------------------------------------------------------------- PREVIEW MODELS
module pcb_model() {
    color("#1f7a3c") translate([0, 0, pcb_bot_z]) linear_extrude(pcb_t)
        difference() { rrect(0, 0, pcb_w, pcb_h, pcb_r); for (h = pcb_holes) translate(h) circle(d = pcb_hole_d); }
    // DevKit on sockets
    dk_cx = (devkit_x0 + devkit_x1) / 2;
    for (s = [-1, 1]) color("#202020")
        translate([dk_cx + s * devkit_row_pitch / 2 - devkit_socket_w / 2, devkit_y0 + devkit_socket_y, pcb_top_z])
            cube([devkit_socket_w, devkit_socket_l, devkit_socket_h]);
    for (s = [-1, 1]) color("#101010")
        translate([dk_cx + s * devkit_row_pitch / 2 - devkit_socket_w / 2, devkit_y0 + devkit_socket_y, pcb_top_z + devkit_socket_h])
            cube([devkit_socket_w, devkit_socket_l, devkit_spacer_h]);
    color("#2b2b8a") translate([dk_cx - devkit_board_w / 2, devkit_y0, pcb_top_z + devkit_gap])
        cube([devkit_board_w, devkit_board_l, devkit_board_t]);
    color("#c8c8c8") translate([dk_cx - esp_can_w / 2, devkit_y0 + devkit_board_l - esp_can_l, pcb_top_z + devkit_gap + devkit_board_t])
        cube([esp_can_w, esp_can_l, devkit_top - devkit_gap - devkit_board_t]);
    color("#d0d0d0") translate([usb_x - usb_conn_w / 2, devkit_y0, pcb_top_z + usb_z - usb_conn_h / 2])
        cube([usb_conn_w, usb_conn_l, usb_conn_h]);
    // DC jack
    color("#151515") difference() {
        translate([pcb_w + jack_overhang - jack_body_d, jack_y - jack_body_w / 2, pcb_top_z])
            cube([jack_body_d, jack_body_w, jack_body_h]);
        translate([pcb_w + jack_overhang - jack_body_d + 1, jack_y, jack_cz]) rotate([0, 90, 0]) cylinder(d = jack_bore_d, h = jack_body_d);
    }
    // fan header + plug
    color("#f0f0f0") translate([j4_x0, j4_y0, pcb_top_z]) cube([j4_x1 - j4_x0, j4_y1 - j4_y0, j4_plug_h]);
    // J3 + dupont housing
    color("#151515") translate([j3_x0 - j3_pitch / 2, j3_y - j3_pitch / 2, pcb_top_z])
        cube([j3_x1 - j3_x0 + j3_pitch, j3_pitch, j3_body_h]);
    color("#333333") translate([j3_x0 - j3_pitch / 2, j3_y - j3_pitch / 2, pcb_top_z + j3_body_h])
        cube([j3_x1 - j3_x0 + j3_pitch, j3_pitch, j3_mate_h - j3_body_h]);
}

module module_model() {   // module coordinates, z = world
    translate([0, 0, mod_front_z]) {
        color("#1d3f78") translate([0, 0, -mod_t]) linear_extrude(mod_t)
            difference() { square([mod_w, mod_l]); for (h = mod_holes) translate(h) circle(d = mod_hole_d); }
        color("#101010") translate([tft_u0, tft_v0, 0]) cube([mod_tft_w, mod_tft_l, mod_tft_h - 0.05]);
        color("#3a86c8") translate([act_u0, act_v0, mod_tft_h - 0.1]) cube([mod_act_w, mod_act_l, 0.1]);
        color("#b8b8b8") translate([enc_rect[0], enc_rect[1], 0]) cube([mod_enc_body_w, mod_enc_body_l, mod_enc_body_h]);
        color("#a0a0a0") translate([mod_enc_u, mod_enc_v, mod_enc_body_h]) cylinder(d = mod_enc_bush_d, h = mod_enc_bush_h);
        color("#e0e0e0") translate([mod_enc_u, mod_enc_v, mod_enc_body_h + mod_enc_bush_h])
            cylinder(d = mod_enc_shaft_d, h = mod_enc_shaft_l);
        color("#202020") translate([btn_rect[0], btn_rect[1], 0]) cube([mod_btn_body, mod_btn_body, mod_btn_body_h]);
        color("#505050") translate([mod_btn_u, mod_btn_v, 0]) cylinder(d = mod_btn_cap_d, h = mod_btn_top_h);
        // header on the back + dupont housing on its pins
        color("#151515") translate([mod_hdr_u - mod_hdr_len / 2, mod_l - mod_hdr_body, -mod_t - mod_hdr_body])
            cube([mod_hdr_len, mod_hdr_body, mod_hdr_body]);
        color("#333333") translate([mod_hdr_u - mod_hdr_len / 2, mod_l, -mod_t - mod_hdr_body])
            cube([mod_hdr_len, dupont_len, mod_hdr_body]);
    }
}

module knob_model() mod_place() color("#303030")
    translate([mod_enc_u, mod_enc_v, lid_top_z + knob_gap]) cylinder(d = knob_d, h = knob_h);

module ribbon_model() {   // rough path of the 12-wire ribbon
    t = ribbon_t;
    x0 = j3c - mod_hdr_len / 2;
    y_hdr = mod_y0 + mod_l + dupont_len;          // end of the module-side housing
    y_turn = min(in_y1 - t, y_hdr + 2 * t);
    z_run = mod_low_z - t;
    z_hdr = mod_back_z - mod_hdr_body / 2 - t / 2;
    color("#e07a1f") {
        translate([x0, j3_y - t / 2, j3_top_z]) cube([mod_hdr_len, t, z_run + t - j3_top_z]);
        translate([x0, j3_y - t / 2, z_run]) cube([mod_hdr_len, y_turn - j3_y + t / 2, t]);
        translate([x0, y_turn - t / 2, z_run]) cube([mod_hdr_len, t, z_hdr - z_run + t]);
        translate([x0, y_hdr, z_hdr]) cube([mod_hdr_len, y_turn - y_hdr, t]);
    }
}

module lid_assembly() {
    color("#e8e4d8") lid();
    mod_place() module_model();
    if (use_btn_ext) color("#c03030") button_ext();
    knob_model();
}

// ------------------------------------------------------------- OUTPUT
module world() mirror([0, 1, 0]) children();

module lid_print() translate([0, 0, lid_top_z]) rotate([180, 0, 0]) lid();

if (part == "base") world() base();
else if (part == "lid") world() lid_print();
else if (part == "button") {
    if (use_btn_ext) translate([0, 0, -ext_z0]) button_ext_local();
    else echo("WARNING: button extender not needed with these dimensions; nothing to export");
}
else if (part == "assembled") world() {
    color("#e8e4d8") base();
    pcb_model();
    ribbon_model();
    lid_assembly();
}
else if (part == "exploded") world() {
    color("#e8e4d8") base();
    translate([0, 0, explode]) pcb_model();
    translate([0, 0, 2 * explode]) {
        mod_place() module_model();
        if (use_btn_ext) color("#c03030") translate([0, 0, 0.5 * explode]) button_ext();
    }
    translate([0, 0, 3.2 * explode]) { color("#e8e4d8") lid(); knob_model(); }
}
else if (part == "section") world() difference() {
    union() {
        color("#e8e4d8") base();
        pcb_model();
        ribbon_model();
        lid_assembly();
    }
    color("#ff4040")
        if (section_axis == "y") translate([-BIG / 2, section_at - BIG, -BIG / 2]) cube(BIG);
        else translate([section_at - BIG, -BIG / 2, -BIG / 2]) cube(BIG);
}
else if (part == "base_top") world() color("#e8e4d8") base();
else if (part == "lid_inside") world() {
    color("#e8e4d8") lid_print();
    if (use_btn_ext) color("#c03030") translate([0, 0, lid_top_z]) rotate([180, 0, 0]) button_ext();
}
