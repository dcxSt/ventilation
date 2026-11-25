# Case

A 3D-printed box for the carrier PCB and the "2.4 TFT + EC11" screen module.
The base holds the carrier PCB. The lid holds the screen module, screen side
out.

![Assembled](preview-assembled.png)

| File | What it is |
| --- | --- |
| `case.scad` | The OpenSCAD source. Every dimension is a named parameter at the top. |
| `base.stl`, `lid.stl`, `button.stl` | Ready to slice, already in print orientation |
| `build.sh` | Re-exports the STLs and PNGs after you change a parameter |
| `preview-*.png` | Assembled, exploded, cut-away, base and lid-inside views |

Outside size: **90.2 x 134 x 43.4 mm**, with the default (estimated) numbers.

## Measure the screen module before printing

The screen module numbers are guesses, and they don't agree with each other.
With a 100 mm board, a 60 mm glass and the encoder 34 mm from the bottom, the
encoder body overlaps the glass by about 7 mm, and a 16 mm knob would cover
the bottom 2 mm of the window. That can't be right on the real board, so the
screen window and encoder hole will be in the wrong place until you measure.
The base depends on the module too: its length comes from `mod_l` and its
wall height from the module stack. Measure first, then print both parts.

`./build.sh` prints a `WARNING:` line for each problem it finds: things
overlapping, holes too close together, screws too long, the knob over the
window. With the default estimates you get two (encoder vs glass, knob vs
window). Re-run it until nothing is left except warnings you understand.

## Layout, and why

![Section](preview-section.png)

- **Stacked.** The carrier PCB sits on the floor. The screen module hangs
  under the lid above it, with its long side along the PCB's y axis (from the
  USB edge towards J3).
- **The header points at the far wall, in line with J3.** Both 1x12 rows run
  the same way (along PCB x) and are centred on each other. The ribbon goes up
  out of J3, runs under the module to the far end, makes a U-turn and plugs
  into the module header. It doesn't twist. Closed, the path is about 66 mm.
  With the lid folded open over the far end like a book cover, it's about
  83 mm. So use a **15 cm** 12-wire F-F dupont ribbon: that leaves about
  120 mm of wire, and the lid can fold right open while still plugged in.
  The spare wire tucks into the empty far end of the base.
- **Why not the other ways:**
  - The module's long side along PCB x makes a box about 20 % smaller (125 x
    68 mm). But the header would then end up at a short end, 60-75 mm from J3
    and turned 90° to it. The ribbon would need a 90° twist and about 11 cm of
    routing past the DevKit.
  - Side by side is about 125 x 107 mm.
- **Why it's 134 mm long:** the 100 mm module, plus about 20 mm past its
  header for the dupont plug and the cable bend (`mod_hdr_out`). The end walls
  are 6.5 mm thick (`end_wall`), so the lid countersinks keep at least 1.6 mm
  of plastic to the edge.
- **Why it's 43 mm tall:** J3's mated dupont plug stands 16.5 mm high, and the
  ribbon has to bend over it under the module (`j3_mate_h`,
  `cable_bend_h`). Without that, the module would only need to clear the
  DevKit (16.1 mm), and the case would be about 3 mm lower.
- **Which way round:** the front is the USB end. Seen from the front with the
  screen upright, the DC jack and the fan cable come out of the **left** side,
  and the vents are on the right side and the lid top.

## Parts

| Qty | Part | For |
| --- | --- | --- |
| 4 | M3 x 8 pan/cheese head | Carrier PCB → base standoffs |
| 4 | M3 x 8 pan/cheese head | Screen module → lid standoffs (from inside) |
| 4 | M3 x 16 countersunk (ISO 10642 / DIN 965) | Lid → base, from the top |
| 1 | 12-wire F-F dupont ribbon, **15 cm** | J3 ↔ module header |
| 1 | Cable tie, small | Fan cable stop, inside the wall |
| (1) | M7 nut + washer (comes with the EC11) | Optional: clamps the encoder to the lid |
| (4) | Stick-on rubber feet | Optional |
| (12) | M3 x 5.7 heat-set inserts (4.0 mm hole) | Insert mode only: 4 lid bosses, 4 PCB standoffs, 4 module standoffs |

By default all screws go **straight into 2.7 mm holes in the plastic** and
cut their own thread (`screw_mode = "selftap"`). Ordinary M3 machine screws
work. Thread-forming screws for plastic work too. Don't over-tighten. If
you'll open the case a lot, use heat-set inserts instead:

- Set `screw_mode = "insert"`.
- Set `lid_screw_len = 14`, `pcb_screw_len = 6` and `mod_screw_len = 6`. Use
  M3 x 14 countersunk screws for the lid and M3 x 6 for the PCB and module.
- The module standoffs grow to 7 mm to fit the inserts. With the default
  estimates the two by the header end would then touch the glass, so they get
  a flat on the glass side and keep only 1 mm of plastic round the insert.
  `build.sh` prints a `CASE note:` line for that. A full round standoff needs
  `mod_tft_top_off` of 7 or more. If your module has less, and the note shows
  under about 1 mm, use self-tap mode.

If the module's holes are M2.5, use M2.5 screws and set
`mod_selftap_d = 2.2`.

## Printing

PLA or PETG with a 0.4 mm nozzle. PETG is better if the case sits somewhere
warm.

- 0.2 mm layers.
- 3 perimeters, so the 2.6 mm walls come out solid.
- 15-20 % infill.
- **No supports.**
- A brim isn't needed. Add one for PETG if it tends to lift.

| Part | Orientation (as exported) | Notes |
| --- | --- | --- |
| `base.stl` | Floor on the bed | See below |
| `lid.stl` | Top face on the bed (upside down) | See below |
| `button.stl` | Flange on the bed | The bore opens at the bed with a small chamfer. Its roof is a 7.5 mm bridge. |

How the base prints without supports:

- The DC jack hole is a teardrop.
- The USB opening has 45° chamfered top corners, so its top is a 9 mm bridge.
- The USB recess has a 45° roof.
- The vents have round tops.
- The fan notch is open at the top.

How the lid prints without supports:

- Everything grows upward from the top plate.
- The countersinks and the window bevel open onto the bed.

The window is 1 mm bigger than the lit area on each side (`win_margin`) and
has a 2.5 mm 45° bevel on the outside (`win_chamfer`). The screen edges stay
in view up to about 25° off-axis. At 45°, about 1 mm of the far edge is
hidden. The side next to the encoder hole gets less bevel, so that at least
`min_web` of plastic stays between the window and the hole. `build.sh`
prints the bevel it used on each side.

## Assembly

1. **Test-fit the lid on the base before fitting anything.** The base wall
   has a 1.2 mm lip that slides into a rebate in the lid. The lid only fits
   one way, because its tab has to drop into the fan notch.
2. **Base:** lower the carrier PCB straight down onto the four standoffs,
   with the DevKit already plugged in. The USB end goes to the front, and the
   jack faces its hole. Fit 4x M3 x 8.
3. **Lid:**
   1. Pull the knob off the encoder, and take off its nut and washer.
   2. Lay the lid upside down. Push the red **button extender** into the
      button hole from inside, stem first. The flange stays on the inside,
      against the lid, and the bore faces up at you. The switch cap goes into
      the bore when you lay the module on.
   3. Lay the module screen-down on the lid's four standoffs, with the
      encoder bushing through its hole and the switch in the extender. Fit
      4x M3 x 8 from the back of the module.
   4. Optional: fit the washer and M7 nut on the bushing from outside,
      finger-tight.
4. **Ribbon:** plug the ribbon onto the module header first, then onto J3.
   The ribbon runs straight, so **J3 pin 12 (x = 52.97, the right end in
   KiCad) ends up on the module's left-most header pin** (seen from the screen
   side, with the header at the top). Check that this matches J3's pinout
   before you power up.
5. **Fan cable:** lay it in the notch in the side wall. Put a cable tie round
   it just inside the wall, so it can't be pulled out.
6. **Close up:** fold the spare ribbon into the empty far end of the base.
   Lower the lid, with the tab going into the fan notch, and check that
   nothing pinches the ribbon. Fit 4x M3 x 16 countersunk screws.
7. Push the knob back on.

## Measure these

Measure with calipers, in mm. For the screen module, hold it **screen side
up, header at the top**:

- `u` is measured from the module's **left** edge.
- `v` is measured from its **bottom** edge (the end away from the header).
- "Height" means height above the front face of the module PCB.

| Measure | Parameter | Default (estimate) |
| --- | --- | --- |
| Module PCB width x length | `mod_w`, `mod_l` | 46 x 100 |
| Mounting hole centres (u, v) and diameter | `mod_holes`, `mod_hole_d` | (3,3) (43,3) (3,97) (43,97), 3.2 |
| Tallest thing on the back (pins, header body) | `mod_back_h` | 3.0 |
| TFT glass width x length | `mod_tft_w`, `mod_tft_l` | 42.7 x 60 |
| Glass front height (incl. backlight and tape) | `mod_tft_h` | 4.0 |
| Top edge of the PCB → top edge of the glass | `mod_tft_top_off` | 6.5 |
| Left edge of the PCB → left edge of the glass (-1 = centred) | `mod_tft_u_off` | centred |
| Lit area width x length | `mod_act_w`, `mod_act_l` | 36.7 x 49 |
| Top edge of the glass → top of the lit area | `mod_act_top_off` | 3.0 |
| Left edge of the glass → left edge of the lit area (-1 = centred) | `mod_act_u_off` | centred |
| Encoder shaft centre (u, v) | `mod_enc_u`, `mod_enc_v` | 33, 34 |
| Encoder metal body size and **height** | `mod_enc_body_w`, `mod_enc_body_l`, `mod_enc_body_h` | 12.5, 13.5, 6.5 |
| Bushing diameter and length above the body | `mod_enc_bush_d`, `mod_enc_bush_h` | 7.0, 5.0 |
| Knob diameter (it must not cover the window) | `knob_d` | 16 |
| Button centre (u, v) | `mod_btn_u`, `mod_btn_v` | 15, 25 |
| Button body size and height | `mod_btn_body`, `mod_btn_body_h` | 12, 3.6 |
| Button cap diameter and **height of its top** | `mod_btn_cap_d`, `mod_btn_top_h` | 7.0, 7.3 |
| Header centre (u) | `mod_hdr_u` | 23 (centred) |
| Room past the header edge for the dupont plug and bend | `mod_hdr_out` | 20 |

From the carrier PCB, copy these from KiCad (`hardware/fan-carrier.kicad_pcb`,
origin at the board's top-left corner). `hardware/` was still changing when
these were taken, so copy them again just before printing:

| Measure | Parameter | Default |
| --- | --- | --- |
| Board outline, holes | `pcb_w`, `pcb_h`, `pcb_holes` | 84 x 58.5, 4 at (4,4) (80,4) (4,54.5) (80,54.5) |
| J3 first/last pin x, row y | `j3_x0`, `j3_x1`, `j3_y` | 25.03, 52.97, 54.5 |
| USB connector centre x (centre of the DevKit) | `usb_x` | 23.3 |
| DevKit outline incl. the USB-end overhang | `devkit_x0`/`x1`, `devkit_y0`/`y1` | 9..37.6, -2.5..51.6 |
| Jack pin centre y; jack face past the board edge (F.Fab, negative = inside) | `jack_y`, `jack_overhang` | 16, -0.4 |
| J4 body outline | `j4_x0`/`x1`, `j4_y0`/`y1` | 71.2..81.3, 30.7..36.5 |
| Fan cable exit (y level with J4) | `fan_slot_y`, `fan_slot_z` | 33.6, 15 |

KiCad doesn't hold heights. **Measure these on the real board with the
DevKit plugged in** (heights above the carrier PCB's top surface):

| Measure | Parameter | Default (estimate) |
| --- | --- | --- |
| USB connector centre height | `usb_z` | 14.2 (8.5 socket + 2.5 DevKit header plastic + 1.6 PCB + 1.6) |
| DevKit top (WROOM can) | `devkit_top` | 16.1 |
| DevKit header plastic sitting on the sockets | `devkit_spacer_h` | 2.5 (sets the side-vent height) |
| Jack pin centre height | `jack_z` | 6.5 |
| Mated dupont plug top on J3 | `j3_mate_h` | 16.5 |

Also check:

- **EC11 anti-rotation tab.** Some EC11s have a small tab on top next to the
  bushing. If yours does, set `clr_enc` to the tab height, or drill a 2 mm
  hole in the lid where the tab lands.
- **Button extender.** If the switch's real cap reaches through the lid, the
  extender switches itself off (`btn_ext = "auto"`). If the cap isn't round,
  set `btn_ext = "no"` and adjust `mod_btn_cap_d`.
- **USB plug.** The plug overmould has to pass through a 13.5 x 9 opening
  (`usb_w`, `usb_h`, plus the chamfered top) and 2.6 mm of wall at the back
  of the outside recess.
- **DC plug.** The jack hole is 11 mm (`jack_hole_d`). The plug face stops
  about 3.5 mm short of the jack mouth if its overmould is wider than that.

## Re-exporting

```sh
cd case && ./build.sh
```

`build.sh` regenerates the three STLs and all `preview-*.png`. It also prints
the outside size, the stack heights, the screw lengths, the ribbon length
(and which ribbon to buy), the window bevel and any warnings.

- **One part:** `openscad -D 'part="lid"' -o lid.stl case.scad`
- **GUI:** open `case.scad` in OpenSCAD. *Window → Customizer* shows the
  parameters in groups: PCB, display module, clearances, print.

OpenSCAD came from `brew install --cask openscad@snapshot`. The stable cask is
disabled in Homebrew because it fails Gatekeeper.

## Known issues

- **The screen-module numbers are estimates and inconsistent.** See the
  measuring section above. The lid shown here has the encoder hole right
  under the window, the hood notched round the encoder body, and the knob
  over the window's bottom edge. All of that comes from the bad estimates.
- **The carrier board was still changing.** The case matches the 84 x 58.5
  board in `hardware/` at the time of writing. Re-check the KiCad values
  above before printing.
- **The far quarter of the base is empty.** That room is what the module
  length and its plug take up. It also holds the spare ribbon. A soldered
  ribbon or a low-profile plug would let you cut `mod_hdr_out`.
- **The screws cut threads into the plastic.** That's fine for a few
  open/close cycles. Use inserts if you'll open it often.
- **The fan slot (8 x 5) is loose on a thin fan cable.** The cable tie inside
  is what stops it being pulled out.
- **The preview models are rough blocks.** That covers the DevKit, the jack,
  the plugs and the ribbon path. They don't affect the STLs.
- **It hasn't been printed yet.** Check the lip/rebate fit (`fit`), the
  2.7 mm screw pilots and the button-extender bore on the first print.
