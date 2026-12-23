<p align="center"><img src="caratula/CABEZA_DE_GUERRA_Caratula.png" width="420" alt="Carátula CABEZA DE GUERRA para Atari 2600"></p>

# CABEZA DE GUERRA — Atari 2600

**V1.0 · Tony C. Ware · 2026**

¡Una cabeza contra todo un ejército! La corporación CMP Vértice pretende chantajear al mundo con el misil **Juicio Final**. Michi provoca un cruce de cables y **TUERCA**, la cabeza droide de la fábrica, toma conciencia. Ha llegado la hora de frustrar el plan a cañonazos.

## Tres fases

1. **La plataforma:** detén a los droides obreros antes de que llenen el depósito. Michi te ayuda; ¡no le dispares!
2. **La fábrica:** destruye las ojivas y esquiva al Capataz mecánico.
3. **CONTRATUERCA:** elimina las torretas de élite y combate a tu reverso maligno, vulnerable cuando abre la boca.

Cada vuelta aumenta la dificultad.

## Ficha técnica

- **Plataforma:** Atari 2600, NTSC, 1 jugador, joystick izquierdo.
- **ROM:** 16 KB, bancos F6, ensamblador 6502/DASM.
- **Controles:** FIRE o RESET para iniciar. En la primera fase, izquierda/derecha para moverte y FIRE para disparar; combina la palanca para dirigir el disparo. En las fases 2 y 3 hay vuelo libre en ocho direcciones y disparo orientado con la palanca.
- **Emulador:** Stella, cargando `juego/CABEZA_DE_GUERRA_v1.0.bin`.

## Descargas y documentación

En [Releases — V1.0](../../releases/tag/v1.0) encontrarás la ROM, los códigos fuente y la edición completa.

- [ROM para Stella](juego/CABEZA_DE_GUERRA_v1.0.bin)
- [Código fuente](fuentes/)
- [Manual de instrucciones](documentos/CABEZA_DE_GUERRA_v1.0_Instrucciones.pdf)
- [Atlas gráfico](documentos/CABEZA_DE_GUERRA_v1.0_Atlas.pdf)
- [Memoria de desarrollo](documentos/CABEZA_DE_GUERRA_v1.0_Memoria.pdf)
- [Banco de trabajo Atari 2600](banco_2600/)
- [Carátula oficial](caratula/CABEZA_DE_GUERRA_Caratula.png)

## Reconstrucción

Los fuentes originales incluyen `LEEME.txt` con las instrucciones de compilación DASM. Se requiere `vcs.h` y `macro.h` de DASM. El paquete original queda preservado sin modificaciones dentro de `fuentes/`.

**Diseño y dirección: Tony C. Ware.**
