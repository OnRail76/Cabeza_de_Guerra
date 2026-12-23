;=====================================================================
;  BANCO 3: logica de los enemigos de las fases 2 y 3
;  (se llama desde el banco 2 con CallE2 / CallE3)
; =====================================================================
; ---------------------------------------------------------------------
;  Fase 2: el Capataz invencible, Michi y las piezas de la ojiva
; ---------------------------------------------------------------------
Enemies2 SUBROUTINE
        ; El Capataz (eHop = fila superior, ex = x) persigue a TUERCA en
        ; vertical y en horizontal. Alcanzado: frenado 90 frames.
        lda eStun
        beq .aim
        dec eStun
.aim    lda eT                  ; apuntando: quieto, parpadea y luego dispara
        beq .mv
        dec eT
        beq .sh
        jmp .mich
.sh     jmp .shoot
.mv     ldx loop                ; velocidad: mascara de frames
        cpx #3
        bcc .lp
        ldx #3
.lp     lda CapSpd,x
        ldy eStun
        beq .spd
        lda #7                  ; frenado: 1 de cada 8 frames
.spd    and frame
        bne .fire
        lda ex
        cmp tx
        beq .vy
        bcc .rt
        dec ex
        jmp .vy
.rt     inc ex
.vy     lda eHop
        cmp ty
        beq .fire
        bcc .dn
        dec eHop
        jmp .fire
.dn     cmp #TY_MAX
        bcs .fire
        inc eHop
.fire   lda loop                ; dispara desde la vuelta 2 (o en alerta)
        ora alert
        beq .mich
        lda em0On
        bne .mich
        lda frame
        and #127
        bne .mich
        lda eHop                ; solo si esta a la altura de TUERCA
        sec
        sbc ty
        bcs .ab
        eor #$FF
        adc #1
.ab     cmp #8
        bcs .mich
        lda #24                 ; aviso de 0,4 s antes del disparo
        sta eT
        jmp .mich
.shoot  lda #1
        sta em0On
        lda ex
        clc
        adc #3
        sta em0x
        lda eHop
        clc
        adc #5
        sta em0y
        lda #2
        ldx ex
        cpx tx
        bcc .fd
        lda #-2
.fd     sta em0dx
        lda #SFX_EFIRE
        ldx #1
        jsr SfxPlay
        ; ---- Michi pasea por la banda 2
.mich   lda frame
        and #1
        bne .pc
        lda mdir
        bne .ml
        inc eHP
        lda eHP
        cmp #128
        bcc .pc
        lda #1
        sta mdir
        bne .pc
.ml     dec eHP
        lda eHP
        cmp #22
        bcs .pc
        lda #0
        sta mdir
        ; ---- piezas de la ojiva en la cinta
.pc     lda gMask
        bne .belt
        lda pool
        beq .win
        cmp #3
        bcc .few
        lda #3
.few    tax
        lda pool
        stx temp
        sec
        sbc temp
        sta pool
        lda NewMask-1,x
        sta gMask
        lda #0
        sta gx
        jmp .em0
.belt   lda frame
        and #1
        bne .em0
        inc gx
        lda gx
        cmp #160
        bcc .em0
        lda #0
        sta gx
.em0    jmp MoveEm0
.win    lda #0                  ; ojiva destruida: fase 3 sin alerta
        sta alert
        lda #$83
        jmp PhaseEnd3

CapSpd   .byte 3, 1, 1, 0      ; 1 de cada 4 / 2 / 2 / 1 frames
NewMask  .byte 1, 3, 7

; MoveEm0: avanza el disparo enemigo M0 (horizontal en la fase 2,
;          hacia abajo en la fase 3)
MoveEm0 SUBROUTINE
        lda em0On
        beq .r
        lda em0x
        clc
        adc em0dx
        cmp #16
        bcc .off
        cmp #143
        bcs .off
        sta em0x
        lda phase
        cmp #3
        bne .r
        lda em0y
        clc
        adc #1                  ; 1 fila por frame: se puede esquivar
        cmp #84
        bcs .off
        sta em0y
.r      rts
.off    lda #0
        sta em0On
        rts

; ---------------------------------------------------------------------
;  Fase 3: CONTRATUERCA y las torretas
; ---------------------------------------------------------------------
Enemies3 SUBROUTINE
        lda eFlash
        beq .nf
        dec eFlash
.nf     lda eHP
        bne .alive
        lda #SFX_RUMBLE         ; CONTRATUERCA derrotada: explosion gorda
        ldx #0
        jsr SfxPlay
        lda #SFX_BIG
        ldx #1
        jsr SfxPlay
        lda #0
        sta alert
        inc loop
        lda #$50
        ldy #$00
        jsr AddScore            ; 5000
        lda #$84
        jmp PhaseEnd3
.alive  ldx #0                  ; a media vida baja a la banda 1
        cmp eHop
        bcs .b0
        inx
.b0     stx eBand
        ; ---- persigue a TUERCA en horizontal (con la boca abierta se para)
        jsr ContraOpen3
        bcs .mo
        lda frame
        and #1
        bne .mo
        lda ex
        cmp tx
        beq .mo
        bcc .rt
        dec ex
        jmp .mo
.rt     inc ex
        ; ---- boca: cerrada un rato; la abre (aviso) y dispara 24 frames despues
.mo     inc eT
        lda eT
        cmp #CLOSED_T+24
        bne .no
        lda #1
        sta em0On
        lda ex
        clc
        adc #7
        sta em0x
        lda eBand
        asl
        asl
        asl
        asl
        sec
        sbc eBand
        sbc eBand
        clc
        adc #10
        sta em0y
        lda tx                  ; apunta solo a medias: recto o diagonal suave
        sec
        sbc ex
        bcs .pos
        cmp #-16
        lda #0
        bcs .dx
        lda #-1
        bne .dx
.pos    cmp #16
        lda #0
        bcc .dx
        lda #1
.dx     sta em0dx
        lda #SFX_EFIRE
        ldx #1
        jsr SfxPlay
.no     lda eT
        cmp #CLOSED_T+56
        bcc .tur
        lda #0
        sta eT
        ; ---- torretas: disparan hacia arriba desde una copia viva
.tur    lda em1On
        bne .m1
        lda gMask
        beq .m1
        lda frame
        and #127
        bne .m1
        lda frame               ; elige copia: rota hasta una viva
        lsr
        lsr
        lsr
        lsr
        lsr
        lsr
        and #3
        tax
.pick   cpx #3
        bcc .pk
        ldx #0
.pk     lda gMask
        and CopyBit,x
        bne .got
        inx
        jmp .pick
.got    txa
        asl
        asl
        asl
        asl
        asl
        clc
        adc gx
        adc #3
        sta em1x
        lda #5*14+2
        sta em1y
        lda #1
        sta em1On
        lda #SFX_EFIRE
        ldx #1
        jsr SfxPlay
.m1     lda em1On
        beq .m0
        lda em1y
        sec
        sbc #1
        bcc .off1
        sta em1y
        jmp .m0
.off1   lda #0
        sta em1On
.m0     jmp MoveEm0

CopyBit  .byte 1, 2, 4


; Copias locales de rutinas del banco 2
RowBand3 SUBROUTINE
        ldx #0
.d      cmp #14
        bcc .r
        sbc #14
        inx
        bne .d
.r      rts

ContraOpen3 SUBROUTINE
        pha
        lda eT
        cmp #CLOSED_T
        pla
        rts

PhaseEnd3 SUBROUTINE
        sta nextPh
        lda #150
        sta endT
        lda #0
        sta bOn
        sta em0On
        sta em1On
        lda #SFX_JINGLE
        ldx #1
        jmp SfxPlay
