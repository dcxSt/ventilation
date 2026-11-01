#include "controls.h"

#include "config.h"

namespace controls {
namespace {

constexpr uint32_t kDebounceMs = 25;

// Quadrature decoding, indexed by (previous AB << 2) | current AB:
// +1 / -1 for a single valid step, 0 for no change or a skipped state.
constexpr int8_t kQuadStep[16] = {0, 1, -1, 0, -1, 0, 0, 1, 1, 0, 0, -1, 0, -1, 1, 0};

portMUX_TYPE mux = portMUX_INITIALIZER_UNLOCKED;
volatile uint8_t encState = 0b11;
volatile int8_t encSteps = 0;
volatile int32_t encClicks = 0;

uint8_t readAB() {
  return (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
}

void IRAM_ATTR onEncoderChange() {
  const uint8_t ab = readAB();
  portENTER_CRITICAL_ISR(&mux);
  encSteps = encSteps + kQuadStep[(encState << 2) | ab];
  encState = ab;
  // The EC11 rests at AB = 11 between clicks. Count a click on arriving back
  // at rest after moving at least half a cycle; contact bounce cancels out.
  if (ab == 0b11) {
    if (encSteps >= 2) encClicks = encClicks + 1;
    if (encSteps <= -2) encClicks = encClicks - 1;
    encSteps = 0;
  }
  portEXIT_CRITICAL_ISR(&mux);
}

class Button {
 public:
  explicit Button(uint8_t pin) : pin_(pin) {}

  // True once per press, as soon as the press is stable.
  bool pressed() {
    const bool down = digitalRead(pin_) == LOW;
    const uint32_t now = millis();
    if (down != last_) {
      last_ = down;
      changedMs_ = now;
    }
    if (down == stable_ || now - changedMs_ < kDebounceMs) return false;
    stable_ = down;
    return down;
  }

 private:
  uint8_t pin_;
  bool stable_ = false;
  bool last_ = false;
  uint32_t changedMs_ = 0;
};

Button knob(PIN_ENC_PUSH);
Button key(PIN_KEY_K0);

}  // namespace

void begin() {
  for (uint8_t pin : {PIN_ENC_A, PIN_ENC_B, PIN_ENC_PUSH, PIN_KEY_K0}) {
    pinMode(pin, INPUT_PULLUP);
  }
  encState = readAB();
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), onEncoderChange, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), onEncoderChange, CHANGE);
}

Input poll() {
  Input in;
  portENTER_CRITICAL(&mux);
  in.turn = encClicks;
  encClicks = 0;
  portEXIT_CRITICAL(&mux);
  if (KNOB_REVERSE) in.turn = -in.turn;
  in.knobPressed = knob.pressed();
  in.keyPressed = key.pressed();
  return in;
}

}  // namespace controls
