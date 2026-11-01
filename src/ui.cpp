#include "ui.h"

#include "config.h"
#include "display.h"

namespace ui {
namespace {

// Colours chosen to survive the 8-bit (RGB332) frame buffer.
constexpr uint32_t kBg = 0x000000u;
constexpr uint32_t kText = 0xFFFFFFu;
constexpr uint32_t kDim = 0x9292AAu;
constexpr uint32_t kLine = 0x494955u;
constexpr uint32_t kRpm = 0x00DBFFu;
constexpr uint32_t kRpmFill = 0x004955u;
constexpr uint32_t kRun = 0x00FF55u;
constexpr uint32_t kPwmTrace = 0x009200u;
constexpr uint32_t kBoost = 0xFF9200u;
constexpr uint32_t kAlert = 0xFF0000u;

// Positions for the current screen size, worked out once in begin().
struct Layout {
  const lgfx::IFont* label;  // header and captions
  const lgfx::IFont* value;  // "RPM" and the percentage
  const lgfx::IFont* small;  // graph annotations
  float rpmScale;            // size of the 7-segment readout
  int pad, gap, radius, headerH, barH;
  bool showHz;
  // Derived from the above in makeLayout().
  int rpmTop = 0, rpmH = 0, rpmRight = 0, unitX = 0;
  int rowY = 0, barX = 0, barW = 0;  // PWM row, rowY = its vertical centre
  int graphY = 0, graphH = 0;
};

Layout makeLayout(lgfx::LovyanGFX& g) {
  Layout L;
  if (g.width() >= 240) {  // 2.0"/2.4", 320x240
    L = {.label = &lgfx::fonts::FreeSansBold9pt7b,
         .value = &lgfx::fonts::FreeSansBold12pt7b,
         .small = &lgfx::fonts::Font2,
         .rpmScale = 1.5f,
         .pad = 8, .gap = 10, .radius = 4, .headerH = 28, .barH = 20,
         .showHz = true};
  } else {  // 1.8", 160x128
    L = {.label = &lgfx::fonts::Font0,
         .value = &lgfx::fonts::Font0,
         .small = &lgfx::fonts::Font0,
         .rpmScale = 1.0f,
         .pad = 3, .gap = 4, .radius = 2, .headerH = 13, .barH = 10,
         .showHz = false};
  }

  g.setFont(&lgfx::fonts::Font7);
  g.setTextSize(L.rpmScale);
  L.rpmH = g.fontHeight();
  g.setTextSize(1);
  L.rpmTop = L.headerH + L.gap;

  g.setFont(L.value);
  int unitW = g.textWidth("RPM");
  if (L.showHz) {
    g.setFont(L.label);
    unitW = std::max<int>(unitW, g.textWidth("000.0 Hz"));
  }
  L.unitX = g.width() - L.pad - unitW;
  L.rpmRight = L.unitX - L.gap;

  L.rowY = L.rpmTop + L.rpmH + L.gap + L.barH / 2;
  g.setFont(L.label);
  L.barX = L.pad + g.textWidth("PWM") + L.gap;
  g.setFont(L.value);
  L.barW = g.width() - L.pad - g.textWidth("100%") - L.gap - L.barX;

  L.graphY = L.rowY + L.barH / 2 + L.gap;
  L.graphH = g.height() - L.pad / 2 - L.graphY;
  return L;
}

Display lcd;
LGFX_Sprite frame(&lcd);
bool haveFrame = false;
Layout L;

// One graph column per tach reading.
constexpr int kHistoryLen = 320;  // at least the widest plot
uint16_t rpmHistory[kHistoryLen];
uint8_t dutyHistory[kHistoryLen];
int historyNext = 0;
int historyCount = 0;

// Ring index of the i-th of the newest n samples, oldest first.
int slot(int n, int i) { return (historyNext - n + i + kHistoryLen) % kHistoryLen; }

void drawHeader(lgfx::LovyanGFX& g, const View& v) {
  g.setFont(L.label);
  g.setTextColor(kDim);
  g.setTextDatum(lgfx::textdatum_t::middle_left);
  g.drawString("FAN", L.pad, L.headerH / 2);

  const char* text = "RUN";
  uint32_t bg = kRun, fg = kBg;
  if (v.noTach) {
    text = "NO TACH";
    bg = kAlert;
    fg = kText;
  } else if (v.mode == Mode::Stop) {
    text = "STOP";
    bg = kLine;
    fg = kText;
  } else if (v.mode == Mode::Boost) {
    text = "BOOST";
    bg = kBoost;
  }
  const int h = L.headerH * 5 / 7;
  const int w = g.textWidth(text) + 2 * L.pad;
  const int x = g.width() - L.pad - w;
  const int y = (L.headerH - h) / 2;
  g.fillRoundRect(x, y, w, h, L.radius, bg);
  g.setTextColor(fg);
  g.setTextDatum(lgfx::textdatum_t::middle_center);
  g.drawString(text, x + w / 2, y + h / 2);

  g.drawFastHLine(0, L.headerH, g.width(), kLine);
}

void drawReadout(lgfx::LovyanGFX& g, const View& v) {
  char buf[16];
  snprintf(buf, sizeof buf, "%lu", static_cast<unsigned long>(v.rpm));
  g.setFont(&lgfx::fonts::Font7);
  g.setTextSize(L.rpmScale);
  g.setTextColor(kRpm);
  g.setTextDatum(lgfx::textdatum_t::top_right);
  g.drawString(buf, L.rpmRight, L.rpmTop);
  g.setTextSize(1);

  g.setFont(L.value);
  g.setTextColor(kText);
  g.setTextDatum(lgfx::textdatum_t::top_left);
  g.drawString("RPM", L.unitX, L.rpmTop);

  if (L.showHz) {
    snprintf(buf, sizeof buf, "%.1f Hz", v.tachHz);
    g.setFont(L.label);
    g.setTextColor(kDim);
    g.setTextDatum(lgfx::textdatum_t::bottom_left);
    g.drawString(buf, L.unitX, L.rpmTop + L.rpmH);
  }
}

void drawPwmRow(lgfx::LovyanGFX& g, const View& v) {
  g.setFont(L.label);
  g.setTextColor(kDim);
  g.setTextDatum(lgfx::textdatum_t::middle_left);
  g.drawString("PWM", L.pad, L.rowY);

  const int top = L.rowY - L.barH / 2;
  g.drawRoundRect(L.barX, top, L.barW, L.barH, L.radius, kLine);
  const int fill = (L.barW - 4) * v.duty / 100;
  g.fillRect(L.barX + 2, top + 2, fill, L.barH - 4, v.mode == Mode::Boost ? kBoost : kRun);

  char buf[8];
  snprintf(buf, sizeof buf, "%u%%", v.duty);
  g.setFont(L.value);
  g.setTextColor(kText);
  g.setTextDatum(lgfx::textdatum_t::middle_right);
  g.drawString(buf, g.width() - L.pad, L.rowY);
}

// RPM history (filled, with its full-scale value top left) and PWM history
// (0-100% over the same height), newest at the right edge.
void drawGraph(lgfx::LovyanGFX& g) {
  const int x = L.pad;
  const int w = g.width() - 2 * L.pad;
  g.drawRoundRect(x, L.graphY, w, L.graphH, L.radius, kLine);

  const int left = x + 2;
  const int width = w - 4;
  const int top = L.graphY + 2;
  const int bottom = L.graphY + L.graphH - 3;
  const int height = bottom - top;
  const int n = std::min(historyCount, width);

  uint32_t peak = 0;
  for (int i = 0; i < n; i++) peak = std::max<uint32_t>(peak, rpmHistory[slot(n, i)]);
  const uint32_t scale = (peak / 500 + 1) * 500;  // next 500 RPM step above the peak

  int prevRpmY = 0, prevDutyY = 0;
  for (int i = 0; i < n; i++) {
    const int s = slot(n, i);
    const int cx = left + width - n + i;
    const int rpmY = bottom - static_cast<int>(rpmHistory[s] * height / scale);
    const int dutyY = bottom - dutyHistory[s] * height / 100;
    g.drawFastVLine(cx, rpmY, bottom - rpmY + 1, kRpmFill);
    if (i > 0) {
      g.drawLine(cx - 1, prevDutyY, cx, dutyY, kPwmTrace);
      g.drawLine(cx - 1, prevRpmY, cx, rpmY, kRpm);
    }
    prevRpmY = rpmY;
    prevDutyY = dutyY;
  }

  char buf[16];
  g.setFont(L.small);
  g.setTextColor(kDim, kBg);  // background keeps the labels readable over the traces
  g.setTextDatum(lgfx::textdatum_t::top_left);
  snprintf(buf, sizeof buf, "%lu rpm", static_cast<unsigned long>(scale));
  g.drawString(buf, left + 2, top + 1);
  g.setTextDatum(lgfx::textdatum_t::top_right);
  snprintf(buf, sizeof buf, "%lu s", static_cast<unsigned long>(width * TACH_SAMPLE_MS / 1000));
  g.drawString(buf, left + width - 2, top + 1);
}

}  // namespace

void begin() {
  lcd.init();
  lcd.setRotation(TFT_ROTATION);
  lcd.setBrightness(TFT_BRIGHTNESS);
  lcd.fillScreen(kBg);

  // Draw off-screen and push whole frames, so nothing flickers.
  frame.setColorDepth(8);
  haveFrame = frame.createSprite(lcd.width(), lcd.height()) != nullptr;
  if (!haveFrame) Serial.println("ui: no RAM for a frame buffer, drawing directly");

  L = makeLayout(lcd);
}

void addSample(uint32_t rpm, uint8_t duty) {
  rpmHistory[historyNext] = std::min<uint32_t>(rpm, UINT16_MAX);
  dutyHistory[historyNext] = duty;
  historyNext = (historyNext + 1) % kHistoryLen;
  historyCount = std::min(historyCount + 1, kHistoryLen);
}

void draw(const View& v) {
  lgfx::LovyanGFX& g = haveFrame ? static_cast<lgfx::LovyanGFX&>(frame)
                                 : static_cast<lgfx::LovyanGFX&>(lcd);
  g.fillScreen(kBg);
  drawHeader(g, v);
  drawReadout(g, v);
  drawPwmRow(g, v);
  drawGraph(g);
  if (haveFrame) frame.pushSprite(0, 0);
}

}  // namespace ui
