from sprites import FR, colors, rom, pal
def hexc(c): v=pal[(c>>1)&0x7F]; return f'#{v:06x}'
def chips(cs): return ''.join(f'<span class="chip" style="background:{hexc(c)}" title="${c:02X}"></span>' for c in cs)
def frame(k,label,h=26):
    b,g,d=FR[k]; cs=colors(b,g)
    return f'''<figure class="fr"><div class="fbox"><img class="spr" src="spr/fr/{k}.png" style="height:{h}mm"></div>
<figcaption><b>{label}</b><span class="mono">{"doble ancho · " if d else ""}12 filas</span></figcaption></figure>'''
def personaje(nombre, texto, frames, h=26):
    b,g,d=FR[frames[0][0]]
    return f'''<div class="pj"><h3>{nombre}</h3><p>{texto}</p><div class="frs">{''.join(frame(k,l,h) for k,l in frames)}</div>
<div class="paleta">Color por fila del primer fotograma (de arriba abajo): {chips(list(reversed(colors(b,g))))}<span class="mono">{' '.join(f'${c:02X}' for c in reversed(colors(b,g)))}</span></div></div>'''
def bandas(nombre, base, n=6):
    cs=[rom[base+i] for i in range(n)]
    return f'''<tr><td><b>{nombre}</b></td><td>{''.join(f'<div class="banda" style="background:{hexc(c)}"><span>${c:02X}</span></div>' for c in cs)}</td></tr>'''
B1=0x1000; B2=0x2000
def a(bank,addr): return bank+(addr&0xFFF)
cap=lambda f,t: f'<figure class="pc"><img class="cap" src="caps/{f}.png"><figcaption class="pie">{t}</figcaption></figure>'
html=f'''<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>CABEZA DE GUERRA · Atlas</title>
<link rel="stylesheet" href="estilo.css"><style>
@page{{size:210mm 297mm;margin:0}}
.pag{{width:210mm;height:297mm;padding:16mm 16mm 18mm}}
.portada{{background:var(--noche);color:var(--papel);padding:0;display:flex;flex-direction:column}}
.portada .arriba{{padding:18mm 16mm 0}}
.portada .marca{{font-family:"Pixel";font-size:8pt;color:var(--amarillo)}}
.portada h1{{font-size:64pt;line-height:.9;margin-top:8mm;text-transform:uppercase;color:#fff}}
.portada h1 span{{color:var(--amarillo)}}
.portada .sub{{font-family:"Cond";font-weight:700;font-size:18pt;color:var(--cian);margin-top:4mm;text-transform:uppercase}}
.portada .desfile{{flex:1;display:flex;flex-wrap:wrap;align-content:center;justify-content:center;gap:9mm 12mm;padding:0 20mm}}
.portada .desfile img{{height:24mm}}
.portada .abajo{{background:var(--tinta);padding:6mm 16mm;display:flex;justify-content:space-between;font-family:"Pixel";font-size:8pt}}
.pj{{background:#fff;border:.4mm solid var(--linea);padding:4mm 5mm;margin-bottom:5mm;break-inside:avoid}}
.pj h3{{margin-top:0}}
.pj p{{font-size:9pt;color:#444}}
.frs{{display:flex;gap:6mm;flex-wrap:wrap;align-items:flex-end}}
.fr{{margin:0}}
.fbox{{background:#111020;padding:3mm;border-radius:1mm;display:flex;justify-content:center;align-items:flex-end;min-width:22mm}}
.fr figcaption{{font-size:8pt;margin-top:1mm;display:flex;flex-direction:column}}
.fr figcaption .mono{{font-size:7pt;color:var(--gris)}}
.paleta{{margin-top:3mm;font-size:8pt;color:var(--gris)}}
.paleta .mono{{display:block;font-size:7pt;margin-top:1mm}}
.banda{{display:inline-block;width:19mm;height:9mm;margin-right:1mm;position:relative;border-radius:.6mm}}
.banda span{{position:absolute;bottom:.6mm;right:1mm;font-family:"Mono";font-size:7pt;color:#fff;text-shadow:0 0 2px #000}}
.galeria{{display:grid;grid-template-columns:1fr 1fr;gap:5mm}}
.pc{{margin:0}}
.dosc{{display:grid;grid-template-columns:1fr 1fr;gap:5mm}}
</style></head><body>
<section class="pag portada"><div class="arriba"><div class="marca">CARTUCHO PARA ATARI 2600 · 2026</div>
<h1>Cabeza<br>de <span>Guerra</span></h1><div class="sub">Atlas gráfico · versión 1.0</div></div>
<div class="desfile">{''.join(f'<img class="spr" src="spr/fr/{k}.png">' for k in ['tuerca_a','capataz_a','obrero_a','michi_a','bonus_a','boom_2','pieza','torreta','contra_c'])}</div>
<div class="franja"></div><div class="abajo"><span>SPRITES · PALETAS · PANTALLAS</span><span>v1.0</span></div></section>

<section class="pag"><h2><span class="num">01</span>Cómo leer este atlas</h2>
<p class="lead">Todo lo que aparece aquí sale de la ROM v1.0: los sprites se han leído byte a byte de sus tablas y las pantallas son capturas del emulador Stella en NTSC.</p>
<table><tr><th>Concepto</th><th>En CABEZA DE GUERRA</th></tr>
<tr><td>Sprite</td><td>8 píxeles de ancho y 12 filas. Cada fila ocupa 2 líneas de pantalla y tiene su propio color, por eso los personajes son multicolor sin parpadeo.</td></tr>
<tr><td>Doble ancho</td><td>TUERCA y CONTRATUERCA se dibujan a doble ancho (16 píxeles en pantalla).</td></tr>
<tr><td>Fotogramas</td><td>Dos por personaje para andar o latir, más fotogramas de estado: boca abierta, herido, sin carga.</td></tr>
<tr><td>Color</td><td>Valores de la paleta NTSC de la TIA, en hexadecimal ($1C, $44...). Las muestras usan la paleta de Stella.</td></tr>
<tr><td>Bandas</td><td>Seis bandas por pantalla, cada una con su color de fondo. En los impactos gordos todas destellan a la vez.</td></tr>
<tr><td>Rayos</td><td>El disparo de TUERCA es la bola de la TIA; los de los enemigos, misiles. No tienen gráfico propio: la bola toma el color de las columnas y cada misil el de su sprite.</td></tr></table>
<h3>Paleta de fondo por fase</h3>
<table><tr><th style="width:38mm">Tabla</th><th>Bandas, de arriba abajo</th></tr>
{bandas('Fase 1 · plataforma',a(B1,0xf703))}{bandas('Fase 2 · fábrica',a(B2,0xf8c0))}{bandas('Fase 3 · duelo',a(B2,0xf8c6))}
{bandas('Destello A',a(B2,0xf8cc))}{bandas('Destello B',a(B2,0xf8d2))}{bandas('Vergüenza (Michi)',a(B2,0xf8d8))}</table>
<p class="pie">La banda 4 de la fase 1 ($F4) es la de TUERCA. En las fases 2 y 3, la banda de abajo es la zona protegida de las ojivas y las torretas.</p>
<div class="folio">2</div></section>

<section class="pag"><h2><span class="num">02</span>Los protagonistas</h2>
{personaje('TUERCA','El protagonista: una cabeza droide con cañón incorporado que ganó conciencia por un cruce de cables. Cúpula con franja de aviso amarilla, ojos cian y propulsor con llama de dos fotogramas. Abre la boca al disparar y pone ojos en X al recibir daño.',[('tuerca_a','Cerrada A'),('tuerca_b','Cerrada B'),('tuerca_oa','Abierta A'),('tuerca_ob','Abierta B'),('tuerca_h','Herida')],22)}
{personaje('CONTRATUERCA','El reverso malvado de TUERCA: el mismo dibujo con paleta oscura y ojos rojos. Solo recibe daño con la boca abierta.',[('contra_c','Boca cerrada'),('contra_o','Boca abierta')],22)}
<div class="folio">3</div></section>

<section class="pag"><h2><span class="num">03</span>La obra</h2>
{personaje('El Capataz','Dirige a los droides obreros desde la banda de arriba y, en la fábrica, persigue a TUERCA para destruirlo. Dos fotogramas de paso.',[('capataz_a','Paso A'),('capataz_b','Paso B')],20)}
{personaje('Droide obrero','Lleva una carga de combustible a la columna del misil y vuelve sin ella, como en el original.',[('obrero_a','Con carga A'),('obrero_b','Con carga B'),('obrero_va','Sin carga A'),('obrero_vb','Sin carga B')],20)}
{personaje('Michi','El gato que vive en la fábrica y amigo de TUERCA. En la plataforma vacía un nivel de combustible; en la fábrica pasea. Si le disparas, la pantalla se tiñe de rosa.',[('michi_a','Fase 1 A'),('michi_b','Fase 1 B'),('michi_f','Fábrica')],20)}
<div class="folio">4</div></section>

<section class="pag"><h2><span class="num">04</span>Objetos y explosiones</h2>
{personaje('Smiley de bonus','Bonus estático de la fase 1: aparece a ratos en las bandas 2 y 5 y vale 500 puntos.',[('bonus_a','A'),('bonus_b','B')],20)}
<div class="dosc">{personaje('Ojiva','Fase 2. Llegan por la cinta de la banda protegida.',[('pieza','Ojiva')],20)}{personaje('Torreta de élite','Fase 3. Tres copias en la banda de abajo.',[('torreta','Torreta')],20)}</div>
{personaje('Explosión','Tres fotogramas sobre el sprite del que estalla: fogonazo, anillo de fuego y humo. En las ojivas y torretas, que comparten sprite, la explosión es la bola de la TIA palpitando en amarillo y rojo.',[('boom_1','Fogonazo'),('boom_2','Anillo'),('boom_3','Humo')],20)}
<div class="folio">5</div></section>

<section class="pag"><h2><span class="num">05</span>Pantallas de texto</h2>
<div class="galeria">{cap('titulo','Título. Solo el año: un cartucho misterioso.')}{cap('int_fase1','Interludio antes de cada fase, con puntuación y vidas.')}{cap('int_fase2','Interludio en alerta: el aviso aparece en rojo.')}{cap('gameover','Fin de partida con la puntuación final.')}</div>
<div class="folio">6</div></section>

<section class="pag"><h2><span class="num">06</span>Fase 1 · La plataforma</h2>
<div class="galeria">{cap('f1','Partida normal. A los lados, las columnas del depósito de combustible.')}{cap('f1_cohete','Depósito casi lleno: la columna se tiñe de rojo.')}{cap('f1_impacto','Impacto: el fondo destella en naranja...')}{cap('f1_impacto2','...y en blanco, con la explosión sobre el objetivo.')}{cap('f1_muerte','Muerte de TUERCA: fogonazo y destello blanco...')}{cap('f1_muerte2','...anillo de fuego; después, ojos en X y parpadeo.')}</div>
<div class="folio">7</div></section>

<section class="pag"><h2><span class="num">07</span>Fase 2 · La fábrica</h2>
<div class="galeria">{cap('f2','Fábrica tranquila: ojivas abajo, Capataz y Michi.')}{cap('f2_alerta','Fábrica en alerta.')}{cap('f2_pieza','Ojiva alcanzada: destello de bandas y bola de fuego.')}{cap('f2_pieza2','La explosión sigue palpitando tras el destello.')}</div>
<div class="folio">8</div></section>

<section class="pag"><h2><span class="num">08</span>Fase 3 · El duelo</h2>
<div class="galeria">{cap('f3','CONTRATUERCA arriba, torretas de élite abajo.')}{cap('f3_muerte','TUERCA alcanzada junto a CONTRATUERCA.')}{cap('f3_muerte2','Destello largo de la muerte.')}{cap('f3_final','Derrota de CONTRATUERCA: explosiones encadenadas...')}{cap('f3_final2','...con ráfagas de destellos.')}</div>
<div class="folio">9</div></section>
</body></html>'''
open('atlas.html','w').write(html)
