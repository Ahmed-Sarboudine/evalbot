# Evalbot — Auto Tamponneuse Électrique

Projet d'architecture des ordinateurs (E3 ESIEE) — robot autonome programmé entièrement en **assembleur ARM Cortex-M3** sur la carte **Texas Instruments Evalbot (LM3S9B92)**.

## Fonctionnement

Le robot se comporte comme une auto tamponneuse : il avance tout droit et réagit aux collisions détectées par ses bumpers.

| Événement | Comportement |
|---|---|
| Switch 1 appuyé (arrêt) | Moteurs OFF, LEDs allumées (en attente) |
| Switch 1 appuyé (départ) | Moteurs ON, LEDs éteintes, avance tout droit |
| Bumper droit | Recule → tourne à gauche → clignote LED1 |
| Bumper gauche | Recule → tourne à droite → clignote LED2 |
| Les deux bumpers | Recule → demi-tour → clignote les deux LEDs |
| Switch 2 (à l'arrêt) | Clignote les LEDs N fois = nombre de collisions |

## Structure du projet

| Fichier | Rôle |
|---|---|
| [main.s](main.s) | Programme principal, logique du robot |
| [motor.s](motor.s) | Pilotage des deux moteurs par PWM (Port D / Port H) |
| [led.s](led.s) | Contrôle des LEDs sur le Port F (broches 4 et 5) |
| [switch.s](switch.s) | Lecture des switchs sur le Port D (broches 6 et 7) |
| [bumper.s](bumper.s) | Lecture des bumpers sur le Port E (broches 0 et 1) |

## Matériel

- **Microcontrôleur** : LM3S9B92 (ARM Cortex-M3, Texas Instruments)
- **Pont en H** : DRV8801RT (pilotage moteurs par PWM)
- **IDE** : Keil µVision

## Brochage

| Signal | Port | Broche |
|---|---|---|
| PWM moteur droit | PD0 | PWM0 |
| Direction moteur droit | PD1 | GPIO |
| Slow Decay | PD2 | GPIO |
| Enable 12V | PD5 | GPIO |
| PWM moteur gauche | PH0 | PWM2 |
| Direction moteur gauche | PH1 | GPIO |
| LED1 | PF5 | GPIO |
| LED2 | PF4 | GPIO |
| Switch 1 | PD6 | GPIO |
| Switch 2 | PD7 | GPIO |
| Bumper droit | PE0 | GPIO |
| Bumper gauche | PE1 | GPIO |
