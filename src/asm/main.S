/* ============================================================
 *  Register / Constant Definitions
 * ============================================================ */

.equ rst_clr,        0x4000f000      // Atomic register for clearing reset controller (2.1.2)
.equ rst_base,       0x4000c000      // Reset controller base (2.14.3)

.equ gpio26_ctrl,    0x400140d4      // GPIO26_CTRL (2.19.6.1)
.equ gpio12_ctrl,    0x40014064      // GPIO12_CTRL (2.19.6.1)
.equ gpio13_ctrl,    0x4001406c      // GPIO13_CTRL (2.19.6.1)

.equ pad26_ctrl,     0x4001c06c      // PADS_BANK0 for GPIO26 (2.19.6.3)
.equ pad12_ctrl,     0x4001c034      // PADS_BANK0 for GPIO12 (2.19.6.3)
.equ pad13_ctrl,     0x4001c038      // PADS_BANK0 for GPIO13 (2.19.6.3)

.equ adc_base,       0x4004c000
.equ adc_cs,         0x00
.equ adc_result,     0x04
.equ adc_fcs,        0x08

.equ adc_fcs_en,     (1 << 0)
.equ adc_fcs_dreq_en,(1 << 3)

.equ i2c0_base,      0x40044000      // I2C0 base address (4.3.17)
.equ ic_data_cmd,    0x10            // IC_DATA_CMD offset
.equ ic_status,      0x70            // IC_STATUS offset

.equ tfnt_bit,       (1 << 1)        // TX FIFO not full - IC_STATUS
.equ mst_act_bit,    (1 << 5)        // Master activity - IC_STATUS

.equ cmd_restart,    (1 << 10)       // RESTART bit - IC_DATA_CMD
.equ cmd_stop,       (1 << 9)        // STOP bit - IC_DATA_CMD

.equ buffer_length,  (8 * 128)       // Pages × columns


/////////////
.equ HALF_SAMPLES,   2048
.equ FB_SIZE,        (128*64/8)



.syntax unified
.cpu cortex-m0plus
.thumb



.section .text
.global main
.thumb_func
.type main, %function

main:
    push {lr}
    bl  stdio_init_all               // Initialize stdio for debugging purposes (SDK function)

    /* --- Release ADC & I2C0 from reset --- */
    ldr r0, =rst_clr
    movs r1, #1                      // Bit 0 = ADC
    str r1, [r0]
    movs r1, #8                      // Bit 3 = I2C0
    str r1, [r0]

    /* --- Wait for ADC reset completion --- */
rst_adc:
    ldr  r0, =rst_base
    ldr  r1, [r0, #8]                // RESET_DONE
    movs r2, #1
    tst  r1, r2
    beq  rst_adc

    /* --- Wait for I2C0 reset completion --- */
rst_i2c0:
    ldr  r0, =rst_base
    ldr  r1, [r0, #8]                // RESET_DONE
    movs r2, #8
    tst  r1, r2
    beq  rst_i2c0

    /* --- Enable ADC --- */
    ldr  r0, =adc_base
    movs r1, #1
    str  r1, [r0, adc_cs]

    /* --- Select I2C function on GPIO12 / GPIO13 --- */
    ldr  r0, =gpio12_ctrl
    movs r1, #3
    str  r1, [r0]

    ldr  r0, =gpio13_ctrl
    str  r1, [r0]

    /* --- Enable pull-ups, disable pull-downs --- */
    ldr  r0, =pad12_ctrl
    movs r1, #8
    ldr  r2, =0x2000
    adds r2, r0
    str  r1, [r2]

    movs r1, #4
    ldr  r2, =0x3000
    adds r2, r0
    str  r1, [r2]

    ldr  r0, =pad13_ctrl
    movs r1, #8
    ldr  r2, =0x2000
    adds r2, r0
    str  r1, [r2]

    movs r1, #4
    ldr  r2, =0x3000
    adds r2, r0
    str  r1, [r2]

    /* --- Initialize I2C0 (master mode) --- */
    ldr  r0, =i2c0_base

    movs r1, #0
    str  r1, [r0, #0x6C]             // IC_ENABLE = 0

    ldr  r1, =0x165                  // 1 0110 0101
    str  r1, [r0]                    // IC_CON

    movs r1, #0
    str  r1, [r0, #0x3C]             // IC_TX_TL
    str  r1, [r0, #0x38]             // IC_RX_TL

    movs r1, #3
    movs r2, #0x88
    str  r1, [r0, r2]                // IC_DMA_CR

    /* --- I2C Fast-mode timing (≈400 kHz, demo values) --- */
    /****** NOTE ******
	I didn't calculate the values exactly. But since it doesn't really affect
	the functionality of this code I didn't bother to do so. It's just a demo
	******************/
    ldr  r1, =67
    str  r1, [r0, #0x1C]             // IC_FS_SCL_HCNT

    ldr  r1, =161
    str  r1, [r0, #0x20]             // IC_FS_SCL_LCNT

    ldr  r1, =10
    movs r2, #0xA0
    str  r1, [r0, r2]                // IC_FS_SPKLEN

    ldr  r1, =40
    str  r1, [r0, #0x7C]             // IC_SDA_HOLD

    /* --- Target slave address (SSD1306) --- */
    ldr  r1, =0x3C
    str  r1, [r0, #0x04]             // IC_TAR

    /* --- Enable I2C --- */
    movs r1, #1
    str  r1, [r0, #0x6C]

    /* --- Send SSD1306 init sequence --- */
    ldr  r0, =init_sequence
    movs r1, #21
    bl   send_ssd1306_cmd_list

    /* --- Wait for ADC to be ready --- */
    movs r2, #1
    lsls r2, #8
adc_ready:
    ldr  r0, =adc_base
    ldr  r1, [r0, adc_cs]
    tst  r2, r1
    beq  adc_ready


    /* --- Select NULL function on GPIO26 --- */
    ldr  r0, =gpio26_ctrl
    movs r1, #31
    str  r1, [r0]

    /* --- disable input, pull-ups and pull-downs --- */
    ldr  r0, =pad26_ctrl
    movs r1, #76
    ldr  r2, =0x3000
    adds r2, r0
    str  r1, [r2]

    /* --- Select ADC input 0 --- */
    ldr  r2, =0x3000
    ldr  r0, =adc_base
    adds r0, r2
    movs r1, #7
    lsls r1, #12
    str  r1, [r0, adc_cs]

    /* --- ADC FIFO setup --- */


    /* --- ADC DMA init --- */
    bl adc_dma_init

    /* --- Activate ADC free-running sampling --- */
    @ ldr  r2, =0x2000
    @ ldr  r0, =adc_base
    @ adds r0, r2
    @ movs r1, #8
    @ str  r1, [r0, adc_cs]

@ result:
@     /* --- print result --- */
@     ldr  r0, =adc_base
@     ldr  r1, [r0, adc_result]
@     lsls r1, #20
@     lsrs r1, #20
@     ldr  r0, =num_print
@     bl printf
@     b result

@ program_finished:
@     b program_finished

mainloop:
    /* ------------------------------------------------
     * safe_half = get_safe_half();
     * ------------------------------------------------ */
    bl   get_safe_half        /* r0 = safe_half */
    mov  r4, r0               /* keep safe_half in r4 */

    /* ------------------------------------------------
     * if (!half_ready[safe_half]) continue;
     * ------------------------------------------------ */
    @ ldr  r1, =half_ready
    @ lsls r2, r4, #0           /* bool = 1 byte, index = safe_half */
    @ adds r1, r2
    @ ldrb r3, [r1]
    @ cbz  r3, mainloop
    ldr  r1, =half_ready
    adds r1, r4
    ldrb r3, [r1]
    cmp  r3, #0
    beq  mainloop


    /* ------------------------------------------------
     * half_ready[safe_half] = false;
     * ------------------------------------------------ */
    movs r3, #0
    strb r3, [r1]

    /* ------------------------------------------------
     * memcpy(snapshot,
     *        &sample_buffer[safe_half * HALF_SAMPLES],
     *        sizeof(snapshot));
     * ------------------------------------------------ */
    ldr  r0, =snapshot        /* dst */

    ldr  r1, =sample_buffer
    lsls r2, r4, #11          /* safe_half * 2048 */
    lsls r2, r2, #1           /* *2 bytes per sample */
    adds r1, r2               /* src */

    ldr  r2, =HALF_SAMPLES
    lsls r2, r2, #1
    bl   memcpy

    /* ------------------------------------------------
     * trigger_index = find_trigger_index(snapshot, HALF_SAMPLES)
     * ------------------------------------------------ */
    ldr  r0, =snapshot
    ldr  r1, =HALF_SAMPLES
    bl   find_trigger_index
    mov  r5, r0               /* trigger_index */

    /* ------------------------------------------------
     * render_waveform_ssd1306(snapshot,
     *     trigger_index,
     *     HALF_SAMPLES,
     *     5,
     *     framebuffer);
     * ------------------------------------------------ */
    ldr  r0, =snapshot
    mov  r1, r5
    ldr  r2, =HALF_SAMPLES
    movs r3, #5
    ldr  r6, =framebuffer     /* 5th arg on stack */
    adds r6, #1
    push {r6}
    bl   render_waveform_ssd1306
    add  sp, #4

    /* ------------------------------------------------
     * render(framebuffer, 0, 127, 0, 7);
     * ------------------------------------------------ */
    ldr  r0, =framebuffer
    ldr  r1, =FB_SIZE
    bl   send_ssd1306_buffer

    b mainloop

    pop {pc}


/* ============================================================
 *  Data
 * ============================================================ */

.data
// Refer to datasheet -> application note -> Section 3: Software Configuration
init_sequence:
    .byte 0xAE, 0xA8, 0x3F, 0xD3, 0x00, 0x40, 0xA1, 0xC8
    .byte 0x20, 0x00, 0xDA, 0x12, 0x81, 0x7F, 0xA4, 0xA6
    .byte 0xD5, 0x80, 0x8D, 0x14, 0xAF
    
    num_print: .asciz "%d\n"
