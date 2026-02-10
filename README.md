# RP2040 Audio Oscilloscope

A real-time, single-channel **audio oscilloscope** implemented on the **RP2040** using the built-in ADC, DMA, and an **SSD1306 OLED display**.

The project continuously samples an analog audio signal (e.g. from a microphone), detects a trigger point, and renders a stable time-domain waveform on the display — similar to a basic digital oscilloscope.

---

## Features

- RP2040 ADC sampling at 40 kHz
- DMA-based double buffering (no sample loss)
- Half-buffer interrupt signaling
- Trigger detection for waveform stabilization
- Time-domain waveform rendering
- SSD1306 OLED output over I²C
- Bare-metal friendly (C + ARMv6-M assembly)

---

## How It Works

1. The ADC samples the microphone signal continuously.
2. DMA transfers samples into a circular buffer split into two halves.
3. When one half is filled, a flag marks it as safe to read.
4. The main loop copies the completed half into a snapshot buffer.
5. A trigger point is detected (e.g. mid-scale crossing).
6. Samples are rendered into a framebuffer as a voltage-vs-time waveform.
7. The framebuffer is sent to the SSD1306 display over I²C.
8. The process repeats in real time.

This design ensures stable rendering without interfering with ADC sampling.

---

## Hardware Requirements

- RP2040-based board (e.g. Raspberry Pi Pico)
- Analog microphone module (biased to ADC range)
- SSD1306 OLED display (128×64, I²C)

---

## Software Stack

- Pico SDK
- C for high-level logic
- ARMv6-M assembly for low-level control and performance-critical paths
- No RTOS required

---

## Wiring

### Microphone → RP2040 (ADC)

The microphone output must be **biased within the ADC range (0–3.3 V)**.
Most electret/MAX9814/MAX4466 modules already provide a mid-scale bias.

| Microphone Pin | RP2040 Pin | Notes             |
| -------------- | ---------- | ----------------- |
| VCC            | 3V3        | Do **not** use 5V |
| GND            | GND        | Common ground     |
| OUT            | GPIO26     | ADC0 input        |

GPIO26 is configured for **ADC function** in software.

---

### SSD1306 OLED → RP2040 (I²C0)

I²C0 is mapped to GPIO12 / GPIO13.

| OLED Pin | RP2040 Pin | Function      |
| -------- | ---------- | ------------- |
| VCC      | 3V3        | 3.3 V only    |
| GND      | GND        | Common ground |
| SDA      | GPIO12     | I²C0 SDA      |
| SCL      | GPIO13     | I²C0 SCL      |

---

## Project Structure

```
├── src/
|   ├── asm/
│   |   ├── main.S          # Main program and hardware init
|   |   ├── i2c.S
|   |   ├── adc.S
|   |   ├── ssd1306.S       # SSD1306 OLED driver
|   |   ├── trigger.S       # Trigger function implementation
|   |   └── render.S
│   ├── dma.c/.h            # ADC + DMA setup and IRQ handling
│   ├── render.c/.h         # Waveform rendering to framebuffer
│   └── globals.c/.h        # Shared buffers and state
├── CMakeLists.txt
└── README.md

```

---

## Possible Extensions

- Adjustable trigger level
- Timebase and vertical scaling
- DC offset removal
- FFT / spectrum analyzer mode
- Dual-channel support
- USB waveform streaming

---

## License

MIT License — feel free to use, modify, and learn from it.