; =====================================================================
;  BANCO 1: FASE 1 (bandas)
;  TUERCA en la banda central dispara arriba, abajo y en diagonal.
; =====================================================================
TBAND       = 3
CBAND       = 0
TX_MIN      = 18
TX_MAX      = 128
DELIVER_X   = 144
BLOCKS_PER  = 3

T_TUERCA    = 0
T_CAP       = 1
T_BUILD     = 2
T_ALLY      = 3
T_BONUS     = 4                 ; carita rosa de bonus (estatica)
T_BLANK     = 5

COL_SCAFF   = $08
COL_ROCKET  = $0E
COL_NOSE    = $44

; ---------------------------------------------------------------------
;  Entrada al banco 1: empieza la fase 1
; ---------------------------------------------------------------------
Bank1Entry
        VERTICAL_SYNC
        lda #43
        sta TIM64T
        ldx #OVL
        lda #0
.clr    sta 0,x
        inx
        cpx #$F0
        bne .clr
        ldx #$FF
        txs
        ldx #NBANDS-1
.ini    lda InitX0,x
        sta bx0,x
        lda InitX1,x
        sta bx1,x
        lda InitMsk,x
        sta msk0,x
        dex
        bpl .ini
        lda #2
        sta rkStep
        lda #200
        sta allyT
        lda #NBANDS
        sta cshBand
        sta shotBand
        lda #>SpriteGfx
        sta gp0+1
        sta gp1+1
        lda #>SpriteCol
        sta cp0+1
        sta cp1+1
        lda #>ShotTab
        sta m0ptr+1
        sta m1ptr+1
        lda #20
        sta mecha
        lda #0
        sta mechaSub
        sta deathT
        sta endT
        lda #1
        sta phase
        jmp P1MainV

; =====================================================================
P1Main
        VERTICAL_SYNC
        lda #43
        sta TIM64T
P1MainV inc frame
        lda deathT
        ora endT
        bne .noin
        jsr ReadInput
.noin   jsr SetupFrame
        lda #0
        sta band
.vbwait lda INTIM
        bne .vbwait
        sta WSYNC
        sta VBLANK              ; A = 0
        jmp S0body

; =====================================================================
;  Kernel por bandas: 4 lineas negras + 25 de banda
; =====================================================================
S0      sta WSYNC
S0body  lda #0
        sta COLUBK
        sta GRP0
        sta GRP1
        sta ENABL
        sta ENAM1
        ldy band
        lda BandNus0,y
        sta NUSIZ0
        lda #$10
        sta NUSIZ1
        cpy rkFirst             ; columnas: andamio, punta o cohete
        bcc .scf
        bne .rok
        lda #COL_NOSE
        bne .cpf
.rok    lda #COL_ROCKET
        bne .cpf
.scf    lda #COL_SCAFF
.cpf    sta COLUPF
        ldx bx1,y
        lda bx0,y
        sec
; ---- S1: P0. Tras el bucle el acarreo queda a 1 (ver S2).
        sta WSYNC
        nop
.d0     sbc #15
        bcs .d0
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0
        sta RESP0
; ---- S2: P1. El acarreo ya esta a 1: los 4 ASL sacan bits del nibble alto
;      ($F), asi que TXA basta y RESP1 termina como mucho en el ciclo 72.
        sta WSYNC
        txa
.d1     sbc #15
        bcs .d1
        eor #7
        asl
        asl
        asl
        asl
        sta HMP1
        sta RESP1
; ---- S3: HMOVE y punteros de la banda
        sta WSYNC
        sta HMOVE
        ldy band
        lda lo0,y
        sta gp0
        sta cp0
        lda lo1,y
        sta gp1
        sta cp1
        lda #<ZeroTab
        cpy shotBand
        bne .z0
        lda m0cur
.z0     sta m0ptr
        lda #<ZeroTab
        cpy cshBand
        bne .z1
        lda m1cur
.z1     sta m1ptr
        lda BandCol,y
        ldx ovc
        beq .nsh
        txa
.nsh    sta nbcol
        sta HMCLR
; ---- Linea de preparacion de la banda
        sta WSYNC
        lda nbcol
        sta COLUBK
        ldy #ROWS-1
        lda (gp0),y
        tax
        lda (gp1),y
        sta tg1
        lda (cp0),y
        sta tc0
        lda (cp1),y
        sta tc1
; ---- Filas de 2 lineas
RowA    sta WSYNC
        stx GRP0
        lda tg1
        sta GRP1
        lda tc0
        sta COLUP0
        lda tc1
        sta COLUP1
        lda (m0ptr),y
        sta ENABL
        lda (m1ptr),y
        sta ENAM1
        dey
RowB    sta WSYNC
        tya
        bmi BandEnd
        lda (gp0),y
        tax
        lda (gp1),y
        sta tg1
        lda (cp0),y
        sta tc0
        lda (cp1),y
        sta tc1
        jmp RowA
BandEnd inc band
        lda band
        cmp #NBANDS
        beq .hud
        jmp S0
.hud    jsr Hud
        jmp P1Over

; =====================================================================
;  Overscan: 30 lineas
; =====================================================================
P1Over  sta WSYNC
        lda #2
        sta VBLANK
        lda #36
        sta TIM64T
        lda deathT
        ora endT
        bne .frz
        jsr Collisions
        jsr MoveBands
        jsr Capataz
.frz    jsr P1Rules
        jsr SoundTick
        lda phase
        cmp #1
        bne .trans
.oswait lda INTIM
        bne .oswait
        jmp P1Main
.trans  lda INTIM               ; cambio de banco: sale una unidad antes para
        cmp #2                  ; compensar el salto (262 lineas tambien aqui)
        bcs .trans
        jmp ToBank0

; ---------------------------------------------------------------------
;  Reglas: mecha, muerte, fin de fase
; ---------------------------------------------------------------------
P1Rules SUBROUTINE
        lda endT
        beq .nend
        dec endT
        bne .r
        lda #$82                ; interludio de la fase 2
        sta phase
.r      rts
.nend   lda deathT
        beq .alive
        dec deathT
        bne .r
        dec lives
        bne .resp
        lda #$FF                ; fin de partida
        sta phase
        rts
.resp   lda #0
        sta shotOn
        sta cshOn
        lda #NBANDS
        sta cshBand
        sta shotBand
        rts
.alive  ; cohete completo: fase 2 en alerta
        lda rkStep
        cmp #NBANDS
        bcc .mch
        lda #1
        sta alert
        bne .finish
.mch    inc mechaSub
        ldx loop
        cpx #3
        bcc .lp
        ldx #3
.lp     lda mechaSub
        cmp MechaRate1,x
        bcc .alarm
        lda #0
        sta mechaSub
        dec mecha
        bne .alarm
        lda #0                  ; mecha agotada sin cohete: fase 2 tranquila
        sta alert
.finish lda #120
        sta endT
        lda #0
        sta shotOn
        sta cshOn
        lda #NBANDS
        sta cshBand
        sta shotBand
        lda #SFX_JINGLE
        ldx #1
        jmp SfxPlay
.alarm  lda mecha
        cmp #4
        bcs .r2
        lda frame
        and #31
        bne .r2
        lda #SFX_ALARM
        ldx #1
        jmp SfxPlay
.r2     rts

MechaRate1 .byte 135, 120, 105, 90

; P1Die: el rayo del Capataz alcanza a TUERCA
P1Die   SUBROUTINE
        lda #90
        sta deathT
        lda #$90                ; destello largo
        sta tmr
        lda #SFX_RUMBLE
        ldx #0
        jsr SfxPlay
        lda #SFX_DEATH
        ldx #1
        jmp SfxPlay

; BoomLo: A = msk0 de un obrero abatido ($A0..$B7) -> grafico de explosion
BoomLo  sec
        sbc #$A0
; BoomIdx: A = frames desde la explosion (0..23) -> byte bajo del grafico
BoomIdx lsr
        lsr
        lsr
        tay
        lda BoomTab,y
        rts
BoomTab .byte <BoomGfx1, <BoomGfx2, <BoomGfx3

SndHit  SUBROUTINE
        txa
        pha
        lda #$88                ; destello corto
        sta tmr
        lda #SFX_BOOM
        ldx #1
        jsr SfxPlay
        pla
        tax
        rts

ReadInput SUBROUTINE
        lda SWCHA
        sta temp
        and #$80
        bne .nr
        lda vx
        clc
        adc #3
        bmi .sx
        cmp #25
        bcc .sx
        lda #24
.sx     sta vx
        jmp .apply
.nr     lda temp
        and #$40
        bne .fx
        lda vx
        sec
        sbc #3
        bpl .sx
        cmp #-24
        bcs .sx
        lda #-24
        bne .sx
.fx     lda vx
        beq .apply
        bmi .fxn
        sec
        sbc #2
        bpl .sx
        lda #0
        beq .sx
.fxn    clc
        adc #2
        bmi .sx
        lda #0
        beq .sx
.apply  lda vx
        bmi .neg
        clc
        adc txf
.pl     cmp #16
        bcc .done
        sbc #16
        inc bx0+TBAND
        jmp .pl
.neg    clc
        adc txf
.mi     bpl .done
        dec bx0+TBAND
        clc
        adc #16                 ; deja N segun A
        jmp .mi
.done   sta txf
        lda bx0+TBAND
        cmp #TX_MIN
        bcs .x1
        lda #TX_MIN
        sta bx0+TBAND
        lda #0
        sta vx
        beq .x2
.x1     cmp #TX_MAX+1
        bcc .x2
        lda #TX_MAX
        sta bx0+TBAND
        lda #0
        sta vx
.x2
        ; ----- disparo
        lda INPT4
        and #$80
        eor #$80
        tax
        eor firePrev
        and #$80
        beq .nof
        txa
        beq .nof
        lda shotOn
        bne .nof
        lda deathT
        bne .nof
        lda #1
        sta shotOn
        lda #10
        sta mouthT
        lda #SFX_SHOT
        ldx #0
        jsr SfxPlay
        lda INPT4               ; X se ha usado: recuperar el estado de FIRE
        and #$80
        eor #$80
        tax
        lda bx0+TBAND
        clc
        adc #SHOT_OFS
        sta shotX
        ldy #0                  ; componente horizontal
        lda temp
        and #$80
        bne .nrx
        ldy #DIAG_DX
.nrx    lda temp
        and #$40
        bne .nlx
        ldy #-DIAG_DX
.nlx    sty shotDX
        lda temp
        and #$20
        bne .up
        lda #1
        sta shotDir
        lda #TBAND+1
        sta shotBand
        lda #ROWS-3
        sta shotRow
        bne .nof
.up     lda #0
        sta shotDir
        lda #TBAND-1
        sta shotBand
        lda #0
        sta shotRow
.nof    stx firePrev
        ; ----- mover el rayo
        lda shotOn
        beq .ns
        lda shotX               ; avance horizontal (diagonales)
        clc
        adc shotDX
        cmp #SHOT_XMIN
        bcc .off
        cmp #SHOT_XMAX+1
        bcs .off
        sta shotX
        lda shotDir
        bne .dn
        lda shotRow
        clc
        adc #2
        cmp #ROWS
        bcc .st
        dec shotBand
        bmi .off
        lda #0
        beq .st
.dn     lda shotRow
        sec
        sbc #2
        bpl .st
        inc shotBand
        lda shotBand
        cmp #NBANDS
        bcs .off
        lda #ROWS-3
.st     sta shotRow
        jmp .ns
.off    lda #0
        sta shotOn
.ns     lda mouthT
        beq .r
        dec mouthT
.r      lda shameT
        beq .r2
        dec shameT
.r2     rts

; Desfase entre la x de P0 (TUERCA, doble ancho) y la del misil, medido en Stella
SHOT_OFS  = 3
REL_ADJ   = 4
DIAG_DX   = 3
SHOT_XMIN = 16
SHOT_XMAX = 142

; =====================================================================
;  Bandas: obreros, moscas y aliados
; =====================================================================
MoveBands SUBROUTINE
        ; Obreros (P0): msk0 = 1 llevando carga hacia el cohete, $41 volviendo
        ; sin carga, $80-$FF abatido (otro le sustituye al llegar a 0).
        ldx #NBANDS-1
.b      lda BandType0,x
        cmp #T_BUILD
        bne .p1
        lda msk0,x
        bmi .dead
        and #$40
        bne .ret
        lda frame               ; ida con carga
        and BandSpd0,x
        bne .p1
        inc bx0,x
        lda bx0,x
        cmp #DELIVER_X-6
        bcc .p1
        jsr Deliver1            ; deja la carga y se da la vuelta
        lda #$41
        sta msk0,x
        bne .p1
.ret    dec bx0,x               ; vuelta sin carga, mas deprisa
        lda bx0,x
        cmp #4
        bcs .p1
        lda #1                  ; recoge mas carga
        sta msk0,x
        bne .p1
.dead   inc msk0,x              ; abatido: msk0 >= $80 cuenta hasta 0
        bne .p1
        lda #0
        sta bx0,x
        lda #1
        sta msk0,x
        ; ---- objeto P1
.p1     cpx #TBAND
        beq .next
        cpx #CBAND
        beq .next
        lda frame
        and BandSpd1,x
        bne .next
        lda BandType1,x
        cmp #T_ALLY
        bne .next               ; la carita de bonus no se mueve
        lda AllyBit,x
        and allyAct
        beq .next
        inc bx1,x
        lda bx1,x
        cmp #160
        bcc .c1
        lda #0
        sta bx1,x
.c1     cmp #DELIVER_X
        bne .next
        lda AllyBit,x           ; aliado: baja un bloque y se va
        eor #$FF
        and allyAct
        sta allyAct
        lda rkStep
        beq .next
        dec rkStep
        txa
        pha
        lda #SFX_DOWN
        ldx #1
        jsr SfxPlay
        pla
        tax
        jmp .next
.next   dex
        bmi .done
        jmp .b
.done
        ; ---- carita de bonus: sale a ratos en la banda 2 o la 5
        lda frame
        bne .bs
        lda allyAct             ; se va
        and #$12
        sta allyAct
        jmp .al
.bs     cmp #$80
        bne .al
        lda bx0+1               ; moneda: no siempre sale
        and #2
        beq .al
        lda bx0+2
        and #1
        tay
        lda BonusBit,y
        ora allyAct
        sta allyAct
        ldx BonusBand,y
        lda bx0+4
        and #63
        clc
        adc #40
        sta bx1,x
        ; ---- aparicion de aliados
.al     lda allyAct
        and #$12
        bne .rts
        dec allyT
        bne .rts
        lda frame
        and #1
        tay
        lda AllySpawn,y
        sta allyAct
        lda #0
        sta bx1+1
        sta bx1+4
        lda frame
        ora #$80
        sta allyT
.rts    rts

; Deliver1: una pieza mas para el cohete
Deliver1 SUBROUTINE
        inc rkProg
        lda rkProg
        cmp #BLOCKS_PER
        bcc .r
        lda #0
        sta rkProg
        lda rkStep
        cmp #NBANDS
        bcs .r
        inc rkStep
        txa
        pha
        lda #SFX_UP
        ldx #1
        jsr SfxPlay
        pla
        tax
.r      rts

; =====================================================================
;  Capataz: patrulla arriba y dispara hacia abajo
; =====================================================================
Capataz SUBROUTINE
        ; cshOn: 0 = libre, $80+n = apuntando (n frames de aviso), 1 = rayo en vuelo
        lda capSt
        beq .alive
        dec capSt
        lda cshOn               ; tumbado mientras apuntaba: cancela el disparo
        bpl .shot
        lda #0
        sta cshOn
        beq .shot
.alive  lda cshOn
        bpl .walk
        dec cshOn               ; aviso: quieto y parpadeando
        lda cshOn
        cmp #$80
        beq .rel
        rts
.rel    lda #1                  ; fin del aviso: suelta el rayo
        sta cshOn
        lda bx1+CBAND
        clc
        adc #CSH_OFS
        sta cshX
        lda #CBAND+1
        sta cshBand
        lda #ROWS-3
        sta cshRow
        lda #SFX_EFIRE
        ldx #1
        jmp SfxPlay
.walk   lda capDir
        bne .cl
        inc bx1+CBAND
        lda bx1+CBAND
        cmp #TX_MAX
        bcc .fire
        lda #1
        sta capDir
        bne .fire
.cl     dec bx1+CBAND
        lda bx1+CBAND
        cmp #TX_MIN+1
        bcs .fire
        lda #0
        sta capDir
        ; empieza a apuntar si TUERCA esta debajo
.fire   lda cshOn
        bne .shot
        lda frame
        ldx loop
        bne .fast
        and #$7F                ; primera vuelta: uno cada ~2 s, sin apuntar:
        bne .shot               ; suelta el rayo donde le pille
        lda #$80+CAP_AIM0
        sta cshOn
        rts
.fast   and #$1F
        bne .shot
        lda bx1+CBAND
        sec
        sbc bx0+TBAND
        bcs .pos
        eor #$FF
        adc #1
.pos    cmp #24
        bcs .shot
        lda #$80+CAP_AIM
        sta cshOn
        rts
        ; ---- mover el rayo del Capataz (1 fila por frame)
.shot   lda cshOn
        cmp #1
        bne .r
        lda loop                ; primera vuelta: el rayo cae a media velocidad
        bne .sp
        lda frame
        lsr
        bcc .r
.sp     lda cshRow
        sec
        sbc #1
        bpl .st
        inc cshBand
        lda cshBand
        cmp #TBAND+1
        bcs .off
        lda #ROWS-3
.st     sta cshRow
.r      rts
.off    lda #0
        sta cshOn
        lda #NBANDS
        sta cshBand
        rts

CAP_AIM = 24                    ; frames de aviso antes de disparar
CAP_AIM0 = 32                   ; aviso mas largo en la primera vuelta
CSH_OFS = $FF
CAP_BACK = 75                   ; el Capataz vuelve tras un instante

; =====================================================================
;  Preparacion del frame (VBLANK)
; =====================================================================
SetupFrame SUBROUTINE
        ; color de fondo forzado: destello de explosion o verguenza
        ldx #0
        lda tmr
        beq .nf
        dec tmr
        and #$7F
        bne .fl1
        stx tmr
        beq .nf
.fl1    lda frame
        and #2
        beq .f2
        ldx #$0E
        .byte $2C
.f2     ldx #$2C
        bne .ov
.nf     lda shameT
        beq .ov
        ldx #$36
.ov     stx ovc
        lda #NBANDS
        sec
        sbc rkStep
        sta rkFirst             ; primera banda con cohete
        lda shotX
        ldx #4
        jsr PosObject           ; bola: rayo de TUERCA
        lda cshX
        ldx #3
        jsr PosObject           ; M1: rayo del Capataz
        sta WSYNC
        sta HMOVE
        lda #$F0
        sta PF0                 ; columnas laterales
        lda #$15
        sta CTRLPF              ; reflejado, playfield delante, bola de 2 px
        lda #0
        sta PF1
        sta PF2
        sta CXCLR
        sta HMCLR
        ; ---- graficos, tamanos y columnas de cada banda
        ldx #NBANDS-1
.g      lda BandType0,x
        jsr TypeLo
        ldy msk0,x
        bpl .vis
        tya                     ; abatido: explosion los primeros 24 frames
        sec
        sbc #$A0
        cmp #24
        lda #<BlankGfx
        bcs .vis2
        lda msk0,x
        jsr BoomLo
        jmp .vis2
.vis    cpy #$41
        bne .vis2
        lda frame               ; vuelve sin carga
        and #8
        beq .ea
        lda #<EmptyGfxB
        .byte $2C
.ea     lda #<EmptyGfxA
.vis2   sta lo0,x
        lda BandType1,x
        jsr TypeLo
        sta lo1,x
        dex
        bpl .g
        ; ---- aliados inactivos: invisibles
        lda allyAct
        and #$04
        bne .b2
        lda #<BlankGfx
        sta lo1+2
.b2     lda allyAct
        and #$20
        bne .b5
        lda #<BlankGfx
        sta lo1+5
.b5     lda allyAct
        and #$02
        bne .a1
        lda #<BlankGfx
        sta lo1+1
.a1     lda allyAct
        and #$10
        bne .a4
        lda #<BlankGfx
        sta lo1+4
.a4     ; ---- TUERCA
        ldx #0
        lda mouthT
        beq .mc
        ldx #2
.mc     lda frame
        and #4
        beq .fl
        inx
.fl     lda TuercaLo,x
        sta lo0+TBAND
        lda deathT
        beq .tv
        cmp #67                 ; primero explota
        bcc .hurt
        lda #90
        sec
        sbc deathT
        jsr BoomIdx
        sta lo0+TBAND
        jmp .tv
.hurt   lda #<TuercaHurt        ; luego ojos en X, parpadeando
        sta lo0+TBAND
        lda frame
        and #4
        beq .tv
        lda #<BlankGfx
        sta lo0+TBAND
.tv     lda capSt
        beq .cv
        cmp #CAP_BACK-23
        lda #<BlankGfx
        bcc .cb
        lda #CAP_BACK
        sec
        sbc capSt
        jsr BoomIdx
.cb     sta lo1+CBAND
.cv     lda cshOn               ; apuntando: parpadea
        bpl .cw
        lda frame
        and #2
        beq .cw
        lda #<BlankGfx
        sta lo1+CBAND
.cw     ; ---- rayos
        lda #<ShotTab+16
        sec
        sbc shotRow
        sta m0cur
        lda shotOn
        bne .s0
        lda #NBANDS
        sta shotBand
.s0     lda #<ShotTab+16
        sec
        sbc cshRow
        sta m1cur
        jmp ScorePtrs

TypeLo  SUBROUTINE
        tay
        lda frame
        and #8
        beq .a
        lda TypeB,y
        rts
.a      lda TypeA,y
        rts

; =====================================================================
;  Colisiones (overscan)
; =====================================================================
Collisions SUBROUTINE
        ; ---- rayo del Capataz contra TUERCA
        lda cshOn
        cmp #1
        bne .t
        lda cshBand
        cmp #TBAND
        bne .t
        bit CXM1P               ; bit 7: M1-P0
        bpl .t
        lda #0
        sta cshOn
        lda #NBANDS
        sta cshBand
        jsr P1Die
        ; ---- rayo de TUERCA
.t      lda shotOn
        beq .r
        ldx shotBand
        bit CXP1FB              ; bit 6: P1-bola
        bvs .hit1
        bit CXP0FB              ; bit 6: P0-bola
        bvs .hit0
.r      rts
.hit1   lda #0
        sta shotOn
        lda BandType1,x
        cmp #T_CAP
        bne .h1a
        lda #CAP_BACK
        sta capSt
        jsr SndHit
        lda #$03
        ldy #$00
        jmp AddScore            ; 300
.h1a    cmp #T_ALLY
        bne .h1f
        lda #30                 ; aliado abatido: verguenza publica
        sta shameT
        lda #SFX_SHAME
        ldx #1
        jsr SfxPlay
        ldx shotBand
        lda AllyBit,x
        eor #$FF
        and allyAct
        sta allyAct
        rts
.h1f    lda BonusClr-2,x        ; carita de bonus: 500
        and allyAct
        sta allyAct
        lda #SFX_START
        ldx #1
        jsr SfxPlay
        lda #$05
        ldy #$00
        jmp AddScore
.hit0   lda #0
        sta shotOn
        lda #$A0                ; obrero abatido: otro le sustituira
        sta msk0,x
        jsr SndHit
        lda #$01
        ldy #$00
        jmp AddScore


; AddScore: A = centenas (BCD), Y = decenas/unidades (BCD)
; =====================================================================
;  Tablas de bandas (0 = arriba)
; =====================================================================
BandCol   .byte $72, $74, $76, $F4, $76, $74
BandNus0  .byte $10, $10, $10, $15, $10, $10
BandType0 .byte T_BLANK, T_BUILD, T_BUILD, T_TUERCA, T_BUILD, T_BUILD
BandType1 .byte T_CAP,  T_ALLY,  T_BONUS, T_BLANK,  T_ALLY,  T_BONUS
BandSpd0  .byte 0, 1, 1, 0, 1, 1
BandSpd1  .byte 0, 1, 0, 0, 1, 0
InitX0    .byte 40, 20, 100, 72, 60, 0
InitX1    .byte 72, 0, 30, 0, 0, 110
InitMsk   .byte 1, 1, 1, 1, 1, 1
BonusBit  .byte $04, $20
BonusBand .byte 2, 5
BonusClr  .byte %11111011, 0, 0, %11011111
AllyBit   .byte 0, $02, 0, 0, $10, 0
AllySpawn .byte $02, $10
MaskNus   .byte $10, $10, $10, $12, $10, $14, $10, $16   ; misil 2 px + copias
CopyClr   .byte %11111110, %11111101, %11111011

TypeA     .byte <TuercaGfx, <CapGfxA, <BuildGfxA, <AllyGfxA, <FlyGfxA, <BlankGfx
TypeB     .byte <TuercaGfx, <CapGfxB, <BuildGfxB, <AllyGfxB, <FlyGfxB, <BlankGfx
TuercaLo  .byte <TuercaGfx, <TuercaGfx+12, <TuercaGfx+24, <TuercaGfx+36

; =====================================================================
;  Sprites: 12 filas de abajo arriba. Grafico y color en paginas
;  distintas con el mismo desplazamiento.
; =====================================================================
        ALIGN 256
SpriteGfx
TuercaGfx
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11111111,%11010101,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
        .byte %00010000,%00100100,%00011000,%01111110
        .byte %11111111,%11010101,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11010101,%10000001,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
        .byte %00010000,%00100100,%00011000,%01111110
        .byte %11010101,%10000001,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
CapGfxA .byte %01100110,%00100100,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
CapGfxB .byte %11000011,%01000010,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
BuildGfxA .byte %01100110,%00100100,%00100100,%00111100
        .byte %00111100,%01111110,%00111100,%00111100
        .byte %00111100,%01000010,%01111110,%01111110
BuildGfxB .byte %11000011,%01000010,%00100100,%00111100
        .byte %00111100,%01111110,%00111100,%00111100
        .byte %00111100,%01000010,%01111110,%01111110
; Cabeza de Michi: patitas, pecho, barbilla, hocico, nariz, cara, ojos,
; cara, rayitas, frente, orejas, puntas de las orejas
AllyGfxA .byte %01100110,%00100100,%00111100,%01111110
        .byte %11100111,%11111111,%10011001,%11111111
        .byte %11011011,%11111111,%11000011,%01000010
AllyGfxB .byte %00100100,%01100110,%00111100,%01111110
        .byte %11100111,%11111111,%10011001,%11111111
        .byte %11011011,%11111111,%11000011,%01000010
; Carita de bonus (rosa, estatica); B guiña un ojo
FlyGfxA .byte %00000000,%00111100,%01111110,%11000011
        .byte %10111101,%11111111,%11011011,%11011011
        .byte %01111110,%00111100,%00000000,%00000000
FlyGfxB .byte %00000000,%00111100,%01111110,%11000011
        .byte %10111101,%11111111,%11011111,%11011011
        .byte %01111110,%00111100,%00000000,%00000000
BlankGfx ds 12,0
TuercaHurt                                  ; ojos en X
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11111111,%10000001,%10100101,%11011011
        .byte %10100101,%11111111,%01111110,%00111100
; Obrero volviendo sin carga, mirando a la izquierda
EmptyGfxA .byte %01100110,%00100100,%00100100,%00111100
        .byte %00111100,%01111100,%00111100,%00111100
        .byte %01111100,%00111100,%01111110,%00000000
EmptyGfxB .byte %11000011,%01000010,%00100100,%00111100
        .byte %00111100,%00111110,%00111100,%00111100
        .byte %01111100,%00111100,%01111110,%00000000
; Explosion: fogonazo, anillo de fuego, humo
BoomGfx1 .byte %00000000,%00011000,%00111100,%01111110
        .byte %11111111,%11111111,%11111111,%11111111
        .byte %01111110,%00111100,%00011000,%00000000
BoomGfx2 .byte %00000000,%01000010,%10011001,%01011010
        .byte %00111100,%11100111,%11000011,%11000011
        .byte %11100111,%00111100,%01011010,%10011001
BoomGfx3 .byte %00000000,%00000000,%00000000,%00100100
        .byte %01111110,%11111111,%01100110,%00000000
        .byte %01100110,%11011011,%11111111,%01100110

        ALIGN 256
SpriteCol
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        .byte $02,$06,$06,$28, $28,$2A,$28,$3C, $3C,$2A,$1C,$1A
        .byte $02,$06,$06,$28, $28,$2A,$28,$3C, $3C,$2A,$1C,$1A
        .byte $06,$08,$0E,$0C, $0E,$0E,$0E,$0E, $0C,$08,$0C,$06
        .byte $06,$08,$0E,$0C, $0E,$0E,$0E,$0E, $0C,$08,$0C,$06
        .byte $0E,$48,$4A,$4C, $4C,$4E,$4E,$4E, $4C,$4A,$0E,$0E
        .byte $0E,$48,$4A,$4C, $4C,$4E,$4E,$4E, $4C,$4A,$0E,$0E
        ds 12,0
        .byte $1C,$36,$04,$06, $08,$00,$44,$44, $44,$1E,$0E,$0C
        .byte $02,$06,$06,$28, $28,$2A,$28,$3C, $3C,$1C,$1A,$0E
        .byte $02,$06,$06,$28, $28,$2A,$28,$3C, $3C,$1C,$1A,$0E
        .byte $0E,$18,$1A,$1C, $1E,$0E,$0E,$1E, $1C,$1A,$18,$0E
        .byte $0E,$34,$36,$38, $3A,$2C,$2A,$2A, $2C,$3A,$38,$36
        .byte $0E,$0E,$0E,$04, $06,$08,$06,$0E, $06,$08,$0A,$08
