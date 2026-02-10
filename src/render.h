#pragma once
#include <stdint.h>

void render_waveform_ssd1306(
    uint16_t *samples,
    int start_index,
    int total_samples,
    int time_ms,
    uint8_t *fb);