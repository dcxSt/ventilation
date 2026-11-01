#include "fan.h"

#include <esp_timer.h>

#include "config.h"

namespace fan {
namespace {

// Real tach periods are milliseconds long; anything closer is noise or bounce.
constexpr int64_t kMinEdgeGapUs = 2000;  // allows up to 15000 RPM
constexpr int64_t kStoppedUs = 1000000;  // no pulse for 1 s = stopped

portMUX_TYPE mux = portMUX_INITIALIZER_UNLOCKED;
volatile uint32_t edgeCount = 0;
volatile int64_t lastEdgeUs = 0;

uint8_t dutyPercent = 0;
float hz = 0;

// Last edge of the previous reading. Measuring from edge to edge gives the
// exact period instead of a pulse count rounded to the sample window.
uint32_t refCount = 0;
int64_t refUs = 0;
bool refValid = false;
uint32_t lastSampleMs = 0;

void IRAM_ATTR onTachFalling() {
  // PWM switching couples sub-microsecond spikes into the tach wire. A real
  // pulse is still low by the time we get here; a spike is already gone.
  if (digitalRead(PIN_FAN_TACH) != LOW) return;
  const int64_t now = esp_timer_get_time();
  portENTER_CRITICAL_ISR(&mux);
  if (now - lastEdgeUs >= kMinEdgeGapUs) {
    lastEdgeUs = now;
    edgeCount = edgeCount + 1;
  }
  portEXIT_CRITICAL_ISR(&mux);
}

}  // namespace

void begin() {
  pinMode(PIN_FAN_TACH, INPUT_PULLUP);  // backs up the external 10k
  attachInterrupt(digitalPinToInterrupt(PIN_FAN_TACH), onTachFalling, FALLING);

  if (!ledcAttach(PIN_FAN_PWM, FAN_PWM_HZ, FAN_PWM_BITS)) {
    Serial.println("fan: PWM setup failed");
  }
}

void setDuty(uint8_t percent) {
  dutyPercent = min<uint8_t>(percent, 100);
  // The core treats an all-ones duty as fully on, so 100% is a solid high.
  constexpr uint32_t kMax = (1u << FAN_PWM_BITS) - 1;
  ledcWrite(PIN_FAN_PWM, kMax * dutyPercent / 100);
}

uint8_t duty() { return dutyPercent; }

bool update() {
  const uint32_t nowMs = millis();
  if (nowMs - lastSampleMs < TACH_SAMPLE_MS) return false;
  lastSampleMs = nowMs;

  portENTER_CRITICAL(&mux);
  const uint32_t count = edgeCount;
  const int64_t edgeUs = lastEdgeUs;
  portEXIT_CRITICAL(&mux);

  if (count != refCount) {
    if (refValid) hz = (count - refCount) * 1e6f / float(edgeUs - refUs);
    refCount = count;
    refUs = edgeUs;
    refValid = true;
  } else if (esp_timer_get_time() - edgeUs > kStoppedUs) {
    hz = 0;
    refValid = false;  // next pulse starts a fresh measurement
  }
  // Otherwise the fan is slow enough that no pulse landed in this window:
  // keep the last reading and measure across the longer gap next time.
  return true;
}

float tachHz() { return hz; }

uint32_t rpm() { return lroundf(hz * 60.0f / FAN_PULSES_PER_REV); }

}  // namespace fan
