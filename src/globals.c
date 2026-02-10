#include "globals.h"

/* ADC DMA buffer */
uint16_t sample_buffer[BUF_SAMPLES];

/* Safe processing buffer */
uint16_t snapshot[HALF_SAMPLES];

/* OLED framebuffer */
uint8_t framebuffer[FB_SIZE + 1] = {0x40u};

/* DMA synchronization flags */
volatile bool half_ready[2] = {false, false};
volatile int dma_write_half = 0;
