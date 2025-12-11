    AREA |.text|, CODE, READONLY
    ENTRY
    EXPORT __main

    IMPORT INIT_LEDS
    IMPORT LED1_ON
    IMPORT LED1_OFF
    IMPORT LED2_ON
    IMPORT LED2_OFF

    IMPORT INIT_BUMPERS
    IMPORT READ_B1
    IMPORT READ_B2

SYSCTL_PERIPH_GPIO  EQU 0x400FE108

__main

    ; === ACTIVER horloge GPIOE + GPIOF ===
    LDR r0, =SYSCTL_PERIPH_GPIO
    MOV r1, #0x30   ; bit4=GPIOE, bit5=GPIOF
    STR r1, [r0]
    NOP
    NOP
    NOP

    BL INIT_LEDS
    BL INIT_BUMPERS

    ; === Allumer les 2 LEDs au départ ===
    BL LED1_ON
    BL LED2_ON

Main_Loop
    ; === Lire bumper droit ? LED1 ===
    BL READ_B1
    CMP r0, #0
    BEQ L1_OFF
    BL LED1_ON
    B  L1_DONE
L1_OFF
    BL LED1_OFF
L1_DONE

    ; === Lire bumper gauche ? LED2 ===
    BL READ_B2
    CMP r0, #0
    BEQ L2_OFF
    BL LED2_ON
    B  L2_DONE
L2_OFF
    BL LED2_OFF
L2_DONE

    B Main_Loop

    END
