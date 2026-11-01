#pragma once

#include <Arduino.h>

// What the knob and buttons select. Owned by main, drawn by the UI.
enum class Mode : uint8_t {
  Run,    // fan at the knob's setting
  Stop,   // 0% (knob press toggles)
  Boost,  // 100% (K0 toggles)
};

namespace ui {

struct View {
  uint32_t rpm;
  float tachHz;
  uint8_t duty;  // % actually sent to the fan
  Mode mode;
  bool noTach;   // should be spinning but no pulses
};

void begin();
void addSample(uint32_t rpm, uint8_t duty);  // one column of the graph
void draw(const View& v);

}  // namespace ui
