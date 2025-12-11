    AREA |.text|, CODE, READONLY
    EXPORT INIT_BUMPERS
    EXPORT READ_B1
    EXPORT READ_B2

GPIO_PORTE_BASE     EQU 0x40024000
GPIO_O_DEN          EQU 0x0000051C
GPIO_O_PUR          EQU 0x00000510

BUMPER_R_PIN        EQU 0x01      ; PE0
BUMPER_L_PIN        EQU 0x02      ; PE1
BUMPERS             EQU 0x03       ; 0b00000011

; =====================================================================
; INIT_BUMPERS — Configure E0-E1 en entrée digitale + Pull-up
; =====================================================================
INIT_BUMPERS
    ; Digital enable
    LDR r0, =GPIO_PORTE_BASE + GPIO_O_DEN
    MOV r1, #BUMPERS
    STR r1, [r0]

    ; Pull-up activés
    LDR r0, =GPIO_PORTE_BASE + GPIO_O_PUR
    MOV r1, #BUMPERS
    STR r1, [r0]

    BX lr

; =====================================================================
; READ_B1 — lit bumper droit (PE0)
; Retour:
;   r0 = 0 ? APPUYÉ
;   r0 = 1 ? RELÂCHÉ
; =====================================================================
READ_B1
    LDR r1, =GPIO_PORTE_BASE + (BUMPERS<<2)
    LDR r0, [r1]
    AND r0, r0, #BUMPER_R_PIN
    BX lr

; =====================================================================
; READ_B2 — lit bumper gauche (PE1)
; Retour:
;   r0 = 0 ? APPUYÉ
;   r0 = 1 ? RELÂCHÉ
; =====================================================================
READ_B2
    LDR r1, =GPIO_PORTE_BASE + (BUMPERS<<2)
    LDR r0, [r1]
    AND r0, r0, #BUMPER_L_PIN
    BX lr

    END
