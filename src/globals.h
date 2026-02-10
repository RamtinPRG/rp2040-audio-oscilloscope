#pragma once
#include <stdint.h>
#include <stdbool.h>

#define ADC_MAX 4096
#define SAMPLE_RATE 40000

#define BUF_SAMPLES 4096
#define HALF_SAMPLES (BUF_SAMPLES / 2)

#define FB_SIZE (128 * 64 / 8)

/* DMA buffers */
extern uint16_t sample_buffer[BUF_SAMPLES];
extern uint16_t snapshot[HALF_SAMPLES];

/* Display framebuffer */
extern uint8_t framebuffer[FB_SIZE + 1];

/* DMA state */
extern volatile bool half_ready[2];
extern volatile int dma_write_half;
