; =====================================================================
;  BANCO 2: fases 2 y 3 (vuelo libre)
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
G_BOOM1     = 60          ; explosion: fogonazo, anillo, humo
G_BOOM2     = 72
G_MICHI     = 84
G_PIECE     = 96
G_TURRET    = 108
G_CONC      = 120
G_CONO      = 132
G_BLANK     = 144
G_CAPPA     = 170         ; Capataz con relleno para moverse entre bandas
G_CAPPB     = 196
G_BOOM3     = 222

; ---------------------------------------------------------------------
;  Entrada al banco 2
; ---------------------------------------------------------------------
Bank2Entry
        ldx #$FF
        txs
        VERTICAL_SYNC
        lda #43
        sta TIM64T
        lda phase
        cmp #2
        beq .p2
        jmp Phase3Init
.p2     jmp Phase2Init

; =====================================================================
;  FASES 2 y 3: vuelo libre
; =====================================================================
Phase2Init SUBROUTINE
        jsr FFClear
        lda #2
        sta phase
        lda #<BandCol2
        sta bcol
        lda #>BandCol2
        sta bcol+1
        lda #0
        sta eBand
        lda #2
        sta eHop                ; fila superior del Capataz
        lda #30
        sta ex
        lda #100
        sta eHP                 ; x de Michi
        lda loop
        asl
        clc
        adc #8
        cmp #15
        bcc .p
        lda #14
.p      sta pool
        jmp FFMainV

Phase3Init SUBROUTINE
        jsr FFClear
        lda #3
        sta phase
        lda #<BandCol3
        sta bcol
        lda #>BandCol3
        sta bcol+1
        lda #0
        sta eBand
        lda #72
        sta ex
        lda loop                ; vida de CONTRATUERCA: 8 + 4 por vuelta (+4 en alerta)
        asl
        asl
        clc
        adc #8
        ldx alert
        beq .na
        clc
        adc #4
.na     cmp #21
        bcc .h
        lda #20
.h      sta eHP
        lsr
        sta eHop                ; umbral de media vida
        lda #7
        sta gMask
        lda #TURRET_X
        sta gx
        jmp FFMainV

FFClear SUBROUTINE
        ldx #OVL
        lda #0
.c      sta 0,x
        inx
        cpx #$F0
        bne .c
        lda #>SprG
        sta p0g+1
        sta fgp1+1
        lda #>SprC
        sta p0c+1
        sta fcp1+1
        lda #>ShotTab
        sta bptr+1
        sta fm0ptr+1
        sta fm1ptr+1
        lda #72
        sta tx
        lda #40
        sta ty
        lda #20
        sta mecha
        lda #0
        sta mechaSub
        sta deathT
        sta endT
        sta tmr
        rts

; ---------------------------------------------------------------------
FFMain
        VERTICAL_SYNC
        lda #43
        sta TIM64T
FFMainV inc frame
        lda deathT
        cmp #61
        bcs .noin
        lda endT
        bne .noin
        jsr FFInput
.noin   jsr FFSetup
        lda #0
        sta fband
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        ldx #5                  ; margen superior: 6 lineas
.tm     sta WSYNC
        dex
        bne .tm
        jmp FS0

        MAC TUROW               ; fila de TUERCA siguiente -> tg0, ftc0 (usa Y)
        lda #11
        dcp p0end
        bcs .d
        lda #0
        sta tg0
        lda #SHOTCOL
        sta ftc0
        bne .x
.d      ldy p0end
        lda (p0g),y
        sta tg0
        lda (p0c),y
        sta ftc0
.x
        ENDM

        MAC SELPTR              ; {1} banda del objeto, {2} valor, {3} puntero
        lda #<ZeroTab
        cpy {1}
        bne .z
        lda {2}
.z      sta {3}
        ENDM

; ---- separacion: 2 filas (4 lineas) negras
FS0     sta WSYNC
        lda tg0
        sta GRP0
        lda ftc0
        sta COLUP0
        lda #0
        sta GRP1
        sta ENABL
        sta ENAM0
        sta ENAM1
        sta COLUBK
        TUROW
        ldy fband
        lda fbx1,y
        sec
        sta WSYNC               ; FS1: P1
        nop
.d1     sbc #15
        bcs .d1
        eor #7
        asl
        asl
        asl
        asl
        sta HMP1
        sta RESP1
        sta WSYNC               ; FS2: HMOVE y punteros
        sta HMOVE
        lda tg0
        sta GRP0
        lda ftc0
        sta COLUP0
        ldy fband
        lda flo1,y
        sta fgp1
        sta fcp1
        lda fnus1,y
        sta NUSIZ1
        SELPTR bBand, bcur, bptr
        SELPTR m0Band, fm0cur, fm0ptr
        sta WSYNC               ; FS3: primera fila de la banda
        sta HMCLR
        TUROW
        ldy #ROWS-1
        lda (fgp1),y
        sta ftg1
        lda (fcp1),y
        sta ftc1
        lda #ROWS-1
        sta rowc
        ldy fband
        SELPTR m1Band, fm1cur, fm1ptr
        sta WSYNC               ; primera linea de la banda: color de fondo
        ldy fband
        lda (bcol),y
        sta COLUBK
        jmp FRowAb
FRowA   sta WSYNC
FRowAb  lda tg0
        sta GRP0
        lda ftg1
        sta GRP1
        lda ftc0
        sta COLUP0
        lda ftc1
        sta COLUP1
        ldy rowc
        lda (bptr),y
        sta ENABL
        lda (fm0ptr),y
        sta ENAM0
        lda (fm1ptr),y
        sta ENAM1
        dec rowc
        sta WSYNC               ; FRowB
        TUROW
        ldy rowc
        bmi .last
        lda (fgp1),y
        sta ftg1
        lda (fcp1),y
        sta ftc1
        jmp FRowA
.last   inc fband
        lda fband
        cmp #NBANDS
        beq .hud
        jmp FS0
.hud    jsr Hud
; ---- overscan
        sta WSYNC
        lda #2
        sta VBLANK
        lda #36
        sta TIM64T
        lda deathT
        cmp #61
        bcs .frz
        lda endT
        bne .frz
        jsr FFCollide
        lda phase
        cmp #2
        bne .e3
        jsr CallE2              ; en el banco 3
        jmp .frz
.e3     jsr CallE3              ; en el banco 3
.frz    jsr FFRules
        jsr SoundTick
        lda phase
        cmp #2
        beq .osw
        cmp #3
        bne .trans
.osw    lda INTIM
        bne .osw
        jmp FFMain
.trans  lda INTIM               ; cambio de banco: sale una unidad antes
        cmp #2
        bcs .trans
        jmp ToBank0

; ---------------------------------------------------------------------
;  Entrada: TUERCA en 8 direcciones con inercia; disparo con la bola
; ---------------------------------------------------------------------
FFInput SUBROUTINE
        lda SWCHA
        sta temp
        ; ---- eje x
        ldx #0
        lda temp
        and #$80
        bne .nr
        ldx #1
.nr     lda temp
        and #$40
        bne .nl
        ldx #$FF
.nl     txa
        ldx #0
        jsr Accel
        ; ---- eje y (abajo = fila mayor)
        ldx #0
        lda temp
        and #$20
        bne .nd
        ldx #1
.nd     lda temp
        and #$10
        bne .nu
        ldx #$FF
.nu     txa
        ldx #1
        jsr Accel
        ; ---- aplicar
        ldx #0
        jsr Apply
        ldx #2
        jsr Apply
        lda tx
        cmp #FTX_MIN
        bcs .x1
        lda #FTX_MIN
        sta tx
.x1     cmp #FTX_MAX+1
        bcc .x2
        lda #FTX_MAX
        sta tx
.x2     lda ty
        cmp #TY_MIN
        bcs .y1
        lda #TY_MIN
        sta ty
.y1     cmp #TY_MAX+1
        bcc .y2
        lda #TY_MAX
        sta ty
.y2     ; ---- disparo
        lda INPT4
        and #$80
        eor #$80
        tax
        eor firePrev
        and #$80
        beq .nof
        txa
        beq .nof
        lda bOn
        bne .nof
        lda #1
        sta bOn
        lda tx
        clc
        adc #FSHOT_OFS
        sta bx
        lda ty
        clc
        adc #4
        sta by
        lda #0
        sta bdx
        sta bdy
        lda temp
        and #$80
        bne .fr
        lda #3
        sta bdx
.fr     lda temp
        and #$40
        bne .fl
        lda #-3
        sta bdx
.fl     lda temp
        and #$20
        bne .fd
        lda #2
        sta bdy
.fd     lda temp
        and #$10
        bne .fu
        lda #-2
        sta bdy
.fu     lda bdy
        bne .fv
        lda bdx
        bne .fh
        lda #-2                 ; sin direccion: arriba
        sta bdy
        bne .fv
.fh     asl                     ; horizontal pura: mas rapido
        sta bdx
.fv     lda #SFX_SHOT
        ldx #0
        jsr SfxPlay
        lda INPT4
        and #$80
        eor #$80
        tax
.nof    stx firePrev
        ; ---- mover la bola (o consumir su explosion)
        lda bOn
        beq .r
        cmp #2
        bne .mvb
        dec bdx
        bne .r
        lda #0
        sta bOn
        rts
.mvb    lda bx
        clc
        adc bdx
        cmp #16
        bcc .off
        cmp #143
        bcs .off
        sta bx
        lda by
        clc
        adc bdy
        cmp #84
        bcs .off
        sta by
.r      rts
.off    lda #0
        sta bOn
        rts

; Accel: A = -1/0/+1, X = 0 (fvx) o 1 (fvy)
Accel   SUBROUTINE
        cmp #0
        beq .fr
        bmi .neg
        lda fvx,x
        clc
        adc #3
        bmi .s
        cmp VMax,x
        bcc .s
        lda VMax,x
        bcs .s
.neg    lda fvx,x
        sec
        sbc #3
        bpl .s
        cmp VMin,x
        bcs .s
        lda VMin,x
        bcc .s
.fr     lda fvx,x
        beq .r
        bmi .fn
        sec
        sbc #2
        bpl .s
        lda #0
        beq .s
.fn     clc
        adc #2
        bmi .s
        lda #0
.s      sta fvx,x
.r      rts
VMax    .byte 24, 12
VMin    .byte -24, -12

; Apply: X = 0 (tx/ftxf, fvx) o 2 (ty/tyf, fvy)
Apply   SUBROUTINE
        txa
        lsr
        tay
        lda fvx,y
        bmi .neg
        clc
        adc ftxf,x
.pl     cmp #16
        bcc .d
        sbc #16
        inc tx,x
        jmp .pl
.neg    clc
        adc ftxf,x
.mi     bpl .d
        dec tx,x
        clc
        adc #16
        jmp .mi
.d      sta ftxf,x
        rts

; ---------------------------------------------------------------------
;  Preparacion del frame
; ---------------------------------------------------------------------
FFSetup SUBROUTINE
        ; ---- gran final: CONTRATUERCA derrotada explota sin parar
        lda phase
        cmp #3
        bne .nfin
        lda eHP
        bne .nfin
        lda frame               ; fogonazo a rafagas, no continuo
        and #15
        bne .nf2
        lda #$86
        sta tmr
.nf2    lda #2
        sta bOn
        sta bdx
        lda frame
        asl
        asl
        asl
        and #15
        clc
        adc ex
        sta bx
        lda frame
        and #7
        ldx eBand
        clc
        adc Mul14,x
        sta by
.nfin
        lda tx
        ldx #0
        jsr PosObject
        lda bx
        ldx #4
        jsr PosObject
        lda em0x
        ldx #2
        jsr PosObject
        lda em1x
        ldx #3
        jsr PosObject
        sta WSYNC
        sta HMOVE
        lda #$15
        sta NUSIZ0
        lda #$0E                ; columnas (y la bola) blancas...
        ldx bOn
        cpx #2
        bne .pfc
        lda frame               ; ...o de fuego mientras hay explosion
        and #2
        beq .pf1
        lda #$1E
        .byte $2C
.pf1    lda #$36
.pfc    sta COLUPF
        lda #$F0
        sta PF0
        lda #0
        sta PF1
        sta PF2
        sta CXCLR
        lda bOn
        cmp #2
        bne .nbs
        lda frame               ; explosion: bola de 4 u 8 px, palpitando
        and #4
        beq .b8
        lda #$25
        bne .bs
.b8     lda #$35
        bne .bs
.nbs    lda #$15                ; reflejado, PF delante, bola de 2 px
        ldx bdy
        bne .bs
        lda #$35                ; disparo horizontal: bola de 8 px
.bs     sta CTRLPF
        ; fondo: destello de explosion, verguenza o colores de la fase
        lda tmr
        beq .bc
        bpl .pink
        lda frame
        and #2
        beq .fa
        lda #<FlashA
        ldx #>FlashA
        bne .bset
.fa     lda #<FlashB
        ldx #>FlashB
        bne .bset
.pink   lda #<PinkTab
        ldx #>PinkTab
        bne .bset
.bc     lda #<BandCol2
        ldx #>BandCol2
        ldy phase
        cpy #2
        beq .bset
        lda #<BandCol3
        ldx #>BandCol3
.bset   sta bcol
        stx bcol+1
        sta HMCLR
        ; ---- objetos de banda
        ldx #NBANDS-1
.cl     lda #G_BLANK
        sta flo1,x
        lda #$10
        sta fnus1,x
        dex
        bpl .cl
        lda phase
        cmp #2
        bne .s3
        ; fase 2: Michi en la banda 2, el Capataz repartido entre las
        ; bandas que pisa (puntero desplazado fila a fila), piezas abajo
        lda eHP
        sta fbx1+2
        lda #G_MICHI
        sta flo1+2
        lda frame
        and #8
        beq .ca
        lda #G_CAPPB
        .byte $2C
.ca     lda #G_CAPPA
        sta temp
        lda eT                  ; apuntando: parpadea
        beq .ns
        lda frame
        and #2
        bne .hid
.ns     lda eStun               ; frenado: parpadea despacio
        cmp #61
        bcc .vis
        lda frame
        and #4
        beq .vis
.hid    lda #$FF                ; invisible
        sta temp
.vis    lda eHop                ; banda de la fila superior
        jsr RowBand
        jsr CapBand
        lda eHop                ; banda de la fila inferior
        clc
        adc #11
        jsr RowBand
        jsr CapBand
        lda #G_PIECE
        jmp .grp
.s3     ; fase 3: CONTRATUERCA y torretas
        ldx eBand
        lda ex
        sta fbx1,x
        lda #$15
        sta fnus1,x
        lda #G_CONC
        jsr ContraOpen
        bcc .co
        lda #G_CONO
.co     ldy eHP
        bne .cal
        lda frame               ; derrotada: explosiones encadenadas
        lsr
        lsr
        lsr
        and #3
        tay
        cpy #3
        bne .cbt
        ldy #0
.cbt    lda BoomTabF,y
        bne .cf
.cal    ldy eFlash
        beq .cf
        lda frame
        and #2
        beq .cf
        lda #G_BLANK
.cf     sta flo1,x
        lda #G_TURRET
.grp    ldy gMask
        bne .gv
        lda #G_BLANK
.gv     sta flo1+5
        lda gx
        sta fbx1+5
        lda MaskNusF,y
        sta fnus1+5
        ; ---- TUERCA
        lda #G_TUA
        ldy bOn
        beq .tm
        lda #G_TUOA
.tm     ldy frame
        cpy #0
        tay
        lda frame
        and #4
        beq .tf
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        iny
        iny
.tf     tya
        ldy deathT
        beq .tv
        cpy #61
        bcc .inv
        cpy #127                ; primero explota, luego ojos en X
        bcc .hu
        lda #150
        sec
        sbc deathT
        lsr
        lsr
        lsr
        tay
        lda BoomTabF,y
        bne .tv
.hu     lda #G_TUH
        bne .tv
.inv    tay                     ; invulnerable: parpadea
        lda frame
        and #4
        beq .tv0
        lda #G_BLANK
        bne .tv
.tv0    tya
.tv     sta p0g
        sta p0c
        ; ---- proyectiles: banda y puntero
        lda bOn
        beq .nb
        lda by
        ldy #3
        cmp #84                 ; (por si acaso)
        ldx bOn
        cpx #2
        bne .nbx
        ldy #6                  ; explosion: 6 filas
        bne .b3
.nbx
        ldx bdy
        bne .b3
        ldy #1
.b3     jsr ProjPtr
        stx bBand
        sta bcur
        jmp .m0
.nb     lda #NBANDS
        sta bBand
.m0     lda em0On
        beq .nm0
        lda em0y
        ldy #1
        ldx phase
        cpx #3
        bne .m01
        ldy #3
.m01    jsr ProjPtr
        stx m0Band
        sta fm0cur
        jmp .m1
.nm0    lda #NBANDS
        sta m0Band
.m1     lda em1On
        beq .nm1
        lda em1y
        ldy #3
        jsr ProjPtr
        stx m1Band
        sta fm1cur
        jmp .p0
.nm1    lda #NBANDS
        sta m1Band
        ; ---- primera fila de TUERCA (fila 0 = separacion de la banda 0)
.p0     lda ty
        clc
        adc #12
        sta p0end
        TUROW
        jmp ScorePtrs

; CapBand: X = banda -> pone el Capataz en ella con el desfase vertical
CapBand SUBROUTINE
        cpx #5
        bcs .r
        lda ex
        sta fbx1,x
        lda #G_BLANK
        ldy temp
        iny
        beq .st
        lda eHop                ; desfase = fila superior - 14*banda - 2
        sec
        sbc Mul14,x
        sec
        sbc #2
        clc
        adc temp
.st     sta flo1,x
.r      rts
Mul14   .byte 0, 14, 28, 42, 56, 70

; ProjPtr: A = fila superior global, Y = altura (1 o 3)
;          -> X = banda, A = byte bajo del puntero para esa banda
ProjPtr SUBROUTINE
        sty temp2
        ldx #0
.dv     cmp #14
        bcc .k
        sbc #14
        inx
        jmp .dv
.k      sta temp                ; fila dentro de la banda (0..13)
        lda #13
        sec
        sbc temp                ; k = fila local superior
        clc
        adc #1
        sec
        sbc temp2               ; k - h + 1
        sta temp
        lda temp2
        cmp #1
        beq .t1
        cmp #6
        beq .t6
        lda #<ShotTab+16
        .byte $2C
.t1     lda #<ShotTab1+16
        .byte $2C
.t6     lda #<ShotTab6+16
        sec
        sbc temp
        rts

CLOSED_T = 100              ; frames con la boca cerrada; luego 56 abierta (dispara a los 24)

; ContraOpen: C = 1 si CONTRATUERCA tiene la boca abierta (conserva A, X)
ContraOpen SUBROUTINE
        pha
        lda eT
        cmp #CLOSED_T
        pla
        rts

; ---------------------------------------------------------------------
;  Colisiones
; ---------------------------------------------------------------------
FFCollide SUBROUTINE
        ; ---- la bola contra el objeto de su banda
        lda bOn
        cmp #1
        bne .tdj
        bit CXP1FB
        bvs .hitb
.tdj    jmp .td
.hitb   lda #2                  ; la bola se convierte en explosion
        sta bOn
        lda #18
        sta bdx
        lda #$88                ; destello
        sta tmr
        ldx bBand
        lda phase
        cmp #2
        bne .c3
        cpx #5
        bne .nop
        jmp .piece
.nop    stx temp2
        lda eHop
        jsr RowBand
        cpx temp2
        beq .cap
        lda eHop
        clc
        adc #11
        jsr RowBand
        cpx temp2
        beq .cap
        ldx temp2
        jmp .mi
.cap    lda eStun               ; Capataz: no muere, queda frenado y empujado
        cmp #61
        bcs .tdj
        lda #90
        sta eStun
        lda ex
        cmp tx
        bcc .kl
        clc
        adc #12
        cmp #FTX_MAX
        bcc .kk
        lda #FTX_MAX
        bcs .kk
.kl     sec
        sbc #12
        cmp #FTX_MIN
        bcs .kk
        lda #FTX_MIN
.kk     sta ex
        lda #SFX_STUN
        ldx #1
        jsr SfxPlay
        lda #$00
        ldy #$50
        jsr AddScore
        jmp .td
.mi     lda #0
        sta bOn
        sta tmr
        cpx #2                  ; Michi: verguenza
        bne .td
        lda #30
        sta tmr
        lda #SFX_SHAME
        ldx #1
        jsr SfxPlay
        jmp .td
.c3     cpx #5
        beq .turret
        cpx eBand
        bne .td
        jsr ContraOpen
        bcs .dmg
        lda #0                  ; boca cerrada: rebota sin explotar
        sta bOn
        sta tmr
        lda #SFX_CLINC
        ldx #0
        jsr SfxPlay
        jmp .td
.dmg    dec eHP
        lda #8
        sta eFlash
        lda #SFX_BOOM
        ldx #1
        jsr SfxPlay
        lda #$03
        ldy #$00
        jsr AddScore
        jmp .td
.piece  jsr KillCopy
        lda #$02
        ldy #$00
        jsr AddScore
        jmp .td
.turret jsr KillCopy
        lda #$02
        ldy #$50
        jsr AddScore
        lda gMask
        bne .td
        lda #$10                ; las tres torretas: bonus
        ldy #$00
        jsr AddScore
        ; ---- muerte de TUERCA
.td     lda deathT
        bne .r
        lda em0On
        beq .t1
        bit CXM0P               ; bit 6: M0-P0
        bvs .die
.t1     lda em1On
        beq .t2
        bit CXM1P               ; bit 7: M1-P0
        bmi .die
.t2     bit CXPPMM              ; bit 7: P0-P1
        bpl .r
        lda phase
        cmp #2
        bne .t3
        lda eStun               ; recien alcanzado: no hace dano
        cmp #61
        bcs .r
        lda ty                  ; ¿cerca del Capataz?
        sec
        sbc eHop
        bcs .p1
        eor #$FF
        adc #1
.p1     cmp #12
        bcs .r
        lda tx
        sec
        sbc ex
        bcs .p2
        eor #$FF
        adc #1
.p2     cmp #16
        bcs .r
        bcc .die
.t3     lda ty                  ; ¿TUERCA toca la banda del enemigo?
        jsr RowBand
        cpx eBand
        beq .die
        lda ty
        clc
        adc #11
        jsr RowBand
        cpx eBand
        bne .r
.die    lda #150
        sta deathT
        lda #$90                ; destello largo
        sta tmr
        lda #0
        sta bOn
        sta em0On
        sta em1On
        lda #SFX_RUMBLE
        ldx #0
        jsr SfxPlay
        lda #SFX_DEATH
        ldx #1
        jmp SfxPlay
.r      rts

; RowBand: A = fila global -> X = banda
RowBand SUBROUTINE
        ldx #0
.d      cmp #14
        bcc .r
        sbc #14
        inx
        bne .d
.r      rts

; KillCopy: quita la copia alcanzada del grupo de la banda 5
KillCopy SUBROUTINE
        lda #SFX_BOOM
        ldx #1
        jsr SfxPlay
        lda bx
        clc
        adc #FREL_ADJ
        sec
        sbc gx
        bcs .p
        adc #160
.p      lsr
        lsr
        lsr
        lsr
        lsr
        tay
        cpy #3
        bcc .k
        ldy #0
.k      lda gMask
        and CopyClrF,y
        sta gMask
        beq .r
.n      lda gMask               ; la base debe ser una copia viva
        lsr
        bcs .r
        sta gMask
        lda gx
        clc
        adc #32
        cmp #160
        bcc .n1
        sbc #160
.n1     sta gx
        jmp .n
.r      rts

; PhaseEnd: A = fase siguiente; pausa con musica
PhaseEnd SUBROUTINE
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

; ---------------------------------------------------------------------
;  Reglas comunes: mecha, muerte, pausa de fin de fase
; ---------------------------------------------------------------------
FFRules SUBROUTINE
        lda tmr                 ; destello ($80 + n) o verguenza (n)
        beq .t0
        dec tmr
        lda tmr
        cmp #$80
        bne .t0
        lda #0
        sta tmr
.t0     lda endT
        beq .ne
        dec endT
        bne .r
        lda nextPh
        sta phase
.r      rts
.ne     lda deathT
        beq .mech
        dec deathT
        lda deathT
        cmp #60
        bne .r
        dec lives               ; fin de la animacion de muerte
        bne .resp
        lda #$FF
        sta phase
        rts
.resp   lda #72
        sta tx
        lda #40
        sta ty
        lda #0
        sta fvx
        sta fvy
        rts
.mech   inc mechaSub
        lda phase
        sec
        sbc #2
        asl
        ora alert
        tax
        lda mechaSub
        cmp MechaRateF,x
        bcc .al
        lda #0
        sta mechaSub
        dec mecha
        bne .al
        lda phase               ; mecha agotada
        cmp #2
        bne .lost
        lda #1                  ; fase 2: la ojiva queda montada -> fase 3 en alerta
        sta alert
        lda #$83
        jmp PhaseEnd
.lost   dec lives               ; fase 3: CONTRATUERCA huye y el cohete despega
        bne .ag
        lda #$FF
        jmp PhaseEnd
.ag     inc loop
        lda #0
        sta alert
        lda #$81
        jmp PhaseEnd
.al     lda mecha
        cmp #4
        bcs .r2
        lda frame
        and #31
        bne .r2
        lda #SFX_ALARM
        ldx #1
        jmp SfxPlay
.r2     rts

;                fase2  f2alerta fase3  f3alerta
MechaRateF .byte 150,   105,     180,   135

MaskNusF  .byte $10, $10, $10, $12, $10, $14, $10, $16
CopyClrF  .byte %11111110, %11111101, %11111011
BandCol2  .byte $62, $64, $66, $64, $62, $22
BandCol3  .byte $82, $84, $86, $84, $82, $C2
FlashA    .byte $0E, $0E, $0E, $0E, $0E, $0E
FlashB    .byte $2C, $2C, $2C, $2C, $2C, $2C
PinkTab   .byte $36, $36, $36, $36, $36, $36
BoomTabF  .byte G_BOOM1, G_BOOM2, G_BOOM3


; =====================================================================
;  Sprites (12 filas, de abajo arriba): grafico y color en paginas
;  distintas con el mismo desplazamiento.
; =====================================================================
        ALIGN 256
SprG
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
        ; explosion: fogonazo y anillo de fuego
        .byte %00000000,%00011000,%00111100,%01111110
        .byte %11111111,%11111111,%11111111,%11111111
        .byte %01111110,%00111100,%00011000,%00000000
        .byte %00000000,%01000010,%10011001,%01011010
        .byte %00111100,%11100111,%11000011,%11000011
        .byte %11100111,%00111100,%01011010,%10011001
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
        ; Capataz con relleno (para moverse entre bandas)
        ds 14,0
        .byte %01100110,%00100100,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
        ds 14,0
        .byte %11000011,%01000010,%00100100,%00111100
        .byte %10111101,%10111101,%11111111,%01111110
        .byte %00111100,%01011010,%00111100,%00011000
        ds 14,0
        ; explosion: humo
        .byte %00000000,%00000000,%00000000,%00100100
        .byte %01111110,%11111111,%01100110,%00000000
        .byte %01100110,%11011011,%11111111,%01100110

        ALIGN 256
SprC
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $08,$0E,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $0E,$00,$0A,$AE, $0A,$1E,$0E,$0C
        .byte $1C,$36,$04,$06, $08,$00,$44,$44, $44,$1E,$0E,$0C
        .byte $0E,$18,$1A,$1C, $1E,$0E,$0E,$1E, $1C,$1A,$18,$0E
        .byte $0E,$34,$36,$38, $3A,$2C,$2A,$2A, $2C,$3A,$38,$36
        .byte $06,$08,$0E,$0C, $0E,$0E,$0E,$0E, $0C,$08,$0C,$06
        .byte $06,$08,$1E,$02, $1E,$02,$1E,$0A, $0C,$44,$46,$0E
        .byte $04,$06,$C4,$C6, $C8,$C8,$0A,$0A, $0A,$0A,$0E,$0E
        .byte $42,$46,$02,$04, $06,$0E,$04,$44, $04,$02,$06,$04
        .byte $42,$46,$02,$04, $0E,$00,$04,$44, $04,$02,$06,$04
        .byte $0E,$0E,$0E,$0E, $0E,$0E,$0E,$0E, $0E,$0E,$0E,$0E
        ds 14,$0E
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        ds 14,$0E
        .byte $04,$06,$06,$1A, $42,$44,$44,$42, $44,$44,$44,$0E
        ds 14,$0E
        .byte $0E,$0E,$0E,$04, $06,$08,$06,$0E, $06,$08,$0A,$08
