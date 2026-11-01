#pragma once

#include <Arduino.h>

// 25 kHz PWM out, tach in.
namespace fan {

void begin();

void setDuty(uint8_t percent);  // 0..100
uint8_t duty();

// Call every loop. Returns true when a fresh reading is available
// (every TACH_SAMPLE_MS).
bool update();

float tachHz();
uint32_t rpm();

}  // namespace fan
