#include <stdint.h>
#include <string.h>
#include "render.h"
#include "globals.h"

void render_waveform_ssd1306(
    uint16_t *samples,
    int start_index,
    int total_samples,
    int time_ms,
    uint8_t *fb)
{
    memset(fb, 0, FB_SIZE);

    int Ns = (SAMPLE_RATE * time_ms) / 1000;
    if (Ns > total_samples)
        Ns = total_samples;

    int spp = Ns / 128;
    // printf("%d\n", spp);
    if (spp < 1)
        spp = 1;

    for (int x = 0; x < 128; x++)
    {
        uint16_t min = 4095, max = 0;

        for (int i = 0; i < spp; i++)
        {
            int idx = (start_index + x * spp + i) % total_samples;
            uint16_t v = samples[idx];
            // printf("%u ", v);
            if (v < min)
                min = v;
            if (v > max)
                max = v;
        }
        int y0 = (min) >> 6;
        int y1 = (max) >> 6;
        // printf("\n%d %d\n", y0, y1);
        // sleep_ms(1000);
        // int y0 = 0;
        // int y1 = 10;

        for (int y = y0; y <= y1; y++)
        {
            fb[x + (y >> 3) * 128] |= (1 << (y & 7));
        }
    }
}