; =====================================================================
;  BANCO 0: titulo, interludios y fin de partida
; =====================================================================
FTX_MIN     = 18
FTX_MAX     = 128
TY_MIN      = 2
TY_MAX      = 58          ; la banda de abajo es zona protegida
FSHOT_OFS   = 7         ; bola en el centro de TUERCA (PosObject)
FREL_ADJ    = 8         ; bola (PosObject) frente a P1 (kernel)
SHOTCOL     = $46       ; color de los disparos enemigos (M0)
TURRET_X    = 40

; desplazamientos en las paginas de sprites
G_TUA       = 0
G_TUB       = 12
G_TUOA      = 24
G_TUOB      = 36
G_TUH       = 48
G_CAPA      = 60
G_CAPB      = 72
G_MICHI     = 84
G_PIECE     = 96
G_TURRET    = 108
G_CONC      = 120
G_CONO      = 132
G_BLANK     = 144

; ---------------------------------------------------------------------
;  Arranque y reparto segun la fase
; ---------------------------------------------------------------------
Reset0  CLEAN_START
        lda #0
        sta phase
Bank0Entry
        lda phase               ; fases 2 y 3: al banco 2 cuanto antes
        beq .txt
        bmi .txt
        jmp ToBank2
.txt    VERTICAL_SYNC
        lda #43
        sta TIM64T
        ldx #$FF
        txs
        lda #0
        sta AUDV0
        sta AUDV1
        sta sndT
        sta sndT+1
        lda phase
        beq .title
        cmp #$FF
        beq .over
.inter  lda #150
        sta tmr
        jmp TextBody
.title  lda #0
        sta tmr
        lda #$80
        sta firePrev            ; exige soltar FIRE antes de empezar
        jmp TextBody
.over   lda #240
        sta tmr
        jmp TextBody

; =====================================================================
;  Pantallas de texto: titulo, interludios y fin de partida
; =====================================================================
TextLoop
        VERTICAL_SYNC
        lda #43
        sta TIM64T
        jmp TextBody
TextEntry
        VERTICAL_SYNC
        lda #43
        sta TIM64T
TextBody
        inc frame
        jsr TextLogic
        lda #0
        sta GRP0
        sta GRP1
        sta PF0
        sta PF1
        sta PF2
        sta COLUBK
        sta CTRLPF
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        lda #228                ; temporizador de las 192 lineas visibles
        sta TIM64T
        lda phase
        bne .nt
        jsr TitleScreen
        jmp .vis
.nt     jsr InterScreen
.vis    lda INTIM
        bne .vis
        sta WSYNC
        lda #2
        sta VBLANK
        lda #36
        sta TIM64T
        jsr SoundTick
.osw    lda INTIM
        bne .osw
        lda tmr                 ; tmr = 0 con fase cambiada: reparto
        ora #0
        jmp TextNext

; TextNext: decide si se sigue en la pantalla o se cambia
TextNext
        lda phase
        beq .tl                 ; titulo
        lda tmr
        bne .tl
        lda phase
        cmp #$FF
        bne .ni
        lda #0                  ; fin de partida -> titulo
        sta phase
        jmp Bank0Entry
.ni     cmp #$84
        bne .n1
        lda #$81                ; "BIEN!" -> FASE 1
        sta phase
        jmp Bank0Entry
.n1     cmp #$81
        bne .n23
        lda #1
        sta phase
        jmp ToBank1
.n23    and #$7F
        sta phase
        jmp Bank0Entry
.tl     jmp TextLoop

; TextLogic: titulo espera FIRE/RESET; el resto cuenta tmr
TextLogic SUBROUTINE
        lda phase
        bne .cnt
        lda INPT4
        and #$80
        tax
        lda SWCHB
        and #1
        beq .start              ; RESET
        txa
        bne .rel
        lda firePrev
        beq .r                  ; FIRE sigue pulsado desde antes
.start  lda #0
        sta score
        sta score+1
        sta score+2
        sta loop
        sta alert
        lda #3
        sta lives
        lda #$81
        sta phase
        lda #150
        sta tmr
        lda #SFX_START
        ldx #1
        jmp SfxPlay
.rel    stx firePrev
.r      rts
.cnt    lda tmr
        beq .r
        dec tmr
        lda phase
        cmp #$FF
        bne .r
        lda tmr                 ; fin de partida: FIRE vuelve antes al titulo
        cmp #180
        bcs .r
        lda INPT4
        bmi .r
        lda #1
        sta tmr
        rts

; ---------------------------------------------------------------------
;  Pos48: coloca P0 y P1 para texto de 48 px (3 lineas) y activa VDEL
; ---------------------------------------------------------------------
Pos48   SUBROUTINE
        lda #SCOREX
        sec
        sta WSYNC
        nop
.h0     sbc #15
        bcs .h0
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0
        sta RESP0
        lda #SCOREX+8
        sta WSYNC
        nop
.h1     sbc #15
        bcs .h1
        eor #7
        asl
        asl
        asl
        asl
        sta HMP1
        sta RESP1
        sta WSYNC
        sta HMOVE
        lda #$03
        sta NUSIZ0
        sta NUSIZ1
        lda #1
        sta VDELP0
        sta VDELP1
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta HMCLR
        rts

; Gap: Y lineas en blanco
Gap     SUBROUTINE
.g      sta WSYNC
        dey
        bne .g
        rts

; Text48: X = bloque (*_ID), A = color, Y = altura-1
Text48  SUBROUTINE
        sta COLUP0
        sta COLUP1
        sty lcnt
        ldy #0
.cp     lda TextPtrs,x
        sta sp,y
        inx
        iny
        cpy #12
        bne .cp
.sl     ldy lcnt
        lda (sp+0),y
        sta GRP0
        sta WSYNC
        lda (sp+2),y
        sta GRP1
        lda (sp+4),y
        sta GRP0
        lda (sp+6),y
        sta temp
        lda (sp+8),y
        tax
        lda (sp+10),y
        tay
        lda temp
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec lcnt
        bpl .sl
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        rts

; ---------------------------------------------------------------------
;  Titulo
; ---------------------------------------------------------------------
TitleScreen SUBROUTINE
        jsr Pos48
        ldy #6
        jsr Gap
        lda #$72
        sta COLUBK
        ldy #4
        jsr Gap
        ldx #TX_CABEZA_ID
        lda #$1E
        ldy #TX_CABEZA_H-1
        jsr Text48
        ldy #4
        jsr Gap
        ldx #TX_DE_ID
        lda #$0E
        ldy #TX_DE_H-1
        jsr Text48
        ldy #4
        jsr Gap
        ldx #TX_GUERRA_ID
        lda #$36
        ldy #TX_GUERRA_H-1
        jsr Text48
        ldy #4
        jsr Gap
        lda #0
        sta COLUBK
        sta VDELP0
        sta VDELP1
        ; ---- TUERCA frente a CONTRATUERCA
        lda #40
        ldx #0
        jsr PosObject
        lda #104
        ldx #1
        jsr PosObject
        sta WSYNC
        sta HMOVE
        lda #$05
        sta NUSIZ0
        sta NUSIZ1
        lda #$F4
        sta COLUBK
        ldy #4
        jsr Gap
        sta HMCLR
        ldy #11
.tr     sta WSYNC
        lda TSprG+G_TUA,y
        sta GRP0
        lda TSprC+G_TUA,y
        sta COLUP0
        lda TSprG+G_CONC,y
        sta GRP1
        lda TSprC+G_CONC,y
        sta COLUP1
        sta WSYNC
        dey
        bpl .tr
        lda #0
        sta GRP0
        sta GRP1
        ldy #4
        jsr Gap
        lda #0
        sta COLUBK
        jsr Pos48
        ldy #4
        jsr Gap
        lda frame               ; PULSA FIRE parpadea
        and #32
        beq .pf
        lda #$0E
        .byte $2C
.pf     lda #$00
        ldx #TX_PULSA_ID
        ldy #TX_PULSA_H-1
        jsr Text48
        ldy #6
        jsr Gap
        ldx #TX_YEAR_ID         ; solo el año: cartucho misterioso
        lda #$06
        ldy #TX_YEAR_H-1
        jsr Text48
        ldy #10
        jmp Gap

; ---------------------------------------------------------------------
;  Interludios y fin de partida (con el marcador abajo)
; ---------------------------------------------------------------------
InterScreen SUBROUTINE
        jsr Pos48
        ldy #50
        jsr Gap
        lda phase
        cmp #$FF
        beq .go
        cmp #$84
        beq .bien
        and #$7F
        tay
        ldx Inter1,y
        lda #$1E
        ldy #TX_FASE1_H-1
        jsr Text48
        ldy #10
        jsr Gap
        lda phase
        cmp #$82
        bcc .na
        lda alert
        beq .na
        ldx #TX_ALERTA_ID
        lda #$44
        ldy #TX_ALERTA_H-1
        jsr Text48
        jmp .hud
.na     ldy #14
        jsr Gap
        jmp .hud
.bien   ldx #TX_BIEN_ID
        lda #$1E
        ldy #TX_BIEN_H-1
        jsr Text48
        ldy #24
        jsr Gap
        jmp .hud
.go     ldx #TX_GAME_ID
        lda #$44
        ldy #TX_GAME_H-1
        jsr Text48
        ldy #10
        jsr Gap
        ldx #TX_OVER_ID
        lda #$44
        ldy #TX_OVER_H-1
        jsr Text48
.hud    ldy #40
        jsr Gap
        lda #0
        sta mecha
        jsr ScorePtrs
        jmp Hud

Inter1  .byte 0, TX_FASE1_ID, TX_FASE2_ID, TX_FASE3_ID


        include "text_data.asm"

; =====================================================================
;  Sprites (12 filas, de abajo arriba): grafico y color en paginas
;  distintas con el mismo desplazamiento.
; =====================================================================
        ALIGN 256
TSprG
        ; TUERCA: cerrada A/B, abierta A/B, herida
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
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11111111,%10000001,%10100101,%11011011
        .byte %10100101,%11111111,%01111110,%00111100
        ; Capataz A/B
        .byte %01100110,%00100100,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
        .byte %11000011,%01000010,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
        ; Michi
        .byte %01100110,%00100100,%00111100,%01111110
        .byte %11100111,%11111111,%10011001,%11111111
        .byte %11011011,%11111111,%11000011,%01000010
        ; pieza de la ojiva
        .byte %00100100,%00111100,%01111110,%01111110
        .byte %01111110,%01111110,%01111110,%00111100
        .byte %00111100,%00011000,%00011000,%00000000
        ; torreta
        .byte %11111111,%11111111,%01111110,%01111110
        .byte %00111100,%00111100,%00011000,%00011000
        .byte %00011000,%00011000,%00000000,%00000000
        ; CONTRATUERCA cerrada / abierta
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11111111,%11010101,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
        .byte %00011000,%00111100,%00011000,%01111110
        .byte %11010101,%10000001,%11111111,%11011011
        .byte %11111111,%11111111,%01111110,%00111100
        ; vacio
        ds 12,0

        ALIGN 256
TSprC
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $08,$00,$44,$44, $44,$1E,$0E,$0C
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        .byte $06,$08,$0E,$0C, $0E,$0E,$0E,$0E, $0C,$08,$0C,$06
        .byte $06,$08,$1E,$02, $1E,$02,$1E,$0A, $0C,$44,$46,$0E
        .byte $04,$06,$C4,$C6, $C8,$C8,$0A,$0A, $0A,$0A,$0E,$0E
        .byte $42,$46,$02,$04, $06,$0E,$04,$44, $04,$02,$06,$04
        .byte $42,$46,$02,$04, $0E,$00,$04,$44, $04,$02,$06,$04
        .byte $0E,$0E,$0E,$0E, $0E,$0E,$0E,$0E, $0E,$0E,$0E,$0E
