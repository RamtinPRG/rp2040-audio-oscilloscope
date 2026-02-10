.syntax unified
.thumb
.cpu cortex-m0plus

.global find_trigger_index
.type find_trigger_index, %function

/* int find_trigger_index(uint16_t *buf, int len) */
/* r0 = buf */
/* r1 = len */

.equ TRIGGER_LEVEL, 2048
.thumb_func
find_trigger_index:
    push    {r4, r5, lr}

    /* if len <= 1 return 0 */
    cmp     r1, #1
    ble     .return_zero

    /* r2 = i = 1 */
    movs    r2, #1

    /* r3 = previous sample = buf[0] */
    ldrh    r3, [r0]

.loop:
    /* r4 = current sample = buf[i] */
    lsls  r4, r2, #1
    ldrh  r4, [r0, r4]


    /* if prev < TRIGGER_LEVEL */
    ldr     r5, =TRIGGER_LEVEL
    cmp     r3, r5
    bhs     .no_trigger

    /* if curr >= TRIGGER_LEVEL */
    cmp     r4, r5
    blo     .no_trigger

    /* trigger found → return i */
    mov     r0, r2
    pop     {r4, r5, pc}

.no_trigger:
    /* prev = curr */
    mov     r3, r4

    /* i++ */
    adds    r2, #1

    /* if i < len continue */
    cmp     r2, r1
    blt     .loop

.return_zero:
    movs    r0, #0
    pop     {r4, r5, pc}
