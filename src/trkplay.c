/* XMPLAY.COM - minimal XM player for MSX turboR (R800) + OPL4 (MoonSound/Shockwave 2MB)
   Hardware voices only (24 OPL4 wave channels); channels beyond are muted (planned: software mix). */
#include <stdint.h>
#include <string.h>
#include "tables.h"
extern uint8_t g_amiga;
uint8_t g_fmt; /* 0=XM, 1=MOD, 2=S3M */
static uint8_t s3m_adlib_ins, s3m_adlib_ch;
#define SMP_RAW_S 0x20
#define SMP_RAW_U 0x40

__sfr __at(0x7E) OREG; __sfr __at(0x7F) ODAT; __sfr __at(0xC4) OSTAT;
__sfr __at(0xC4) FREG0; __sfr __at(0xC5) FDAT0;
__sfr __at(0xC6) FREG1; __sfr __at(0xC7) FDAT1;
__sfr __at(0xE6) TMRL; __sfr __at(0xE7) TMRH;
__sfr __at(0xAA) PPIC; __sfr __at(0xA9) PPIB;
__sfr __at(0x98) VDPD; __sfr __at(0x99) VDPC;

typedef struct { uint8_t a,b; uint16_t de,hl; } regs_t;
extern uint16_t bdos(uint16_t fn, regs_t *r) __sdcccall(0);
extern void put_p2(uint16_t seg) __sdcccall(0);
extern void put_p2s(uint16_t ss) __sdcccall(0);
extern uint16_t get_p2(void) __sdcccall(0);
extern uint16_t all_seg(void) __sdcccall(0);
extern uint16_t all_seg_any(void) __sdcccall(0);
extern void map_init(void) __sdcccall(0);
extern void set_r800(void) __sdcccall(0);
extern void print_req(void) __sdcccall(0);
extern uint8_t get_cpu(void) __sdcccall(0); extern void set_cpu(uint16_t m) __sdcccall(0); extern void fre_seg(uint16_t s) __sdcccall(0);
static uint8_t cpu0=0xFF;
/* every segment allocated while loading a song is logged, so the selector can give them all back before the next song */
/* log lives in load-only page-1 scratch (0x77AE..0x77FF, above the loading bar text, below fbuf): not part of the restored snapshot */
#define nseglog (*(uint8_t*)0x77FF)
#define seglog_seg ((uint8_t*)0xC820)
#define seglog_slt ((uint8_t*)0xC920)
static uint16_t aseg(void){ uint16_t sg; if(nseglog>=96) return 0xFFFF; sg=all_seg_any(); if(sg!=0xFFFF){ seglog_seg[nseglog]=(uint8_t)sg; seglog_slt[nseglog++]=(uint8_t)(sg>>8); } return sg; }
static void free_all(void){ uint8_t k; for(k=0;k<nseglog;k++) fre_seg(seglog_seg[k]|((uint16_t)seglog_slt[k]<<8)); nseglog=0; }
#ifdef DBG
static void dbgc(uint16_t a, char c){ __asm__("di"); VDPC=(uint8_t)a; VDPC=(uint8_t)(a>>8)|0x40; VDPD=c; __asm__("ei"); }
static void dbgst(void);
#define DB(c) dbgc(23*80+79,c)
#define DBW(c) dbgc(23*80+78,c)
#else
#define DB(c)
#define DBW(c)
#endif
extern void set_width80(void) __sdcccall(0);
extern void delta8(uint8_t *p, uint16_t n, uint8_t *acc) __sdcccall(0);
extern void delta16(uint8_t *p, uint16_t nw, uint16_t *acc) __sdcccall(0);
extern uint32_t mul16(uint16_t a, uint16_t b) __sdcccall(0);
static uint32_t mul32x8(uint32_t a, uint8_t b){ return mul16((uint16_t)a,b)+(mul16((uint16_t)(a>>16),b)<<16); }
extern void out8(uint8_t *p, uint16_t n) __sdcccall(0);
extern void in8(uint8_t *p, uint16_t n) __sdcccall(0);
extern void out16be(uint8_t *p, uint16_t nw) __sdcccall(0);
extern void out16hi(uint8_t *p, uint16_t nw) __sdcccall(0);
extern void halve16(uint8_t *p, uint16_t np) __sdcccall(0);
extern void expand8(uint8_t *p, uint16_t n) __sdcccall(0);
volatile uint8_t g_state; volatile uint16_t g_kb;
uint16_t maptab;

#define NHW 24
#define RAMBASE 0x200000UL
#define SMPBASE 0x200600UL
#define RAMEND  0x400000UL
static uint32_t ramend=RAMEND, ramlim=RAMEND; static uint8_t ramkb8; /* ramkb8 = detected RAM in 128 KB blocks */

#define P2 ((uint8_t*)0x8000)

typedef struct {
  uint32_t foff, len, ls, ll;
  uint8_t vol; int8_t fine; uint8_t type; uint8_t pan; int8_t rel; uint8_t shift; uint8_t out16; uint8_t flags;
  uint32_t addr;
  uint32_t mbase; uint8_t mdec;
} smp_t;
#define F_PP 1
#define F_PPFWD 2
#ifndef ARB
#define ARB 0xF0
#endif
#define F_CONV 4
#define F_OK 8
#define F_TRUNC 16
#define F_LONG 32   /* >65536 frames: played in re-pointed windows */
#define F_LOOPED 64
#define F_FM 128
#define FM_MIX 0x12   /* OPL4 FM mix -6 dB L/R for S3M AdLib (matches libopenmpt level) */
typedef struct {
  uint8_t nsmp; uint8_t keymap[96]; uint8_t vpts, vsus, vls, vle, vtype; uint16_t fade;
  uint16_t venv[24];
  smp_t s[16];
  char sname[16][16];
  uint8_t ptype, ppts, psus, pls, ple; uint8_t penv[36]; uint8_t av[4];
} inst_t;

static regs_t R;
static uint8_t fh=0xFF;
#define fbuf ((uint8_t*)0x7800)
extern uint8_t orig_p2;
uint8_t instseg[8];
uint8_t instslt[8];
#define patseg ((uint8_t*)0xC000)
#define patslt ((uint8_t*)0xCB00)
#define patoff ((uint16_t*)0xC100)
#define patrows ((uint16_t*)0xC300)
#define patsize ((uint16_t*)0xC500)
#define order ((uint8_t*)0xC700)
#define fname ((char*)0xC8C0)
#define songname ((char*)0xC900)
static uint16_t songlen, restart, npat, flags, tempo, bpm0; uint16_t nch, ninst;
static uint8_t nsegs;

/* ---------- output ---------- */
static void wr(const char *s, uint16_t n){ R.b=1; R.de=(uint16_t)s; R.hl=n; bdos(0x49,&R); }
static void ps(const char *s){ uint16_t n=0; while(s[n]) n++; wr(s,n); }
static void pn(uint32_t v){ char b[11]; uint8_t i=10; b[10]=0; do{ b[--i]='0'+(uint8_t)(v%10); v/=10; }while(v); ps(b+i); }
static void nl(void){ ps("\r\n"); }

/* ---------- files ---------- */
static uint8_t fopen_(char *nm){ R.a=1; R.de=(uint16_t)nm; if(bdos(0x43,&R)) return 0; fh=R.b; return 1; }
uint32_t ld_rd, ld_tot, ld_mxt; volatile uint8_t ld_pct=0xFF;
static void ld_bar(uint8_t p); void ld_show(void); extern uint32_t ld_nx, ld_st; extern uint8_t ld_base, ld_span, ld_q;
#define ld_phase(B,S,E) do{ ld_base=(B); ld_span=(S); ld_rd=0; ld_tot=(E); ld_st=ld_tot/ld_span; if(!ld_st) ld_st=1; ld_nx=ld_st; ld_q=0; ld_pct=0xFF; ld_show(); if(ld_pct==0xFF){ ld_pct=ld_base; ld_bar(ld_base); } }while(0)
static uint16_t fread_(void *b, uint16_t n){ R.b=fh; R.de=(uint16_t)b; R.hl=n; bdos(0x48,&R); ld_rd+=R.hl; return R.hl; }
static void fseek_(uint32_t o){ R.a=0; R.b=fh; R.de=(uint16_t)(o>>16); R.hl=(uint16_t)o; bdos(0x4A,&R); }
static void fclose_(void){ R.b=fh; bdos(0x45,&R); }
static uint16_t rd16(uint8_t *p){ return p[0]|((uint16_t)p[1]<<8); }
static uint32_t rd32(uint8_t *p){ return rd16(p)|((uint32_t)rd16(p+2)<<16); }

/* ---------- OPL4 ---------- */
volatile uint16_t g_tob, g_tol; static uint16_t g_ntk;
static void wb(void){ uint8_t n=0; while((OSTAT&1) && --n); if(OSTAT&1) g_tob++; }
#ifdef SAFE
static void wl(uint8_t m){ uint16_t n=1024; while((OSTAT&m) && --n); if(OSTAT&m) g_tol++; }
#endif
static uint8_t esc(void){ uint8_t v; __asm__("di"); PPIC=(PPIC&0xF0)|7; v=PPIB; __asm__("ei"); return !(v&4); }
static uint8_t quit, endf, ejump; uint8_t loopf;
static uint8_t tl_pos=0xFF, tl_row, tl_on; static uint32_t tl_t; /* silent-tail auto end */
static uint8_t chk(void){ ld_show(); if(esc()) quit=1; return quit; }
#ifdef SAFE
#define WA() wb()
#define WLA() wl(3)
#else
#define WA()
#define WLA()
#endif
static void wd(uint8_t v){ wb(); ODAT=v; WA(); }
static void ow(uint8_t r, uint8_t v){ __critical { wb(); OREG=r; wb(); ODAT=v; WA(); } }
static void fmw0(uint8_t r, uint8_t v){ __critical { wb(); FREG0=r; wb(); FDAT0=v; } }
static void fmw(uint8_t r, uint8_t v){ __critical { wb(); FREG1=r; wb(); FDAT1=v; } }
static void memaddr(uint32_t a){ ow(2,0x11); ow(3,(uint8_t)(a>>16)&0x3F); ow(4,(uint8_t)(a>>8)); ow(5,(uint8_t)a); wb(); OREG=6; }
static void memend(void){ ow(2,0x10); }
/* sample RAM probe: marker at the end of every 128 KB block, written top-down, read bottom-up; alias or missing RAM breaks the run */
static uint8_t ram_probe(void){ uint8_t k, b[2];
  for(k=16;k--;){ memaddr(0x200000UL+((uint32_t)k<<17)+0x1FFFEUL); wd(0xA5^k); wd(k^0x3C); }
  for(k=0;k<16;k++){ memaddr(0x200000UL+((uint32_t)k<<17)+0x1FFFEUL); in8(b,2); if(b[0]!=(0xA5^k)||b[1]!=(k^0x3C)) break; }
  memend(); return k; }
static void opl_init(void){
  uint8_t c;
  fmw(5,3);
  fmw0(1,0x20);
  for(c=0;c<9;c++){ fmw0(0xB0+c,0); fmw(0xB0+c,0); }
  ow(2,0x10);
  for(c=0;c<NHW;c++){ ow(0x68+c,0x40); ow(0x50+c,0xFF); }
  ow(0xF8,(g_fmt==2 && s3m_adlib_ch)?FM_MIX:0x3F); ow(0xF9,0x00);   /* FM on for S3M AdLib, PCM full */
}
static uint8_t opl_detect(void){
  uint8_t n=0, id;
  while((OSTAT&3) && --n);
  if(OSTAT&3) return 0;
  fmw(5,3);
  wb(); OREG=2; wb(); id=ODAT;
  if((id&0xE0)!=0x20) return 0;
  opl_init();
  return ram_probe();
}

/* ---------- mapper helpers ---------- */
static inst_t *inst_map(uint8_t i){ uint8_t k=i>>4; put_p2s(instseg[k]|((uint16_t)instslt[k]<<8)); return (inst_t*)(0x8000+((uint16_t)(i&15)<<10)); }
extern void pat_map(uint8_t p);
extern uint16_t vis_ss; extern void vis_clr(void); extern void vis_set(uint8_t p, uint8_t r); extern uint8_t vis_tst(uint8_t p, uint8_t r);

/* ---------- load: header, patterns, instruments ---------- */
static uint16_t pat_nomem; static uint8_t inst_nomem, mx_nomem, song_cut; static uint16_t pat_alloc_ss; static uint16_t pat_alloc_off; static uint8_t pat_truncated;
static uint16_t alloc(void){ uint16_t s=aseg(); if(s==0xFFFF){ ps("Out of mapper memory!\r\n"); return 0xFFFF; } nsegs++; return s; }
static uint8_t inst_alloc(uint8_t idx){ uint16_t sg=aseg(); if(sg==0xFFFF) return 0; nsegs++; instseg[idx]=(uint8_t)sg; instslt[idx]=(uint8_t)(sg>>8); return 1; }
static void pat_set(uint8_t p){ patseg[p]=(uint8_t)pat_alloc_ss; patslt[p]=(uint8_t)(pat_alloc_ss>>8); }
static void pat_grow(uint16_t p, uint16_t need){ if(!pat_nomem && pat_alloc_off+need>16384){ uint16_t sg=aseg(); if(sg==0xFFFF) pat_nomem=p+1; else { nsegs++; pat_alloc_ss=sg; pat_alloc_off=0; } } }
static uint8_t pat_trim(void){ uint16_t p; if(pat_nomem){ for(p=0;p<songlen;p++) if(order[p]>=npat || patseg[order[p]]==0xFF) break; if(!p){ ps("Out of mapper memory!\r\n"); return 0; } if(p<songlen){ song_cut=1; songlen=p; } } return 1; }

uint8_t load_patterns(void){
  uint16_t p, n, c, rem, ofs; uint32_t hl;
  pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
  for(p=0;p<npat;p++){ if(chk()) return 0;
    fread_(fbuf,9);
    hl=rd32(fbuf); patrows[p]=rd16(fbuf+5); n=rd16(fbuf+7);
    if(hl>9){ uint16_t k=(uint16_t)hl-9; fread_(fbuf+9,k); }
    if(n>16384){ pat_truncated++; }
    pat_grow(p,n>16384?16384:n);
    if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; rem=n; while(rem){ c=rem>2048?2048:rem; fread_(fbuf,c); rem-=c; } continue; }
    pat_set((uint8_t)p); patoff[p]=pat_alloc_off; patsize[p]=n>16384?16384:n;
    rem=n; ofs=pat_alloc_off;
    while(rem){ c=rem>2048?2048:rem; fread_(fbuf,c); if(ofs<16384){ uint16_t k=c; if(ofs+k>16384) k=16384-ofs; put_p2s(pat_alloc_ss); memcpy(P2+ofs,fbuf,k); } ofs+=c; rem-=c; }
    pat_alloc_off+=patsize[p];
  }
  return 1;
}

static uint32_t fpos;
static uint8_t load_instruments(void){
  uint16_t i, j, ns; uint32_t sz, shs, d; inst_t *I;
  for(i=0;i<ninst;i++){ if(chk()) return 0;
    if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(ninst-i); ninst=i; break; }
    fseek_(fpos);
    fread_(fbuf,4); sz=rd32(fbuf);
    fread_(fbuf+4,(uint16_t)(sz>300?296:sz-4));
    ns=rd16(fbuf+27); if(sz<29) ns=0;
    shs=ns? rd32(fbuf+29):40;
    I=inst_map((uint8_t)i);
    memset(I,0,sizeof(inst_t));
    I->nsmp = ns>16?16:(uint8_t)ns;
    if(ns){
      memcpy(I->keymap,fbuf+33,96);
      for(j=0;j<24;j++) I->venv[j]=rd16(fbuf+129+2*j);
      I->vpts=fbuf[225]; I->vsus=fbuf[227]; I->vls=fbuf[228]; I->vle=fbuf[229]; I->vtype=fbuf[233];
      if(I->vpts>12) I->vpts=12; if(I->vpts<1) I->vtype=0;
      I->fade=rd16(fbuf+239);
      for(j=0;j<12;j++){ I->penv[3*j]=fbuf[177+4*j]; I->penv[3*j+1]=fbuf[178+4*j]; I->penv[3*j+2]=fbuf[179+4*j]; }
      I->ppts=fbuf[226]; I->psus=fbuf[230]; I->pls=fbuf[231]; I->ple=fbuf[232]; I->ptype=fbuf[234];
      if(I->ppts>12) I->ppts=12; if(I->ppts<2) I->ptype=0;
      I->av[0]=fbuf[235]; I->av[1]=fbuf[236]; I->av[2]=fbuf[237]; I->av[3]=fbuf[238];
    }
    fpos+=sz;
    d=fpos+ns*shs;
    for(j=0;j<ns;j++){
      fseek_(fpos+j*shs); fread_(fbuf,40);
      if(j<16){
        smp_t *s; uint8_t k;
        I=inst_map((uint8_t)i); s=&I->s[j];
        s->len=rd32(fbuf); s->ls=rd32(fbuf+4); s->ll=rd32(fbuf+8);
        s->vol=fbuf[12]; s->mdec=0; s->mbase=0; s->fine=(int8_t)fbuf[13]; s->type=fbuf[14]; s->pan=fbuf[15]; s->rel=(int8_t)fbuf[16];
        s->foff=d; s->out16=(fbuf[14]&0x10)?1:0;
        for(k=0;k<15;k++){ char ch=fbuf[18+k]; I->sname[j][k]=(ch<32||ch>126)?' ':ch; } I->sname[j][15]=0; for(k=14;k<15 && I->sname[j][k]==' ';k--) I->sname[j][k]=0;
      }
      d+=rd32(fbuf);
    }
    fpos=d;
  }
  return 1;
}

/* ---------- fitting ---------- */
static uint32_t plan(smp_t *s){
  uint8_t is16=(s->type&0x10)?1:0, lt=s->type&3, sh=s->shift;
  uint32_t fin=s->len>>is16, ls=s->ls>>is16, ll=s->ll>>is16, cut, tot, f, lso, leo, le;
  s->flags&=~(F_PP|F_PPFWD|F_TRUNC|F_LONG|F_LOOPED);
  if(fin==0) return 0;
  if(ll<=2) lt=0;
  if(lt && ls>=fin) lt=0;
  if(lt && ls+ll>fin) ll=fin-ls;
  if(lt==3) lt=2;   /* FT2: both loop bits = ping-pong */
  cut= lt? ls+ll : fin;
  f=cut>>sh; lso=ls>>sh; leo=(ls+ll)>>sh;
  if(lt==2 && leo-lso<4){ lt=1; s->flags|=F_PPFWD; }
  if(lt==0){ le=f; tot=f+16; }
  else { le= lt==2? leo+(leo-lso) : leo; tot=le; s->flags|=F_LOOPED; if(lt==2) s->flags|=F_PP; }
  if(tot>65536UL){ s->flags|=F_LONG;
    if(lt){ uint32_t L=le-lso; tot+= (L<=65535UL)? (65535UL/L)*L : 65536UL; } }
#ifdef HALFL
  if((s->flags&F_LONG) && s->shift<4){ s->shift++; return plan(s); } /* HALFL: downsample long samples to fit one 64K window (no repoint) */
#endif
  return tot<<(s->out16);
}

static uint32_t total_bytes(void){
  uint16_t i; uint8_t j; uint32_t t=0; inst_t *I;
  for(i=0;i<ninst;i++){ I=inst_map((uint8_t)i); for(j=0;j<I->nsmp;j++) t+=plan(&I->s[j]); }
  return t;
}
static uint16_t n_conv, n_half, n_pp, n_ppfwd, n_long; static uint32_t used;
static uint8_t nhalfnames;
typedef char hn_t[16];
#define halfnames ((hn_t*)0xCA70)
static uint8_t fit(void){
  uint32_t avail=ramlim-SMPBASE, t, best; uint16_t i, bi; uint8_t j, bj, pass;
  t=total_bytes();
  for(pass=0; t>avail && pass<2; pass++){
    /* pass 0: 16->8 bit, largest first; pass 1: extra halving, largest first */
    while(t>avail){
      best=0; bi=0; bj=0;
      for(i=0;i<ninst;i++){ inst_t *I=inst_map((uint8_t)i); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; uint32_t b;
        if(pass==0 && !s->out16) continue; if(pass==1 && s->shift>=4) continue;
        b=plan(s); if(b>best){ best=b; bi=i; bj=j; } } }
      if(best==0) break;
      { inst_t *I=inst_map((uint8_t)bi); smp_t *s=&I->s[bj];
        if(pass==0){ s->out16=0; s->flags|=F_CONV; } else s->shift++; }
      t=total_bytes();
    }
  }
  used=t;
  return t<=avail;
}

/* ---------- upload ---------- */
static uint32_t wraddr;
/* prebuilt wave-table headers (RAM header slots 24..127 = wave numbers 408..511), written once at load time */
static uint8_t nhdr=24;
static void hw_hdr(uint32_t ad, uint8_t o16, uint16_t lp, uint16_t en){ uint8_t *a=(uint8_t*)&ad;
  memaddr(0x200000UL+(uint32_t)nhdr*12);
  wd((a[2]&0x3F)|(o16?0x80:0)); wd(a[1]); wd(a[0]); wd(lp>>8); wd((uint8_t)lp); wd((uint8_t)(~en>>8)); wd((uint8_t)~en);
  wd(0); wd(ARB); wd(0); wd(0xFF); wd(0);
  memend(); nhdr++; }
#define GW 0x7000UL
static uint8_t hgok;
#define HGOK hgok
#define OFSN (*(uint8_t*)0x787F)
#define OFSI ((uint8_t*)0x7A00)
#define OFSC ((uint8_t*)0x7B00)
#define OFS_BUF ((uint8_t*)0x7C00)
#define LASTO ((uint8_t*)0x7820)
#define OFS_CNT (*(uint8_t*)0xC980)
#define OFS_MAX 124
static uint8_t hdr_at(smp_t *s, uint32_t q, uint16_t *lp, uint16_t *en){ uint32_t LE=s->len, LS=s->ls, LL=s->ll;
  *lp=0xFFFF; *en=0xFFFF;
  if(!(s->flags&64)){ if(LE+16-q>65536UL) return 0; *en=(uint16_t)(LE+15-q); *lp=*en-7; return 1; }
  if(q<=LS){ if(LE-q>65536UL) return 0; *lp=(uint16_t)(LS-q); *en=(uint16_t)(LE-q-1); return 1; }
  if(!(s->flags&F_LONG)){ *lp=0; *en=(uint16_t)(LE-q-1); return 1; }
  if(LL>65535UL) return 0;
  *lp=0; *en=(uint16_t)((65535UL/LL)*LL-1); return 1; }
static void mkstatic(smp_t *s){ uint32_t L=s->len; uint16_t lp, en; uint8_t *a=(uint8_t*)&s->addr;
  if(!(s->flags&F_OK) || nhdr>=128 || a[3]) return;
  if(s->flags&F_LONG){ en=lp=0xFFFF; } else {
  if(L>>24) return;
  if(s->flags&64){ if(L>65536UL) return; en=(uint16_t)(L-1); lp=(uint16_t)s->ls; }
  else { if(L+16>65536UL) return; en=(uint16_t)(L+15); lp=(uint16_t)(L+8); } /* loop strictly inside the 16 zero frames */
  }
  hw_hdr(s->addr,s->out16,lp,en); a[3]=nhdr-1;
  /* grid windows: window j starts at j*GW frames, slot a[3]+j; foff reused: [0]=last window jl (0=none), [1]=wrap target (0xFF: jl is steady), [2..3]=D at jl */
  { uint8_t j=0, *fo=(uint8_t*)&s->foff; uint32_t q=0, LE=s->len, LS=s->ls, LL=s->ll; uint8_t o16=s->out16;
    s->foff=0xFF00UL;
    if(HGOK && (s->flags&F_LONG)) for(;;){ j++; q+=GW;
      if(nhdr>=128){ fo[0]=0; break; }
      if((s->flags&64) && LL>65535UL && q>=LE){ uint32_t g0=(LS+GW-1)/GW; fo[0]=j-1; fo[1]=(uint8_t)g0; *(uint16_t*)(fo+2)=(uint16_t)(LE-(q-GW)+g0*GW-LS); break; }
      { uint8_t st=hdr_at(s,q,&lp,&en); hw_hdr(s->addr+(q<<o16),o16,lp,en); if(st){ fo[0]=j; break; } } } }
  }
static void mkofs(void){
  uint8_t k, best, i, b, op, m1, ok, o16, *a, *fo; uint16_t d, lp, en; uint32_t q, LE;
  for(k=0; k<OFSN && nhdr<128 && OFS_CNT<OFS_MAX; k++){
    best=0xFF; b=0;
    for(i=0; i<OFSN; i++) if(OFSC[i]>b){ b=OFSC[i]; best=i; }
    if(best==0xFF) break;
    OFSC[best]=0;
    { inst_t *I=inst_map(OFSI[best*2]); uint8_t j; op=OFSI[best*2+1];
      for(j=0; j<I->nsmp && nhdr<128 && OFS_CNT<OFS_MAX; j++){
        smp_t *s=&I->s[j]; a=(uint8_t*)&s->addr;
        if(!(s->flags&F_OK) || !a[3]) continue;
        LE=s->len; o16=s->out16; fo=(uint8_t*)&s->foff; m1=0; ok=0; d=0;
        q=((uint32_t)op<<8)>>s->shift;
        if(q < LE){
          if(hdr_at(s,q,&lp,&en)){ m1=0xFF; ok=1; }
          else if(fo[0]){ uint16_t g=0x7000U, q16=(uint16_t)q; uint8_t j1=1;
            while(j1<fo[0] && q16>=g){ g+=0x7000U; j1++; }
            if(q16>=g){ if(fo[1]!=0xFF){ d=*(uint16_t*)(fo+2)-(q16-g); m1=fo[1]; ok=1; } }
            else { d=g-q16; m1=j1; ok=1; } }
          if(ok){ uint8_t *e=OFS_BUF+(uint16_t)OFS_CNT*6;
            e[0]=a[3]; e[1]=op; e[2]=nhdr; e[3]=m1; e[4]=(uint8_t)d; e[5]=(uint8_t)(d>>8);
            OFS_CNT++; hw_hdr(s->addr+(q<<o16),o16,lp,en); } } } }
  }
}
static void upload(smp_t *s){
  uint8_t is16=(s->type&0x10)?1:0, lt=s->type&3, sh=s->shift, o16=s->out16, bps=o16?2:1;
  uint32_t fin=s->len>>is16, ls=s->ls>>is16, ll=s->ll>>is16, cut, n, fout, i;
  uint16_t got=0;
  if(fin==0) return;
  if(ll<=2) lt=0; if(lt && ls>=fin) lt=0; if(lt && ls+ll>fin) ll=fin-ls; if(lt==3) lt=2; /* FT2: both loop bits = ping-pong */
  cut= lt? ls+ll : fin;
  if(lt){ /* OPL4 loop addresses are 4-byte granular: place the sample so its loop start address is 4-byte aligned */
    uint32_t lb=((ls>>sh)<<o16); wraddr+=(uint32_t)((4-(uint8_t)((wraddr+lb)&3))&3); }
  s->addr=wraddr;
  if(wraddr+plan(s)>ramlim){ s->flags&=~F_OK; ld_rd+=s->len; return; }
  fseek_(s->foff);
  memaddr(wraddr);
  fout=0;
  { uint32_t rem=cut<<is16; uint8_t a8=0; uint16_t a16=0;
    while(rem){ if(chk()){ memend(); return; }
      uint16_t lim=(sh && !is16)?1024:2048; uint16_t c=rem>lim?lim:(uint16_t)rem; uint16_t nf;
      got=fread_(fbuf,c); if(!got) break; got&=is16?0xFFFE:0xFFFF; rem-=c;
      nf=got>>is16;
      if(s->type&SMP_RAW_U){ uint16_t ui; if(is16){ for(ui=1;ui<got;ui+=2) fbuf[ui]^=0x80; } else { for(ui=0;ui<got;ui++) fbuf[ui]^=0x80; } } else if(!(s->type&SMP_RAW_S)){ if(is16) delta16(fbuf,nf,&a16); else delta8(fbuf,nf,&a8); }
#if defined(FADE) || defined(OFSZ) || defined(HEAD)
      { uint16_t i; int16_t *w=(int16_t*)fbuf; int8_t *b=(int8_t*)fbuf;
        if(is16) for(i=0;i<nf;i++){ int16_t v=w[i]; w[i]=v-(v>>3); } /* HEAD: -1.2 dB headroom on 16-bit (no full-scale/-32768) */
        if(fout==0){
#ifdef OFSZ
          { uint16_t n=nf<64?nf:64, z; /* OFSZ: silence until the first zero crossing */
            if(is16){ for(z=1;z<n && ((w[z]^w[0])>=0) && w[z];z++); for(i=0;i<z;i++) w[i]=0; }
            else { for(z=1;z<n && ((b[z]^b[0])>=0) && b[z];z++); for(i=0;i<z;i++) b[i]=0; } }
#endif
          { uint16_t n=nf<32?nf:32; /* FADE: 32-frame linear fade-in at sample start */
            if(is16) for(i=0;i<n;i++) w[i]=(int16_t)(((int32_t)w[i]*(int16_t)i)>>5);
            else for(i=0;i<n;i++) b[i]=(int8_t)(((int16_t)b[i]*(int16_t)i)>>5); }
        } }
#endif
      wb(); OREG=6;
      if(!sh){
        if(!is16) out8(fbuf,nf); else if(o16) out16be(fbuf,nf); else out16hi(fbuf,nf);
        fout+=nf;
      } else {
        uint8_t k;
        if(!is16) expand8(fbuf,nf);
        for(k=0;k<sh;k++){ halve16(fbuf,nf>>1); nf>>=1; }
        if(o16) out16be(fbuf,nf); else out16hi(fbuf,nf);
        fout+=nf;
      }
      g_kb++;
    }
  }
  if(lt==0){ uint32_t F=fout; for(i=0;i<16*bps;i++) wd(0); fout+=16; s->len=F; s->ls=0; s->ll=0; }
  else if(s->flags&F_PP){
    /* reversed copy of loop (le-2 .. ls+1) via readback */
    uint32_t lso=ls>>sh, leo=(ls+ll)>>sh, hi=leo, lo=lso; /* mirror: frames leo-1 down to lso */
    uint32_t w=wraddr+fout*bps;
    while(hi>lo){
      uint16_t k=(uint16_t)((hi-lo)>(2048/2)?(2048/2):(hi-lo)); uint16_t q;
      memaddr(s->addr+(hi-k)*bps); in8(fbuf,k*bps); chk();
      memaddr(w);
      for(q=k;q>0;q--){ if(bps==2){ wd(fbuf[2*q-2]); wd(fbuf[2*q-1]); } else wd(fbuf[q-1]); }
      w+=k*bps; fout+=k; hi-=k;
    }
  }
  if(lt){ uint32_t LS=ls>>sh, LE=fout, LL=LE-LS;
    s->len=LE; s->ls=LS; s->ll=LL;
    if(s->flags&F_LONG){ /* periodic extension of the loop after LE so any window start inside the loop sees continuous data */
      uint32_t ext=(LL<=65535UL)?(65535UL/LL)*LL:65536UL, src=LS, w=wraddr+fout*bps;
      while(ext){ uint16_t k=(uint16_t)(ext>1024?1024:ext), q, nb; if(LE-src<k) k=(uint16_t)(LE-src); nb=k*bps;
        memaddr(s->addr+src*bps); in8(fbuf,nb); chk();
        memaddr(w); out8(fbuf,nb);
        w+=nb; fout+=k; ext-=k; src+=k; if(src>=LE) src=LS; g_kb++; }
    } }
  memend();
  wraddr+=fout*bps; if(wraddr&1) wraddr++;
  s->flags|=F_OK;
}

/* ---------- player ---------- */
typedef struct {
  uint8_t has;
  uint8_t vtype,vpts,vsus,vls,vle; uint16_t fadeout;
  uint8_t inst, note, keyon, vol, pan, envv, trig, cutt, dtick, dnote, dinst, dvol;
  int16_t period, target, outp; uint16_t fade, etick, offs; uint16_t elast; int16_t eacc, eslope; uint8_t eseg;
  uint8_t eff, par, volc;
  uint8_t m_pu, m_pd, m_tp, m_vs, m_vd, vpos, m_vol, m_off, m_fpu, m_fpd, m_fvu, m_fvd, m_gvs;
  int16_t hw_x; uint8_t hw_tl, hw_pan, active, arp;
  uint32_t hq, ppos, r16; uint16_t tlast; uint8_t steady;
  uint8_t v, mx, est, quiet;
  smp_t s; uint8_t xact,fpan;
  uint8_t ptype,ppts,psus,pls,ple,pseg,pval; uint16_t ptick; int16_t pacc,pslope;
  uint8_t avt,avsw,avd,avr,avpos; uint16_t avamp,avinc;
  uint8_t kt,m_pan,m_rtg,rcnt,m_x1,m_x2,m_trs,m_trd,tpos,m_tor,tcnt,wav,gls; int8_t trv; uint8_t toff;
  uint16_t venv[24]; uint8_t penv[36];
} chan_t;
typedef char chk_ch[(sizeof(chan_t)==0xEC)?1:-1]; typedef char chk_in[(sizeof(inst_t)==981)?1:-1];
#define MAXCH 32
/* CH[] and FNT[] live over the load-time code (load_patterns..upload), dead once playback starts */
extern const uint16_t ovl_base; extern void put_p1(uint16_t) __sdcccall(0); extern uint16_t get_p1(void) __sdcccall(0); extern void seg_decomp(uint16_t seg, uint16_t src, uint16_t dst) __sdcccall(0);
extern void seg_dup(uint16_t dst, uint16_t src) __sdcccall(0);
extern uint16_t pl_off, fm_off, fs_off;
static uint8_t orig_p1, ps_seg;
#define OVL ovl_base
#define CH ((chan_t*)OVL)
#define FNT ((uint16_t*)(OVL+MAXCH*sizeof(chan_t)))
uint8_t tick, gvol; static uint8_t speed, row, pdelay, nhw; uint8_t pos;
static uint16_t bpm, tper;
volatile uint16_t g_ticks, g_rows; volatile uint8_t g_pos, g_row, g_bpm, g_speed;
uint16_t play_secs, song_secs; uint32_t play_acc;
static int8_t jump_pos; static int16_t brk_row;
uint8_t *ppos; uint16_t pend;
static uint8_t ploop_row, ploop_cnt;

/* ---------- software mixer (channels beyond the OPL4 voices) ---------- */
extern void mixrun(void) __sdcccall(0);
extern void post16(void) __sdcccall(0);
extern void buildtab(void) __sdcccall(0);
extern uint16_t mv_src, mv_frac, mv_sf, mv_acc; extern uint8_t mv_si, mv_n, mv_th;
#define ACCB 0x7C00
#define EMG 0
#define g_p ((volatile uint32_t*)0x7D00)
#define g_q ((volatile uint16_t*)0x7D80)
uint8_t nchp;
uint8_t ch_fl[32]; uint16_t vaddr[32]; uint8_t vw, vg, vl, vt, vdirty, fl_any; uint8_t vis_on=1; uint8_t t_prev;
volatile uint16_t g_tmax; volatile uint32_t g_tsum;
extern void trk_acc(chan_t *c); extern void hw_pitch_f(chan_t *c);
#define INITPAN ((uint8_t*)0xC800)
#define CHV ((uint8_t*)0xC880)
static uint8_t init_gvol=64;
#define LASTI ((uint8_t*)0x7800)
#define PLN ((uint8_t*)0x7900)
static uint8_t hasB;
static void scan(void){ uint16_t oi, p, r, lim; uint8_t c;
  for(c=0;c<MAXCH;c++){ LASTI[c]=0; LASTO[c]=0; }
  for(p=0;p<npat;p++) PLN[p]=0xFF;
  OFSN=0; lim=g_fmt==1?songlen:npat;
  for(oi=0;oi<lim;oi++){ uint8_t *q; uint16_t left; p=g_fmt==1?order[oi]:oi; if(p>=npat || patseg[p]==0xFF) continue; left=patsize[p]; ld_rd=(uint32_t)oi<<8; chk(); pat_map((uint8_t)p); q=P2+patoff[p];
    PLN[p]=0xFF;
    for(r=0;r<patrows[p] && left;r++) for(c=0;c<nch && left;c++){ uint8_t note=0, ins=0, vc=0, fx=0, par=0, b=*q++; left--;
      if(b&0x80){ if(b&1){note=*q++;left--;} if(b&2){ins=*q++;left--;} if(b&4){vc=*q++;left--;} if(b&8){fx=*q++;left--;} if(b&16){par=*q++;left--;} }
      else { note=b; ins=*q; vc=q[1]; fx=q[2]; par=q[3]; q+=4; left-=4; }
      if(c<MAXCH){ if(ins) LASTI[c]=ins; if(fx==9){ if(par) LASTO[c]=par; if(note>=1 && note<=96 && LASTI[c] && LASTI[c]<=ninst && LASTO[c]){ uint8_t ii=LASTI[c]-1, op=LASTO[c], k; for(k=0;k<OFSN;k++) if(OFSI[k*2]==ii && OFSI[k*2+1]==op){ if(OFSC[k]<255) OFSC[k]++; goto ofs_d; } if(OFSN<128){ OFSI[OFSN*2]=ii; OFSI[OFSN*2+1]=op; OFSC[OFSN]=1; OFSN++; } ofs_d:; } } }
      if(fx==0x0B) hasB=1; if(note>=1 && note<=96) PLN[p]=(uint8_t)r;
    } }
}
#define CH_FM ((uint8_t*)0xC981)
static void vx_setup(void){ uint8_t c, np=0, v=0;
  nchp= nch>MAXCH? MAXCH:(uint8_t)nch;
  for(c=0;c<nchp;c++) if(g_fmt!=2 || CH_FM[c]==0xFF) np++;
  /* <=22 PCM channels: fixed voices, voice 22 free for handover; FM channels get 0x80|fm_slot (OPL3 0..17) */
  for(c=0;c<nchp;c++){
    if(g_fmt==2 && CH_FM[c]!=0xFF) CHV[c]=0x80|CH_FM[c];
    else { CHV[c]= np>22 ? (v<22?v:23) : v; v++; }
  }
}
static void vram_str(uint16_t addr, const char *s);
uint32_t ld_nx, ld_st; uint8_t ld_base, ld_span, ld_q;
static void ld_bar(uint8_t p){ char *b=(char*)0xCAB0; uint8_t i, n;
  n=(uint8_t)((p*60u)/100); memcpy(b,"Loading [",9);
  for(i=0;i<60;i++) b[9+i]=i<n?'#':'.'; b[69]=']'; b[70]=' ';
  b[71]=p>=100?'1':' '; b[72]=p>=10?'0'+(p/10)%10:' '; b[73]='0'+p%10; b[74]='%'; b[75]=0;
  vram_str(23*80,b); }
void ld_show(void){ uint8_t q;
  if(ld_rd<ld_nx || ld_q>=ld_span) return;
  while(ld_rd>=ld_nx && ld_q<ld_span){ ld_q++; ld_nx+=ld_st; }
  q=ld_base; q+=ld_q; ld_pct=q; ld_bar(q); }

const uint16_t mod_per[12]={1712,1616,1525,1440,1357,1281,1209,1141,1077,1017,961,907};
static uint8_t mod_tag(uint8_t *t){
  if((t[0]=='M'&&(t[1]=='.'||t[1]=='!'||t[1]=='&')&&t[2]=='K'&&(t[3]=='.'||t[3]=='!'))||
     (t[0]=='N'&&t[1]=='.'&&t[2]=='T'&&t[3]=='.')||
     (t[0]=='F'&&t[1]=='L'&&t[2]=='T'&&t[3]=='4')) return 4;
  if((t[0]=='O'&&t[1]=='C'&&t[2]=='T'&&t[3]=='A')||
     (t[0]=='C'&&t[1]=='D'&&t[2]=='8'&&t[3]=='1')||
     (t[0]=='F'&&t[1]=='L'&&t[2]=='T'&&t[3]=='8')) return 8;
  if(t[0]=='T'&&t[1]=='D'&&t[2]=='Z'&&t[3]>='1'&&t[3]<='3') return t[3]-'0';
  if(t[1]=='C'&&t[2]=='H'&&t[3]=='N'&&t[0]>='1'&&t[0]<='9') return t[0]-'0';
  if(t[2]=='C'&&t[3]=='H'&&t[0]>='1'&&t[0]<='3'&&t[1]>='0'&&t[1]<='9'){
    uint8_t n=(t[0]-'0')*10+(t[1]-'0'); if(n>=10&&n<=32) return n; }
  return 0;
}
static uint8_t mod_note(uint16_t p){
  uint8_t oct=2, best=0, i; uint16_t bd=0xFFFF;
  if(!p) return 0;
  while(p<882 && oct<7){ p<<=1; oct++; }
  while(p>1762 && oct>0){ p>>=1; oct--; }
  for(i=0;i<12;i++){ uint16_t d=p>mod_per[i]?p-mod_per[i]:mod_per[i]-p; if(d<bd){ bd=d; best=i; } }
  { uint8_t n=1+oct*12+best; return n>96?96:n; }
}
static uint8_t load_xm(void){
  uint8_t k; uint16_t q;
  for(k=0;k<20;k++){ char ch=fbuf[17+k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
  songlen=rd16(fbuf+64); restart=rd16(fbuf+66); nch=rd16(fbuf+68); npat=rd16(fbuf+70); ninst=rd16(fbuf+72); flags=rd16(fbuf+74); g_amiga=!(flags&1); tempo=rd16(fbuf+76); bpm0=rd16(fbuf+78);
  if(ninst>128) ninst=128; if(npat>256) npat=256; if(songlen>256) songlen=256;
  for(q=0;q<256;q++) order[q]=fbuf[80+q];
  fpos=60+rd32(fbuf+60); fseek_(fpos);
  ld_phase(0,100,ld_tot); ps("Loading patterns...\r\n");
  if(!load_patterns()) return 0;
  if(!pat_trim()) return 0;
  { R.a=1; R.b=fh; R.de=0; R.hl=0; bdos(0x4A,&R); fpos=((uint32_t)R.de<<16)|R.hl; }
  ps("Loading instruments...\r\n");
  if(!load_instruments()) return 0;
  return 1;
}
static uint8_t load_mod(uint8_t mnch){
  uint16_t i, p, r, c; uint8_t k; uint32_t d;
  fseek_(0); fread_(fbuf,1084);
  for(k=0;k<20;k++){ char ch=fbuf[k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
  songlen=fbuf[950]; if(!songlen||songlen>128) songlen=128;
  restart=fbuf[951]; if(restart>=songlen) restart=0;
  nch=mnch; ninst=31; flags=0; g_amiga=1; tempo=6; bpm0=125;
  npat=0;
  for(i=0;i<128;i++){ order[i]=fbuf[952+i]; if(order[i]>=npat) npat=order[i]+1; }
  for(i=128;i<256;i++) order[i]=0;
  if(npat>256) npat=256;
  ld_phase(0,100,ld_tot);
  ps("Loading instruments...\r\n");
  d=1084UL+(uint32_t)npat*(uint32_t)nch*256UL;
  for(i=0;i<31;i++){
    inst_t *I; smp_t *s; uint8_t *sh=fbuf+20+i*30; uint32_t sl, ls, ll; int8_t ft;
    if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(31-i); ninst=i; break; }
    I=inst_map((uint8_t)i);
    { uint8_t *z=(uint8_t*)I; for(p=0;p<sizeof(inst_t);p++) z[p]=0; }
    sl=((uint32_t)sh[22]<<9)|((uint32_t)sh[23]<<1);
    ls=((uint32_t)sh[26]<<9)|((uint32_t)sh[27]<<1);
    ll=((uint32_t)sh[28]<<9)|((uint32_t)sh[29]<<1);
    I->nsmp=sl?1:0;
    s=&I->s[0];
    s->len=sl; s->ls=ls; s->ll=ll;
    s->vol=sh[25]>64?64:sh[25];
    ft=(int8_t)(sh[24]&15); if(ft>=8) ft-=16;
    s->fine=(int8_t)(ft<<4);
    s->type=SMP_RAW_S | ((sl && ll>2 && ls<sl)?1:0);
    s->pan=128; s->rel=0; s->out16=0; s->foff=d;
    for(k=0;k<15;k++){ char ch=sh[k]; I->sname[0][k]=(ch<32||ch>126)?' ':ch; } I->sname[0][15]=0;
    for(k=14;k<15 && I->sname[0][k]==' ';k--) I->sname[0][k]=0;
    d+=sl;
  }
  ps("Loading patterns...\r\n");
  pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
  fseek_(1084);
  for(p=0;p<npat;p++){
    uint16_t maxp=(uint16_t)nch*320; uint16_t ofs;
    if(chk()) return 0;
    pat_grow(p,maxp);
    patrows[p]=64;
    if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; fseek_(1084UL+(uint32_t)(p+1)*(uint32_t)nch*256UL); continue; }
    pat_set((uint8_t)p); patoff[p]=pat_alloc_off; ofs=pat_alloc_off;
    for(r=0;r<64;r++){
      fread_(fbuf,(uint16_t)nch*4);
      put_p2s(pat_alloc_ss);
      for(c=0;c<nch;c++){
        uint8_t *q=fbuf+c*4;
        uint8_t ins=(q[0]&0xF0)|(q[2]>>4);
        uint16_t per=((uint16_t)(q[0]&0x0F)<<8)|q[1];
        uint8_t fx=q[2]&0x0F, par=q[3];
        uint8_t note=per?mod_note(per):0;
        uint8_t m=0x80;
        if(fx==0x0E && (par&0xF0)==0x80){ fx=0x08; par=(par&0x0F)*17; }
        if(note) m|=1;
        if(ins) m|=2;
        if(fx||par) m|=8;
        if(par) m|=16;
        if(ofs<16384) P2[ofs++]=m;
        if((m&1)&&ofs<16384) P2[ofs++]=note;
        if((m&2)&&ofs<16384) P2[ofs++]=ins;
        if((m&8)&&ofs<16384) P2[ofs++]=fx;
        if((m&16)&&ofs<16384) P2[ofs++]=par;
      }
    }
    patsize[p]=ofs-pat_alloc_off;
    pat_alloc_off=ofs;
  }
  if(!pat_trim()) return 0;
  return 1;
}


const uint16_t s3m_semi[13]={8363,8860,9387,9945,10537,11163,11827,12530,13275,14065,14901,15787,16726};
/* S3M cmd 1..24 -> internal XM fx (0xFF = special/none) */
const uint8_t s3m_fxt[25]={
  0xFF, 0x22, 0x0B, 0x0D, 0x0A, 0x02, 0x01, 0x03, 0x04,
  0x1D, 0x00, 0x06, 0x05, 0xFF, 0xFF, 0x09, 0xFF, 0x1B,
  0x07, 0xFE, 0x23, 0xFF, 0x10, 0xFF, 0xFD
};
#define S3_CHM ((uint8_t*)0xC9A8)
#define S3_RN  ((uint8_t*)0xC9C8)
#define S3_RI  ((uint8_t*)0xC9E8)
#define S3_RV  ((uint8_t*)0xCA08)
#define S3_RE  ((uint8_t*)0xCA28)
#define S3_RP  ((uint8_t*)0xCA48)
#define S3_BI  (*(uint16_t*)0xCA68)
#define S3_BL  (*(uint16_t*)0xCA6A)
#define S3_REM (*(uint16_t*)0xCA6C)
static uint8_t s3m_get(void){
  if(S3_BI>=S3_BL){
    uint16_t g=S3_REM>2048?2048:S3_REM;
    if(!g) return 0;
    S3_BL=fread_(fbuf,g); S3_REM-=g; S3_BI=0;
    if(!S3_BL) return 0;
  }
  return fbuf[S3_BI++];
}
static void s3m_c2spd(uint32_t c2, int8_t *rel, int8_t *fine){
  int16_t semi=0; uint8_t st=0; int16_t f128;
  if(!c2) c2=8363;
  while(c2<8363 && semi>-60){ c2<<=1; semi-=12; }
  while(c2>=16726 && semi<60){ c2>>=1; semi+=12; }
  while(st<11 && c2>=s3m_semi[st+1]) st++;
  f128=(int16_t)(((c2-s3m_semi[st])<<7)/(s3m_semi[st+1]-s3m_semi[st]));
  if(f128>=64){ st++; f128-=128; }
  semi+=st;
  if(semi<-96) semi=-96; if(semi>96) semi=96;
  *rel=(int8_t)semi; *fine=(int8_t)f128;
}
static void s3m_fx(uint8_t cmd, uint8_t info, uint8_t *fx, uint8_t *par){
  uint8_t m;
  *fx=0; *par=0;
  if(cmd>24) return;
  m=s3m_fxt[cmd];
  if(m==0xFF) return;
  if(m<0xFD){ *fx=m; *par=info; return; }
  if(m==0xFD){ *fx=0x08; *par=(info==0xA4)?128:(info>=0x80?255:(uint8_t)(info<<1)); return; }
  /* Sxy extended */
  { uint8_t hi=info&0xF0, lo=info&0x0F;
    if(hi==0x80){ *fx=0x08; *par=lo*17; return; }
    if(hi==0x10) hi=0x30;
    else if(hi==0x30) hi=0x40;
    else if(hi==0x40) hi=0x70;
    else if(hi==0xB0) hi=0x60;
    else if(hi!=0xC0 && hi!=0xD0 && hi!=0xE0) return;
    *fx=0x0E; *par=hi|lo;
  }
}
static uint8_t load_s3m(void){
  uint16_t ordNum, insNum, patNum, ffi, i, p, r, c;
  uint8_t stereo, dp, k;
  uint32_t ins_pp_off, pat_pp_off, pan_off;
  for(k=0;k<20;k++){ char ch=fbuf[k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
  ordNum=rd16(fbuf+32); insNum=rd16(fbuf+34); patNum=rd16(fbuf+36);
  ffi=rd16(fbuf+42);
  init_gvol=fbuf[48]>64?64:fbuf[48];
  tempo=fbuf[49]?fbuf[49]:6;
  bpm0=fbuf[50]>=32?fbuf[50]:125;
  stereo=(fbuf[51]&0x80)?1:0;
  dp=fbuf[53];
  flags=0; g_amiga=1; restart=0;
  s3m_adlib_ins=0; s3m_adlib_ch=0;
  nch=0;
  for(k=0;k<32;k++){
    uint8_t cs=fbuf[64+k];
    if(cs>=128 || cs>29){ S3_CHM[k]=0xFF; continue; }
    if(cs>=16){
      if(nch<MAXCH && s3m_adlib_ch<18){
        S3_CHM[k]=(uint8_t)nch;
        CH_FM[nch]=s3m_adlib_ch++;
        INITPAN[nch]=128;
        nch++;
      } else S3_CHM[k]=0xFF;
      continue;
    }
    if(nch<MAXCH){
      S3_CHM[k]=(uint8_t)nch;
      CH_FM[nch]=0xFF;
      INITPAN[nch]=stereo?(cs<8?0x30:0xD0):128;
      nch++;
    } else S3_CHM[k]=0xFF;
  }
  if(!nch){ ps("No channels in S3M\r\n"); return 0; }
  ninst=insNum>128?128:insNum;
  npat=patNum>256?256:patNum;
  ins_pp_off=96UL+ordNum;
  pat_pp_off=ins_pp_off+(uint32_t)insNum*2;
  pan_off=pat_pp_off+(uint32_t)patNum*2;
  fseek_(96);
  { uint16_t toread=ordNum>256?256:ordNum, sl=0;
    fread_(fbuf,toread);
    for(i=0;i<toread;i++){
      uint8_t o=fbuf[i];
      if(o==0xFF) break;
      if(o==0xFE) continue;
      if(o<npat && sl<256) order[sl++]=o;
    }
    songlen=sl;
    for(i=sl;i<256;i++) order[i]=0;
  }
  if(!songlen){ ps("Empty S3M order list\r\n"); return 0; }
  if(dp==0xFC && stereo){
    fseek_(pan_off); fread_(fbuf,32);
    for(k=0;k<32;k++) if(S3_CHM[k]!=0xFF && (fbuf[k]&0x20)) INITPAN[S3_CHM[k]]=(fbuf[k]&0x0F)*17;
  }
  ld_phase(0,100,ld_tot);
  ps("Loading instruments...\r\n");
  for(i=0;i<ninst;i++){
    uint16_t pp; inst_t *I; smp_t *s; uint8_t typ;
    if(chk()) return 0;
    if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(ninst-i); ninst=i; break; }
    I=inst_map((uint8_t)i);
    memset(I,0,sizeof(inst_t));
    fseek_(ins_pp_off+(uint32_t)i*2); fread_(fbuf,2); pp=rd16(fbuf);
    if(!pp) continue;
    fseek_((uint32_t)pp<<4); fread_(fbuf,80);
    typ=fbuf[0];
    if(typ>=2 && typ<=7){
      uint8_t *sp;
      s3m_adlib_ins++;
      I->nsmp=1; s=&I->s[0]; sp=(uint8_t*)s;
      memcpy(sp,fbuf+16,4); memcpy(sp+8,fbuf+20,7);
      s->vol=fbuf[28]>64?64:fbuf[28];
      s->pan=128; s->flags=F_FM;
      s3m_c2spd(rd32(fbuf+32),&s->rel,&s->fine);
      s->addr=rd16(fbuf+32);   /* FM: raw C2SPD (low 16 bits) for exact FM pitch; 0 = default 8363 (S_addr unused for FM) */
      continue;
    }
    if(typ!=1 || fbuf[30]) continue;
    {
      uint32_t mseg=(((uint32_t)fbuf[13]<<16)|rd16(fbuf+14))<<4;
      uint32_t sl=rd32(fbuf+16), lb=rd32(fbuf+20), le=rd32(fbuf+24), c2=rd32(fbuf+32);
      uint8_t sf=fbuf[31], is16=(sf&4)?1:0;
      I->nsmp=sl?1:0;
      s=&I->s[0];
      s->len=sl<<is16; s->ls=lb<<is16; s->ll=(le>lb)?((le-lb)<<is16):0;
      s->vol=fbuf[28]>64?64:fbuf[28];
      s->pan=128; s->out16=is16; s->foff=mseg;
      s->type=(ffi==1?SMP_RAW_S:SMP_RAW_U) | (is16?0x10:0) | (((sf&1)&&sl&&s->ll>2&&s->ls<s->len)?1:0);
      s3m_c2spd(c2,&s->rel,&s->fine);
      for(k=0;k<15;k++){ char ch=fbuf[48+k]; I->sname[0][k]=(ch<32||ch>126)?' ':ch; } I->sname[0][15]=0;
      for(k=14;k<15 && I->sname[0][k]==' ';k--) I->sname[0][k]=0;
    }
  }
  ps("Loading patterns...\r\n");
  pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
  for(p=0;p<npat;p++){
    uint16_t pp, plen, ofs, maxp=(uint16_t)nch*384;
    if(chk()) return 0;
    if(maxp>16384) maxp=16384;
    pat_grow(p,maxp);
    patrows[p]=64;
    if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; continue; }
    pat_set((uint8_t)p); patoff[p]=pat_alloc_off; ofs=pat_alloc_off;
    fseek_(pat_pp_off+(uint32_t)p*2); fread_(fbuf,2); pp=rd16(fbuf);
    if(!pp){
      put_p2s(pat_alloc_ss);
      for(r=0;r<64;r++) for(c=0;c<nch;c++) if(ofs<16384) P2[ofs++]=0x80;
      patsize[p]=ofs-pat_alloc_off; pat_alloc_off=ofs; continue;
    }
    fseek_((uint32_t)pp<<4); fread_(fbuf,2); plen=rd16(fbuf);
    S3_REM=plen>2?plen-2:0; S3_BI=0; S3_BL=0;
    for(r=0;r<64;r++){
      memset(S3_RN,0,160);
      for(;;){
        uint8_t b=s3m_get(), mc;
        if(!b) break;
        mc=S3_CHM[b&31];
        if(b&0x20){ uint8_t nt=s3m_get(), ins=s3m_get();
          if(mc!=0xFF){
            if(nt==254) S3_RN[mc]=97;
            else if(nt<254){ uint8_t xn=(nt>>4)*12+(nt&15)+1; S3_RN[mc]=xn>96?96:xn; }
            S3_RI[mc]=ins;
          }
        }
        if(b&0x40){ uint8_t vl=s3m_get(); if(mc!=0xFF && vl<=64) S3_RV[mc]=0x10+vl; }
        if(b&0x80){ uint8_t cm=s3m_get(), inf=s3m_get();
          if(mc!=0xFF) s3m_fx(cm,inf,&S3_RE[mc],&S3_RP[mc]);
        }
      }
      put_p2s(pat_alloc_ss);
      for(c=0;c<nch;c++){
        uint8_t m=0x80;
        if(S3_RN[c]) m|=1;
        if(S3_RI[c]) m|=2;
        if(S3_RV[c]) m|=4;
        if(S3_RE[c]||S3_RP[c]) m|=8;
        if(S3_RP[c]) m|=16;
        if(ofs<16384) P2[ofs++]=m;
        if((m&1)&&ofs<16384) P2[ofs++]=S3_RN[c];
        if((m&2)&&ofs<16384) P2[ofs++]=S3_RI[c];
        if((m&4)&&ofs<16384) P2[ofs++]=S3_RV[c];
        if((m&8)&&ofs<16384) P2[ofs++]=S3_RE[c];
        if((m&16)&&ofs<16384) P2[ofs++]=S3_RP[c];
      }
    }
    patsize[p]=ofs-pat_alloc_off;
    pat_alloc_off=ofs;
  }
  if(!pat_trim()) return 0;
  return 1;
}

uint8_t load_info(void){ uint8_t k; uint16_t q;
  map_init();
  if(!fopen_(fname)){ ps("Cannot open file ["); ps(fname); ps("]\r\n"); return 2; }
  R.a=2; R.b=fh; R.de=0; R.hl=0; bdos(0x4A,&R); ld_tot=((uint32_t)R.de<<16)|R.hl; fseek_(0);
  fread_(fbuf,336);
  if(ld_tot>=336 && fbuf[0]=='E' && fbuf[1]=='x' && fbuf[9]=='M' && fbuf[15]==':'){
    g_fmt=0;
    if(!load_xm()) return 0;
  } else if(ld_tot>=96 && fbuf[44]=='S' && fbuf[45]=='C' && fbuf[46]=='R' && fbuf[47]=='M'){
    g_fmt=2;
    if(!load_s3m()) return 0;
  } else if(ld_tot>=1084){
    uint8_t mnch;
    fseek_(1080); fread_(fbuf,4); mnch=mod_tag(fbuf);
    if(!mnch){ ps("Unknown format (expected XM, MOD or S3M)\r\n"); fclose_(); return 2; }
    g_fmt=1;
    if(!load_mod(mnch)) return 0;
  } else {
    ps("Unknown format (expected XM, MOD or S3M)\r\n"); fclose_(); return 2;
  }
  opl_init();
  ramkb8=ram_probe(); if(!ramkb8){ ps("No OPL4 sample RAM found!\r\n"); return 0; }
  ramend=0x200000UL+((uint32_t)ramkb8<<17); ramlim=ramend;
  fit();
  ps("Uploading samples to OPL4...\r\n"); g_state=1;
  wraddr=SMPBASE;
  { uint8_t j; for(q=0;q<ninst;q++){ inst_t *I=inst_map((uint8_t)q); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; upload(s);
      if(s->flags&F_CONV) n_conv++; if(s->shift){ n_half++; if(nhalfnames<4){ for(k=0;k<16;k++) halfnames[nhalfnames][k]=I->sname[j][k]; nhalfnames++; } }
      if(s->flags&F_LONG) n_long++; if(s->flags&F_PP) n_pp++; if(s->flags&F_PPFWD) n_ppfwd++; } } }
  if(quit) return 0;
  vx_setup();
  hasB=0; scan(); if(!hasB){ int16_t i; for(i=(int16_t)songlen-1;i>=0;i--) if(PLN[order[i]]!=0xFF){ tl_pos=(uint8_t)i; tl_row=PLN[order[i]]; break; } }
 if(quit) return 0;
  nhdr=g_fmt==1?(nch<=4?6:(nch<=8?10:24)):24; hgok=1; OFS_CNT=0;
  { uint8_t j; for(q=0;q<ninst;q++){ inst_t *I=inst_map((uint8_t)q); for(j=0;j<I->nsmp;j++) mkstatic(&I->s[j]); } }
  mkofs();
  if(OFS_CNT){ put_p2(ps_seg); memcpy(P2+0x3800,OFS_BUF,(uint16_t)OFS_CNT*6); put_p2(orig_p2); }
  ld_bar(100); ld_show();
  /* ---- info screen ---- */
  ps("\x0c");
  ps("TRKPLAY v1.9.2  MSX turboR (R800) + OPL4 "); pn((uint16_t)ramkb8*128); ps("KB      file: "); ps(fname); nl();
  ps("MOD / S3M / XM player  -  Vibecoded by Latok in 2026 using Grok Agent"); nl(); nl();
  ps("Song    : "); ps(songname); ps(g_fmt==1?" [MOD]":(g_fmt==2?" [S3M]":" [XM]")); ps(" ("); pn(songlen); ps(" pos, "); pn(npat); ps(" pat, "); pn(ninst); ps(" ins)"); nl();
  ps("Channels: "); pn(nchp); ps(" channels on "); pn(nchp>22?24:nchp); ps(" OPL4 voices"); ps(nchp>22?" (dynamic)":""); if(nch>nchp){ ps("  ignored (>32): "); pn(nch-nchp); } nl();
  ps("Tempo   : speed "); pn(tempo); ps(", BPM "); pn(bpm0); ps(flags&1?", linear freq":", Amiga freq"); ps(loopf?"   Loop: on":"   Loop: off"); nl();
  nl(); ps("What was done to fit OPL4:"); nl();
  ps(g_fmt==1?" - samples: 8-bit signed PCM":(g_fmt==2?" - samples: S3M PCM (c2spd -> rel/fine)":" - samples delta-decoded, 16-bit LE -> BE")); nl();
  if(g_fmt==2 && (s3m_adlib_ins||s3m_adlib_ch)){ ps(" - AdLib FM (OPL3): "); pn(s3m_adlib_ins); ps(" instruments, "); pn(s3m_adlib_ch); ps(" channels"); nl(); }
  ps(" - samples converted 16->8 bit: "); pn(n_conv); ps(n_conv?" (12-bit packing not implemented yet)":""); nl();
  ps(" - samples halved (RAM full): "); pn(n_half); nl();
  for(k=0;k<nhalfnames;k++){ ps("     \""); ps(halfnames[k]); ps("\""); nl(); }
  if(n_half>nhalfnames){ ps("     ... and "); pn(n_half-nhalfnames); ps(" more"); nl(); }
  ps(" - long samples (>65536 frames) kept full, played in re-pointed windows: "); pn(n_long); nl();
  ps(" - ping-pong loops unrolled to forward: "); pn(n_pp); if(n_ppfwd){ ps(",  played as forward loop (too long): "); pn(n_ppfwd); } nl();
  if(pat_truncated){ ps(" - patterns truncated (>16KB packed): "); pn(pat_truncated); nl(); }
  ps(" - sample RAM used: "); pn((wraddr-RAMBASE+1023)>>10); ps(" KB of "); pn((uint16_t)ramkb8*128); ps(" KB"); if(used>ramlim-SMPBASE) ps("  (DID NOT FIT: some samples skipped)"); nl();
  if(pat_nomem){ ps(" - MAPPER RAM LOW: patterns from #"); pn(pat_nomem-1); ps(" not loaded"); if(song_cut){ ps(", song cut to "); pn(songlen); ps(" positions"); } nl(); }
  if(inst_nomem){ ps(" - MAPPER RAM LOW: last "); pn(inst_nomem); ps(" instruments not loaded"); nl(); }
  vis_ss=aseg(); if(vis_ss!=0xFFFF) nsegs++;
  ps(" - mapper segments used: "); pn(nsegs); ps(" x 16KB"); nl();
  return 1;
}
void ovl_end(void){}

void calc_dur(void){
  uint16_t p=0, r0=0, nr, r, c, left; uint8_t sp, bp; uint32_t tot=0, tail=0;
  vis_clr();
  sp=tempo?(uint8_t)tempo:6; bp=bpm0?(uint8_t)bpm0:125;
  while(p<songlen){
    uint8_t pat=order[p]; uint8_t *q; int16_t jp=-1, brk=-1;
    if(pat>=npat || patseg[pat]==0xFF){ p++; r0=0; continue; }
    pat_map(pat); q=P2+patoff[pat]; left=patsize[pat]; nr=patrows[pat];
    for(r=0;r<nr && left;r++){
      uint8_t pdel=0;
      for(c=0;c<nch && left;c++){
        uint8_t fx=0, par=0, b=*q++; left--;
        if(b&0x80){
          if(b&1){ q++; left--; }
          if(b&2){ q++; left--; }
          if(b&4){ q++; left--; }
          if(b&8){ fx=*q++; left--; }
          if(b&16){ par=*q++; left--; }
        } else { fx=q[2]; par=q[3]; q+=4; left-=4; }
        if(r<r0) continue;
        if(fx==0x0F){ if(par){ if(par<32) sp=par; else bp=par; } else if(g_fmt==1) goto done; }
        else if(fx==0x22 && par) sp=par;
        else if(fx==0x23){
          if(par>=32) bp=par;
          else if(par&15){ uint8_t d=par&15; if(par&16) bp=(uint16_t)bp+d>255?255:bp+d; else bp=bp>32+d?bp-d:32; }
        }
        else if(fx==0x0B) jp=par;
        else if(fx==0x0D) brk=(int16_t)((par>>4)*10+(par&15));
        else if(fx==0x0E && (par&0xF0)==0xE0) pdel=par&15;
      }
      if(r<r0) continue;
      { uint32_t rms=(2500UL*(uint32_t)sp*(uint32_t)(pdel+1))/(uint32_t)bp;
        if(!loopf && tl_pos!=0xFF && (p>tl_pos || (p==tl_pos && r>tl_row))){
          if(tail+rms>=5000UL){ tot+=5000UL-tail; goto done; }
          tail+=rms;
        }
        tot+=rms;
      }
      if(jp>=0 || brk>=0){ r++; break; }
    }
    for(;r0<r;r0++) vis_set((uint8_t)p,(uint8_t)r0);
    if(jp>=0){
      p=(uint16_t)jp; r0=brk>=0?(uint16_t)brk:0;
      if(p>=songlen) break;
      if(r0>=patrows[order[p]]) r0=0;
      if(vis_tst((uint8_t)p,(uint8_t)r0)) break;
    } else {
      p++; r0=brk>=0?(uint16_t)brk:0;
    }
  }
  done:
  song_secs=(uint16_t)((tot+500UL)/1000UL);
}

static void set_tempo(uint16_t b){ bpm=b; tper=(uint16_t)(639223UL/b); g_bpm=(uint8_t)b; }


static uint16_t timer(void);
extern void ch_stop(uint8_t ch);

extern void note_on(uint8_t ch); extern void repoint(uint8_t ch); void env_seg(void); void row_glob(uint16_t ep) __sdcccall(0);
static uint16_t timer(void);

static uint16_t tk0;
#define SVG 1000
static uint16_t lsv, svt; static uint8_t inrow;


volatile uint16_t g_rp;
uint8_t hv_st[24], hv_nf; uint16_t hv_t[24];
uint8_t hv_any;
/* build wave header for channel ch so that it starts at stream frame q */
extern uint8_t hw_note(chan_t*) __sdcccall(0); extern void hw_flush(void); extern uint16_t hn_pend; extern uint8_t hn_pre[24]; extern uint16_t g_fnt; extern const uint16_t play_x, play_l;
/* re-point a long voice to a new window starting exactly where it is now (gapless handoff) */
#define RP_LEAD 512   /* timer ticks (4 ms) between position prediction and the header switch */
extern void env_tick(chan_t *c) __sdcccall(0);
extern uint8_t hw_fast(chan_t *c) __sdcccall(0); extern uint8_t g_gl, g_hr, g_hs;
extern uint16_t es_c, es_x; extern uint8_t es_i;





extern void do_row(void); extern uint16_t g_chb;
static uint8_t gvlast, rowpre, pdn;
extern void chan_tick(uint8_t c);
extern uint8_t ct_t, ct_pn, g_amiga;
static void vram_str(uint16_t addr, const char *s){
  __asm__("di");
  VDPC=(uint8_t)addr; VDPC=(uint8_t)(addr>>8)|0x40;
  while(*s) VDPD=*s++;
  __asm__("ei");
}
extern void vis_vdp(uint8_t on);
extern void vis_chk(void);
extern void status(void); extern void do_tick(void); extern void next_row(void); extern void open_pattern(void); extern void ch_loop(uint16_t a) __sdcccall(0); void chan_tick_s(uint16_t c) __sdcccall(0){ chan_tick((uint8_t)c); }
static uint16_t timer(void){ uint8_t h,l,h2; do{ h=TMRH; l=TMRL; h2=TMRH; }while(h!=h2); return ((uint16_t)h<<8)|l; }

static void kilbuf(void){ __asm__("di"); *(uint16_t*)0xF3FA=*(uint16_t*)0xF3F8; __asm__("ei"); }
static void silence(void){ uint8_t c; __asm__("ei"); memend(); for(c=0;c<9;c++){ fmw0(0xB0+c,0); fmw(0xB0+c,0); } ow(0xF8,0x3F); for(c=0;c<NHW;c++){ ow(0x68+c,0x40); ow(0x50+c,0xFF); } for(c=0;c<NHW;c++) ow(0x68+c,0x00); memend(); }
/* single exit path for song end, ESC (play or load) and load failure: OPL4 quiet -> mapper pages back -> ESC released -> key buffer flushed */
static void cleanup(void){ uint8_t w=0, r=0; uint16_t t0=timer(), t;
  DB('A'); silence(); vis_vdp(0); DB('B'); put_p1(orig_p1); DB('C'); put_p2(orig_p2); DB('D'); __asm__("ei");
  /* wait (max ~2 s) until ESC has been released for ~50 ms, so no held key / autorepeat reaches DOS */
  while(w<8){ t=timer(); if(t<t0) w++; t0=t; if(esc()) r=0; else if(++r>200) break; { uint16_t d=timer(); while((uint16_t)(timer()-d)<64); } }
  DB('E'); kilbuf(); DB('F'); if(fh!=0xFF){ fclose_(); fh=0xFF; } DB('G');
  /* pages are back to the originals: now give back exactly the segments we allocated, then the CPU mode */
  DB('H');
  if(cpu0!=0xFF){ set_cpu(cpu0|0x80); } DB('I');
#ifdef DBG
  dbgst();
#endif
  }

#ifdef DBG
/* live counters, row 23 col 48..77: "B=busy timeouts L=LD timeouts T=ticks" (hex) */
static void dbhx(char *p, uint16_t v){ uint8_t i; for(i=0;i<4;i++){ uint8_t d=(v>>12)&15; p[i]=d<10?'0'+d:'A'-10+d; v<<=4; } }
static void dbgst(void){ char b[25]; b[0]='B'; dbhx(b+1,g_tob); b[5]=' '; b[6]='L'; dbhx(b+7,g_tol); b[11]=' '; b[12]='T'; dbhx(b+13,g_ntk); b[17]=' '; b[18]='S'; dbhx(b+19,*(uint16_t*)6); b[23]=0;
  __asm__("di"); vram_str(23*80+54,b); __asm__("ei"); }
#endif
/* ---------- file selector (area _FSEL: own mapper segment, paged into page 1 only while the selector runs) ---------- */
extern uint8_t dosix(uint16_t fn, uint16_t de, uint16_t b, uint16_t ix) __sdcccall(0);
extern void net_init(void);
extern uint8_t net_enter(void);
#define FSE ((uint8_t*)0x8000)   /* page 2 (TPA segment): 16-byte entries: kind(0=..,1=dir,2=file) name[13] kb16 */
#define FSMAX 1000
#define FIB ((uint8_t*)0xBF00)
#define FSP ((char*)0xBF40)
#define FSN ((char*)0xBF80)
/* selector state lives in the selector's own segment (page 1 while it runs): survives songs, costs no page-0 RAM */
#define sel_cur (*(uint16_t*)0x7F00)
#define sel_top (*(uint16_t*)0x7F02)
#define fs_n (*(uint16_t*)0x7F04)
#define fs_drv (*(uint8_t*)0x7F06)
static uint8_t fs_fmt(char *n){ while(*n && *n!='.') n++; if(!*n) return 0; n++;
  if(n[0]=='M'&&n[1]=='O'&&n[2]=='D'&&!n[3]) return 1; if(n[0]=='S'&&n[1]=='3'&&n[2]=='M'&&!n[3]) return 2; if(n[0]=='X'&&n[1]=='M'&&!n[2]) return 3; return 0; }
static int8_t fs_cmp(uint8_t *a, uint8_t *b){ uint8_t n=14; while(--n && *a==*b){ if(!*a) return 0; a++; b++; } return *a<*b?-1:(*a>*b?1:0); }
static void fs_scan(void){ uint16_t i, j; uint8_t *e, k, t[16];
  fs_n=0; FSN[0]='*'; FSN[1]='.'; FSN[2]='*'; FSN[3]=0;
  if(dosix(0x40,(uint16_t)FSN,0x10,(uint16_t)FIB)==0) do{ char *nm=(char*)FIB+1;
    if(FIB[14]&0x10){ if(nm[0]=='.' && !nm[1]) continue; k=nm[0]=='.'?0:1; }
    else { char *c=nm; for(;*c;c++) if(*c>='a'&&*c<='z') *c-=32; if(!fs_fmt(nm)) continue; k=2; }
    if(fs_n>=FSMAX) break;
    e=FSE+(fs_n<<4); e[0]=k; for(j=0;j<13;j++) e[1+j]=nm[j]; e[13]=0;
    { uint32_t z=*(uint32_t*)(FIB+21); z=(z+1023)>>10; *(uint16_t*)(e+14)=z>65535UL?65535:(uint16_t)z; }
    fs_n++;
  } while(dosix(0x41,0,0,(uint16_t)FIB)==0);
  for(i=1;i<fs_n;i++){ memcpy(t,FSE+(i<<4),16); j=i; while(j && fs_cmp(FSE+((j-1)<<4),t)>0){ memcpy(FSE+(j<<4),FSE+((j-1)<<4),16); j--; } memcpy(FSE+(j<<4),t,16); }
  R.b=0; R.de=(uint16_t)FSP; if(bdos(0x59,&R)) FSP[0]=0;
  bdos(0x19,&R); fs_drv=(uint8_t)R.hl;
}
static uint8_t fs_num(char *d, uint16_t v){ char b[6]; uint8_t i=5, n=0; do{ b[--i]='0'+v%10; v/=10; }while(v); while(i<5) d[n++]=b[i++]; return n; }
static uint8_t fs_str(char *d, const char *s){ uint8_t n=0; while(*s) d[n++]=*s++; return n; }
static void fs_row(uint8_t r, char *L){ uint8_t i; uint16_t a=r*80; __asm__("di"); VDPC=(uint8_t)a; VDPC=(uint8_t)(a>>8)|0x40; for(i=0;i<80;i++) VDPD=L[i]; __asm__("ei"); }
static void fs_draw(void){ char L[80]; uint8_t r, n; uint16_t x;
  memset(L,' ',80); n=fs_str(L,"TRKPLAY  "); L[n++]='A'+fs_drv; L[n++]=':'; L[n++]='\\'; { char *p=FSP; while(*p && n<52) L[n++]=*p++; }
  n=54+fs_str(L+54,loopf?"Loop: ON":"Loop: OFF"); n=66; n+=fs_num(L+n,fs_n?sel_cur+1:0); L[n++]='/'; fs_num(L+n,fs_n); fs_row(0,L);
  memset(L,'-',80); fs_row(1,L); fs_row(22,L);
  for(r=0;r<20;r++){ memset(L,' ',80); x=sel_top+r;
    if(x<fs_n){ uint8_t *e=FSE+(x<<4); if(x==sel_cur){ L[0]='>'; }
      if(e[0]<2){ fs_str(L+2,"[DIR] "); fs_str(L+8,(char*)e+1); }
      else { char ss[6]; uint8_t f=fs_fmt((char*)e+1), q; fs_str(L+2,(char*)e+1); fs_str(L+18,f==1?"MOD":f==2?"S3M":"XM");
        q=fs_num(ss,*(uint16_t*)(e+14)); memcpy(L+30-q,ss,q); fs_str(L+31,"KB"); } }
    fs_row(2+r,L); }
  memset(L,' ',80); fs_str(L,(*(uint8_t*)0x7D01)?"[Up/Dn/Lt/Rt] Move [Spc] Play [BS] Up [N] Net [L] Loop [ESC] Quit":"[Up/Dn/Lt/Rt] Move [Spc] Play [BS] Up [L] Loop [ESC] Quit"); fs_row(23,L);
}
static void fs_cd(char *d){ uint8_t i; char *o=FSN+16, *p=FSP, *b=FSP; uint8_t up=d[0]=='.';
  if(up){ while(*p){ if(*p=='\\') b=p+1; p++; } for(i=0;i<13 && b[i];i++) o[i]=b[i]; o[i]=0; }
  for(i=0;i<13 && d[i];i++) FSN[i]=d[i]; FSN[i]=0; R.de=(uint16_t)FSN; bdos(0x5A,&R);
  fs_scan(); sel_cur=0; sel_top=0;
  if(up) for(i=0;i<fs_n && i<255;i++) if(fs_cmp(FSE+(i<<4)+1,(uint8_t*)o)==0){ sel_cur=i; break; } }
uint8_t fs_replay(void){
  uint8_t *b=(uint8_t*)0xC9A8; memset(b,' ',80); b[80]=0; vram_str(23*80,(char*)b);
  vram_str(23*80,"Replay [SPACE] or return to files [RET]");
  kilbuf();
  for(;;){ uint8_t c; while(!bdos(0x0B,&R)); bdos(0x08,&R); c=(uint8_t)R.hl;
    if(c==' ') return 1;
    if(c==0x0D || c==0x1B) return 0; }
}
uint8_t fsel(void){ uint8_t c;
  net_init();
  if(*(uint8_t*)0x7ED0){ if(net_enter()) return 1; }
  fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
  for(;;){ if(sel_cur<sel_top) sel_top=sel_cur; if(sel_cur>=sel_top+20) sel_top=sel_cur-19;
    fs_draw(); while(!bdos(0x0B,&R)); /* wait via _CONST: no BIOS cursor blinks on the list */ bdos(0x08,&R); c=(uint8_t)R.hl;
    if(c==0x1B) return 0;
    if(c==0x1E){ if(sel_cur) sel_cur--; }
    else if(c==0x1F){ if(sel_cur+1<fs_n) sel_cur++; }
    else if(c==0x1D){ sel_cur=sel_cur>=20?sel_cur-20:0; if(sel_top>=20) sel_top-=20; else sel_top=0; }
    else if(c==0x1C){ sel_cur+=20; sel_top+=20; if(sel_cur>=fs_n) sel_cur=fs_n?fs_n-1:0; if(sel_top+20>fs_n) sel_top=fs_n>20?fs_n-20:0; }
    else if((c|32)=='l') loopf^=1;
    else if((c|32)=='n' && (*(uint8_t*)0x7D01)){ if(net_enter()) return 1; fs_scan(); }
    else if(c==0x08){ if(FSP[0]) fs_cd(".."); }
    else if(c==0x20 && fs_n){ uint8_t *e=FSE+(sel_cur<<4);
      if(e[0]<2) fs_cd((char*)e+1);
      else { for(c=0;c<13;c++) fname[c]=e[1+c]; return 1; } }
  } }
/* save (1) / restore (0) the pristine resident data + load code (0x0180..0x7630) to two mapper segments, so every song starts from the exact startup state */
uint8_t fs_seg; static uint8_t pp_seg, sv_seg[2];
static void snap1(uint8_t sg, uint8_t save, uint8_t *a, uint16_t n){ put_p2(sg); if(save) memcpy(P2,a,n); else memcpy(a,P2,n); }
static void snap(uint8_t save){ __asm__("di"); snap1(sv_seg[0],save,(uint8_t*)0x0180,0x4000); snap1(sv_seg[1],save,(uint8_t*)0x4180,0x77FF-0x4180); put_p2(orig_p2); __asm__("ei"); }
/* play loop: lives in the _PLAY segment (page 1 = ps_seg while it runs) */
void play_run(void){ uint8_t k; uint16_t q;
  endf=0; pdn=0; rowpre=0; tl_on=0; tl_t=0; pdelay=0; ploop_row=0; ploop_cnt=0; ejump=0; gvlast=0;
  speed=tempo?(uint8_t)tempo:6; set_tempo(bpm0?bpm0:125); gvol=g_fmt==2?init_gvol:64; pos=0; row=0; tick=0; jump_pos=-1; brk_row=-1;
  for(k=0;k<MAXCH;k++){ CH[k].hw_x=0x7FFF; CH[k].hw_tl=127; CH[k].fade=32768; CH[k].keyon=1; CH[k].envv=64; CH[k].cutt=0xFF; CH[k].kt=0xFF; CH[k].pval=32; CH[k].pan=g_fmt==1?(((k&3)==0||(k&3)==3)?0x40:0xC0):(g_fmt==2?INITPAN[k]:128); }
  hn_pend=0; memset(hn_pre,0,24);
  for(k=0;k<8;k++) ((uint16_t*)ACCB)[k]=0; { uint8_t *z=(uint8_t*)ACCB; for(q=0;q<0x190;q++) z[q]=0; }
  play_secs=0; play_acc=0; if(song_secs==0xFFFF) calc_dur(); vis_clr(); open_pattern(); g_fnt=(uint16_t)FNT; g_chb=(uint16_t)CH;
  { uint8_t n=nchp?nchp:1, i, tot; uint16_t a; vg= n<=8?2:1; i=(uint8_t)((80-(n-1)*vg)/n); vw=i?i:1; tot=n*vw+(n-1)*vg; vl=(80-tot)>>1; vt=80-tot-vl; a=23*80+vl; vdirty=1; fl_any=0; for(i=0;i<32;i++){ ch_fl[i]=0; vaddr[i]=a; a+=vw+vg; } }
  vis_vdp(1);
  g_state=2;
  { uint16_t last=timer(); tk0=last;
    for(;;){ uint16_t el;
      if(esc()||endf) break;
      el=timer()-last;
      if(el < tper){ if(!tick && !rowpre && !pdn && !endf && tper-el>2700){ uint16_t b=timer(); svt=0; do_row(); rowpre=1; b=timer()-b-svt; if(b>g_q[0])g_q[0]=b; continue; } continue; }
      el-=tper; if(el>g_q[2]) g_q[2]=el; if(el>512){ g_p[0]++; g_p[17+(tick&7)]++; }
      last+=tper; tk0=last;
      { uint16_t t0=timer(), dt; do_tick(); dt=timer()-t0; g_tsum+=dt; if(dt>g_tmax) g_tmax=dt; }
      vis_chk();
      play_acc+=tper; if(play_acc>=255689UL){ play_acc-=255689UL; if(loopf||!song_secs||play_secs<song_secs) play_secs++; }
      /* silent tail: past the song's last note row, stop 5 s later (e.g. aquababe ends with ~75 s of empty rows at speed 31/BPM 32) */
      if(!loopf && tl_pos!=0xFF){ if(!tl_on && (pos>tl_pos || (pos==tl_pos && row>tl_row))) tl_on=1; if(tl_on){ tl_t+=tper; if(tl_t>1278000UL) endf=1; } }
#ifdef DBG
      g_ntk++; if((g_ntk&7)==0) dbgst();
#endif
    } }
}
/* ---------- one song: load + play; 0 = played/ESC, 1 = load failed/aborted (message shown), 2 = not started (message shown) ---------- */
static uint8_t song(uint8_t fsel_mode){ uint8_t k; uint16_t q;
  { uint8_t r=load_info(); if(r==0) goto out; if(r==2) return 2; }
  /* file no longer needed: close it now, so no disk access happens at exit (real HW hung in _CLOSE after play) */
  if(fh!=0xFF){ fclose_(); fh=0xFF; }
  if(MAXCH*sizeof(chan_t)+1536 > 0x4000-OVL){ ps("overlay too small "); pn(sizeof(chan_t)); nl(); return 2; }
  song_secs=0xFFFF;
  for(;;){
    { uint16_t i2, f=0; memset((void*)OVL,0,MAXCH*sizeof(chan_t));
      for(i2=0;i2<MAXCH;i2++){ CH[i2].mx=0xFF; CH[i2].v=CHV[i2]; }
      for(i2=0;i2<24;i2++) hv_st[i2]=0; hv_nf=0; hv_st[23]=1; for(i2=0;i2<nchp;i2++) if(CHV[i2]<24) hv_st[CHV[i2]]=1;
      hv_any=0; for(i2=0;i2<24;i2++) if(!hv_st[i2]) hv_any=1;
      for(i2=0;i2<768;i2++){ FNT[i2]=f; f+=(FNTP[i2>>2]>>((i2&3)*2))&3; } }
    /* ---- play ---- */
    if(g_fmt==2 && s3m_adlib_ch){ fmw(5,3); fmw0(1,0x20); ow(0xF8,FM_MIX); }
    put_p2(orig_p2); put_p1(ps_seg);
    play_run();
    g_state=3; DBW(endf?'S':'Q'); cleanup();
    if(!fsel_mode || !endf) return 0;
    put_p1(fs_seg); k=fs_replay(); put_p1(orig_p1);
    if(!k) return 0;
  }
out:
  g_state=4; DBW('L'); cleanup(); ps(quit?"Aborted (ESC)\r\n":"Load failed\r\n"); return 1;
}
static void banner(void){ ps("\x0c" "TRKPLAY - MOD/S3M/XM player for MSX turboR + OPL4 (v1.9.2)\r\n" "Vibecoded by Latok in 2026 using Grok Agent\r\n\r\n"); }
static void thanks(void){ ps("\x0c" "\x1b" "y5" "Thank you for using TrackPlay!\r\n"); }
/* ---------- main ---------- */
void main(void){
  uint8_t *cl=(uint8_t*)0x80; uint8_t n=*cl, k;
  cpu0=get_cpu(); set_r800();
  if(!opl_detect()){ if(cpu0!=0xFF) set_cpu(cpu0|0x80); print_req(); return; }
  k=0; cl[1+n]=0; cl++;
  while(*cl){ while(*cl==' ') cl++; if(!*cl) break;
    if(cl[0]=='/' && (cl[1]|32)=='l' && (cl[2]==' '||!cl[2])){ loopf=1; cl+=2; continue; }
    if(!k) while(*cl && *cl!=' ' && k<63) fname[k++]=*cl++; else while(*cl && *cl!=' ') cl++; }
  fname[k]=0;
  set_width80();
  banner();
  { uint16_t top=*(uint16_t*)6;
  if(top<0xCC00){ ps("TPA too small for TRKPLAY (top "); pn(top); ps(", need 52224)\r\n"); return; } }
  map_init(); orig_p1=(uint8_t)get_p1(); { uint16_t sg=all_seg(); if(sg==0xFFFF){ oom: ps("Out of mapper memory!\r\n"); return; } ps_seg=(uint8_t)sg; seg_decomp(sg,pl_off,0x4000); seg_decomp(sg,fm_off,0x7D90); }
  if(k){ uint8_t r; nseglog=0; r=song(0); free_all(); fre_seg(ps_seg); if(r==2) return; if(!r) thanks(); }
  else { uint8_t r, lf, vo;
    { uint16_t s1=all_seg(), s2=all_seg(), s3=all_seg(), s4=all_seg(); if(s4==0xFFFF) goto oom; fs_seg=(uint8_t)s1; pp_seg=(uint8_t)s2; sv_seg[0]=(uint8_t)s3; sv_seg[1]=(uint8_t)s4; }
    seg_decomp(fs_seg,fs_off,0x4000); seg_dup(pp_seg,ps_seg);
    nseglog=0; snap(1);
    for(;;){
      ps("\x1b" "x5"); put_p1(fs_seg); r=fsel(); put_p1(orig_p1);
      if(!r) break;
      lf=loopf; vo=vis_on; snap(0); loopf=lf; vis_on=vo;
      set_r800(); banner();
      seg_dup(ps_seg,pp_seg);
      r=song(1);
      free_all();
      if(r){ kilbuf(); bdos(0x08,&R); } /* load failed: message stays on screen until a key */
      kilbuf();
    }
    fre_seg(fs_seg); fre_seg(pp_seg); fre_seg(sv_seg[0]); fre_seg(sv_seg[1]); fre_seg(ps_seg);
    thanks();
  }
  kilbuf(); __asm__("ei"); DB('J');
}
