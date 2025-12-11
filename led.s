    AREA |.text|, CODE, READONLY
    EXPORT INIT_LEDS
    EXPORT LED1_ON
    EXPORT LED1_OFF
    EXPORT LED2_ON
    EXPORT LED2_OFF

; --- Constantes ---
GPIO_PORTF_BASE     EQU 0x40025000
GPIO_O_DIR          EQU 0x00000400
GPIO_O_DEN          EQU 0x0000051C
GPIO_O_DR2R         EQU 0x00000500

PIN4                EQU 0x10      ; LED1 = PF4
PIN5                EQU 0x20      ; LED2 = PF5

LEDS                EQU PIN4+PIN5

; =====================================================================
; INIT_LEDS — Configure PF4 et PF5 en sortie + digital enable
; =====================================================================
INIT_LEDS
    ; Configure direction
    LDR r0, =GPIO_PORTF_BASE + GPIO_O_DIR
    MOV r1, #LEDS
    STR r1, [r0]

    ; Digital Enable
    LDR r0, =GPIO_PORTF_BASE + GPIO_O_DEN
    MOV r1, #LEDS
    STR r1, [r0]

    ; Drive Strength (2 mA)
    LDR r0, =GPIO_PORTF_BASE + GPIO_O_DR2R
    MOV r1, #LEDS
    STR r1, [r0]

    BX lr

; =====================================================================
; LED1 ON  (PF4 = 1)
; =====================================================================
LED1_ON
    LDR r0, =GPIO_PORTF_BASE + (PIN4<<2)
    MOV r1, #PIN4
    STR r1, [r0]
    BX lr

; =====================================================================
; LED1 OFF (PF4 = 0)
; =====================================================================
LED1_OFF
    LDR r0, =GPIO_PORTF_BASE + (PIN4<<2)
    MOV r1, #0
    STR r1, [r0]
    BX lr

; =====================================================================
; LED2 ON  (PF5 = 1)
; =====================================================================
LED2_ON
    LDR r0, =GPIO_PORTF_BASE + (PIN5<<2)
    MOV r1, #PIN5
    STR r1, [r0]
    BX lr

; =====================================================================
; LED2 OFF (PF5 = 0)
; =====================================================================
LED2_OFF
    LDR r0, =GPIO_PORTF_BASE + (PIN5<<2)
    MOV r1, #0
    STR r1, [r0]
    BX lr

    END
