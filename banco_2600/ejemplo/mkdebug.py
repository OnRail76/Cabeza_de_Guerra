#!/usr/bin/env python3
"""Genera ROMs de prueba que empiezan en una fase concreta (uso interno de
verificacion, no forma parte del juego): mkdebug.py 82|83 [alerta]"""
import sys, subprocess
ph = sys.argv[1]
alert = sys.argv[2] if len(sys.argv) > 2 else '1'
s = open('bank0.asm').read()
a = """        lda #$81
        sta phase
        lda #150
        sta tmr
        lda #SFX_START"""
assert s.count(a) == 1
s = s.replace(a, f"""        lda #${ph}
        sta phase
        lda #{alert}
        sta alert
        lda #150
        sta tmr
        lda #SFX_START""")
open(f'/tmp/b0_{ph}.asm', 'w').write(s)
c = open('cdg.asm').read().replace('include "bank0.asm"', f'include "/tmp/b0_{ph}.asm"')
open(f'/tmp/cdg_{ph}.asm', 'w').write(c)
D = '/home/claude/ext/dasm'
r = subprocess.run([f'{D}/bin/dasm', f'/tmp/cdg_{ph}.asm', '-I.', f'-I{D}/machines/atari2600',
                    '-f3', f'-o/tmp/d{ph}.bin'], capture_output=True, text=True)
err = [l for l in r.stdout.splitlines() if 'rror' in l]
print('\n'.join(err) if err else f'/tmp/d{ph}.bin ok')
