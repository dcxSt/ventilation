# Carrier board

One board that the ESP32 DevKit plugs into. A 12 V barrel jack powers
everything, the fan plugs into a normal PC fan header, and the screen module
connects through a 12-way ribbon cable. The pins match `src/config.h`, so the
firmware doesn't change.

![3D render](docs/render-3d.png)

- 84 x 58.5 mm, 2 layers. Small parts are surface-mount (JLC can assemble
  them); connectors are through-hole for strength.
- 12 V jack (centre +) → reverse-polarity diode D1 → 12 V to the fan, and into
  U1, an AP63205 switching regulator (fixed 5 V, up to 2 A, 32 V max input).
  Its layout follows the datasheet: tight input-cap loop, short switch node,
  output caps sharing the ground area, solid ground plane underneath.
- U1's 5 V goes through D2 into the DevKit `VIN` pin. D2 means USB and 12 V can
  both be plugged in while you flash, and USB can't back-feed the regulator.
- The display runs from the DevKit `3V3` pin, as it does now.
- The fan tach has a 10 kΩ pull-up to 3.3 V and a 1 kΩ series resistor into
  D13. PWM goes from D27 through 100 Ω.
- J3 is a 1x12 header position (2.54 mm) for your own header and ribbon cable
  to the screen module. Pin 1 (square pad) is GND, then VCC SCL SDA RES DC CS
  BLK A B PUSH KO, the same order as the module.
- All routing is hand-placed: the bottom layer is mostly ground plane.
- Nothing is on either copper layer under the DevKit's WiFi antenna (the end
  past the EN and D23 pins, out to the board edge), because a ground plane
  under it would detune it. It's a keepout zone in KiCad, so DRC flags
  anything you route there. J3 and its ribbon sit to the right of it, and so
  does the screen module in the case.
- M3 mounting holes in the corners: (4, 4), (80, 4), (4, 54.5), (80, 54.5) mm.

| File | What it is |
| --- | --- |
| `fan-carrier.kicad_pro` | The KiCad project. Open this. |
| `docs/schematic.pdf`, `docs/render-*.png` | Schematic and renders, viewable without KiCad |
| `fab/fan-carrier-jlcpcb.zip` | Gerbers + drill files, ready to upload |
| `fab/bom.csv` | Parts list |
| `fab/jlc-bom.csv`, `fab/jlc-cpl.csv` | BOM and placement files for JLC assembly |
| `fab/fit-check-print-at-100pct.pdf` | 1:1 printout for checking that the parts fit |
| `sim/` | A separate simulation-only schematic with SPICE models |

## Opening it

KiCad is free and is already installed (`/Applications/KiCad`). It's a desktop
app, not a website, but it has everything you need: schematic, layout, 3D view,
simulator, and design checks.

Open `fan-carrier.kicad_pro`. From the project window:

- **Schematic Editor**: the circuit.
- **PCB Editor**: the layout. `Option+3` (*View → 3D Viewer*) opens the 3D view. To re-route a
  trace, select it and press `Delete`, then press `X` to draw a new one. Press
  `B` to refill the ground planes after any edit.

## Check it before you order

These are the things a computer can't check for you:

1. **ESP32 row spacing.** The sockets are 25.4 mm (1.0") apart, which is what
   your DevKit measured. A narrow (22.86 mm) clone won't fit this board.
2. **Paper fit test.** Print `fab/fit-check-print-at-100pct.pdf` at
   "Actual size / 100 %", not "fit to page". Check that the outline measures
   84 x 58.5 mm. Glue it to cardboard, then poke the DevKit pins, the barrel
   jack and the fan header through the holes.
3. **Your 12 V adapter is centre-positive.** If it's backwards, D1 blocks it
   and nothing happens, so nothing gets damaged.
4. **Design checks.** In the PCB Editor run *Inspect → Design Rules Checker*,
   and in the schematic run *Inspect → Electrical Rules Checker*. Both are
   currently at 0 errors and 0 warnings.

## Simulating it

Open `sim/fan-carrier-sim.kicad_pro`. It's a copy of the power path and the
fan signals with simulation models. The real connectors and modules can't be
simulated, so they're replaced by sources and loads.

1. Open the schematic, then *Inspect → Simulator*.
2. Click **Run** (or press `R`). The `.tran 1u 60m` text on the sheet is the
   setup: a 60 ms run.
3. Click **Probe** and click wires on the schematic to plot them, or tick
   signals in the *Signals* list. Expected results, also checked with ngspice:

| Signal | Expect |
| --- | --- |
| `+12V` | ~11.7 V (12 V minus D1) |
| `+5V` | 5.0 V, up within ~0.6 ms of plugging in |
| `ESP_VIN` | ~4.7 V (5 V minus D2) |
| `+3V3` | 3.3 V |
| `TACH` | 0 ↔ 3.3 V square wave at 50 Hz (1500 rpm) |
| `FAN_PWM` | 25 kHz, low ~0.05 V, high ~3.3 V |

Try changing things and re-running. For example, set `R5` (the fan load) to
50 Ω, or change `V1` to see what a slow supply does. The regulator and DevKit
models are simple behavioural ones in `sim/models.lib`, not vendor models. The
buck is modelled as an ideal 85 %-efficient 5 V source, so this checks the
power path and levels, not switching behaviour.

## Ordering (JLCPCB)

The small parts are surface-mount (U1 is a tiny TSOT-23-6), so you'll almost
certainly want JLC to assemble them: follow **Ordering assembled** below
before checking out. Bare boards alone are for people with a hot-air station.

1. Go to jlcpcb.com → **Instant Quote** and upload `fab/fan-carrier-jlcpcb.zip`.
2. It reads the size and layer count from the files. Keep these defaults:
   2 layers, FR-4, 1.6 mm, qty 5, green, HASL (lead-free is nicer), 1 oz.
3. Check the board in their Gerber viewer, then **Save to Cart** and check out.
   Expect about $2–5 for 5 boards plus shipping. DHL takes about a week, and
   import tax shows at checkout.

PCBWay accepts the same zip. OSH Park accepts it too: upload the zip, not the
`.kicad_pcb`.

If you edit the board, nothing in `fab/` updates by itself; regenerate all of
it together. Refill the zones (`B`) and re-run DRC first, then from
`hardware/` in a terminal:

```sh
kicad-cli pcb export gerbers --check-zones --subtract-soldermask \
  -l F.Cu,B.Cu,F.Paste,B.Paste,F.Mask,B.Mask,F.Silkscreen,B.Silkscreen,Edge.Cuts \
  -o fab/gerbers/ fan-carrier.kicad_pcb
kicad-cli pcb export drill --format excellon --excellon-units mm --excellon-separate-th \
  --excellon-oval-format alternate -o fab/gerbers/ fan-carrier.kicad_pcb
rm -f fab/fan-carrier-jlcpcb.zip && (cd fab/gerbers && zip -j ../fan-carrier-jlcpcb.zip *)
/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3 make_jlc_files.py
```

`make_jlc_files.py` writes the JLC BOM and placement file. It downloads JLC's
own footprint for each part, overlays it on the board's pads, and picks the
rotation where every pin lands on the right pad. JLC's footprints are often
rotated differently from KiCad's, and some JLC parts number their pads
differently (the LED's anode is pad 1 at JLC, pad 2 in KiCad). It refuses to
write a part that doesn't fit. The GUI equivalent is *File → Fabrication
Outputs → Gerbers* (folder and layers are already saved) and *Drill Files*,
but the JLC files still need the script.

## Parts

| Ref | Part | LCSC | JLC category |
| --- | --- | --- | --- |
| U1 | Diodes AP63205WU-7, 5 V buck, TSOT-23-6 | C2071056 | Extended |
| L1 | 4.7 µH, 4x4 mm, Isat 3.2 A (Changjiang FNR4030S4R7MT) | C167874 | Extended |
| C1 | 100 µF 35 V electrolytic, 6.3 x 7.7 mm SMD | C2836437 | Extended |
| C2, C3, C4, C5, C7 | 22 µF 25 V, 0805 | C45783 | Basic |
| C6, C8 | 100 nF 50 V, 0603 | C14663 | Basic |
| R1 / R2 / R3 / R4 | 10k / 1k / 100 Ω / 2.2k, 0603 | C25804 / C21190 / C22775 / C4190 | Basic |
| D1, D2 | SS34 Schottky, SMA (band = cathode) | C8678 | Basic |
| D3 | green LED, 0805 | C2297 | Basic |
| J1 | DC jack 5.5 x 2.1 mm, Same Sky PJ-002A | C3096082 | through-hole |
| J2 | 2 x female header 1x15, 2.54 mm, 8.5 mm tall | — | through-hole |
| J4 | 4-pin PC fan header, Molex 47053-1000 | — | through-hole |
| J3 | your own 1x12 2.54 mm header + 12-way ribbon | — | not assembled |
| H1–H4 | M3 screws + standoffs | — | — |

## Ordering assembled (JLCPCB)

1. Upload `fab/fan-carrier-jlcpcb.zip`, then turn on **PCB Assembly**:
   Economic, top side.
2. Upload `fab/jlc-bom.csv` and `fab/jlc-cpl.csv`. Every surface-mount part
   should show as matched. If any C, R, D, L or U part says "won't be
   assembled", stop and check the files.
3. **J1** (barrel jack, C3096082) is pre-matched, and JLC will hand-solder it
   unless you untick it. Untick it to save the through-hole fee (see below).
4. **J2** (two DevKit sockets), **J4** (fan header) and **J3** (your ribbon
   header) aren't in the JLC files. Solder those yourself.
5. In the placement preview, check before paying. The placement file is
   already corrected for JLC's footprints, so everything should line up:
   - **U1's dot** sits on the pad next to the small silkscreen triangle: the
     lower-right pad, with the board's USB edge at the top. If it shows anywhere
     else, fix it. 270° there would destroy U1.
   - **D1/D2:** D1's band faces the board's top edge; D2's band faces the
     DevKit.
   - **LED:** cathode on the side away from R4.
   - **C1:** + on the left, towards D1.

**Cost estimate for 5 boards** (JLC's Oct 2026 price list, Economic PCBA):

| Item | Cost |
| --- | --- |
| Bare boards | $2 in the JLCONE app, a few dollars more on the website |
| Setup + stencil | $8.18 + $1.53 |
| Extended-part fees: U1, L1, C1 at $3.07 each | $9.21 |
| Parts (~$1 per board) | ~$5 |
| Placing ~38 joints per board | ~$0.30 |
| **Total, connectors hand-soldered** | **≈ $25–30 + shipping** (DHL ~$15–25, plus any import tax) |
| Optional: JLC solders J1 | + ~$4 (THT setup $3.58, plus a few cents of joints) |

Two cheaper options:

- **Hand-solder C1 yourself:** saves $3.07.
- **Order 2 assembled boards instead of 5:** saves a few dollars on parts.

The old through-hole regulator module version would have cost about $25–35
more, because the module alone is $5–8 per board.

## Building and first power-up

If JLC assembles the surface-mount parts, you only solder the connectors: the
jack, the fan header, the two DevKit sockets, and your J3 header.

Bring it up in stages, so a mistake can't take out the ESP32:

1. **Nothing plugged in, no power.** With a multimeter, check that 12 V–GND
   and 5 V–GND are not shorted.
2. **12 V in, no modules.** The green LED lights. Check the DevKit socket:
   `VIN` reads about 5.0 V (D2 drops almost nothing with no load) and `3V3`
   reads 0 V. The fan header reads about 11.8 V between pins 2 and 1. If
   anything gets hot, unplug and look for a short.
3. **Unplug, add the ESP32.** Put the USB end at the board edge marked
   *USB end*. Power up: `3V3` now reads 3.3 V, and `VIN` drops to about
   4.7 V because D2 is now carrying current.
4. **Unplug, add the screen ribbon and the fan.** Power up. It should behave
   exactly like the breadboard version.
