#!/bin/sh
# Re-export the STLs and PNG previews from case.scad.
# Usage: ./build.sh            (run from anywhere)
#        OPENSCAD=/path/to/openscad ./build.sh
set -e
cd "$(dirname "$0")"

if [ -z "$OPENSCAD" ]; then
  if command -v openscad >/dev/null 2>&1; then OPENSCAD=openscad
  else OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD; fi
fi

# Print the design report (sizes, screw lengths) and any warnings once.
"$OPENSCAD" -o /tmp/case-report.echo case.scad >/dev/null 2>&1 || true
grep -E "CASE|WARNING" /tmp/case-report.echo | sed 's/^ECHO: //' || true

run() { echo "+ openscad $*"; "$OPENSCAD" "$@" >/dev/null 2>&1; }

run -o base.stl   -D 'part="base"'   case.scad
run -o lid.stl    -D 'part="lid"'    case.scad
run -o button.stl -D 'part="button"' case.scad

IMG="--imgsize=1600,1200 --colorscheme=Tomorrow --autocenter --viewall"
run -o preview-assembled.png  $IMG --camera=0,0,0,60,0,140,0 -D 'part="assembled"'  case.scad
run -o preview-exploded.png   $IMG --camera=0,0,0,72,0,140,0 -D 'part="exploded"'   case.scad
run -o preview-section.png    $IMG --render --camera=0,0,0,82,0,270,0 -D 'part="section"' case.scad
run -o preview-base-top.png   $IMG --camera=0,0,0,35,0,20,0 -D 'part="base_top"'   case.scad
run -o preview-lid-inside.png $IMG --camera=0,0,0,35,0,20,0 -D 'part="lid_inside"' case.scad
