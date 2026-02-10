#include "dma.h"
#include "globals.h"

#include "hardware/adc.h"
#include "hardware/dma.h"
#include "hardware/irq.h"

/* DMA state */
static int dma_chan;
static dma_channel_config dma_cfg;

/* DMA IRQ handler */
void dma_handler(void)
{
    /* Clear IRQ */
    dma_hw->ints0 = 1u << dma_chan;

    /* Mark completed half */
    half_ready[dma_write_half] = true;

    /* Switch buffer half */
    dma_write_half ^= 1;

    /* Restart DMA into next half */
    dma_channel_set_write_addr(
        dma_chan,
        &sample_buffer[dma_write_half * HALF_SAMPLES],
        true);
}

void adc_dma_init(void)
{
    /* ADC setup (hardware already configured in ASM) */
    adc_fifo_setup(
        true, /* enable FIFO */
        true, /* enable DMA DREQ */
        1,    /* DREQ threshold */
        false,
        false /* 12-bit */
    );

    adc_set_clkdiv(48000000.0f / SAMPLE_RATE);

    /* DMA channel */
    dma_chan = dma_claim_unused_channel(true);
    dma_cfg = dma_channel_get_default_config(dma_chan);

    channel_config_set_transfer_data_size(&dma_cfg, DMA_SIZE_16);
    channel_config_set_read_increment(&dma_cfg, false);
    channel_config_set_write_increment(&dma_cfg, true);
    channel_config_set_dreq(&dma_cfg, DREQ_ADC);

    dma_channel_configure(
        dma_chan,
        &dma_cfg,
        &sample_buffer[0],
        &adc_hw->fifo,
        HALF_SAMPLES,
        false);

    /* IRQ setup */
    dma_channel_set_irq0_enabled(dma_chan, true);
    irq_set_exclusive_handler(DMA_IRQ_0, dma_handler);
    irq_set_enabled(DMA_IRQ_0, true);

    /* Start */
    dma_start_channel_mask(1u << dma_chan);
    adc_run(true);
}

int get_safe_half(void)
{
    return dma_write_half ^ 1;
}
