from PIL import Image, ImageDraw
rom=open('/home/claude/cdg/v2/cdg.bin','rb').read()
pal=[int(x,16) for x in open('/home/claude/cdg/libro/pal.txt').read().split()]
def col(c): v=pal[(c>>1)&0x7F]; return ((v>>16)&255,(v>>8)&255,v&255,255)
def spr(bank,g,dbl=False,S=16,n=12):
    o=bank*4096+(g&0xFFF); w=2 if dbl else 1
    im=Image.new('RGBA',(8*S*w,n*S),(0,0,0,0)); d=ImageDraw.Draw(im)
    for r in range(n):
        y=(n-1-r)*S; b=rom[o+r]; cc=col(rom[o+0x100+r])
        for x in range(8):
            if b&(0x80>>x): d.rectangle([x*S*w,y,(x+1)*S*w-1,y+S-1],fill=cc)
    return im
def colors(bank,g,n=12):
    o=bank*4096+(g&0xFFF)+0x100; return [rom[o+r] for r in range(n)]
B1,B2=1,2
FR={ # nombre: (banco, direccion, doble)
 'tuerca_a':(B1,0xf800,1),'tuerca_b':(B1,0xf80c,1),'tuerca_oa':(B1,0xf818,1),'tuerca_ob':(B1,0xf824,1),'tuerca_h':(B1,0xf89c,1),
 'capataz_a':(B1,0xf830,0),'capataz_b':(B1,0xf83c,0),
 'obrero_a':(B1,0xf848,0),'obrero_b':(B1,0xf854,0),'obrero_va':(B1,0xf8a8,0),'obrero_vb':(B1,0xf8b4,0),
 'michi_a':(B1,0xf860,0),'michi_b':(B1,0xf86c,0),'bonus_a':(B1,0xf878,0),'bonus_b':(B1,0xf884,0),
 'boom_1':(B1,0xf8c0,0),'boom_2':(B1,0xf8cc,0),'boom_3':(B1,0xf8d8,0),
 'pieza':(B2,0xf900+96,0),'torreta':(B2,0xf900+108,0),'contra_c':(B2,0xf900+120,1),'contra_o':(B2,0xf900+132,1),
 'michi_f':(B2,0xf900+84,0),
}
if __name__=='__main__':
    import os; os.makedirs('spr/fr',exist_ok=True)
    for k,(b,g,d) in FR.items(): spr(b,g,d).save(f'spr/fr/{k}.png')
    spr(B1,0xf800,1,S=40).save('spr/heroe.png'); spr(B2,0xf900+120,1,S=40).save('spr/villano.png')
    for k,f in [('tuerca','tuerca_a'),('contra','contra_c'),('capataz','capataz_a'),('obrero','obrero_a'),('michi','michi_a'),('bonus','bonus_a'),('pieza','pieza'),('torreta','torreta')]:
        b,g,d=FR[f]; spr(b,g,d).save(f'spr/m_{k}.png')
