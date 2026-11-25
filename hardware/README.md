# Carrier board

One board that the ESP32 DevKit and the screen module plug into. A 12 V barrel
jack powers everything, and the fan plugs into a normal PC fan header. The pins
match `src/config.h`, so the firmware doesn't change.

![3D render](docs/render-3d.png)

- 78 x 64 mm, 2 layers, all through-hole parts.
- 12 V jack (centre +) → reverse-polarity diode (D1) → 12 V to the fan, and
  into a 5 V switching module (U1).
- U1's 5 V output goes through diode D2 into the DevKit `VIN` pin. D2 means
  USB and 12 V can both be plugged in while you flash, and USB can't back-feed
  the regulator.
- The display runs from the DevKit `3V3` pin, as it does now.
- The fan tach has a 10 kΩ pull-up to 3.3 V and a 1 kΩ series resistor into
  D13. PWM goes from D27 through 100 Ω.
- The screen module plugs straight into the bottom edge through a right-angle
  socket. It lies flat beside the board, screen up, the same way it sits on
  your desk now. The screen board's top face must sit level with this board's
  top face. Put it on standoffs the same length as the carrier's (or screw
  both to one base plate), so it doesn't hang from the socket. Otherwise
  pressing the knob bends the pins.
- The board has M3 mounting holes in the corners.

| File | What it is |
| --- | --- |
| `fan-carrier.kicad_pro` | The KiCad project. Open this. |
| `docs/schematic.pdf`, `docs/render-*.png` | Schematic and renders, viewable without KiCad |
| `fab/fan-carrier-jlcpcb.zip` | Gerbers + drill files, ready to upload |
| `fab/bom.csv` | Parts list |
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

1. **ESP32 row spacing.** Measure the distance between the two pin rows on your
   DevKit, centre to centre. The usual value is **25.4 mm (1.0")**, but some
   clones use **22.86 mm (0.9")**. The board has holes for both. Solder the
   second socket into the matching row only.
2. **Paper fit test.** Print `fab/fit-check-print-at-100pct.pdf` at
   "Actual size / 100 %", not "fit to page". Check that the outline measures
   78 x 64 mm. Glue it to cardboard, then poke the DevKit pins, the screen
   header, the barrel jack and the fan header through the holes.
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
models are simple behavioural ones in `sim/models.lib`, not vendor models.

## Ordering (JLCPCB)

1. Go to jlcpcb.com → **Instant Quote** and upload `fab/fan-carrier-jlcpcb.zip`.
2. It reads the size and layer count from the files. Keep these defaults:
   2 layers, FR-4, 1.6 mm, qty 5, green, HASL (lead-free is nicer), 1 oz.
3. Check the board in their Gerber viewer, then **Save to Cart** and check out.
   Expect about $2–5 for 5 boards plus shipping. DHL takes about a week, and
   import tax shows at checkout.

PCBWay accepts the same zip. OSH Park accepts it too: upload the zip, not the
`.kicad_pcb`.

If you edit the board, the zip doesn't update by itself:

1. Refill the zones (`B`), then re-run DRC.
2. *File → Fabrication Outputs → Gerbers*. The output folder (`fab/gerbers/`)
   and the layer list are already saved, so just click **Plot**.
3. Click **Generate Drill Files**. Use the same folder, Excellon,
   millimetres, PTH and NPTH in separate files, and "alternate" drill mode for
   oval holes.
4. Rebuild the zip.

Or do all of it from `hardware/` in a terminal:

```sh
kicad-cli pcb export gerbers --check-zones --subtract-soldermask \
  -l F.Cu,B.Cu,F.Mask,B.Mask,F.Silkscreen,B.Silkscreen,Edge.Cuts -o fab/gerbers/ fan-carrier.kicad_pcb
kicad-cli pcb export drill --format excellon --excellon-units mm --excellon-separate-th \
  --excellon-oval-format alternate -o fab/gerbers/ fan-carrier.kicad_pcb
rm -f fab/fan-carrier-jlcpcb.zip && (cd fab/gerbers && zip -j ../fan-carrier-jlcpcb.zip *)
```

## Parts

| Ref | Part | Notes |
| --- | --- | --- |
| J1 | DC jack 5.5 x 2.1 mm, PCB right-angle: Same Sky (CUI) **PJ-002A** (LCSC C3096082) | Slots match its recommended layout. Generic "DC-005" jacks usually fit |
| J2 | 2 x **female header 1x15**, 2.54 mm, 8.5 mm tall | One goes in the 1.0" or the 0.9" row (see above) |
| J3 | **Right-angle female header 1x12**, 2.54 mm (Sullins PPTC121LGBN-RC, Pololu #2712) | The screen plugs in here |
| J4 | **4-pin PC fan header**, Molex 47053-1000 | Keyed, so the fan can't go in backwards |
| U1 | **Traco TSR 1-2450** (5 V, 1 A) | Or RECOM R-78E5.0-1.0, Mornsun K7805-1000R3. An LM7805 also fits but runs hot. **Printed face (with the pin-1 dot) towards D2**, pin 1 in the square pad marked IN. Backwards, it puts 12 V on the 5 V rail |
| D1 | 1N5819 | Band = square pad |
| D2 | 1N5817 | Band = square pad |
| D3 | 3 mm green LED | Short leg = square pad |
| C1 | 100 µF 35 V electrolytic, 8 mm, 3.5 mm leads | Long leg (+) = square pad. A 6.3 mm one fits with the leads bent |
| C2 | 10 µF 50 V ceramic (X7R), radial, 5 mm lead spacing | |
| C3, C5 | 47 µF 16 V electrolytic, 5 mm | Long leg (+) = square pad |
| C4 | 22 µF 10 V ceramic (X5R/X7R), radial, 5 mm lead spacing | |
| R1 | 10 kΩ ¼ W | |
| R2 | 1 kΩ ¼ W | |
| R3 | 100 Ω ¼ W | |
| R4 | 2.2 kΩ ¼ W | |
| H1–H4 | M3 screws + standoffs, at least 5 mm long | Use the same length under the screen module's 4 holes (8 standoffs total) |

## Building and first power-up

Solder the low parts first: resistors and diodes, then LED and caps, then U1,
the jack, the fan header and the sockets.

Bring it up in stages, so a mistake can't take out the ESP32:

1. **Nothing plugged in, no power.** With a multimeter, check that 12 V–GND
   and 5 V–GND are not shorted.
2. **12 V in, no modules.** The green LED lights. Check the DevKit socket:
   `VIN` reads about 5.0 V (D2 drops almost nothing with no load) and `3V3`
   reads 0 V. The fan header reads about 11.8 V between pins 2 and 1. If U1
   gets hot, unplug: it's in backwards.
3. **Unplug, add the ESP32.** Put the USB end at the board edge marked
   *USB end*. Power up: `3V3` now reads 3.3 V, and `VIN` drops to about
   4.7 V because D2 is now carrying current.
4. **Unplug, add the screen and the fan.** Power up. It should behave exactly
   like the breadboard version.
