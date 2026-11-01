#pragma once

// LovyanGFX setup for the module's TFT: which controller, which pins.

#include <LovyanGFX.hpp>

#include "config.h"

class Display : public lgfx::LGFX_Device {
 public:
  Display() {
    auto bus = bus_.config();
    bus.spi_host = SPI3_HOST;  // VSPI, whose native pins are GPIO18/23
    bus.spi_mode = 0;
    bus.freq_write = TFT_SPI_HZ;
    bus.pin_sclk = PIN_TFT_SCL;
    bus.pin_mosi = PIN_TFT_SDA;
    bus.pin_miso = -1;
    bus.pin_dc = PIN_TFT_DC;
    bus.dma_channel = SPI_DMA_CH_AUTO;
    bus_.config(bus);
    panel_.setBus(&bus_);

    auto panel = panel_.config();
    panel.pin_cs = PIN_TFT_CS;
    panel.pin_rst = PIN_TFT_RES;
    panel.panel_width = kPanelW;
    panel.panel_height = kPanelH;
    panel.invert = TFT_INVERT;
    panel.rgb_order = TFT_BGR;
    panel.readable = false;
    panel.bus_shared = false;
    panel_.config(panel);

    auto light = light_.config();
    light.pin_bl = PIN_TFT_BLK;
    light.freq = 44100;
    light_.config(light);
    panel_.setLight(&light_);

    setPanel(&panel_);
  }

 private:
#if TFT_PANEL == 7735
  static constexpr int kPanelW = 128, kPanelH = 160;
  lgfx::Panel_ST7735S panel_;
#else
  static constexpr int kPanelW = 240, kPanelH = 320;
  lgfx::Panel_ST7789 panel_;
#endif
  lgfx::Bus_SPI bus_;
  lgfx::Light_PWM light_;
};
