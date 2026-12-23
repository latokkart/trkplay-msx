#!/bin/bash
# TRKPLAY build: resident _CODE+data in page 0, load-only _LOAD after it (CH[]+FNT overlay it at play),
# play-only _PLAY linked at 0x4000, stored in the COM at 0x8000, copied into its own mapper segment (page 1 during play)
set -e
cd "$(dirname "$0")"
MVP=${MVP-calc_dur,play_run}
SAFE=${SAFE-0}; printf "SAFE = %s\nSIMTOP = 0\nENVQ = 0\nENVLD = 0\nNORP = 0\nNOPP = 0\nARB = 0xF0\nHOVER = 1\nHGRID = 1\nHGB = -12\nHSP = 16\nDYNV = 1\nHRV = %s\n" $SAFE ${HRV-12} > safe.inc; CDEF="-DHOVER -DHGRID -DFADE -DHEAD -DSPARE -DDYNV -DARB=0xF0"; [ "$SAFE" = 1 ] && CDEF="$CDEF -DSAFE"
OUTCOM=${OUTCOM-TRKPLAY.COM}; export OUTCOM
SD=/usr; export PATH=$SD/bin:$PATH
for m in crt0 stubs hlp env hwn rowa mark mark2 cto tka pla $EXTRA; do sdasz80 -o $m.rel $m.s; done
sdcc $CDEF -mr800 --std-c11 --opt-code-size --max-allocs-per-node 30000 -I$SD/share/sdcc/include -S trkplay.c
python3 mvplay.py trkplay.asm $MVP fsel,fs_fmt,fs_cmp,fs_scan,fs_num,fs_str,fs_row,fs_draw,fs_cd,fs_replay
for m in trkplay trkplay_l trkplay_p trkplay_f; do sdasz80 -plosgffw $m.rel $m.asm; done
OBJS="crt0.rel stubs.rel hlp.rel trkplay.rel trkplay_l.rel mark.rel trkplay_p.rel env.rel hwn.rel rowa.rel cto.rel tka.rel pla.rel mark2.rel trkplay_f.rel $EXTRAO"
sdcc -mr800 --no-std-crt0 --code-loc 0x0180 --data-loc 0 -Wl-b_PLAY=0x4000 -Wl-b_FSEL=0x4000 -L $SD/share/sdcc/lib/r800 $OBJS -o trkplay.ihx
python3 - <<'P'
import re, os
m=open('trkplay.map').read()
def sym(n): return int(re.search(r'([0-9A-F]{8})\s+'+n+r'\s',m).group(1),16)
LP=sym('l__PLAY'); LF=sym('l__FSEL'); sl=sym('s__LOAD'); ll=sym('l__LOAD')
sz=int(re.search(r"O_SZ = (0x[0-9a-f]+)",open("choffs.inc").read()).group(1),16)
assert sl+32*sz+1536<=0x4000, ('page0 overflow: CH+FNT end',hex(sl+32*sz+1536))
assert LP<=0x3800, ('PLAY too big (OFS_TAB at 0x7800, ACCB/probes at 0x7C00)',hex(LP))
assert sl+ll<=0x7630, ('LOAD overlaps scratch at 0x7630',hex(sl+ll))
d=bytearray(65536); pl=bytearray(LP); fs=bytearray(LF); hi=0; mark=False; mk2=False
for l in open('trkplay.ihx'):
    n=int(l[1:3],16); a=int(l[3:7],16); t=int(l[7:9],16)
    if t!=0: continue
    b=bytes.fromhex(l[9:9+2*n])
    if a==0xFFF0: mark=True; continue
    if a==0xFFF1: mk2=True; continue
    if mk2 and 0x4000<=a<0x4000+LF: fs[a-0x4000:a-0x4000+n]=b
    elif mark and 0x4000<=a<0x4000+LP: pl[a-0x4000:a-0x4000+n]=b
    else: d[a:a+n]=b; hi=max(hi,a+n)
assert hi<=0x8000, hex(hi)
d[0x8000:0x8000+LP]=pl; d[0x8000+LP:0x8000+LP+LF]=fs
E=0x8000+LP+LF
assert E<=0xC000, ('COM end overlaps page-3 tables at 0xC000',hex(E))
open(os.environ['OUTCOM'],'wb').write(d[0x100:E])
open('play.inc','w').write('')
print('COM size',len(d[0x100:E]),'COM end',hex(E),'free to 0xC000',0xC000-E,'to 0xCC00',0xCC00-E,'FSEL len',hex(LF),'resident+data end',hex(sl),'CH+FNT end',hex(sl+32*sz+1536),'page0 free',0x4000-(sl+32*sz+1536),'LOAD end',hex(sl+ll),'LOAD free',0x7630-(sl+ll),'PLAY len',hex(LP),'PLAY seg free(<0x7800)',0x3800-LP,'(<0x7C00)',0x3C00-LP)
P
