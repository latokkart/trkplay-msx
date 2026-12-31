	.module netasm
	.r800
	.globl _url_enc, _hdr_kb, _n_size, _hdr_find, _n_num, __divuint, __moduint
	.area _FSEL

; uint8_t url_enc(char *dst, const char *src, uint8_t maxlen)
_url_enc:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	c,l
	ld	b,h
	ld	l,#0

ue_loop:
	ld	a,(de)
	or	a,a
	jr	z,ue_done
	ld	a,l
	add	a,#3
	cp	a,4(ix)
	jr	nc,ue_done
	ld	a,(de)
	inc	de
	cp	a,#0x20
	jr	nz,ue_nsp
	ld	a,#'+'
	call	ue_store
	jr	ue_loop
ue_nsp:
	cp	a,#'0'
	jr	c,ue_hex
	cp	a,#'z'+1
	jr	nc,ue_hex
	cp	a,#'?'
	jr	z,ue_hex
	cp	a,#'&'
	jr	z,ue_hex
	cp	a,#'='
	jr	z,ue_hex
	cp	a,#'%'
	jr	z,ue_hex
	call	ue_store
	jr	ue_loop
ue_hex:
	push	af
	ld	a,#'%'
	call	ue_store
	pop	af
	push	af
	rrca
	rrca
	rrca
	rrca
	and	a,#0x0f
	call	ue_nib
	call	ue_store
	pop	af
	and	a,#0x0f
	call	ue_nib
	call	ue_store
	jr	ue_loop
ue_done:
	ld	a,l
	ld	h,#0
	add	hl,bc
	ld	(hl),#0
	pop	ix
	pop	hl
	inc	sp
	jp	(hl)

ue_store:
	push	de
	push	hl
	ld	h,#0
	add	hl,bc
	ld	(hl),a
	pop	hl
	inc	l
	pop	de
	ret

ue_nib:
	cp	a,#10
	jr	c,ue_dig
	add	a,#'A'-10
	ret
ue_dig:
	add	a,#'0'
	ret

; scratch 0x8EC0: b0,b1,b2, limit lo, limit hi
HK = 0x8EC0

; uint16_t hdr_kb(uint16_t hend) HL=hend, returns KB in DE
_hdr_kb:
	ld	(HK+3),hl
	ld	de,#hk_name
	call	_hdr_find
	ld	a,d
	and	a,e
	inc	a
	jr	nz,hk_go
	ld	de,#0
	ret
hk_go:
	xor	a,a
	ld	(HK),a
	ld	(HK+1),a
	ld	(HK+2),a
	ld	hl,(HK+3)
	ld	bc,#0x9000
	add	hl,bc
	ld	(HK+3),hl
	ex	de,hl
	add	hl,bc		; HL = RXBUF + index
hk_loop:
	ld	de,(HK+3)
	ld	a,l
	sub	a,e
	ld	a,h
	sbc	a,d
	jr	nc,hk_end
	ld	a,(hl)
	cp	a,#'0'
	jr	c,hk_end
	cp	a,#'9'+1
	jr	nc,hk_end
	sub	a,#'0'
	ld	b,a		; digit
	inc	hl
	push	hl
	; value = value*10 + digit, 24-bit little endian
	ld	a,(HK)
	ld	l,a
	ld	h,#0
	call	times10
	ld	a,l
	add	a,b
	ld	(HK),a
	ld	a,h
	adc	a,#0
	ld	c,a		; carry into next
	ld	a,(HK+1)
	ld	l,a
	ld	h,#0
	call	times10
	ld	a,l
	add	a,c
	ld	(HK+1),a
	ld	a,h
	adc	a,#0
	ld	c,a
	ld	a,(HK+2)
	ld	l,a
	ld	h,#0
	call	times10
	ld	a,l
	add	a,c
	ld	(HK+2),a
	pop	hl
	jr	hk_loop
hk_end:
	; kb = (b2<<6) | (b1>>2)
	ld	a,(HK+2)
	ld	l,a
	ld	h,#0
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	ld	a,(HK+1)
	rrca
	rrca
	and	a,#0x3f
	or	a,l
	ld	l,a
	; remainder
	ld	a,(HK+1)
	and	a,#3
	ld	b,a
	ld	a,(HK)
	or	a,b
	jr	z,hk_nr
	inc	hl
hk_nr:
	ex	de,hl
	ret

; HL = HL * 10, HL small
times10:
	ld	d,h
	ld	e,l
	add	hl,hl
	add	hl,hl
	add	hl,de
	add	hl,hl
	ret

hk_name:
	.ascii "Content-Length:"
	.db 0

; void n_size(char *dst, uint16_t kb) HL=dst DE=kb
_n_size:
	push	hl
	ld	a,d
	or	a,e
	jr	nz,ns_nz
	pop	hl
	ld	a,#' '
	ld	(hl),a
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),#'-'
	inc	hl
	ld	(hl),#0
	ret
ns_nz:
	ld	a,d
	cp	a,#3
	jr	c,ns_k
	jr	nz,ns_m
	ld	a,e
	cp	a,#0xe8
	jr	c,ns_k
ns_m:
	ld	hl,#51
	add	hl,de
	ld	de,#102
	call	__divuint
	push	de
	ex	de,hl
	ld	de,#10
	call	__divuint
	ld	hl,#0x8EB0
	call	_n_num
	ld	c,a
	ld	b,#0
	ld	hl,#0x8EB0
	add	hl,bc
	ld	(hl),#'.'
	inc	hl
	pop	de
	push	hl
	ex	de,hl
	ld	de,#10
	call	__moduint
	pop	bc
	ld	a,e
	add	a,#'0'
	ld	(bc),a
	inc	bc
	ld	a,#'M'
	ld	(bc),a
	inc	bc
	jr	ns_len
ns_k:
	ld	hl,#0x8EB0
	call	_n_num
	ld	c,a
	ld	b,#0
	ld	hl,#0x8EB0
	add	hl,bc
	ld	(hl),#'K'
	inc	hl
	ld	c,l
	ld	b,h
ns_len:
	ld	hl,#0x8EB0
	ld	a,c
	sub	a,l
	ld	e,a		; E = length
	pop	hl		; dst
	push	hl
	ld	b,#5
	ld	a,#' '
ns_sp:
	ld	(hl),a
	inc	hl
	djnz	ns_sp
	pop	hl
	push	hl
	ld	a,#5
	sub	a,e
	jr	nc,ns_al
	xor	a,a
	ld	e,#5
ns_al:
	ld	c,a
	ld	b,#0
	add	hl,bc		; dest write
	ex	de,hl		; DE=dest, L=len
	ld	b,l
	ld	hl,#0x8EB0
ns_cp:
	ld	a,(hl)
	ld	(de),a
	inc	hl
	inc	de
	djnz	ns_cp
	pop	hl
	ld	bc,#5
	add	hl,bc
	ld	(hl),#0
	ret

	.globl _net_pick_genre, _n_showst, _http_get_text, _http_body, _copy_field, _n_nl, _n_setst
	.globl _n_put, _n_sep, _n_clr, _n_row, _n_key, _n_str, _n_num

; scratch
GP = 0x8ED0
; GP+0 cnt, GP+1 cur, GP+2 top, GP+3..4 p, GP+5 r

_net_pick_genre:
	ld	hl,#gp_load
	call	_n_showst
	ld	hl,#gp_path
	call	_http_get_text
	ex	de,hl
	bit	7,h
	jr	z,gp_ok
	xor	a,a
	ret
gp_ok:
	ld	de,#GP+6
	call	_http_body
	ex	de,hl
	ld	a,h
	or	a,l
	jr	nz,gp_body
	xor	a,a
	ret
gp_body:
	ld	(GP+3),hl
	xor	a,a
	ld	(GP),a
	ld	(GP+1),a
	ld	(GP+2),a
gp_parse:
	ld	hl,(GP+3)
	ld	a,(hl)
	or	a,a
	jr	z,gp_parsed
	ld	a,(GP)
	cp	a,#48
	jr	nc,gp_parsed
	ld	a,(hl)
	cp	a,#13
	jr	z,gp_skip
	cp	a,#10
	jr	nz,gp_line
gp_skip:
	inc	hl
	ld	(GP+3),hl
	jr	gp_parse
gp_line:
	; e = &NENTS[cnt] = 0xA000 + cnt*80
	ld	a,(GP)
	call	gp_ent
	push	de
	ld	hl,#0x8E80
	ld	de,#GP+3
	ld	a,#6
	push	af
	inc	sp
	call	_copy_field
	pop	de
	push	de
	ld	hl,#GP+3
	ex	de,hl		; HL=entry dst, DE=pp
	ld	a,#10
	push	af
	inc	sp
	call	_copy_field
	pop	de
	push	de
	ld	hl,#42
	add	hl,de
	ld	de,#GP+3
	ld	a,#38
	push	af
	inc	sp
	call	_copy_field
	ld	hl,(GP+3)
	call	_n_nl
	ex	de,hl
	ld	(GP+3),hl
	pop	de
	ld	a,(de)
	or	a,a
	jr	z,gp_parse
	ld	hl,#GP
	inc	(hl)
	jr	gp_parse
gp_parsed:
	ld	a,(GP)
	or	a,a
	jp	nz,gp_loop
	ld	hl,#gp_none
	call	_n_setst
	xor	a,a
	ret

gp_loop:
	; if cur<top top=cur
	ld	a,(GP+1)
	ld	hl,#GP+2
	cp	a,(hl)
	jr	nc,gp_t2
	ld	(hl),a
gp_t2:
	; if cur>=top+19 top=cur-18
	ld	a,(GP+2)
	add	a,#19
	ld	b,a
	ld	a,(GP+1)
	cp	a,b
	jr	c,gp_draw0
	sub	a,#18
	ld	(GP+2),a
gp_draw0:
	ld	a,#0
	ld	de,#gp_title
	call	_n_put
	ld	a,#1
	call	_n_sep
	ld	a,#21
	call	_n_sep
	xor	a,a
	ld	(GP+5),a
gp_rows:
	call	_n_clr
	ld	a,(GP+2)
	ld	hl,#GP+5
	add	a,(hl)
	ld	c,a		; idx
	ld	a,(GP)
	cp	a,c
	jr	c,gp_blank
	jr	z,gp_blank
	ld	hl,#0xC360
	ld	a,(GP+1)
	cp	a,c
	ld	a,#' '
	jr	nz,gp_mark
	ld	a,#'>'
gp_mark:
	ld	(hl),a
	inc	hl
	ld	(hl),#' '
	ld	hl,#0xC362
	ld	a,c
	inc	a
	ld	e,a
	ld	d,#0
	push	bc
	call	_n_num
	pop	bc
	ld	e,a
	ld	d,#0
	ld	hl,#0xC362
	add	hl,de
	ld	(hl),#'.'
	inc	hl
	ld	(hl),#' '
	inc	hl
	push	hl
	ld	a,c
	call	gp_ent
	ld	hl,#42
	add	hl,de
	ex	de,hl
	pop	hl
	call	_n_str
gp_blank:
	ld	a,(GP+5)
	add	a,#2
	ld	de,#0xC360
	call	_n_row
	ld	hl,#GP+5
	inc	(hl)
	ld	a,(hl)
	cp	a,#19
	jr	c,gp_rows
	ld	a,#22
	ld	de,#gp_empty
	call	_n_put
	ld	a,#23
	ld	de,#gp_empty
	call	_n_put
	call	_n_key
	cp	a,#0x1B
	jr	nz,gp_k1
	xor	a,a
	ret
gp_k1:
	cp	a,#0x1E
	jr	nz,gp_k2
	ld	a,(GP+1)
	or	a,a
	jp	z,gp_loop
	dec	a
	ld	(GP+1),a
	jp	gp_loop
gp_k2:
	cp	a,#0x1F
	jr	nz,gp_k3
	ld	a,(GP+1)
	inc	a
	ld	hl,#GP
	cp	a,(hl)
	jp	nc,gp_loop
	ld	(GP+1),a
	jp	gp_loop
gp_k3:
	cp	a,#0x20
	jr	z,gp_sel
	cp	a,#0x0D
	jp	nz,gp_loop
gp_sel:
	ld	a,(GP+1)
	call	gp_ent
	ld	hl,#0x7D40
	ex	de,hl
	ld	bc,#10
	ldir
	ld	a,(GP+1)
	call	gp_ent
	ld	hl,#42
	add	hl,de
	ld	de,#0x7D70
	ld	bc,#31
	ldir
	xor	a,a
	ld	(0x7D8F),a
	ld	a,#7
	ld	(0x7D02),a
	ld	hl,#1
	ld	(0x7D06),hl
	ld	a,#1
	ret

; A=index -> DE = 0xA000 + A*80
gp_ent:
	ld	e,a
	ld	d,#0
	ld	l,a
	ld	h,#0
	add	hl,hl
	add	hl,hl
	add	hl,de
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	ld	de,#0xA000
	add	hl,de
	ex	de,hl
	ret

gp_load: .ascii "Loading..."
	.db 0
gp_path: .ascii "/genres"
	.db 0
gp_none: .ascii "No genres"
	.db 0
gp_title: .ascii "TRKPLAY NET  Genre  [Up/Dn] Move  [Spc] Open  [ESC] Back"
	.db 0
gp_empty: .db 0

	.globl _net_draw, _n_size, _net_nav

; void net_draw(void)
_net_draw:
	call	_n_clr
	ld	hl,#0xC360
	ld	de,#dr_title
	call	_n_str
	ld	c,a		; n
	ld	a,(0x7D02)
	cp	a,#7
	jr	nz,dr_lab
	ld	a,(0x7D70)
	or	a,a
	jr	z,dr_lab
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	de,#dr_genre
	push	bc
	call	_n_str
	pop	bc
	add	a,c
	ld	c,a
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	de,#0x7D70
	call	_n_str
	jr	dr_page
dr_lab:
	ld	a,(0x7D02)
	cp	a,#9
	jr	c,dr_lok
	ld	a,#8
dr_lok:
	ld	l,a
	ld	h,#0
	add	hl,hl
	ld	de,#dr_labels
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	push	bc
	call	_n_str
	pop	bc
	add	a,c
	ld	c,a
	ld	a,(0x7D02)
	cp	a,#8
	jr	nz,dr_q
	ld	a,(0x7E11)
	or	a,a
	jr	z,dr_page
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	(hl),#':'
	inc	c
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	(hl),#' '
	inc	c
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	de,#0x7E11
	call	_n_str
	jr	dr_page
dr_q:
	ld	a,(0x7D02)
	cp	a,#5
	jr	z,dr_qq
	cp	a,#6
	jr	nz,dr_page
dr_qq:
	ld	a,(0x7D40)
	or	a,a
	jr	z,dr_page
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	(hl),#':'
	inc	hl
	ld	(hl),#' '
	inc	c
	inc	c
	ld	hl,#0xC360
	ld	b,#0
	add	hl,bc
	ld	de,#0x7D40
	call	_n_str

dr_page:
	ld	c,#42
	ld	a,(0x7D02)
	cp	a,#4
	jr	nz,dr_pn
	ld	hl,#0xC360+42
	ld	de,#dr_more
	call	_n_str
	jp	dr_fmt
dr_pn:
	ld	hl,#0xC360+42
	ld	de,#dr_p
	call	_n_str
	ld	c,a
	ld	hl,#0xC360+42
	ld	b,#0
	add	hl,bc
	ld	de,(0x7D06)
	push	bc
	call	_n_num
	pop	bc
	add	a,c
	ld	c,a
	ld	a,(0x7D39)
	or	a,a
	jr	z,dr_fmt
	ld	hl,#0xC360+42
	ld	b,#0
	add	hl,bc
	ld	(hl),#'/'
	inc	hl
	ld	de,#0x7D39
	call	_n_str

dr_fmt:
	ld	hl,#0xC360+52
	ld	de,#dr_fmtlbl
	call	_n_str
	ld	c,a
	ld	a,(0x7D03)
	and	a,#3
	ld	l,a
	ld	h,#0
	add	hl,hl
	ld	de,#dr_fmts
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ld	hl,#0xC360+52
	ld	b,#0
	add	hl,bc
	call	_n_str
	ld	hl,#0xC360+62
	ld	de,#dr_max
	call	_n_str
	ld	c,a
	ld	a,(0x7D04)
	and	a,#3
	jr	nz,dr_mx
	ld	hl,#0xC360+62
	ld	b,#0
	add	hl,bc
	ld	de,#dr_off
	call	_n_str
	jr	dr_loop
dr_mx:
	ld	l,a
	ld	h,#0
	add	hl,hl
	ld	de,#dr_maxk
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ld	hl,#0xC360+62
	ld	b,#0
	add	hl,bc
	push	bc
	call	_n_num
	pop	bc
	add	a,c
	ld	c,a
	ld	hl,#0xC360+62
	ld	b,#0
	add	hl,bc
	ld	(hl),#'K'

dr_loop:
	ld	a,(_loopf)
	or	a,a
	ld	de,#dr_lpoff
	jr	z,dr_lp
	ld	de,#dr_lpon
dr_lp:
	ld	hl,#0xC360+72
	call	_n_str
	xor	a,a
	ld	de,#0xC360
	call	_n_row

	; row 1
	call	_n_clr
	ld	hl,#0x8F80
	ld	de,#dr_proxy
	call	_n_str
	ld	c,a
	ld	hl,#0x8F80
	ld	b,#0
	add	hl,bc
	ld	de,#0x7E20
	push	bc
	call	_n_str
	pop	bc
	add	a,c
	ld	c,a
	ld	hl,#0x8F80
	ld	b,#0
	add	hl,bc
	ld	(hl),#':'
	inc	c
	ld	hl,#0x8F80
	ld	b,#0
	add	hl,bc
	ld	de,(0x7D0A)
	push	bc
	call	_n_num
	pop	bc
	add	a,c
	ld	(GP+7),a	; m
	ld	c,a
	ld	b,#44		; st
	cp	a,#37
	jr	c,dr_st
	ld	a,#80
	sub	a,c
	ld	b,a
dr_st:
	ld	hl,#0xC360
	ld	de,#dr_unapi
	push	bc
	call	_n_str
	pop	bc
	ld	de,#0x7D90
	ld	a,(de)
	or	a,a
	jr	nz,dr_drv
	ld	de,#dr_tcp
dr_drv:
	ld	hl,#0xC367
	ld	a,b
	sub	a,#8
	jr	c,dr_nodrv
	jr	z,dr_nodrv
	ld	c,a		; max chars
dr_dcpy:
	ld	a,(de)
	or	a,a
	jr	z,dr_dend
	ld	(hl),a
	inc	hl
	inc	de
	dec	c
	jr	nz,dr_dcpy
dr_dend:
	jr	dr_px
dr_nodrv:
	ld	a,b
	cp	a,#8
	jr	nc,dr_px
	; if st<8 clear st chars
	ld	hl,#0xC360
	ld	a,b
	or	a,a
	jr	z,dr_px
	ld	c,a
	ld	a,#' '
dr_clr:
	ld	(hl),a
	inc	hl
	dec	c
	jr	nz,dr_clr
dr_px:
	; copy proxy m bytes to P3_LINE+st. m stored? lost in C.
	; recompute m length of px string
	ld	a,b
	ld	l,a
	ld	h,#0
	ld	de,#0xC360
	add	hl,de
	ex	de,hl
	ld	hl,#0x8F80
	ld	a,(GP+7)
	ld	c,a
	ld	b,#0
	ldir
	ld	a,#1
	ld	de,#0xC360
	call	_n_row

	; rows
	xor	a,a
	ld	(GP+5),a
dr_row:
	call	_n_clr
	ld	a,(GP+5)
	ld	hl,#0x7D09
	cp	a,(hl)
	jr	nc,dr_next
	call	gp_ent
	push	de
	ld	a,(GP+5)
	ld	hl,#0x7D08
	cp	a,(hl)
	ld	a,#' '
	jr	nz,dr_cur
	ld	a,#'>'
dr_cur:
	ld	(0xC360),a
	ld	hl,#0xC362
	ld	a,(GP+5)
	inc	a
	cp	a,#10
	jr	nc,dr_num
	ld	(hl),#' '
	inc	hl
dr_num:
	ld	a,(GP+5)
	inc	a
	ld	e,a
	ld	d,#0
	push	hl
	call	_n_num
	pop	hl
	ld	e,a
	ld	d,#0
	add	hl,de
	ld	(hl),#'.'
	ld	a,#'['
	ld	(0xC366),a
	pop	de
	push	de
	ld	hl,#10
	add	hl,de
	ex	de,hl
	ld	hl,#0xC367
	call	_n_str
	ld	a,#']'
	ld	(0xC36A),a
	pop	de
	push	de
	ld	hl,#14
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ld	hl,#0xC36C
	call	_n_size
	pop	de
	push	de
	ld	hl,#16
	add	hl,de
	ex	de,hl
	ld	hl,#0xC372
	call	_n_str
	pop	de
	ld	hl,#42
	add	hl,de
	ex	de,hl
	ld	hl,#0xC38C
	call	_n_str
dr_next:
	ld	a,(GP+5)
	add	a,#2
	ld	de,#0xC360
	call	_n_row
	ld	hl,#GP+5
	inc	(hl)
	ld	a,(hl)
	cp	a,#18
	jp	c,dr_row

	ld	a,#20
	call	_n_sep
	ld	a,#21
	ld	de,#dr_h1
	call	_n_put
	ld	a,#22
	ld	de,#dr_h2
	call	_n_put
	ld	a,(0x7DC0)
	or	a,a
	jr	z,dr_keep
	ld	a,#23
	ld	de,#0x7DC0
	call	_n_put
	ret
dr_keep:
	ld	a,(0x7E60)
	or	a,a
	jr	z,dr_ready
	call	_n_clr
	ld	hl,#0xC360
	ld	de,#dr_kmsg
	call	_n_str
	ld	c,a
	ld	b,#0
	ld	hl,#0xC360
	add	hl,bc
	ld	de,#0x7E70
	call	_n_str
	ld	a,#23
	ld	de,#0xC360
	call	_n_row
	ret
dr_ready:
	ld	a,#23
	ld	de,#dr_rdy
	jp	_n_put

.globl _loopf

dr_title: .ascii "TRKPLAY NET  "
	.db 0
dr_genre: .ascii "Genre: "
	.db 0
dr_more: .ascii "[Rt] more"
	.db 0
dr_p: .ascii "P:"
	.db 0
dr_fmtlbl: .ascii "Fmt:"
	.db 0
dr_max: .ascii "Max:"
	.db 0
dr_off: .ascii "Off"
	.db 0
dr_lpon: .ascii "Lp:ON"
	.db 0
dr_lpoff: .ascii "Lp:OFF"
	.db 0
dr_proxy: .ascii "Proxy: "
	.db 0
dr_unapi: .ascii "UNAPI: "
	.db 0
dr_tcp: .ascii "TCP/IP"
	.db 0
dr_kmsg: .ascii "[K] Keep downloaded track as "
	.db 0
dr_rdy: .ascii "Ready. 1-7 browse  S search"
	.db 0
dr_h1: .ascii "[1]A-Z [2]Featured [3]Most DL [4]Top rated [5]New [6]Random [7]Genre [S]Search"
	.db 0
dr_h2: .ascii "[Arrows]Move [Spc]Play [J]ump [R]eset [A]rtist [F]mt [M]ax [H]Proxy [L]oop [ESC]"
	.db 0
dr_l0: .ascii "Featured"
	.db 0
dr_l1: .ascii "Most downloaded"
	.db 0
dr_l2: .ascii "Top rated"
	.db 0
dr_l3: .ascii "New"
	.db 0
dr_l4: .ascii "Random"
	.db 0
dr_l5: .ascii "Search"
	.db 0
dr_l6: .ascii "Artist"
	.db 0
dr_l7: .ascii "Genre"
	.db 0
dr_l8: .ascii "A-Z"
	.db 0
dr_labels:
	.dw dr_l0, dr_l1, dr_l2, dr_l3, dr_l4, dr_l5, dr_l6, dr_l7, dr_l8
dr_f0: .ascii "ALL"
	.db 0
dr_f1: .ascii "MOD"
	.db 0
dr_f2: .ascii "S3M"
	.db 0
dr_f3: .ascii "XM"
	.db 0
dr_fmts:
	.dw dr_f0, dr_f1, dr_f2, dr_f3
dr_maxk:
	.dw 0, 256, 512, 1024

	.globl _net_fetch_list, _hdr_copy, _url_enc, _cat_name

; C = length, append DE string to 0x8E00+C
fl_app:
	push	de
	ld	a,c
	ld	l,a
	ld	h,#0
	ld	de,#0x8E00
	add	hl,de
	pop	de
	push	bc
	call	_n_str
	pop	bc
	add	a,c
	ld	c,a
	ret

fl_num:
	; DE = value
	push	de
	ld	a,c
	ld	l,a
	ld	h,#0
	ld	de,#0x8E00
	add	hl,de
	pop	de
	push	bc
	call	_n_num
	pop	bc
	add	a,c
	ld	c,a
	ret

_net_fetch_list:
	ld	hl,#fl_loading
	call	_n_showst
	ld	c,#0
	ld	de,#fl_list
	call	fl_app
	ld	a,(0x7D02)
	push	bc
	call	_cat_name
	pop	bc
	call	fl_app
	ld	de,#fl_page
	call	fl_app
	ld	de,(0x7D06)
	call	fl_num
	ld	de,#fl_fmt
	call	fl_app
	ld	a,(0x7D03)
	and	a,#3
	ld	l,a
	ld	h,#0
	add	hl,hl
	ld	de,#dr_fmts
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	call	fl_app
	ld	a,(0x7D04)
	and	a,#3
	jr	z,fl_nomax
	push	af
	ld	de,#fl_max
	call	fl_app
	pop	af
	ld	l,a
	ld	h,#0
	add	hl,hl
	ld	de,#dr_maxk
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	call	fl_num
fl_nomax:
	ld	de,#fl_lim
	call	fl_app
	ld	a,(0x7D02)
	cp	a,#8
	jr	nz,fl_noj
	ld	a,(0x7ED1)
	or	a,a
	jr	z,fl_noj
	ld	de,#fl_letter
	call	fl_app
	ld	de,#0x7ED1
	call	fl_app
fl_noj:				; keep the letter: [J] is a letter filter until [1]/[R]
	ld	a,(_net_nav)
	cp	a,#1
	jr	nz,fl_back
	ld	a,(0x7D25)
	or	a,a
	jr	z,fl_nav0
	ld	de,#fl_at
	call	fl_app
	ld	de,#0x7D25
	call	fl_app
	jr	fl_nav0
fl_back:
	cp	a,#2
	jr	nz,fl_nav0
	ld	a,(0x7D11)
	or	a,a
	jr	z,fl_nav0
	ld	de,#fl_at
	call	fl_app
	ld	de,#0x7D11
	call	fl_app
	ld	de,#fl_backstr
	call	fl_app
fl_nav0:
	xor	a,a
	ld	(_net_nav),a
	ld	a,(0x7D02)
	cp	a,#5
	jr	c,fl_noq
	cp	a,#8
	jr	nc,fl_noq
	ld	a,(0x7D40)
	or	a,a
	jr	z,fl_noq
	ld	de,#fl_q
	call	fl_app
	ld	a,c
	ld	l,a
	ld	h,#0
	ld	de,#0x8E00
	add	hl,de
	ld	de,#0x7D40
	ld	a,#118
	sub	a,c
	push	bc
	push	af
	inc	sp
	call	_url_enc
	pop	bc
	add	a,c
	ld	c,a
fl_noq:
	ld	a,c
	ld	l,a
	ld	h,#0
	ld	de,#0x8E00
	add	hl,de
	ld	(hl),#0
	ld	hl,#0x8E00
	call	_http_get_text
	ex	de,hl
	bit	7,h
	jr	z,fl_got
fl_fail:
	xor	a,a
	ret
fl_got:
	ld	de,#0x7E10
	call	_http_body
	ex	de,hl
	ld	a,h
	or	a,l
	jr	z,fl_fail
	ld	(GP+3),hl
	ld	de,#0x9000
	or	a,a
	sbc	hl,de
	push	hl		; hlen
	ld	de,#fl_xs
	ld	bc,#0x7D11
	ld	a,#20
	call	fl_hdr
	pop	hl
	push	hl
	ld	de,#fl_xn
	ld	bc,#0x7D25
	ld	a,#20
	call	fl_hdr
	pop	hl
	push	hl
	ld	de,#fl_xp
	ld	bc,#0x7D39
	ld	a,#7
	call	fl_hdr
	pop	hl
	ld	de,#fl_xl
	ld	bc,#0x7E11
	ld	a,#4
	call	fl_hdr
	xor	a,a
	ld	(0x7D09),a
	ld	(0x7D08),a
fl_lines:
	ld	hl,(GP+3)
	ld	a,(hl)
	or	a,a
	jp	z,fl_done
	ld	a,(0x7D09)
	cp	a,#18
	jp	nc,fl_done
	ld	a,(hl)
	cp	a,#13
	jr	z,fl_sk
	cp	a,#10
	jr	nz,fl_line
fl_sk:
	inc	hl
	ld	(GP+3),hl
	jr	fl_lines
fl_line:
	ld	a,(0x7D09)
	call	gp_ent
	push	de
	ld	hl,#0x8E80
	ld	de,#GP+3
	ld	a,#8
	call	fl_cf
	pop	de
	push	de
	ld	hl,#GP+3
	ex	de,hl
	ld	a,#10
	call	fl_cf
	pop	de
	push	de
	ld	hl,#10
	add	hl,de
	ld	de,#GP+3
	ld	a,#4
	call	fl_cf
	ld	hl,#0x8E90
	ld	de,#GP+3
	ld	a,#10
	call	fl_cf
	pop	de
	push	de
	ld	hl,#16
	add	hl,de
	ld	de,#GP+3
	ld	a,#26
	call	fl_cf
	pop	de
	push	de
	ld	hl,#42
	add	hl,de
	ld	de,#GP+3
	ld	a,#38
	call	fl_cf
	ld	hl,(GP+3)
	call	_n_nl
	ex	de,hl
	ld	(GP+3),hl
	; parse kb
	ld	hl,#0x8E90
	ld	de,#0
fl_kb:
	ld	a,(hl)
	sub	a,#'0'
	jr	c,fl_kbd
	cp	a,#10
	jr	nc,fl_kbd
	push	hl
	ld	h,d
	ld	l,e
	add	hl,hl
	ld	b,h
	ld	c,l
	add	hl,hl
	add	hl,hl
	add	hl,bc
	ld	c,a
	ld	b,#0
	add	hl,bc
	ex	de,hl
	pop	hl
	inc	hl
	jr	fl_kb
fl_kbd:
	pop	hl
	ld	bc,#14
	add	hl,bc
	ld	(hl),e
	inc	hl
	ld	(hl),d
	ld	a,(0x7D09)
	call	gp_ent
	ld	a,(de)
	or	a,a
	jp	z,fl_lines
	ld	hl,#0x7D09
	inc	(hl)
	jp	fl_lines
fl_done:
	ld	a,(0x7D09)
	or	a,a
	ld	hl,#fl_nores
	jr	z,fl_st
	ld	hl,#fl_empty
fl_st:
	call	_n_setst
	ld	a,#1
	ret

; call copy_field HL dst DE pp, A max
fl_cf:
	pop	bc		; return address; arg must sit above it
	push	af
	inc	sp		; 1-byte max
	push	bc
	jp	_copy_field

; hdr_copy(n, name, dst, maxl) HL=n DE=name, dst BC, max A
; sdcccall: first HL, second DE, rest stack
fl_hdr:
	push	af
	inc	sp
	push	bc
	call	_hdr_copy
	ret

fl_loading: .ascii "Loading..."
	.db 0
fl_list: .ascii "/list?cat="
	.db 0
fl_page: .ascii "&page="
	.db 0
fl_fmt: .ascii "&fmt="
	.db 0
fl_max: .ascii "&maxkb="
	.db 0
fl_lim: .ascii "&limit=18"
	.db 0
fl_letter: .ascii "&letter="
	.db 0
fl_at: .ascii "&at="
	.db 0
fl_backstr: .ascii "&back=1"
	.db 0
fl_q: .ascii "&q="
	.db 0
fl_xs: .ascii "X-Start:"
	.db 0
fl_xn: .ascii "X-Next:"
	.db 0
fl_xp: .ascii "X-Pages:"
	.db 0
fl_xl: .ascii "X-Letter:"
	.db 0
fl_nores: .ascii "No results"
	.db 0
fl_empty: .db 0
