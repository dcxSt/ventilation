// Fan controller: drives a 4-pin PWM fan from the knob, reads its tach and
// shows both on the TFT. Wiring is in README.md, pins in config.h.

#include <Arduino.h>
#include <Preferences.h>

#include "config.h"
#include "controls.h"
#include "fan.h"
#include "ui.h"

namespace {

constexpr uint32_t kFrameMs = 50;        // redraw at most ~20 times a second
constexpr uint32_t kSaveAfterMs = 3000;  // persist once the knob has settled
constexpr uint32_t kLogMs = 1000;

Mode mode = Mode::Run;
uint8_t level = DEFAULT_DUTY;  // the knob's setting, %

Preferences prefs;
uint8_t savedLevel = 0;
bool savedStopped = false;

bool redraw = true;
uint32_t changedMs = 0;
uint32_t lastTurnMs = 0;
uint32_t lastSpinMs = 0;
uint32_t lastFrameMs = 0;
uint32_t lastLogMs = 0;

uint8_t targetDuty() {
  switch (mode) {
    case Mode::Stop: return 0;
    case Mode::Boost: return 100;
    default: return level;
  }
}

const char* modeName() {
  switch (mode) {
    case Mode::Stop: return "STOP";
    case Mode::Boost: return "BOOST";
    default: return "RUN";
  }
}

void apply() {
  fan::setDuty(targetDuty());
  changedMs = millis();
  redraw = true;
}

void setLevel(int percent) {
  level = constrain(percent, 0, 100);
  mode = Mode::Run;
  apply();
}

void setMode(Mode m) {
  mode = m;
  apply();
}

void handleControls() {
  const controls::Input in = controls::poll();
  if (in.turn != 0) {
    const uint32_t now = millis();
    const bool fast = abs(in.turn) > 1 || now - lastTurnMs < KNOB_FAST_MS;
    lastTurnMs = now;
    // Adjust from whatever the fan is doing now, so turning also leaves
    // Stop or Boost.
    setLevel(targetDuty() + in.turn * (fast ? KNOB_FAST_STEP : KNOB_STEP));
  }
  if (in.knobPressed) setMode(mode == Mode::Stop ? Mode::Run : Mode::Stop);
  if (in.keyPressed) setMode(mode == Mode::Boost ? Mode::Run : Mode::Boost);
}

// Same controls over USB serial: "0".."100", "stop", "run", "boost".
void handleSerial() {
  static char line[16];
  static size_t len = 0;
  while (Serial.available()) {
    const char c = Serial.read();
    if (c != '\n' && c != '\r') {
      if (len < sizeof(line) - 1) line[len++] = c;
      continue;
    }
    if (len == 0) continue;
    line[len] = '\0';
    len = 0;
    if (isdigit(static_cast<unsigned char>(line[0]))) setLevel(atoi(line));
    else if (strcmp(line, "stop") == 0) setMode(Mode::Stop);
    else if (strcmp(line, "run") == 0) setMode(Mode::Run);
    else if (strcmp(line, "boost") == 0) setMode(Mode::Boost);
    else Serial.println("commands: 0-100 | stop | run | boost");
  }
}

void loadSettings() {
  prefs.begin("fan");
  level = savedLevel = min<uint8_t>(prefs.getUChar("level", DEFAULT_DUTY), 100);
  savedStopped = prefs.getBool("stopped", false);
  mode = savedStopped ? Mode::Stop : Mode::Run;
}

// Boost is temporary, so only the level and Stop survive a power cycle.
void saveSettingsWhenSettled() {
  const bool stopped = mode == Mode::Stop;
  if (level == savedLevel && stopped == savedStopped) return;
  if (millis() - changedMs < kSaveAfterMs) return;
  prefs.putUChar("level", level);
  prefs.putBool("stopped", stopped);
  savedLevel = level;
  savedStopped = stopped;
}

}  // namespace

void setup() {
  Serial.begin(115200);
  loadSettings();

  // Until this runs the PWM pin floats and the fan's pull-up gives full speed.
  fan::begin();
  fan::setDuty(targetDuty());

  controls::begin();
  ui::begin();

  Serial.printf("fan controller: tach GPIO%u, PWM GPIO%u, starting at %u%% (%s)\n",
                PIN_FAN_TACH, PIN_FAN_PWM, targetDuty(), modeName());
  Serial.println("commands: 0-100 | stop | run | boost");
}

void loop() {
  handleControls();
  handleSerial();

  if (fan::update()) {
    ui::addSample(fan::rpm(), fan::duty());
    redraw = true;
  }

  const uint32_t now = millis();
  if (fan::rpm() > 0 || fan::duty() < NO_TACH_MIN_DUTY) lastSpinMs = now;
  const bool noTach = now - lastSpinMs > NO_TACH_AFTER_MS;

  if (redraw && now - lastFrameMs >= kFrameMs) {
    ui::draw({fan::rpm(), fan::tachHz(), fan::duty(), mode, noTach});
    lastFrameMs = now;
    redraw = false;
  }

  if (now - lastLogMs >= kLogMs) {
    lastLogMs = now;
    Serial.printf("pwm %3u%%  %5lu rpm  %5.1f Hz  %s%s\n", fan::duty(),
                  static_cast<unsigned long>(fan::rpm()), fan::tachHz(), modeName(),
                  noTach ? "  NO TACH" : "");
  }

  saveSettingsWhenSettled();
}
