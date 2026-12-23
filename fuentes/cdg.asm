; =====================================================================
;  CABEZA DE GUERRA - Atari 2600
;  (c) 2026 Tony C. Ware
;  ROM 16K F6, NTSC (262 lineas).
;    Banco 0: titulo, interludios y fin de partida
;    Banco 1: fase 1 (bandas)
;    Banco 2: fases 2 y 3 (vuelo libre)
;    Banco 3: enemigos de las fases 2 y 3
;    $FC00-$FFFF de cada banco: codigo comun identico
;  Ensamblar: dasm cdg.asm -f3 -ocdg.bin
; =====================================================================

        processor 6502
        include "vcs.h"
        include "macro.h"

NBANDS      = 6
ROWS        = 12
SCOREX      = 55

; ---------------------------------------------------------------------
;  RAM global ($80-$A3)
; ---------------------------------------------------------------------
        SEG.U globals
        ORG $80
frame       ds 1
phase       ds 1    ; 0 titulo, 1-3 fases, $81-$83 interludio, $FF fin
loop        ds 1    ; vuelta (dificultad)
score       ds 3
lives       ds 1
alert       ds 1    ; 1 = la fase siguiente empieza en alerta
mecha       ds 1    ; 0..20 bloques de la barra
mechaSub    ds 1
deathT      ds 1    ; animacion de muerte / invulnerabilidad
endT        ds 1    ; pausa de fin de fase
firePrev    ds 1
temp        ds 1
temp2       ds 1
lcnt        ds 1
sp          ds 12   ; punteros de las 6 columnas de 48 px
sndT        ds 2
sndF        ds 2
sndI        ds 2
tmr         ds 1    ; temporizador de pantallas / destello
nextPh      ds 1    ; fase pendiente tras la pausa
GLOBALS_END
OVL         = GLOBALS_END
        ECHO "RAM global:", (GLOBALS_END-$80)d, "bytes"

; ---------------------------------------------------------------------
;  RAM de la fase 1 (superpuesta)
; ---------------------------------------------------------------------
        SEG.U ovl1
        ORG OVL
band        ds 1
nbcol       ds 1
gp0         ds 2
cp0         ds 2
gp1         ds 2
cp1         ds 2
m0ptr       ds 2
m1ptr       ds 2
tg1         ds 1
tc0         ds 1
tc1         ds 1
bx0         ds NBANDS
bx1         ds NBANDS
lo0         ds NBANDS
lo1         ds NBANDS
msk0        ds NBANDS
ovc         ds 1    ; color de fondo forzado (destello / verguenza)
m0cur       ds 1
m1cur       ds 1
txf         ds 1
vx          ds 1
shotOn      ds 1
shotBand    ds 1
shotRow     ds 1
shotDir     ds 1
shotX       ds 1
shotDX      ds 1
cshOn       ds 1
cshBand     ds 1
cshRow      ds 1
cshX        ds 1
mouthT      ds 1
rkStep      ds 1
rkProg      ds 1
rkFirst     ds 1
shameT      ds 1
capSt       ds 1
capDir      ds 1
allyAct     ds 1
allyT       ds 1
OVL1_END
        IF OVL1_END > $F0
          ECHO "ERROR: la RAM de la fase 1 invade la pila"
          ERR
        ENDIF
        ECHO "RAM fase 1:", (OVL1_END-$80)d, "bytes"

; ---------------------------------------------------------------------
;  RAM de las fases 2 y 3 (superpuesta)
; ---------------------------------------------------------------------
        SEG.U ovl2
        ORG OVL
fband       ds 1
bcol        ds 2    ; puntero de colores de banda
fgp1        ds 2
fcp1        ds 2
p0g         ds 2
p0c         ds 2
tg0         ds 1
ftc0        ds 1
ftg1        ds 1
ftc1        ds 1
rowc        ds 1
p0end       ds 1
bptr        ds 2
fm0ptr      ds 2
fm1ptr      ds 2
bcur        ds 1
fm0cur      ds 1
fm1cur      ds 1
bBand       ds 1
m0Band      ds 1
m1Band      ds 1
fbx1        ds NBANDS
flo1        ds NBANDS
fnus1       ds NBANDS
tx          ds 1
ftxf        ds 1
ty          ds 1    ; fila superior de TUERCA (2..72)
tyf         ds 1
fvx         ds 1
fvy         ds 1
bOn         ds 1
bx          ds 1
by          ds 1
bdx         ds 1
bdy         ds 1
em0On       ds 1    ; disparo enemigo M0
em0x        ds 1
em0y        ds 1
em0dx       ds 1
em1On       ds 1    ; disparo enemigo M1
em1x        ds 1
em1y        ds 1
eBand       ds 1    ; Capataz / CONTRATUERCA
ex          ds 1
eStun       ds 1
eHop        ds 1
eHP         ds 1
eT          ds 1
eFlash      ds 1
gMask       ds 1    ; piezas de la ojiva / torretas vivas
gx          ds 1
pool        ds 1
mdir        ds 1
OVL2_END
        IF OVL2_END > $F0
          ECHO "ERROR: la RAM de las fases 2-3 invade la pila"
          ERR
        ENDIF
        ECHO "RAM fases 2-3:", (OVL2_END-$80)d, "bytes"

; =====================================================================
;  BANCO 0: titulo y textos
; =====================================================================
        SEG bank0
        ORG $0000
        RORG $F000
BANKBASE SET $0000
        include "bank0.asm"
        ECHO "Libre en banco 0:", ($FC00 - *)d, "bytes"
        ORG $0C00
        RORG $FC00
        include "common.asm"
        ECHO "Comun:", (COMMON_END - $FC00)d, "bytes"

; =====================================================================
;  BANCO 1: fase 1
; =====================================================================
        SEG bank1
        ORG $1000
        RORG $F000
BANKBASE SET $1000
        include "phase1.asm"
        ECHO "Libre en banco 1:", ($FC00 - *)d, "bytes"
        ORG $1C00
        RORG $FC00
        include "common.asm"

; =====================================================================
;  BANCO 2: fases 2 y 3
; =====================================================================
        SEG bank2
        ORG $2000
        RORG $F000
BANKBASE SET $2000
        include "bank2.asm"
        ECHO "Libre en banco 2:", ($FC00 - *)d, "bytes"
        ORG $2C00
        RORG $FC00
        include "common.asm"

; =====================================================================
;  BANCO 3: enemigos de las fases 2 y 3
; =====================================================================
        SEG bank3
        ORG $3000
        RORG $F000
BANKBASE SET $3000
        include "bank3.asm"
        ECHO "Libre en banco 3:", ($FC00 - *)d, "bytes"
        ORG $3C00
        RORG $FC00
        include "common.asm"
