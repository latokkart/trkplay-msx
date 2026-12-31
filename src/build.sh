#!/bin/bash
# TRKPLAY_NET build: LZSS-compressed _PLAY, _FMH, and _FSEL+_NET in COM tail (single binary!)
set -e
cd "$(dirname "$0")"
MVP=${MVP-calc_dur,play_run}
SAFE=${SAFE-0}; printf "SAFE = %s\nSIMTOP = 0\nENVQ = 0\nENVLD = 0\nNORP = 0\nNOPP = 0\nARB = 0xF0\nHOVER = 1\nHGRID = 1\nHGB = -12\nHSP = 16\nDYNV = 1\nHRV = %s\n" $SAFE ${HRV-12} > safe.inc; CDEF="-DHOVER -DHGRID -DFADE -DHEAD -DSPARE -DDYNV -DARB=0xF0"; [ "$SAFE" = 1 ] && CDEF="$CDEF -DSAFE"
OUTCOM=${OUTCOM-TRKPLAY.COM}; export OUTCOM
SD=/usr; export PATH=$SD/bin:$PATH
for m in crt0 stubs hlp env hwn rowa mark mark2 cto tka pla fmh unapi netasm lzdec shuffle deltmp vis5 $EXTRA; do sdasz80 -o $m.rel $m.s; done
# Since v1.9.1, trkplay_orig.asm contains the mapper memory fix and is the source used by this build.
if [ ! -f trkplay_orig.asm ]; then echo "trkplay_orig.asm is missing" >&2; exit 1; fi
if [ "$REBUILD" = 1 ]; then echo "REBUILD=1 would overwrite trkplay_orig.asm and discard the v1.9.1 mapper memory fix; aborting." >&2; exit 1; fi
cp trkplay_orig.asm trkplay.asm
if [ "${REBUILD-0}" = 1 ] || [ ! -f net.rel ] || [ net.c -nt net.rel ]; then sdcc -mr800 --std-c11 --opt-code-size --max-allocs-per-node 100000 --codeseg FSEL --constseg FSEL -I$SD/share/sdcc/include -c net.c -o net.rel; fi
python3 mvplay.py trkplay.asm $MVP fsel,fs_fmt,fs_cmp,fs_scan,fs_num,fs_str,fs_row,fs_draw,fs_cd,fs_replay
for m in trkplay trkplay_l trkplay_p trkplay_f; do sdasz80 -plosgffw $m.rel $m.asm; done
OBJS="crt0.rel stubs.rel hlp.rel trkplay.rel trkplay_l.rel mark.rel trkplay_p.rel env.rel hwn.rel rowa.rel cto.rel tka.rel pla.rel mark2.rel trkplay_f.rel unapi.rel netasm.rel net.rel fmh.rel lzdec.rel shuffle.rel deltmp.rel vis5.rel $EXTRAO"
sdcc -mr800 --no-std-crt0 --code-loc 0x0180 --data-loc 0 -Wl-b_PLAY=0x4000 -Wl-b_FSEL=0x4000 -L $SD/share/sdcc/lib/r800 $OBJS -o trkplay.ihx
python3 - <<'P'
import re, os

def lz_pack(data: bytes) -> bytes:
    n = len(data)
    if n == 0:
        return bytes()
    # Optimal ZX7 forward DP: cost[i] = min bits to encode data[0..i]
    INF = 10**9
    cost = [INF] * (n + 1)
    choice = [None] * (n + 1)  # None = literal, or (length, offset)
    cost[0] = 0
    cost[1] = 8  # first byte is raw literal (no flag bit)
    # Precompute elias gamma bit lengths for val = length-1
    elias_cost = [0] * (n + 2)
    for v in range(1, n + 2):
        elias_cost[v] = 2 * (v.bit_length() - 1) + 1

    pos_map = {}
    for i in range(1, n):
        # Literal transition i -> i+1
        c_lit = cost[i] + 9
        if c_lit < cost[i + 1]:
            cost[i + 1] = c_lit
            choice[i + 1] = None
        # Add i-1 to 2-byte hash
        if i >= 1:
            k0 = (data[i - 1] << 8) | data[i]
            lst = pos_map.get(k0)
            if lst is None:
                pos_map[k0] = [i - 1]
            else:
                lst.append(i - 1)
                if len(lst) > 128:
                    del lst[0]
        if i + 1 < n:
            k = (data[i] << 8) | data[i + 1]
            cands = pos_map.get(k)
            if cands:
                ci = cost[i]
                best_l = 1
                for p in reversed(cands):
                    off = i - p
                    if off > 2176:
                        break
                    l = 2
                    maxl = n - i
                    while l < maxl and data[p + l] == data[i + l]:
                        l += 1
                    if l > best_l:
                        off_b = 8 if off <= 128 else 12
                        # try all lengths from best_l+1..l (and also l=2 if off<=128)
                        start_l = 2 if off <= 128 else max(2, best_l + 1)
                        for mlen in range(start_l, l + 1):
                            mc = ci + 1 + elias_cost[mlen - 1] + off_b
                            if mc < cost[i + mlen]:
                                cost[i + mlen] = mc
                                choice[i + mlen] = (mlen, off)
                        best_l = l

    # Backtrack choices
    ops = []
    idx = n
    while idx > 1:
        ch = choice[idx]
        if ch is None:
            ops.append((0, data[idx - 1]))
            idx -= 1
        else:
            mlen, off = ch
            ops.append((1, mlen, off))
            idx -= mlen
    ops.reverse()

    out = bytearray()
    bit_mask = 0; bit_idx = 0
    def write_byte(b): out.append(b & 0xFF)
    def write_bit(bit):
        nonlocal bit_mask, bit_idx
        if bit_mask == 0:
            bit_mask = 0x80; bit_idx = len(out); out.append(0)
        if bit: out[bit_idx] |= bit_mask
        bit_mask >>= 1
    def write_elias_gamma(val):
        bits = val.bit_length() - 1
        for _ in range(bits): write_bit(0)
        for b in range(bits, -1, -1): write_bit((val >> b) & 1)

    write_byte(data[0])
    for op in ops:
        if op[0] == 0:
            write_bit(0); write_byte(op[1])
        else:
            _, mlen, off = op
            write_bit(1)
            write_elias_gamma(mlen - 1)
            o = off - 1
            if o < 128:
                write_byte(o)
            else:
                o -= 128
                write_byte(0x80 | (o & 0x7F))
                for b in (10, 9, 8, 7): write_bit((o >> b) & 1)
    write_bit(1)
    for _ in range(16): write_bit(0)
    write_bit(1)
    res = bytes(out)
    # Roundtrip self-check matching dzx7_standard exact bit semantics!
    dec = bytearray(); idx = 0; mask = 0; cur = 0
    def rb():
        nonlocal idx, mask, cur
        mask >>= 1
        if mask == 0:
            cur = res[idx]; idx += 1
            mask = 0x80
        return 1 if (cur & mask) else 0
    dec.append(res[idx]); idx += 1
    while True:
        if rb() == 0:
            dec.append(res[idx]); idx += 1
            continue
        d = 0
        while True:
            d += 1
            if rb() == 1:
                break
        if d > 16:
            break
        val = 1
        for _ in range(d - 1):
            val = (val << 1) | rb()
        length = val + 1
        eb = res[idx]; idx += 1
        if eb & 0x80:
            hi = 0
            for _ in range(4):
                hi = (hi << 1) | rb()
            off = ((hi << 7) | (eb & 0x7F)) + 128 + 1
        else:
            off = (eb & 0x7F) + 1
        for _ in range(length):
            dec.append(dec[-off])
    assert bytes(dec) == data, f"ZX7 roundtrip mismatch: {len(dec)} vs {len(data)}"
    return res

m=open('trkplay.map').read()
def sym(n): return int(re.search(r'([0-9A-F]{8})\s+'+n+r'\s',m).group(1),16)
LP=sym('l__PLAY'); LF=sym('l__FSEL'); sl=sym('s__LOAD'); ll=sym('l__LOAD')
sz=int(re.search(r"O_SZ = (0x[0-9a-f]+)",open("choffs.inc").read()).group(1),16)
assert sl+32*sz+1536<=0x4000, ('page0 overflow: CH+FNT end',hex(sl+32*sz+1536))
assert LP<=0x3800, ('PLAY too big',hex(LP))
assert LF<=0x3D00, ('FSEL+NET overlaps 0x7D00 state',hex(LF))
assert sl+ll<=0x77FF, ('LOAD overlaps nseglog at 0x77FF',hex(sl+ll))

# Check unapi trampoline size <= 256
ut0=sym('_unapi_tramp'); ut1=sym('_unapi_tramp_end')
assert ut1-ut0 <= 512, ('unapi_tramp too big (>512)', ut1-ut0)

FMHB=0x7D90; fmhb=bytearray(); lzd=bytearray(); visb=bytearray()
d=bytearray(65536); pl=bytearray(LP); fs=bytearray(LF); hi=0; mark=False; mk2=False
for l in open('trkplay.ihx'):
    n=int(l[1:3],16); a=int(l[3:7],16); t=int(l[7:9],16)
    if t!=0: continue
    b=bytes.fromhex(l[9:9+2*n])
    if a==0xFFF0: mark=True; continue
    if a==0xFFF1: mk2=True; continue
    if 0x8000<=a<0x8400:
        off=a-0x8000
        if len(lzd)<off+n: lzd.extend(bytes(off+n-len(lzd)))
        lzd[off:off+n]=b
        continue
    if 0xA000<=a<0xB000:
        off=a-0xA000
        if len(visb)<off+n: visb.extend(bytes(off+n-len(visb)))
        visb[off:off+n]=b
        continue
    if FMHB<=a<0x8000:
        off=a-FMHB
        if len(fmhb)<off+n: fmhb.extend(bytes(off+n-len(fmhb)))
        fmhb[off:off+n]=b
        continue
    if mk2 and 0x4000<=a<0x4000+LF: fs[a-0x4000:a-0x4000+n]=b
    elif mark and 0x4000<=a<0x4000+LP: pl[a-0x4000:a-0x4000+n]=b
    else: d[a:a+n]=b; hi=max(hi,a+n)
assert hi<=0x8000, hex(hi)
assert len(fmhb)>0 and len(lzd)>0, 'FMH or LZDEC missing'

# Initialize persistent selector/network state in every newly allocated fs_seg.
# Otherwise a reused mapper segment can retain state from a previous launch.
fs.extend(bytes(0x4000-len(fs)))

pl_z = lz_pack(bytes(pl))
fm_z = lz_pack(bytes(fmhb))
fs_z = lz_pack(bytes(fs))
ld_raw = bytes(d[sl:sl+ll])
ld_z = lz_pack(ld_raw)

# LOAD is stored compressed in the COM. File layout: resident | lzdec | ld_z | pl_z+fm_z+fs_z.
# At startup _ld_unpack moves the tail up (ending at 0xC800), puts lzdec at 0x8000, places
# ld_z at the end of the LOAD area (+margin, in-place safe) and the other streams at
# 0x7800.. and after lzdec, then unpacks LOAD in place.
LDSHIFT = 32
ld_src = sl + ll - len(ld_z) + LDSHIFT
assert ld_src > sl, 'LOAD does not compress'
LOW = max(0x7800, ld_src + len(ld_z))
assert LOW < 0x8000, ('compressed LOAD too big', hex(LOW))
LOWLEN = 0x8000 - LOW
vis_z = lz_pack(bytes(visb))
combined = pl_z + fm_z + fs_z + vis_z
base = 0x8000 + len(lzd)
def packed_addr(off):
    return LOW + off if off < LOWLEN else base + off - LOWLEN
# combined streams stay where the tail was relocated (R + lzd + ld_z)
tail = bytes(lzd) + ld_z + combined
R = 0xC800 - len(tail)
comb_at = R + len(lzd) + len(ld_z)
pl_off = comb_at
fm_off = comb_at + len(pl_z)
fs_off = comb_at + len(pl_z) + len(fm_z)
vis_off = fs_off + len(fs_z)
assert comb_at + len(combined) <= 0xC800, ('relocated tail exceeds 0xC800', hex(comb_at+len(combined)))
RT = packed_addr(len(combined))          # runtime end of compressed data
tail = bytes(lzd) + ld_z + combined
assert R >= sl, 'tail does not fit'
assert R + len(lzd) <= 0x8000
E = sl + len(tail)
# relocation table for _ld_unpack
tab = sym('_ld_tab')
vals = [len(tail), R, len(lzd), ld_src, len(ld_z), len(combined), LOW, LOWLEN, base, sl]
for k,v in enumerate(vals):
    lzd[tab-0x8000+2*k] = v & 0xFF; lzd[tab-0x8000+2*k+1] = v >> 8
tail = bytes(lzd) + ld_z + combined
d[sl:sl+len(tail)] = tail
print('reloc: tail',len(tail),'R',hex(R),'ld_src',hex(ld_src),'LOW',hex(LOW),'RT end',hex(RT))

# Patch _pl_off, _fm_off and _fs_off in resident _CODE
pl_sym = sym('_pl_off')
fm_sym = sym('_fm_off')
fs_sym = sym('_fs_off')
d[pl_sym] = pl_off & 0xFF; d[pl_sym+1] = pl_off >> 8
d[fm_sym] = fm_off & 0xFF; d[fm_sym+1] = fm_off >> 8
d[fs_sym] = fs_off & 0xFF; d[fs_sym+1] = fs_off >> 8
vo=sym('vis_off')
d[vo] = vis_off & 0xFF; d[vo+1] = vis_off >> 8
print('vis_off sym', hex(vo))

# main's "call _ld_unpack" must reach the unpacker at its FILE location (lzdec is not at 0x8000 yet)
unp = sym('_ld_unpack')
ent = sl + unp - 0x8000
pat = bytes([0xCD, unp & 0xFF, unp >> 8])
hits = [a for a in range(0x100, sl-2) if d[a:a+3] == pat]
assert len(hits) == 1, ('ld_unpack call sites', hits)
d[hits[0]+1] = ent & 0xFF; d[hits[0]+2] = ent >> 8
print('ld_unpack entry at', hex(ent))
assert E<=0xC800, ('COM end overlaps page-3 resident tables at 0xC800',hex(E))
open(os.environ['OUTCOM'],'wb').write(d[0x100:E])
open('play.inc','w').write('')
print(f'UNAPI tramp: {ut1-ut0} B')
print(f'LZSS: PLAY {LP}->{len(pl_z)}, FMH {len(fmhb)}->{len(fm_z)}, FSEL+NET {LF}->{len(fs_z)}, LOAD {ll}->{len(ld_z)} at {hex(ld_src)}')
print('COM size',len(d[0x100:E]),'COM end',hex(E),'free to 0xC800',0xC800-E,
      'resident+data end',hex(sl),'CH+FNT end',hex(sl+32*sz+1536),
      'page0 free',0x4000-(sl+32*sz+1536),'LOAD end',hex(sl+ll),'FSEL+NET len',hex(LF))
P
