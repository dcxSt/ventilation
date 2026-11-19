#pragma once

#include <Arduino.h>

// ---------------------------------------------------------------------------
// Pins (ESP32 DevKit: "D13" on the silkscreen = GPIO13)
// ---------------------------------------------------------------------------

// Fan. Tach is open-collector: 10k pull-up from D13 to 3V3 (never 5V/12V).
constexpr uint8_t PIN_FAN_TACH = 13;
constexpr uint8_t PIN_FAN_PWM  = 27;  // straight to the fan's PWM wire

// Screen (SPI). The module's SCL/SDA labels are SPI clock/data, not I2C.
// Power it from 3V3.
constexpr int8_t PIN_TFT_SCL = 18;
constexpr int8_t PIN_TFT_SDA = 23;
constexpr int8_t PIN_TFT_RES = 22;
constexpr int8_t PIN_TFT_DC  = 21;
constexpr int8_t PIN_TFT_CS  = 5;
constexpr int8_t PIN_TFT_BLK = 19;

// Knob (EC11) and the extra key on the same module. All active-low.
constexpr uint8_t PIN_ENC_A    = 32;
constexpr uint8_t PIN_ENC_B    = 33;
constexpr uint8_t PIN_ENC_PUSH = 25;
constexpr uint8_t PIN_KEY_K0   = 26;

// Avoid GPIO12 for anything the fan touches: the fan pulls its PWM line high,
// and GPIO12 high at reset makes the ESP32 fail to boot.

// ---------------------------------------------------------------------------
// Fan
// ---------------------------------------------------------------------------

constexpr uint32_t FAN_PWM_HZ        = 25000;  // 4-pin fan spec
constexpr uint8_t  FAN_PWM_BITS      = 10;
constexpr uint8_t  FAN_PULSES_PER_REV = 2;     // Noctua: RPM = tach Hz * 30
constexpr uint32_t TACH_SAMPLE_MS    = 250;    // RPM refresh rate

constexpr uint8_t  DEFAULT_DUTY = 50;          // % on first boot

// "NO TACH" warning when the fan should be spinning but no pulses arrive.
constexpr uint8_t  NO_TACH_MIN_DUTY = 30;      // %
constexpr uint32_t NO_TACH_AFTER_MS = 3000;

// ---------------------------------------------------------------------------
// Knob
// ---------------------------------------------------------------------------

constexpr uint8_t  KNOB_STEP      = 1;   // % per click
constexpr uint8_t  KNOB_FAST_STEP = 5;   // % per click when spun quickly
constexpr uint32_t KNOB_FAST_MS   = 60;  // clicks closer than this are "fast"
constexpr bool     KNOB_REVERSE   = false;  // flip if clockwise slows the fan

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

#ifndef TFT_PANEL
#define TFT_PANEL 7789  // 7789: 2.0"/2.4" 240x320, 7735: 1.8" 128x160
#endif

constexpr uint8_t  TFT_ROTATION = 1;         // 1 or 3 = landscape; swap if upside down
constexpr uint32_t TFT_SPI_HZ   = 10000000;  // slow but safe on jumper wires; try 40 MHz later
constexpr uint8_t  TFT_BRIGHTNESS = 255;

#if TFT_PANEL == 7735
constexpr bool TFT_INVERT = false;  // flip if black shows as white
constexpr bool TFT_BGR    = false;  // flip if red and blue are swapped
#else
constexpr bool TFT_INVERT = true;
constexpr bool TFT_BGR    = false;
#endif
