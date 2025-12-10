;; Exercice 2 : LEDs allumées, un bumper éteint sa LED correspondante
        AREA    |.text|, CODE, READONLY
        ENTRY
        EXPORT  __main

SYSCTL_PERIPH_GPIOF EQU 0x400FE108
GPIO_PORTF_BASE     EQU 0x40025000
GPIO_PORTE_BASE     EQU 0x40024000
GPIO_O_DIR          EQU 0x00000400
GPIO_O_DR2R         EQU 0x00000500
GPIO_O_DEN          EQU 0x0000051C
GPIO_O_PUR          EQU 0x00000510

PIN4                EQU 0x10  ; LED1
PIN5                EQU 0x20  ; LED2
LEDS                EQU PIN4+PIN5

BUMPER_R_PIN        EQU 0x01  ; PE0
BUMPER_L_PIN        EQU 0x02  ; PE1
BUMPERS             EQU BUMPER_R_PIN + BUMPER_L_PIN

__main
        ; ===== Activer horloge GPIO F & E =====
        LDR r0, =SYSCTL_PERIPH_GPIOF
        MOV r1, #0x30       ; GPIO E + F
        STR r1, [r0]
        NOP
        NOP
        NOP

        ; ===== Config LEDs PF4 & PF5 =====
        LDR r6, =GPIO_PORTF_BASE+GPIO_O_DIR
        LDR r0, =LEDS
        STR r0, [r6]

        LDR r6, =GPIO_PORTF_BASE+GPIO_O_DEN
        LDR r0, =LEDS
        STR r0, [r6]

        LDR r6, =GPIO_PORTF_BASE+GPIO_O_DR2R
        LDR r0, =LEDS
        STR r0, [r6]

        ; ===== LEDs allumées par défaut =====
        LDR r6, =GPIO_PORTF_BASE + (PIN4 << 2)
        MOV r2, #PIN4
        STR r2, [r6]

        LDR r6, =GPIO_PORTF_BASE + (PIN5 << 2)
        MOV r3, #PIN5
        STR r3, [r6]

        ; ===== Config bumpers PE0 & PE1 =====
        LDR r6, =GPIO_PORTE_BASE+GPIO_O_DEN
        MOV r0, #BUMPERS
        STR r0, [r6]

        LDR r6, =GPIO_PORTE_BASE+GPIO_O_PUR
        MOV r0, #BUMPERS
        STR r0, [r6]

        ; ===== Adresse masquée pour lecture bumpers =====
        LDR r4, =GPIO_PORTE_BASE + (BUMPERS<<2)

Loop
        ; Lire état des bumpers
        LDR r5, [r4]
        AND r5, r5, #BUMPERS

                ; ===== LED1 (PF4 contrôlée par bumper R) =====
        LDR r6, =GPIO_PORTF_BASE + (PIN4 << 2)
        TST r5, #BUMPER_R_PIN      ; PE0 ? LED1
        BEQ LED1_OFF
        MOV r2, #PIN4
        STR r2, [r6]
        B LED1_DONE
LED1_OFF
        MOV r2, #0
        STR r2, [r6]
LED1_DONE

        ; ===== LED2 (PF5 contrôlée par bumper L) =====
        LDR r6, =GPIO_PORTF_BASE + (PIN5 << 2)
        TST r5, #BUMPER_L_PIN      ; PE1 ? LED2
        BEQ LED2_OFF
        MOV r3, #PIN5
        STR r3, [r6]
        B LED2_DONE
LED2_OFF
        MOV r3, #0
        STR r3, [r6]
LED2_DONE

        B Loop
        END