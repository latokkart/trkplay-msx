import sys,re
# v8: split xmplay.asm into resident _CODE (xmplay.asm), load-only _LOAD (xmplay_l.asm), play-only _PLAY (xmplay_p.asm, page-1 segment)
LOAD="fread_,fseek_,ld_show,chk,load_patterns,load_instruments,load_xm,load_mod,mod_note,mod_tag,mod_per,load_s3m,s3m_c2spd,s3m_fx,s3m_semi,s3m_get,s3m_fxt,plan,total_bytes,fit,upload,scan,mx_setup,load_info,ld_bar,opl_init,alloc,fopen_,ovl_end,mkstatic,mkofs,hw_hdr,hdr_at,ram_probe,opl_detect".split(',')
PLAY=sys.argv[2].split(',')
FSEL=sys.argv[3].split(',') if len(sys.argv)>3 else []
L=open(sys.argv[1]).read().split('\n'); o=[]
hd=lambda n,a:['\t.module xmplay_'+n,'\t.r800','\t.optsdcc -mr800 sdcccall(1)']
SF=[l for l in L if re.match(r'^_\w+\s*=\s*0x',l)]
p=hd('p','_PLAY')+SF+['\t.area _PLAY']; ld=hd('l','_LOAD')+SF+['\t.area _LOAD']; f=hd('f','_FSEL')+SF+['\t.area _FSEL']; cur=None
for l in L:
    m=re.match(r'^(_\w+)::?\s*$',l)
    if cur is not None and (re.match(r'^;\s*-{10}',l) or l.startswith('\t.area')): cur=None
    if m:
        n=m.group(1)[1:]
        if n in PLAY: cur=p
        elif n in LOAD: cur=ld
        elif n in FSEL: cur=f
    l=re.sub(r'^(_\w+):(\s*)$',r'\1::\2',l)
    (cur if cur is not None else o).append(l)
open(sys.argv[1],'w').write('\n'.join(o)); open(sys.argv[1][:-4]+'_p.asm','w').write('\n'.join(p)+'\n'); open(sys.argv[1][:-4]+'_f.asm','w').write('\n'.join(f)+'\n'); open(sys.argv[1][:-4]+'_l.asm','w').write('\n'.join(ld)+'\n')
