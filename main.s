; ********************************************************
; main.s - Auto Tamponneuse Électrique
; ********************************************************
; Projet d'architecture - Evalbot
; - Switch 1: Avancer/Arrêt
; - Bumper droit: Recule, clignote LED2, tourne à gauche
; - Bumper gauche: Recule, clignote LED1, tourne à droite
; - Deux bumpers: Demi-tour
; - Switch 2: Affiche le nombre de collisions
; ********************************************************

		AREA    |.text|, CODE, READONLY
		ENTRY
		EXPORT	__main
	
		; Import Motor functions
		IMPORT	MOTEUR_INIT					; initialise les moteurs
		IMPORT	MOTEUR_DROIT_ON				; activer le moteur droit
		IMPORT  MOTEUR_DROIT_OFF			; déactiver le moteur droit
		IMPORT  MOTEUR_DROIT_AVANT			; moteur droit tourne vers l'avant
		IMPORT  MOTEUR_DROIT_ARRIERE		; moteur droit tourne vers l'arrière
		IMPORT	MOTEUR_GAUCHE_ON			; activer le moteur gauche
		IMPORT  MOTEUR_GAUCHE_OFF			; déactiver le moteur gauche
		IMPORT  MOTEUR_GAUCHE_AVANT			; moteur gauche tourne vers l'avant
		IMPORT  MOTEUR_GAUCHE_ARRIERE		; moteur gauche tourne vers l'arrière
			
		; Import Bumper functions
		IMPORT BUMPERS_INIT					; initialiser les bumpers
		IMPORT READ_BUMPER1					; lire l'état du bumper 1
		IMPORT READ_BUMPER2					; lire l'état du bumper 2
		IMPORT READ_BUMPERS					; lire l'état des deux bumpers
			
		; Import LED functions
		IMPORT LEDS_INIT					; initialisation des leds
		IMPORT LEDS_ON						; allumer les deux leds
		IMPORT LEDS_OFF						; éteindre les deux leds
		IMPORT LED5_ON						; allumer la led5 (LED1)
		IMPORT LED4_ON						; allumer la led4 (LED2)
		
		; Import Switch functions	
		IMPORT SWITCH_INIT					; initialiser les boutons switchs
		IMPORT READ_SWITCH1					; lire l'état du switch 1
		IMPORT READ_SWITCH2					; lire l'état du switch 2

; ********************************************************
; Variables globales (dans la RAM)
; ********************************************************
		AREA    |.data|, DATA, READWRITE
collision_count 	DCD 0		; Compteur de collisions

; ********************************************************
; Programme Principal
; ********************************************************
		AREA    |.text|, CODE, READONLY

__main
	; === Initialisation ===
	BL BUMPERS_INIT
	BL MOTEUR_INIT
	BL LEDS_INIT
	BL SWITCH_INIT
	
	; Initialiser le compteur de collisions
	LDR r0, =collision_count
	MOV r1, #0
	STR r1, [r0]
	
; ********************************************************
; ATTENTE_DEMARRAGE - Attendre switch 1 pour démarrer
; ********************************************************
ATTENTE_DEMARRAGE
	BL MOTEUR_GAUCHE_OFF
	BL MOTEUR_DROIT_OFF
	BL LEDS_ON						; LEDs allumées = en attente
	
ATTENTE_LOOP	
	; Vérifier switch 1 pour démarrer
	BL READ_SWITCH1
	CMP r5, #0x00
	BEQ DEMARRAGE
	
	; Vérifier switch 2 pour afficher les collisions
	BL READ_SWITCH2
	CMP r5, #0x00
	BEQ AFFICHER_COLLISIONS
	
	B ATTENTE_LOOP

; ********************************************************
; DEMARRAGE - Démarrer les moteurs
; ********************************************************
DEMARRAGE
	; Attendre relâchement du switch 1
	BL READ_SWITCH1
	CMP r5, #0x00
	BEQ DEMARRAGE
	
	; Démarrer les moteurs en avant
	BL MOTEUR_DROIT_ON
	BL MOTEUR_GAUCHE_ON	
	BL MOTEUR_DROIT_AVANT	   
	BL MOTEUR_GAUCHE_AVANT
	BL LEDS_OFF					; LEDs éteintes = en marche

; ********************************************************
; BOUCLE_PRINCIPALE - Robot en mouvement
; ********************************************************
BOUCLE_PRINCIPALE
	; Vérifier switch 1 pour arrêter
	BL READ_SWITCH1
	CMP r5, #0x00
	BEQ ARRET_DEMANDE
	
	; Vérifier bumper droit
	BL READ_BUMPER1
	CMP r5, #0x00
	BEQ COLLISION_DETECTEE_DROITE
		
	; Vérifier bumper gauche
	BL READ_BUMPER2
	CMP r5, #0x00
	BEQ COLLISION_DETECTEE_GAUCHE
	
	B BOUCLE_PRINCIPALE

; ********************************************************
; COLLISION_DETECTEE_DROITE - Bumper droit détecté, attendre ~1 seconde
; ********************************************************
COLLISION_DETECTEE_DROITE
	; Attendre environ 0.5 seconde pour vérifier si l'autre bumper s'active aussi
	LDR r3, =0x7FFFF			; Compteur pour ~0.5 seconde
ATTENTE_DOUBLE_DROITE
	BL READ_BUMPER2
	CMP r5, #0x00
	BEQ COLLISION_DOUBLE		; L'autre bumper aussi activé = collision double
	SUBS r3, r3, #1
	BNE ATTENTE_DOUBLE_DROITE
	
	; Toujours que le bumper droit après 0.5 seconde
	B COLLISION_DROITE

; ********************************************************
; COLLISION_DETECTEE_GAUCHE - Bumper gauche détecté, attendre ~1 seconde
; ********************************************************
COLLISION_DETECTEE_GAUCHE
	; Attendre environ 0.5 seconde pour vérifier si l'autre bumper s'active aussi
	LDR r3, =0x7FFFF			; Compteur pour ~0.5 seconde
ATTENTE_DOUBLE_GAUCHE
	BL READ_BUMPER1
	CMP r5, #0x00
	BEQ COLLISION_DOUBLE		; L'autre bumper aussi activé = collision double
	SUBS r3, r3, #1
	BNE ATTENTE_DOUBLE_GAUCHE
	
	; Toujours que le bumper gauche après 0.5 seconde
	B COLLISION_GAUCHE

; ********************************************************
; ARRET_DEMANDE - Arrêt demandé par switch 1
; ********************************************************
ARRET_DEMANDE
	; Attendre relâchement du switch 1
	BL READ_SWITCH1
	CMP r5, #0x00
	BEQ ARRET_DEMANDE
	
	; Retourner à l'attente
	B ATTENTE_DEMARRAGE

; ********************************************************
; COLLISION_DROITE - Bumper droit activé
; ********************************************************
COLLISION_DROITE
	; Incrémenter compteur
	LDR r0, =collision_count
	LDR r1, [r0]
	ADD r1, r1, #1
	STR r1, [r0]
	
	; 1. Recul léger
	BL LEGER_RECUL
	
	; 2. Tourner à gauche ET clignoter LED1 (5 fois)
	BL MOTEUR_DROIT_AVANT
	BL MOTEUR_GAUCHE_ARRIERE
	BL TOURNER_CLIGNOTER_LED1
	BL TOURNER_CLIGNOTER_LED1	; Double pour vraie rotation
	
	; Reprendre en avant
	BL MOTEUR_GAUCHE_AVANT
	B BOUCLE_PRINCIPALE

; ********************************************************
; COLLISION_GAUCHE - Bumper gauche activé
; ********************************************************
COLLISION_GAUCHE
	; Incrémenter compteur
	LDR r0, =collision_count
	LDR r1, [r0]
	ADD r1, r1, #1
	STR r1, [r0]
	
	; 1. Recul léger
	BL LEGER_RECUL
	
	; 2. Tourner à droite ET clignoter LED2 (5 fois)
	BL MOTEUR_DROIT_ARRIERE
	BL MOTEUR_GAUCHE_AVANT
	BL TOURNER_CLIGNOTER_LED2
	BL TOURNER_CLIGNOTER_LED2	; Double pour vraie rotation
	
	; Reprendre en avant
	BL MOTEUR_DROIT_AVANT
	B BOUCLE_PRINCIPALE

; ********************************************************
; COLLISION_DOUBLE - Les deux bumpers activés (demi-tour)
; ********************************************************
COLLISION_DOUBLE
	; Incrémenter compteur
	LDR r0, =collision_count
	LDR r1, [r0]
	ADD r1, r1, #1
	STR r1, [r0]
	
	; 1. Recul léger
	BL LEGER_RECUL
	
	; 2. Demi-tour ET clignoter les deux LEDs (5 fois)
	BL MOTEUR_DROIT_ARRIERE
	BL MOTEUR_GAUCHE_AVANT
	BL DEMI_TOUR_CLIGNOTER
	BL DEMI_TOUR_CLIGNOTER		; Double le temps
	BL DEMI_TOUR_CLIGNOTER		; Triple pour vrai demi-tour
	
	; Reprendre en avant
	BL MOTEUR_DROIT_AVANT
	BL LEDS_OFF
	B BOUCLE_PRINCIPALE

; ********************************************************
; AFFICHER_COLLISIONS - Affiche le nombre de collisions
; ********************************************************
AFFICHER_COLLISIONS
	; Attendre relâchement du switch 2
	BL READ_SWITCH2
	CMP r5, #0x00
	BEQ AFFICHER_COLLISIONS
	
	; Charger le compteur
	LDR r0, =collision_count
	LDR r4, [r0]
	
	; Si 0 collision, ne rien afficher
	CMP r4, #0
	BEQ ATTENTE_DEMARRAGE
	
BOUCLE_AFFICHAGE
	; Clignoter les LEDs r4 fois
	CMP r4, #0
	BEQ FIN_AFFICHAGE
	
	BL LEDS_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	
	SUBS r4, r4, #1
	B BOUCLE_AFFICHAGE

FIN_AFFICHAGE
	; Pause longue avant de retourner
	BL WAIT_ROTATION
	B ATTENTE_DEMARRAGE

; ********************************************************
; WAIT_LED - Timer court pour clignotement
; ********************************************************
WAIT_LED	
	PUSH {r1}
	LDR r1, =0xAFFFF 
WAIT_LED_LOOP	
	SUBS r1, #1
	BNE WAIT_LED_LOOP
	POP {r1}
	BX LR

; ********************************************************
; WAIT_ROTATION - Timer long pour rotation
; ********************************************************
WAIT_ROTATION
	PUSH {r1}
	LDR r1, =0xAFFFFF
WAIT_ROTATION_LOOP
	SUBS r1, #1
	BNE WAIT_ROTATION_LOOP
	POP {r1}
	BX LR

; ********************************************************
; CLIGNOTER_LED1 - Fait clignoter LED1 trois fois
; ********************************************************
CLIGNOTER_LED1
	PUSH {LR}
	
	MOV r2, #5
BLINK_LED1_LOOP
	BL LED5_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	SUBS r2, r2, #1
	BNE BLINK_LED1_LOOP
	
	POP {LR}
	BX LR

; ********************************************************
; CLIGNOTER_LED2 - Fait clignoter LED2 trois fois
; ********************************************************
CLIGNOTER_LED2
	PUSH {LR}
	
	MOV r2, #5
BLINK_LED2_LOOP
	BL LED4_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	SUBS r2, r2, #1
	BNE BLINK_LED2_LOOP
	
	POP {LR}
	BX LR

; ********************************************************
; DEMI_TOUR_CLIGNOTER - Clignote les deux LEDs 5 fois pendant demi-tour
; ********************************************************
DEMI_TOUR_CLIGNOTER
	PUSH {LR}
	
	MOV r2, #5
DEMI_TOUR_BLINK_LOOP
	BL LEDS_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	SUBS r2, r2, #1
	BNE DEMI_TOUR_BLINK_LOOP
	
	POP {LR}
	BX LR

; ********************************************************
; TOURNER_CLIGNOTER_LED1 - Clignote LED1 5 fois pendant rotation
; ********************************************************
TOURNER_CLIGNOTER_LED1
	PUSH {LR}
	
	MOV r2, #5
TOURNER_BLINK_LED1_LOOP
	BL LED5_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	SUBS r2, r2, #1
	BNE TOURNER_BLINK_LED1_LOOP
	
	POP {LR}
	BX LR

; ********************************************************
; TOURNER_CLIGNOTER_LED2 - Clignote LED2 5 fois pendant rotation
; ********************************************************
TOURNER_CLIGNOTER_LED2
	PUSH {LR}
	
	MOV r2, #5
TOURNER_BLINK_LED2_LOOP
	BL LED4_ON
	BL WAIT_LED
	BL LEDS_OFF
	BL WAIT_LED
	SUBS r2, r2, #1
	BNE TOURNER_BLINK_LED2_LOOP
	
	POP {LR}
	BX LR

; ********************************************************
; LEGER_RECUL - Effectue un léger recul
; ********************************************************
LEGER_RECUL
	PUSH {LR}
	
	BL LEDS_ON
	BL MOTEUR_DROIT_ARRIERE
	BL MOTEUR_GAUCHE_ARRIERE
	BL WAIT_ROTATION
	BL LEDS_OFF
	
	POP {LR}
	BX LR

; Fin du programme
	NOP
	NOP
	END