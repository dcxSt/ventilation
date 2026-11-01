# ventilation

ESP32 firmware for a 4-pin PWM fan (Noctua) with a TFT + knob module. Turn the
knob to set the fan speed; the screen shows live RPM from the fan's tach.

![What the 2.0" screen shows](docs/screen.png)

## Hardware

- ESP32 DevKit (ESP32-WROOM-32, pins labelled `D13` etc.)
- 4-pin PWM fan on a 12 V supply
- TFT + EC11 encoder module with pins `GND VCC SCL SDA RES DC CS BLK A B PUSH KO`.
  The default build is for the 2.0"/2.4" ST7789 (240×320) version. The 1.8"
  ST7735 version has its own build env (see below).

## Wiring

Screen/knob module:

| Module | ESP32 |
| ------ | ----- |
| GND    | GND   |
| VCC    | 3V3   |
| SCL    | D18   |
| SDA    | D23   |
| RES    | D22   |
| DC     | D21   |
| CS     | D5    |
| BLK    | D19   |
| A      | D32   |
| B      | D33   |
| PUSH   | D25   |
| KO     | D26   |

`SCL`/`SDA` on this module are SPI clock/data, not I2C.

Fan:

| Fan wire | Connect to                                  |
| -------- | ------------------------------------------- |
| Ground   | 12 V supply − **and** ESP32 GND             |
| +12 V    | 12 V supply +                               |
| Tach     | D13, plus a 10 kΩ resistor from D13 to 3V3  |
| PWM      | D27                                         |

- Noctua's documented colours are black = ground, yellow = +12 V,
  green = tach, blue = PWM.
- **Measure the PWM wire before you connect it.** With the fan powered, it
  should read 3–5 V to ground (the fan pulls it up internally). If it reads
  about 12 V, it's the power wire, and a GPIO connected to it will be destroyed.
- The PWM input takes a 25 kHz logic signal of at most 5.25 V. The ESP32's 3.3 V
  output drives it directly. With the PWM wire unconnected, the fan runs at full
  speed.
- Pull the tach up to 3V3 only, never 5 V or 12 V.
- Keep fan wires off GPIO12. The fan pulls lines high, and GPIO12 high at reset
  stops the ESP32 from booting.
- Power the ESP32 from USB, or feed 5 V into VIN from a buck converter.
  Never put 12 V on VIN.

## Controls

| Input        | Action                                         |
| ------------ | ---------------------------------------------- |
| Turn knob    | Fan speed, 1 % per click (5 % when spun fast)  |
| Press knob   | Stop / resume                                  |
| KO button    | Boost to 100 % / back                          |
| Serial (115200) | `0`–`100`, `stop`, `run`, `boost`           |

The speed setting and the stopped state are restored after a power cycle.
Boost isn't.

The screen shows RPM, tach frequency, PWM duty and a graph of the last ~75 s
(cyan = RPM, green = PWM). The badge reads `RUN` / `STOP` / `BOOST`, or
`NO TACH` if the fan should be spinning (≥ 30 %) but no tach pulses have
arrived for 3 s.

## Build and flash

Needs [PlatformIO](https://platformio.org/).

```sh
pio run -t upload          # 2.0"/2.4" screen (default)
pio run -e tft-1in8 -t upload   # 1.8" screen
pio device monitor         # log once a second + serial commands
```

## Tuning (`src/config.h`)

| Symptom                              | Change                     |
| ------------------------------------ | -------------------------- |
| Picture upside down                  | `TFT_ROTATION` 1 ↔ 3       |
| Black shows as white                 | `TFT_INVERT`               |
| Red and blue swapped                 | `TFT_BGR`                  |
| Knob turns the wrong way             | `KNOB_REVERSE`             |
| Garbled picture on long jumper wires | `TFT_SPI_HZ` to 20 MHz     |
| RPM is double/half the real speed    | `FAN_PULSES_PER_REV`       |
