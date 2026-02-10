#pragma once
#include <stdint.h>

/* Initialize ADC + DMA + IRQ */
void adc_dma_init(void);

/* Returns the half-buffer safe to read */
int get_safe_half(void);
