#pragma once

#include <Arduino.h>

// The knob (EC11 encoder with push switch) and the separate K0 key.
namespace controls {

struct Input {
  int turn = 0;  // knob clicks since the last poll, + = clockwise
  bool knobPressed = false;
  bool keyPressed = false;
};

void begin();
Input poll();  // call every loop

}  // namespace controls
