.syntax unified
.thumb
.cpu cortex-m0plus

.global send_ssd1306_cmd
.type send_ssd1306_cmd, %function
.thumb_func
send_ssd1306_cmd:
    push {r4, lr}

    sub  sp, #4
    add  r4, sp, #0
    /*
    According to datasheet section 8.1.5.2 a control byte should be sent
    as the first byte of the transmition to determine if the next bytes 
    are commands or data. If commands, the control byte should be set to
    0x80.
    */
    movs r2, #0x80                   // Control byte (command)
    strb r2, [r4]
    strb r0, [r4, #1]

    movs r0, r4
    movs r1, #2
    bl   i2c_write_buf

    add  sp, #4
    pop  {r4, pc}

.global send_ssd1306_cmd_list
.type send_ssd1306_cmd_list, %function
.thumb_func
send_ssd1306_cmd_list:
    push {r4, r5, lr}

    mov  r4, r0                      // List pointer
    mov  r5, r1                      // Length

cmd_list_loop:
    cmp  r5, #0
    ble  cmd_list_done

    ldrb r0, [r4]
    adds r4, #1
    bl   send_ssd1306_cmd

    subs r5, #1
    b    cmd_list_loop

cmd_list_done:
    pop  {r4, r5, pc}

.global send_ssd1306_buffer
.type send_ssd1306_buffer, %function
.thumb_func
send_ssd1306_buffer:
    push {r4, r5, lr}

    movs r4, r0                      // Buffer
    movs r5, r1                      // Length

    sub  sp, #8
    add  r3, sp, #0

    movs r2, #0x21                   // Set column address
    strb r2, [r3]
    movs r2, #0
    strb r2, [r3, #1]
    movs r2, #127
    strb r2, [r3, #2]

    movs r2, #0x22                   // Set page address
    strb r2, [r3, #3]
    movs r2, #0
    strb r2, [r3, #4]
    movs r2, #7
    strb r2, [r3, #5]

    movs r0, r3
    movs r1, #6
    bl   send_ssd1306_cmd_list

    add  sp, #8

    movs r0, r4
    adds r1, r5, #1
    bl   i2c_write_buf

    pop  {r4, r5, pc}