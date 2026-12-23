; =====================================================================
;  CODIGO COMUN: se ensambla igual y en la misma direccion ($FC00) en
;  los dos bancos, asi que se puede llamar desde cualquiera.
; =====================================================================

; Datos al principio: empiezan en $FC00, asi que no cruzan pagina
; Cifras: 12 lineas (6 filas dobles), de abajo arriba
Font
        .byte $3C,$3C,$66,$66,$66,$66,$66,$66,$66,$66,$3C,$3C ; 0
        .byte $7E,$7E,$18,$18,$18,$18,$18,$18,$38,$38,$18,$18 ; 1
        .byte $7E,$7E,$60,$60,$3C,$3C,$06,$06,$66,$66,$3C,$3C ; 2
        .byte $3C,$3C,$66,$66,$0C,$0C,$06,$06,$66,$66,$3C,$3C ; 3
        .byte $0C,$0C,$0C,$0C,$7E,$7E,$6C,$6C,$3C,$3C,$1C,$1C ; 4
        .byte $3C,$3C,$66,$66,$06,$06,$7C,$7C,$60,$60,$7E,$7E ; 5
        .byte $3C,$3C,$66,$66,$66,$66,$7C,$7C,$60,$60,$3C,$3C ; 6
        .byte $30,$30,$30,$30,$18,$18,$0C,$0C,$06,$06,$7E,$7E ; 7
        .byte $3C,$3C,$66,$66,$66,$66,$3C,$3C,$66,$66,$3C,$3C ; 8
        .byte $3C,$3C,$06,$06,$3E,$3E,$66,$66,$66,$66,$3C,$3C ; 9
; Rayos: 3 filas (vertical) o 1 fila (horizontal) entre ceros
ShotTab   ds 16,0
          .byte 2,2,2
          ds 16,0
ShotTab1  ds 16,0
          .byte 2
          ds 18,0
ShotTab6  ds 16,0               ; explosion: 6 filas
          .byte 2,2,2,2,2,2
          ds 16,0
ZeroTab   ds 36,0

; ---------------------------------------------------------------------
;  Hud: 18 lineas. Se llama con JSR al terminar la ultima linea de juego
;  (antes de su WSYNC). Linea 1 limpieza; 2-3 barra de mecha; 4-6
;  preparacion; 7-18 cifras (6 filas dobles) con las vidas a los lados.
; ---------------------------------------------------------------------
Hud     SUBROUTINE
        sta WSYNC               ; 1: limpieza
        lda #0
        sta GRP0
        sta GRP1
        sta ENABL
        sta ENAM0
        sta ENAM1
        sta COLUBK
        sta PF0
        sta PF1
        sta PF2
        lda #$03
        sta NUSIZ0
        sta NUSIZ1
        lda #1
        sta VDELP0
        sta VDELP1
        sta CTRLPF              ; reflejado, sin prioridad
        ldx mecha
        lda #$1A
        cpx #6
        bcs .mc
        lda #$44
.mc     sta COLUPF
        sta WSYNC               ; 2-3: barra de mecha
        lda MechaPF0,x
        sta PF0
        lda MechaPF1,x
        sta PF1
        lda MechaPF2,x
        sta PF2
        lda #$1E
        sta COLUP0
        sta COLUP1
        sta WSYNC
        lda #SCOREX
        sec
        sta WSYNC               ; 4: P0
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
        sta WSYNC               ; 5: P1 (el acarreo ya esta a 1)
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
        sta WSYNC               ; 6: HMOVE, vidas
        sta HMOVE
        lda #0
        sta PF0
        sta PF2
        ldx lives
        lda LivesPF,x
        sta PF1
        lda #$42
        sta COLUPF
        lda #11
        sta lcnt
        nop
        sta HMCLR
.sl     ldy lcnt                ; 7-18: cifras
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
        sta VDELP0
        sta VDELP1
        sta PF1
        rts

; ---------------------------------------------------------------------
;  ScorePtrs: punteros de las 6 cifras a partir de score (BCD)
; ---------------------------------------------------------------------
ScorePtrs SUBROUTINE
        ldx #0
        ldy #0
.dg     lda score,y
        lsr
        lsr
        lsr
        lsr
        sty temp
        tay
        lda DigitOfs,y
        sta sp,x
        lda #>Font
        sta sp+1,x
        ldy temp
        lda score,y
        and #$0F
        tay
        lda DigitOfs,y
        sta sp+2,x
        lda #>Font
        sta sp+3,x
        ldy temp
        iny
        inx
        inx
        inx
        inx
        cpy #3
        bne .dg
        rts

; AddScore: A = centenas (BCD), Y = decenas/unidades (BCD)
AddScore SUBROUTINE
        sed
        sta temp
        tya
        clc
        adc score+2
        sta score+2
        lda temp
        adc score+1
        sta score+1
        lda #0
        adc score+0
        sta score+0
        cld
        rts

; PosObject: A = x, X = objeto (0 P0, 1 P1, 2 M0, 3 M1, 4 BL)
PosObject SUBROUTINE
        sta WSYNC
        sec
.div    sbc #15
        bcs .div
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts

; ---------------------------------------------------------------------
;  Sonido: dos canales. SfxPlay: A = efecto, X = canal.
; ---------------------------------------------------------------------
SfxPlay SUBROUTINE
        tay
        lda sndT,x              ; las explosiones gordas no se interrumpen
        beq .ok
        lda sndI,x
        cmp #SFX_DEATH
        beq .r
        cmp #SFX_BIG
        bcs .r
.ok     lda SfxLen,y
        sta sndT,x
        lda SfxF0,y
        sta sndF,x
        tya
        sta sndI,x
        lda SfxC,y
        sta AUDC0,x
.r      rts

; SoundTick: frecuencia con barrido (sin dar la vuelta) y volumen que cae
; con el tiempo restante: min(restante >> SfxSh, SfxV)
SoundTick SUBROUTINE
        ldx #1
.l      lda sndT,x
        beq .mute
        dec sndT,x
        ldy sndI,x
        lda sndF,x
        sta AUDF0,x
        clc
        adc SfxStep,y
        bmi .lo
        cmp #32
        bcc .f
        lda #31
        .byte $2C
.lo     lda #0
.f      sta sndF,x
        lda SfxSh,y
        sta temp
        lda sndT,x
.sh     dec temp
        bmi .cv
        lsr
        bpl .sh
.cv     cmp SfxV,y
        bcc .v
        lda SfxV,y
.v      sta AUDV0,x
        jmp .n
.mute   sta AUDV0,x
.n      dex
        bpl .l
        rts

SFX_SHOT   = 0
SFX_HIT    = 1
SFX_CLINC  = 2
SFX_SHAME  = 3
SFX_DEATH  = 4
SFX_UP     = 5
SFX_DOWN   = 6
SFX_STUN   = 7
SFX_JINGLE = 8
SFX_ALARM  = 9
SFX_EFIRE  = 10
SFX_START  = 11
SFX_BOOM   = 12
SFX_BIG    = 13     ; explosion gorda (canal 1)
SFX_RUMBLE = 14     ; retumbar grave (canal 0)
;              disp golpe clinc verg  muer  sube  baja  atur  jing  alar  efue  inic  boom  gorda retumb
SfxC    .byte  $04,  $08,  $04,  $06,  $08,  $0C,  $0C,  $07,  $0C,  $04,  $08,  $04,  $08,  $08,  $08
SfxF0   .byte  $06,  $04,  $02,  $0E,  $06,  $12,  $06,  $0A,  $14,  $0A,  $02,  $14,  $02,  $04,  $1A
SfxStep .byte  $01,  $02,  $00,  $01,  $01,  $FD,  $03,  $FF,  $FF,  $00,  $01,  $FF,  $01,  $01,  $00
SfxLen  .byte  8,    12,   5,    24,   80,   6,    8,    12,   40,   6,    8,    20,   36,   100,  110
SfxV    .byte  6,    8,    7,    7,    15,   5,    5,    7,    8,    6,    5,    8,    13,   15,   12
SfxSh   .byte  0,    0,    0,    0,    2,    0,    0,    0,    0,    0,    0,    0,    1,    2,    3

; ---------------------------------------------------------------------
;  Tablas comunes
; ---------------------------------------------------------------------
LivesPF   .byte %00000000, %00000011, %00011011, %11011011, %11011011
; Barra de mecha (0..20 bloques por lado, del centro hacia fuera; reflejado)
MechaPF2  .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
MechaPF1  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$03,$07,$0F,$1F,$3F,$7F,$FF,$FF,$FF,$FF,$FF
MechaPF0  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$80,$C0,$E0,$F0
DigitOfs  .byte <Font+0, <Font+12, <Font+24, <Font+36, <Font+48
          .byte <Font+60, <Font+72, <Font+84, <Font+96, <Font+108

COMMON_END

; ---------------------------------------------------------------------
;  Saltos entre bancos y arranque (mismas direcciones en los dos bancos)
; ---------------------------------------------------------------------
        ORG BANKBASE+$0FC0
        RORG $FFC0
ToBank0 lda $FFF6
        jmp Bank0Entry
ToBank1 lda $FFF7
        jmp Bank1Entry
ToBank2 lda $FFF8
        jmp Bank2Entry
; Llamadas del banco 2 a la logica de enemigos del banco 3 (y vuelta)
CallE2  lda $FFF9
        jsr Enemies2
        lda $FFF8
        rts
CallE3  lda $FFF9
        jsr Enemies3
        lda $FFF8
        rts
Boot    lda $FFF6
        jmp Reset0
        ORG BANKBASE+$0FFC
        RORG $FFFC
        .word Boot
        .word Boot
