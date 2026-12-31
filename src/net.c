#include <stdint.h>
#include <string.h>
#include "net_config.h"

typedef struct { uint8_t a,b; uint16_t de,hl; } regs_t;
extern uint16_t bdos(uint16_t fn, regs_t *r) __sdcccall(0);
extern uint8_t unapi_tramp[], unapi_tramp_end[];
extern uint8_t loopf;
extern uint8_t fs_seg, orig_p1;

__sfr __at(0x98) VDPD;
__sfr __at(0xE6) TMRL;
__sfr __at(0xE7) TMRH;
__sfr __at(0x99) VDPC;
__sfr __at(0xAA) PPIC;
__sfr __at(0xA9) PPIB;

#define fname ((char*)0xC8C0)

/* Page-3 UNAPI trampoline & buffers (0xC000..0xC7FF, unused during fsel) */
#define U_DISC()   (((uint8_t(*)(void))0xC000)())
#define U_CALL()   (((uint8_t(*)(void))0xC003)())
#define U_RDSTR()  (((void(*)(void))0xC006)())

#define U_SPEC   ((char*)0xC200)
#define U_OK     (*(uint8_t*)0xC208)
#define U_SEG    (*(uint8_t*)0xC209)
#define U_SLOT   (*(uint8_t*)0xC20A)
#define U_ADDR   (*(uint16_t*)0xC20B)
#define U_HELPER (*(uint16_t*)0xC20D)
#define U_FSSEG  (*(uint8_t*)0xC20F)
#define U_ORIGP1 (*(uint8_t*)0xC210)
typedef struct { uint8_t a, b, c, d, e, h, l; } uregs_t;
#define UR       (*(uregs_t*)0xC212)
#define U_NAME   ((char*)0xC220)

#define P3_OPARM ((uint8_t*)0xC250) /* 13-byte TCPIP_TCP_OPEN param block */
#define P3_HOST  ((char*)0xC260)    /* 64-byte host for DNS_Q (63 chars + NUL) */
#define P3_REQ   ((char*)0xC2A0)    /* 192-byte HTTP request buffer */
#define P3_LINE  ((char*)0xC360)    /* 84-byte screen row buffer */
#define P3_BDOS  (*(regs_t*)0xC3C0) /* BDOS regs struct */
#define P3_FN    ((char*)0xC3D0)    /* 20-byte temp filename buffer */
#define P3_DST   ((char*)0xC3E8)    /* 20-byte destination filename buffer */

/* Page-2 buffers (0x8000..0xBFFF, orig_p2 mapped during fsel) */
/* Network list entries: 18 entries x 80 bytes = 1440 bytes at 0x8000..0x859F */
typedef struct {
  char id[10];
  char fmt[4];
  uint16_t kb;
  char fn[26];
  char title[38];
} nent_t;
#define NENTS    ((nent_t*)0xA000)
#define NMAX     18
#define P2_PATH  ((char*)0x8E00)
#define RXBUF    ((uint8_t*)0x9000) /* 8 KB HTTP response / download buffer in page 2! */
#define RXSZ     4096
#define DLBUF    ((uint8_t*)0xB000) /* 2 KB download chunk buffer in page 2 */
#define DLSZ     2048

/* Persistent network state in fs_seg (0x7D00..0x7EFF, below fsel's 0x7F00) */
#define net_inited (*(uint8_t*)0x7D00)
#define net_avail  (*(uint8_t*)0x7D01)
#define net_cat    (*(uint8_t*)0x7D02) /* 0=feat,1=pop,2=top,3=new,4=rnd,5=search,6=artist,7=genre */
#define net_fmt    (*(uint8_t*)0x7D03) /* 0=ALL,1=MOD,2=S3M,3=XM */
#define net_max    (*(uint8_t*)0x7D04) /* 0=Off,1=256,2=512,3=1024 */
#define net_page   (*(uint16_t*)0x7D06)
#define net_cur    (*(uint8_t*)0x7D08)
#define net_cnt    (*(uint8_t*)0x7D09)
#define net_port   (*(uint16_t*)0x7D0A)
#define net_ip     ((uint8_t*)0x7D0C)  /* 4 bytes cached proxy IP */
#define net_ip_ok  (*(uint8_t*)0x7D10)
#define HOSTMAX    63
#define net_host   ((char*)0x7E20)     /* 64 bytes: proxy hostname or IP */
#define net_query  ((char*)0x7D40)     /* 40 bytes: current search/artist/genre query */
#define net_gname  ((char*)0x7D70)     /* 32 bytes: current genre label */
#define net_drv    ((char*)0x7D90)     /* 48 bytes: UNAPI driver name */
#define net_status ((char*)0x7DC0)     /* 80 bytes: status bar message */
#define net_hasnx  (*(uint8_t*)0x7E10)
#define keep_tmp   ((char*)0x7E60)     /* 12 bytes: unsaved last download, or empty */
#define keep_dst   ((char*)0x7E70)     /* 13 bytes: derived DOS 8.3 name */
#define keep_drv   (*(uint8_t*)0x7E80)
#define keep_dir   ((char*)0x7E90)     /* 64 bytes: directory of last download */
#define P2_DIR     ((char*)0x8F00)     /* 64 bytes */
#define cur_start  ((char*)0x7D11)     /* 20 bytes: cursor of current page */
#define cur_next   ((char*)0x7D25)     /* 20 bytes: cursor of next page */
#define pages_txt  ((char*)0x7D39)     /* 7 bytes: total pages, maybe "~N" */
#define letter_txt ((char*)0x7E11)     /* 4 bytes: current letter for A-Z */
#define net_from   (*(uint8_t*)0x7ED0) /* 1 if playback was started from network list */
#define jump_letter ((char*)0x7ED1)    /* 4 bytes: pending letter jump, or empty */
extern uint8_t dosix(uint16_t fn, uint16_t de, uint16_t b, uint16_t ix) __sdcccall(0);
typedef char def_host_fits[(sizeof(DEF_HOST)<=HOSTMAX+1)?1:-1];

void n_row(uint8_t r, const char *L){
  uint8_t i; uint16_t a=(uint16_t)r*80;
  __asm__("di"); VDPC=(uint8_t)a; VDPC=(uint8_t)(a>>8)|0x40;
  for(i=0;i<80;i++) VDPD=L[i];
  __asm__("ei");
}

uint8_t n_str(char *d, const char *s){ uint8_t n=0; while(*s) d[n++]=*s++; return n; }
static uint8_t n_cmp(const char *a, const char *b){ while(*a && *a==*b){ a++; b++; } return (uint8_t)(*a!=*b); }

/* turboR S1990 system timer: 16-bit, 255681 ticks/s, wraps every ~0.256 s. */
static uint16_t tm_last, tm_units, tm_rem;
#define TM_30S 29963
#define TM_20S 19975
static uint16_t tm_read(void){
  uint8_t h,l,h2;
  do { h=TMRH; l=TMRL; h2=TMRH; } while(h!=h2);
  return (uint16_t)(((uint16_t)h2<<8)|l);
}
static void tm_reset(void){ tm_last=tm_read(); tm_units=0; tm_rem=0; }
static uint16_t tm_elapsed(void){
  uint16_t now=tm_read();
  uint16_t d=(uint16_t)(now-tm_last);
  tm_last=now;
  tm_rem=(uint16_t)(tm_rem+(d&255));
  tm_units=(uint16_t)(tm_units+(d>>8)+(tm_rem>>8));
  tm_rem&=255;
  return tm_units;
}
uint8_t n_num(char *d, uint16_t v){
  char *b=(char*)0x8EA0; uint8_t i=5, n=0;
  do{ b[--i]='0'+(uint8_t)(v%10); v/=10; }while(v);
  while(i<5) d[n++]=b[i++];
  return n;
}

static uint8_t n_open(uint8_t create){ P3_BDOS.a=create?0:1; P3_BDOS.b=0; P3_BDOS.de=(uint16_t)P3_FN; return bdos(create?0x44:0x43,&P3_BDOS)?0xFF:P3_BDOS.b; }
static void n_cls(uint8_t fh){ P3_BDOS.b=fh; bdos(0x45,&P3_BDOS); }
static uint8_t n_wr(uint8_t fh, void *b, uint16_t n){ P3_BDOS.b=fh; P3_BDOS.de=(uint16_t)b; P3_BDOS.hl=n; return bdos(0x49,&P3_BDOS)||P3_BDOS.hl!=n; }
void n_setst(const char *s){
  uint8_t i=0;
  while(s[i] && i<79){ net_status[i]=s[i]; i++; }
  net_status[i]=0;
}

void n_clr(void){ memset(P3_LINE,' ',80); }
void n_put(uint8_t r, const char *s){ n_clr(); n_str(P3_LINE,s); n_row(r,P3_LINE); }
void n_sep(uint8_t r){ memset(P3_LINE,'-',80); n_row(r,P3_LINE); }
void n_showst(const char *s){ n_put(23,s); }

static uint8_t n_esc(void){
  uint8_t v;
  __asm__("di"); PPIC=(PPIC&0xF0)|7; v=PPIB; __asm__("ei");
  return !(v&4);
}

uint8_t n_key(void){
  while(!bdos(0x0B,&P3_BDOS));
  bdos(0x08,&P3_BDOS);
  return (uint8_t)P3_BDOS.hl;
}

static void n_install_tramp(void){
  uint16_t len=(uint16_t)(unapi_tramp_end - unapi_tramp);
  memcpy((void*)0xC000, unapi_tramp, len);
  U_FSSEG = fs_seg;
  U_ORIGP1 = orig_p1;
  U_SPEC[0]='T'; U_SPEC[1]='C'; U_SPEC[2]='P'; U_SPEC[3]='/';
  U_SPEC[4]='I'; U_SPEC[5]='P'; U_SPEC[6]=0;
}

static uint8_t n_parse_hp(const char *s){
  uint8_t i=0, k=0; uint16_t pt=0;
  while(s[i]==' '||s[i]=='\t') i++;
  while(s[i+k] && s[i+k]!=':' && s[i+k]!='\r' && s[i+k]!='\n' && s[i+k]!=' ' && s[i+k]!='\t') k++;
  if(!k || k>HOSTMAX) return 0;
  memcpy(net_host,s+i,k); net_host[k]=0;
  i+=k;
  if(s[i]==':'){ i++; while(s[i]>='0'&&s[i]<='9'){ pt=pt*10+(s[i]-'0'); i++; } }
  net_port=pt?pt:DEF_PORT;
  return 1;
}
static void n_load_cfg(void){
  uint8_t fh;
  uint16_t n;
  n=n_str(net_host,DEF_HOST); net_host[n]=0;
  net_port=DEF_PORT; net_ip_ok=0;
  memcpy(P3_FN,"TRKPLAY.CFG",12);
  fh=n_open(0); if(fh==0xFF) return;
  P3_BDOS.b=fh; P3_BDOS.de=(uint16_t)P3_REQ; P3_BDOS.hl=127;
  bdos(0x48,&P3_BDOS); n=P3_BDOS.hl;
  n_cls(fh);
  if(!n) return;
  P3_REQ[n]=0; n_parse_hp(P3_REQ);
}

static void n_save_cfg(void){
  uint8_t fh, n;
  memcpy(P3_FN,"TRKPLAY.CFG",12);
  fh=n_open(1); if(fh==0xFF) return;
  n=n_str(P3_REQ,net_host);
  P3_REQ[n++]=':';
  n+=n_num(P3_REQ+n,net_port);
  P3_REQ[n++]='\r'; P3_REQ[n++]='\n';
  n_wr(fh,P3_REQ,n);
  n_cls(fh);
}

/* Called once at startup of fsel() */
void net_init(void){
  if(net_inited==0x5A) return;
  net_inited=0x5A;
  n_load_cfg();
  net_cat=8; /* default: A-Z (whole archive) */
  net_from=0; cur_start[0]=0; cur_next[0]=0; pages_txt[0]=0; letter_txt[0]=0; jump_letter[0]=0;
  net_fmt=0; net_max=0; net_page=1; net_cur=0; net_cnt=0; net_hasnx=0;
  net_query[0]=0; net_gname[0]=0; net_status[0]=0; keep_tmp[0]=0;
  n_install_tramp();
  net_avail = U_DISC();
  if(net_avail){
    UR.a=0; /* UNAPI_GET_INFO */
    U_CALL();
    U_RDSTR();
    memcpy(net_drv, U_NAME, 48);
    net_drv[47]=0;
  } else {
    net_drv[0]=0;
  }
}

/* --- UNAPI TCP/IP helpers --- */
static uint8_t u_cmd(uint8_t a, uint8_t b, uint16_t de, uint16_t hl){
  UR.a=a; UR.b=b; UR.d=(uint8_t)(de>>8); UR.e=(uint8_t)de; UR.h=(uint8_t)(hl>>8); UR.l=(uint8_t)hl;
  return U_CALL();
}
static uint8_t u_st(uint8_t conn){ return u_cmd(16,conn,0,0); }
static uint16_t u_rcv(uint8_t conn, void *buf, uint16_t sz){
  if(u_cmd(18,conn,(uint16_t)buf,sz)==0) return ((uint16_t)UR.b<<8)|UR.c;
  return 0xFFFF;
}
static void u_wait(void){ u_cmd(29,0,0,0); }

static uint8_t u_resolve(void){
  if(net_ip_ok) return 1;
  /* copy host to page-3 buffer for DNS_Q */
  { uint8_t i=0; while(net_host[i] && i<HOSTMAX){ P3_HOST[i]=net_host[i]; i++; } P3_HOST[i]=0; }
  if(u_cmd(6,0,0,(uint16_t)P3_HOST)){ n_setst("DNS fail"); return 0; }
  if(UR.b==1 || UR.b==2){
    net_ip[0]=UR.l; net_ip[1]=UR.h; net_ip[2]=UR.e; net_ip[3]=UR.d;
    net_ip_ok=1; return 1;
  }
  tm_reset();
  for(;;){
    if(n_esc()){ u_cmd(6,1,0,0); n_setst("Cancelled"); return 0; }
    u_wait();
    if(u_cmd(7,0,0,0)){ n_setst("DNS err"); return 0; }
    if(UR.b==2){
      net_ip[0]=UR.l; net_ip[1]=UR.h; net_ip[2]=UR.e; net_ip[3]=UR.d;
      net_ip_ok=1; return 1;
    }
    if(UR.b==0){ n_setst("DNS failed"); return 0; }
    if(tm_elapsed()>TM_30S) break;
  }
  n_setst("DNS timeout");
  return 0;
}

static uint8_t u_tcp_open(uint8_t *conn){
  if(!u_resolve()) return 0;
  P3_OPARM[0]=net_ip[0]; P3_OPARM[1]=net_ip[1]; P3_OPARM[2]=net_ip[2]; P3_OPARM[3]=net_ip[3];
  P3_OPARM[4]=(uint8_t)(net_port & 0xFF);
  P3_OPARM[5]=(uint8_t)(net_port >> 8);
  P3_OPARM[6]=0xFF; P3_OPARM[7]=0xFF; /* random local port */
  P3_OPARM[8]=15; P3_OPARM[9]=0;      /* 15s timeout */
  P3_OPARM[10]=0;                     /* active, transient, plain TCP */
  P3_OPARM[11]=0; P3_OPARM[12]=0;
  if(u_cmd(13,0,0,(uint16_t)P3_OPARM)){ n_setst("TCP open fail"); return 0; }
  *conn = UR.b;
  tm_reset();
  for(;;){
    if(n_esc()){ u_cmd(15,*conn,0,0); n_setst("Cancelled"); return 0; }
    u_wait();
    if(u_st(*conn)){ n_setst("Conn fail"); return 0; }
    if(UR.b==4 || UR.b==7) return 1; /* ESTABLISHED or CLOSE-WAIT */
    if(UR.b==0 || UR.b>=8){ n_setst("Closed"); return 0; }
    if(tm_elapsed()>TM_30S) break;
  }
  u_cmd(15,*conn,0,0);
  n_setst("Timeout");
  return 0;
}

static uint8_t u_tcp_send(uint8_t conn, const char *buf, uint16_t len){
  tm_reset();
  for(;;){
    UR.c=1; u_cmd(17,conn,(uint16_t)buf,len);
    if(UR.a==0) return 1;
    if(UR.a==13){
      u_wait();
      if(n_esc()){ n_setst("Cancelled"); return 0; }
      if(tm_elapsed()>TM_30S) break;
      continue;
    } /* ERR_BUFFER: retry */
    n_setst("Send err");
    return 0;
  }
  n_setst("Timeout");
  return 0;
}

static void u_tcp_close(uint8_t conn, uint8_t abort){
  u_cmd(abort?15:14,conn,0,0);
}

/* URL-encode query string into dst (max maxlen) */
uint8_t url_enc(char *dst, const char *src, uint8_t maxlen);

static uint8_t http_open_req(const char *path, uint8_t *conn){
  uint16_t rlen=n_str(P3_REQ,"GET ");
  rlen+=n_str(P3_REQ+rlen,path);
  rlen+=n_str(P3_REQ+rlen," HTTP/1.0\r\nHost: ");
  rlen+=n_str(P3_REQ+rlen,net_host);
  rlen+=n_str(P3_REQ+rlen,"\r\nConnection: close\r\n\r\n");
  if(!u_tcp_open(conn)) return 0;
  if(!u_tcp_send(*conn,P3_REQ,rlen)){ u_tcp_close(*conn,1); return 0; }
  return 1;
}
int16_t http_get_text(const char *path){
  uint8_t conn, got_any=0; uint16_t tot=0;
  if(!http_open_req(path,&conn)) return -1;
  tm_reset();
  while(tot < RXSZ-1){
    uint16_t want=(RXSZ-1-tot)>512?512:(RXSZ-1-tot), got;
    if(n_esc()){ u_tcp_close(conn,1); n_setst("Cancelled"); return -1; }
    got=u_rcv(conn,RXBUF+tot,want);
    if(got!=0xFFFF){ if(got){ tot+=got; got_any=1; tm_reset(); continue; } }
    else if(UR.a==11||UR.a==12) break;
    if(u_st(conn)) break;
    if(UR.b==0 || (UR.b>=7 && !UR.h && !UR.l)) break;
    u_wait();
    if(tm_elapsed() > (got_any?TM_20S:TM_30S)){ u_tcp_close(conn,1); n_setst("RX timeout"); return -1; }
  }
  u_tcp_close(conn,0); RXBUF[tot]=0; return (int16_t)tot;
}

/* Find end of HTTP headers (

), check 200 OK, extract X-Has-Next if present */
char *http_body(uint16_t tot, uint8_t *has_next){
  uint16_t i;
  *has_next = 0;
  if(tot < 12 || RXBUF[9]!='2' || RXBUF[10]!='0' || RXBUF[11]!='0'){
    n_setst("HTTP err");
    return 0;
  }
  for(i=0; i+3<tot; i++){
    if(RXBUF[i]=='X' && RXBUF[i+1]=='-' && RXBUF[i+2]=='H' && RXBUF[i+6]=='N'){
      /* X-Has-Next: 1 */
      uint16_t j=i+10;
      while(j<tot && RXBUF[j]!='\r' && RXBUF[j]!='\n'){
        if(RXBUF[j]=='1') *has_next=1;
        j++;
      }
    }
    if(RXBUF[i]=='\r' && RXBUF[i+1]=='\n' && RXBUF[i+2]=='\r' && RXBUF[i+3]=='\n')
      return (char*)(RXBUF+i+4);
  }
  n_setst("Bad HTTP");
  return 0;
}

char *n_nl(char *p){ while(*p && *p!='\n') p++; if(*p=='\n') p++; return p; }
uint8_t copy_field(char *dst, char **pp, uint8_t maxl){
  char *p=*pp; uint8_t n=0;
  while(*p && *p!='|' && *p!='\n' && *p!='\r'){
    if(n+1<maxl) dst[n++]=*p;
    p++;
  }
  dst[n]=0;
  if(*p=='|') p++;
  *pp=p;
  return n;
}

static const char * const CATS[]={"featured","tophits","topscore","new","random","search","artist","genre","all"};
const char *cat_name(uint8_t c){ return CATS[c<=8?c:8]; }
static const char * const FMTS[]={"ALL","MOD","S3M","XM"};
#define fmt_name(f) FMTS[(f)&3]
static const uint16_t MAXKBS[]={0,256,512,1024};
#define max_kb_val(m) MAXKBS[(m)&3]

uint8_t net_nav; /* 0=normal, 1=next cursor, 2=previous cursor */

uint16_t hdr_find(uint16_t n, const char *name){
  uint16_t i;
  for(i=0;i<n;i++){
    uint8_t k=0;
    while(name[k] && (uint16_t)(i+k)<n && RXBUF[i+k]==(uint8_t)name[k]) k++;
    if(!name[k]){
      i=(uint16_t)(i+k);
      while(i<n && RXBUF[i]==' ') i++;
      return i;
    }
  }
  return 0xFFFF;
}
void hdr_copy(uint16_t n, const char *name, char *dst, uint8_t maxl){
  uint16_t i=hdr_find(n,name); uint8_t m=0;
  dst[0]=0;
  if(i==0xFFFF) return;
  while(i<n && RXBUF[i]!='\r' && RXBUF[i]!='\n' && m+1<maxl) dst[m++]=(char)RXBUF[i++];
  dst[m]=0;
}

static void list_home(void){
  net_page=1; net_nav=0; cur_start[0]=0; cur_next[0]=0; net_cnt=0; net_cur=0;
}

uint8_t net_fetch_list(void);

/* DOS buffers must be outside page 1. */
static uint8_t n_location(void){
  P3_BDOS.b=0; P3_BDOS.de=(uint16_t)P2_DIR;
  if(bdos(0x59,&P3_BDOS)) P2_DIR[0]=0;
  P2_DIR[63]=0;
  bdos(0x19,&P3_BDOS);
  return (uint8_t)P3_BDOS.hl;
}
static void n_keep_status(const char *label, const char *name){
  uint8_t n=n_str(net_status,label);
  n+=n_str(net_status+n,name); net_status[n]=0;
}
static void n_remember(nent_t *e){
  const char *p=e->fn, *end=p;
  uint8_t n=0,c,x,i;
  /* Ignore the original extension; the listed format supplies the correct one. */
  for(;*end;end++) if(*end=='.'){
    for(i=0;e->fmt[i];i++){
      x=(uint8_t)end[1+i];
      if(x>='a' && x<='z') x-=32;
      if(x!=(uint8_t)e->fmt[i]) break;
    }
    if(!e->fmt[i] && !end[1+i]) break;
  }
  while(p<end && n<8){
    c=(uint8_t)*p++;
    if(c>='a' && c<='z') c-=32;
    if(!((c>='A'&&c<='Z')||(c>='0'&&c<='9'))){
      const char *v="!#$%&'()-@^_~{}`";
      while(*v && (uint8_t)*v!=c) v++;
      if(!c || !*v) continue;
    }
    keep_dst[n++]=(char)c;
  }
  if(!n) n=n_str(keep_dst,"TRACK");
  n+=n_str(keep_dst+n,P3_FN+6); keep_dst[n]=0;
  n=n_str(keep_tmp,P3_FN); keep_tmp[n]=0;
  keep_drv=n_location();
  memcpy(keep_dir,P2_DIR,64);
  n_keep_status("[K] Keep downloaded track as ",keep_dst);
}

/* DOS2 _RENAME (4Eh). Existing files are never overwritten: append 1..99. */
static void net_keep(void){
  uint8_t k,n,len=0,err;
  if(!keep_tmp[0]){ n_setst("No download"); return; }
  err=n_location();
  if(keep_drv!=err || n_cmp(keep_dir,P2_DIR)){
    n_setst("Save err: wrong dir"); return;
  }
  memcpy(P3_FN,keep_tmp,12);
  while(keep_dst[len]!='.') len++;
  for(k=0;k<=99;k++){
    if(!k) n=n_str(P3_DST,keep_dst);
    else{
      n=len;
      if(n>(uint8_t)(k<10?7:6)) n=(uint8_t)(k<10?7:6);
      memcpy(P3_DST,keep_dst,n);
      n+=n_num(P3_DST+n,k);
      n+=n_str(P3_DST+n,keep_dst+len);
    }
    P3_DST[n]=0;
    if(!n_cmp(P3_DST,P3_FN)) continue;
    if(dosix(0x40,(uint16_t)P3_DST,0x16,0xBF00)==0) continue;
    P3_BDOS.de=(uint16_t)P3_FN; P3_BDOS.hl=(uint16_t)P3_DST;
    err=(uint8_t)bdos(0x4E,&P3_BDOS);
    if(err){
      if(dosix(0x40,(uint16_t)P3_DST,0x16,0xBF00)==0) continue;
      n=n_str(net_status,"Save error ");
      n+=n_num(net_status+n,err);
      n+=n_str(net_status+n," - download kept"); net_status[n]=0;
      return;
    }
    /* DOS reports success for reserved device names without renaming. */
    if(dosix(0x40,(uint16_t)P3_DST,0x16,0xBF00)!=0){
      n_setst("Save err: bad name"); return;
    }
    n_keep_status("Saved as ",P3_DST);
    keep_tmp[0]=0;
    return;
  }
  n_setst("Save err: no name");
}


uint16_t hdr_kb(uint16_t n);

/* Exact Content-Length of the response header (hend = header end offset in RXBUF).
   Returns 0xFFFFFFFF when the header is absent or longer than 24 bits. */
static uint32_t hdr_len(uint16_t hend){
  uint16_t i=hdr_find(hend,"Content-Length:");
  uint32_t v=0; uint8_t any=0;
  if(i==0xFFFF) return 0xFFFFFFFFUL;
  while(i<hend && RXBUF[i]>='0' && RXBUF[i]<='9'){
    v=v*10+(RXBUF[i]-'0'); any=1; i++;
    if(v>0xFFFFFFUL) return 0xFFFFFFFFUL;
  }
  if(!any) return 0xFFFFFFFFUL;
  return v;
}
static void n_httpfail(void){
  uint8_t n=n_str(net_status,"Download failed (HTTP ");
  net_status[n++]=RXBUF[9]; net_status[n++]=RXBUF[10]; net_status[n++]=RXBUF[11];
  net_status[n++]=')'; net_status[n]=0;
}

/* Stream GET /get/<id> directly to TRKNET.<FMT> on disk (16-bit counters, no uint32_t) */
static uint8_t net_download(nent_t *e){
  uint8_t conn, fh=0xFF, hdr=0, got_any=0;
  uint16_t hlen=0, got_kb=0, rem_b=0;
  uint16_t dl_total=0;
  uint32_t dl_expect=0xFFFFFFFFUL;
  char *path=P2_PATH;
  memcpy(P3_FN,"TRKNET.",7);
  { uint8_t i=0; while(e->fmt[i] && i<3){ P3_FN[7+i]=e->fmt[i]; i++; } P3_FN[7+i]=0; }
  { uint8_t n=n_str(path,"/get/"); n+=n_str(path+n,e->id); path[n]=0; }
  n_showst("Connecting...");
  if(!http_open_req(path,&conn)) return 0;
  tm_reset();

  for(;;){
    uint16_t got;
    if(n_esc()){ u_tcp_close(conn,1); if(fh!=0xFF) n_cls(fh); n_setst("Cancelled"); return 0; }
    got=u_rcv(conn,DLBUF,DLSZ);
    if(got==0xFFFF){ if(UR.a==11||UR.a==12) break; got=0; }
    if(!got){
      if(u_st(conn)) break;
      if(UR.b==0 || (UR.b>=7 && !UR.h && !UR.l)) break;
      u_wait();
      if(tm_elapsed() > (got_any?TM_20S:TM_30S)){ u_tcp_close(conn,1); if(fh!=0xFF) n_cls(fh); n_setst("DL timeout"); return 0; }
      continue;
    }
    got_any=1; tm_reset();
    if(!hdr){
      uint16_t i;
      for(i=0; i<got && hlen<3800; i++) RXBUF[hlen++]=DLBUF[i];
      for(i=0; i+3<hlen; i++){
        if(RXBUF[i]=='\r' && RXBUF[i+1]=='\n' && RXBUF[i+2]=='\r' && RXBUF[i+3]=='\n'){
          uint16_t hend=i+4;
          if(hlen<12 || RXBUF[9]!='2' || RXBUF[10]!='0' || RXBUF[11]!='0'){
            u_tcp_close(conn,1);
            if(hlen>=12 && RXBUF[9]>='0' && RXBUF[9]<='9') n_httpfail(); else n_setst("Download failed (HTTP ---)");
            return 0;
          }
          fh=n_open(1); if(fh==0xFF){ u_tcp_close(conn,1); n_setst("Disk err"); return 0; } hdr=1;
          dl_total=hdr_kb(hend);
          dl_expect=hdr_len(hend);
          if(!n_cmp(keep_tmp,P3_FN)) keep_tmp[0]=0;
          if(hlen > hend){
            uint16_t rem=hlen-hend;
            if(n_wr(fh,RXBUF+hend,rem)){ u_tcp_close(conn,1); n_cls(fh); n_setst("Disk full"); return 0; }
            rem_b+=rem; while(rem_b>=1024){ rem_b-=1024; got_kb++; }
          }
          break;
        }
      }
      continue;
    }
    if(n_wr(fh,DLBUF,got)){ u_tcp_close(conn,1); n_cls(fh); n_setst("Disk full"); return 0; }
    rem_b+=got; while(rem_b>=1024){ rem_b-=1024; got_kb++; }
    { uint8_t n; n_clr();
      n=n_str(P3_LINE,"DL "); n+=n_str(P3_LINE+n,e->fn);
      n+=n_str(P3_LINE+n," "); n+=n_num(P3_LINE+n,got_kb);
      {
        uint16_t tot_kb=e->kb;
        if(dl_total) tot_kb=dl_total;
        if(tot_kb){ P3_LINE[n++]='/'; n+=n_num(P3_LINE+n,tot_kb); }
      }
      n_str(P3_LINE+n," KB [ESC] Cancel");
      n_row(23,P3_LINE);
    }
  }
  u_tcp_close(conn,0);
  if(fh!=0xFF) n_cls(fh);
  if(!hdr || (!got_kb && rem_b<64)){ n_setst("DL failed"); return 0; }
  /* Body must be exactly Content-Length bytes; a truncated or padded body is not played. */
  if(dl_expect!=0xFFFFFFFFUL){
    uint32_t gotb=((uint32_t)got_kb<<10)+rem_b;
    if(gotb!=dl_expect){
      P3_BDOS.de=(uint16_t)P3_FN; bdos(0x4D,&P3_BDOS);
      n_setst("Download incomplete"); return 0;
    }
  }
  memcpy(fname,P3_FN,14);
  /* keep only the temp file just downloaded */
  {
    static const char *const tmps[3]={"TRKNET.MOD","TRKNET.S3M","TRKNET.XM"};
    uint8_t ti;
    for(ti=0;ti<3;ti++){
      if(n_cmp((char*)tmps[ti],P3_FN)){
        P3_BDOS.de=(uint16_t)tmps[ti];
        bdos(0x4D,&P3_BDOS);
      }
    }
  }
  n_remember(e);
  { uint8_t i; for(i=0;i<13;i++) ((char*)0xC8A0)[i]=keep_dst[i]; ((char*)0xC8A0)[12]=0; *(uint8_t*)0xC8BF=1; }
  return 1;
}

/* Simple inline text prompt on row 23 */
static uint8_t n_prompt(const char *label, char *buf, uint8_t maxlen){
  uint8_t len=0, c, n;
  while(buf[len] && len<maxlen) len++;
  for(;;){
    n_clr();
    n=n_str(P3_LINE,label);
    { uint8_t i; for(i=0;i<len && n<78;i++) P3_LINE[n++]=buf[i]; }
    P3_LINE[n++]='_';
    n_row(23,P3_LINE);
    c=n_key();
    if(c==0x1B) return 0;
    if(c==0x0D){ buf[len]=0; return 1; }
    if(c==0x08){ if(len) len--; }
    else if(c>=32 && c<=126 && len<maxlen){ buf[len++]=(char)c; }
  }
}

/* Genre picker screen (fetches /genres from proxy) */
uint8_t net_pick_genre(void);

void n_size(char *dst, uint16_t kb);


void net_draw(void);

/* Main entry point from fsel() when user presses [N]. Returns 1 if a song was downloaded to play. */
uint8_t net_enter(void){
  uint8_t c;
  n_install_tramp();
  if(!net_avail) return 0;
  if(net_from){
    uint8_t old_cur=net_cur;
    net_from=0;
    /* ESC that stopped playback may still be held or buffered. Do not treat it as a cancelled list fetch. */
    while(n_esc()) ;
    while(bdos(0x0B,&P3_BDOS)){ bdos(0x08,&P3_BDOS); }
    if(net_cat!=4 && cur_start[0]){ cur_next[n_str(cur_next,cur_start)]=0; net_nav=1; }
    net_fetch_list();
    if(net_status[0]=='C' && net_status[1]=='a' && net_status[2]=='n') net_status[0]=0;
    if(old_cur<net_cnt) net_cur=old_cur;
  } else if(!net_cnt) net_fetch_list();
  for(;;){
    net_draw();
    c = n_key();
    net_status[0]=0; /* transient status ends; Keep offer returns on next draw */
    if(c==0x1B){ net_from=0; return 0; }
    else if(c==0x1E){ if(net_cur) net_cur--; }
    else if(c==0x1F){ if(net_cur+1<net_cnt) net_cur++; }
    else if(c==0x1D){
      if(net_cat==4){ net_nav=0; net_fetch_list(); }
      else if(net_page>1){
        uint16_t old=net_page;
        net_page--; net_nav=2;
        if(!net_fetch_list()) net_page=old;
      }
    }
    else if(c==0x1C){
      if(net_cat==4){ net_nav=0; net_fetch_list(); }
      else if(net_hasnx){
        uint16_t old=net_page;
        net_page++; net_nav=1;
        if(!net_fetch_list()) net_page=old;
      }
    }
    else if(c>='1' && c<='6'){
      static const uint8_t map[]={8,0,1,2,3,4};
      net_cat=map[c-'1']; list_home(); jump_letter[0]=0;
      net_fetch_list();
    }
    else if(c=='7'){ if(net_pick_genre()){ list_home(); net_fetch_list(); } else { net_cnt=0; net_fetch_list(); } }
    else if((c|32)=='r'){
      net_cat=8; net_fmt=0; net_max=0; list_home(); jump_letter[0]=0;
      net_fetch_list();
    }
    else if((c|32)=='j'){
      char *q=(char*)0x8E80; q[0]=0;
      if(n_prompt("Letter (A-Z,0-9): ", q, 3) && q[0]){
        uint8_t ch=(uint8_t)q[0];
        if(ch>='a' && ch<='z') ch-=32;
        if((ch>='A' && ch<='Z') || (ch>='0' && ch<='9') || ch=='_'){
          jump_letter[0]=(char)ch; jump_letter[1]=0;
          net_cat=8; list_home();
          net_fetch_list();
        } else n_setst("A-Z or 0-9");
      }
    }
    else if((c|32)=='s' || (c|32)=='a'){
      char *q=(char*)0x8E80; uint8_t is_a=((c|32)=='a');
      memcpy(q,net_query,36); q[35]=0;
      if(n_prompt(is_a?"Artist: ":"Search: ",q,34) && q[0]){
        memcpy(net_query,q,36); net_cat=is_a?6:5; list_home(); net_fetch_list();
      }
    }
    else if((c|32)=='f'){ net_fmt=(net_fmt+1)&3; list_home(); net_fetch_list(); }
    else if((c|32)=='m'){ net_max=(net_max+1)&3; list_home(); net_fetch_list(); }
    else if((c|32)=='l'){ loopf^=1; }
    else if((c|32)=='k'){ net_keep(); }
    else if((c|32)=='h'){
      char *hp=(char*)DLBUF; uint8_t n=n_str(hp,net_host); hp[n++]=':'; n+=n_num(hp+n,net_port); hp[n]=0;
      if(n_prompt("Proxy: ",hp,HOSTMAX+6) && hp[0]){
        if(n_parse_hp(hp)){ net_ip_ok=0; n_save_cfg(); net_fetch_list(); }
        else n_setst("Bad proxy");
      }
    }
    else if((c==0x20 || c==0x0D) && net_cnt){
      if(net_download(&NENTS[net_cur])){ net_from=1; return 1; }
    }
  }
}
