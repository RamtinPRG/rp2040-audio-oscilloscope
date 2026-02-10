.syntax unified
.thumb
.cpu cortex-m0plus

.equ i2c0_base,      0x40044000      // I2C0 base address (4.3.17)
.equ ic_data_cmd,    0x10            // IC_DATA_CMD offset
.equ ic_status,      0x70            // IC_STATUS offset

.equ tfnt_bit,       (1 << 1)        // TX FIFO not full - IC_STATUS
.equ mst_act_bit,    (1 << 5)        // Master activity - IC_STATUS

.equ cmd_restart,    (1 << 10)       // RESTART bit - IC_DATA_CMD
.equ cmd_stop,       (1 << 9)        // STOP bit - IC_DATA_CMD

/* ============================================================
 *  I2C Write Buffer
 *  params:
 *    r0 = buf address
 *    r1 = buf length
 * ============================================================ */
.global i2c_write_buf
.type i2c_write_buf, %function
.thumb_func
i2c_write_buf:
    push {r4, r5, r6, r7, lr}

    mov  r4, r0                      // Buffer pointer
    mov  r5, r1                      // Length
    ldr  r6, =i2c0_base

    cmp  r5, #0
    beq  i2c_done

/* --- First byte (RESTART) --- */
wait_first:
    ldr  r0, [r6, #ic_status]
    ldr  r7, =tfnt_bit
    tst  r0, r7
    beq  wait_first

    ldrb r0, [r4]
    adds r4, #1
    str  r0, [r6, #ic_data_cmd]
    subs r5, #1

/* --- Middle bytes --- */
tx_loop:
    cmp  r5, #1
    ble  tx_last

wait_mid:
    ldr  r0, [r6, #ic_status]
    ldr  r7, =tfnt_bit
    tst  r0, r7
    beq  wait_mid

    ldrb r0, [r4]
    adds r4, #1
    str  r0, [r6, #ic_data_cmd]
    subs r5, #1
    b    tx_loop

/* --- Last byte (STOP) --- */
tx_last:
    cmp  r5, #0
    beq  wait_done

wait_last:
    ldr  r0, [r6, #ic_status]
    ldr  r7, =tfnt_bit
    tst  r0, r7
    beq  wait_last

    ldrb r0, [r4]
    ldr  r7, =cmd_stop
    orrs r0, r0, r7
    str  r0, [r6, #ic_data_cmd]

/* --- Wait for bus idle --- */
wait_done:
    ldr  r0, [r6, #ic_status]
    ldr  r7, =mst_act_bit
    tst  r0, r7
    bne  wait_done

i2c_done:
    pop {r4, r5, r6, r7, pc}