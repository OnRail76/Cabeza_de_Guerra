#!/usr/bin/env python3
"""Genera text_data.asm: bloques de texto de 48 px para el kernel de 6 columnas.
Cada bloque: 6 columnas de H bytes (de abajo arriba, filas dobladas) y una
tabla de punteros (lo,hi intercalados) para copiar a sp."""
BIG = {
'A':[" ##### ","##   ##","##   ##","#######","##   ##","##   ##","##   ##"],
'B':["###### ","##   ##","##   ##","###### ","##   ##","##   ##","###### "],
'C':[" ##### ","##   ##","##     ","##     ","##     ","##   ##"," ##### "],
'D':["#####  ","##  ## ","##   ##","##   ##","##   ##","##  ## ","#####  "],
'E':["#######","##     ","##     ","#####  ","##     ","##     ","#######"],
'F':["#######","##     ","##     ","#####  ","##     ","##     ","##     "],
'G':[" ##### ","##   ##","##     ","## ####","##   ##","##   ##"," ######"],
'L':["##     ","##     ","##     ","##     ","##     ","##     ","#######"],
'M':["##   ##","### ###","#######","## # ##","##   ##","##   ##","##   ##"],
'O':[" ##### ","##   ##","##   ##","##   ##","##   ##","##   ##"," ##### "],
'R':["###### ","##   ##","##   ##","###### ","## ##  ","##  ## ","##   ##"],
'S':[" ##### ","##   ##","##     "," ##### ","     ##","##   ##"," ##### "],
'T':["#######","  ###  ","  ###  ","  ###  ","  ###  ","  ###  ","  ###  "],
'U':["##   ##","##   ##","##   ##","##   ##","##   ##","##   ##"," ##### "],
'V':["##   ##","##   ##","##   ##","##   ##"," ## ## "," ## ## ","  ###  "],
'Z':["#######","     ##","    ## ","  ###  "," ##    ","##     ","#######"],
'1':["   ##  ","  ###  ","   ##  ","   ##  ","   ##  ","   ##  "," ######"],
'2':[" ##### ","##   ##","     ##","  #### "," ##    ","##     ","#######"],
'3':[" ##### ","##   ##","     ##","  #### ","     ##","##   ##"," ##### "],
'0':[" ##### ","##   ##","##  ###","## # ##","###  ##","##   ##"," ##### "],
'6':[" ##### ","##     ","##     ","###### ","##   ##","##   ##"," ##### "],
'I':[" ######","  ##   ","  ##   ","  ##   ","  ##   ","  ##   "," ######"],
'N':["##   ##","###  ##","#### ##","## ####","##  ###","##   ##","##   ##"],
'!':["  ##   ","  ##   ","  ##   ","  ##   ","  ##   ","       ","  ##   "],
' ':["       "]*7,
}
SMALL = {
'P':["###","# #","###","#  ","#  "], 'U':["# #","# #","# #","# #","###"],
'L':["#  ","#  ","#  ","#  ","###"], 'S':["###","#  ","###","  #","###"],
'A':["###","# #","###","# #","# #"], 'F':["###","#  ","## ","#  ","#  "],
'I':["###"," # "," # "," # ","###"], 'R':["## ","# #","## ","# #","# #"],
'E':["###","#  ","## ","#  ","###"], 'T':["###"," # "," # "," # "," # "],
'O':["###","# #","# #","# #","###"], 'N':["## ","# #","# #","# #","# #"],
'Y':["# #","# #"," # "," # "," # "], 'C':["###","#  ","#  ","#  ","###"],
'.':["   ","   ","   ","   "," # "], 'W':["# #","# #","###","###","# #"],
'2':["###","  #","###","#  ","###"], '0':["###","# #","# #","# #","###"],
'6':["###","#  ","###","# #","###"], '(':[" # ","#  ","#  ","#  "," # "],
')':[" # ","  #","  #","  #"," # "], ' ':["   "]*5,
}
def rows_big(text):
    text=text.center(6)[:6]
    rows=[]
    for r in range(7):
        line=''.join((BIG[c][r]+' ').ljust(8) for c in text)
        rows.append(line)
    return rows
def rows_small(text):
    text=text.center(12)[:12]
    rows=[]
    for r in range(5):
        line=''.join((SMALL[c][r]+' ').ljust(4) for c in text)
        rows.append(line)
    return rows
def block(label, rows):
    rows2=[]
    for r in rows: rows2 += [r, r]           # filas dobles
    H=len(rows2)
    cols=[]
    for c in range(6):
        col=[]
        for r in reversed(rows2):            # de abajo arriba
            bits=r[c*8:c*8+8]
            col.append(int(''.join('1' if ch=='#' else '0' for ch in bits),2))
        cols.append(col)
    out=[f"{label}"]
    for c,col in enumerate(cols):
        out.append(f"        IF (* & $FF) > {256-len(col)}")
        out.append("        ALIGN 256")
        out.append("        ENDIF")
        out.append(f"{label}_{c} .byte " + ",".join(f"${v:02X}" for v in col))
    return out, H
BLOCKS=[('TX_CABEZA','big','CABEZA'),('TX_DE','big','DE'),('TX_GUERRA','big','GUERRA'),
        ('TX_FASE1','big','FASE 1'),('TX_FASE2','big','FASE 2'),('TX_FASE3','big','FASE 3'),
        ('TX_ALERTA','big','ALERTA'),('TX_GAME','big','GAME'),('TX_OVER','big','OVER'),
        ('TX_BIEN','big','BIEN!'),
        ('TX_PULSA','small','PULSA FIRE'),('TX_YEAR','big','2026')]
lines=["; Generado por tools/gen_text.py: no editar a mano",""]
ptrs=["TextPtrs"]
ids=[]
for i,(lab,kind,txt) in enumerate(BLOCKS):
    rows = rows_big(txt) if kind=='big' else rows_small(txt)
    out,H=block(lab,rows)
    lines+=out
    ids.append(f"{lab}_ID = {i*12}\n{lab}_H = {H}")
    ptrs.append("        .byte " + ",".join(f"<{lab}_{c},>{lab}_{c}" for c in range(6)))
open('text_data.asm','w').write("\n".join(lines+[""]+ptrs+[""]+ids)+"\n")
print("bloques:",len(BLOCKS))
