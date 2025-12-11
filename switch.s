        ; switch.s - routines Switch pour Cortex-M3 Evalbot
        AREA |.text|, CODE, READONLY

        EXPORT SWITCH_INIT
        EXPORT READ_SWITCH1
        EXPORT READ_SWITCH2

; GPIO D
SYSCTL_PERIPH_GPIO  EQU 0x400FE108   ; RCGC2
GPIO_PORTD_BASE     EQU 0x40007000
GPIO_O_DEN          EQU 0x0000051C
GPIO_I_PUR          EQU 0x00000510

SW1_PIN             EQU 0x40        ; PD6
SW2_PIN             EQU 0x80        ; PD7
SW_MASK             EQU SW1_PIN+SW2_PIN

; ----------------------------------------------------------
; SWITCH_INIT : configure PD6 & PD7 en entrée avec pull-up
; ----------------------------------------------------------
SWITCH_INIT
        LDR r0, =SYSCTL_PERIPH_GPIO
        LDR r1, [r0]
        ORR r1, r1, #0x08            ; Enable clock sur GPIO D
        STR r1, [r0]

        ; attente 3 cycles
        NOP
        NOP
        NOP

        ; pull-up et digital enable
        LDR r0, =GPIO_PORTD_BASE+GPIO_I_PUR
        MOV r1, #SW_MASK
        STR r1, [r0]

        LDR r0, =GPIO_PORTD_BASE+GPIO_O_DEN
        MOV r1, #SW_MASK
        STR r1, [r0]

        BX lr

; ----------------------------------------------------------
; READ_SWITCH1 : lit PD6, retourne 0 si appuyé, 1 sinon
; retour dans r0
; ----------------------------------------------------------
READ_SWITCH1
        LDR r0, =GPIO_PORTD_BASE + (SW1_PIN<<2)
        LDR r0, [r0]
        AND r0, r0, #SW1_PIN
        BX lr

; ----------------------------------------------------------
; READ_SWITCH2 : lit PD7, retourne 0 si appuyé, 1 sinon
; retour dans r0
; ----------------------------------------------------------
READ_SWITCH2
        LDR r0, =GPIO_PORTD_BASE + (SW2_PIN<<2)
        LDR r0, [r0]
        AND r0, r0, #SW2_PIN
        BX lr

        END
