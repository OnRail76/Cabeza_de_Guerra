// Arnés: carga el núcleo de Stella, ejecuta N frames con un guion de mandos,
// registra las líneas de cada frame y vuelca los frames pedidos a PPM.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <dlfcn.h>
#include "libretro.h"

static unsigned (*h_scan)(void);
static int cur_frame, dump_this; static char outdir[512];
static unsigned frame_w, frame_h;
static int script_n; static struct { int a,b; unsigned mask; } script[4096];
static int dumps[4096], ndumps;

static unsigned mask_for(int f){ unsigned m=0; for(int i=0;i<script_n;i++) if(f>=script[i].a&&f<=script[i].b) m|=script[i].mask; return m; }
static void logcb(enum retro_log_level l,const char*fmt,...){ (void)l;(void)fmt; }
static bool env(unsigned cmd, void*data){
  switch(cmd){
    case RETRO_ENVIRONMENT_GET_LOG_INTERFACE: ((struct retro_log_callback*)data)->log=logcb; return true;
    case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT: return *(enum retro_pixel_format*)data==RETRO_PIXEL_FORMAT_XRGB8888;
    case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY: case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY: *(const char**)data="/tmp"; return true;
    case RETRO_ENVIRONMENT_GET_CAN_DUPE: *(bool*)data=true; return true;
    default: return false;
  }
}
static void video(const void*d,unsigned w,unsigned h,size_t pitch){
  if(!d) return; frame_w=w; frame_h=h;
  if(!dump_this) return;
  char p[600]; snprintf(p,sizeof p,"%s/f%05d.ppm",outdir,cur_frame);
  FILE*f=fopen(p,"wb"); fprintf(f,"P6\n%u %u\n255\n",w,h);
  for(unsigned y=0;y<h;y++){ const unsigned*row=(const unsigned*)((const char*)d+y*pitch);
    for(unsigned x=0;x<w;x++){ unsigned c=row[x]; fputc((c>>16)&255,f); fputc((c>>8)&255,f); fputc(c&255,f);} }
  fclose(f);
}
static void audio(int16_t l,int16_t r){(void)l;(void)r;}
static size_t audiob(const int16_t*d,size_t n){(void)d;return n;}
static void poll(void){}
static int16_t input(unsigned port,unsigned dev,unsigned idx,unsigned id){
  if(port!=0||dev!=RETRO_DEVICE_JOYPAD) return 0; unsigned m=mask_for(cur_frame);
  if(id==RETRO_DEVICE_ID_JOYPAD_MASK) return (int16_t)m; return (m>>id)&1;
}
int main(int argc,char**argv){
  if(argc<6){fprintf(stderr,"uso: harness core.so rom.bin frames guion.txt outdir [frames a volcar...]\n");return 2;}
  int frames=atoi(argv[3]); snprintf(outdir,sizeof outdir,"%s",argv[5]);
  FILE*s=fopen(argv[4],"r"); char ln[256];
  while(s&&fgets(ln,sizeof ln,s)){ int a,b; char bt[64]; if(ln[0]=='#') continue;
    if(sscanf(ln,"%d %d %63s",&a,&b,bt)==3){ unsigned m=0; for(char*c=bt;*c;c++){ switch(*c){
      case 'U':m|=1<<RETRO_DEVICE_ID_JOYPAD_UP;break; case 'D':m|=1<<RETRO_DEVICE_ID_JOYPAD_DOWN;break;
      case 'L':m|=1<<RETRO_DEVICE_ID_JOYPAD_LEFT;break; case 'R':m|=1<<RETRO_DEVICE_ID_JOYPAD_RIGHT;break;
      case 'F':m|=1<<RETRO_DEVICE_ID_JOYPAD_B;break; case 'S':m|=1<<RETRO_DEVICE_ID_JOYPAD_SELECT;break;
      case 'T':m|=1<<RETRO_DEVICE_ID_JOYPAD_START;break; } }
      script[script_n].a=a; script[script_n].b=b; script[script_n].mask=m; script_n++; } }
  if(s) fclose(s);
  for(int i=6;i<argc;i++) dumps[ndumps++]=atoi(argv[i]);
  void*h=dlopen(argv[1],RTLD_NOW); if(!h){fprintf(stderr,"%s\n",dlerror());return 1;}
#define L(n) typeof(&n) p_##n=(typeof(&n))dlsym(h,#n)
  L(retro_set_environment);L(retro_set_video_refresh);L(retro_set_audio_sample);L(retro_set_audio_sample_batch);
  L(retro_set_input_poll);L(retro_get_memory_data);L(retro_set_input_state);L(retro_init);L(retro_load_game);L(retro_run);
  h_scan=(unsigned(*)(void))dlsym(h,"retro_harness_scanlines");
  p_retro_set_environment(env); p_retro_init();
  p_retro_set_video_refresh(video); p_retro_set_audio_sample(audio); p_retro_set_audio_sample_batch(audiob);
  p_retro_set_input_poll(poll); p_retro_set_input_state(input);
  FILE*r=fopen(argv[2],"rb"); fseek(r,0,SEEK_END); long sz=ftell(r); fseek(r,0,SEEK_SET);
  void*buf=malloc(sz); fread(buf,1,sz,r); fclose(r);
  struct retro_game_info gi={argv[2],buf,(size_t)sz,NULL};
  if(!p_retro_load_game(&gi)){fprintf(stderr,"no carga la ROM\n");return 1;}
  char lp[600]; snprintf(lp,sizeof lp,"%s/scanlines.txt",outdir); FILE*lg=fopen(lp,"w");
  int bad=0; snprintf(lp,sizeof lp,"%s/ram.bin",outdir); FILE*rf=fopen(lp,"wb");
  for(cur_frame=0;cur_frame<frames;cur_frame++){
    dump_this=0; for(int i=0;i<ndumps;i++) if(dumps[i]==cur_frame) dump_this=1;
    p_retro_run(); unsigned sl=h_scan(); fprintf(lg,"%d %u\n",cur_frame,sl); fwrite(p_retro_get_memory_data(RETRO_MEMORY_SYSTEM_RAM),1,128,rf);
    if(cur_frame>=2 && sl!=262) bad++;
  }
  fclose(lg); fclose(rf); printf("frames=%d fuera_de_262=%d (tras el arranque) video=%ux%u\n",frames,bad,frame_w,frame_h);
  return bad?3:0;
}
