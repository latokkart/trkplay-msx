;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.0 #15242 (Linux)
;--------------------------------------------------------
	.module trkplay
	.r800
	
	.optsdcc -mr800 sdcccall(1)
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _main
	.globl _play_run
	.globl _fsel
	.globl _fs_replay
	.globl _net_enter
	.globl _net_init
	.globl _dosix
	.globl _chan_tick_s
	.globl _open_pattern
	.globl _do_tick
	.globl _vis_chk
	.globl _vis_vdp
	.globl _chan_tick
	.globl _do_row
	.globl _calc_dur
	.globl _ovl_end
	.globl _load_info
	.globl _seg_dup
	.globl _seg_decomp
	.globl _get_p1
	.globl _put_p1
	.globl _load_patterns
	.globl _vis_tst
	.globl _vis_set
	.globl _vis_clr
	.globl _pat_map
	.globl _expand8
	.globl _halve16
	.globl _out16hi
	.globl _out16be
	.globl _in8
	.globl _out8
	.globl _mul16
	.globl _delta16
	.globl _delta8
	.globl _set_width80
	.globl _fre_seg
	.globl _set_cpu
	.globl _get_cpu
	.globl _print_req
	.globl _set_r800
	.globl _map_init
	.globl _all_seg_any
	.globl _all_seg
	.globl _put_p2s
	.globl _put_p2
	.globl _bdos
	.globl _vis_on
	.globl _ld_pct
	.globl _fs_seg
	.globl _hv_any
	.globl _hv_t
	.globl _hv_nf
	.globl _hv_st
	.globl _g_rp
	.globl _ld_q
	.globl _ld_span
	.globl _ld_base
	.globl _ld_st
	.globl _ld_nx
	.globl _g_tsum
	.globl _g_tmax
	.globl _t_prev
	.globl _fl_any
	.globl _vdirty
	.globl _vt
	.globl _vl
	.globl _vg
	.globl _vw
	.globl _vaddr
	.globl _ch_fl
	.globl _nchp
	.globl _pend
	.globl _ppos
	.globl _play_acc
	.globl _song_secs
	.globl _play_secs
	.globl _g_speed
	.globl _g_bpm
	.globl _g_row
	.globl _g_pos
	.globl _g_rows
	.globl _g_ticks
	.globl _pos
	.globl _gvol
	.globl _tick
	.globl _loopf
	.globl _g_tol
	.globl _g_tob
	.globl _ld_mxt
	.globl _ld_tot
	.globl _ld_rd
	.globl _ninst
	.globl _nch
	.globl _instslt
	.globl _instseg
	.globl _maptab
	.globl _g_kb
	.globl _g_state
	.globl _g_fmt
	.globl _s3m_fxt
	.globl _s3m_semi
	.globl _mod_per
	.globl _LIN
	.globl _SINT
	.globl _PANT
	.globl _LT
	.globl _ld_show
;--------------------------------------------------------
; special function registers
;--------------------------------------------------------
_OREG	=	0x007e
_ODAT	=	0x007f
_OSTAT	=	0x00c4
_FREG0	=	0x00c4
_FDAT0	=	0x00c5
_FREG1	=	0x00c6
_FDAT1	=	0x00c7
_TMRL	=	0x00e6
_TMRH	=	0x00e7
_PPIC	=	0x00aa
_PPIB	=	0x00a9
_VDPD	=	0x0098
_VDPC	=	0x0099
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _DATA
_g_fmt::
	.ds 1
_s3m_adlib_ins:
	.ds 1
_s3m_adlib_ch:
	.ds 1
_g_state::
	.ds 1
_g_kb::
	.ds 2
_maptab::
	.ds 2
_ramkb8:
	.ds 1
_R:
	.ds 6
_instseg::
	.ds 8
_instslt::
	.ds 8
_songlen:
	.ds 2
_restart:
	.ds 2
_npat:
	.ds 2
_flags:
	.ds 2
_tempo:
	.ds 2
_bpm0:
	.ds 2
_nch::
	.ds 2
_ninst::
	.ds 2
_nsegs:
	.ds 1
_ld_rd::
	.ds 4
_ld_tot::
	.ds 4
_ld_mxt::
	.ds 4
_g_tob::
	.ds 2
_g_tol::
	.ds 2
_g_ntk:
	.ds 2
_quit:
	.ds 1
_endf:
	.ds 1
_ejump:
	.ds 1
_loopf::
	.ds 1
_tl_row:
	.ds 1
_tl_on:
	.ds 1
_tl_t:
	.ds 4
_pat_nomem:
	.ds 2
_inst_nomem:
	.ds 1
_mx_nomem:
	.ds 1
_song_cut:
	.ds 1
_pat_alloc_ss:
	.ds 2
_pat_alloc_off:
	.ds 2
_pat_truncated:
	.ds 1
_fpos:
	.ds 4
_n_conv:
	.ds 2
_n_half:
	.ds 2
_n_pp:
	.ds 2
_n_ppfwd:
	.ds 2
_n_long:
	.ds 2
_used:
	.ds 4
_nhalfnames:
	.ds 1
_wraddr:
	.ds 4
_hgok:
	.ds 1
_orig_p1:
	.ds 1
_ps_seg:
	.ds 1
_tick::
	.ds 1
_gvol::
	.ds 1
_speed:
	.ds 1
_row:
	.ds 1
_pdelay:
	.ds 1
_nhw:
	.ds 1
_pos::
	.ds 1
_bpm:
	.ds 2
_tper:
	.ds 2
_g_ticks::
	.ds 2
_g_rows::
	.ds 2
_g_pos::
	.ds 1
_g_row::
	.ds 1
_g_bpm::
	.ds 1
_g_speed::
	.ds 1
_play_secs::
	.ds 2
_song_secs::
	.ds 2
_play_acc::
	.ds 4
_jump_pos:
	.ds 1
_brk_row:
	.ds 2
_ppos::
	.ds 2
_pend::
	.ds 2
_ploop_row:
	.ds 1
_ploop_cnt:
	.ds 1
_nchp::
	.ds 1
_ch_fl::
	.ds 32
_vaddr::
	.ds 64
_vw::
	.ds 1
_vg::
	.ds 1
_vl::
	.ds 1
_vt::
	.ds 1
_vdirty::
	.ds 1
_fl_any::
	.ds 1
_t_prev::
	.ds 1
_g_tmax::
	.ds 2
_g_tsum::
	.ds 4
_hasB:
	.ds 1
_ld_nx::
	.ds 4
_ld_st::
	.ds 4
_ld_base::
	.ds 1
_ld_span::
	.ds 1
_ld_q::
	.ds 1
_tk0:
	.ds 2
_lsv:
	.ds 2
_svt:
	.ds 2
_inrow:
	.ds 1
_g_rp::
	.ds 2
_hv_st::
	.ds 24
_hv_nf::
	.ds 1
_hv_t::
	.ds 48
_hv_any::
	.ds 1
_gvlast:
	.ds 1
_rowpre:
	.ds 1
_pdn:
	.ds 1
_fs_seg::
	.ds 1
_pp_seg:
	.ds 2
_sv_seg:
	.ds 4
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area _INITIALIZED
_cpu0:
	.ds 1
_ramend:
	.ds 4
_ramlim:
	.ds 4
_fh:
	.ds 1
_ld_pct::
	.ds 1
_tl_pos:
	.ds 1
_nhdr:
	.ds 1
_vis_on::
	.ds 1
_init_gvol:
	.ds 1
;--------------------------------------------------------
; absolute external ram data
;--------------------------------------------------------
	.area _DABS (ABS)
;--------------------------------------------------------
; global & static initialisations
;--------------------------------------------------------
	.area _HOME
	.area _GSINIT
	.area _GSFINAL
	.area _GSINIT
;--------------------------------------------------------
; Home
;--------------------------------------------------------
	.area _HOME
	.area _HOME
;--------------------------------------------------------
; code
;--------------------------------------------------------
	.area _CODE
;trkplay.c:36: static uint16_t aseg(void){ uint16_t sg; if(nseglog>=96) return 0xFFFF; sg=all_seg_any(); if(sg!=0xFFFF){ seglog_seg[nseglog]=(uint8_t)sg; seglog_slt[nseglog++]=(uint8_t)(sg>>8); } return sg; }
;	---------------------------------
; Function aseg
; ---------------------------------
_aseg:
	ld	a, (#0x77ff)
	sub	a, #0x60
	jr	C, 00102$
	ld	de, #0xffff
	ret
00102$:
	call	_all_seg_any
	ex	de, hl
	ld	c, e
	ld	b, d
	ld	a, c
	and	a, b
	inc	a
	ret	Z
	ld	hl, #0x77ff
	ld	l, (hl)
	ld	h, #0x00
	ld	bc, #0xc820
	add	hl, bc
	ld	(hl), e
	ld	a, (#0x77ff)
	ld	c, a
	inc	c
	ld	hl, #0x77ff
	ld	(hl), c
	ld	l, a
	ld	h, #0x00
	ld	bc, #0xc920
	add	hl, bc
	ld	(hl), d
	ret
_FNTP:
	.db #0x55	; 85	'U'
	.db #0x45	; 69	'E'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x45	; 69	'E'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x15	; 21
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x65	; 101	'e'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x65	; 101	'e'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x59	; 89	'Y'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x65	; 101	'e'
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x59	; 89	'Y'
	.db #0x55	; 85	'U'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x55	; 85	'U'
	.db #0x56	; 86	'V'
	.db #0x55	; 85	'U'
	.db #0x56	; 86	'V'
	.db #0x55	; 85	'U'
	.db #0x56	; 86	'V'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x65	; 101	'e'
	.db #0x55	; 85	'U'
	.db #0x59	; 89	'Y'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x65	; 101	'e'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x59	; 89	'Y'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x56	; 86	'V'
	.db #0x59	; 89	'Y'
	.db #0x65	; 101	'e'
	.db #0x95	; 149
	.db #0x55	; 85	'U'
	.db #0x56	; 86	'V'
	.db #0x59	; 89	'Y'
	.db #0x59	; 89	'Y'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x65	; 101	'e'
	.db #0x59	; 89	'Y'
	.db #0x59	; 89	'Y'
	.db #0x56	; 86	'V'
	.db #0x96	; 150
	.db #0x95	; 149
	.db #0x65	; 101	'e'
	.db #0x59	; 89	'Y'
	.db #0x59	; 89	'Y'
	.db #0x96	; 150
	.db #0x65	; 101	'e'
	.db #0x59	; 89	'Y'
	.db #0x96	; 150
	.db #0x65	; 101	'e'
	.db #0x59	; 89	'Y'
	.db #0x96	; 150
	.db #0x65	; 101	'e'
	.db #0x59	; 89	'Y'
	.db #0x96	; 150
	.db #0x59	; 89	'Y'
	.db #0x96	; 150
	.db #0x65	; 101	'e'
	.db #0x96	; 150
	.db #0x65	; 101	'e'
	.db #0x96	; 150
	.db #0x59	; 89	'Y'
	.db #0x66	; 102	'f'
	.db #0x99	; 153
	.db #0x65	; 101	'e'
	.db #0x96	; 150
	.db #0x99	; 153
	.db #0x65	; 101	'e'
	.db #0x66	; 102	'f'
	.db #0x99	; 153
	.db #0x59	; 89	'Y'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x99	; 153
	.db #0x99	; 153
	.db #0x59	; 89	'Y'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x66	; 102	'f'
	.db #0x9a	; 154
	.db #0x99	; 153
	.db #0x99	; 153
	.db #0x69	; 105	'i'
	.db #0x66	; 102	'f'
	.db #0x9a	; 154
	.db #0x99	; 153
	.db #0x69	; 105	'i'
	.db #0xa6	; 166
	.db #0x99	; 153
	.db #0x69	; 105	'i'
	.db #0xa6	; 166
	.db #0x99	; 153
	.db #0x66	; 102	'f'
	.db #0x9a	; 154
	.db #0x66	; 102	'f'
	.db #0x9a	; 154
	.db #0x66	; 102	'f'
	.db #0x9a	; 154
	.db #0xa6	; 166
	.db #0x69	; 105	'i'
	.db #0xa6	; 166
	.db #0x69	; 105	'i'
	.db #0x9a	; 154
	.db #0xa6	; 166
	.db #0xa9	; 169
	.db #0x69	; 105	'i'
	.db #0x9a	; 154
	.db #0xa6	; 166
	.db #0xa6	; 166
	.db #0x69	; 105	'i'
	.db #0x6a	; 106	'j'
	.db #0x6a	; 106	'j'
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x9a	; 154
	.db #0x6a	; 106	'j'
	.db #0xaa	; 170
	.db #0xa9	; 169
	.db #0xa9	; 169
	.db #0x9a	; 154
	.db #0x6a	; 106	'j'
	.db #0xaa	; 170
	.db #0xa9	; 169
	.db #0x9a	; 154
	.db #0xaa	; 170
	.db #0x29	; 41
_LT:
	.db #0x7f	; 127
	.db #0x60	; 96
	.db #0x50	; 80	'P'
	.db #0x47	; 71	'G'
	.db #0x40	; 64
	.db #0x3b	; 59
	.db #0x37	; 55	'7'
	.db #0x33	; 51	'3'
	.db #0x30	; 48	'0'
	.db #0x2d	; 45
	.db #0x2b	; 43
	.db #0x29	; 41
	.db #0x27	; 39
	.db #0x25	; 37
	.db #0x23	; 35
	.db #0x22	; 34
	.db #0x20	; 32
	.db #0x1f	; 31
	.db #0x1d	; 29
	.db #0x1c	; 28
	.db #0x1b	; 27
	.db #0x1a	; 26
	.db #0x19	; 25
	.db #0x18	; 24
	.db #0x17	; 23
	.db #0x16	; 22
	.db #0x15	; 21
	.db #0x14	; 20
	.db #0x13	; 19
	.db #0x12	; 18
	.db #0x12	; 18
	.db #0x11	; 17
	.db #0x10	; 16
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0e	; 14
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0c	; 12
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x08	; 8
	.db #0x08	; 8
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x00	; 0
	.db #0x00	; 0
_PANT:
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0d	; 13
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
_SINT:
	.dw #0x0000
	.dw #0x0019
	.dw #0x0032
	.dw #0x004a
	.dw #0x0062
	.dw #0x0078
	.dw #0x008e
	.dw #0x00a2
	.dw #0x00b4
	.dw #0x00c5
	.dw #0x00d4
	.dw #0x00e1
	.dw #0x00ec
	.dw #0x00f4
	.dw #0x00fa
	.dw #0x00fe
	.dw #0x00ff
	.dw #0x00fe
	.dw #0x00fa
	.dw #0x00f4
	.dw #0x00ec
	.dw #0x00e1
	.dw #0x00d4
	.dw #0x00c5
	.dw #0x00b4
	.dw #0x00a2
	.dw #0x008e
	.dw #0x0078
	.dw #0x0062
	.dw #0x004a
	.dw #0x0032
	.dw #0x0019
	.dw #0x0000
	.dw #0xffe7
	.dw #0xffce
	.dw #0xffb6
	.dw #0xff9e
	.dw #0xff88
	.dw #0xff72
	.dw #0xff5e
	.dw #0xff4c
	.dw #0xff3b
	.dw #0xff2c
	.dw #0xff1f
	.dw #0xff14
	.dw #0xff0c
	.dw #0xff06
	.dw #0xff02
	.dw #0xff01
	.dw #0xff02
	.dw #0xff06
	.dw #0xff0c
	.dw #0xff14
	.dw #0xff1f
	.dw #0xff2c
	.dw #0xff3b
	.dw #0xff4c
	.dw #0xff5e
	.dw #0xff72
	.dw #0xff88
	.dw #0xff9e
	.dw #0xffb6
	.dw #0xffce
	.dw #0xffe7
_LIN:
	.db #0xff	; 255
	.db #0xf4	; 244
	.db #0xea	; 234
	.db #0xe0	; 224
	.db #0xd7	; 215
	.db #0xcd	; 205
	.db #0xc5	; 197
	.db #0xbc	; 188
	.db #0xb5	; 181
	.db #0xad	; 173
	.db #0xa6	; 166
	.db #0x9f	; 159
	.db #0x98	; 152
	.db #0x91	; 145
	.db #0x8b	; 139
	.db #0x85	; 133
	.db #0x80	; 128
	.db #0x7a	; 122	'z'
	.db #0x75	; 117	'u'
	.db #0x70	; 112	'p'
	.db #0x6c	; 108	'l'
	.db #0x67	; 103	'g'
	.db #0x63	; 99	'c'
	.db #0x5e	; 94
	.db #0x5a	; 90	'Z'
	.db #0x57	; 87	'W'
	.db #0x53	; 83	'S'
	.db #0x4f	; 79	'O'
	.db #0x4c	; 76	'L'
	.db #0x49	; 73	'I'
	.db #0x46	; 70	'F'
	.db #0x43	; 67	'C'
	.db #0x40	; 64
	.db #0x3d	; 61
	.db #0x3b	; 59
	.db #0x38	; 56	'8'
	.db #0x36	; 54	'6'
	.db #0x34	; 52	'4'
	.db #0x31	; 49	'1'
	.db #0x2f	; 47
	.db #0x2d	; 45
	.db #0x2b	; 43
	.db #0x2a	; 42
	.db #0x28	; 40
	.db #0x26	; 38
	.db #0x25	; 37
	.db #0x23	; 35
	.db #0x22	; 34
	.db #0x20	; 32
	.db #0x1f	; 31
	.db #0x1d	; 29
	.db #0x1c	; 28
	.db #0x1b	; 27
	.db #0x1a	; 26
	.db #0x19	; 25
	.db #0x18	; 24
	.db #0x17	; 23
	.db #0x16	; 22
	.db #0x15	; 21
	.db #0x14	; 20
	.db #0x13	; 19
	.db #0x12	; 18
	.db #0x12	; 18
	.db #0x11	; 17
	.db #0x10	; 16
	.db #0x0f	; 15
	.db #0x0f	; 15
	.db #0x0e	; 14
	.db #0x0e	; 14
	.db #0x0d	; 13
	.db #0x0c	; 12
	.db #0x0c	; 12
	.db #0x0b	; 11
	.db #0x0b	; 11
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x0a	; 10
	.db #0x09	; 9
	.db #0x09	; 9
	.db #0x08	; 8
	.db #0x08	; 8
	.db #0x08	; 8
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x07	; 7
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x06	; 6
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x05	; 5
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x04	; 4
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x03	; 3
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
	.db #0x01	; 1
;trkplay.c:37: static void free_all(void){ uint8_t k; for(k=0;k<nseglog;k++) fre_seg(seglog_seg[k]|((uint16_t)seglog_slt[k]<<8)); nseglog=0; }
;	---------------------------------
; Function free_all
; ---------------------------------
_free_all:
	ld	e, #0x00
00103$:
	ld	hl, #0x77ff
	ld	a, e
	sub	a, (hl)
	jr	NC, 00101$
	ld	l, e
	ld	h, #0x00
	ld	bc, #0xc820
	add	hl, bc
	ld	c, (hl)
	ld	hl, #0xc920
	ld	d, #0x00
	add	hl, de
	ld	b, (hl)
	push	de
	push	bc
	call	_fre_seg
	pop	af
	pop	de
	inc	e
	jr	00103$
00101$:
	ld	hl, #0x77ff
	ld	(hl), #0x00
	ret
;trkplay.c:51: static uint32_t mul32x8(uint32_t a, uint8_t b){ return mul16((uint16_t)a,b)+(mul16((uint16_t)(a>>16),b)<<16); }
;	---------------------------------
; Function mul32x8
; ---------------------------------
_mul32x8:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	af
	ld	c, 4 (ix)
	ld	b, #0x00
	push	de
	pop	iy
	push	hl
	push	bc
	push	de
	push	bc
	push	iy
	call	_mul16
	pop	af
	pop	af
	ld	-4 (ix), l
	ld	-3 (ix), h
	ld	-2 (ix), e
	ld	-1 (ix), d
	pop	de
	pop	bc
	pop	hl
	push	bc
	push	hl
	call	_mul16
	pop	af
	pop	af
	ex	de, hl
	ld	c, -4 (ix)
	ld	b, -3 (ix)
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	add	hl, de
	ld	e, c
	ld	d, b
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:113: static void wr(const char *s, uint16_t n){ R.b=1; R.de=(uint16_t)s; R.hl=n; bdos(0x49,&R); }
;	---------------------------------
; Function wr
; ---------------------------------
_wr:
	ld	c, l
	ld	b, h
	ld	hl, #_R + 1
	ld	(hl), #0x01
	ld	((_R + 2)), bc
	ld	((_R + 4)), de
	ld	hl, #_R
	push	hl
	ld	hl, #0x0049
	push	hl
	call	_bdos
	pop	af
	pop	af
	ret
;trkplay.c:114: static void ps(const char *s){ uint16_t n=0; while(s[n]) n++; wr(s,n); }
;	---------------------------------
; Function ps
; ---------------------------------
_ps:
	ld	de, #0x0000
00101$:
	ld	a, l
	add	a, e
	ld	c, a
	ld	a, h
	adc	a, d
	ld	b, a
	ld	a, (bc)
	or	a, a
	jp	Z, _wr
	inc	de
	jr	00101$
;trkplay.c:115: static void pn(uint32_t v){ char b[11]; uint8_t i=10; b[10]=0; do{ b[--i]='0'+(uint8_t)(v%10); v/=10; }while(v); ps(b+i); }
;	---------------------------------
; Function pn
; ---------------------------------
_pn:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-14
	add	iy, sp
	ld	sp, iy
	ld	c, l
	ld	b, h
	ld	-4 (ix), #0x00
	ld	-1 (ix), #0x0a
00101$:
	dec	-1 (ix)
	push	de
	ld	e, -1 (ix)
	ld	d, #0x00
	ld	hl, #2
	add	hl, sp
	add	hl, de
	pop	de
	ld	-3 (ix), l
	ld	-2 (ix), h
	push	bc
	push	de
	ld	hl, #0x0000
	push	hl
	ld	l, #0x0a
	push	hl
	ld	l, c
	ld	h, b
	call	__modulong
	pop	af
	pop	af
	push	hl
	pop	iy
	ex	de, hl
	pop	de
	pop	bc
	ld	a, l
	add	a, #0x30
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	(hl), a
	ld	hl, #0x0000
	push	hl
	ld	l, #0x0a
	push	hl
	ld	l, c
	ld	h, b
	call	__divulong
	pop	af
	pop	af
	ld	c, l
	ld	b, h
	ld	a, b
	or	a, c
	or	a, d
	or	a, e
	jr	NZ, 00101$
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	call	_ps
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:116: static void nl(void){ ps("\r\n"); }
;	---------------------------------
; Function nl
; ---------------------------------
_nl:
	ld	hl, #___str_0
	jp	_ps
___str_0:
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:119: static uint8_t fopen_(char *nm){ R.a=1; R.de=(uint16_t)nm; if(bdos(0x43,&R)) return 0; fh=R.b; return 1; }
;	---------------------------------
; Function fopen_
; ---------------------------------
_fopen_:
	ex	de, hl
	ld	bc, #_R+0
	ld	a, #0x01
	ld	(bc), a
	ld	((_R + 2)), de
	ld	e, c
	ld	d, b
	push	bc
	push	de
	ld	hl, #0x0043
	push	hl
	call	_bdos
	pop	af
	pop	af
	pop	bc
	ld	a, h
	or	a, l
	jr	Z, 00102$
	xor	a, a
	ret
00102$:
	inc	bc
	ld	a, (bc)
	ld	(_fh+0), a
	ld	a, #0x01
	ret
;trkplay.c:123: static uint16_t fread_(void *b, uint16_t n){ R.b=fh; R.de=(uint16_t)b; R.hl=n; bdos(0x48,&R); ld_rd+=R.hl; return R.hl; }
;	---------------------------------
; Function fread_
; ---------------------------------
_fread_:
	ld	c, l
	ld	b, h
	ld	hl, #(_R + 1)
	ld	a, (_fh)
	ld	(hl), a
	dec	hl
	ld	((_R + 2)), bc
	ld	((_R + 4)), de
	push	hl
	ld	hl, #0x0048
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	bc, (#(_R + 4) + 0)
	ld	de, #0x0000
	ld	hl, #_ld_rd
	ld	a, (hl)
	add	a, c
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, b
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, e
	ld	(hl), a
	jr	NC, 00103$
	inc	hl
	inc	(hl)
00103$:
	ld	de, (#(_R + 4) + 0)
	ret
;trkplay.c:124: static void fseek_(uint32_t o){ R.a=0; R.b=fh; R.de=(uint16_t)(o>>16); R.hl=(uint16_t)o; bdos(0x4A,&R); }
;	---------------------------------
; Function fseek_
; ---------------------------------
_fseek_:
	ld	c, l
	ld	b, h
	ld	hl, #_R
	ld	(hl), #0x00
	inc	hl
	ld	a, (_fh)
	ld	(hl), a
	ld	l, c
	ld	h, b
	ld	((_R + 2)), hl
	ld	((_R + 4)), de
	ld	hl, #_R
	push	hl
	ld	hl, #0x004a
	push	hl
	call	_bdos
	pop	af
	pop	af
	ret
;trkplay.c:125: static void fclose_(void){ R.b=fh; bdos(0x45,&R); }
;	---------------------------------
; Function fclose_
; ---------------------------------
_fclose_:
	ld	hl, #(_R + 1)
	ld	a, (_fh)
	ld	(hl), a
	dec	hl
	push	hl
	ld	hl, #0x0045
	push	hl
	call	_bdos
	pop	af
	pop	af
	ret
;trkplay.c:126: static uint16_t rd16(uint8_t *p){ return p[0]|((uint16_t)p[1]<<8); }
;	---------------------------------
; Function rd16
; ---------------------------------
_rd16:
	ld	c, (hl)
	inc	hl
	ld	d, (hl)
	ld	e, c
	ret
;trkplay.c:127: static uint32_t rd32(uint8_t *p){ return rd16(p)|((uint32_t)rd16(p+2)<<16); }
;	---------------------------------
; Function rd32
; ---------------------------------
_rd32:
	push	hl
	call	_rd16
	pop	hl
	inc	hl
	inc	hl
	push	de
	call	_rd16
	ex	de, hl
	pop	de
	ret
;trkplay.c:131: static void wb(void){ uint8_t n=0; while((OSTAT&1) && --n); if(OSTAT&1) g_tob++; }
;	---------------------------------
; Function wb
; ---------------------------------
_wb:
	ld	b, #0x00
00102$:
	in	a, (_OSTAT)
	rrca
	jr	NC, 00104$
	dec	b
	jr	NZ, 00102$
00104$:
	in	a, (_OSTAT)
	rrca
	ret	NC
	ld	bc, (_g_tob)
	inc	bc
	ld	(_g_tob), bc
	ret
;trkplay.c:135: static uint8_t esc(void){ uint8_t v; __asm__("di"); PPIC=(PPIC&0xF0)|7; v=PPIB; __asm__("ei"); return !(v&4); }
;	---------------------------------
; Function esc
; ---------------------------------
_esc:
	di
	in	a, (_PPIC)
	and	a, #0xf0
	or	a, #0x07
	out	(_PPIC), a
	in	a, (_PPIB)
	ld	c, a
	ei
	ld	a, c
	rrca
	rrca
	and	a, #0x01
	sub	a, #0x01
	ld	a, #0x00
	rla
	ret
;trkplay.c:138: static uint8_t chk(void){ ld_show(); if(esc()) quit=1; return quit; }
;	---------------------------------
; Function chk
; ---------------------------------
_chk:
	call	_ld_show
	call	_esc
	or	a, a
	jr	Z, 00102$
	ld	hl, #_quit
	ld	(hl), #0x01
00102$:
	ld	a, (_quit)
	ret
;trkplay.c:146: static void wd(uint8_t v){ wb(); ODAT=v; WA(); }
;	---------------------------------
; Function wd
; ---------------------------------
_wd:
	ld	c, a
	push	bc
	call	_wb
	pop	bc
	ld	a, c
	out	(_ODAT), a
	ret
;trkplay.c:147: static void ow(uint8_t r, uint8_t v){ __critical { wb(); OREG=r; wb(); ODAT=v; WA(); } }
;	---------------------------------
; Function ow
; ---------------------------------
_ow:
	ld	h, a
	ld	a,i
	di
	push	af
	push	hl
	call	_wb
	pop	hl
	ld	a, h
	out	(_OREG), a
	push	hl
	call	_wb
	pop	hl
	ld	a, l
	out	(_ODAT), a
	pop	af
	ret	PO
	ei
	ret
;trkplay.c:148: static void fmw0(uint8_t r, uint8_t v){ __critical { wb(); FREG0=r; wb(); FDAT0=v; } }
;	---------------------------------
; Function fmw0
; ---------------------------------
_fmw0:
	ld	h, a
	ld	a,i
	di
	push	af
	push	hl
	call	_wb
	pop	hl
	ld	a, h
	out	(_FREG0), a
	push	hl
	call	_wb
	pop	hl
	ld	a, l
	out	(_FDAT0), a
	pop	af
	ret	PO
	ei
	ret
;trkplay.c:149: static void fmw(uint8_t r, uint8_t v){ __critical { wb(); FREG1=r; wb(); FDAT1=v; } }
;	---------------------------------
; Function fmw
; ---------------------------------
_fmw:
	ld	h, a
	ld	a,i
	di
	push	af
	push	hl
	call	_wb
	pop	hl
	ld	a, h
	out	(_FREG1), a
	push	hl
	call	_wb
	pop	hl
	ld	a, l
	out	(_FDAT1), a
	pop	af
	ret	PO
	ei
	ret
;trkplay.c:150: static void memaddr(uint32_t a){ ow(2,0x11); ow(3,(uint8_t)(a>>16)&0x3F); ow(4,(uint8_t)(a>>8)); ow(5,(uint8_t)a); wb(); OREG=6; }
;	---------------------------------
; Function memaddr
; ---------------------------------
_memaddr:
	push	hl
	push	de
	ld	l, #0x11
	ld	a, #0x02
	call	_ow
	pop	de
	pop	hl
	ld	a, l
	and	a, #0x3f
	push	hl
	push	de
	ld	l, a
	ld	a, #0x03
	call	_ow
	pop	de
	ld	a, d
	push	de
	ld	l, a
	ld	a, #0x04
	call	_ow
	pop	de
	pop	hl
	ld	l, e
	ld	a, #0x05
	call	_ow
	call	_wb
	ld	a, #0x06
	out	(_OREG), a
	ret
;trkplay.c:151: static void memend(void){ ow(2,0x10); }
;	---------------------------------
; Function memend
; ---------------------------------
_memend:
	ld	l, #0x10
	ld	a, #0x02
	jp	_ow
;trkplay.c:153: static uint8_t ram_probe(void){ uint8_t k, b[2];
;	---------------------------------
; Function ram_probe
; ---------------------------------
_ram_probe:
	call	___sdcc_enter_ix
	push	af
;trkplay.c:154: for(k=16;k--;){ memaddr(0x200000UL+((uint32_t)k<<17)+0x1FFFEUL); wd(0xA5^k); wd(k^0x3C); }
	ld	c, #0x10
00107$:
	ld	a, c
	dec	c
	or	a, a
	jr	Z, 00101$
	ld	l, c
	xor	a, a
	ld	h, a
	ld	b, a
	add	hl, hl
	ld	de, #0xfffe
	push	de
	ld	de, #0x0021
	add	hl, de
	pop	de
	push	bc
	call	_memaddr
	pop	bc
	ld	a, c
	xor	a, #0xa5
	push	bc
	call	_wd
	pop	bc
	ld	a, c
	xor	a, #0x3c
	push	bc
	call	_wd
	pop	bc
	jr	00107$
00101$:
;trkplay.c:155: for(k=0;k<16;k++){ memaddr(0x200000UL+((uint32_t)k<<17)+0x1FFFEUL); in8(b,2); if(b[0]!=(0xA5^k)||b[1]!=(k^0x3C)) break; }
	ld	c, #0x00
00109$:
	ld	l, c
	xor	a, a
	ld	h, a
	ld	b, a
	add	hl, hl
	ld	de, #0xfffe
	push	de
	ld	de, #0x0021
	add	hl, de
	pop	de
	push	bc
	call	_memaddr
	ld	hl, #0x0002
	push	hl
	ld	hl, #4
	add	hl, sp
	push	hl
	call	_in8
	pop	af
	pop	af
	pop	bc
	ld	b, -2 (ix)
	ld	a, c
	xor	a, #0xa5
	sub	a, b
	jr	NZ, 00105$
	ld	b, -1 (ix)
	ld	a, c
	xor	a, #0x3c
	sub	a, b
	jr	NZ, 00105$
	inc	c
	ld	a, c
	sub	a, #0x10
	jr	C, 00109$
00105$:
;trkplay.c:156: memend(); return k; }
	push	bc
	call	_memend
	pop	bc
	ld	a, c
	pop	bc
	pop	ix
	ret
;trkplay.c:157: static void opl_init(void){
;	---------------------------------
; Function opl_init
; ---------------------------------
_opl_init:
;trkplay.c:159: fmw(5,3);
	ld	l, #0x03
	ld	a, #0x05
	call	_fmw
;trkplay.c:160: fmw0(1,0x20);
	ld	l, #0x20
	ld	a, #0x01
	call	_fmw0
;trkplay.c:161: for(c=0;c<9;c++){ fmw0(0xB0+c,0); fmw(0xB0+c,0); }
	ld	c, #0x00
00103$:
	ld	a, c
	add	a, #0xb0
	ld	b, a
	push	bc
	ld	l, #0x00
	ld	a, b
	call	_fmw0
	pop	bc
	push	bc
	ld	l, #0x00
	ld	a, b
	call	_fmw
	pop	bc
	inc	c
	ld	a, c
	sub	a, #0x09
	jr	C, 00103$
;trkplay.c:162: ow(2,0x10);
	ld	l, #0x10
	ld	a, #0x02
	call	_ow
;trkplay.c:163: for(c=0;c<NHW;c++){ ow(0x68+c,0x40); ow(0x50+c,0xFF); }
	ld	c, #0x00
00105$:
	ld	b, c
	ld	a, b
	add	a, #0x68
	push	bc
	ld	l, #0x40
	call	_ow
	pop	bc
	ld	a, b
	add	a, #0x50
	push	bc
	ld	l, #0xff
	call	_ow
	pop	bc
	inc	c
	ld	a, c
	sub	a, #0x18
	jr	C, 00105$
;trkplay.c:164: ow(0xF8,(g_fmt==2 && s3m_adlib_ch)?FM_MIX:0x3F); ow(0xF9,0x00);   /* FM on for S3M AdLib, PCM full */
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00109$
	ld	a, (_s3m_adlib_ch+0)
	or	a, a
	ld	l, #0x12
	jr	NZ, 00110$
00109$:
	ld	l, #0x3f
00110$:
	ld	a, #0xf8
	call	_ow
	ld	l, #0x00
	ld	a, #0xf9
;trkplay.c:165: }
	jp	_ow
;trkplay.c:166: static uint8_t opl_detect(void){
;	---------------------------------
; Function opl_detect
; ---------------------------------
_opl_detect:
;trkplay.c:168: while((OSTAT&3) && --n);
	ld	b, #0x00
00102$:
	in	a, (_OSTAT)
	and	a, #0x03
	jr	Z, 00104$
	dec	b
	jr	NZ, 00102$
00104$:
;trkplay.c:169: if(OSTAT&3) return 0;
	in	a, (_OSTAT)
	and	a, #0x03
	jr	Z, 00106$
	xor	a, a
	ret
00106$:
;trkplay.c:170: fmw(5,3);
	ld	l, #0x03
	ld	a, #0x05
	call	_fmw
;trkplay.c:171: wb(); OREG=2; wb(); id=ODAT;
	call	_wb
	ld	a, #0x02
	out	(_OREG), a
	call	_wb
;trkplay.c:172: if((id&0xE0)!=0x20) return 0;
	in	a, (_ODAT)
	and	a, #0xe0
	sub	a, #0x20
	jr	Z, 00108$
	xor	a, a
	ret
00108$:
;trkplay.c:173: opl_init();
	call	_opl_init
;trkplay.c:174: return ram_probe();
;trkplay.c:175: }
	jp	_ram_probe
;trkplay.c:178: static inst_t *inst_map(uint8_t i){ uint8_t k=i>>4; put_p2s(instseg[k]|((uint16_t)instslt[k]<<8)); return (inst_t*)(0x8000+((uint16_t)(i&15)<<10)); }
;	---------------------------------
; Function inst_map
; ---------------------------------
_inst_map:
	ld	b, a
	ld	e, b
	srl	e
	srl	e
	srl	e
	srl	e
	ld	hl, #_instseg+0
	ld	d, #0x00
	add	hl, de
	ld	c, (hl)
	ld	hl, #_instslt+0
	ld	d, #0x00
	add	hl, de
	ld	d, (hl)
	push	bc
	ld	e, c
	push	de
	call	_put_p2s
	pop	af
	pop	bc
	ld	a, b
	and	a, #0x0f
	add	a, a
	add	a, a
	ld	e, #0x00
	add	a, #0x80
	ld	d, a
	ret
;trkplay.c:184: static uint16_t alloc(void){ uint16_t s=aseg(); if(s==0xFFFF){ ps("Out of mapper memory!\r\n"); return 0xFFFF; } nsegs++; return s; }
;	---------------------------------
; Function alloc
; ---------------------------------
_alloc:
	call	_aseg
	ld	c, e
	ld	b, d
	ld	a, c
	and	a, b
	inc	a
	jr	NZ, 00102$
	ld	hl, #___str_1
	call	_ps
	ld	de, #0xffff
	ret
00102$:
	ld	hl, #_nsegs
	inc	(hl)
	ret
___str_1:
	.ascii "Out of mapper memory!"
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:185: static uint8_t inst_alloc(uint8_t idx){ uint16_t sg=aseg(); if(sg==0xFFFF) return 0; nsegs++; instseg[idx]=(uint8_t)sg; instslt[idx]=(uint8_t)(sg>>8); return 1; }
;	---------------------------------
; Function inst_alloc
; ---------------------------------
_inst_alloc:
	ld	c, a
	push	bc
	call	_aseg
	pop	bc
	ld	a, e
	ld	l, d
	and	a, l
	inc	a
	ret	Z
	ld	hl, #_nsegs
	inc	(hl)
	ld	hl, #_instseg+0
	ld	a, c
	add	a, l
	ld	l, a
	ld	a, #0x00
	adc	a, h
	ld	h, a
	ld	(hl), e
	ld	hl, #_instslt+0
	ld	b, #0x00
	add	hl, bc
	ld	(hl), d
	ld	a, #0x01
	ret
;trkplay.c:186: static void pat_set(uint8_t p){ patseg[p]=(uint8_t)pat_alloc_ss; patslt[p]=(uint8_t)(pat_alloc_ss>>8); }
;	---------------------------------
; Function pat_set
; ---------------------------------
_pat_set:
	ld	c, a
	ld	e, c
	ld	d, #0xc0
	ld	a, (_pat_alloc_ss)
	ld	(de), a
	ld	b, #0xcb
	ld	a, (_pat_alloc_ss + 1)
	ld	(bc), a
	ret
;trkplay.c:187: static void pat_grow(uint16_t p, uint16_t need){ if(!pat_nomem && pat_alloc_off+need>16384){ uint16_t sg=aseg(); if(sg==0xFFFF) pat_nomem=p+1; else { nsegs++; pat_alloc_ss=sg; pat_alloc_off=0; } } }
;	---------------------------------
; Function pat_grow
; ---------------------------------
_pat_grow:
	ld	c, l
	ld	b, h
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	ret	NZ
	ld	hl, (_pat_alloc_off)
	add	hl, de
	xor	a, a
	cp	a, l
	ld	a, #0x40
	sbc	a, h
	ret	NC
	push	bc
	call	_aseg
	pop	bc
	ld	l, e
	ld	h, d
	ld	a, l
	and	a, h
	inc	a
	jr	NZ, 00102$
	inc	bc
	ld	(_pat_nomem), bc
	ret
00102$:
	ld	hl, #_nsegs
	inc	(hl)
	ld	(_pat_alloc_ss), de
	ld	hl, #0x0000
	ld	(_pat_alloc_off), hl
	ret
;trkplay.c:188: static uint8_t pat_trim(void){ uint16_t p; if(pat_nomem){ for(p=0;p<songlen;p++) if(order[p]>=npat || patseg[order[p]]==0xFF) break; if(!p){ ps("Out of mapper memory!\r\n"); return 0; } if(p<songlen){ song_cut=1; songlen=p; } } return 1; }
;	---------------------------------
; Function pat_trim
; ---------------------------------
_pat_trim:
	call	___sdcc_enter_ix
	push	af
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	jr	Z, 00110$
	ld	bc, #0x0000
00112$:
	ld	hl, #_songlen
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	ld	a, #0x00
	rla
	ld	e, a
	or	a, a
	jr	Z, 00104$
	ld	hl, #0xc700
	add	hl, bc
	ld	d, (hl)
	ld	-2 (ix), d
	ld	-1 (ix), #0x00
	ld	hl, #_npat
	ld	a, -2 (ix)
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	jr	NC, 00104$
	ld	l, d
	ld	h, #0xc0
	ld	a, (hl)
	inc	a
	jr	Z, 00104$
	inc	bc
	jr	00112$
00104$:
	ld	a, b
	or	a, c
	jr	NZ, 00106$
	ld	hl, #___str_2
	call	_ps
	xor	a, a
	jr	00114$
00106$:
	ld	a, e
	or	a, a
	jr	Z, 00110$
	ld	hl, #_song_cut
	ld	(hl), #0x01
	ld	(_songlen), bc
00110$:
	ld	a, #0x01
00114$:
	pop	bc
	pop	ix
	ret
___str_2:
	.ascii "Out of mapper memory!"
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:190: uint8_t load_patterns(void){
;	---------------------------------
; Function load_patterns
; ---------------------------------
_load_patterns::
	call	___sdcc_enter_ix
	ld	hl, #-10
	add	hl, sp
	ld	sp, hl
;trkplay.c:192: pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
	call	_alloc
	ld	(_pat_alloc_ss), de
	ld	hl, (_pat_alloc_ss)
	ld	a, l
	and	a, h
	inc	a
	jp	Z, 00125$
	ld	hl, #0x0000
	ld	(_pat_alloc_off), hl
;trkplay.c:193: for(p=0;p<npat;p++){ if(chk()) return 0;
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00124$:
	ld	hl, #_npat
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00122$
	call	_chk
	or	a, a
	jr	Z, 00104$
	xor	a, a
	jp	00125$
00104$:
;trkplay.c:194: fread_(fbuf,9);
	ld	de, #0x0009
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:195: hl=rd32(fbuf); patrows[p]=rd16(fbuf+5); n=rd16(fbuf+7);
	ld	hl, #0x7800
	call	_rd32
	ld	-6 (ix), e
	ld	-5 (ix), d
	ld	-4 (ix), l
	ld	-3 (ix), h
	ld	a, -2 (ix)
	ld	-10 (ix), a
	ld	a, -1 (ix)
	ld	-9 (ix), a
	sla	-10 (ix)
	rl	-9 (ix)
	pop	hl
	push	hl
	ld	de, #0xc300
	add	hl, de
	push	hl
	ld	hl, #0x7805
	call	_rd16
	pop	hl
	ld	(hl), e
	inc	hl
	ld	(hl), d
	ld	hl, #0x7807
	call	_rd16
	ld	-8 (ix), e
	ld	-7 (ix), d
;trkplay.c:196: if(hl>9){ uint16_t k=(uint16_t)hl-9; fread_(fbuf+9,k); }
	ld	a, #0x09
	cp	a, -6 (ix)
	ld	a, #0x00
	sbc	a, -5 (ix)
	ld	a, #0x00
	sbc	a, -4 (ix)
	ld	a, #0x00
	sbc	a, -3 (ix)
	jr	NC, 00106$
	ld	a, -6 (ix)
	ld	-4 (ix), a
	ld	a, -5 (ix)
	ld	-3 (ix), a
	ld	a, -4 (ix)
	ld	-6 (ix), a
	ld	a, -3 (ix)
	ld	-5 (ix), a
	ld	a, -6 (ix)
	add	a, #0xf7
	ld	-4 (ix), a
	ld	a, -5 (ix)
	adc	a, #0xff
	ld	-3 (ix), a
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	hl, #0x7809
	call	_fread_
00106$:
;trkplay.c:197: if(n>16384){ pat_truncated++; }
	pop	hl
	pop	bc
	push	bc
	push	hl
	xor	a, a
	cp	a, c
	ld	a, #0x40
	sbc	a, b
	ld	a, #0x00
	rla
	ld	c, a
	or	a, a
	jr	Z, 00108$
	ld	hl, #_pat_truncated
	inc	(hl)
00108$:
;trkplay.c:198: pat_grow(p,n>16384?16384:n);
	ld	a, c
	or	a, a
	jr	Z, 00127$
	ld	de, #0x4000
	jr	00128$
00127$:
	pop	hl
	pop	de
	push	de
	push	hl
00128$:
	push	bc
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	call	_pat_grow
	pop	bc
;trkplay.c:199: if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; rem=n; while(rem){ c=rem>2048?2048:rem; fread_(fbuf,c); rem-=c; } continue; }
	ld	e, -10 (ix)
	ld	a, -9 (ix)
	add	a, #0xc5
	ld	d, a
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	jr	Z, 00113$
	ld	l, -2 (ix)
	ld	a, -1 (ix)
	add	a, #0xc0
	ld	h, a
	ld	(hl), #0xff
	xor	a, a
	ld	(de), a
	inc	de
	ld	(de), a
	pop	hl
	pop	bc
	push	bc
	push	hl
00109$:
	ld	a, b
	or	a, c
	jp	Z, 00121$
	ld	e, c
	ld	d, b
	xor	a, a
	cp	a, e
	ld	a, #0x08
	sbc	a, d
	jr	NC, 00129$
	ld	de, #0x0800
	jr	00130$
00129$:
	ld	e, c
	ld	d, b
00130$:
	push	bc
	push	de
	ld	hl, #0x7800
	call	_fread_
	pop	de
	pop	bc
	ld	a, c
	sub	a, e
	ld	c, a
	ld	a, b
	sbc	a, d
	ld	b, a
	jr	00109$
00113$:
;trkplay.c:200: pat_set((uint8_t)p); patoff[p]=pat_alloc_off; patsize[p]=n>16384?16384:n;
	ld	a, -2 (ix)
	push	bc
	push	de
	call	_pat_set
	pop	de
	pop	bc
	ld	l, -10 (ix)
	ld	a, -9 (ix)
	add	a, #0xc1
	ld	h, a
	ld	a, (_pat_alloc_off)
	ld	(hl), a
	inc	hl
	ld	a, (_pat_alloc_off + 1)
	ld	(hl), a
	ld	-4 (ix), e
	ld	-3 (ix), d
	ld	a, c
	or	a, a
	jr	Z, 00131$
	ld	bc, #0x4000
	jr	00132$
00131$:
	pop	hl
	pop	bc
	push	bc
	push	hl
00132$:
	ld	a, c
	ld	(de), a
	inc	de
	ld	a, b
	ld	(de), a
;trkplay.c:201: rem=n; ofs=pat_alloc_off;
	pop	hl
	pop	bc
	push	bc
	push	hl
	ld	de, (_pat_alloc_off)
;trkplay.c:202: while(rem){ c=rem>2048?2048:rem; fread_(fbuf,c); if(ofs<16384){ uint16_t k=c; if(ofs+k>16384) k=16384-ofs; put_p2s(pat_alloc_ss); memcpy(P2+ofs,fbuf,k); } ofs+=c; rem-=c; }
00118$:
	ld	a, b
	or	a, c
	jp	Z, 00120$
	ld	l, c
	ld	h, b
	xor	a, a
	cp	a, l
	ld	a, #0x08
	sbc	a, h
	jr	NC, 00133$
	xor	a, a
	ld	l, #0x08
	jr	00134$
00133$:
	ld	a, c
	ld	l, b
00134$:
	ld	-8 (ix), a
	ld	-7 (ix), l
	push	bc
	push	de
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	ld	hl, #0x7800
	call	_fread_
	pop	de
	pop	bc
	ld	h, d
	ld	a, -8 (ix)
	add	a, e
	ld	-6 (ix), a
	ld	a, -7 (ix)
	adc	a, d
	ld	-5 (ix), a
	ld	a, h
	sub	a, #0x40
	jr	NC, 00117$
	pop	hl
	pop	iy
	push	iy
	push	hl
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	xor	a, a
	cp	a, l
	ld	a, #0x40
	sbc	a, h
	jr	NC, 00115$
	xor	a, a
	sub	a, e
	ld	iyl, a
	ld	a, #0x40
	sbc	a, d
	ld	iyh, a
00115$:
	push	bc
	push	de
	push	iy
	ld	hl, (_pat_alloc_ss)
	push	hl
	call	_put_p2s
	pop	af
	pop	iy
	pop	de
	pop	bc
	ld	hl, #0x8000
	add	hl, de
	push	bc
	ex	de, hl
	ld	c, iyl
	ld	b, iyh
	ld	hl, #0x7800
	ld	a, b
	or	a, c
	jr	Z, 00257$
	ldir
00257$:
	pop	bc
00117$:
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	a, c
	sub	a, -8 (ix)
	ld	c, a
	ld	a, b
	sbc	a, -7 (ix)
	ld	b, a
	jp	00118$
00120$:
;trkplay.c:203: pat_alloc_off+=patsize[p];
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	hl, #_pat_alloc_off
	ld	a, (hl)
	add	a, c
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, b
	ld	(hl), a
00121$:
;trkplay.c:193: for(p=0;p<npat;p++){ if(chk()) return 0;
	inc	-2 (ix)
	jp	NZ, 00124$
	inc	-1 (ix)
	jp	00124$
00122$:
;trkplay.c:205: return 1;
	ld	a, #0x01
00125$:
;trkplay.c:206: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:209: static uint8_t load_instruments(void){
;	---------------------------------
; Function load_instruments
; ---------------------------------
_load_instruments:
	call	___sdcc_enter_ix
	ld	hl, #-22
	add	hl, sp
	ld	sp, hl
;trkplay.c:211: for(i=0;i<ninst;i++){ if(chk()) return 0;
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
00140$:
	ld	hl, #_ninst
	ld	a, -4 (ix)
	sub	a, (hl)
	ld	a, -3 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00125$
	call	_chk
	or	a, a
	jr	Z, 00102$
	xor	a, a
	jp	00142$
00102$:
;trkplay.c:212: if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(ninst-i); ninst=i; break; }
	ld	a, -4 (ix)
	and	a, #0x0f
	jr	NZ, 00104$
	ld	c, -4 (ix)
	ld	e, -3 (ix)
	ld	b, #0x04
00361$:
	srl	e
	rr	c
	djnz	00361$
	ld	a, c
	call	_inst_alloc
	or	a, a
	jr	NZ, 00104$
	ld	a, (_ninst)
	ld	c, -2 (ix)
	ld	hl, #_inst_nomem
	sub	a, c
	ld	(hl), a
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(_ninst), hl
	jp	00125$
00104$:
;trkplay.c:213: fseek_(fpos);
	ld	de, (_fpos)
	ld	hl, (_fpos + 2)
	call	_fseek_
;trkplay.c:214: fread_(fbuf,4); sz=rd32(fbuf);
	ld	de, #0x0004
	ld	hl, #0x7800
	call	_fread_
	ld	hl, #0x7800
	call	_rd32
	ld	-18 (ix), e
	ld	-17 (ix), d
	ld	-16 (ix), l
	ld	-15 (ix), h
;trkplay.c:215: fread_(fbuf+4,(uint16_t)(sz>300?296:sz-4));
	ld	a, #0x2c
	cp	a, -18 (ix)
	ld	a, #0x01
	sbc	a, -17 (ix)
	ld	a, #0x00
	sbc	a, -16 (ix)
	ld	a, #0x00
	sbc	a, -15 (ix)
	jr	NC, 00144$
	ld	de, #0x0128
	jr	00145$
00144$:
	ld	a, -18 (ix)
	add	a, #0xfc
	ld	e, a
	ld	a, -17 (ix)
	adc	a, #0xff
	ld	d, a
00145$:
	ld	hl, #0x7804
	call	_fread_
;trkplay.c:216: ns=rd16(fbuf+27); if(sz<29) ns=0;
	ld	hl, #0x781b
	call	_rd16
	ld	a, -18 (ix)
	sub	a, #0x1d
	ld	a, -17 (ix)
	sbc	a, #0x00
	ld	a, -16 (ix)
	sbc	a, #0x00
	ld	a, -15 (ix)
	sbc	a, #0x00
	jr	NC, 00107$
	ld	de, #0x0000
00107$:
;trkplay.c:217: shs=ns? rd32(fbuf+29):40;
	ld	a, d
	or	a, e
	jr	Z, 00146$
	push	de
	ld	hl, #0x781d
	call	_rd32
	ld	c, e
	ld	b, d
	pop	de
	jr	00147$
00146$:
	ld	bc, #0x0028
	ld	hl, #0x0000
00147$:
	ld	-14 (ix), c
	ld	-13 (ix), b
	ld	-12 (ix), l
	ld	-11 (ix), h
;trkplay.c:218: I=inst_map((uint8_t)i);
	ld	a, -4 (ix)
	ld	-10 (ix), a
	push	de
	call	_inst_map
	ld	-9 (ix), e
	ld	-8 (ix), d
	pop	de
;trkplay.c:219: memset(I,0,sizeof(inst_t));
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	push	de
	ld	(hl), #0x00
	ld	e, l
	ld	d, h
	inc	de
	ld	bc, #0x03d4
	ldir
	pop	de
;trkplay.c:220: I->nsmp = ns>16?16:(uint8_t)ns;
	ld	a, -9 (ix)
	ld	-2 (ix), a
	ld	a, -8 (ix)
	ld	-1 (ix), a
	ld	c, e
	ld	b, d
	ld	a, #0x10
	cp	a, c
	ld	a, #0x00
	sbc	a, b
	jr	NC, 00148$
	ld	a, #0x10
	jr	00149$
00148$:
	ld	a, e
00149$:
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), a
;trkplay.c:221: if(ns){
	ld	a, d
	or	a, e
	jp	Z, 00119$
;trkplay.c:222: memcpy(I->keymap,fbuf+33,96);
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	inc	hl
	ex	de, hl
	push	hl
	ld	hl, #0x7821
	ld	bc, #0x0060
	ldir
	pop	de
;trkplay.c:223: for(j=0;j<24;j++) I->venv[j]=rd16(fbuf+129+2*j);
	ld	a, -9 (ix)
	add	a, #0x68
	ld	-2 (ix), a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	-1 (ix), a
	ld	iy, #0x0000
00126$:
	push	iy
	pop	hl
	add	hl, hl
	ld	a, l
	add	a, -2 (ix)
	ld	c, a
	ld	a, h
	adc	a, -1 (ix)
	ld	b, a
	push	iy
	pop	hl
	add	hl, hl
	push	de
	ld	de, #0x7881
	add	hl, de
	pop	de
	push	bc
	push	de
	push	iy
	call	_rd16
	ex	de, hl
	pop	iy
	pop	de
	pop	bc
	ld	a, l
	ld	(bc), a
	inc	bc
	ld	a, h
	ld	(bc), a
	inc	iy
	push	iy
	pop	bc
	ld	a, c
	sub	a, #0x18
	ld	a, b
	sbc	a, #0x00
	jr	C, 00126$
;trkplay.c:224: I->vpts=fbuf[225]; I->vsus=fbuf[227]; I->vls=fbuf[228]; I->vle=fbuf[229]; I->vtype=fbuf[233];
	ld	a, -9 (ix)
	add	a, #0x61
	ld	-2 (ix), a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	-1 (ix), a
	ld	a, (#0x78e1)
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), a
	ld	a, -9 (ix)
	add	a, #0x62
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	b, a
	ld	a, (#0x78e3)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0x63
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	b, a
	ld	a, (#0x78e4)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0x64
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	b, a
	ld	a, (#0x78e5)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0x65
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	b, a
	ld	a, (#0x78e9)
	ld	(bc), a
;trkplay.c:225: if(I->vpts>12) I->vpts=12; if(I->vpts<1) I->vtype=0;
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	cp	a, #0x0d
	jr	C, 00110$
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), #0x0c
00110$:
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	sub	a, #0x01
	jr	NC, 00112$
	xor	a, a
	ld	(bc), a
00112$:
;trkplay.c:226: I->fade=rd16(fbuf+239);
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	bc, #0x0066
	add	hl, bc
	push	hl
	push	de
	ld	hl, #0x78ef
	call	_rd16
	ld	c, e
	ld	b, d
	pop	de
	pop	hl
	ld	(hl), c
	inc	hl
	ld	(hl), b
;trkplay.c:227: for(j=0;j<12;j++){ I->penv[3*j]=fbuf[177+4*j]; I->penv[3*j+1]=fbuf[178+4*j]; I->penv[3*j+2]=fbuf[179+4*j]; }
	ld	a, -9 (ix)
	add	a, #0xad
	ld	-7 (ix), a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	-6 (ix), a
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00128$:
	ld	a, -2 (ix)
	ld	c, a
	add	a, a
	add	a, c
	ld	-5 (ix), a
	ld	a, -7 (ix)
	add	a, -5 (ix)
	ld	l, a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	h, a
	ld	c, -2 (ix)
	ld	b, -1 (ix)
	sla	c
	rl	b
	sla	c
	rl	b
	ld	iy, #0x00b1
	add	iy, bc
	push	bc
	ld	bc, #0x7800
	add	iy, bc
	pop	bc
	ld	a, 0 (iy)
	ld	(hl), a
	ld	a, -5 (ix)
	inc	a
	add	a, -7 (ix)
	ld	l, a
	ld	a, #0x00
	adc	a, -6 (ix)
	ld	h, a
	ld	iy, #0x00b2
	add	iy, bc
	push	bc
	ld	bc, #0x7800
	add	iy, bc
	pop	bc
	ld	a, 0 (iy)
	ld	(hl), a
	ld	a, -5 (ix)
	inc	a
	inc	a
	add	a, -7 (ix)
	ld	l, a
	ld	a, #0x00
	adc	a, -6 (ix)
	ld	h, a
	ld	iy, #0x00b3
	add	iy, bc
	ld	bc, #0x7800
	add	iy, bc
	ld	a, 0 (iy)
	ld	(hl), a
	inc	-2 (ix)
	jr	NZ, 00363$
	inc	-1 (ix)
00363$:
	ld	a, -2 (ix)
	ld	b, -1 (ix)
	sub	a, #0x0c
	ld	a, b
	sbc	a, #0x00
	jp	C, 00128$
;trkplay.c:228: I->ppts=fbuf[226]; I->psus=fbuf[230]; I->pls=fbuf[231]; I->ple=fbuf[232]; I->ptype=fbuf[234];
	ld	a, -9 (ix)
	add	a, #0xa9
	ld	-2 (ix), a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	-1 (ix), a
	ld	a, (#0x78e2)
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), a
	ld	a, -9 (ix)
	add	a, #0xaa
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78e6)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xab
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78e7)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xac
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78e8)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xa8
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78ea)
	ld	(bc), a
;trkplay.c:229: if(I->ppts>12) I->ppts=12; if(I->ppts<2) I->ptype=0;
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	cp	a, #0x0d
	jr	C, 00115$
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), #0x0c
00115$:
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	sub	a, #0x02
	jr	NC, 00117$
	xor	a, a
	ld	(bc), a
00117$:
;trkplay.c:230: I->av[0]=fbuf[235]; I->av[1]=fbuf[236]; I->av[2]=fbuf[237]; I->av[3]=fbuf[238];
	ld	a, -9 (ix)
	add	a, #0xd1
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78eb)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xd2
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78ec)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xd3
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78ed)
	ld	(bc), a
	ld	a, -9 (ix)
	add	a, #0xd4
	ld	c, a
	ld	a, -8 (ix)
	adc	a, #0x03
	ld	b, a
	ld	a, (#0x78ee)
	ld	(bc), a
00119$:
;trkplay.c:232: fpos+=sz;
	ld	hl, #_fpos
	ld	a, (hl)
	add	a, -18 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -17 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -16 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -15 (ix)
	ld	(hl), a
;trkplay.c:233: d=fpos+ns*shs;
	ld	a, e
	ld	iyl, d
	ld	hl, #0x0000
	push	de
	ld	c, -12 (ix)
	ld	b, -11 (ix)
	push	bc
	ld	c, -14 (ix)
	ld	b, -13 (ix)
	push	bc
	ld	e, a
	ld	d, iyl
	call	__mullong
	pop	af
	pop	af
	push	hl
	pop	iy
	ld	c, e
	ld	b, d
	pop	de
	ld	a, (_fpos+0)
	add	a, c
	ld	-8 (ix), a
	ld	a, (_fpos+1)
	adc	a, b
	ld	-7 (ix), a
	ld	a, (_fpos+2)
	adc	a, iyl
	ld	-6 (ix), a
	ld	a, (_fpos+3)
	adc	a, iyh
	ld	-5 (ix), a
;trkplay.c:234: for(j=0;j<ns;j++){
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00137$:
	ld	a, -2 (ix)
	sub	a, e
	ld	a, -1 (ix)
	sbc	a, d
	jp	NC, 00124$
;trkplay.c:235: fseek_(fpos+j*shs); fread_(fbuf,40);
	ld	a, -2 (ix)
	ld	c, -1 (ix)
	ld	hl, #0x0000
	push	de
	push	hl
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ex	(sp), hl
	push	hl
	ld	l, -14 (ix)
	ld	h, -13 (ix)
	ex	(sp), hl
	ld	e, a
	ld	d, c
	call	__mullong
	pop	af
	pop	af
	push	hl
	pop	iy
	ld	c, e
	ld	b, d
	pop	de
	ld	a, (_fpos+0)
	add	a, c
	ld	c, a
	ld	a, (_fpos+1)
	adc	a, b
	ld	b, a
	ld	a, (_fpos+2)
	adc	a, iyl
	ld	iyl, a
	ld	a, (_fpos+3)
	adc	a, iyh
	ld	iyh, a
	push	de
	push	iy
	pop	hl
	ld	e, c
	ld	d, b
	call	_fseek_
	ld	de, #0x0028
	ld	hl, #0x7800
	call	_fread_
	pop	de
;trkplay.c:236: if(j<16){
	ld	a, -2 (ix)
	ld	b, -1 (ix)
	sub	a, #0x10
	ld	a, b
	sbc	a, #0x00
	jp	NC, 00123$
;trkplay.c:238: I=inst_map((uint8_t)i); s=&I->s[j];
	push	de
	ld	a, -10 (ix)
	call	_inst_map
	ld	-18 (ix), e
	ld	-17 (ix), d
	pop	de
	ld	a, -18 (ix)
	add	a, #0x98
	ld	c, a
	ld	a, -17 (ix)
	adc	a, #0x00
	ld	b, a
	push	de
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, de
	pop	de
	add	hl, bc
	ld	c, l
	ld	b, h
;trkplay.c:239: s->len=rd32(fbuf); s->ls=rd32(fbuf+4); s->ll=rd32(fbuf+8);
	ld	hl, #0x0004
	add	hl, bc
	push	hl
	push	bc
	push	de
	ld	hl, #0x7800
	call	_rd32
	ld	-22 (ix), e
	ld	-21 (ix), d
	ld	-20 (ix), l
	ld	-19 (ix), h
	pop	de
	pop	bc
	pop	hl
	push	de
	push	bc
	ld	e, l
	ld	d, h
	ld	hl, #4
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	de
	ld	hl, #0x0008
	add	hl, bc
	push	hl
	push	bc
	push	de
	ld	hl, #0x7804
	call	_rd32
	ld	-22 (ix), e
	ld	-21 (ix), d
	ld	-20 (ix), l
	ld	-19 (ix), h
	pop	de
	pop	bc
	pop	hl
	push	de
	push	bc
	ld	e, l
	ld	d, h
	ld	hl, #4
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	de
	ld	hl, #0x000c
	add	hl, bc
	push	hl
	push	bc
	push	de
	ld	hl, #0x7808
	call	_rd32
	ld	-22 (ix), e
	ld	-21 (ix), d
	ld	-20 (ix), l
	ld	-19 (ix), h
	pop	de
	pop	bc
	pop	hl
	push	de
	push	bc
	ld	e, l
	ld	d, h
	ld	hl, #4
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	de
;trkplay.c:240: s->vol=fbuf[12]; s->mdec=0; s->mbase=0; s->fine=(int8_t)fbuf[13]; s->type=fbuf[14]; s->pan=fbuf[15]; s->rel=(int8_t)fbuf[16];
	ld	hl, #0x0010
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (#0x780c)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), a
	ld	hl, #0x0020
	add	hl, bc
	ld	(hl), #0x00
	ld	hl, #0x001c
	add	hl, bc
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	ld	hl, #0x0011
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (#0x780d)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), a
	ld	hl, #0x0012
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (#0x780e)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), a
	ld	hl, #0x0013
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (#0x780f)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), a
	ld	hl, #0x0014
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (#0x7810)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), a
;trkplay.c:241: s->foff=d; s->out16=(fbuf[14]&0x10)?1:0;
	push	de
	push	bc
	ld	e, c
	ld	d, b
	ld	hl, #18
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	de
	ld	hl, #0x0016
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	a, (#0x780e)
	bit	4, a
	ld	a, #0x01
	jr	NZ, 00151$
	xor	a, a
00151$:
	ld	(bc), a
;trkplay.c:242: for(k=0;k<15;k++){ char ch=fbuf[18+k]; I->sname[j][k]=(ch<32||ch>126)?' ':ch; } I->sname[j][15]=0; for(k=14;k<15 && I->sname[j][k]==' ';k--) I->sname[j][k]=0;
	ld	a, -18 (ix)
	add	a, #0xa8
	ld	c, a
	ld	a, -17 (ix)
	adc	a, #0x02
	ld	b, a
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	c, #0x00
00130$:
	ld	a, c
	add	a, #0x12
	ld	l, a
	ld	h, #0x78
	ld	b, (hl)
	ld	a, -16 (ix)
	add	a, c
	ld	l, a
	ld	a, -15 (ix)
	adc	a, #0x00
	ld	h, a
	ld	a, b
	sub	a, #0x20
	jr	C, 00155$
	ld	a, #0x7e
	sub	a, b
	jr	NC, 00152$
00155$:
	ld	b, #0x20
00152$:
	ld	(hl), b
	inc	c
	ld	a, c
	sub	a, #0x0f
	jr	C, 00130$
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	bc, #0x000f
	add	hl, bc
	ld	(hl), #0x00
	ld	c, #0x0e
00134$:
	ld	a, c
	sub	a, #0x0f
	jr	NC, 00123$
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	sub	a, #0x20
	jr	NZ, 00123$
	ld	(hl), a
	dec	c
	jr	00134$
00123$:
;trkplay.c:244: d+=rd32(fbuf);
	push	de
	ld	hl, #0x7800
	call	_rd32
	ld	c, e
	ld	b, d
	pop	de
	ld	a, -8 (ix)
	add	a, c
	ld	-8 (ix), a
	ld	a, -7 (ix)
	adc	a, b
	ld	-7 (ix), a
	ld	a, -6 (ix)
	adc	a, l
	ld	-6 (ix), a
	ld	a, -5 (ix)
	adc	a, h
	ld	-5 (ix), a
;trkplay.c:234: for(j=0;j<ns;j++){
	inc	-2 (ix)
	jp	NZ, 00137$
	inc	-1 (ix)
	jp	00137$
00124$:
;trkplay.c:246: fpos=d;
	ld	de, #_fpos
	ld	hl, #14
	add	hl, sp
	ld	bc, #4
	ldir
;trkplay.c:211: for(i=0;i<ninst;i++){ if(chk()) return 0;
	inc	-4 (ix)
	jr	NZ, 00368$
	inc	-3 (ix)
00368$:
	ld	a, -4 (ix)
	ld	-2 (ix), a
	ld	a, -3 (ix)
	ld	-1 (ix), a
	jp	00140$
00125$:
;trkplay.c:248: return 1;
	ld	a, #0x01
00142$:
;trkplay.c:249: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:252: static uint32_t plan(smp_t *s){
;	---------------------------------
; Function plan
; ---------------------------------
_plan:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-26
	add	iy, sp
	ld	sp, iy
;trkplay.c:253: uint8_t is16=(s->type&0x10)?1:0, lt=s->type&3, sh=s->shift;
	ld	-6 (ix), l
	ld	-5 (ix), h
	ld	bc, #18
	add	hl, bc
	ld	a, (hl)
	bit	4, a
	ld	c, #0x01
	jr	NZ, 00128$
	ld	c, #0x00
00128$:
	ld	-12 (ix), c
	and	a, #0x03
	ld	-18 (ix), a
	ld	a, -6 (ix)
	ld	iyl, a
	ld	a, -5 (ix)
	ld	iyh, a
	ld	a, 21 (iy)
	ld	-7 (ix), a
;trkplay.c:254: uint32_t fin=s->len>>is16, ls=s->ls>>is16, ll=s->ll>>is16, cut, tot, f, lso, leo, le;
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	a, -5 (ix)
	ld	-1 (ix), a
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	add	hl, bc
	ld	bc, #0x0004
	ldir
	ld	b, -12 (ix)
	ld	a, -4 (ix)
	ld	-22 (ix), a
	ld	a, -3 (ix)
	ld	-21 (ix), a
	ld	a, -2 (ix)
	ld	-20 (ix), a
	ld	a, -1 (ix)
	ld	-19 (ix), a
	inc	b
	jr	00256$
00255$:
	srl	-19 (ix)
	rr	-20 (ix)
	rr	-21 (ix)
	rr	-22 (ix)
00256$:
	djnz	00255$
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	a, -5 (ix)
	ld	-1 (ix), a
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0008
	add	hl, bc
	ld	bc, #0x0004
	ldir
	ld	b, -12 (ix)
	ld	a, -4 (ix)
	ld	-11 (ix), a
	ld	a, -3 (ix)
	ld	-10 (ix), a
	ld	a, -2 (ix)
	ld	-9 (ix), a
	ld	a, -1 (ix)
	ld	-8 (ix), a
	inc	b
	jr	00258$
00257$:
	srl	-8 (ix)
	rr	-9 (ix)
	rr	-10 (ix)
	rr	-11 (ix)
00258$:
	djnz	00257$
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	a, -5 (ix)
	ld	-1 (ix), a
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	bc, #0x000c
	add	hl, bc
	ld	bc, #0x0004
	ldir
	ld	b, -12 (ix)
	ld	a, -4 (ix)
	ld	-15 (ix), a
	ld	a, -3 (ix)
	ld	-14 (ix), a
	ld	a, -2 (ix)
	ld	-13 (ix), a
	ld	a, -1 (ix)
	ld	-12 (ix), a
	inc	b
	jr	00260$
00259$:
	srl	-12 (ix)
	rr	-13 (ix)
	rr	-14 (ix)
	rr	-15 (ix)
00260$:
	djnz	00259$
;trkplay.c:255: s->flags&=~(F_PP|F_PPFWD|F_TRUNC|F_LONG|F_LOOPED);
	ld	a, -6 (ix)
	add	a, #0x17
	ld	-17 (ix), a
	ld	a, -5 (ix)
	adc	a, #0x00
	ld	-16 (ix), a
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	a, (hl)
	and	a, #0x8c
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	(hl), a
;trkplay.c:256: if(fin==0) return 0;
	ld	a, -19 (ix)
	or	a, -20 (ix)
	or	a, -21 (ix)
	or	a, -22 (ix)
	jr	NZ, 00102$
	ld	de, #0x0000
	ld	l, e
	ld	h, e
	jp	00125$
00102$:
;trkplay.c:257: if(ll<=2) lt=0;
	ld	a, #0x02
	cp	a, -15 (ix)
	ld	a, #0x00
	sbc	a, -14 (ix)
	ld	a, #0x00
	sbc	a, -13 (ix)
	ld	a, #0x00
	sbc	a, -12 (ix)
	jr	C, 00104$
	ld	-18 (ix), #0x00
00104$:
;trkplay.c:258: if(lt && ls>=fin) lt=0;
	ld	a, -18 (ix)
	or	a, a
	jr	Z, 00106$
	ld	a, -11 (ix)
	sub	a, -22 (ix)
	ld	a, -10 (ix)
	sbc	a, -21 (ix)
	ld	a, -9 (ix)
	sbc	a, -20 (ix)
	ld	a, -8 (ix)
	sbc	a, -19 (ix)
	jr	C, 00106$
	ld	-18 (ix), #0x00
00106$:
;trkplay.c:259: if(lt && ls+ll>fin) ll=fin-ls;
	ld	a, -18 (ix)
	or	a, a
	jr	Z, 00109$
	ld	a, -11 (ix)
	add	a, -15 (ix)
	ld	-4 (ix), a
	ld	a, -10 (ix)
	adc	a, -14 (ix)
	ld	-3 (ix), a
	ld	a, -9 (ix)
	adc	a, -13 (ix)
	ld	-2 (ix), a
	ld	a, -8 (ix)
	adc	a, -12 (ix)
	ld	-1 (ix), a
	ld	a, -22 (ix)
	sub	a, -4 (ix)
	ld	a, -21 (ix)
	sbc	a, -3 (ix)
	ld	a, -20 (ix)
	sbc	a, -2 (ix)
	ld	a, -19 (ix)
	sbc	a, -1 (ix)
	jr	NC, 00109$
	ld	a, -22 (ix)
	sub	a, -11 (ix)
	ld	-15 (ix), a
	ld	a, -21 (ix)
	sbc	a, -10 (ix)
	ld	-14 (ix), a
	ld	a, -20 (ix)
	sbc	a, -9 (ix)
	ld	-13 (ix), a
	ld	a, -19 (ix)
	sbc	a, -8 (ix)
	ld	-12 (ix), a
00109$:
;trkplay.c:260: if(lt==3) lt=2;   /* FT2: both loop bits = ping-pong */
	ld	a, -18 (ix)
	sub	a, #0x03
	jr	NZ, 00112$
	ld	-18 (ix), #0x02
00112$:
;trkplay.c:259: if(lt && ls+ll>fin) ll=fin-ls;
	ld	a, -11 (ix)
	add	a, -15 (ix)
	ld	-4 (ix), a
	ld	a, -10 (ix)
	adc	a, -14 (ix)
	ld	-3 (ix), a
	ld	a, -9 (ix)
	adc	a, -13 (ix)
	ld	-2 (ix), a
	ld	a, -8 (ix)
	adc	a, -12 (ix)
	ld	-1 (ix), a
;trkplay.c:261: cut= lt? ls+ll : fin;
	ld	a, -18 (ix)
	or	a, a
	jr	Z, 00129$
	ld	c, -4 (ix)
	ld	b, -3 (ix)
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	jr	00130$
00129$:
	ld	c, -22 (ix)
	ld	b, -21 (ix)
	ld	e, -20 (ix)
	ld	d, -19 (ix)
00130$:
;trkplay.c:262: f=cut>>sh; lso=ls>>sh; leo=(ls+ll)>>sh;
	ld	a, -7 (ix)
	inc	a
	jr	00264$
00263$:
	srl	d
	rr	e
	rr	b
	rr	c
00264$:
	dec	a
	jr	NZ, 00263$
	inc	sp
	inc	sp
	push	bc
	ld	-24 (ix), e
	ld	-23 (ix), d
	ld	b, -7 (ix)
	ld	a, -11 (ix)
	ld	-15 (ix), a
	ld	a, -10 (ix)
	ld	-14 (ix), a
	ld	a, -9 (ix)
	ld	-13 (ix), a
	ld	a, -8 (ix)
	ld	-12 (ix), a
	inc	b
	jr	00266$
00265$:
	srl	-12 (ix)
	rr	-13 (ix)
	rr	-14 (ix)
	rr	-15 (ix)
00266$:
	djnz	00265$
	ld	b, -7 (ix)
	ld	a, -4 (ix)
	ld	-22 (ix), a
	ld	a, -3 (ix)
	ld	-21 (ix), a
	ld	a, -2 (ix)
	ld	-20 (ix), a
	ld	a, -1 (ix)
	ld	-19 (ix), a
	inc	b
	jr	00268$
00267$:
	srl	-19 (ix)
	rr	-20 (ix)
	rr	-21 (ix)
	rr	-22 (ix)
00268$:
	djnz	00267$
;trkplay.c:263: if(lt==2 && leo-lso<4){ lt=1; s->flags|=F_PPFWD; }
	ld	a, -22 (ix)
	sub	a, -15 (ix)
	ld	-11 (ix), a
	ld	a, -21 (ix)
	sbc	a, -14 (ix)
	ld	-10 (ix), a
	ld	a, -20 (ix)
	sbc	a, -13 (ix)
	ld	-9 (ix), a
	ld	a, -19 (ix)
	sbc	a, -12 (ix)
	ld	-8 (ix), a
	ld	a, -18 (ix)
	sub	a, #0x02
	jr	NZ, 00114$
	ld	a, -11 (ix)
	sub	a, #0x04
	ld	a, -10 (ix)
	sbc	a, #0x00
	ld	a, -9 (ix)
	sbc	a, #0x00
	ld	a, -8 (ix)
	sbc	a, #0x00
	jr	NC, 00114$
	ld	-18 (ix), #0x01
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	a, (hl)
	set	1, a
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	(hl), a
00114$:
;trkplay.c:264: if(lt==0){ le=f; tot=f+16; }
	ld	a, -18 (ix)
	or	a, a
	jr	NZ, 00119$
	ld	hl, #15
	add	hl, sp
	ex	de, hl
	ld	hl, #0
	add	hl, sp
	ld	bc, #4
	ldir
	ld	a, -26 (ix)
	add	a, #0x10
	ld	-4 (ix), a
	ld	a, -25 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
	ld	a, -24 (ix)
	adc	a, #0x00
	ld	-2 (ix), a
	ld	a, -23 (ix)
	adc	a, #0x00
	ld	-1 (ix), a
	jp	00120$
00119$:
;trkplay.c:265: else { le= lt==2? leo+(leo-lso) : leo; tot=le; s->flags|=F_LOOPED; if(lt==2) s->flags|=F_PP; }
	ld	a, -18 (ix)
	sub	a, #0x02
	ld	a, #0x01
	jr	Z, 00272$
	xor	a, a
00272$:
	ld	-7 (ix), a
	or	a, a
	jr	Z, 00131$
	ld	a, -22 (ix)
	add	a, -11 (ix)
	ld	-4 (ix), a
	ld	a, -21 (ix)
	adc	a, -10 (ix)
	ld	-3 (ix), a
	ld	a, -20 (ix)
	adc	a, -9 (ix)
	ld	-2 (ix), a
	ld	a, -19 (ix)
	adc	a, -8 (ix)
	ld	-1 (ix), a
	jr	00132$
00131$:
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	hl, #4
	add	hl, sp
	ld	bc, #4
	ldir
00132$:
	ld	hl, #15
	add	hl, sp
	ex	de, hl
	ld	hl, #22
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	hl, #15
	add	hl, sp
	ld	bc, #4
	ldir
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	a, (hl)
	set	6, a
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	(hl), a
	ld	a, -7 (ix)
	or	a, a
	jr	Z, 00120$
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	a, (hl)
	set	0, a
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	(hl), a
00120$:
;trkplay.c:266: if(tot>65536UL){ s->flags|=F_LONG;
	xor	a, a
	cp	a, -4 (ix)
	sbc	a, -3 (ix)
	ld	a, #0x01
	sbc	a, -2 (ix)
	ld	a, #0x00
	sbc	a, -1 (ix)
	jp	NC, 00124$
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	a, (hl)
	ld	-7 (ix), a
	set	5, a
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	ld	(hl), a
;trkplay.c:267: if(lt){ uint32_t L=le-lso; tot+= (L<=65535UL)? (65535UL/L)*L : 65536UL; } }
	ld	a, -18 (ix)
	or	a, a
	jr	Z, 00124$
	ld	a, -11 (ix)
	sub	a, -15 (ix)
	ld	c, a
	ld	a, -10 (ix)
	sbc	a, -14 (ix)
	ld	b, a
	ld	a, -9 (ix)
	sbc	a, -13 (ix)
	ld	e, a
	ld	a, -8 (ix)
	sbc	a, -12 (ix)
	ld	d, a
	ld	a, #0xff
	cp	a, c
	sbc	a, b
	ld	hl, #0x0000
	sbc	hl, de
	jr	C, 00133$
	push	bc
	push	de
	push	de
	push	bc
	ld	de, #0xffff
	ld	hl, #0x0000
	call	__divulong
	pop	af
	pop	af
	push	de
	pop	iy
	pop	de
	pop	bc
	push	de
	push	bc
	push	iy
	pop	de
	call	__mullong
	pop	af
	pop	af
	ld	c, e
	ld	b, d
	jr	00134$
00133$:
	ld	bc, #0x0000
	ld	hl, #0x0001
00134$:
	ld	a, -4 (ix)
	add	a, c
	ld	-4 (ix), a
	ld	a, -3 (ix)
	adc	a, b
	ld	-3 (ix), a
	ld	a, -2 (ix)
	adc	a, l
	ld	-2 (ix), a
	ld	a, -1 (ix)
	adc	a, h
	ld	-1 (ix), a
00124$:
;trkplay.c:271: return tot<<(s->out16);
	ld	a, -6 (ix)
	ld	-8 (ix), a
	ld	a, -5 (ix)
	ld	-7 (ix), a
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	ld	de, #0x0016
	add	hl, de
	ld	a, (hl)
	ld	-7 (ix), a
	ld	b, a
	inc	b
	jr	00274$
00273$:
	sla	-4 (ix)
	rl	-3 (ix)
	rl	-2 (ix)
	rl	-1 (ix)
00274$:
	djnz	00273$
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	l, -2 (ix)
	ld	h, -1 (ix)
00125$:
;trkplay.c:272: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:274: static uint32_t total_bytes(void){
;	---------------------------------
; Function total_bytes
; ---------------------------------
_total_bytes:
	call	___sdcc_enter_ix
	ld	hl, #-7
	add	hl, sp
	ld	sp, hl
;trkplay.c:275: uint16_t i; uint8_t j; uint32_t t=0; inst_t *I;
	xor	a, a
	ld	-5 (ix), a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	-2 (ix), a
;trkplay.c:276: for(i=0;i<ninst;i++){ I=inst_map((uint8_t)i); for(j=0;j<I->nsmp;j++) t+=plan(&I->s[j]); }
	ld	bc, #0x0000
00107$:
	ld	hl, #_ninst
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	jr	NC, 00102$
	ld	a, c
	push	bc
	call	_inst_map
	push	de
	pop	iy
	pop	bc
	ld	a, iyl
	add	a, #0x98
	ld	-7 (ix), a
	ld	a, iyh
	adc	a, #0x00
	ld	-6 (ix), a
	ld	-1 (ix), #0x00
00104$:
	ld	e, 0 (iy)
	ld	a, -1 (ix)
	sub	a, e
	jr	NC, 00108$
	ld	e, -1 (ix)
	ld	d, #0x00
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, de
	pop	de
	push	de
	add	hl, de
	push	bc
	push	iy
	call	_plan
	pop	iy
	pop	bc
	ld	a, e
	add	a, -5 (ix)
	ld	-5 (ix), a
	ld	a, d
	adc	a, -4 (ix)
	ld	-4 (ix), a
	ld	a, l
	adc	a, -3 (ix)
	ld	-3 (ix), a
	ld	a, h
	adc	a, -2 (ix)
	ld	-2 (ix), a
	inc	-1 (ix)
	jr	00104$
00108$:
	inc	bc
	jr	00107$
00102$:
;trkplay.c:277: return t;
	pop	hl
	pop	de
	push	de
	push	hl
	ld	l, -3 (ix)
	ld	h, -2 (ix)
;trkplay.c:278: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:283: static uint8_t fit(void){
;	---------------------------------
; Function fit
; ---------------------------------
_fit:
	call	___sdcc_enter_ix
	ld	hl, #-24
	add	hl, sp
	ld	sp, hl
;trkplay.c:284: uint32_t avail=ramlim-SMPBASE, t, best; uint16_t i, bi; uint8_t j, bj, pass;
	ld	a, (_ramlim+0)
	add	a, #0x00
	ld	-24 (ix), a
	ld	a, (_ramlim+1)
	adc	a, #0xfa
	ld	-23 (ix), a
	ld	a, (_ramlim+2)
	adc	a, #0xdf
	ld	-22 (ix), a
	ld	a, (_ramlim+3)
	adc	a, #0xff
	ld	-21 (ix), a
;trkplay.c:285: t=total_bytes();
	call	_total_bytes
	ld	c, l
	ld	b, h
;trkplay.c:286: for(pass=0; t>avail && pass<2; pass++){
	ld	-4 (ix), #0x00
00128$:
	ld	a, -24 (ix)
	sub	a, e
	ld	a, -23 (ix)
	sbc	a, d
	ld	a, -22 (ix)
	sbc	a, c
	ld	a, -21 (ix)
	sbc	a, b
	ld	a, #0x00
	rla
	ld	l, a
	bit	0, l
	jp	Z, 00120$
	ld	a, -4 (ix)
	sub	a, #0x02
	jp	NC, 00120$
;trkplay.c:288: while(t>avail){
	ld	a, -4 (ix)
	dec	a
	ld	a, #0x01
	jr	Z, 00233$
	xor	a, a
00233$:
	ld	-20 (ix), a
00117$:
	ld	a, -24 (ix)
	sub	a, e
	ld	a, -23 (ix)
	sbc	a, d
	ld	a, -22 (ix)
	sbc	a, c
	ld	a, -21 (ix)
	sbc	a, b
	jp	NC, 00129$
;trkplay.c:289: best=0; bi=0; bj=0;
	xor	a, a
	ld	-19 (ix), a
	ld	-18 (ix), a
	ld	-17 (ix), a
	ld	-16 (ix), a
	xor	a, a
	ld	-15 (ix), a
	ld	-14 (ix), a
	ld	-13 (ix), #0x00
;trkplay.c:290: for(i=0;i<ninst;i++){ inst_t *I=inst_map((uint8_t)i); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; uint32_t b;
	xor	a, a
	ld	-3 (ix), a
	ld	-2 (ix), a
00124$:
	ld	hl, #_ninst
	ld	a, -3 (ix)
	sub	a, (hl)
	ld	a, -2 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00111$
	ld	a, -3 (ix)
	push	bc
	push	de
	call	_inst_map
	ld	-12 (ix), e
	ld	-11 (ix), d
	pop	de
	pop	bc
	ld	a, -12 (ix)
	add	a, #0x98
	ld	-10 (ix), a
	ld	a, -11 (ix)
	adc	a, #0x00
	ld	-9 (ix), a
	ld	-1 (ix), #0x00
00122$:
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	a,-1 (ix)
	sub	a,(hl)
	jp	NC, 00125$
	push	de
	ld	e, -1 (ix)
	ld	d, #0x00
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, de
	pop	de
	push	hl
	pop	iy
	push	bc
	ld	c, -10 (ix)
	ld	b, -9 (ix)
	add	iy, bc
	pop	bc
;trkplay.c:291: if(pass==0 && !s->out16) continue; if(pass==1 && s->shift>=4) continue;
	ld	a, -4 (ix)
	or	a, a
	jr	NZ, 00102$
	push	iy
	pop	hl
	push	bc
	ld	bc, #0x0016
	add	hl, bc
	pop	bc
	ld	a, (hl)
	or	a, a
	jr	Z, 00109$
00102$:
	ld	a, -20 (ix)
	or	a, a
	jr	Z, 00105$
	push	iy
	pop	hl
	push	bc
	ld	bc, #0x0015
	add	hl, bc
	pop	bc
	ld	a, (hl)
	sub	a, #0x04
	jr	NC, 00109$
00105$:
;trkplay.c:292: b=plan(s); if(b>best){ best=b; bi=i; bj=j; } } }
	push	bc
	push	de
	push	iy
	pop	hl
	call	_plan
	ld	-8 (ix), e
	ld	-7 (ix), d
	ld	-6 (ix), l
	ld	-5 (ix), h
	pop	de
	pop	bc
	ld	a, -19 (ix)
	sub	a, -8 (ix)
	ld	a, -18 (ix)
	sbc	a, -7 (ix)
	ld	a, -17 (ix)
	sbc	a, -6 (ix)
	ld	a, -16 (ix)
	sbc	a, -5 (ix)
	jr	NC, 00109$
	push	de
	push	bc
	ld	hl, #9
	add	hl, sp
	ex	de, hl
	ld	hl, #20
	add	hl, sp
	ld	bc, #4
	ldir
	pop	bc
	pop	de
	ld	a, -3 (ix)
	ld	-15 (ix), a
	ld	a, -2 (ix)
	ld	-14 (ix), a
	ld	a, -1 (ix)
	ld	-13 (ix), a
00109$:
;trkplay.c:290: for(i=0;i<ninst;i++){ inst_t *I=inst_map((uint8_t)i); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; uint32_t b;
	inc	-1 (ix)
	jp	00122$
00125$:
	inc	-3 (ix)
	jp	NZ, 00124$
	inc	-2 (ix)
	jp	00124$
00111$:
;trkplay.c:293: if(best==0) break;
	ld	a, -16 (ix)
	or	a, -17 (ix)
	or	a, -18 (ix)
	or	a, -19 (ix)
	jr	Z, 00129$
;trkplay.c:294: { inst_t *I=inst_map((uint8_t)bi); smp_t *s=&I->s[bj];
	ld	a, -15 (ix)
	call	_inst_map
	ld	hl, #0x0098
	add	hl, de
	ex	de, hl
	ld	c, -13 (ix)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, de
	ex	de, hl
;trkplay.c:295: if(pass==0){ s->out16=0; s->flags|=F_CONV; } else s->shift++; }
	ld	a, -4 (ix)
	or	a, a
	jr	NZ, 00115$
	ld	hl, #0x0016
	add	hl, de
	ld	(hl), #0x00
	ld	hl, #0x0017
	add	hl, de
	set	2, (hl)
	jr	00116$
00115$:
	ld	hl, #0x0015
	add	hl, de
	inc	(hl)
00116$:
;trkplay.c:296: t=total_bytes();
	call	_total_bytes
	ld	c, l
	ld	b, h
	jp	00117$
00129$:
;trkplay.c:286: for(pass=0; t>avail && pass<2; pass++){
	inc	-4 (ix)
	jp	00128$
00120$:
;trkplay.c:299: used=t;
	ld	(_used), de
	ld	(_used + 2), bc
;trkplay.c:300: return t<=avail;
	ld	a, l
	xor	a, #0x01
;trkplay.c:301: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:307: static void hw_hdr(uint32_t ad, uint8_t o16, uint16_t lp, uint16_t en){ uint8_t *a=(uint8_t*)&ad;
;	---------------------------------
; Function hw_hdr
; ---------------------------------
_hw_hdr:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	de
	ld	-2 (ix), l
	ld	-1 (ix), h
;trkplay.c:308: memaddr(0x200000UL+(uint32_t)nhdr*12);
	ld	a, (_nhdr)
	ld	c, a
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	ld	de, #0x0000
	ld	e, #0x20
	ex	de, hl
	call	_memaddr
;trkplay.c:309: wd((a[2]&0x3F)|(o16?0x80:0)); wd(a[1]); wd(a[0]); wd(lp>>8); wd((uint8_t)lp); wd((uint8_t)(~en>>8)); wd((uint8_t)~en);
	ld	a, -2 (ix)
	and	a, #0x3f
	ld	c, a
	ld	a, 4 (ix)
	or	a, a
	ld	a, #0x80
	jr	NZ, 00104$
	xor	a, a
00104$:
	or	a, c
	call	_wd
	ld	a, -3 (ix)
	call	_wd
	ld	a, -4 (ix)
	call	_wd
	ld	a, 6 (ix)
	call	_wd
	ld	a, 5 (ix)
	call	_wd
	ld	a, 7 (ix)
	cpl
	ld	a, 8 (ix)
	cpl
	call	_wd
	ld	a, 7 (ix)
	cpl
	call	_wd
;trkplay.c:310: wd(0); wd(ARB); wd(0); wd(0xFF); wd(0);
	xor	a, a
	call	_wd
	ld	a, #0xf0
	call	_wd
	xor	a, a
	call	_wd
	ld	a, #0xff
	call	_wd
	xor	a, a
	call	_wd
;trkplay.c:311: memend(); nhdr++; }
	call	_memend
	ld	iy, #_nhdr
	inc	0 (iy)
	ld	sp, ix
	pop	ix
	pop	hl
	pop	af
	pop	af
	inc	sp
	jp	(hl)
;trkplay.c:322: static uint8_t hdr_at(smp_t *s, uint32_t q, uint16_t *lp, uint16_t *en){ uint32_t LE=s->len, LS=s->ls, LL=s->ll;
;	---------------------------------
; Function hdr_at
; ---------------------------------
_hdr_at:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-16
	add	iy, sp
	ld	sp, iy
	ex	de, hl
	push	de
	pop	iy
	ld	a, 4 (iy)
	ld	-16 (ix), a
	ld	a, 5 (iy)
	ld	-15 (ix), a
	ld	a, 6 (iy)
	ld	-14 (ix), a
	ld	a, 7 (iy)
	ld	-13 (ix), a
	push	de
	pop	iy
	ld	a, 8 (iy)
	ld	-12 (ix), a
	ld	a, 9 (iy)
	ld	-11 (ix), a
	ld	a, 10 (iy)
	ld	-10 (ix), a
	ld	a, 11 (iy)
	ld	-9 (ix), a
	push	de
	pop	iy
	ld	a, 12 (iy)
	ld	-8 (ix), a
	ld	a, 13 (iy)
	ld	-7 (ix), a
	ld	a, 14 (iy)
	ld	-6 (ix), a
	ld	a, 15 (iy)
	ld	-5 (ix), a
;trkplay.c:323: *lp=0xFFFF; *en=0xFFFF;
	ld	c, 8 (ix)
	ld	b, 9 (ix)
	ld	l, c
	ld	h, b
	ld	(hl), #0xff
	inc	hl
	ld	(hl), #0xff
	ld	l, 10 (ix)
	ld	h, 11 (ix)
	ld	(hl), #0xff
	inc	hl
	ld	(hl), #0xff
;trkplay.c:324: if(!(s->flags&64)){ if(LE+16-q>65536UL) return 0; *en=(uint16_t)(LE+15-q); *lp=*en-7; return 1; }
	ld	hl, #23
	add	hl, de
	ld	e, (hl)
	ld	a, 4 (ix)
	ld	-4 (ix), a
	ld	a, 5 (ix)
	ld	-3 (ix), a
	ld	a, -16 (ix)
	ld	-2 (ix), a
	ld	a, -15 (ix)
	ld	-1 (ix), a
	bit	6, e
	jr	NZ, 00104$
	ld	a, -16 (ix)
	add	a, #0x10
	ld	l, a
	ld	a, -15 (ix)
	adc	a, #0x00
	ld	h, a
	ld	a, -14 (ix)
	adc	a, #0x00
	ld	e, a
	ld	a, -13 (ix)
	adc	a, #0x00
	ld	d, a
	ld	a, l
	sub	a, 4 (ix)
	ld	l, a
	ld	a, h
	sbc	a, 5 (ix)
	ld	h, a
	ld	a, e
	sbc	a, 6 (ix)
	ld	e, a
	ld	a, d
	sbc	a, 7 (ix)
	ld	d, a
	xor	a, a
	cp	a, l
	sbc	a, h
	ld	hl, #0x0001
	sbc	hl, de
	jr	NC, 00102$
	xor	a, a
	jp	00113$
00102$:
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	de, #0x000f
	add	hl, de
	ld	a, l
	sub	a, -4 (ix)
	ld	e, a
	ld	a, h
	sbc	a, -3 (ix)
	ld	d, a
	ld	l, 10 (ix)
	ld	h, 11 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), d
	ld	a, e
	add	a, #0xf9
	ld	e, a
	ld	a, d
	adc	a, #0xff
	ld	d, a
	ld	a, e
	ld	(bc), a
	inc	bc
	ld	a, d
	ld	(bc), a
	ld	a, #0x01
	jp	00113$
00104$:
;trkplay.c:325: if(q<=LS){ if(LE-q>65536UL) return 0; *lp=(uint16_t)(LS-q); *en=(uint16_t)(LE-q-1); return 1; }
	ld	a, -2 (ix)
	sub	a, -4 (ix)
	ld	d, a
	ld	a, -1 (ix)
	sbc	a, -3 (ix)
	ld	l, a
	ld	a, d
	add	a, #0xff
	ld	-2 (ix), a
	ld	a, l
	adc	a, #0xff
	ld	-1 (ix), a
	ld	a, -12 (ix)
	sub	a, 4 (ix)
	ld	a, -11 (ix)
	sbc	a, 5 (ix)
	ld	a, -10 (ix)
	sbc	a, 6 (ix)
	ld	a, -9 (ix)
	sbc	a, 7 (ix)
	jr	C, 00108$
	ld	a, -16 (ix)
	sub	a, 4 (ix)
	ld	l, a
	ld	a, -15 (ix)
	sbc	a, 5 (ix)
	ld	h, a
	ld	a, -14 (ix)
	sbc	a, 6 (ix)
	ld	e, a
	ld	a, -13 (ix)
	sbc	a, 7 (ix)
	ld	d, a
	xor	a, a
	cp	a, l
	sbc	a, h
	ld	hl, #0x0001
	sbc	hl, de
	jr	NC, 00106$
	xor	a, a
	jp	00113$
00106$:
	ld	a, -12 (ix)
	ld	e, -11 (ix)
	sub	a, -4 (ix)
	ld	d, a
	ld	a, e
	sbc	a, -3 (ix)
	ld	e, a
	ld	a, d
	ld	(bc), a
	inc	bc
	ld	a, e
	ld	(bc), a
	ld	l, 10 (ix)
	ld	h, 11 (ix)
	ld	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -1 (ix)
	ld	(hl), a
	ld	a, #0x01
	jr	00113$
00108$:
;trkplay.c:326: if(!(s->flags&F_LONG)){ *lp=0; *en=(uint16_t)(LE-q-1); return 1; }
	bit	5, e
	jr	NZ, 00110$
	xor	a, a
	ld	(bc), a
	inc	bc
	ld	(bc), a
	ld	l, 10 (ix)
	ld	h, 11 (ix)
	ld	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -1 (ix)
	ld	(hl), a
	ld	a, #0x01
	jr	00113$
00110$:
;trkplay.c:327: if(LL>65535UL) return 0;
	ld	a, #0xff
	cp	a, -8 (ix)
	sbc	a, -7 (ix)
	ld	a, #0x00
	sbc	a, -6 (ix)
	ld	a, #0x00
	sbc	a, -5 (ix)
	jr	NC, 00112$
	xor	a, a
	jr	00113$
00112$:
;trkplay.c:328: *lp=0; *en=(uint16_t)((65535UL/LL)*LL-1); return 1; }
	xor	a, a
	ld	(bc), a
	inc	bc
	ld	(bc), a
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	push	hl
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	push	hl
	ld	de, #0xffff
	ld	hl, #0x0000
	call	__divulong
	pop	af
	pop	af
	ex	de, hl
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	call	__mulint
	dec	de
	ld	l, 10 (ix)
	ld	h, 11 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), d
	ld	a, #0x01
00113$:
	ld	sp, ix
	pop	ix
	pop	hl
	pop	bc
	pop	bc
	pop	bc
	pop	bc
	jp	(hl)
;trkplay.c:329: static void mkstatic(smp_t *s){ uint32_t L=s->len; uint16_t lp, en; uint8_t *a=(uint8_t*)&s->addr;
;	---------------------------------
; Function mkstatic
; ---------------------------------
_mkstatic:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-33
	add	iy, sp
	ld	sp, iy
	ld	-7 (ix), l
	ld	-6 (ix), h
	ld	a, -7 (ix)
	add	a, #0x04
	ld	-11 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-10 (ix), a
	ld	e, -11 (ix)
	ld	d, -10 (ix)
	ld	hl, #16
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	a, -7 (ix)
	add	a, #0x18
	ld	c, a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	b, a
;trkplay.c:330: if(!(s->flags&F_OK) || nhdr>=128 || a[3]) return;
	ld	a, -7 (ix)
	add	a, #0x17
	ld	-4 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ld	e, (hl)
	bit	3, e
	jp	Z, 00131$
	ld	a, (_nhdr+0)
	sub	a, #0x80
	jp	NC, 00131$
	inc	bc
	inc	bc
	inc	bc
	ld	-13 (ix), c
	ld	-12 (ix), b
	ld	l, c
	ld	h, b
	ld	a, (hl)
	or	a, a
	jp	NZ, 00131$
;trkplay.c:333: if(s->flags&64){ if(L>65536UL) return; en=(uint16_t)(L-1); lp=(uint16_t)s->ls; }
	ld	iy, #0x0008
	ld	c, -7 (ix)
	ld	b, -6 (ix)
	add	iy, bc
;trkplay.c:331: if(s->flags&F_LONG){ en=lp=0xFFFF; } else {
	bit	5, e
	jr	Z, 00115$
	ld	hl, #0xffff
	ex	(sp), hl
	ld	-31 (ix), #0xff
	ld	-30 (ix), #0xff
	jr	00116$
00115$:
;trkplay.c:332: if(L>>24) return;
	ld	c, -14 (ix)
	ld	b, #0x00
	ld	hl, #0x0000
	ld	a, h
	or	a, l
	or	a, b
	or	a, c
	jp	NZ, 00131$
;trkplay.c:333: if(s->flags&64){ if(L>65536UL) return; en=(uint16_t)(L-1); lp=(uint16_t)s->ls; }
	ld	c, -17 (ix)
	ld	b, -16 (ix)
	bit	6, e
	jr	Z, 00112$
	xor	a, a
	cp	a, -17 (ix)
	sbc	a, -16 (ix)
	ld	a, #0x01
	sbc	a, -15 (ix)
	ld	a, #0x00
	sbc	a, -14 (ix)
	jp	C, 00131$
	ld	a, c
	add	a, #0xff
	ld	-31 (ix), a
	ld	a, b
	adc	a, #0xff
	ld	-30 (ix), a
	ld	a, 0 (iy)
	ld	-33 (ix), a
	ld	a, 1 (iy)
	ld	-32 (ix), a
	jr	00116$
00112$:
;trkplay.c:334: else { if(L+16>65536UL) return; en=(uint16_t)(L+15); lp=(uint16_t)(L+8); } /* loop strictly inside the 16 zero frames */
	ld	a, -17 (ix)
	add	a, #0x10
	ld	l, a
	ld	a, -16 (ix)
	adc	a, #0x00
	ld	h, a
	ld	a, -15 (ix)
	adc	a, #0x00
	ld	e, a
	ld	a, -14 (ix)
	adc	a, #0x00
	ld	d, a
	xor	a, a
	cp	a, l
	sbc	a, h
	ld	hl, #0x0001
	sbc	hl, de
	jp	C, 00131$
	ld	hl, #0x000f
	add	hl, bc
	ld	-31 (ix), l
	ld	-30 (ix), h
	ld	hl, #0x0008
	add	hl, bc
	ex	(sp), hl
00116$:
;trkplay.c:336: hw_hdr(s->addr,s->out16,lp,en); a[3]=nhdr-1;
	ld	a, -7 (ix)
	add	a, #0x16
	ld	-9 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-8 (ix), a
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	c, (hl)
	ld	a, -7 (ix)
	add	a, #0x18
	ld	-2 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-1 (ix), a
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	inc	hl
	inc	hl
	ld	a, (hl)
	dec	hl
	ld	l, (hl)
	ld	h, a
	push	iy
	push	hl
	ld	l, -31 (ix)
	ld	h, -30 (ix)
	ex	(sp), hl
	push	hl
	ld	l, -33 (ix)
	ld	h, -32 (ix)
	ex	(sp), hl
	ld	a, c
	push	af
	inc	sp
	call	_hw_hdr
	pop	iy
	ld	a, (_nhdr)
	dec	a
	ld	l, -13 (ix)
	ld	h, -12 (ix)
	ld	(hl), a
;trkplay.c:338: { uint8_t j=0, *fo=(uint8_t*)&s->foff; uint32_t q=0, LE=s->len, LS=s->ls, LL=s->ll; uint8_t o16=s->out16;
	ld	a, -7 (ix)
	ld	-29 (ix), a
	ld	a, -6 (ix)
	ld	-28 (ix), a
	ld	e, -11 (ix)
	ld	d, -10 (ix)
	ld	hl, #6
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	a, 0 (iy)
	ld	-23 (ix), a
	ld	a, 1 (iy)
	ld	-22 (ix), a
	ld	a, 2 (iy)
	ld	-21 (ix), a
	ld	a, 3 (iy)
	ld	-20 (ix), a
	ld	c, -7 (ix)
	ld	b, -6 (ix)
	ld	hl, #12
	add	hl, bc
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	a, (hl)
	ld	-19 (ix), a
;trkplay.c:339: s->foff=0xFF00UL;
	ld	l, -7 (ix)
	ld	h, -6 (ix)
	ld	(hl), #0x00
	inc	hl
	ld	(hl), #0xff
	inc	hl
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
;trkplay.c:340: if(HGOK && (s->flags&F_LONG)) for(;;){ j++; q+=GW;
	ld	a, (_hgok+0)
	or	a, a
	jp	Z, 00131$
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	bit	5, (hl)
	jp	Z, 00131$
	ld	a, #0xff
	cp	a, c
	sbc	a, b
	ld	hl, #0x0000
	sbc	hl, de
	ld	a, #0x00
	rla
	ld	-18 (ix), a
	ld	c, -4 (ix)
	ld	b, -3 (ix)
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	ld	-5 (ix), #0x00
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	-2 (ix), a
	ld	-1 (ix), a
00129$:
	inc	-5 (ix)
	ld	a, -5 (ix)
	ld	-17 (ix), a
	ld	a, -4 (ix)
	ld	-4 (ix), a
	ld	a, -3 (ix)
	add	a, #0x70
	ld	-3 (ix), a
	ld	a, -2 (ix)
	adc	a, #0x00
	ld	-2 (ix), a
	jr	NC, 00243$
	inc	-1 (ix)
00243$:
;trkplay.c:341: if(nhdr>=128){ fo[0]=0; break; }
	ld	a, (_nhdr+0)
	sub	a, #0x80
	jr	C, 00118$
	ld	l, -29 (ix)
	ld	h, -28 (ix)
	ld	(hl), #0x00
	jp	00131$
00118$:
;trkplay.c:342: if((s->flags&64) && LL>65535UL && q>=LE){ uint32_t g0=(LS+GW-1)/GW; fo[0]=j-1; fo[1]=(uint8_t)g0; *(uint16_t*)(fo+2)=(uint16_t)(LE-(q-GW)+g0*GW-LS); break; }
	ld	a, (bc)
	bit	6, a
	jp	Z, 00120$
	ld	a, -18 (ix)
	or	a, a
	jp	Z, 00120$
	ld	a, -4 (ix)
	sub	a, -27 (ix)
	ld	a, -3 (ix)
	sbc	a, -26 (ix)
	ld	a, -2 (ix)
	sbc	a, -25 (ix)
	ld	a, -1 (ix)
	sbc	a, -24 (ix)
	jp	C, 00120$
	ld	a, -23 (ix)
	add	a, #0xff
	ld	e, a
	ld	a, -22 (ix)
	adc	a, #0x6f
	ld	d, a
	ld	a, -21 (ix)
	adc	a, #0x00
	ld	l, a
	ld	a, -20 (ix)
	adc	a, #0x00
	ld	h, a
	ld	bc, #0x0000
	push	bc
	ld	b, #0x70
	push	bc
	call	__divulong
	pop	af
	pop	af
	ex	de, hl
	ld	a, -5 (ix)
	dec	a
	push	hl
	ld	l, -29 (ix)
	ld	h, -28 (ix)
	ld	(hl), a
	pop	hl
	ld	c, -29 (ix)
	ld	b, -28 (ix)
	inc	bc
	ld	a, l
	ld	(bc), a
	ld	c, -29 (ix)
	ld	b, -28 (ix)
	inc	bc
	inc	bc
	ld	a, -4 (ix)
	ld	d, -3 (ix)
	add	a, #0x00
	ld	-2 (ix), a
	ld	a, d
	adc	a, #0x90
	ld	-1 (ix), a
	ld	a, -27 (ix)
	ld	d, -26 (ix)
	sub	a, -2 (ix)
	ld	e, a
	ld	a, d
	sbc	a, -1 (ix)
	ld	d, a
	push	de
	ld	e, l
	ld	d, h
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	pop	de
	add	hl, de
	ld	e, -23 (ix)
	ld	d, -22 (ix)
	cp	a, a
	sbc	hl, de
	ld	a, l
	ld	(bc), a
	inc	bc
	ld	a, h
	ld	(bc), a
	jp	00131$
00120$:
;trkplay.c:343: { uint8_t st=hdr_at(s,q,&lp,&en); hw_hdr(s->addr+(q<<o16),o16,lp,en); if(st){ fo[0]=j; break; } } } }
	push	bc
	push	de
	ld	hl, #6
	add	hl, sp
	push	hl
	ld	hl, #6
	add	hl, sp
	push	hl
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	push	hl
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	push	hl
	ld	l, -7 (ix)
	ld	h, -6 (ix)
	call	_hdr_at
	ld	-16 (ix), a
	pop	de
	pop	bc
	push	de
	push	bc
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	de
	ld	a, -19 (ix)
	push	af
	ld	a, -4 (ix)
	ld	-11 (ix), a
	ld	a, -3 (ix)
	ld	-10 (ix), a
	ld	a, -2 (ix)
	ld	-9 (ix), a
	ld	a, -1 (ix)
	ld	-8 (ix), a
	pop	af
	inc	a
	jr	00246$
00245$:
	sla	-11 (ix)
	rl	-10 (ix)
	rl	-9 (ix)
	rl	-8 (ix)
00246$:
	dec	a
	jr	NZ,00245$
	ld	a, -11 (ix)
	add	a, -15 (ix)
	ld	h, a
	ld	a, -10 (ix)
	adc	a, -14 (ix)
	ld	iyl, a
	ld	a, -9 (ix)
	adc	a, -13 (ix)
	ld	l, a
	ld	a, -8 (ix)
	adc	a, -12 (ix)
	push	bc
	push	de
	push	hl
	ld	l, -31 (ix)
	ld	h, -30 (ix)
	ex	(sp), hl
	push	hl
	ld	l, -33 (ix)
	ld	h, -32 (ix)
	ex	(sp), hl
	push	hl
	ld	h, -19 (ix)
	ex	(sp), hl
	inc	sp
	ld	e, h
	ld	d, iyl
	ld	h, a
	call	_hw_hdr
	pop	de
	pop	bc
	ld	a, -16 (ix)
	or	a, a
	jp	Z, 00129$
	ld	l, -29 (ix)
	ld	h, -28 (ix)
	ld	a, -17 (ix)
	ld	(hl), a
00131$:
;trkplay.c:344: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:345: static void mkofs(void){
;	---------------------------------
; Function mkofs
; ---------------------------------
_mkofs:
	call	___sdcc_enter_ix
	ld	hl, #-32
	add	hl, sp
	ld	sp, hl
;trkplay.c:347: for(k=0; k<OFSN && nhdr<128 && OFS_CNT<OFS_MAX; k++){
	ld	-2 (ix), #0x00
00140$:
	ld	hl, #0x787f
	ld	d, (hl)
	ld	a, -2 (ix)
	sub	a, d
	jp	NC, 00142$
	ld	a, (_nhdr+0)
	sub	a, #0x80
	jp	NC, 00142$
	ld	a, (#0xc980)
	sub	a, #0x7c
	jp	NC, 00142$
;trkplay.c:348: best=0xFF; b=0;
	ld	c, #0xff
	ld	-1 (ix), #0x00
;trkplay.c:349: for(i=0; i<OFSN; i++) if(OFSC[i]>b){ b=OFSC[i]; best=i; }
	ld	e, #0x00
00131$:
	ld	a, e
	sub	a, d
	jr	NC, 00103$
	ld	l, e
	ld	h, #0x7b
	ld	b, (hl)
	ld	a, -1 (ix)
	sub	a, b
	jr	NC, 00132$
	ld	-1 (ix), b
	ld	c, e
00132$:
	inc	e
	jr	00131$
00103$:
;trkplay.c:350: if(best==0xFF) break;
	ld	a, c
	inc	a
	jp	Z, 00142$
;trkplay.c:351: OFSC[best]=0;
	ld	e, c
	ld	d, #0x7b
	xor	a, a
	ld	(de), a
;trkplay.c:352: { inst_t *I=inst_map(OFSI[best*2]); uint8_t j; op=OFSI[best*2+1];
	ld	l, c
	xor	a, a
	ld	h, a
	add	hl, hl
	ld	c, l
	ld	a, h
	add	a, #0x7a
	ld	b, a
	ld	a, (bc)
	push	hl
	call	_inst_map
	pop	hl
	inc	hl
	ld	bc, #0x7a00
	add	hl, bc
	ld	a, (hl)
	ld	-24 (ix), a
;trkplay.c:353: for(j=0; j<I->nsmp && nhdr<128 && OFS_CNT<OFS_MAX; j++){
	ld	hl, #0x0098
	add	hl, de
	ld	-23 (ix), l
	ld	-22 (ix), h
	ld	-1 (ix), #0x00
00136$:
	ld	a, (de)
	ld	c, a
	ld	a, -1 (ix)
	sub	a, c
	jp	NC, 00141$
	ld	a, (_nhdr+0)
	sub	a, #0x80
	jp	NC, 00141$
	ld	a, (#0xc980)
	sub	a, #0x7c
	jp	NC, 00141$
;trkplay.c:354: smp_t *s=&I->s[j]; a=(uint8_t*)&s->addr;
	ld	c, -1 (ix)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, bc
	ld	a, -23 (ix)
	add	a, l
	ld	-21 (ix), a
	ld	a, -22 (ix)
	adc	a, h
	ld	-20 (ix), a
	ld	a, -21 (ix)
	add	a, #0x18
	ld	-4 (ix), a
	ld	a, -20 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
;trkplay.c:355: if(!(s->flags&F_OK) || !a[3]) continue;
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #23
	add	hl, bc
	bit	3, (hl)
	jp	Z, 00127$
	ld	a, -4 (ix)
	add	a, #0x03
	ld	-19 (ix), a
	ld	a, -3 (ix)
	adc	a, #0x00
	ld	-18 (ix), a
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	ld	a, (hl)
	or	a, a
	jp	Z, 00127$
;trkplay.c:356: LE=s->len; o16=s->out16; fo=(uint8_t*)&s->foff; m1=0; ok=0; d=0;
	ld	a, -21 (ix)
	ld	iyl, a
	ld	a, -20 (ix)
	ld	iyh, a
	ld	a, 4 (iy)
	ld	-32 (ix), a
	ld	a, 5 (iy)
	ld	-31 (ix), a
	ld	a, 6 (iy)
	ld	-30 (ix), a
	ld	a, 7 (iy)
	ld	-29 (ix), a
	ld	a, -21 (ix)
	ld	iyl, a
	ld	a, -20 (ix)
	ld	iyh, a
	ld	a, 22 (iy)
	ld	-17 (ix), a
	ld	a, -21 (ix)
	ld	-16 (ix), a
	ld	a, -20 (ix)
	ld	-15 (ix), a
	ld	-14 (ix), #0x00
	ld	-13 (ix), #0x00
	xor	a, a
	ld	-12 (ix), a
	ld	-11 (ix), a
;trkplay.c:357: q=((uint32_t)op<<8)>>s->shift;
	ld	b, -24 (ix)
	xor	a, a
	ld	l, a
	ld	-5 (ix), b
	ld	-4 (ix), a
	ld	-3 (ix), l
	ld	-6 (ix), #0x00
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #21
	add	hl, bc
	ld	b, (hl)
	ld	-10 (ix), #0x00
	ld	a, -5 (ix)
	ld	-9 (ix), a
	ld	-8 (ix), #0x00
	ld	-7 (ix), #0x00
	inc	b
	jr	00314$
00313$:
	srl	-7 (ix)
	rr	-8 (ix)
	rr	-9 (ix)
	rr	-10 (ix)
00314$:
	djnz	00313$
;trkplay.c:358: if(q < LE){
	ld	a, -10 (ix)
	sub	a, -32 (ix)
	ld	a, -9 (ix)
	sbc	a, -31 (ix)
	ld	a, #0x00
	sbc	a, -30 (ix)
	ld	a, #0x00
	sbc	a, -29 (ix)
	jp	NC, 00127$
;trkplay.c:359: if(hdr_at(s,q,&lp,&en)){ m1=0xFF; ok=1; }
	push	de
	ld	hl, #8
	add	hl, sp
	push	hl
	ld	hl, #8
	add	hl, sp
	push	hl
	ld	hl, #0x0
	push	hl
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	push	hl
	ld	l, -21 (ix)
	ld	h, -20 (ix)
	call	_hdr_at
	pop	de
	or	a, a
	jr	Z, 00121$
	ld	-14 (ix), #0xff
	ld	-13 (ix), #0x01
	jp	00122$
00121$:
;trkplay.c:360: else if(fo[0]){ uint16_t g=0x7000U, q16=(uint16_t)q; uint8_t j1=1;
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	a, (hl)
	ld	-6 (ix), a
	or	a, a
	jp	Z, 00122$
	ld	bc, #0x7000
	ld	a, -10 (ix)
	ld	-5 (ix), a
	ld	a, -9 (ix)
	ld	-4 (ix), a
;trkplay.c:361: while(j1<fo[0] && q16>=g){ g+=0x7000U; j1++; }
	ld	l, #0x01
00110$:
	ld	a, -5 (ix)
	sub	a, c
	ld	a, -4 (ix)
	sbc	a, b
	ld	a, #0x00
	rla
	ld	-3 (ix), a
	ld	a, l
	sub	a, -6 (ix)
	jr	NC, 00112$
	bit	0, -3 (ix)
	jr	NZ, 00112$
	ld	a, b
	add	a, #0x70
	ld	b, a
	inc	l
	jr	00110$
00112$:
;trkplay.c:362: if(q16>=g){ if(fo[1]!=0xFF){ d=*(uint16_t*)(fo+2)-(q16-g); m1=fo[1]; ok=1; } }
	bit	0, -3 (ix)
	jr	NZ, 00116$
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	inc	hl
	ld	a, (hl)
	ld	-3 (ix), a
	inc	a
	jr	Z, 00122$
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	inc	hl
	inc	hl
	ld	a, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, a
	ld	a, -5 (ix)
	sub	a, c
	ld	c, a
	ld	a, -4 (ix)
	sbc	a, b
	ld	b, a
	ld	a, l
	sub	a, c
	ld	-12 (ix), a
	ld	a, h
	sbc	a, b
	ld	-11 (ix), a
	ld	a, -3 (ix)
	ld	-14 (ix), a
	ld	-13 (ix), #0x01
	jr	00122$
00116$:
;trkplay.c:363: else { d=g-q16; m1=j1; ok=1; } }
	ld	a, c
	sub	a, -5 (ix)
	ld	-12 (ix), a
	ld	a, b
	sbc	a, -4 (ix)
	ld	-11 (ix), a
	ld	-14 (ix), l
	ld	-13 (ix), #0x01
00122$:
;trkplay.c:364: if(ok){ uint8_t *e=OFS_BUF+(uint16_t)OFS_CNT*6;
	ld	a, -13 (ix)
	or	a, a
	jp	Z, 00127$
	ld	hl, #0xc980
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	c, l
	ld	a, h
	add	a, #0x7c
	ld	b, a
;trkplay.c:365: e[0]=a[3]; e[1]=op; e[2]=nhdr; e[3]=m1; e[4]=(uint8_t)d; e[5]=(uint8_t)(d>>8);
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	ld	a, (hl)
	ld	(bc), a
	ld	l, c
	ld	h, b
	inc	hl
	ld	a, -24 (ix)
	ld	(hl), a
	ld	l, c
	ld	h, b
	inc	hl
	inc	hl
	ld	a, (_nhdr)
	ld	(hl), a
	ld	l, c
	ld	h, b
	inc	hl
	inc	hl
	inc	hl
	ld	a, -14 (ix)
	ld	(hl), a
	ld	hl, #0x0004
	add	hl, bc
	ld	a, -12 (ix)
	ld	(hl), a
	ld	hl, #0x0005
	add	hl, bc
	ld	a, -11 (ix)
	ld	(hl), a
;trkplay.c:366: OFS_CNT++; hw_hdr(s->addr+(q<<o16),o16,lp,en); } } } }
	ld	a, (#0xc980)
	inc	a
	ld	(#0xc980),a
	ld	l, -21 (ix)
	ld	h, -20 (ix)
	ex	de, hl
	push	hl
	ld	hl, #28
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0018
	add	hl, bc
	ld	bc, #0x0004
	ldir
	pop	de
	ld	a, -17 (ix)
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	bc, #0x0
	inc	a
	jr	00317$
00316$:
	add	hl, hl
	rl	c
	rl	b
00317$:
	dec	a
	jr	NZ,00316$
	ld	a, l
	add	a, -6 (ix)
	ld	iyl, a
	ld	a, h
	adc	a, -5 (ix)
	ld	iyh, a
	ld	a, c
	adc	a, -4 (ix)
	ld	l, a
	ld	a, b
	adc	a, -3 (ix)
	ld	h, a
	push	de
	ld	c, -26 (ix)
	ld	b, -25 (ix)
	push	bc
	ld	c, -28 (ix)
	ld	b, -27 (ix)
	push	bc
	ld	a, -17 (ix)
	push	af
	inc	sp
	push	iy
	pop	de
	call	_hw_hdr
	pop	de
00127$:
;trkplay.c:353: for(j=0; j<I->nsmp && nhdr<128 && OFS_CNT<OFS_MAX; j++){
	inc	-1 (ix)
	jp	00136$
00141$:
;trkplay.c:347: for(k=0; k<OFSN && nhdr<128 && OFS_CNT<OFS_MAX; k++){
	inc	-2 (ix)
	jp	00140$
00142$:
;trkplay.c:368: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:369: static void upload(smp_t *s){
;	---------------------------------
; Function upload
; ---------------------------------
_upload:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-66
	add	iy, sp
	ld	sp, iy
	ld	-10 (ix), l
	ld	-9 (ix), h
;trkplay.c:370: uint8_t is16=(s->type&0x10)?1:0, lt=s->type&3, sh=s->shift, o16=s->out16, bps=o16?2:1;
	ld	a, -10 (ix)
	add	a, #0x12
	ld	-3 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-2 (ix), a
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	a, (hl)
	bit	4, a
	ld	c, #0x01
	jr	NZ, 00215$
	ld	c, #0x00
00215$:
	ld	-33 (ix), c
	and	a, #0x03
	ld	-63 (ix), a
	ld	a, -10 (ix)
	ld	iyl, a
	ld	a, -9 (ix)
	ld	iyh, a
	ld	a, 21 (iy)
	ld	-1 (ix), a
	ld	a, -10 (ix)
	ld	iyl, a
	ld	a, -9 (ix)
	ld	iyh, a
	ld	a, 22 (iy)
	ld	-4 (ix), a
	or	a, a
	ld	a, #0x02
	jr	NZ, 00217$
	ld	a, #0x01
00217$:
	ld	-62 (ix), a
;trkplay.c:371: uint32_t fin=s->len>>is16, ls=s->ls>>is16, ll=s->ll>>is16, cut, n, fout, i;
	ld	a, -10 (ix)
	add	a, #0x04
	ld	-24 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-23 (ix), a
	ld	e, -24 (ix)
	ld	d, -23 (ix)
	ld	hl, #58
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	b, -33 (ix)
	inc	b
	jr	00695$
00694$:
	srl	-5 (ix)
	rr	-6 (ix)
	rr	-7 (ix)
	rr	-8 (ix)
00695$:
	djnz	00694$
	ld	a, -10 (ix)
	ld	-12 (ix), a
	ld	a, -9 (ix)
	ld	-11 (ix), a
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	de, #0x0008
	add	hl, de
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	a, -33 (ix)
	inc	a
	jr	00697$
00696$:
	srl	d
	rr	e
	rr	b
	rr	c
00697$:
	dec	a
	jr	NZ, 00696$
	ld	-18 (ix), c
	ld	-17 (ix), b
	ld	-16 (ix), e
	ld	-15 (ix), d
	ld	c, -10 (ix)
	ld	b, -9 (ix)
	ld	hl, #12
	add	hl, bc
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	a, -33 (ix)
	inc	a
	jr	00699$
00698$:
	srl	d
	rr	e
	rr	b
	rr	c
00699$:
	dec	a
	jr	NZ, 00698$
	ld	-14 (ix), c
	ld	-13 (ix), b
	ld	-12 (ix), e
	ld	-11 (ix), d
;trkplay.c:373: if(fin==0) return;
	ld	a, -5 (ix)
	or	a, -6 (ix)
	or	a, -7 (ix)
	or	a, -8 (ix)
	jp	Z, 00212$
;trkplay.c:374: if(ll<=2) lt=0; if(lt && ls>=fin) lt=0; if(lt && ls+ll>fin) ll=fin-ls; if(lt==3) lt=2; /* FT2: both loop bits = ping-pong */
	ld	a, #0x02
	cp	a, -14 (ix)
	ld	a, #0x00
	sbc	a, -13 (ix)
	ld	a, #0x00
	sbc	a, -12 (ix)
	ld	a, #0x00
	sbc	a, -11 (ix)
	jr	C, 00104$
	ld	-63 (ix), #0x00
00104$:
	ld	a, -63 (ix)
	or	a, a
	jr	Z, 00106$
	ld	a, -18 (ix)
	sub	a, -8 (ix)
	ld	a, -17 (ix)
	sbc	a, -7 (ix)
	ld	a, -16 (ix)
	sbc	a, -6 (ix)
	ld	a, -15 (ix)
	sbc	a, -5 (ix)
	jr	C, 00106$
	ld	-63 (ix), #0x00
00106$:
	ld	a, -63 (ix)
	or	a, a
	jr	Z, 00109$
	ld	a, -18 (ix)
	add	a, -14 (ix)
	ld	-22 (ix), a
	ld	a, -17 (ix)
	adc	a, -13 (ix)
	ld	-21 (ix), a
	ld	a, -16 (ix)
	adc	a, -12 (ix)
	ld	-20 (ix), a
	ld	a, -15 (ix)
	adc	a, -11 (ix)
	ld	-19 (ix), a
	ld	a, -8 (ix)
	sub	a, -22 (ix)
	ld	a, -7 (ix)
	sbc	a, -21 (ix)
	ld	a, -6 (ix)
	sbc	a, -20 (ix)
	ld	a, -5 (ix)
	sbc	a, -19 (ix)
	jr	NC, 00109$
	ld	a, -8 (ix)
	sub	a, -18 (ix)
	ld	-14 (ix), a
	ld	a, -7 (ix)
	sbc	a, -17 (ix)
	ld	-13 (ix), a
	ld	a, -6 (ix)
	sbc	a, -16 (ix)
	ld	-12 (ix), a
	ld	a, -5 (ix)
	sbc	a, -15 (ix)
	ld	-11 (ix), a
00109$:
	ld	a, -63 (ix)
	sub	a, #0x03
	jr	NZ, 00112$
	ld	-63 (ix), #0x02
00112$:
;trkplay.c:375: cut= lt? ls+ll : fin;
	ld	a, -63 (ix)
	or	a, a
	jr	Z, 00218$
	ld	a, -18 (ix)
	add	a, -14 (ix)
	ld	-8 (ix), a
	ld	a, -17 (ix)
	adc	a, -13 (ix)
	ld	-7 (ix), a
	ld	a, -16 (ix)
	adc	a, -12 (ix)
	ld	-6 (ix), a
	ld	a, -15 (ix)
	adc	a, -11 (ix)
	ld	-5 (ix), a
00218$:
	ld	hl, #44
	add	hl, sp
	ex	de, hl
	ld	hl, #58
	add	hl, sp
	ld	bc, #4
	ldir
;trkplay.c:376: if(lt){ /* OPL4 loop addresses are 4-byte granular: place the sample so its loop start address is 4-byte aligned */
	ld	a, -63 (ix)
	or	a, a
	jp	Z, 00114$
;trkplay.c:377: uint32_t lb=((ls>>sh)<<o16); wraddr+=(uint32_t)((4-(uint8_t)((wraddr+lb)&3))&3); }
	ld	b, -1 (ix)
	ld	a, -18 (ix)
	ld	-8 (ix), a
	ld	a, -17 (ix)
	ld	-7 (ix), a
	ld	a, -16 (ix)
	ld	-6 (ix), a
	ld	a, -15 (ix)
	ld	-5 (ix), a
	inc	b
	jr	00703$
00702$:
	srl	-5 (ix)
	rr	-6 (ix)
	rr	-7 (ix)
	rr	-8 (ix)
00703$:
	djnz	00702$
	ld	a, -8 (ix)
	ld	b, -4 (ix)
	inc	b
	jr	00705$
00704$:
	add	a, a
00705$:
	djnz	00704$
	ld	-7 (ix), a
	ld	a, (_wraddr+0)
	ld	-5 (ix), a
	add	a, -7 (ix)
	ld	-5 (ix), a
	and	a, #0x03
	ld	c, a
	ld	a, #0x04
	sub	a, c
	ld	-5 (ix), a
	and	a, #0x03
	ld	-5 (ix), a
	ld	-8 (ix), a
	xor	a, a
	ld	-7 (ix), a
	ld	-6 (ix), a
	ld	-5 (ix), a
	ld	hl, #_wraddr
	ld	a, (hl)
	add	a, -8 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -7 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -6 (ix)
	ld	(hl), a
	jr	NC, 00706$
	inc	hl
	inc	(hl)
00706$:
00114$:
;trkplay.c:378: s->addr=wraddr;
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	de, #0x0018
	add	hl, de
	ld	a, (_wraddr)
	ld	(hl), a
	inc	hl
	ld	a, (_wraddr + 1)
	ld	(hl), a
	inc	hl
	ld	a, (_wraddr + 2)
	ld	(hl), a
	inc	hl
	ld	a, (_wraddr + 3)
	ld	(hl), a
;trkplay.c:379: if(wraddr+plan(s)>ramlim){ s->flags&=~F_OK; ld_rd+=s->len; return; }
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	call	_plan
	ld	-28 (ix), e
	ld	-27 (ix), d
	ld	-26 (ix), l
	ld	-25 (ix), h
	ld	a, (_wraddr+0)
	add	a, -28 (ix)
	ld	-8 (ix), a
	ld	a, (_wraddr+1)
	adc	a, -27 (ix)
	ld	-7 (ix), a
	ld	a, (_wraddr+2)
	adc	a, -26 (ix)
	ld	-6 (ix), a
	ld	a, (_wraddr+3)
	adc	a, -25 (ix)
	ld	-5 (ix), a
	ld	hl, #_ramlim
	ld	a, (hl)
	sub	a, -8 (ix)
	inc	hl
	ld	a, (hl)
	sbc	a, -7 (ix)
	inc	hl
	ld	a, (hl)
	sbc	a, -6 (ix)
	inc	hl
	ld	a, (hl)
	sbc	a, -5 (ix)
	jr	NC, 00116$
	ld	a, -10 (ix)
	add	a, #0x17
	ld	-3 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-2 (ix), a
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	a, (hl)
	and	a, #0xf7
	ld	-1 (ix), a
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	a, -1 (ix)
	ld	(hl), a
	ld	e, -24 (ix)
	ld	d, -23 (ix)
	ld	hl, #62
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	hl, #_ld_rd
	ld	a, (hl)
	add	a, -4 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -3 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -1 (ix)
	ld	(hl), a
	jp	00212$
00116$:
;trkplay.c:380: fseek_(s->foff);
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	inc	hl
	ld	c, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, c
	call	_fseek_
;trkplay.c:381: memaddr(wraddr);
	ld	de, (_wraddr)
	ld	hl, (_wraddr + 2)
	call	_memaddr
;trkplay.c:382: fout=0;
	xor	a, a
	ld	-8 (ix), a
	ld	-7 (ix), a
	ld	-6 (ix), a
	ld	-5 (ix), a
;trkplay.c:383: { uint32_t rem=cut<<is16; uint8_t a8=0; uint16_t a16=0;
	ld	b, -33 (ix)
	inc	b
	jr	00708$
00707$:
	sla	-22 (ix)
	rl	-21 (ix)
	rl	-20 (ix)
	rl	-19 (ix)
00708$:
	djnz	00707$
	ld	-66 (ix), #0x00
	xor	a, a
	ld	-65 (ix), a
	ld	-64 (ix), a
;trkplay.c:384: while(rem){ if(chk()){ memend(); return; }
	ld	a, -3 (ix)
	ld	-32 (ix), a
	ld	a, -2 (ix)
	ld	-31 (ix), a
00159$:
	ld	a, -19 (ix)
	or	a, -20 (ix)
	or	a, -21 (ix)
	or	a, -22 (ix)
	jp	Z, 00161$
	call	_chk
	or	a, a
	jr	Z, 00118$
	call	_memend
	jp	00212$
00118$:
;trkplay.c:385: uint16_t lim=(sh && !is16)?1024:2048; uint16_t c=rem>lim?lim:(uint16_t)rem; uint16_t nf;
	ld	a, -1 (ix)
	or	a, a
	jr	Z, 00220$
	ld	a, -33 (ix)
	or	a, a
	jr	NZ, 00220$
	ld	-3 (ix), #0x00
	ld	-2 (ix), #0x04
	jr	00221$
00220$:
	ld	-3 (ix), #0x00
	ld	-2 (ix), #0x08
00221$:
	ld	-26 (ix), #0x00
	ld	a, -2 (ix)
	ld	-25 (ix), a
	xor	a, a
	ld	-24 (ix), a
	ld	-23 (ix), a
	xor	a, a
	sub	a, -22 (ix)
	ld	a, -25 (ix)
	sbc	a, -21 (ix)
	ld	a, #0x00
	sbc	a, -20 (ix)
	ld	a, #0x00
	sbc	a, -19 (ix)
	jr	C, 00226$
	ld	a, -22 (ix)
	ld	-3 (ix), a
	ld	a, -21 (ix)
	ld	-2 (ix), a
00226$:
;trkplay.c:386: got=fread_(fbuf,c); if(!got) break; got&=is16?0xFFFE:0xFFFF; rem-=c;
	ld	e, -3 (ix)
	ld	d, -2 (ix)
	ld	hl, #0x7800
	call	_fread_
	ld	c, e
	ld	b, d
	ld	a, b
	or	a, c
	jp	Z, 00161$
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00227$
	ld	de, #0xfffe
	jr	00228$
00227$:
	ld	de, #0xffff
00228$:
	ld	a, c
	and	a, e
	ld	e, a
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	c, #0x00
	ld	d, c
	ld	a, -22 (ix)
	sub	a, l
	ld	-22 (ix), a
	ld	a, -21 (ix)
	sbc	a, h
	ld	-21 (ix), a
	ld	a, -20 (ix)
	sbc	a, c
	ld	-20 (ix), a
	ld	a, -19 (ix)
	sbc	a, d
	ld	-19 (ix), a
;trkplay.c:387: nf=got>>is16;
	ld	a, -33 (ix)
	ld	-30 (ix), e
	ld	-29 (ix), b
	inc	a
	jr	00710$
00709$:
	srl	-29 (ix)
	rr	-30 (ix)
00710$:
	dec	a
	jr	NZ, 00709$
;trkplay.c:388: if(s->type&SMP_RAW_U){ uint16_t ui; if(is16){ for(ui=1;ui<got;ui+=2) fbuf[ui]^=0x80; } else { for(ui=0;ui<got;ui++) fbuf[ui]^=0x80; } } else if(!(s->type&SMP_RAW_S)){ if(is16) delta16(fbuf,nf,&a16); else delta8(fbuf,nf,&a8); }
	ld	l, -32 (ix)
	ld	h, -31 (ix)
	ld	d, (hl)
	bit	6, d
	jr	Z, 00132$
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00262$
	ld	c, #0x01
	ld	d, #0x00
00189$:
	ld	a, c
	sub	a, e
	ld	a, d
	sbc	a, b
	jr	NC, 00133$
	ld	l, c
	ld	a, d
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	xor	a, #0x80
	ld	(hl), a
	ld	l, c
	ld	h, d
	inc	hl
	inc	hl
	ld	c, l
	ld	d, h
	jr	00189$
00262$:
	ld	c, #0x00
	ld	d, c
00192$:
	ld	a, c
	sub	a, e
	ld	a, d
	sbc	a, b
	jr	NC, 00133$
	ld	l, c
	ld	a, d
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	xor	a, #0x80
	ld	(hl), a
	inc	c
	jr	NZ, 00192$
	inc	d
	jr	00192$
00132$:
	bit	5, d
	jr	NZ, 00133$
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00127$
	ld	hl, #1
	add	hl, sp
	push	hl
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_delta16
	pop	af
	pop	af
	pop	af
	jr	00133$
00127$:
	ld	hl, #0
	add	hl, sp
	push	hl
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_delta8
	pop	af
	pop	af
	pop	af
00133$:
;trkplay.c:391: if(is16) for(i=0;i<nf;i++){ int16_t v=w[i]; w[i]=v-(v>>3); } /* HEAD: -1.2 dB headroom on 16-bit (no full-scale/-32768) */
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00136$
	ld	bc, #0x0000
00195$:
	ld	a, c
	sub	a, -30 (ix)
	ld	a, b
	sbc	a, -29 (ix)
	jr	NC, 00136$
	ld	l, c
	ld	h, b
	add	hl, hl
	ld	de, #0x7800
	add	hl, de
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	dec	hl
	ld	-3 (ix), e
	ld	-2 (ix), d
	ld	a, #0x03
00715$:
	sra	-2 (ix)
	rr	-3 (ix)
	dec	a
	jr	NZ, 00715$
	ld	a, e
	sub	a, -3 (ix)
	ld	e, a
	ld	a, d
	sbc	a, -2 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), a
	inc	bc
	jr	00195$
00136$:
;trkplay.c:392: if(fout==0){
	ld	a, -5 (ix)
	or	a, -6 (ix)
	or	a, -7 (ix)
	or	a, -8 (ix)
	jp	NZ, 00143$
;trkplay.c:398: { uint16_t n=nf<32?nf:32; /* FADE: 32-frame linear fade-in at sample start */
	ld	c, -30 (ix)
	ld	b, -29 (ix)
	ld	a, c
	sub	a, #0x20
	ld	a, b
	sbc	a, #0x00
	jr	C, 00230$
	ld	c, #0x20
00230$:
	ld	-28 (ix), c
	ld	-27 (ix), #0x00
;trkplay.c:399: if(is16) for(i=0;i<n;i++) w[i]=(int16_t)(((int32_t)w[i]*(int16_t)i)>>5);
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00274$
	ld	bc, #0x0000
00198$:
	ld	a, c
	sub	a, -28 (ix)
	ld	a, b
	sbc	a, -27 (ix)
	jp	NC, 00143$
	ld	l, c
	ld	h, b
	add	hl, hl
	ld	-3 (ix), l
	ld	a, h
	add	a, #0x78
	ld	-2 (ix), a
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	-26 (ix), e
	ld	a, d
	ld	-25 (ix), a
	rlca
	sbc	a, a
	ld	-24 (ix), a
	ld	-23 (ix), a
	ld	e, c
	ld	d, b
	ld	a, d
	rlca
	sbc	hl, hl
	push	bc
	push	hl
	push	de
	ld	e, -26 (ix)
	ld	d, -25 (ix)
	ld	l, -24 (ix)
	ld	h, -23 (ix)
	call	__mullong
	pop	af
	pop	af
	pop	bc
	ld	a, #0x05
00716$:
	sra	h
	rr	l
	rr	d
	rr	e
	dec	a
	jr	NZ, 00716$
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), d
	inc	bc
	jr	00198$
;trkplay.c:400: else for(i=0;i<n;i++) b[i]=(int8_t)(((int16_t)b[i]*(int16_t)i)>>5); }
00274$:
	ld	bc, #0x0000
00201$:
	ld	a, c
	sub	a, -28 (ix)
	ld	a, b
	sbc	a, -27 (ix)
	jr	NC, 00143$
	ld	hl, #0x7800
	add	hl, bc
	ld	a, (hl)
	ld	iyl, a
	rlca
	sbc	a, a
	ld	iyh, a
	ld	e, c
	ld	d, b
	push	hl
	push	bc
	push	iy
	pop	hl
	call	__mulint
	pop	bc
	pop	hl
	ld	a, #0x05
00718$:
	sra	d
	rr	e
	dec	a
	jr	NZ, 00718$
	ld	(hl), e
	inc	bc
	jr	00201$
00143$:
;trkplay.c:403: wb(); OREG=6;
	call	_wb
	ld	a, #0x06
	out	(_OREG), a
;trkplay.c:404: if(!sh){
	ld	a, -1 (ix)
	or	a, a
	jr	NZ, 00157$
;trkplay.c:405: if(!is16) out8(fbuf,nf); else if(o16) out16be(fbuf,nf); else out16hi(fbuf,nf);
	ld	a, -33 (ix)
	or	a, a
	jr	NZ, 00148$
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_out8
	pop	af
	pop	af
	jr	00149$
00148$:
	ld	a, -4 (ix)
	or	a, a
	jr	Z, 00145$
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_out16be
	pop	af
	pop	af
	jr	00149$
00145$:
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_out16hi
	pop	af
	pop	af
00149$:
;trkplay.c:406: fout+=nf;
	ld	a, -30 (ix)
	ld	c, -29 (ix)
	ld	de, #0x0000
	add	a, -8 (ix)
	ld	-8 (ix), a
	ld	a, c
	adc	a, -7 (ix)
	ld	-7 (ix), a
	ld	a, e
	adc	a, -6 (ix)
	ld	-6 (ix), a
	ld	a, d
	adc	a, -5 (ix)
	ld	-5 (ix), a
	jp	00158$
00157$:
;trkplay.c:409: if(!is16) expand8(fbuf,nf);
	ld	a, -33 (ix)
	or	a, a
	jr	NZ, 00280$
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_expand8
	pop	af
	pop	af
;trkplay.c:410: for(k=0;k<sh;k++){ halve16(fbuf,nf>>1); nf>>=1; }
00280$:
	ld	-2 (ix), #0x00
00204$:
	ld	a, -2 (ix)
	sub	a, -1 (ix)
	jr	NC, 00152$
	ld	a, -30 (ix)
	ld	-24 (ix), a
	ld	a, -29 (ix)
	ld	-23 (ix), a
	srl	-23 (ix)
	rr	-24 (ix)
	ld	l, -24 (ix)
	ld	h, -23 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_halve16
	pop	af
	pop	af
	ld	a, -24 (ix)
	ld	-30 (ix), a
	ld	a, -23 (ix)
	ld	-29 (ix), a
	inc	-2 (ix)
	jr	00204$
00152$:
;trkplay.c:411: if(o16) out16be(fbuf,nf); else out16hi(fbuf,nf);
	ld	a, -4 (ix)
	or	a, a
	jr	Z, 00154$
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_out16be
	pop	af
	pop	af
	jr	00155$
00154$:
	ld	l, -30 (ix)
	ld	h, -29 (ix)
	push	hl
	ld	hl, #0x7800
	push	hl
	call	_out16hi
	pop	af
	pop	af
00155$:
;trkplay.c:412: fout+=nf;
	ld	a, -30 (ix)
	ld	c, -29 (ix)
	ld	de, #0x0000
	add	a, -8 (ix)
	ld	-8 (ix), a
	ld	a, c
	adc	a, -7 (ix)
	ld	-7 (ix), a
	ld	a, e
	adc	a, -6 (ix)
	ld	-6 (ix), a
	ld	a, d
	adc	a, -5 (ix)
	ld	-5 (ix), a
00158$:
;trkplay.c:414: g_kb++;
	ld	bc, (_g_kb)
	inc	bc
	ld	(_g_kb), bc
	jp	00159$
00161$:
;trkplay.c:371: uint32_t fin=s->len>>is16, ls=s->ls>>is16, ll=s->ll>>is16, cut, n, fout, i;
	ld	a, -10 (ix)
	add	a, #0x04
	ld	-61 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-60 (ix), a
	ld	a, -10 (ix)
	add	a, #0x08
	ld	-59 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-58 (ix), a
	ld	a, -10 (ix)
	add	a, #0x0c
	ld	-57 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-56 (ix), a
;trkplay.c:377: uint32_t lb=((ls>>sh)<<o16); wraddr+=(uint32_t)((4-(uint8_t)((wraddr+lb)&3))&3); }
	ld	b, -1 (ix)
	ld	a, -18 (ix)
	ld	-55 (ix), a
	ld	a, -17 (ix)
	ld	-54 (ix), a
	ld	a, -16 (ix)
	ld	-53 (ix), a
	ld	a, -15 (ix)
	ld	-52 (ix), a
	inc	b
	jr	00720$
00719$:
	srl	-52 (ix)
	rr	-53 (ix)
	rr	-54 (ix)
	rr	-55 (ix)
00720$:
	djnz	00719$
;trkplay.c:378: s->addr=wraddr;
	ld	a, -10 (ix)
	add	a, #0x18
	ld	-51 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-50 (ix), a
;trkplay.c:379: if(wraddr+plan(s)>ramlim){ s->flags&=~F_OK; ld_rd+=s->len; return; }
	ld	a, -10 (ix)
	add	a, #0x17
	ld	-49 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-48 (ix), a
;trkplay.c:421: uint32_t w=wraddr+fout*bps;
	ld	a, -62 (ix)
	ld	-47 (ix), a
	xor	a, a
	ld	-46 (ix), a
	ld	-45 (ix), a
	ld	-44 (ix), a
;trkplay.c:417: if(lt==0){ uint32_t F=fout; for(i=0;i<16*bps;i++) wd(0); fout+=16; s->len=F; s->ls=0; s->ll=0; }
	ld	a, -63 (ix)
	or	a, a
	jp	NZ, 00173$
	ld	hl, #52
	add	hl, sp
	ex	de, hl
	ld	hl, #58
	add	hl, sp
	ld	bc, #4
	ldir
	ld	bc, #0x0000
	ld	d, b
	ld	e, c
00207$:
	ld	l, -62 (ix)
	ld	h, #0x00
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	a, h
	ld	-4 (ix), l
	ld	-3 (ix), a
	rlca
	sbc	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
	ld	a, c
	sub	a, -4 (ix)
	ld	a, b
	sbc	a, -3 (ix)
	ld	a, e
	sbc	a, -2 (ix)
	ld	a, d
	sbc	a, -1 (ix)
	jr	NC, 00162$
	push	bc
	push	de
	xor	a, a
	call	_wd
	pop	de
	pop	bc
	inc	c
	jr	NZ, 00207$
	inc	b
	jr	NZ, 00207$
	inc	de
	jr	00207$
00162$:
	ld	a, -8 (ix)
	add	a, #0x10
	ld	-8 (ix), a
	ld	a, -7 (ix)
	adc	a, #0x00
	ld	-7 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-6 (ix), a
	jr	NC, 00722$
	inc	-5 (ix)
00722$:
	ld	e, -61 (ix)
	ld	d, -60 (ix)
	ld	hl, #52
	add	hl, sp
	ld	bc, #0x0004
	ldir
	ld	l, -59 (ix)
	ld	h, -58 (ix)
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	ld	l, -57 (ix)
	ld	h, -56 (ix)
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	inc	hl
	ld	(hl), a
	jp	00174$
00173$:
;trkplay.c:418: else if(s->flags&F_PP){
	ld	l, -49 (ix)
	ld	h, -48 (ix)
	ld	a, (hl)
	rrca
	jp	NC, 00174$
;trkplay.c:420: uint32_t lso=ls>>sh, leo=(ls+ll)>>sh, hi=leo, lo=lso; /* mirror: frames leo-1 down to lso */
	ld	hl, #23
	add	hl, sp
	ex	de, hl
	ld	hl, #11
	add	hl, sp
	ld	bc, #4
	ldir
	ld	a, -18 (ix)
	add	a, -14 (ix)
	ld	c, a
	ld	a, -17 (ix)
	adc	a, -13 (ix)
	ld	b, a
	ld	a, -16 (ix)
	adc	a, -12 (ix)
	ld	e, a
	ld	a, -15 (ix)
	adc	a, -11 (ix)
	ld	d, a
	ld	a, -1 (ix)
	inc	a
	jr	00725$
00724$:
	srl	d
	rr	e
	rr	b
	rr	c
00725$:
	dec	a
	jr	NZ, 00724$
	ld	-14 (ix), c
	ld	-13 (ix), b
	ld	-12 (ix), e
	ld	-11 (ix), d
;trkplay.c:421: uint32_t w=wraddr+fout*bps;
	ld	hl, #27
	add	hl, sp
	ex	de, hl
	ld	hl, #19
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #0x0
	push	hl
	ld	l, -47 (ix)
	ld	h, #0x00
	push	hl
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	call	__mullong
	pop	af
	pop	af
	ld	c, l
	ld	b, h
	ld	a, (_wraddr+0)
	add	a, e
	ld	-4 (ix), a
	ld	a, (_wraddr+1)
	adc	a, d
	ld	-3 (ix), a
	ld	a, (_wraddr+2)
	adc	a, c
	ld	-2 (ix), a
	ld	a, (_wraddr+3)
	adc	a, b
	ld	-1 (ix), a
;trkplay.c:422: while(hi>lo){
	ld	a, -51 (ix)
	ld	-35 (ix), a
	ld	a, -50 (ix)
	ld	-34 (ix), a
	ld	a, -62 (ix)
	sub	a, #0x02
	ld	a, #0x01
	jr	Z, 00727$
	xor	a, a
00727$:
	ld	-33 (ix), a
00167$:
	ld	a, -43 (ix)
	sub	a, -14 (ix)
	ld	a, -42 (ix)
	sbc	a, -13 (ix)
	ld	a, -41 (ix)
	sbc	a, -12 (ix)
	ld	a, -40 (ix)
	sbc	a, -11 (ix)
	jp	NC, 00174$
;trkplay.c:423: uint16_t k=(uint16_t)((hi-lo)>(2048/2)?(2048/2):(hi-lo)); uint16_t q;
	ld	a, -14 (ix)
	sub	a, -43 (ix)
	ld	-18 (ix), a
	ld	a, -13 (ix)
	sbc	a, -42 (ix)
	ld	-17 (ix), a
	ld	a, -12 (ix)
	sbc	a, -41 (ix)
	ld	-16 (ix), a
	ld	a, -11 (ix)
	sbc	a, -40 (ix)
	ld	-15 (ix), a
	xor	a, a
	cp	a, -18 (ix)
	ld	a, #0x04
	sbc	a, -17 (ix)
	ld	a, #0x00
	sbc	a, -16 (ix)
	ld	a, #0x00
	sbc	a, -15 (ix)
	jr	NC, 00231$
	ld	-18 (ix), #0x00
	ld	-17 (ix), #0x04
	xor	a, a
	ld	-16 (ix), a
	ld	-15 (ix), a
00231$:
	ld	a, -18 (ix)
	ld	-32 (ix), a
	ld	a, -17 (ix)
	ld	-31 (ix), a
;trkplay.c:424: memaddr(s->addr+(hi-k)*bps); in8(fbuf,k*bps); chk();
	ld	e, -35 (ix)
	ld	d, -34 (ix)
	ld	hl, #36
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	a, -32 (ix)
	ld	-26 (ix), a
	ld	a, -31 (ix)
	ld	-25 (ix), a
	xor	a, a
	ld	-24 (ix), a
	ld	-23 (ix), a
	ld	a, -14 (ix)
	sub	a, -26 (ix)
	ld	-22 (ix), a
	ld	a, -13 (ix)
	sbc	a, -25 (ix)
	ld	-21 (ix), a
	ld	a, -12 (ix)
	sbc	a, -24 (ix)
	ld	-20 (ix), a
	ld	a, -11 (ix)
	sbc	a, -23 (ix)
	ld	-19 (ix), a
	ld	hl, #0x0
	push	hl
	ld	l, -39 (ix)
	ld	h, #0x00
	push	hl
	ld	e, -22 (ix)
	ld	d, -21 (ix)
	ld	l, -20 (ix)
	ld	h, -19 (ix)
	call	__mullong
	pop	af
	pop	af
	ld	-18 (ix), e
	ld	-17 (ix), d
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, -30 (ix)
	add	a, -18 (ix)
	ld	-14 (ix), a
	ld	a, -29 (ix)
	adc	a, -17 (ix)
	ld	-13 (ix), a
	ld	a, -28 (ix)
	adc	a, -16 (ix)
	ld	-12 (ix), a
	ld	a, -27 (ix)
	adc	a, -15 (ix)
	ld	-11 (ix), a
	ld	e, -14 (ix)
	ld	d, -13 (ix)
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	call	_memaddr
	ld	e, -62 (ix)
	xor	a, a
	ld	d, a
	ld	l, -32 (ix)
	ld	h, -31 (ix)
	call	__mulint
	push	de
	push	de
	ld	hl, #0x7800
	push	hl
	call	_in8
	pop	af
	pop	af
	call	_chk
;trkplay.c:425: memaddr(w);
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	call	_memaddr
	pop	de
;trkplay.c:426: for(q=k;q>0;q--){ if(bps==2){ wd(fbuf[2*q-2]); wd(fbuf[2*q-1]); } else wd(fbuf[q-1]); }
	ld	c, -32 (ix)
	ld	b, -31 (ix)
00210$:
	ld	a, b
	or	a, c
	jr	Z, 00166$
	ld	l, c
	ld	h, b
	ld	a, -33 (ix)
	or	a, a
	jr	Z, 00164$
	add	hl, hl
	ld	-12 (ix), l
	ld	-11 (ix), h
	dec	hl
	dec	hl
	ld	a, h
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	push	bc
	push	de
	call	_wd
	pop	de
	pop	bc
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	dec	hl
	ld	a, h
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	push	bc
	push	de
	call	_wd
	pop	de
	pop	bc
	jr	00211$
00164$:
	dec	hl
	ld	a, h
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	push	bc
	push	de
	call	_wd
	pop	de
	pop	bc
00211$:
	dec	bc
	jr	00210$
00166$:
;trkplay.c:427: w+=k*bps; fout+=k; hi-=k;
	ld	bc, #0x0000
	ld	a, e
	add	a, -4 (ix)
	ld	-4 (ix), a
	ld	a, d
	adc	a, -3 (ix)
	ld	-3 (ix), a
	ld	a, c
	adc	a, -2 (ix)
	ld	-2 (ix), a
	ld	a, b
	adc	a, -1 (ix)
	ld	-1 (ix), a
	ld	a, -26 (ix)
	add	a, -8 (ix)
	ld	-8 (ix), a
	ld	a, -25 (ix)
	adc	a, -7 (ix)
	ld	-7 (ix), a
	ld	a, #0x00
	adc	a, -6 (ix)
	ld	-6 (ix), a
	ld	a, #0x00
	adc	a, -5 (ix)
	ld	-5 (ix), a
	ld	hl, #52
	add	hl, sp
	ex	de, hl
	ld	hl, #44
	add	hl, sp
	ld	bc, #4
	ldir
	jp	00167$
00174$:
;trkplay.c:430: if(lt){ uint32_t LS=ls>>sh, LE=fout, LL=LE-LS;
	ld	a, -63 (ix)
	or	a, a
	jp	Z, 00185$
	ld	hl, #62
	add	hl, sp
	ex	de, hl
	ld	hl, #11
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #52
	add	hl, sp
	ex	de, hl
	ld	hl, #58
	add	hl, sp
	ld	bc, #4
	ldir
	ld	a, -8 (ix)
	sub	a, -4 (ix)
	ld	-18 (ix), a
	ld	a, -7 (ix)
	sbc	a, -3 (ix)
	ld	-17 (ix), a
	ld	a, -6 (ix)
	sbc	a, -2 (ix)
	ld	-16 (ix), a
	ld	a, -5 (ix)
	sbc	a, -1 (ix)
	ld	-15 (ix), a
;trkplay.c:431: s->len=LE; s->ls=LS; s->ll=LL;
	ld	e, -61 (ix)
	ld	d, -60 (ix)
	ld	hl, #58
	add	hl, sp
	ld	bc, #0x0004
	ldir
	ld	e, -59 (ix)
	ld	d, -58 (ix)
	ld	hl, #62
	add	hl, sp
	ld	bc, #0x0004
	ldir
	ld	e, -57 (ix)
	ld	d, -56 (ix)
	ld	hl, #48
	add	hl, sp
	ld	bc, #0x0004
	ldir
;trkplay.c:432: if(s->flags&F_LONG){ /* periodic extension of the loop after LE so any window start inside the loop sees continuous data */
	ld	l, -49 (ix)
	ld	h, -48 (ix)
	bit	5, (hl)
	jp	Z, 00185$
;trkplay.c:433: uint32_t ext=(LL<=65535UL)?(65535UL/LL)*LL:65536UL, src=LS, w=wraddr+fout*bps;
	ld	a, #0xff
	cp	a, -18 (ix)
	sbc	a, -17 (ix)
	ld	a, #0x00
	sbc	a, -16 (ix)
	ld	a, #0x00
	sbc	a, -15 (ix)
	jr	C, 00235$
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	push	hl
	ld	l, -18 (ix)
	ld	h, -17 (ix)
	push	hl
	ld	de, #0xffff
	ld	hl, #0x0000
	call	__divulong
	pop	af
	pop	af
	ld	-22 (ix), e
	ld	-21 (ix), d
	ld	-20 (ix), l
	ld	-19 (ix), h
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	push	hl
	ld	l, -18 (ix)
	ld	h, -17 (ix)
	push	hl
	ld	e, -22 (ix)
	ld	d, -21 (ix)
	ld	l, -20 (ix)
	ld	h, -19 (ix)
	call	__mullong
	pop	af
	pop	af
	ld	-18 (ix), e
	ld	-17 (ix), d
	ld	-16 (ix), l
	ld	-15 (ix), h
	jr	00236$
00235$:
	xor	a, a
	ld	-18 (ix), a
	ld	-17 (ix), a
	ld	-16 (ix), #0x01
	ld	-15 (ix), #0
00236$:
	ld	hl, #44
	add	hl, sp
	ex	de, hl
	ld	hl, #48
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #48
	add	hl, sp
	ex	de, hl
	ld	hl, #62
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #36
	add	hl, sp
	ex	de, hl
	ld	hl, #19
	add	hl, sp
	ld	bc, #4
	ldir
	ld	hl, #0x0
	push	hl
	ld	l, -47 (ix)
	ld	h, #0x00
	push	hl
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	call	__mullong
	pop	af
	pop	af
	ld	-34 (ix), e
	ld	-33 (ix), d
	ld	-32 (ix), l
	ld	-31 (ix), h
	ld	a, (_wraddr+0)
	add	a, -34 (ix)
	ld	-26 (ix), a
	ld	a, (_wraddr+1)
	adc	a, -33 (ix)
	ld	-25 (ix), a
	ld	a, (_wraddr+2)
	adc	a, -32 (ix)
	ld	-24 (ix), a
	ld	a, (_wraddr+3)
	adc	a, -31 (ix)
	ld	-23 (ix), a
;trkplay.c:434: while(ext){ uint16_t k=(uint16_t)(ext>1024?1024:ext), q, nb; if(LE-src<k) k=(uint16_t)(LE-src); nb=k*bps;
	ld	a, -51 (ix)
	ld	-32 (ix), a
	ld	a, -50 (ix)
	ld	-31 (ix), a
00179$:
	ld	a, -19 (ix)
	or	a, -20 (ix)
	or	a, -21 (ix)
	or	a, -22 (ix)
	jp	Z, 00185$
	xor	a, a
	cp	a, -22 (ix)
	ld	a, #0x04
	sbc	a, -21 (ix)
	ld	a, #0x00
	sbc	a, -20 (ix)
	ld	a, #0x00
	sbc	a, -19 (ix)
	jr	NC, 00237$
	ld	-36 (ix), #0x00
	ld	-35 (ix), #0x04
	xor	a, a
	ld	-34 (ix), a
	ld	-33 (ix), a
	jr	00238$
00237$:
	ld	hl, #30
	add	hl, sp
	ex	de, hl
	ld	hl, #44
	add	hl, sp
	ld	bc, #4
	ldir
00238$:
	ld	a, -36 (ix)
	ld	-38 (ix), a
	ld	a, -35 (ix)
	ld	-37 (ix), a
	ld	a, -14 (ix)
	sub	a, -18 (ix)
	ld	-42 (ix), a
	ld	a, -13 (ix)
	sbc	a, -17 (ix)
	ld	-41 (ix), a
	ld	a, -12 (ix)
	sbc	a, -16 (ix)
	ld	-40 (ix), a
	ld	a, -11 (ix)
	sbc	a, -15 (ix)
	ld	-39 (ix), a
	ld	a, -38 (ix)
	ld	-36 (ix), a
	ld	a, -37 (ix)
	ld	-35 (ix), a
	xor	a, a
	ld	-34 (ix), a
	ld	-33 (ix), a
	ld	a, -42 (ix)
	sub	a, -36 (ix)
	ld	a, -41 (ix)
	sbc	a, -35 (ix)
	ld	a, -40 (ix)
	sbc	a, -34 (ix)
	ld	a, -39 (ix)
	sbc	a, -33 (ix)
	jr	NC, 00176$
	ld	a, -14 (ix)
	ld	-36 (ix), a
	ld	a, -13 (ix)
	ld	-35 (ix), a
	ld	a, -18 (ix)
	ld	-34 (ix), a
	ld	a, -17 (ix)
	ld	-33 (ix), a
	ld	a, -36 (ix)
	sub	a, -34 (ix)
	ld	-38 (ix), a
	ld	a, -35 (ix)
	sbc	a, -33 (ix)
	ld	-37 (ix), a
00176$:
	ld	e, -62 (ix)
	xor	a, a
	ld	d, a
	ld	l, -38 (ix)
	ld	h, -37 (ix)
;trkplay.c:435: memaddr(s->addr+src*bps); in8(fbuf,nb); chk();
	call	__mulint
	push	de
	ld	e, -32 (ix)
	ld	d, -31 (ix)
	ld	hl, #32
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	hl, #0x0
	push	hl
	ld	l, -30 (ix)
	ld	h, #0x00
	push	hl
	ld	e, -18 (ix)
	ld	d, -17 (ix)
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	call	__mullong
	pop	af
	pop	af
	pop	bc
	ld	a, -36 (ix)
	add	a, e
	ld	e, a
	ld	a, -35 (ix)
	adc	a, d
	ld	d, a
	ld	a, -34 (ix)
	adc	a, l
	ld	l, a
	ld	a, -33 (ix)
	adc	a, h
	push	bc
	ld	h, a
	call	_memaddr
	pop	bc
	push	bc
	push	bc
	ld	hl, #0x7800
	push	hl
	call	_in8
	pop	af
	pop	af
	call	_chk
;trkplay.c:436: memaddr(w); out8(fbuf,nb);
	ld	e, -26 (ix)
	ld	d, -25 (ix)
	ld	l, -24 (ix)
	ld	h, -23 (ix)
	call	_memaddr
	pop	bc
	push	bc
	push	bc
	ld	hl, #0x7800
	push	hl
	call	_out8
	pop	af
	pop	af
	pop	bc
;trkplay.c:437: w+=nb; fout+=k; ext-=k; src+=k; if(src>=LE) src=LS; g_kb++; }
	ld	a, c
	ld	de, #0x0000
	add	a, -26 (ix)
	ld	-26 (ix), a
	ld	a, b
	adc	a, -25 (ix)
	ld	-25 (ix), a
	ld	a, e
	adc	a, -24 (ix)
	ld	-24 (ix), a
	ld	a, d
	adc	a, -23 (ix)
	ld	-23 (ix), a
	ld	c, -38 (ix)
	ld	b, -37 (ix)
	ld	de, #0x0000
	ld	a, -8 (ix)
	add	a, c
	ld	-8 (ix), a
	ld	a, -7 (ix)
	adc	a, b
	ld	-7 (ix), a
	ld	a, -6 (ix)
	adc	a, e
	ld	-6 (ix), a
	jr	NC, 00729$
	inc	-5 (ix)
00729$:
	ld	a, -22 (ix)
	sub	a, c
	ld	-22 (ix), a
	ld	a, -21 (ix)
	sbc	a, b
	ld	-21 (ix), a
	ld	a, -20 (ix)
	sbc	a, e
	ld	-20 (ix), a
	ld	a, -19 (ix)
	sbc	a, d
	ld	-19 (ix), a
	ld	a, -18 (ix)
	add	a, c
	ld	-18 (ix), a
	ld	a, -17 (ix)
	adc	a, b
	ld	-17 (ix), a
	ld	a, -16 (ix)
	adc	a, e
	ld	-16 (ix), a
	jr	NC, 00730$
	inc	-15 (ix)
00730$:
	ld	a, -18 (ix)
	sub	a, -14 (ix)
	ld	a, -17 (ix)
	sbc	a, -13 (ix)
	ld	a, -16 (ix)
	sbc	a, -12 (ix)
	ld	a, -15 (ix)
	sbc	a, -11 (ix)
	jr	C, 00178$
	ld	hl, #48
	add	hl, sp
	ex	de, hl
	ld	hl, #62
	add	hl, sp
	ld	bc, #4
	ldir
00178$:
	ld	bc, (_g_kb)
	inc	bc
	ld	(_g_kb), bc
	jp	00179$
00185$:
;trkplay.c:439: memend();
	call	_memend
;trkplay.c:440: wraddr+=fout*bps; if(wraddr&1) wraddr++;
	ld	c, -62 (ix)
	xor	a, a
	ld	e, a
	ld	d, a
	push	de
	ld	b, a
	push	bc
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	call	__mullong
	pop	af
	pop	af
	ld	c, l
	ld	b, h
	ld	hl, #_wraddr
	ld	a, (hl)
	add	a, e
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, d
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, c
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, b
	ld	(hl), a
	ld	hl, #_wraddr
	bit	0, (hl)
	jr	Z, 00187$
	ld	iy, #_wraddr
	inc	0 (iy)
	jr	NZ, 00732$
	inc	1 (iy)
	jr	NZ, 00732$
	inc	2 (iy)
	jr	NZ, 00732$
	inc	3 (iy)
00732$:
00187$:
;trkplay.c:441: s->flags|=F_OK;
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	de, #0x0017
	add	hl, de
	set	3, (hl)
	ld	a, (hl)
00212$:
;trkplay.c:442: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:498: static void scan(void){ uint16_t oi, p, r, lim; uint8_t c;
;	---------------------------------
; Function scan
; ---------------------------------
_scan:
	call	___sdcc_enter_ix
	ld	hl, #-26
	add	hl, sp
	ld	sp, hl
;trkplay.c:499: for(c=0;c<MAXCH;c++){ LASTI[c]=0; LASTO[c]=0; }
	ld	c, #0x00
00151$:
	ld	e, c
	ld	d, #0x78
	xor	a, a
	ld	(de), a
	ld	l, c
	ld	h, #0x00
	ld	de, #0x7820
	add	hl, de
	ld	(hl), #0x00
	inc	c
	ld	a, c
	sub	a, #0x20
	jr	C, 00151$
;trkplay.c:500: for(p=0;p<npat;p++) PLN[p]=0xFF;
	ld	bc, #0x0000
00154$:
	ld	hl, #_npat
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	jr	NC, 00102$
	ld	hl, #0x7900
	add	hl, bc
	ld	(hl), #0xff
	inc	bc
	jr	00154$
00102$:
;trkplay.c:501: OFSN=0; lim=g_fmt==1?songlen:npat;
	ld	hl, #0x787f
	ld	(hl), #0x00
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00171$
	ld	hl, (_songlen)
	jr	00172$
00171$:
	ld	hl, (_npat)
00172$:
	ex	(sp), hl
;trkplay.c:502: for(oi=0;oi<lim;oi++){ uint8_t *q; uint16_t left; p=g_fmt==1?order[oi]:oi; if(p>=npat || patseg[p]==0xFF) continue; left=patsize[p]; ld_rd=(uint32_t)oi<<8; chk(); pat_map((uint8_t)p); q=P2+patoff[p];
	xor	a, a
	ld	-10 (ix), a
	ld	-9 (ix), a
00168$:
	ld	a, -10 (ix)
	sub	a, -26 (ix)
	ld	a, -9 (ix)
	sbc	a, -25 (ix)
	jp	NC, 00169$
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00173$
	ld	l, -10 (ix)
	ld	a, -9 (ix)
	add	a, #0xc7
	ld	h, a
	ld	e, (hl)
	xor	a, a
	jr	00174$
00173$:
	ld	e, -10 (ix)
	ld	a, -9 (ix)
00174$:
	ld	-4 (ix), e
	ld	-3 (ix), a
	ld	hl, #_npat
	ld	a, -4 (ix)
	sub	a, (hl)
	ld	a, -3 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00149$
	ld	a, -4 (ix)
	ld	-2 (ix), a
	ld	a, -3 (ix)
	add	a, #0xc0
	ld	-1 (ix), a
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	inc	a
	jp	Z, 00149$
	ld	a, -4 (ix)
	ld	-2 (ix), a
	ld	a, -3 (ix)
	ld	-1 (ix), a
	sla	-2 (ix)
	rl	-1 (ix)
	ld	a, -2 (ix)
	ld	-6 (ix), a
	ld	a, -1 (ix)
	add	a, #0xc5
	ld	-5 (ix), a
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-8 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-7 (ix), a
	ld	a, -10 (ix)
	ld	-14 (ix), a
	ld	a, -9 (ix)
	ld	-13 (ix), a
	xor	a, a
	ld	-12 (ix), a
	ld	-11 (ix), a
	ld	a, -14 (ix)
	ld	(_ld_rd+1), a
	ld	a, -13 (ix)
	ld	(_ld_rd+2), a
	xor	a, a
	ld	(_ld_rd+3), a
	ld	(_ld_rd+0), a
	call	_chk
	ld	a, -4 (ix)
	call	_pat_map
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	de, #0xc100
	add	hl, de
	ld	a, (hl)
	inc	hl
	ld	c, (hl)
	ld	-6 (ix), a
	ld	a, c
	add	a, #0x80
	ld	-5 (ix), a
;trkplay.c:503: PLN[p]=0xFF;
	ld	a, -4 (ix)
	ld	-24 (ix), a
	ld	a, -3 (ix)
	add	a, #0x79
	ld	-23 (ix), a
	pop	de
	pop	hl
	push	hl
	push	de
	ld	(hl), #0xff
;trkplay.c:504: for(r=0;r<patrows[p] && left;r++) for(c=0;c<nch && left;c++){ uint8_t note=0, ins=0, vc=0, fx=0, par=0, b=*q++; left--;
	ld	a, -2 (ix)
	ld	-22 (ix), a
	ld	a, -1 (ix)
	add	a, #0xc3
	ld	-21 (ix), a
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
00165$:
	ld	l, -22 (ix)
	ld	h, -21 (ix)
	ld	a, (hl)
	ld	-2 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
	ld	a, -4 (ix)
	sub	a, -2 (ix)
	ld	a, -3 (ix)
	sbc	a, -1 (ix)
	jp	NC, 00149$
	ld	a, -7 (ix)
	or	a, -8 (ix)
	jp	Z, 00149$
	ld	-2 (ix), #0x00
00161$:
	ld	a, -2 (ix)
	ld	-12 (ix), a
	ld	-11 (ix), #0x00
	ld	hl, #_nch
	ld	a, -12 (ix)
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	jp	NC, 00166$
	ld	a, -7 (ix)
	or	a, -8 (ix)
	jp	Z, 00166$
	ld	-12 (ix), #0x00
	ld	-11 (ix), #0x00
	ld	-20 (ix), #0x00
	ld	-1 (ix), #0x00
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-13 (ix), a
	inc	-6 (ix)
	jr	NZ, 00468$
	inc	-5 (ix)
00468$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
;trkplay.c:505: if(b&0x80){ if(b&1){note=*q++;left--;} if(b&2){ins=*q++;left--;} if(b&4){vc=*q++;left--;} if(b&8){fx=*q++;left--;} if(b&16){par=*q++;left--;} }
	bit	7, -13 (ix)
	jp	Z, 00117$
	bit	0, -13 (ix)
	jr	Z, 00107$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-12 (ix), a
	inc	-6 (ix)
	jr	NZ, 00471$
	inc	-5 (ix)
00471$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
00107$:
	bit	1, -13 (ix)
	jr	Z, 00109$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-11 (ix), a
	inc	-6 (ix)
	jr	NZ, 00473$
	inc	-5 (ix)
00473$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
00109$:
	bit	2, -13 (ix)
	jr	Z, 00111$
	inc	-6 (ix)
	jr	NZ, 00475$
	inc	-5 (ix)
00475$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
00111$:
	bit	3, -13 (ix)
	jr	Z, 00113$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-20 (ix), a
	inc	-6 (ix)
	jr	NZ, 00477$
	inc	-5 (ix)
00477$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
00113$:
	bit	4, -13 (ix)
	jp	Z, 00118$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-1 (ix), a
	inc	-6 (ix)
	jr	NZ, 00479$
	inc	-5 (ix)
00479$:
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	dec	hl
	ld	-8 (ix), l
	ld	-7 (ix), h
	jr	00118$
00117$:
;trkplay.c:506: else { note=b; ins=*q; vc=q[1]; fx=q[2]; par=q[3]; q+=4; left-=4; }
	ld	a, -13 (ix)
	ld	-12 (ix), a
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-11 (ix), a
	ld	a, -6 (ix)
	ld	-14 (ix), a
	ld	a, -5 (ix)
	ld	-13 (ix), a
	ld	l, -14 (ix)
	ld	h, -13 (ix)
	inc	hl
	inc	hl
	ld	a, (hl)
	ld	-20 (ix), a
	ld	a, -6 (ix)
	ld	-14 (ix), a
	ld	a, -5 (ix)
	ld	-13 (ix), a
	ld	l, -14 (ix)
	ld	h, -13 (ix)
	inc	hl
	inc	hl
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
	ld	a, -6 (ix)
	add	a, #0x04
	ld	-6 (ix), a
	jr	NC, 00480$
	inc	-5 (ix)
00480$:
	ld	a, -8 (ix)
	ld	-14 (ix), a
	ld	a, -7 (ix)
	ld	-13 (ix), a
	ld	a, -14 (ix)
	add	a, #0xfc
	ld	-8 (ix), a
	ld	a, -13 (ix)
	adc	a, #0xff
	ld	-7 (ix), a
00118$:
;trkplay.c:507: if(c<MAXCH){ if(ins) LASTI[c]=ins; if(fx==9){ if(par) LASTO[c]=par; if(note>=1 && note<=96 && LASTI[c] && LASTI[c]<=ninst && LASTO[c]){ uint8_t ii=LASTI[c]-1, op=LASTO[c], k; for(k=0;k<OFSN;k++) if(OFSI[k*2]==ii && OFSI[k*2+1]==op){ if(OFSC[k]<255) OFSC[k]++; goto ofs_d; } if(OFSN<128){ OFSI[OFSN*2]=ii; OFSI[OFSN*2+1]=op; OFSC[OFSN]=1; OFSN++; } ofs_d:; } } }
	ld	a, -12 (ix)
	sub	a, #0x01
	ld	a, #0x00
	rla
	ld	-19 (ix), a
	ld	a, #0x60
	sub	a, -12 (ix)
	ld	a, #0x00
	rla
	ld	-18 (ix), a
	ld	a, -2 (ix)
	sub	a, #0x20
	jp	NC, 00141$
	ld	e, -2 (ix)
	ld	d, #0x78
	ld	a, -11 (ix)
	or	a, a
	jr	Z, 00120$
	ld	a, -11 (ix)
	ld	(de), a
00120$:
	ld	a, -20 (ix)
	sub	a, #0x09
	jp	NZ, 00141$
	ld	a, -2 (ix)
	add	a, #0x20
	ld	c, a
	ld	a, #0x00
	adc	a, #0x78
	ld	b, a
	ld	a, -1 (ix)
	or	a, a
	jr	Z, 00122$
	ld	a, -1 (ix)
	ld	(bc), a
00122$:
	bit	0, -19 (ix)
	jp	NZ, 00141$
	bit	0, -18 (ix)
	jp	NZ, 00141$
	ld	a, (de)
	ld	e, a
	or	a, a
	jp	Z, 00141$
	ld	-12 (ix), e
	ld	-11 (ix), #0x00
	ld	hl, #_ninst
	ld	a, (hl)
	sub	a, -12 (ix)
	inc	hl
	ld	a, (hl)
	sbc	a, -11 (ix)
	jp	C, 00141$
	ld	a, (bc)
	ld	c, a
	or	a, a
	jp	Z, 00141$
	ld	a, e
	dec	a
	ld	-17 (ix), a
	ld	-16 (ix), c
	ld	-15 (ix), #0x00
	ld	-1 (ix), #0x00
00157$:
	ld	a, (#0x787f)
	ld	-11 (ix), a
	ld	a, -1 (ix)
	sub	a, -11 (ix)
	jp	NC, 00128$
	ld	l, -1 (ix)
	ld	h, #0x00
	add	hl, hl
	ld	-14 (ix), l
	ld	-13 (ix), h
	ld	a, -14 (ix)
	ld	-12 (ix), a
	ld	a, -13 (ix)
	add	a, #0x7a
	ld	-11 (ix), a
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	a, (hl)
	ld	-11 (ix), a
	ld	a, -17 (ix)
	sub	a, -11 (ix)
	jr	NZ, 00158$
	ld	a, -14 (ix)
	add	a, #0x01
	ld	-12 (ix), a
	ld	a, -13 (ix)
	adc	a, #0x00
	ld	-11 (ix), a
	ld	a, -12 (ix)
	ld	-14 (ix), a
	ld	a, -11 (ix)
	add	a, #0x7a
	ld	-13 (ix), a
	ld	l, -14 (ix)
	ld	h, -13 (ix)
	ld	a, (hl)
	ld	-11 (ix), a
	ld	a, -16 (ix)
	sub	a, -11 (ix)
	jr	NZ, 00158$
	ld	a, -15 (ix)
	ld	-12 (ix), a
	ld	-11 (ix), #0x7b
	ld	l, a
	ld	h, #0x7b
	ld	a, (hl)
	cp	a, #0xff
	jp	NC, 00141$
	inc	a
	ld	-1 (ix), a
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	a, -1 (ix)
	ld	(hl), a
	jp	00141$
00158$:
	inc	-1 (ix)
	ld	a, -1 (ix)
	ld	-15 (ix), a
	jp	00157$
00128$:
	ld	a, -11 (ix)
	sub	a, #0x80
	jr	NC, 00141$
	ld	a, -11 (ix)
	ld	-12 (ix), a
	ld	-11 (ix), #0x00
	sla	-12 (ix)
	rl	-11 (ix)
	ld	a, -12 (ix)
	ld	-14 (ix), a
	ld	-13 (ix), #0x7a
	ld	l, a
	ld	h, #0x7a
	ld	a, -17 (ix)
	ld	(hl), a
	ld	a, (#0x787f)
	ld	-12 (ix), a
	ld	-11 (ix), #0x00
	sla	-12 (ix)
	rl	-11 (ix)
	ld	a, -12 (ix)
	add	a, #0x01
	ld	-14 (ix), a
	ld	a, -11 (ix)
	adc	a, #0x00
	ld	-13 (ix), a
	ld	a, -14 (ix)
	ld	-12 (ix), a
	ld	a, -13 (ix)
	add	a, #0x7a
	ld	-11 (ix), a
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	a, -16 (ix)
	ld	(hl), a
	ld	hl, #0x787f
	ld	c, (hl)
	ld	h, #0x7b
	ld	l, c
	ld	(hl), #0x01
	ld	a, (#0x787f)
	inc	a
	ld	(#0x787f),a
00141$:
;trkplay.c:508: if(fx==0x0B) hasB=1; if(note>=1 && note<=96) PLN[p]=(uint8_t)r;
	ld	a, -20 (ix)
	sub	a, #0x0b
	jr	NZ, 00143$
	ld	hl, #_hasB
	ld	(hl), #0x01
00143$:
	bit	0, -19 (ix)
	jr	NZ, 00162$
	bit	0, -18 (ix)
	jr	NZ, 00162$
	ld	a, -4 (ix)
	ld	-1 (ix), a
	pop	de
	pop	hl
	push	hl
	push	de
	ld	a, -1 (ix)
	ld	(hl), a
00162$:
;trkplay.c:504: for(r=0;r<patrows[p] && left;r++) for(c=0;c<nch && left;c++){ uint8_t note=0, ins=0, vc=0, fx=0, par=0, b=*q++; left--;
	inc	-2 (ix)
	jp	00161$
00166$:
	inc	-4 (ix)
	jp	NZ, 00165$
	inc	-3 (ix)
	jp	00165$
00149$:
;trkplay.c:502: for(oi=0;oi<lim;oi++){ uint8_t *q; uint16_t left; p=g_fmt==1?order[oi]:oi; if(p>=npat || patseg[p]==0xFF) continue; left=patsize[p]; ld_rd=(uint32_t)oi<<8; chk(); pat_map((uint8_t)p); q=P2+patoff[p];
	inc	-10 (ix)
	jp	NZ, 00168$
	inc	-9 (ix)
	jp	00168$
00169$:
;trkplay.c:510: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:512: static void vx_setup(void){ uint8_t c, np=0, v=0;
;	---------------------------------
; Function vx_setup
; ---------------------------------
_vx_setup:
	call	___sdcc_enter_ix
	dec	sp
;trkplay.c:513: nchp= nch>MAXCH? MAXCH:(uint8_t)nch;
	ld	hl, (_nch)
	ld	a, #0x20
	cp	a, l
	ld	a, #0x00
	sbc	a, h
	jr	NC, 00118$
	ld	a, #0x20
	jr	00119$
00118$:
	ld	a, (_nch)
00119$:
	ld	(_nchp+0), a
;trkplay.c:514: for(c=0;c<nchp;c++) if(g_fmt!=2 || CH_FM[c]==0xFF) np++;
	ld	c, #0x00
	ld	e, c
00111$:
	ld	a, e
	ld	hl, #_nchp
	sub	a, (hl)
	jr	NC, 00104$
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00101$
	ld	hl, #0xc981
	ld	d, #0x00
	add	hl, de
	ld	a, (hl)
	inc	a
	jr	NZ, 00112$
00101$:
	inc	c
00112$:
	inc	e
	jr	00111$
00104$:
;trkplay.c:516: for(c=0;c<nchp;c++){
	ld	a, #0x16
	sub	a, c
	ld	a, #0x00
	rla
	ld	-1 (ix), a
	ld	bc, #0x0
00114$:
	ld	a, b
	ld	hl, #_nchp
	sub	a, (hl)
	jr	NC, 00116$
;trkplay.c:517: if(g_fmt==2 && CH_FM[c]!=0xFF) CHV[c]=0x80|CH_FM[c];
	ld	a, b
	add	a, #0x80
	ld	e, a
	ld	a, #0x00
	adc	a, #0xc8
	ld	d, a
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00106$
	ld	a, b
	add	a, #0x81
	ld	l, a
	ld	a, #0x00
	adc	a, #0xc9
	ld	h, a
	ld	a, (hl)
	cp	a, #0xff
	jr	Z, 00106$
	set	7, a
	ld	(de), a
	jr	00115$
00106$:
;trkplay.c:518: else { CHV[c]= np>22 ? (v<22?v:23) : v; v++; }
	ld	a, -1 (ix)
	or	a, a
	jr	Z, 00120$
	ld	a,c
	cp	a,#0x16
	jr	C, 00121$
	ld	a, #0x17
	jr	00121$
00120$:
	ld	a, c
00121$:
	ld	(de), a
	inc	c
00115$:
;trkplay.c:516: for(c=0;c<nchp;c++){
	inc	b
	jr	00114$
00116$:
;trkplay.c:520: }
	inc	sp
	pop	ix
	ret
;trkplay.c:523: static void ld_bar(uint8_t p){ char *b=(char*)0xCAB0; uint8_t i, n;
;	---------------------------------
; Function ld_bar
; ---------------------------------
_ld_bar:
	ld	c, a
;trkplay.c:524: n=(uint8_t)((p*60u)/100); memcpy(b,"Loading [",9);
	ld	e, c
	ld	d, #0x00
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, hl
	push	bc
	ld	de, #0x0064
	call	__divuint
	pop	bc
	push	de
	push	bc
	ld	de, #0xcab0
	ld	hl, #___str_3
	ld	bc, #0x0009
	ldir
	pop	bc
	pop	de
;trkplay.c:525: for(i=0;i<60;i++) b[9+i]=i<n?'#':'.'; b[69]=']'; b[70]=' ';
	ld	b, #0x00
00102$:
	ld	a, b
	add	a, #0x09
	add	a, #0xb0
	ld	l, a
	ld	a, #0x00
	adc	a, #0xca
	ld	h, a
	ld	a, b
	sub	a, e
	jr	NC, 00106$
	ld	a, #0x23
	jr	00107$
00106$:
	ld	a, #0x2e
00107$:
	ld	(hl), a
	inc	b
	ld	a, b
	sub	a, #0x3c
	jr	C, 00102$
	ld	hl, #0xcaf5
	ld	(hl), #0x5d
	ld	l, #0xf6
	ld	(hl), #0x20
;trkplay.c:526: b[71]=p>=100?'1':' '; b[72]=p>=10?'0'+(p/10)%10:' '; b[73]='0'+p%10; b[74]='%'; b[75]=0;
	ld	a, c
	sub	a, #0x64
	jr	C, 00108$
	ld	a, #0x31
	jr	00109$
00108$:
	ld	a, #0x20
00109$:
	ld	(#0xcaf7),a
	ld	b, c
	ld	a, c
	sub	a, #0x0a
	jr	C, 00110$
	ld	a, b
	push	bc
	ld	l, #0x0a
	call	__divuchar
	ld	a, e
	ld	l, #0x0a
	call	__moduchar
	ld	a, e
	pop	bc
	add	a, #0x30
	jr	00111$
00110$:
	ld	a, #0x20
00111$:
	ld	(#0xcaf8),a
	ld	a, b
	ld	l, #0x0a
	call	__moduchar
	ld	a, e
	add	a, #0x30
	ld	hl, #0xcaf9
	ld	(hl), a
	ld	l, #0xfa
	ld	(hl), #0x25
	ld	l, #0xfb
	ld	(hl), #0x00
;trkplay.c:527: vram_str(23*80,b); }
	ld	de, #0xcab0
	ld	hl, #0x0730
	jp	_vram_str
___str_3:
	.ascii "Loading ["
	.db 0x00
;trkplay.c:528: void ld_show(void){ uint8_t q;
;	---------------------------------
; Function ld_show
; ---------------------------------
_ld_show::
;trkplay.c:529: if(ld_rd<ld_nx || ld_q>=ld_span) return;
	ld	hl, #_ld_nx
	ld	a, (_ld_rd+0)
	sub	a, (hl)
	inc	hl
	ld	a, (_ld_rd+1)
	sbc	a, (hl)
	inc	hl
	ld	a, (_ld_rd+2)
	sbc	a, (hl)
	inc	hl
	ld	a, (_ld_rd+3)
	sbc	a, (hl)
	ret	C
	ld	a, (_ld_q+0)
	ld	hl, #_ld_span
	sub	a, (hl)
;trkplay.c:530: while(ld_rd>=ld_nx && ld_q<ld_span){ ld_q++; ld_nx+=ld_st; }
	ret	NC
00105$:
	ld	hl, #_ld_nx
	ld	a, (_ld_rd+0)
	sub	a, (hl)
	inc	hl
	ld	a, (_ld_rd+1)
	sbc	a, (hl)
	inc	hl
	ld	a, (_ld_rd+2)
	sbc	a, (hl)
	inc	hl
	ld	a, (_ld_rd+3)
	sbc	a, (hl)
	jr	C, 00107$
	ld	a, (_ld_q+0)
	ld	hl, #_ld_span
	sub	a, (hl)
	jr	NC, 00107$
	ld	hl, #_ld_q
	inc	(hl)
	ld	hl, #_ld_st
	push	de
	ld	de, #_ld_nx
	ld	a, (de)
	add	a, (hl)
	inc	hl
	ld	(de), a
	inc	de
	ld	a, (de)
	adc	a, (hl)
	inc	hl
	ld	(de), a
	inc	de
	ld	a, (de)
	adc	a, (hl)
	inc	hl
	ld	(de), a
	inc	de
	ld	a, (de)
	adc	a, (hl)
	ld	(de), a
	pop	de
	jr	00105$
00107$:
;trkplay.c:531: q=ld_base; q+=ld_q; ld_pct=q; ld_bar(q); }
	ld	a, (_ld_base)
	ld	hl, #_ld_q
	add	a, (hl)
	ld	(_ld_pct+0), a
	jp	_ld_bar
;trkplay.c:534: static uint8_t mod_tag(uint8_t *t){
;	---------------------------------
; Function mod_tag
; ---------------------------------
_mod_tag:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
;trkplay.c:535: if((t[0]=='M'&&(t[1]=='.'||t[1]=='!'||t[1]=='&')&&t[2]=='K'&&(t[3]=='.'||t[3]=='!'))||
	ld	a,l
	ld	b,h
	ld	c, (hl)
	ld	l, a
	ld	h, b
	inc	hl
	ld	e, a
	ld	d, b
	ld	iyl, a
	ld	iyh, b
	inc	iy
	inc	iy
	inc	iy
	ld	b, (hl)
	inc	de
	inc	de
	ld	a, (de)
	ld	e, a
	ld	a, b
	sub	a, #0x2e
	ld	a, #0x01
	jr	Z, 00416$
	xor	a, a
00416$:
	ld	l, a
	ld	a, c
	sub	a, #0x4d
	jr	NZ, 00112$
	or	a, l
	jr	NZ, 00106$
	ld	a,b
	cp	a,#0x21
	jr	Z, 00106$
	sub	a, #0x26
	jr	NZ, 00112$
00106$:
	ld	a, e
	sub	a, #0x4b
	jr	NZ, 00112$
	ld	a, 0 (iy)
	cp	a, #0x2e
	jr	Z, 00101$
	sub	a, #0x21
	jr	Z, 00101$
00112$:
;trkplay.c:536: (t[0]=='N'&&t[1]=='.'&&t[2]=='T'&&t[3]=='.')||
	ld	a, e
	sub	a, #0x54
	ld	a, #0x01
	jr	Z, 00427$
	xor	a, a
00427$:
	ld	d, a
	ld	a, c
	sub	a, #0x4e
	jr	NZ, 00116$
	or	a, l
	jr	Z, 00116$
	ld	a, d
	or	a, a
	jr	Z, 00116$
	ld	a, 0 (iy)
	sub	a, #0x2e
	jr	Z, 00101$
00116$:
;trkplay.c:537: (t[0]=='F'&&t[1]=='L'&&t[2]=='T'&&t[3]=='4')) return 4;
	ld	a, c
	sub	a, #0x46
	ld	a, #0x01
	jr	Z, 00432$
	xor	a, a
00432$:
	ld	l, a
	ld	a, b
	sub	a, #0x4c
	ld	a, #0x01
	jr	Z, 00434$
	xor	a, a
00434$:
	ld	-2 (ix), a
	ld	a, l
	or	a, a
	jr	Z, 00102$
	ld	a, -2 (ix)
	or	a, a
	jr	Z, 00102$
	ld	a, d
	or	a, a
	jr	Z, 00102$
	ld	a, 0 (iy)
	sub	a, #0x34
	jr	NZ, 00102$
00101$:
	ld	a, #0x04
	jp	00152$
00102$:
;trkplay.c:538: if((t[0]=='O'&&t[1]=='C'&&t[2]=='T'&&t[3]=='A')||
	ld	a, b
	sub	a, #0x43
	ld	a, #0x01
	jr	Z, 00438$
	xor	a, a
00438$:
	ld	h, a
	ld	a, c
	sub	a, #0x4f
	jr	NZ, 00125$
	or	a, h
	jr	Z, 00125$
	ld	a, d
	or	a, a
	jr	Z, 00125$
	ld	a, 0 (iy)
	sub	a, #0x41
	jr	Z, 00117$
00125$:
;trkplay.c:539: (t[0]=='C'&&t[1]=='D'&&t[2]=='8'&&t[3]=='1')||
	ld	a, b
	sub	a, #0x44
	ld	a, #0x01
	jr	Z, 00443$
	xor	a, a
00443$:
	ld	-1 (ix), a
	ld	a, c
	sub	a, #0x43
	jr	NZ, 00129$
	ld	a, -1 (ix)
	or	a, a
	jr	Z, 00129$
	ld	a, e
	sub	a, #0x38
	jr	NZ, 00129$
	ld	a, 0 (iy)
	sub	a, #0x31
	jr	Z, 00117$
00129$:
;trkplay.c:540: (t[0]=='F'&&t[1]=='L'&&t[2]=='T'&&t[3]=='8')) return 8;
	ld	a, l
	or	a, a
	jr	Z, 00118$
	ld	a, -2 (ix)
	or	a, a
	jr	Z, 00118$
	ld	a, d
	or	a, a
	jr	Z, 00118$
	ld	a, 0 (iy)
	sub	a, #0x38
	jr	NZ, 00118$
00117$:
	ld	a, #0x08
	jr	00152$
00118$:
;trkplay.c:541: if(t[0]=='T'&&t[1]=='D'&&t[2]=='Z'&&t[3]>='1'&&t[3]<='3') return t[3]-'0';
	ld	a, c
	sub	a, #0x54
	jr	NZ, 00131$
	ld	a, -1 (ix)
	or	a, a
	jr	Z, 00131$
	ld	a, e
	sub	a, #0x5a
	jr	NZ, 00131$
	ld	a, 0 (iy)
	cp	a, #0x31
	jr	C, 00131$
	cp	a, #0x34
	jr	NC, 00131$
	add	a, #0xd0
	jr	00152$
00131$:
;trkplay.c:542: if(t[1]=='C'&&t[2]=='H'&&t[3]=='N'&&t[0]>='1'&&t[0]<='9') return t[0]-'0';
	ld	a, c
	sub	a, #0x31
	ld	a, #0x00
	rla
	ld	d, a
	ld	a, c
	add	a, #0xd0
	ld	l, a
	ld	a, h
	or	a, a
	jr	Z, 00137$
	ld	a, e
	sub	a, #0x48
	jr	NZ, 00137$
	ld	a, 0 (iy)
	sub	a, #0x4e
	jr	NZ, 00137$
	bit	0, d
	jr	NZ, 00137$
	ld	a, #0x39
	sub	a, c
	jr	C, 00137$
	ld	a, l
	jr	00152$
00137$:
;trkplay.c:543: if(t[2]=='C'&&t[3]=='H'&&t[0]>='1'&&t[0]<='3'&&t[1]>='0'&&t[1]<='9'){
	ld	a, e
	sub	a, #0x43
	jr	NZ, 00146$
	ld	a, 0 (iy)
	sub	a, #0x48
	jr	NZ, 00146$
	bit	0, d
	jr	NZ, 00146$
	ld	a, #0x33
	sub	a, c
	jr	C, 00146$
	ld	a, b
	sub	a, #0x30
	jr	C, 00146$
	ld	a, #0x39
	sub	a, b
	jr	C, 00146$
;trkplay.c:544: uint8_t n=(t[0]-'0')*10+(t[1]-'0'); if(n>=10&&n<=32) return n; }
	ld	e, l
	add	hl, hl
	add	hl, hl
	add	hl, de
	add	hl, hl
	ld	a, b
	add	a, #0xd0
	add	a, l
	cp	a, #0x21
	jr	C, 00152$
00146$:
;trkplay.c:545: return 0;
	xor	a, a
00152$:
;trkplay.c:546: }
	pop	bc
	pop	ix
	ret
_mod_per:
	.dw #0x06b0
	.dw #0x0650
	.dw #0x05f5
	.dw #0x05a0
	.dw #0x054d
	.dw #0x0501
	.dw #0x04b9
	.dw #0x0475
	.dw #0x0435
	.dw #0x03f9
	.dw #0x03c1
	.dw #0x038b
;trkplay.c:547: static uint8_t mod_note(uint16_t p){
;	---------------------------------
; Function mod_note
; ---------------------------------
_mod_note:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	af
	dec	sp
	ld	-2 (ix), l
	ld	-1 (ix), h
;trkplay.c:548: uint8_t oct=2, best=0, i; uint16_t bd=0xFFFF;
	ld	c, #0x00
	ld	hl, #0xffff
	ex	(sp), hl
;trkplay.c:549: if(!p) return 0;
	ld	a, -1 (ix)
	or	a, -2 (ix)
	jr	NZ, 00125$
	xor	a, a
	jp	00116$
;trkplay.c:550: while(p<882 && oct<7){ p<<=1; oct++; }
00125$:
	ld	d, #0x02
00104$:
	ld	a, -2 (ix)
	ld	e, -1 (ix)
	sub	a, #0x72
	ld	a, e
	sbc	a, #0x03
	jr	NC, 00128$
	ld	a, d
	sub	a, #0x07
	jr	NC, 00128$
	sla	-2 (ix)
	rl	-1 (ix)
	inc	d
	jr	00104$
;trkplay.c:551: while(p>1762 && oct>0){ p>>=1; oct--; }
00128$:
00108$:
	ld	b, -2 (ix)
	ld	e, -1 (ix)
	ld	a, #0xe2
	cp	a, b
	ld	a, #0x06
	sbc	a, e
	jr	NC, 00135$
	ld	a, d
	or	a, a
	jr	Z, 00135$
	srl	-1 (ix)
	rr	-2 (ix)
	dec	d
	jr	00108$
00135$:
	ld	-3 (ix), d
;trkplay.c:552: for(i=0;i<12;i++){ uint16_t d=p>mod_per[i]?p-mod_per[i]:mod_per[i]-p; if(d<bd){ bd=d; best=i; } }
	ld	b, #0x00
00114$:
	ld	l, b
	xor	a, a
	ld	h, a
	add	hl, hl
	ld	de, #_mod_per
	add	hl, de
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	a, e
	sub	a, -2 (ix)
	ld	a, d
	sbc	a, -1 (ix)
	jr	NC, 00118$
	ld	a, -2 (ix)
	sub	a, e
	ld	e, a
	ld	a, -1 (ix)
	sbc	a, d
	jr	00119$
00118$:
	ld	a, e
	sub	a, -2 (ix)
	ld	e, a
	ld	a, d
	sbc	a, -1 (ix)
00119$:
	ld	d, a
	ld	a, e
	sub	a, -5 (ix)
	ld	a, d
	sbc	a, -4 (ix)
	jr	NC, 00115$
	inc	sp
	inc	sp
	push	de
	ld	c, b
00115$:
	inc	b
	ld	a, b
	sub	a, #0x0c
	jr	C, 00114$
;trkplay.c:553: { uint8_t n=1+oct*12+best; return n>96?96:n; }
	ld	a, -3 (ix)
	ld	e, a
	add	a, a
	add	a, e
	add	a, a
	add	a, a
	inc	a
	add	a, c
	cp	a, #0x61
	jr	C, 00120$
	ld	a, #0x60
00120$:
00116$:
;trkplay.c:554: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:555: static uint8_t load_xm(void){
;	---------------------------------
; Function load_xm
; ---------------------------------
_load_xm:
	call	___sdcc_enter_ix
	push	af
	push	af
;trkplay.c:557: for(k=0;k<20;k++){ char ch=fbuf[17+k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
	ld	c, #0x00
00122$:
	ld	a, c
	add	a, #0x11
	ld	b, a
	ld	h, #0x78
	ld	l, b
	ld	e, (hl)
	ld	l, c
	ld	h, #0xc9
	ld	a, e
	sub	a, #0x20
	jr	C, 00131$
	ld	a, #0x7e
	sub	a, e
	jr	NC, 00128$
00131$:
	ld	e, #0x20
00128$:
	ld	(hl), e
	inc	c
	ld	a, c
	sub	a, #0x14
	jr	C, 00122$
	ld	hl, #0xc914
	ld	(hl), #0x00
;trkplay.c:558: songlen=rd16(fbuf+64); restart=rd16(fbuf+66); nch=rd16(fbuf+68); npat=rd16(fbuf+70); ninst=rd16(fbuf+72); flags=rd16(fbuf+74); g_amiga=!(flags&1); tempo=rd16(fbuf+76); bpm0=rd16(fbuf+78);
	ld	hl, #0x7840
	call	_rd16
	ld	(_songlen), de
	ld	hl, #0x7842
	call	_rd16
	ld	(_restart), de
	ld	hl, #0x7844
	call	_rd16
	ld	(_nch), de
	ld	hl, #0x7846
	call	_rd16
	ld	(_npat), de
	ld	hl, #0x7848
	call	_rd16
	ld	(_ninst), de
	ld	hl, #0x784a
	call	_rd16
	ld	(_flags), de
	ld	a, (_flags+0)
	and	a, #0x01
	sub	a, #0x01
	ld	a, #0x00
	rla
	ld	(_g_amiga+0), a
	ld	hl, #0x784c
	call	_rd16
	ld	(_tempo), de
	ld	hl, #0x784e
	call	_rd16
	ld	(_bpm0), de
;trkplay.c:559: if(ninst>128) ninst=128; if(npat>256) npat=256; if(songlen>256) songlen=256;
	ld	hl, (_ninst)
	ld	a, #0x80
	cp	a, l
	ld	a, #0x00
	sbc	a, h
	jr	NC, 00103$
	ld	hl, #0x0080
	ld	(_ninst), hl
00103$:
	ld	hl, (_npat)
	xor	a, a
	cp	a, l
	ld	a, #0x01
	sbc	a, h
	jr	NC, 00105$
	ld	hl, #0x0100
	ld	(_npat), hl
00105$:
	ld	hl, (_songlen)
	xor	a, a
	cp	a, l
	ld	a, #0x01
	sbc	a, h
	jr	NC, 00140$
	ld	hl, #0x0100
	ld	(_songlen), hl
;trkplay.c:560: for(q=0;q<256;q++) order[q]=fbuf[80+q];
00140$:
	ld	bc, #0x0000
00124$:
	ld	hl, #0xc700
	add	hl, bc
	ld	a, c
	ld	d, b
	add	a, #0x50
	ld	e, a
	jr	NC, 00227$
	inc	d
00227$:
	ld	a, d
	add	a, #0x78
	ld	d, a
	ld	a, (de)
	ld	(hl), a
	inc	bc
	ld	a, b
	sub	a, #0x01
	jr	C, 00124$
;trkplay.c:561: fpos=60+rd32(fbuf+60); fseek_(fpos);
	ld	hl, #0x783c
	call	_rd32
	ld	c, l
	ld	b, h
	ld	a, e
	ld	hl, #_fpos
	add	a, #0x3c
	ld	(hl), a
	inc	hl
	ld	a, d
	adc	a, #0x00
	ld	(hl), a
	inc	hl
	ld	a, c
	adc	a, #0x00
	ld	(hl), a
	inc	hl
	ld	a, b
	adc	a, #0x00
	ld	(hl), a
	ld	de, (_fpos)
	ld	hl, (_fpos + 2)
	call	_fseek_
;trkplay.c:562: ld_phase(0,100,ld_tot); ps("Loading patterns...\r\n");
	xor	a, a
	ld	(_ld_base+0), a
	ld	hl, #_ld_span
	ld	(hl), #0x64
	xor	a, a
	ld	(_ld_rd+0), a
	ld	(_ld_rd+1), a
	ld	(_ld_rd+2), a
	ld	(_ld_rd+3), a
	ld	hl, #0x0000
	push	hl
	ld	l, #0x64
	push	hl
	ld	de, (_ld_tot)
	ld	hl, (_ld_tot + 2)
	call	__divulong
	pop	af
	pop	af
	ld	(_ld_st), de
	ld	(_ld_st + 2), hl
	ld	a, (_ld_st+3)
	ld	iy, #_ld_st
	or	a, 2 (iy)
	or	a, 1 (iy)
	or	a, 0 (iy)
	jr	NZ, 00110$
	ld	0 (iy), #0x01
	xor	a, a
	ld	(_ld_st+1), a
	ld	(_ld_st+2), a
	ld	(_ld_st+3), a
00110$:
	ld	de, #_ld_nx
	ld	hl, #_ld_st
	ld	bc, #4
	ldir
	xor	a, a
	ld	(_ld_q+0), a
	ld	hl, #_ld_pct
	ld	(hl), #0xff
	call	_ld_show
	ld	a, (_ld_pct+0)
	inc	a
	jr	NZ, 00114$
	ld	a, (_ld_base+0)
	ld	(_ld_pct+0), a
	ld	a, (_ld_base)
	call	_ld_bar
00114$:
	ld	hl, #___str_4
	call	_ps
;trkplay.c:563: if(!load_patterns()) return 0;
	call	_load_patterns
	or	a,a
	jr	Z, 00126$
;trkplay.c:564: if(!pat_trim()) return 0;
	call	_pat_trim
	or	a,a
	jr	Z, 00126$
;trkplay.c:565: { R.a=1; R.b=fh; R.de=0; R.hl=0; bdos(0x4A,&R); fpos=((uint32_t)R.de<<16)|R.hl; }
	ld	bc, #_R+0
	ld	a, #0x01
	ld	(bc), a
	ld	hl, #(_R + 1)
	ld	a, (_fh)
	ld	(hl), a
	ld	hl, #0x0000
	ld	((_R + 2)), hl
	ld	((_R + 4)), hl
	push	bc
	ld	l, #0x4a
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	hl, (#(_R + 2) + 0)
	ld	-2 (ix), l
	ld	-1 (ix), h
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	hl, (#(_R + 4) + 0)
	ld	(_fpos), hl
	ld	a, -2 (ix)
	ld	(_fpos+2), a
	ld	a, -1 (ix)
	ld	(_fpos+3), a
;trkplay.c:566: ps("Loading instruments...\r\n");
	ld	hl, #___str_5
	call	_ps
;trkplay.c:567: if(!load_instruments()) return 0;
	call	_load_instruments
	or	a,a
	jr	Z, 00126$
;trkplay.c:568: return 1;
	ld	a, #0x01
00126$:
;trkplay.c:569: }
	ld	sp, ix
	pop	ix
	ret
___str_4:
	.ascii "Loading patterns..."
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_5:
	.ascii "Loading instruments..."
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:570: static uint8_t load_mod(uint8_t mnch){
;	---------------------------------
; Function load_mod
; ---------------------------------
_load_mod:
	call	___sdcc_enter_ix
	ld	hl, #-31
	add	hl, sp
	ld	sp, hl
	ld	-9 (ix), a
;trkplay.c:572: fseek_(0); fread_(fbuf,1084);
	ld	de, #0x0000
	ld	h, d
	ld	l, e
	call	_fseek_
	ld	de, #0x043c
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:573: for(k=0;k<20;k++){ char ch=fbuf[k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
	ld	b, #0x00
00167$:
	ld	c, b
	ld	h, #0x78
	ld	l, c
	ld	e, (hl)
	ld	l, b
	ld	h, #0xc9
	ld	a, e
	sub	a, #0x20
	jr	C, 00195$
	ld	a, #0x7e
	sub	a, e
	jr	NC, 00192$
00195$:
	ld	e, #0x20
00192$:
	ld	(hl), e
	inc	b
	ld	a, b
	sub	a, #0x14
	jr	C, 00167$
	ld	hl, #0xc914
	ld	(hl), #0x00
;trkplay.c:574: songlen=fbuf[950]; if(!songlen||songlen>128) songlen=128;
	ld	a, (#0x7bb6)
	ld	(_songlen+0), a
	xor	a, a
	ld	(_songlen+1), a
	ld	a, (_songlen+1)
	ld	hl, #_songlen
	or	a, (hl)
	jr	Z, 00102$
	ld	hl, (_songlen)
	ld	a, #0x80
	cp	a, l
	ld	a, #0x00
	sbc	a, h
	jr	NC, 00103$
00102$:
	ld	hl, #0x0080
	ld	(_songlen), hl
00103$:
;trkplay.c:575: restart=fbuf[951]; if(restart>=songlen) restart=0;
	ld	a, (#0x7bb7)
	ld	(_restart+0), a
	xor	a, a
	ld	(_restart+1), a
	ld	hl, #_songlen
	ld	a, (_restart+0)
	sub	a, (hl)
	inc	hl
	ld	a, (_restart+1)
	sbc	a, (hl)
	jr	C, 00106$
	ld	hl, #0x0000
	ld	(_restart), hl
00106$:
;trkplay.c:576: nch=mnch; ninst=31; flags=0; g_amiga=1; tempo=6; bpm0=125;
	ld	a, -9 (ix)
	ld	(_nch+0), a
	xor	a, a
	ld	(_nch+1), a
	ld	hl, #0x001f
	ld	(_ninst), hl
	ld	l, h
	ld	(_flags), hl
	ld	a, #0x01
	ld	(#_g_amiga), a
	ld	l, #0x06
	ld	(_tempo), hl
	ld	l, #0x7d
	ld	(_bpm0), hl
;trkplay.c:577: npat=0;
	ld	l, h
	ld	(_npat), hl
;trkplay.c:578: for(i=0;i<128;i++){ order[i]=fbuf[952+i]; if(order[i]>=npat) npat=order[i]+1; }
	ld	bc, #0x0000
00169$:
	ld	hl, #0xc700
	add	hl, bc
	ex	de, hl
	ld	l, c
	ld	h, b
	push	de
	ld	de, #0x03b8
	add	hl, de
	pop	de
	ld	a, h
	add	a, #0x78
	ld	h, a
	ld	a, (hl)
	ld	(de), a
	ld	-2 (ix), a
	ld	-1 (ix), #0x00
	ld	hl, #_npat
	ld	a, -2 (ix)
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	jr	C, 00170$
	ld	a, (de)
	ld	h, #0x00
	ld	l, a
	inc	hl
	ld	(_npat), hl
00170$:
	inc	bc
	ld	e, c
	ld	d, b
	ld	a, e
	sub	a, #0x80
	ld	a, d
	sbc	a, #0x00
	jr	C, 00169$
;trkplay.c:579: for(i=128;i<256;i++) order[i]=0;
	ld	bc, #0x0080
00171$:
	ld	hl, #0xc700
	add	hl, bc
	ld	(hl), #0x00
	inc	bc
	ld	a, b
	sub	a, #0x01
	jr	C, 00171$
;trkplay.c:580: if(npat>256) npat=256;
	ld	hl, (_npat)
	xor	a, a
	cp	a, l
	ld	a, #0x01
	sbc	a, h
	jr	NC, 00117$
	ld	hl, #0x0100
	ld	(_npat), hl
;trkplay.c:581: ld_phase(0,100,ld_tot);
00117$:
	xor	a, a
	ld	(_ld_base+0), a
	ld	hl, #_ld_span
	ld	(hl), #0x64
	xor	a, a
	ld	(_ld_rd+0), a
	ld	(_ld_rd+1), a
	ld	(_ld_rd+2), a
	ld	(_ld_rd+3), a
	ld	hl, #0x0000
	push	hl
	ld	l, #0x64
	push	hl
	ld	de, (_ld_tot)
	ld	hl, (_ld_tot + 2)
	call	__divulong
	pop	af
	pop	af
	ld	(_ld_st), de
	ld	(_ld_st + 2), hl
	ld	a, (_ld_st+3)
	ld	iy, #_ld_st
	or	a, 2 (iy)
	or	a, 1 (iy)
	or	a, 0 (iy)
	jr	NZ, 00114$
	ld	0 (iy), #0x01
	xor	a, a
	ld	(_ld_st+1), a
	ld	(_ld_st+2), a
	ld	(_ld_st+3), a
00114$:
	ld	de, #_ld_nx
	ld	hl, #_ld_st
	ld	bc, #4
	ldir
	xor	a, a
	ld	(_ld_q+0), a
	ld	hl, #_ld_pct
	ld	(hl), #0xff
	call	_ld_show
	ld	a, (_ld_pct+0)
	inc	a
	jr	NZ, 00118$
	ld	a, (_ld_base+0)
	ld	(_ld_pct+0), a
	ld	a, (_ld_base)
	call	_ld_bar
00118$:
;trkplay.c:582: ps("Loading instruments...\r\n");
	ld	hl, #___str_6
	call	_ps
;trkplay.c:583: d=1084UL+(uint32_t)npat*(uint32_t)nch*256UL;
	ld	de, (_npat)
	xor	a, a
	ld	h, a
	ld	iy, (_nch)
	ld	bc, #0x0000
	push	bc
	push	iy
	ld	l, a
	call	__mullong
	pop	af
	pop	af
	ld	-7 (ix), #0x3c
	ld	a, e
	add	a, #0x04
	ld	-6 (ix), a
	ld	a, d
	adc	a, #0x00
	ld	-5 (ix), a
	ld	a, l
	adc	a, #0x00
	ld	-4 (ix), a
;trkplay.c:584: for(i=0;i<31;i++){
	xor	a, a
	ld	-11 (ix), a
	ld	-10 (ix), a
	xor	a, a
	ld	-3 (ix), a
	ld	-2 (ix), a
00181$:
;trkplay.c:585: inst_t *I; smp_t *s; uint8_t *sh=fbuf+20+i*30; uint32_t sl, ls, ll; int8_t ft;
	ld	c, -3 (ix)
	ld	b, -2 (ix)
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	de, #0x7814
	add	hl, de
	ld	-21 (ix), l
	ld	-20 (ix), h
;trkplay.c:586: if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(31-i); ninst=i; break; }
	ld	a, -3 (ix)
	and	a, #0x0f
	jr	NZ, 00121$
	ld	c, -3 (ix)
	ld	e, -2 (ix)
	ld	b, #0x04
00622$:
	srl	e
	rr	c
	djnz	00622$
	ld	a, c
	call	_inst_alloc
	or	a, a
	jr	NZ, 00121$
	ld	c, -11 (ix)
	ld	a, #0x1f
	sub	a, c
	ld	(_inst_nomem+0), a
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(_ninst), hl
	jp	00128$
00121$:
;trkplay.c:587: I=inst_map((uint8_t)i);
	ld	a, -3 (ix)
	call	_inst_map
	ld	-19 (ix), e
	ld	-18 (ix), d
;trkplay.c:588: { uint8_t *z=(uint8_t*)I; for(p=0;p<sizeof(inst_t);p++) z[p]=0; }
	ld	a, -19 (ix)
	ld	-31 (ix), a
	ld	a, -18 (ix)
	ld	-30 (ix), a
	pop	bc
	push	bc
	ld	de, #0x0000
00173$:
	ld	l, c
	ld	h, b
	add	hl, de
	ld	(hl), #0x00
	inc	de
	ld	l, e
	ld	h, d
	ld	a, l
	sub	a, #0xd5
	ld	a, h
	sbc	a, #0x03
	jr	C, 00173$
;trkplay.c:589: sl=((uint32_t)sh[22]<<9)|((uint32_t)sh[23]<<1);
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #22
	add	hl, bc
	ld	c, (hl)
	xor	a, a
	ld	h, a
	ld	l, a
	ld	a, c
	ld	c, #0x00
	add	a, a
	adc	hl, hl
	ld	-13 (ix), c
	ld	-12 (ix), a
	ld	-11 (ix), l
	ld	-10 (ix), h
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #23
	add	hl, bc
	ld	e, (hl)
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	ex	de, hl
	add	hl, hl
	ex	de, hl
	ld	-17 (ix), e
	ld	a, -12 (ix)
	or	a, d
	ld	-16 (ix), a
	ld	a, -11 (ix)
	ld	-15 (ix), a
	ld	-14 (ix), #0x00
;trkplay.c:590: ls=((uint32_t)sh[26]<<9)|((uint32_t)sh[27]<<1);
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #26
	add	hl, bc
	ld	c, (hl)
	xor	a, a
	ld	h, a
	ld	l, a
	ld	a, c
	ld	c, #0x00
	add	a, a
	adc	hl, hl
	ld	-13 (ix), c
	ld	-12 (ix), a
	ld	-11 (ix), l
	ld	-10 (ix), h
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #27
	add	hl, bc
	ld	e, (hl)
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	ex	de, hl
	add	hl, hl
	ex	de, hl
	ld	-29 (ix), e
	ld	a, -12 (ix)
	or	a, d
	ld	-28 (ix), a
	ld	a, -11 (ix)
	ld	-27 (ix), a
	ld	-26 (ix), #0x00
;trkplay.c:591: ll=((uint32_t)sh[28]<<9)|((uint32_t)sh[29]<<1);
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #28
	add	hl, bc
	ld	c, (hl)
	xor	a, a
	ld	h, a
	ld	l, a
	ld	a, c
	ld	c, #0x00
	add	a, a
	adc	hl, hl
	ld	-25 (ix), c
	ld	-24 (ix), a
	ld	-23 (ix), l
	ld	-22 (ix), h
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	hl, #29
	add	hl, bc
	ld	e, (hl)
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	ex	de, hl
	add	hl, hl
	ex	de, hl
	ld	-13 (ix), e
	ld	a, -24 (ix)
	or	a, d
	ld	-12 (ix), a
	ld	a, -23 (ix)
	ld	-11 (ix), a
	ld	-10 (ix), #0x00
;trkplay.c:592: I->nsmp=sl?1:0;
	xor	a, a
	or	a, -15 (ix)
	or	a, -16 (ix)
	or	a, -17 (ix)
	ld	a, #0x01
	jr	NZ, 00198$
	xor	a, a
00198$:
	pop	hl
	push	hl
	ld	(hl), a
;trkplay.c:593: s=&I->s[0];
	ld	a, -19 (ix)
	add	a, #0x98
	ld	c, a
	ld	a, -18 (ix)
	adc	a, #0x00
	ld	b, a
;trkplay.c:594: s->len=sl; s->ls=ls; s->ll=ll;
	ld	hl, #0x0004
	add	hl, bc
	push	bc
	ex	de, hl
	ld	hl, #16
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	ld	hl, #0x0008
	add	hl, bc
	push	bc
	ex	de, hl
	ld	hl, #4
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
	ld	hl, #0x000c
	add	hl, bc
	push	bc
	ex	de, hl
	ld	hl, #20
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	bc
;trkplay.c:595: s->vol=sh[25]>64?64:sh[25];
	ld	hl, #0x0010
	add	hl, bc
	ld	-23 (ix), l
	ld	-22 (ix), h
	ld	e, -21 (ix)
	ld	d, -20 (ix)
	ld	hl, #25
	add	hl, de
	ld	a, (hl)
	cp	a, #0x41
	jr	C, 00199$
	ld	a, #0x40
00199$:
	ld	l, -23 (ix)
	ld	h, -22 (ix)
	ld	(hl), a
;trkplay.c:596: ft=(int8_t)(sh[24]&15); if(ft>=8) ft-=16;
	ld	e, -21 (ix)
	ld	d, -20 (ix)
	ld	hl, #24
	add	hl, de
	ld	a, (hl)
	and	a, #0x0f
	ld	e, a
	sub	a, #0x08
	jr	C, 00125$
	ld	a, e
	add	a, #0xf0
	ld	e, a
00125$:
;trkplay.c:597: s->fine=(int8_t)(ft<<4);
	ld	hl, #0x0011
	add	hl, bc
	ld	a, e
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	ld	(hl), a
;trkplay.c:598: s->type=SMP_RAW_S | ((sl && ll>2 && ls<sl)?1:0);
	ld	hl, #0x0012
	add	hl, bc
	xor	a, a
	or	a, -15 (ix)
	or	a, -16 (ix)
	or	a, -17 (ix)
	jr	Z, 00201$
	ld	a, #0x02
	cp	a, -13 (ix)
	ld	a, #0x00
	sbc	a, -12 (ix)
	ld	a, #0x00
	sbc	a, -11 (ix)
	jr	NC, 00201$
	ld	a, -29 (ix)
	sub	a, -17 (ix)
	ld	a, -28 (ix)
	sbc	a, -16 (ix)
	ld	a, -27 (ix)
	sbc	a, -15 (ix)
	jr	NC, 00201$
	ld	a, #0x01
	jr	00202$
00201$:
	xor	a, a
00202$:
	set	5, a
	ld	(hl), a
;trkplay.c:599: s->pan=128; s->rel=0; s->out16=0; s->foff=d;
	ld	hl, #0x0013
	add	hl, bc
	ld	(hl), #0x80
	ld	hl, #0x0014
	add	hl, bc
	ld	(hl), #0x00
	ld	hl, #0x0016
	add	hl, bc
	ld	(hl), #0x00
	ld	e, c
	ld	d, b
	ld	hl, #24
	add	hl, sp
	ld	bc, #0x0004
	ldir
;trkplay.c:600: for(k=0;k<15;k++){ char ch=sh[k]; I->sname[0][k]=(ch<32||ch>126)?' ':ch; } I->sname[0][15]=0;
	ld	a, -19 (ix)
	add	a, #0xa8
	ld	-13 (ix), a
	ld	a, -18 (ix)
	adc	a, #0x02
	ld	-12 (ix), a
	ld	-1 (ix), #0x00
00175$:
	ld	a, -21 (ix)
	add	a, -1 (ix)
	ld	-11 (ix), a
	ld	a, -20 (ix)
	adc	a, #0x00
	ld	-10 (ix), a
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	a, (hl)
	ld	-8 (ix), a
	ld	a, -13 (ix)
	add	a, -1 (ix)
	ld	-11 (ix), a
	ld	a, -12 (ix)
	adc	a, #0x00
	ld	-10 (ix), a
	ld	a, -8 (ix)
	sub	a, #0x20
	jr	C, 00212$
	ld	a, #0x7e
	sub	a, -8 (ix)
	jr	NC, 00209$
00212$:
	ld	-8 (ix), #0x20
	jr	00210$
00209$:
	ld	a, -8 (ix)
	ld	-8 (ix), a
00210$:
	ld	a, -8 (ix)
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(hl), a
	inc	-1 (ix)
	ld	a, -1 (ix)
	sub	a, #0x0f
	jr	C, 00175$
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	ld	de, #0x02b7
	add	hl, de
	ld	(hl), #0x00
;trkplay.c:601: for(k=14;k<15 && I->sname[0][k]==' ';k--) I->sname[0][k]=0;
	ld	c, #0x0e
00179$:
	ld	a, c
	sub	a, #0x0f
	jr	NC, 00127$
	ld	l, -13 (ix)
	ld	h, -12 (ix)
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	sub	a, #0x20
	jr	NZ, 00127$
	ld	(hl), a
	dec	c
	jr	00179$
00127$:
;trkplay.c:602: d+=sl;
	ld	a, -17 (ix)
	add	a, -7 (ix)
	ld	-7 (ix), a
	ld	a, -16 (ix)
	adc	a, -6 (ix)
	ld	-6 (ix), a
	ld	a, -15 (ix)
	adc	a, -5 (ix)
	ld	-5 (ix), a
	ld	a, #0x00
	adc	a, -4 (ix)
	ld	-4 (ix), a
;trkplay.c:584: for(i=0;i<31;i++){
	inc	-3 (ix)
	jr	NZ, 00637$
	inc	-2 (ix)
00637$:
	ld	a, -3 (ix)
	ld	-11 (ix), a
	ld	a, -2 (ix)
	ld	-10 (ix), a
	ld	a, -3 (ix)
	ld	b, -2 (ix)
	sub	a, #0x1f
	ld	a, b
	sbc	a, #0x00
	jp	C, 00181$
00128$:
;trkplay.c:604: ps("Loading patterns...\r\n");
	ld	hl, #___str_7
	call	_ps
;trkplay.c:605: pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
	call	_alloc
	ld	(_pat_alloc_ss), de
	ld	hl, (_pat_alloc_ss)
	ld	a, l
	and	a, h
	inc	a
	jp	Z, 00190$
	ld	hl, #0x0000
	ld	(_pat_alloc_off), hl
;trkplay.c:606: fseek_(1084);
	ld	de, #0x043c
	call	_fseek_
;trkplay.c:607: for(p=0;p<npat;p++){
	xor	a, a
	ld	-8 (ix), a
	ld	-7 (ix), a
00189$:
	ld	hl, #_npat
	ld	a, -8 (ix)
	sub	a, (hl)
	ld	a, -7 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00164$
;trkplay.c:608: uint16_t maxp=(uint16_t)nch*320; uint16_t ofs;
	ld	hl, (_nch)
	ld	c, l
	ld	b, h
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
;trkplay.c:609: if(chk()) return 0;
	push	hl
	call	_chk
	pop	de
	or	a, a
	jr	Z, 00132$
	xor	a, a
	jp	00190$
00132$:
;trkplay.c:610: pat_grow(p,maxp);
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	call	_pat_grow
;trkplay.c:611: patrows[p]=64;
	ld	c, -8 (ix)
	ld	b, -7 (ix)
	sla	c
	rl	b
	ld	hl, #0xc300
	add	hl, bc
	ld	(hl), #0x40
	inc	hl
	ld	(hl), #0x00
;trkplay.c:612: if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; fseek_(1084UL+(uint32_t)(p+1)*(uint32_t)nch*256UL); continue; }
	ld	hl, #0xc500
	add	hl, bc
	ld	-16 (ix), l
	ld	-15 (ix), h
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	jr	Z, 00134$
	ld	l, -8 (ix)
	ld	a, -7 (ix)
	add	a, #0xc0
	ld	h, a
	ld	(hl), #0xff
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
	ld	e, -8 (ix)
	ld	d, -7 (ix)
	inc	de
	xor	a, a
	ld	h, a
	ld	iy, (_nch)
	ld	bc, #0x0000
	push	bc
	push	iy
	ld	l, a
	call	__mullong
	pop	af
	pop	af
	ld	c, e
	ld	h, l
	ld	l, d
	ld	e, #0x3c
	ld	a, c
	add	a, #0x04
	ld	d, a
	jr	NC, 00643$
	inc	hl
00643$:
	call	_fseek_
	jp	00163$
00134$:
;trkplay.c:613: pat_set((uint8_t)p); patoff[p]=pat_alloc_off; ofs=pat_alloc_off;
	ld	a, -8 (ix)
	push	bc
	call	_pat_set
	pop	bc
	ld	hl, #0xc100
	add	hl, bc
	ld	a, (_pat_alloc_off)
	ld	(hl), a
	inc	hl
	ld	a, (_pat_alloc_off + 1)
	ld	(hl), a
	ld	hl, (_pat_alloc_off)
	ld	-6 (ix), l
	ld	-5 (ix), h
;trkplay.c:614: for(r=0;r<64;r++){
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
00186$:
;trkplay.c:615: fread_(fbuf,(uint16_t)nch*4);
	ld	hl, (_nch)
	add	hl, hl
	add	hl, hl
	ex	de, hl
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:616: put_p2s(pat_alloc_ss);
	ld	hl, (_pat_alloc_ss)
	push	hl
	call	_put_p2s
	pop	af
;trkplay.c:617: for(c=0;c<nch;c++){
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00184$:
	ld	hl, #_nch
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00187$
;trkplay.c:618: uint8_t *q=fbuf+c*4;
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	add	hl, hl
	add	hl, hl
	ld	iy, #0x7800
	ex	de, hl
	add	iy, de
;trkplay.c:619: uint8_t ins=(q[0]&0xF0)|(q[2]>>4);
	ld	b, 0 (iy)
	ld	a, b
	and	a, #0xf0
	ld	e, a
	push	iy
	pop	hl
	inc	hl
	inc	hl
	ld	c, (hl)
	ld	a, c
	rlca
	rlca
	rlca
	rlca
	and	a, #0x0f
	or	a, e
	ld	-14 (ix), a
;trkplay.c:620: uint16_t per=((uint16_t)(q[0]&0x0F)<<8)|q[1];
	ld	a, b
	and	a, #0x0f
	ld	d, a
	push	iy
	pop	hl
	inc	hl
	ld	b, (hl)
	ld	-13 (ix), b
	ld	-12 (ix), d
;trkplay.c:621: uint8_t fx=q[2]&0x0F, par=q[3];
	ld	a, c
	and	a, #0x0f
	ld	-11 (ix), a
	ld	a, 3 (iy)
	ld	-10 (ix), a
;trkplay.c:622: uint8_t note=per?mod_note(per):0;
	ld	a, -12 (ix)
	or	a, -13 (ix)
	jr	Z, 00214$
	ld	l, -13 (ix)
	ld	h, -12 (ix)
	call	_mod_note
	jr	00215$
00214$:
	xor	a, a
00215$:
	ld	c, a
;trkplay.c:623: uint8_t m=0x80;
	ld	b, #0x80
;trkplay.c:624: if(fx==0x0E && (par&0xF0)==0x80){ fx=0x08; par=(par&0x0F)*17; }
	ld	a, -11 (ix)
	sub	a, #0x0e
	jr	NZ, 00136$
	ld	a, -10 (ix)
	and	a, #0xf0
	sub	a, #0x80
	jr	NZ, 00136$
	ld	-11 (ix), #0x08
	ld	a, -10 (ix)
	and	a, #0x0f
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, e
	ld	-10 (ix), a
00136$:
;trkplay.c:625: if(note) m|=1;
	ld	a, c
	or	a, a
	jr	Z, 00139$
	ld	b, #0x81
00139$:
;trkplay.c:626: if(ins) m|=2;
	ld	a, -14 (ix)
	or	a, a
	jr	Z, 00141$
	set	1, b
00141$:
;trkplay.c:627: if(fx||par) m|=8;
	ld	a, -11 (ix)
	or	a, a
	jr	NZ, 00142$
	ld	a, -10 (ix)
	or	a, a
	jr	Z, 00143$
00142$:
	set	3, b
00143$:
;trkplay.c:628: if(par) m|=16;
	ld	a, -10 (ix)
	or	a, a
	jr	Z, 00146$
	set	4, b
00146$:
;trkplay.c:629: if(ofs<16384) P2[ofs++]=m;
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	a, d
	sub	a, #0x40
	jr	NC, 00148$
	ld	l, -6 (ix)
	ld	e, -5 (ix)
	inc	-6 (ix)
	jr	NZ, 00648$
	inc	-5 (ix)
00648$:
	ld	a, e
	add	a, #0x80
	ld	h, a
	ld	(hl), b
00148$:
;trkplay.c:630: if((m&1)&&ofs<16384) P2[ofs++]=note;
	bit	0, b
	jr	Z, 00150$
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	a, d
	sub	a, #0x40
	jr	NC, 00150$
	ld	l, -6 (ix)
	ld	e, -5 (ix)
	inc	-6 (ix)
	jr	NZ, 00650$
	inc	-5 (ix)
00650$:
	ld	a, e
	add	a, #0x80
	ld	h, a
	ld	(hl), c
00150$:
;trkplay.c:631: if((m&2)&&ofs<16384) P2[ofs++]=ins;
	bit	1, b
	jr	Z, 00153$
	ld	e, -5 (ix)
	ld	a, e
	sub	a, #0x40
	jr	NC, 00153$
	ld	e, -6 (ix)
	ld	c, -5 (ix)
	inc	-6 (ix)
	jr	NZ, 00652$
	inc	-5 (ix)
00652$:
	ld	a, c
	add	a, #0x80
	ld	d, a
	ld	a, -14 (ix)
	ld	(de), a
00153$:
;trkplay.c:632: if((m&8)&&ofs<16384) P2[ofs++]=fx;
	bit	3, b
	jr	Z, 00156$
	ld	e, -5 (ix)
	ld	a, e
	sub	a, #0x40
	jr	NC, 00156$
	ld	e, -6 (ix)
	ld	c, -5 (ix)
	inc	-6 (ix)
	jr	NZ, 00654$
	inc	-5 (ix)
00654$:
	ld	a, c
	add	a, #0x80
	ld	d, a
	ld	a, -11 (ix)
	ld	(de), a
00156$:
;trkplay.c:633: if((m&16)&&ofs<16384) P2[ofs++]=par;
	bit	4, b
	jr	Z, 00185$
	ld	a, -5 (ix)
	sub	a, #0x40
	jr	NC, 00185$
	ld	c, -6 (ix)
	ld	e, -5 (ix)
	inc	-6 (ix)
	jr	NZ, 00656$
	inc	-5 (ix)
00656$:
	ld	a, e
	add	a, #0x80
	ld	b, a
	ld	a, -10 (ix)
	ld	(bc), a
00185$:
;trkplay.c:617: for(c=0;c<nch;c++){
	inc	-2 (ix)
	jp	NZ, 00184$
	inc	-1 (ix)
	jp	00184$
00187$:
;trkplay.c:614: for(r=0;r<64;r++){
	inc	-4 (ix)
	jr	NZ, 00658$
	inc	-3 (ix)
00658$:
	ld	a, -4 (ix)
	ld	b, -3 (ix)
	sub	a, #0x40
	ld	a, b
	sbc	a, #0x00
	jp	C, 00186$
;trkplay.c:636: patsize[p]=ofs-pat_alloc_off;
	ld	hl, #_pat_alloc_off
	ld	a, -6 (ix)
	sub	a, (hl)
	ld	c, a
	ld	a, -5 (ix)
	inc	hl
	sbc	a, (hl)
	ld	b, a
	ld	l, -16 (ix)
	ld	h, -15 (ix)
	ld	(hl), c
	inc	hl
	ld	(hl), b
;trkplay.c:637: pat_alloc_off=ofs;
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	(_pat_alloc_off), hl
00163$:
;trkplay.c:607: for(p=0;p<npat;p++){
	inc	-8 (ix)
	jp	NZ, 00189$
	inc	-7 (ix)
	jp	00189$
00164$:
;trkplay.c:639: if(!pat_trim()) return 0;
	call	_pat_trim
	or	a,a
	jr	Z, 00190$
;trkplay.c:640: return 1;
	ld	a, #0x01
00190$:
;trkplay.c:641: }
	ld	sp, ix
	pop	ix
	ret
___str_6:
	.ascii "Loading instruments..."
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_7:
	.ascii "Loading patterns..."
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:660: static uint8_t s3m_get(void){
;	---------------------------------
; Function s3m_get
; ---------------------------------
_s3m_get:
;trkplay.c:661: if(S3_BI>=S3_BL){
	ld	bc, (#0xca68)
	ld	hl, (#0xca6a)
	ld	a, c
	sub	a, l
	ld	a, b
	sbc	a, h
	jr	C, 00106$
;trkplay.c:662: uint16_t g=S3_REM>2048?2048:S3_REM;
	ld	hl, (#0xca6c)
	ld	c, l
	ld	b, h
	xor	a, a
	cp	a, c
	ld	a, #0x08
	sbc	a, b
	jr	NC, 00109$
	ld	de, #0x0800
	jr	00110$
00109$:
	ex	de, hl
00110$:
;trkplay.c:663: if(!g) return 0;
	ld	a, d
	or	a,e
	ret	Z
;trkplay.c:664: S3_BL=fread_(fbuf,g); S3_REM-=g; S3_BI=0;
	push	de
	ld	hl, #0x7800
	call	_fread_
	ex	de, hl
	pop	de
	ld	(0xca6a), hl
	ld	hl, (#0xca6c)
	cp	a, a
	sbc	hl, de
	ld	(0xca6c), hl
	ld	hl, #0x0000
	ld	(0xca68), hl
;trkplay.c:665: if(!S3_BL) return 0;
	ld	hl, (#0xca6a)
	ld	a, h
	or	a,l
	ret	Z
00106$:
;trkplay.c:667: return fbuf[S3_BI++];
	ld	bc, (#0xca68)
	ld	l, c
	ld	h, b
	inc	hl
	ld	(0xca68), hl
	ld	hl, #0x7800
	add	hl, bc
	ld	a, (hl)
;trkplay.c:668: }
	ret
_s3m_semi:
	.dw #0x20ab
	.dw #0x229c
	.dw #0x24ab
	.dw #0x26d9
	.dw #0x2929
	.dw #0x2b9b
	.dw #0x2e33
	.dw #0x30f2
	.dw #0x33db
	.dw #0x36f1
	.dw #0x3a35
	.dw #0x3dab
	.dw #0x4156
_s3m_fxt:
	.db #0xff	; 255
	.db #0x22	; 34
	.db #0x0b	; 11
	.db #0x0d	; 13
	.db #0x0a	; 10
	.db #0x02	; 2
	.db #0x01	; 1
	.db #0x03	; 3
	.db #0x04	; 4
	.db #0x1d	; 29
	.db #0x00	; 0
	.db #0x06	; 6
	.db #0x05	; 5
	.db #0xff	; 255
	.db #0xff	; 255
	.db #0x09	; 9
	.db #0xff	; 255
	.db #0x1b	; 27
	.db #0x07	; 7
	.db #0xfe	; 254
	.db #0x23	; 35
	.db #0xff	; 255
	.db #0x10	; 16
	.db #0xff	; 255
	.db #0xfd	; 253
;trkplay.c:669: static void s3m_c2spd(uint32_t c2, int8_t *rel, int8_t *fine){
;	---------------------------------
; Function s3m_c2spd
; ---------------------------------
_s3m_c2spd:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-10
	add	iy, sp
	ld	sp, iy
	ld	c, l
	ld	b, h
;trkplay.c:670: int16_t semi=0; uint8_t st=0; int16_t f128;
	ld	hl, #0x0000
;trkplay.c:671: if(!c2) c2=8363;
	ld	a, b
	or	a, c
	or	a, d
	or	a, e
	jr	NZ, 00104$
	ld	de, #0x20ab
	ld	bc, #0x0000
;trkplay.c:672: while(c2<8363 && semi>-60){ c2<<=1; semi-=12; }
00104$:
	ld	a, e
	sub	a, #0xab
	ld	a, d
	sbc	a, #0x20
	ld	a, c
	sbc	a, #0x00
	ld	a, b
	sbc	a, #0x00
	jr	NC, 00108$
	ld	a, #0xc4
	cp	a, l
	ld	a, #0xff
	sbc	a, h
	jp	PO, 00215$
	xor	a, #0x80
00215$:
	jp	P, 00108$
	ex	de, hl
	add	hl, hl
	ex	de, hl
	rl	c
	rl	b
	ld	a, l
	add	a, #0xf4
	ld	l, a
	ld	a, h
	adc	a, #0xff
	ld	h, a
	jr	00104$
;trkplay.c:673: while(c2>=16726 && semi<60){ c2>>=1; semi+=12; }
00108$:
;trkplay.c:672: while(c2<8363 && semi>-60){ c2<<=1; semi-=12; }
	ex	(sp), hl
;trkplay.c:673: while(c2>=16726 && semi<60){ c2>>=1; semi+=12; }
	ld	a, c
	or	a, b
	jr	NZ, 00223$
	ld	a, e
	sub	a, #0x56
	ld	a, d
	sbc	a, #0x41
	jr	C, 00132$
00223$:
	ld	a, -10 (ix)
	sub	a, #0x3c
	ld	a, -9 (ix)
	rla
	ccf
	rra
	sbc	a, #0x80
	jr	NC, 00132$
	srl	b
	rr	c
	rr	d
	rr	e
	ld	a, -10 (ix)
	add	a, #0x0c
	ld	l, a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	h, a
	jr	00108$
;trkplay.c:674: while(st<11 && c2>=s3m_semi[st+1]) st++;
00132$:
	ld	-1 (ix), #0x00
00112$:
	ld	l, -1 (ix)
	ld	a, -1 (ix)
	inc	a
	ld	-8 (ix), a
	inc	l
	ld	a, l
	rlca
	sbc	a, a
	ld	h, a
	add	hl, hl
	push	de
	ld	de, #_s3m_semi
	add	hl, de
	pop	de
	ld	a, (hl)
	ld	-7 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-6 (ix), a
	ld	a, -1 (ix)
	sub	a, #0x0b
	jr	NC, 00136$
	ld	a, -7 (ix)
	ld	-5 (ix), a
	ld	a, -6 (ix)
	ld	-4 (ix), a
	xor	a, a
	ld	-3 (ix), a
	ld	-2 (ix), a
	ld	a, e
	sub	a, -5 (ix)
	ld	a, d
	sbc	a, -4 (ix)
	ld	a, c
	sbc	a, -3 (ix)
	ld	a, b
	sbc	a, -2 (ix)
	jr	C, 00136$
	ld	a, -8 (ix)
	ld	-1 (ix), a
	jr	00112$
00136$:
	ld	a, -1 (ix)
	ld	-5 (ix), a
;trkplay.c:675: f128=(int16_t)(((c2-s3m_semi[st])<<7)/(s3m_semi[st+1]-s3m_semi[st]));
	ld	l, -1 (ix)
	xor	a, a
	ld	h, a
	add	hl, hl
	push	de
	ld	de, #_s3m_semi
	add	hl, de
	pop	de
	ld	a, (hl)
	inc	hl
	ld	h, (hl)
	ld	l, a
	ld	-4 (ix), l
	ld	-3 (ix), h
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
	ld	a, e
	sub	a, -4 (ix)
	ld	e, a
	ld	a, d
	sbc	a, -3 (ix)
	ld	d, a
	ld	a, c
	sbc	a, -2 (ix)
	ld	c, a
	ld	a, b
	sbc	a, -1 (ix)
	ld	b, a
	ld	a, #0x07
00220$:
	ex	de, hl
	add	hl, hl
	ex	de, hl
	rl	c
	rl	b
	dec	a
	jr	NZ,00220$
	ld	a, -7 (ix)
	sub	a, l
	ld	l, a
	ld	a, -6 (ix)
	sbc	a, h
	ld	h, a
	ld	iy, #0x0000
	push	iy
	push	hl
	ld	l, c
	ld	h, b
	call	__divulong
	pop	af
	pop	af
;trkplay.c:676: if(f128>=64){ st++; f128-=128; }
	ld	c, e
	ld	b, d
	ld	a, c
	sub	a, #0x40
	ld	a, b
	rla
	ccf
	rra
	sbc	a, #0x80
	jr	C, 00116$
	ld	a, -8 (ix)
	ld	-5 (ix), a
	ld	a, c
	add	a, #0x80
	ld	e, a
	ld	a, b
	adc	a, #0xff
	ld	d, a
00116$:
;trkplay.c:677: semi+=st;
	ld	c, -5 (ix)
	ld	b, #0x00
	pop	hl
	push	hl
	add	hl, bc
;trkplay.c:678: if(semi<-96) semi=-96; if(semi>96) semi=96;
	ld	a, l
	sub	a, #0xa0
	ld	a, h
	rla
	ccf
	rra
	sbc	a, #0x7f
	jr	NC, 00118$
	ld	hl, #0xffa0
00118$:
	ld	c, l
	ld	b, h
	ld	a, #0x60
	cp	a, c
	ld	a, #0x00
	sbc	a, b
	jp	PO, 00222$
	xor	a, #0x80
00222$:
	jp	P, 00120$
	ld	hl, #0x0060
00120$:
;trkplay.c:679: *rel=(int8_t)semi; *fine=(int8_t)f128;
	ld	c, 4 (ix)
	ld	b, 5 (ix)
	ld	a, l
	ld	(bc), a
	ld	l, 6 (ix)
	ld	h, 7 (ix)
	ld	(hl), e
;trkplay.c:680: }
	ld	sp, ix
	pop	ix
	pop	hl
	pop	af
	pop	af
	jp	(hl)
;trkplay.c:681: static void s3m_fx(uint8_t cmd, uint8_t info, uint8_t *fx, uint8_t *par){
;	---------------------------------
; Function s3m_fx
; ---------------------------------
_s3m_fx:
	push	ix
	ld	ix,#0
	add	ix,sp
	dec	sp
	ld	-1 (ix), a
	ld	c, l
;trkplay.c:683: *fx=0; *par=0;
	ld	l, 4 (ix)
	ld	h, 5 (ix)
	ld	(hl), #0x00
	push	hl
	ld	l, 6 (ix)
	ld	h, 7 (ix)
	ld	(hl), #0x00
	pop	hl
;trkplay.c:684: if(cmd>24) return;
	ld	a, #0x18
	sub	a, -1 (ix)
	jp	C, 00127$
;trkplay.c:685: m=s3m_fxt[cmd];
	ld	de, #_s3m_fxt+0
	ld	a, e
	add	a, -1 (ix)
	ld	e, a
	jr	NC, 00231$
	inc	d
00231$:
	ld	a, (de)
;trkplay.c:686: if(m==0xFF) return;
	cp	a, #0xff
	jp	Z, 00127$
;trkplay.c:687: if(m<0xFD){ *fx=m; *par=info; return; }
	cp	a, #0xfd
	jr	NC, 00106$
	ld	(hl), a
	ld	l, 6 (ix)
	ld	h, 7 (ix)
	ld	(hl), c
	jr	00127$
00106$:
;trkplay.c:688: if(m==0xFD){ *fx=0x08; *par=(info==0xA4)?128:(info>=0x80?255:(uint8_t)(info<<1)); return; }
	sub	a, #0xfd
	jr	NZ, 00108$
	ld	(hl), #0x08
	ld	e, 6 (ix)
	ld	d, 7 (ix)
	ld	a, c
	sub	a, #0xa4
	jr	NZ, 00129$
	ld	a, #0x80
	jr	00130$
00129$:
	ld	a, c
	sub	a, #0x80
	jr	C, 00131$
	ld	a, #0xff
	jr	00132$
00131$:
	ld	a, c
	add	a, a
00132$:
00130$:
	ld	(de), a
	jr	00127$
00108$:
;trkplay.c:690: { uint8_t hi=info&0xF0, lo=info&0x0F;
	ld	a, c
	and	a, #0xf0
	push	af
	ld	a, c
	and	a, #0x0f
	ld	c, a
	pop	af
;trkplay.c:691: if(hi==0x80){ *fx=0x08; *par=lo*17; return; }
	cp	a, #0x80
	jr	NZ, 00110$
	ld	(hl), #0x08
	ld	a, c
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, c
	ld	l, 6 (ix)
	ld	h, 7 (ix)
	ld	(hl), a
	jr	00127$
00110$:
;trkplay.c:692: if(hi==0x10) hi=0x30;
	cp	a, #0x10
	jr	NZ, 00125$
	ld	a, #0x30
	jr	00126$
00125$:
;trkplay.c:693: else if(hi==0x30) hi=0x40;
	cp	a, #0x30
	jr	NZ, 00122$
	ld	a, #0x40
	jr	00126$
00122$:
;trkplay.c:694: else if(hi==0x40) hi=0x70;
	cp	a, #0x40
	jr	NZ, 00119$
	ld	a, #0x70
	jr	00126$
00119$:
;trkplay.c:695: else if(hi==0xB0) hi=0x60;
	cp	a, #0xb0
	jr	NZ, 00116$
	ld	a, #0x60
	jr	00126$
00116$:
;trkplay.c:696: else if(hi!=0xC0 && hi!=0xD0 && hi!=0xE0) return;
	cp	a, #0xc0
	jr	Z, 00126$
	cp	a, #0xd0
	jr	Z, 00126$
	cp	a, #0xe0
	jr	NZ, 00127$
00126$:
;trkplay.c:697: *fx=0x0E; *par=hi|lo;
	ld	(hl), #0x0e
	or	a, c
	ld	l, 6 (ix)
	ld	h, 7 (ix)
	ld	(hl), a
00127$:
;trkplay.c:699: }
	inc	sp
	pop	ix
	pop	hl
	pop	af
	pop	af
	jp	(hl)
;trkplay.c:700: static uint8_t load_s3m(void){
;	---------------------------------
; Function load_s3m
; ---------------------------------
_load_s3m:
	call	___sdcc_enter_ix
	ld	hl, #-44
	add	hl, sp
	ld	sp, hl
;trkplay.c:704: for(k=0;k<20;k++){ char ch=fbuf[k]; songname[k]=(ch<32||ch>126)?' ':ch; } songname[20]=0;
	ld	c, #0x00
00230$:
	ld	b, c
	ld	h, #0x78
	ld	l, b
	ld	e, (hl)
	ld	l, c
	ld	h, #0xc9
	ld	a, e
	sub	a, #0x20
	jr	C, 00267$
	ld	a, #0x7e
	sub	a, e
	jr	NC, 00264$
00267$:
	ld	e, #0x20
00264$:
	ld	(hl), e
	inc	c
	ld	a, c
	sub	a, #0x14
	jr	C, 00230$
	ld	hl, #0xc914
	ld	(hl), #0x00
;trkplay.c:705: ordNum=rd16(fbuf+32); insNum=rd16(fbuf+34); patNum=rd16(fbuf+36);
	ld	hl, #0x7820
	call	_rd16
	ld	-6 (ix), e
	ld	-5 (ix), d
	ld	hl, #0x7822
	call	_rd16
	ld	-9 (ix), e
	ld	-8 (ix), d
	ld	hl, #0x7824
	call	_rd16
	ld	-4 (ix), e
	ld	-3 (ix), d
;trkplay.c:706: ffi=rd16(fbuf+42);
	ld	hl, #0x782a
	call	_rd16
	inc	sp
	inc	sp
	push	de
;trkplay.c:707: init_gvol=fbuf[48]>64?64:fbuf[48];
	ld	a, (#0x7830)
	cp	a, #0x41
	jr	C, 00269$
	ld	a, #0x40
00269$:
	ld	(_init_gvol+0), a
;trkplay.c:708: tempo=fbuf[49]?fbuf[49]:6;
	ld	a, (#0x7831)
	or	a, a
	jr	NZ, 00272$
	ld	a, #0x06
00272$:
	ld	(_tempo+0), a
	xor	a, a
	ld	(_tempo+1), a
;trkplay.c:709: bpm0=fbuf[50]>=32?fbuf[50]:125;
	ld	a, (#0x7832)
	cp	a, #0x20
	jr	NC, 00274$
	ld	a, #0x7d
00274$:
	ld	(_bpm0+0), a
	xor	a, a
	ld	(_bpm0+1), a
;trkplay.c:710: stereo=(fbuf[51]&0x80)?1:0;
	ld	a, (#0x7833)
	rlca
	jr	NC, 00275$
	ld	a, #0x01
	jr	00276$
00275$:
	xor	a, a
00276$:
	ld	-2 (ix), a
;trkplay.c:711: dp=fbuf[53];
	ld	a, (#0x7835)
	ld	-1 (ix), a
;trkplay.c:712: flags=0; g_amiga=1; restart=0;
	ld	hl, #0x0000
	ld	(_flags), hl
	ld	a, #0x01
	ld	(#_g_amiga), a
	ld	(_restart), hl
;trkplay.c:713: s3m_adlib_ins=0; s3m_adlib_ch=0;
	xor	a, a
	ld	(_s3m_adlib_ins+0), a
	ld	(_s3m_adlib_ch+0), a
;trkplay.c:714: nch=0;
	ld	(_nch), hl
;trkplay.c:715: for(k=0;k<32;k++){
	ld	-7 (ix), #0x00
00232$:
;trkplay.c:716: uint8_t cs=fbuf[64+k];
	ld	a, -7 (ix)
	ld	-11 (ix), a
	ld	-10 (ix), #0x00
	ld	a, -11 (ix)
	add	a, #0x40
	ld	-13 (ix), a
	ld	a, #0x00
	adc	a, #0x00
	ld	-12 (ix), a
	ld	a, -13 (ix)
	ld	-11 (ix), a
	ld	a, -12 (ix)
	add	a, #0x78
	ld	-10 (ix), a
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	a, (hl)
	ld	-16 (ix), a
;trkplay.c:717: if(cs>=128 || cs>29){ S3_CHM[k]=0xFF; continue; }
	ld	a, -7 (ix)
	add	a, #0xa8
	ld	-15 (ix), a
	ld	a, #0x00
	adc	a, #0xc9
	ld	-14 (ix), a
	ld	a, -16 (ix)
	sub	a, #0x80
	jr	NC, 00102$
	ld	a, #0x1d
	sub	a, -16 (ix)
	jr	NC, 00103$
00102$:
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	ld	(hl), #0xff
	jp	00114$
00103$:
;trkplay.c:719: if(nch<MAXCH && s3m_adlib_ch<18){
	ld	hl, (_nch)
	ld	-13 (ix), l
	ld	-12 (ix), h
;trkplay.c:720: S3_CHM[k]=(uint8_t)nch;
	ld	a, (_nch+0)
	ld	-11 (ix), a
;trkplay.c:719: if(nch<MAXCH && s3m_adlib_ch<18){
	ld	a, -13 (ix)
	sub	a, #0x20
	ld	a, -12 (ix)
	sbc	a, #0x00
	ld	a, #0x00
	rla
	ld	-10 (ix), a
;trkplay.c:718: if(cs>=16){
	ld	a, -16 (ix)
	sub	a, #0x10
	jr	C, 00110$
;trkplay.c:719: if(nch<MAXCH && s3m_adlib_ch<18){
	ld	a, -10 (ix)
	or	a, a
	jr	Z, 00106$
	ld	a, (_s3m_adlib_ch+0)
	sub	a, #0x12
	jr	NC, 00106$
;trkplay.c:720: S3_CHM[k]=(uint8_t)nch;
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	ld	a, -11 (ix)
	ld	(hl), a
;trkplay.c:721: CH_FM[nch]=s3m_adlib_ch++;
	ld	a, (_nch+0)
	add	a, #0x81
	ld	-12 (ix), a
	ld	a, (_nch+1)
	adc	a, #0xc9
	ld	-11 (ix), a
	ld	a, (_s3m_adlib_ch+0)
	ld	-10 (ix), a
	ld	hl, #_s3m_adlib_ch
	inc	(hl)
	ld	l, -12 (ix)
	ld	h, -11 (ix)
	ld	a, -10 (ix)
	ld	(hl), a
;trkplay.c:722: INITPAN[nch]=128;
	ld	a, (_nch+0)
	ld	-11 (ix), a
	ld	a, (_nch+1)
	add	a, #0xc8
	ld	-10 (ix), a
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(hl), #0x80
;trkplay.c:723: nch++;
	ld	hl, (_nch)
	inc	hl
	ld	(_nch), hl
	jr	00114$
00106$:
;trkplay.c:724: } else S3_CHM[k]=0xFF;
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	ld	(hl), #0xff
;trkplay.c:725: continue;
	jr	00114$
00110$:
;trkplay.c:727: if(nch<MAXCH){
	ld	a, -10 (ix)
	or	a, a
	jr	Z, 00112$
;trkplay.c:728: S3_CHM[k]=(uint8_t)nch;
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	ld	a, -11 (ix)
	ld	(hl), a
;trkplay.c:729: CH_FM[nch]=0xFF;
	ld	hl, (_nch)
	ld	de, #0xc981
	add	hl, de
	ld	(hl), #0xff
;trkplay.c:730: INITPAN[nch]=stereo?(cs<8?0x30:0xD0):128;
	ld	a, (_nch+0)
	ld	-11 (ix), a
	ld	a, (_nch+1)
	add	a, #0xc8
	ld	-10 (ix), a
	ld	a, -2 (ix)
	or	a, a
	jr	Z, 00277$
	ld	a, -16 (ix)
	sub	a, #0x08
	jr	NC, 00279$
	ld	a, #0x30
	jr	00280$
00279$:
	ld	a, #0xd0
00280$:
	ld	-12 (ix), a
	jr	00278$
00277$:
	ld	-12 (ix), #0x80
00278$:
	ld	a, -12 (ix)
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(hl), a
;trkplay.c:731: nch++;
	ld	hl, (_nch)
	inc	hl
	ld	(_nch), hl
	jr	00114$
00112$:
;trkplay.c:732: } else S3_CHM[k]=0xFF;
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	ld	(hl), #0xff
00114$:
;trkplay.c:715: for(k=0;k<32;k++){
	inc	-7 (ix)
	ld	a, -7 (ix)
	sub	a, #0x20
	jp	C, 00232$
;trkplay.c:734: if(!nch){ ps("No channels in S3M\r\n"); return 0; }
	ld	a, (_nch+1)
	ld	hl, #_nch
	or	a, (hl)
	jr	NZ, 00117$
	ld	hl, #___str_8
	call	_ps
	xor	a, a
	jp	00262$
00117$:
;trkplay.c:735: ninst=insNum>128?128:insNum;
	ld	c, -9 (ix)
	ld	b, -8 (ix)
	ld	a, #0x80
	cp	a, c
	ld	a, #0x00
	sbc	a, b
	jr	NC, 00281$
	ld	-11 (ix), #0x80
	ld	-10 (ix), #0
	jr	00282$
00281$:
	ld	a, -9 (ix)
	ld	-11 (ix), a
	ld	a, -8 (ix)
	ld	-10 (ix), a
00282$:
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(_ninst), hl
;trkplay.c:736: npat=patNum>256?256:patNum;
	ld	c, -4 (ix)
	ld	b, -3 (ix)
	xor	a, a
	cp	a, c
	ld	a, #0x01
	sbc	a, b
	jr	NC, 00283$
	ld	-11 (ix), #0x00
	ld	-10 (ix), #0x01
	jr	00284$
00283$:
	ld	a, -4 (ix)
	ld	-11 (ix), a
	ld	a, -3 (ix)
	ld	-10 (ix), a
00284$:
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	ld	(_npat), hl
;trkplay.c:737: ins_pp_off=96UL+ordNum;
	ld	a, -6 (ix)
	ld	-13 (ix), a
	ld	a, -5 (ix)
	ld	-12 (ix), a
	xor	a, a
	ld	-11 (ix), a
	ld	-10 (ix), a
	ld	a, -13 (ix)
	add	a, #0x60
	ld	-42 (ix), a
	ld	a, -12 (ix)
	adc	a, #0x00
	ld	-41 (ix), a
	ld	a, #0x00
	adc	a, #0x00
	ld	-40 (ix), a
	ld	a, #0x00
	adc	a, #0x00
	ld	-39 (ix), a
;trkplay.c:738: pat_pp_off=ins_pp_off+(uint32_t)insNum*2;
	ld	a, -9 (ix)
	ld	-14 (ix), a
	ld	a, -8 (ix)
	ld	-13 (ix), a
	xor	a, a
	ld	-12 (ix), a
	ld	-11 (ix), a
	ld	a, -14 (ix)
	ld	-10 (ix), a
	ld	a, -13 (ix)
	ld	-9 (ix), a
	ld	-8 (ix), #0x00
	ld	-7 (ix), #0x00
	sla	-10 (ix)
	rl	-9 (ix)
	rl	-8 (ix)
	rl	-7 (ix)
	ld	a, -10 (ix)
	add	a, -42 (ix)
	ld	-38 (ix), a
	ld	a, -9 (ix)
	adc	a, -41 (ix)
	ld	-37 (ix), a
	ld	a, -8 (ix)
	adc	a, -40 (ix)
	ld	-36 (ix), a
	ld	a, #0x00
	adc	a, -39 (ix)
	ld	-35 (ix), a
;trkplay.c:739: pan_off=pat_pp_off+(uint32_t)patNum*2;
	ld	a, -4 (ix)
	ld	-10 (ix), a
	ld	a, -3 (ix)
	ld	-9 (ix), a
	xor	a, a
	ld	-8 (ix), a
	ld	-7 (ix), a
	ld	a, -10 (ix)
	ld	-14 (ix), a
	ld	a, -9 (ix)
	ld	-13 (ix), a
	ld	-12 (ix), #0x00
	ld	-11 (ix), #0x00
	sla	-14 (ix)
	rl	-13 (ix)
	rl	-12 (ix)
	rl	-11 (ix)
	ld	a, -14 (ix)
	add	a, -38 (ix)
	ld	-10 (ix), a
	ld	a, -13 (ix)
	adc	a, -37 (ix)
	ld	-9 (ix), a
	ld	a, -12 (ix)
	adc	a, -36 (ix)
	ld	-8 (ix), a
	ld	a, #0x00
	adc	a, -35 (ix)
	ld	-7 (ix), a
;trkplay.c:740: fseek_(96);
	ld	de, #0x0060
	ld	hl, #0x0000
	call	_fseek_
;trkplay.c:741: { uint16_t toread=ordNum>256?256:ordNum, sl=0;
	ld	c, -6 (ix)
	ld	b, -5 (ix)
	xor	a, a
	cp	a, c
	ld	a, #0x01
	sbc	a, b
	jr	NC, 00285$
	ld	bc, #0x0100
	jr	00286$
00285$:
	ld	c, -6 (ix)
	ld	b, -5 (ix)
00286$:
;trkplay.c:742: fread_(fbuf,toread);
	ld	-15 (ix), c
	ld	-14 (ix), b
	ld	e, c
	ld	d, b
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:743: for(i=0;i<toread;i++){
	xor	a, a
	ld	-6 (ix), a
	ld	-5 (ix), a
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
00234$:
	ld	a, -4 (ix)
	sub	a, -15 (ix)
	ld	a, -3 (ix)
	sbc	a, -14 (ix)
	jr	NC, 00126$
;trkplay.c:744: uint8_t o=fbuf[i];
	ld	c, -4 (ix)
	ld	a, -3 (ix)
	add	a, #0x78
	ld	b, a
	ld	a, (bc)
;trkplay.c:745: if(o==0xFF) break;
	ld	-13 (ix), a
	inc	a
	jr	Z, 00126$
;trkplay.c:746: if(o==0xFE) continue;
	ld	a, -13 (ix)
	sub	a, #0xfe
	jr	Z, 00125$
;trkplay.c:747: if(o<npat && sl<256) order[sl++]=o;
	ld	a, -13 (ix)
	ld	-12 (ix), a
	ld	-11 (ix), #0x00
	ld	hl, #_npat
	ld	a, -12 (ix)
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	jr	NC, 00125$
	ld	a, -5 (ix)
	sub	a, #0x01
	jr	NC, 00125$
	ld	c, -6 (ix)
	ld	a, -5 (ix)
	add	a, #0xc7
	ld	b, a
	inc	-6 (ix)
	jr	NZ, 01101$
	inc	-5 (ix)
01101$:
	ld	a, -13 (ix)
	ld	(bc), a
00125$:
;trkplay.c:743: for(i=0;i<toread;i++){
	inc	-4 (ix)
	jr	NZ, 00234$
	inc	-3 (ix)
	jr	00234$
00126$:
;trkplay.c:749: songlen=sl;
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	(_songlen), hl
;trkplay.c:750: for(i=sl;i<256;i++) order[i]=0;
	ld	e, -6 (ix)
	ld	d, -5 (ix)
00236$:
	ld	a, d
	sub	a, #0x01
	jr	NC, 00127$
	ld	hl, #0xc700
	add	hl, de
	ld	(hl), #0x00
	inc	de
	jr	00236$
00127$:
;trkplay.c:752: if(!songlen){ ps("Empty S3M order list\r\n"); return 0; }
	ld	a, (_songlen+1)
	ld	hl, #_songlen
	or	a, (hl)
	jr	NZ, 00129$
	ld	hl, #___str_9
	call	_ps
	xor	a, a
	jp	00262$
00129$:
;trkplay.c:753: if(dp==0xFC && stereo){
	ld	a, -1 (ix)
	sub	a, #0xfc
	jr	NZ, 00141$
	ld	a, -2 (ix)
	or	a, a
	jr	Z, 00141$
;trkplay.c:754: fseek_(pan_off); fread_(fbuf,32);
	ld	e, -10 (ix)
	ld	d, -9 (ix)
	ld	l, -8 (ix)
	ld	h, #0x00
	call	_fseek_
	ld	de, #0x0020
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:755: for(k=0;k<32;k++) if(S3_CHM[k]!=0xFF && (fbuf[k]&0x20)) INITPAN[S3_CHM[k]]=(fbuf[k]&0x0F)*17;
	ld	d, #0x00
00238$:
	ld	l, d
	ld	h, #0x00
	ld	bc, #0xc9a8
	add	hl, bc
	ld	c, (hl)
	ld	a, c
	inc	a
	jr	Z, 00239$
	ld	l, d
	ld	h, #0x78
	ld	e, (hl)
	bit	5, e
	jr	Z, 00239$
	ld	b, #0xc8
	ld	a, e
	and	a, #0x0f
	ld	e, a
	add	a, a
	add	a, a
	add	a, a
	add	a, a
	add	a, e
	ld	(bc), a
00239$:
	inc	d
	ld	a, d
	sub	a, #0x20
	jr	C, 00238$
;trkplay.c:757: ld_phase(0,100,ld_tot);
00141$:
	xor	a, a
	ld	(_ld_base+0), a
	ld	hl, #_ld_span
	ld	(hl), #0x64
	xor	a, a
	ld	(_ld_rd+0), a
	ld	(_ld_rd+1), a
	ld	(_ld_rd+2), a
	ld	(_ld_rd+3), a
	ld	hl, #0x0000
	push	hl
	ld	l, #0x64
	push	hl
	ld	de, (_ld_tot)
	ld	hl, (_ld_tot + 2)
	call	__divulong
	pop	af
	pop	af
	ld	(_ld_st), de
	ld	(_ld_st + 2), hl
	ld	a, (_ld_st+3)
	ld	iy, #_ld_st
	or	a, 2 (iy)
	or	a, 1 (iy)
	or	a, 0 (iy)
	jr	NZ, 00138$
	ld	0 (iy), #0x01
	xor	a, a
	ld	(_ld_st+1), a
	ld	(_ld_st+2), a
	ld	(_ld_st+3), a
00138$:
	ld	de, #_ld_nx
	ld	hl, #_ld_st
	ld	bc, #4
	ldir
	xor	a, a
	ld	(_ld_q+0), a
	ld	hl, #_ld_pct
	ld	(hl), #0xff
	call	_ld_show
	ld	a, (_ld_pct+0)
	inc	a
	jr	NZ, 00142$
	ld	a, (_ld_base+0)
	ld	(_ld_pct+0), a
	ld	a, (_ld_base)
	call	_ld_bar
00142$:
;trkplay.c:758: ps("Loading instruments...\r\n");
	ld	hl, #___str_10
	call	_ps
;trkplay.c:759: for(i=0;i<ninst;i++){
	xor	a, a
	ld	-6 (ix), a
	ld	-5 (ix), a
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00247$:
	ld	hl, #_ninst
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00160$
;trkplay.c:761: if(chk()) return 0;
	call	_chk
	or	a, a
	jr	Z, 00145$
	xor	a, a
	jp	00262$
00145$:
;trkplay.c:762: if((i&15)==0 && !inst_alloc((uint8_t)(i>>4))){ inst_nomem=(uint8_t)(ninst-i); ninst=i; break; }
	ld	a, -2 (ix)
	and	a, #0x0f
	jr	NZ, 00147$
	ld	a, -2 (ix)
	ld	-4 (ix), a
	ld	a, -1 (ix)
	ld	-3 (ix), a
	ld	b, #0x04
01111$:
	srl	-3 (ix)
	rr	-4 (ix)
	djnz	01111$
	ld	a, -4 (ix)
	call	_inst_alloc
	or	a, a
	jr	NZ, 00147$
	ld	a, (_ninst)
	ld	c, -6 (ix)
	ld	hl, #_inst_nomem
	sub	a, c
	ld	(hl), a
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	(_ninst), hl
	jp	00160$
00147$:
;trkplay.c:763: I=inst_map((uint8_t)i);
	ld	a, -2 (ix)
	call	_inst_map
;trkplay.c:764: memset(I,0,sizeof(inst_t));
	ld	-34 (ix), e
	ld	-33 (ix), d
	ld	l, e
	ld	h, d
	ld	(hl), #0x00
	ld	e, l
	ld	d, h
	inc	de
	ld	bc, #0x03d4
	ldir
;trkplay.c:765: fseek_(ins_pp_off+(uint32_t)i*2); fread_(fbuf,2); pp=rd16(fbuf);
	ld	a, -2 (ix)
	ld	-6 (ix), a
	ld	a, -1 (ix)
	ld	-5 (ix), a
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	a, -6 (ix)
	ld	-10 (ix), a
	ld	a, -5 (ix)
	ld	-9 (ix), a
	ld	-8 (ix), #0x00
	ld	-7 (ix), #0x00
	sla	-10 (ix)
	rl	-9 (ix)
	rl	-8 (ix)
	rl	-7 (ix)
	ld	a, -10 (ix)
	add	a, -42 (ix)
	ld	-6 (ix), a
	ld	a, -9 (ix)
	adc	a, -41 (ix)
	ld	-5 (ix), a
	ld	a, -8 (ix)
	adc	a, -40 (ix)
	ld	-4 (ix), a
	ld	a, #0x00
	adc	a, -39 (ix)
	ld	-3 (ix), a
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	call	_fseek_
	ld	de, #0x0002
	ld	hl, #0x7800
	call	_fread_
	ld	hl, #0x7800
	call	_rd16
	ld	-6 (ix), e
	ld	-5 (ix), d
	ld	a, -6 (ix)
	ld	-4 (ix), a
	ld	a, -5 (ix)
	ld	-3 (ix), a
;trkplay.c:766: if(!pp) continue;
	ld	a, -5 (ix)
	or	a, -6 (ix)
	jp	Z, 00159$
;trkplay.c:767: fseek_((uint32_t)pp<<4); fread_(fbuf,80);
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	xor	a, a
	ld	d, a
	ld	b, #0x04
01114$:
	add	hl, hl
	adc	a, a
	rl	d
	djnz	01114$
	ex	de, hl
	ld	l, a
	call	_fseek_
	ld	de, #0x0050
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:768: typ=fbuf[0];
	ld	hl, #0x7800
	ld	e, (hl)
;trkplay.c:772: I->nsmp=1; s=&I->s[0]; sp=(uint8_t*)s;
	ld	c, -34 (ix)
	ld	b, -33 (ix)
	ld	a, -34 (ix)
	add	a, #0x98
	ld	-4 (ix), a
	ld	a, -33 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
;trkplay.c:769: if(typ>=2 && typ<=7){
	ld	a, e
	sub	a, #0x02
	jp	C, 00152$
	ld	a, #0x07
	sub	a, e
	jp	C, 00152$
;trkplay.c:771: s3m_adlib_ins++;
	ld	hl, #_s3m_adlib_ins
	inc	(hl)
;trkplay.c:772: I->nsmp=1; s=&I->s[0]; sp=(uint8_t*)s;
	ld	a, #0x01
	ld	(bc), a
	ld	c, -4 (ix)
	ld	b, -3 (ix)
	ld	l, c
	ld	h, b
;trkplay.c:773: memcpy(sp,fbuf+16,4); memcpy(sp+8,fbuf+20,7);
	ld	e, l
	ld	d, h
	push	hl
	push	bc
	ld	hl, #0x7810
	ld	bc, #0x0004
	ldir
	pop	bc
	pop	hl
	ld	de, #0x0008
	add	hl, de
	push	bc
	ex	de, hl
	ld	hl, #0x7814
	ld	bc, #0x0007
	ldir
	pop	bc
;trkplay.c:774: s->vol=fbuf[28]>64?64:fbuf[28];
	ld	hl, #0x0010
	add	hl, bc
	ld	-4 (ix), l
	ld	-3 (ix), h
	ld	a, (#0x781c)
	cp	a, #0x41
	jr	C, 00287$
	ld	a, #0x40
00287$:
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ld	(hl), a
;trkplay.c:775: s->pan=128; s->flags=F_FM;
	ld	hl, #0x0013
	add	hl, bc
	ld	(hl), #0x80
	ld	hl, #0x0017
	add	hl, bc
	ld	(hl), #0x80
;trkplay.c:776: s3m_c2spd(rd32(fbuf+32),&s->rel,&s->fine);
	ld	hl, #0x0011
	add	hl, bc
	ld	-4 (ix), l
	ld	-3 (ix), h
	ld	iy, #0x0014
	add	iy, bc
	push	bc
	push	iy
	ld	hl, #0x7820
	call	_rd32
	pop	iy
	push	hl
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ex	(sp), hl
	push	iy
	call	_s3m_c2spd
	pop	bc
;trkplay.c:777: s->addr=rd16(fbuf+32);   /* FM: raw C2SPD (low 16 bits) for exact FM pitch; 0 = default 8363 (S_addr unused for FM) */
	ld	hl, #0x0018
	add	hl, bc
	push	hl
	ld	hl, #0x7820
	call	_rd16
	pop	hl
	ld	(hl), e
	inc	hl
	ld	(hl), d
	inc	hl
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
;trkplay.c:778: continue;
	jp	00159$
00152$:
;trkplay.c:780: if(typ!=1 || fbuf[30]) continue;
	dec	e
	jp	NZ, 00159$
	ld	a, (#0x781e)
	or	a, a
	jp	NZ, 00159$
;trkplay.c:782: uint32_t mseg=(((uint32_t)fbuf[13]<<16)|rd16(fbuf+14))<<4;
	ld	hl, #0x780d
	ld	e, (hl)
	ld	d, #0x00
	ld	hl, #0x0000
	ex	de, hl
	ld	de, #0x0000
	ld	-8 (ix), e
	ld	-7 (ix), d
	ld	-6 (ix), l
	ld	-5 (ix), h
	push	bc
	ld	hl, #0x780e
	call	_rd16
	pop	bc
	ld	l, -6 (ix)
	ld	h, #0x00
	ld	a, #0x04
01120$:
	ex	de, hl
	add	hl, hl
	ex	de, hl
	adc	hl, hl
	dec	a
	jr	NZ,01120$
	ld	-32 (ix), e
	ld	-31 (ix), d
	ld	-30 (ix), l
	ld	-29 (ix), h
;trkplay.c:783: uint32_t sl=rd32(fbuf+16), lb=rd32(fbuf+20), le=rd32(fbuf+24), c2=rd32(fbuf+32);
	push	bc
	ld	hl, #0x7810
	call	_rd32
	ld	-28 (ix), e
	ld	-27 (ix), d
	ld	-26 (ix), l
	ld	-25 (ix), h
	ld	hl, #0x7814
	call	_rd32
	ld	-24 (ix), e
	ld	-23 (ix), d
	ld	-22 (ix), l
	ld	-21 (ix), h
	ld	hl, #0x7818
	call	_rd32
	ld	-20 (ix), e
	ld	-19 (ix), d
	ld	-18 (ix), l
	ld	-17 (ix), h
	ld	hl, #0x7820
	call	_rd32
	ld	-16 (ix), e
	ld	-15 (ix), d
	ld	-14 (ix), l
	ld	-13 (ix), h
	pop	bc
;trkplay.c:784: uint8_t sf=fbuf[31], is16=(sf&4)?1:0;
	ld	hl, #0x781f
	ld	a, (hl)
	ld	-12 (ix), a
	bit	2, -12 (ix)
	ld	a, #0x01
	jr	NZ, 00290$
	xor	a, a
00290$:
	ld	-11 (ix), a
;trkplay.c:785: I->nsmp=sl?1:0;
	ld	a, -25 (ix)
	or	a, -26 (ix)
	or	a, -27 (ix)
	or	a, -28 (ix)
	ld	a, #0x01
	jr	NZ, 00292$
	xor	a, a
00292$:
	ld	(bc), a
;trkplay.c:786: s=&I->s[0];
	ld	a, -4 (ix)
	ld	-10 (ix), a
	ld	a, -3 (ix)
	ld	-9 (ix), a
;trkplay.c:787: s->len=sl<<is16; s->ls=lb<<is16; s->ll=(le>lb)?((le-lb)<<is16):0;
	ld	a, -10 (ix)
	add	a, #0x04
	ld	-8 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-7 (ix), a
	ld	a, -11 (ix)
	ld	e, -28 (ix)
	ld	d, -27 (ix)
	ld	c, -26 (ix)
	ld	b, -25 (ix)
	inc	a
	jr	01124$
01123$:
	ex	de, hl
	add	hl, hl
	ex	de, hl
	rl	c
	rl	b
01124$:
	dec	a
	jr	NZ,01123$
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), d
	inc	hl
	ld	(hl), c
	inc	hl
	ld	(hl), b
	ld	a, -10 (ix)
	add	a, #0x08
	ld	-6 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-5 (ix), a
	ld	a, -11 (ix)
	ld	e, -24 (ix)
	ld	d, -23 (ix)
	ld	c, -22 (ix)
	ld	b, -21 (ix)
	inc	a
	jr	01126$
01125$:
	ex	de, hl
	add	hl, hl
	ex	de, hl
	rl	c
	rl	b
01126$:
	dec	a
	jr	NZ,01125$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	(hl), e
	inc	hl
	ld	(hl), d
	inc	hl
	ld	(hl), c
	inc	hl
	ld	(hl), b
	ld	a, -10 (ix)
	add	a, #0x0c
	ld	-4 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
	ld	a, -24 (ix)
	sub	a, -20 (ix)
	ld	a, -23 (ix)
	sbc	a, -19 (ix)
	ld	a, -22 (ix)
	sbc	a, -18 (ix)
	ld	a, -21 (ix)
	sbc	a, -17 (ix)
	jr	NC, 00293$
	ld	a, -20 (ix)
	sub	a, -24 (ix)
	ld	l, a
	ld	a, -19 (ix)
	sbc	a, -23 (ix)
	ld	h, a
	ld	a, -18 (ix)
	sbc	a, -22 (ix)
	ld	c, a
	ld	a, -17 (ix)
	sbc	a, -21 (ix)
	ld	b, -11 (ix)
	inc	b
	jr	01128$
01127$:
	add	hl, hl
	rl	c
	adc	a, a
01128$:
	djnz	01127$
	ld	-20 (ix), l
	ld	-19 (ix), h
	ld	-18 (ix), c
	ld	-17 (ix), a
	jr	00294$
00293$:
	xor	a, a
	ld	-20 (ix), a
	ld	-19 (ix), a
	ld	-18 (ix), a
	ld	-17 (ix), a
00294$:
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	hl, #24
	add	hl, sp
	ld	bc, #0x0004
	ldir
;trkplay.c:788: s->vol=fbuf[28]>64?64:fbuf[28];
	ld	a, -10 (ix)
	add	a, #0x10
	ld	c, a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	b, a
;trkplay.c:774: s->vol=fbuf[28]>64?64:fbuf[28];
	ld	a, (#0x781c)
	ld	-17 (ix), a
;trkplay.c:788: s->vol=fbuf[28]>64?64:fbuf[28];
	ld	a, #0x40
	sub	a, -17 (ix)
	jr	NC, 00295$
	ld	a, #0x40
	jr	00296$
00295$:
	ld	a, -17 (ix)
00296$:
	ld	(bc), a
;trkplay.c:789: s->pan=128; s->out16=is16; s->foff=mseg;
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	de, #0x0013
	add	hl, de
	ld	(hl), #0x80
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	de, #0x0016
	add	hl, de
	ld	a, -11 (ix)
	ld	(hl), a
	ld	e, -10 (ix)
	ld	d, -9 (ix)
	ld	hl, #12
	add	hl, sp
	ld	bc, #0x0004
	ldir
;trkplay.c:790: s->type=(ffi==1?SMP_RAW_S:SMP_RAW_U) | (is16?0x10:0) | (((sf&1)&&sl&&s->ll>2&&s->ls<s->len)?1:0);
	ld	a, -10 (ix)
	add	a, #0x12
	ld	-18 (ix), a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	-17 (ix), a
	pop	bc
	push	bc
	ld	a, c
	dec	a
	or	a, b
	ld	c, #0x20
	jr	Z, 00298$
	ld	c, #0x40
00298$:
	ld	a, -11 (ix)
	or	a, a
	ld	e, #0x10
	jr	NZ, 00300$
	ld	e, #0x00
00300$:
	ld	a, c
	or	a, e
	ld	-11 (ix), a
	ld	a, -12 (ix)
	and	a, #0x01
	jr	Z, 00301$
	ld	a, -25 (ix)
	or	a, -26 (ix)
	or	a, -27 (ix)
	or	a, -28 (ix)
	jr	Z, 00301$
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	a, #0x02
	cp	a, c
	ld	a, #0x00
	sbc	a, b
	ld	hl, #0x0000
	sbc	hl, de
	jr	NC, 00301$
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	hl, #22
	add	hl, sp
	ex	de, hl
	ld	bc, #0x0004
	ldir
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	a, -22 (ix)
	sub	a, c
	ld	a, -21 (ix)
	sbc	a, b
	ld	a, -20 (ix)
	sbc	a, e
	ld	a, -19 (ix)
	sbc	a, d
	jr	NC, 00301$
	ld	-3 (ix), #0x01
	jr	00302$
00301$:
	ld	-3 (ix), #0x00
00302$:
	ld	a, -3 (ix)
	or	a, -11 (ix)
	ld	l, -18 (ix)
	ld	h, -17 (ix)
	ld	(hl), a
;trkplay.c:791: s3m_c2spd(c2,&s->rel,&s->fine);
	ld	a, -10 (ix)
	add	a, #0x11
	ld	c, a
	ld	a, -9 (ix)
	adc	a, #0x00
	ld	b, a
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	de, #0x0014
	add	hl, de
	push	bc
	push	hl
	ld	e, -16 (ix)
	ld	d, -15 (ix)
	ld	l, -14 (ix)
	ld	h, -13 (ix)
	call	_s3m_c2spd
;trkplay.c:792: for(k=0;k<15;k++){ char ch=fbuf[48+k]; I->sname[0][k]=(ch<32||ch>126)?' ':ch; } I->sname[0][15]=0;
	ld	a, -34 (ix)
	add	a, #0xa8
	ld	-8 (ix), a
	ld	a, -33 (ix)
	adc	a, #0x02
	ld	-7 (ix), a
	ld	-3 (ix), #0x00
00240$:
	ld	a, -3 (ix)
	ld	-5 (ix), a
	ld	-4 (ix), #0x00
	ld	a, -5 (ix)
	add	a, #0x30
	ld	-10 (ix), a
	ld	a, #0x00
	adc	a, #0x00
	ld	-9 (ix), a
	ld	a, -10 (ix)
	ld	-5 (ix), a
	ld	a, -9 (ix)
	add	a, #0x78
	ld	-4 (ix), a
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	ld	a, (hl)
	ld	-4 (ix), a
	ld	a, -8 (ix)
	add	a, -3 (ix)
	ld	-6 (ix), a
	ld	a, -7 (ix)
	adc	a, #0x00
	ld	-5 (ix), a
	ld	a, -4 (ix)
	sub	a, #0x20
	jr	C, 00315$
	ld	a, #0x7e
	sub	a, -4 (ix)
	jr	NC, 00312$
00315$:
	ld	-4 (ix), #0x20
	jr	00313$
00312$:
	ld	a, -4 (ix)
	ld	-4 (ix), a
00313$:
	ld	a, -4 (ix)
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	(hl), a
	inc	-3 (ix)
	ld	a, -3 (ix)
	sub	a, #0x0f
	jr	C, 00240$
	ld	l, -34 (ix)
	ld	h, -33 (ix)
	ld	de, #0x02b7
	add	hl, de
	ld	(hl), #0x00
;trkplay.c:793: for(k=14;k<15 && I->sname[0][k]==' ';k--) I->sname[0][k]=0;
	ld	-3 (ix), #0x0e
00244$:
	ld	a, -3 (ix)
	sub	a, #0x0f
	jr	NC, 00159$
	ld	a, -8 (ix)
	add	a, -3 (ix)
	ld	-5 (ix), a
	ld	a, -7 (ix)
	adc	a, #0x00
	ld	-4 (ix), a
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	ld	a, (hl)
	sub	a, #0x20
	jr	NZ, 00159$
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	ld	(hl), #0x00
	dec	-3 (ix)
	jr	00244$
00159$:
;trkplay.c:759: for(i=0;i<ninst;i++){
	inc	-2 (ix)
	jr	NZ, 01133$
	inc	-1 (ix)
01133$:
	ld	a, -2 (ix)
	ld	-6 (ix), a
	ld	a, -1 (ix)
	ld	-5 (ix), a
	jp	00247$
00160$:
;trkplay.c:796: ps("Loading patterns...\r\n");
	ld	hl, #___str_11
	call	_ps
;trkplay.c:797: pat_alloc_ss=alloc(); if(pat_alloc_ss==0xFFFF) return 0; pat_alloc_off=0;
	call	_alloc
	ld	(_pat_alloc_ss), de
	ld	hl, (_pat_alloc_ss)
	ld	a, l
	and	a, h
	inc	a
	jp	Z, 00262$
	ld	hl, #0x0000
	ld	(_pat_alloc_off), hl
;trkplay.c:798: for(p=0;p<npat;p++){
	xor	a, a
	ld	-6 (ix), a
	ld	-5 (ix), a
00261$:
	ld	hl, #_npat
	ld	a, -6 (ix)
	sub	a, (hl)
	ld	a, -5 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00227$
;trkplay.c:799: uint16_t pp, plen, ofs, maxp=(uint16_t)nch*384;
	ld	hl, (_nch)
	ld	c, l
	ld	b, h
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
;trkplay.c:800: if(chk()) return 0;
	push	hl
	call	_chk
	pop	de
	or	a, a
	jr	Z, 00164$
	xor	a, a
	jp	00262$
00164$:
;trkplay.c:801: if(maxp>16384) maxp=16384;
	ld	c, e
	ld	b, d
	xor	a, a
	cp	a, c
	ld	a, #0x40
	sbc	a, b
	jr	NC, 00166$
	ld	de, #0x4000
00166$:
;trkplay.c:802: pat_grow(p,maxp);
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	call	_pat_grow
;trkplay.c:803: patrows[p]=64;
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	a, -5 (ix)
	ld	-1 (ix), a
	sla	-2 (ix)
	rl	-1 (ix)
	ld	c, -2 (ix)
	ld	a, -1 (ix)
	add	a, #0xc3
	ld	h, a
	ld	l, c
	ld	(hl), #0x40
	inc	hl
	ld	(hl), #0x00
;trkplay.c:804: if(pat_nomem){ patseg[p]=0xFF; patsize[p]=0; continue; }
	ld	a, -2 (ix)
	ld	-19 (ix), a
	ld	a, -1 (ix)
	add	a, #0xc5
	ld	-18 (ix), a
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	jr	Z, 00168$
	ld	l, -6 (ix)
	ld	a, -5 (ix)
	add	a, #0xc0
	ld	h, a
	ld	(hl), #0xff
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	xor	a, a
	ld	(hl), a
	inc	hl
	ld	(hl), a
	jp	00226$
00168$:
;trkplay.c:805: pat_set((uint8_t)p); patoff[p]=pat_alloc_off; ofs=pat_alloc_off;
	ld	a, -6 (ix)
	call	_pat_set
	ld	c, -2 (ix)
	ld	a, -1 (ix)
	add	a, #0xc1
	ld	b, a
	ld	a, (_pat_alloc_off)
	ld	(bc), a
	inc	bc
	ld	a, (_pat_alloc_off + 1)
	ld	(bc), a
	ld	hl, (_pat_alloc_off)
	ld	-4 (ix), l
	ld	-3 (ix), h
;trkplay.c:806: fseek_(pat_pp_off+(uint32_t)p*2); fread_(fbuf,2); pp=rd16(fbuf);
	ld	a, -6 (ix)
	ld	-10 (ix), a
	ld	a, -5 (ix)
	ld	-9 (ix), a
	xor	a, a
	ld	-8 (ix), a
	ld	-7 (ix), a
	ld	a, -10 (ix)
	ld	-14 (ix), a
	ld	a, -9 (ix)
	ld	-13 (ix), a
	ld	-12 (ix), #0x00
	ld	-11 (ix), #0x00
	sla	-14 (ix)
	rl	-13 (ix)
	rl	-12 (ix)
	rl	-11 (ix)
	ld	a, -38 (ix)
	add	a, -14 (ix)
	ld	-10 (ix), a
	ld	a, -37 (ix)
	adc	a, -13 (ix)
	ld	-9 (ix), a
	ld	a, -36 (ix)
	adc	a, -12 (ix)
	ld	-8 (ix), a
	ld	a, #0x00
	adc	a, -11 (ix)
	ld	-7 (ix), a
	ld	e, -10 (ix)
	ld	d, -9 (ix)
	ld	l, -8 (ix)
	ld	h, -7 (ix)
	call	_fseek_
	ld	de, #0x0002
	ld	hl, #0x7800
	call	_fread_
	ld	hl, #0x7800
	call	_rd16
	ld	l, e
;trkplay.c:807: if(!pp){
	ld	a,d
	ld	h,a
	or	a, e
	jp	NZ, 00174$
;trkplay.c:808: put_p2s(pat_alloc_ss);
	ld	hl, (_pat_alloc_ss)
	push	hl
	call	_put_p2s
	pop	af
;trkplay.c:809: for(r=0;r<64;r++) for(c=0;c<nch;c++) if(ofs<16384) P2[ofs++]=0x80;
	xor	a, a
	ld	-8 (ix), a
	ld	-7 (ix), a
00391$:
	ld	a, -4 (ix)
	ld	-2 (ix), a
	ld	a, -3 (ix)
	ld	-1 (ix), a
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
00249$:
	ld	hl, #_nch
	ld	a, -4 (ix)
	sub	a, (hl)
	ld	a, -3 (ix)
	inc	hl
	sbc	a, (hl)
	jr	NC, 00436$
	ld	a, -1 (ix)
	sub	a, #0x40
	jr	NC, 00250$
	ld	a, -2 (ix)
	ld	-10 (ix), a
	ld	a, -1 (ix)
	add	a, #0x80
	ld	-9 (ix), a
	inc	-2 (ix)
	jr	NZ, 01139$
	inc	-1 (ix)
01139$:
	ld	l, -10 (ix)
	ld	h, -9 (ix)
	ld	(hl), #0x80
00250$:
	inc	-4 (ix)
	jr	NZ, 00249$
	inc	-3 (ix)
	jr	00249$
00436$:
	ld	a, -2 (ix)
	ld	-4 (ix), a
	ld	a, -1 (ix)
	ld	-3 (ix), a
	inc	-8 (ix)
	jr	NZ, 01141$
	inc	-7 (ix)
01141$:
	ld	a, -8 (ix)
	ld	b, -7 (ix)
	sub	a, #0x40
	ld	a, b
	sbc	a, #0x00
	jr	C, 00391$
;trkplay.c:810: patsize[p]=ofs-pat_alloc_off; pat_alloc_off=ofs; continue;
	ld	hl, #_pat_alloc_off
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	c, a
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	ld	b, a
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	ld	(hl), c
	inc	hl
	ld	(hl), b
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(_pat_alloc_off), hl
	jp	00226$
00174$:
;trkplay.c:812: fseek_((uint32_t)pp<<4); fread_(fbuf,2); plen=rd16(fbuf);
	xor	a, a
	ld	d, a
	ld	b, #0x04
01142$:
	add	hl, hl
	adc	a, a
	rl	d
	djnz	01142$
	ex	de, hl
	ld	l, a
	call	_fseek_
	ld	de, #0x0002
	ld	hl, #0x7800
	call	_fread_
	ld	hl, #0x7800
	call	_rd16
;trkplay.c:813: S3_REM=plen>2?plen-2:0; S3_BI=0; S3_BL=0;
	ld	a, #0x02
	cp	a, e
	ld	a, #0x00
	sbc	a, d
	jr	NC, 00317$
	dec	de
	dec	de
	jr	00318$
00317$:
	ld	de, #0x0000
00318$:
	ld	(0xca6c), de
	ld	hl, #0x0000
	ld	(0xca68), hl
	ld	(0xca6a), hl
;trkplay.c:814: for(r=0;r<64;r++){
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00258$:
;trkplay.c:815: memset(S3_RN,0,160);
	ld	hl, #0xc9c8
	ld	b, #0xa0
01144$:
	ld	(hl), #0x00
	inc	hl
	djnz	01144$
00253$:
;trkplay.c:817: uint8_t b=s3m_get(), mc;
	call	_s3m_get
;trkplay.c:818: if(!b) break;
	ld	-13 (ix), a
	or	a, a
	jp	Z, 00195$
;trkplay.c:819: mc=S3_CHM[b&31];
	ld	a, -13 (ix)
	and	a, #0x1f
	ld	l, a
	ld	h, #0x00
	ld	de, #0xc9a8
	add	hl, de
	ld	a, (hl)
;trkplay.c:821: if(mc!=0xFF){
	ld	-12 (ix), a
	inc	a
	ld	a, #0x01
	jr	Z, 01147$
	xor	a, a
01147$:
	ld	-11 (ix), a
;trkplay.c:820: if(b&0x20){ uint8_t nt=s3m_get(), ins=s3m_get();
	bit	5, -13 (ix)
	jr	Z, 00185$
	call	_s3m_get
	ld	c, a
	push	bc
	call	_s3m_get
	ld	-10 (ix), a
	pop	bc
;trkplay.c:821: if(mc!=0xFF){
	bit	0, -11 (ix)
	jr	NZ, 00185$
;trkplay.c:822: if(nt==254) S3_RN[mc]=97;
	ld	a, -12 (ix)
	add	a, #0xc8
	ld	-9 (ix), a
	ld	a, #0x00
	adc	a, #0xc9
	ld	-8 (ix), a
	ld	a, c
	sub	a, #0xfe
	jr	NZ, 00180$
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	(hl), #0x61
	jr	00181$
00180$:
;trkplay.c:823: else if(nt<254){ uint8_t xn=(nt>>4)*12+(nt&15)+1; S3_RN[mc]=xn>96?96:xn; }
	ld	a,c
	cp	a,#0xfe
	jr	NC, 00181$
	rlca
	rlca
	rlca
	rlca
	and	a, #0x0f
	ld	e, a
	add	a, a
	add	a, e
	add	a, a
	add	a, a
	ld	b, a
	ld	a, c
	and	a, #0x0f
	add	a, b
	inc	a
	ld	-7 (ix), a
	ld	a, #0x60
	sub	a, -7 (ix)
	jr	NC, 00319$
	ld	a, #0x60
	jr	00320$
00319$:
	ld	a, -7 (ix)
00320$:
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	(hl), a
00181$:
;trkplay.c:824: S3_RI[mc]=ins;
	ld	l, -12 (ix)
	ld	h, #0x00
	ld	de, #0xc9e8
	add	hl, de
	ld	a, -10 (ix)
	ld	(hl), a
00185$:
;trkplay.c:827: if(b&0x40){ uint8_t vl=s3m_get(); if(mc!=0xFF && vl<=64) S3_RV[mc]=0x10+vl; }
	bit	6, -13 (ix)
	jr	Z, 00190$
	call	_s3m_get
	ld	c, a
	bit	0, -11 (ix)
	jr	NZ, 00190$
	ld	a, #0x40
	sub	a, c
	jr	C, 00190$
	ld	l, -12 (ix)
	ld	h, #0x00
	ld	de, #0xca08
	add	hl, de
	ld	a, c
	add	a, #0x10
	ld	(hl), a
00190$:
;trkplay.c:828: if(b&0x80){ uint8_t cm=s3m_get(), inf=s3m_get();
	bit	7, -13 (ix)
	jp	Z, 00253$
	call	_s3m_get
	ld	b, a
	push	bc
	call	_s3m_get
	ld	c, a
	pop	af
	ld	b, a
;trkplay.c:829: if(mc!=0xFF) s3m_fx(cm,inf,&S3_RE[mc],&S3_RP[mc]);
	bit	0, -11 (ix)
	jp	NZ, 00253$
	ld	l, -12 (ix)
	ld	h, #0x00
	ld	de, #0xca48
	add	hl, de
	ld	a, -12 (ix)
	add	a, #0x28
	ld	e, a
	ld	a, #0x00
	adc	a, #0xca
	push	hl
	ld	d, a
	push	de
	ld	l, c
	ld	a, b
	call	_s3m_fx
	jp	00253$
00195$:
;trkplay.c:832: put_p2s(pat_alloc_ss);
	ld	hl, (_pat_alloc_ss)
	push	hl
	call	_put_p2s
	pop	af
;trkplay.c:833: for(c=0;c<nch;c++){
	ld	bc, #0x0000
00256$:
	ld	hl, #_nch
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	a, b
	sbc	a, (hl)
	jp	NC, 00259$
;trkplay.c:834: uint8_t m=0x80;
	ld	e, #0x80
;trkplay.c:835: if(S3_RN[c]) m|=1;
	ld	hl, #0xc9c8
	add	hl, bc
	ld	-17 (ix), l
	ld	-16 (ix), h
	ld	a, (hl)
	or	a, a
	jr	Z, 00197$
	ld	e, #0x81
00197$:
;trkplay.c:836: if(S3_RI[c]) m|=2;
	ld	hl, #0xc9e8
	add	hl, bc
	ld	-15 (ix), l
	ld	-14 (ix), h
	ld	a, (hl)
	or	a, a
	jr	Z, 00199$
	set	1, e
00199$:
;trkplay.c:837: if(S3_RV[c]) m|=4;
	ld	hl, #0xca08
	add	hl, bc
	ld	-13 (ix), l
	ld	-12 (ix), h
	ld	a, (hl)
	or	a, a
	jr	Z, 00201$
	set	2, e
00201$:
;trkplay.c:838: if(S3_RE[c]||S3_RP[c]) m|=8;
	ld	hl, #0xca28
	add	hl, bc
	ld	-11 (ix), l
	ld	-10 (ix), h
	ld	d, (hl)
	ld	hl, #0xca48
	add	hl, bc
	ld	-9 (ix), l
	ld	-8 (ix), h
	ld	a, (hl)
	inc	d
	dec	d
	jr	NZ, 00202$
	or	a, a
	jr	Z, 00203$
00202$:
	set	3, e
00203$:
;trkplay.c:839: if(S3_RP[c]) m|=16;
	or	a, a
	jr	Z, 00206$
	set	4, e
00206$:
;trkplay.c:840: if(ofs<16384) P2[ofs++]=m;
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00208$
	ld	l, -4 (ix)
	ld	d, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01153$
	inc	-3 (ix)
01153$:
	ld	a, d
	add	a, #0x80
	ld	h, a
	ld	(hl), e
00208$:
;trkplay.c:841: if((m&1)&&ofs<16384) P2[ofs++]=S3_RN[c];
	bit	0, e
	jr	Z, 00210$
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00210$
	ld	d, -4 (ix)
	ld	l, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01155$
	inc	-3 (ix)
01155$:
	ld	a, l
	add	a, #0x80
	ld	l, -17 (ix)
	ld	h, -16 (ix)
	push	af
	ld	a, (hl)
	ld	-7 (ix), a
	pop	af
	ld	l, d
	ld	h, a
	ld	a, -7 (ix)
	ld	(hl), a
00210$:
;trkplay.c:842: if((m&2)&&ofs<16384) P2[ofs++]=S3_RI[c];
	bit	1, e
	jr	Z, 00213$
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00213$
	ld	d, -4 (ix)
	ld	l, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01157$
	inc	-3 (ix)
01157$:
	ld	a, l
	add	a, #0x80
	ld	l, -15 (ix)
	ld	h, -14 (ix)
	push	af
	ld	a, (hl)
	ld	-7 (ix), a
	pop	af
	ld	l, d
	ld	h, a
	ld	a, -7 (ix)
	ld	(hl), a
00213$:
;trkplay.c:843: if((m&4)&&ofs<16384) P2[ofs++]=S3_RV[c];
	bit	2, e
	jr	Z, 00216$
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00216$
	ld	d, -4 (ix)
	ld	l, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01159$
	inc	-3 (ix)
01159$:
	ld	a, l
	add	a, #0x80
	ld	l, -13 (ix)
	ld	h, -12 (ix)
	push	af
	ld	a, (hl)
	ld	-7 (ix), a
	pop	af
	ld	l, d
	ld	h, a
	ld	a, -7 (ix)
	ld	(hl), a
00216$:
;trkplay.c:844: if((m&8)&&ofs<16384) P2[ofs++]=S3_RE[c];
	bit	3, e
	jr	Z, 00219$
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00219$
	ld	d, -4 (ix)
	ld	l, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01161$
	inc	-3 (ix)
01161$:
	ld	a, l
	add	a, #0x80
	ld	l, -11 (ix)
	ld	h, -10 (ix)
	push	af
	ld	a, (hl)
	ld	-7 (ix), a
	pop	af
	ld	l, d
	ld	h, a
	ld	a, -7 (ix)
	ld	(hl), a
00219$:
;trkplay.c:845: if((m&16)&&ofs<16384) P2[ofs++]=S3_RP[c];
	bit	4, e
	jr	Z, 00257$
	ld	a, -3 (ix)
	sub	a, #0x40
	jr	NC, 00257$
	ld	e, -4 (ix)
	ld	l, -3 (ix)
	inc	-4 (ix)
	jr	NZ, 01163$
	inc	-3 (ix)
01163$:
	ld	a, l
	add	a, #0x80
	ld	d, a
	ld	l, -9 (ix)
	ld	h, -8 (ix)
	ld	a, (hl)
	ld	(de), a
00257$:
;trkplay.c:833: for(c=0;c<nch;c++){
	inc	bc
	jp	00256$
00259$:
;trkplay.c:814: for(r=0;r<64;r++){
	inc	-2 (ix)
	jr	NZ, 01164$
	inc	-1 (ix)
01164$:
	ld	a, -2 (ix)
	ld	b, -1 (ix)
	sub	a, #0x40
	ld	a, b
	sbc	a, #0x00
	jp	C, 00258$
;trkplay.c:848: patsize[p]=ofs-pat_alloc_off;
	ld	hl, #_pat_alloc_off
	ld	a, -4 (ix)
	sub	a, (hl)
	ld	c, a
	ld	a, -3 (ix)
	inc	hl
	sbc	a, (hl)
	ld	b, a
	ld	l, -19 (ix)
	ld	h, -18 (ix)
	ld	(hl), c
	inc	hl
	ld	(hl), b
;trkplay.c:849: pat_alloc_off=ofs;
	ld	l, -4 (ix)
	ld	h, -3 (ix)
	ld	(_pat_alloc_off), hl
00226$:
;trkplay.c:798: for(p=0;p<npat;p++){
	inc	-6 (ix)
	jp	NZ, 00261$
	inc	-5 (ix)
	jp	00261$
00227$:
;trkplay.c:851: if(!pat_trim()) return 0;
	call	_pat_trim
	or	a,a
	jr	Z, 00262$
;trkplay.c:852: return 1;
	ld	a, #0x01
00262$:
;trkplay.c:853: }
	ld	sp, ix
	pop	ix
	ret
___str_8:
	.ascii "No channels in S3M"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_9:
	.ascii "Empty S3M order list"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_10:
	.ascii "Loading instruments..."
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_11:
	.ascii "Loading patterns..."
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:855: uint8_t load_info(void){ uint8_t k; uint16_t q;
;	---------------------------------
; Function load_info
; ---------------------------------
_load_info::
	call	___sdcc_enter_ix
	ld	hl, #-13
	add	hl, sp
	ld	sp, hl
;trkplay.c:856: map_init();
	call	_map_init
;trkplay.c:857: if(!fopen_(fname)){ ps("Cannot open file ["); ps(fname); ps("]\r\n"); return 2; }
	ld	hl, #0xc8c0
	call	_fopen_
	or	a, a
	jr	NZ, 00102$
	ld	hl, #___str_12
	call	_ps
	ld	hl, #0xc8c0
	call	_ps
	ld	hl, #___str_13
	call	_ps
	ld	a, #0x02
	jp	00201$
00102$:
;trkplay.c:858: R.a=2; R.b=fh; R.de=0; R.hl=0; bdos(0x4A,&R); ld_tot=((uint32_t)R.de<<16)|R.hl; fseek_(0);
	ld	bc, #_R+0
	ld	a, #0x02
	ld	(bc), a
	ld	hl, #(_R + 1)
	ld	a, (_fh)
	ld	(hl), a
	ld	hl, #0x0000
	ld	((_R + 2)), hl
	ld	((_R + 4)), hl
	push	bc
	ld	l, #0x4a
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	hl, (#(_R + 2) + 0)
	ld	-2 (ix), l
	ld	-1 (ix), h
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	hl, (#(_R + 4) + 0)
	ld	(_ld_tot), hl
	ld	a, -2 (ix)
	ld	(_ld_tot+2), a
	ld	a, -1 (ix)
	ld	(_ld_tot+3), a
	ld	de, #0x0000
	ld	h, d
	ld	l, e
	call	_fseek_
;trkplay.c:859: fread_(fbuf,336);
	ld	de, #0x0150
	ld	hl, #0x7800
	call	_fread_
;trkplay.c:860: if(ld_tot>=336 && fbuf[0]=='E' && fbuf[1]=='x' && fbuf[9]=='M' && fbuf[15]==':'){
	ld	de, #0x0150
	ld	hl, (_ld_tot)
	cp	a, a
	sbc	hl, de
	ld	de, #0x0000
	ld	hl, (_ld_tot + 2)
	sbc	hl, de
	jr	C, 00122$
	ld	a, (#0x7800)
	sub	a, #0x45
	jr	NZ, 00122$
	ld	a, (#0x7801)
	sub	a, #0x78
	jr	NZ, 00122$
	ld	a, (#0x7809)
	sub	a, #0x4d
	jr	NZ, 00122$
	ld	a, (#0x780f)
	sub	a, #0x3a
	jr	NZ, 00122$
;trkplay.c:861: g_fmt=0;
	xor	a, a
	ld	(_g_fmt+0), a
;trkplay.c:862: if(!load_xm()) return 0;
	call	_load_xm
	or	a,a
	jp	NZ,00123$
	jp	00201$
00122$:
;trkplay.c:863: } else if(ld_tot>=96 && fbuf[44]=='S' && fbuf[45]=='C' && fbuf[46]=='R' && fbuf[47]=='M'){
	ld	de, #0x0060
	ld	hl, (_ld_tot)
	cp	a, a
	sbc	hl, de
	ld	de, #0x0000
	ld	hl, (_ld_tot + 2)
	sbc	hl, de
	jr	C, 00115$
	ld	a, (#0x782c)
	sub	a, #0x53
	jr	NZ, 00115$
	ld	a, (#0x782d)
	sub	a, #0x43
	jr	NZ, 00115$
	ld	a, (#0x782e)
	sub	a, #0x52
	jr	NZ, 00115$
	ld	a, (#0x782f)
	sub	a, #0x4d
	jr	NZ, 00115$
;trkplay.c:864: g_fmt=2;
	ld	hl, #_g_fmt
	ld	(hl), #0x02
;trkplay.c:865: if(!load_s3m()) return 0;
	call	_load_s3m
	or	a,a
	jr	NZ, 00123$
	jp	00201$
00115$:
;trkplay.c:866: } else if(ld_tot>=1084){
	ld	de, #0x043c
	ld	hl, (_ld_tot)
	cp	a, a
	sbc	hl, de
	ld	de, #0x0000
	ld	hl, (_ld_tot + 2)
	sbc	hl, de
	jr	C, 00112$
;trkplay.c:868: fseek_(1080); fread_(fbuf,4); mnch=mod_tag(fbuf);
	ld	de, #0x0438
	ld	hl, #0x0000
	call	_fseek_
	ld	de, #0x0004
	ld	hl, #0x7800
	call	_fread_
	ld	hl, #0x7800
	call	_mod_tag
	ld	c, a
;trkplay.c:869: if(!mnch){ ps("Unknown format (expected XM, MOD or S3M)\r\n"); fclose_(); return 2; }
	or	a, a
	jr	NZ, 00108$
	ld	hl, #___str_14
	call	_ps
	call	_fclose_
	ld	a, #0x02
	jp	00201$
00108$:
;trkplay.c:870: g_fmt=1;
	ld	hl, #_g_fmt
	ld	(hl), #0x01
;trkplay.c:871: if(!load_mod(mnch)) return 0;
	ld	a, c
	call	_load_mod
	or	a,a
	jr	NZ, 00123$
	jp	00201$
00112$:
;trkplay.c:873: ps("Unknown format (expected XM, MOD or S3M)\r\n"); fclose_(); return 2;
	ld	hl, #___str_14
	call	_ps
	call	_fclose_
	ld	a, #0x02
	jp	00201$
00123$:
;trkplay.c:875: opl_init();
	call	_opl_init
;trkplay.c:876: ramkb8=ram_probe(); if(!ramkb8){ ps("No OPL4 sample RAM found!\r\n"); return 0; }
	call	_ram_probe
	ld	(_ramkb8+0), a
	ld	a, (_ramkb8+0)
	or	a, a
	jr	NZ, 00129$
	ld	hl, #___str_15
	call	_ps
	xor	a, a
	jp	00201$
00129$:
;trkplay.c:877: ramend=0x200000UL+((uint32_t)ramkb8<<17); ramlim=ramend;
	ld	a, (_ramkb8)
	ld	e, a
	ld	d, #0x00
	ld	bc, #0x0000
	ex	de, hl
	add	hl, hl
	ex	de, hl
	ld	a, c
	ld	hl, #_ramend
	ld	(hl), a
	inc	hl
	ld	(hl), b
	inc	hl
	ld	a, e
	add	a, #0x20
	ld	(hl), a
	inc	hl
	ld	a, d
	adc	a, #0x00
	ld	(hl), a
	ld	de, #_ramlim
	ld	hl, #_ramend
	ld	bc, #4
	ldir
;trkplay.c:878: fit();
	call	_fit
;trkplay.c:879: ps("Uploading samples to OPL4...\r\n"); g_state=1;
	ld	hl, #___str_16
	call	_ps
	ld	hl, #_g_state
	ld	(hl), #0x01
;trkplay.c:880: wraddr=SMPBASE;
	ld	iy, #_wraddr
	ld	0 (iy), #0x00
	ld	1 (iy), #0x06
	ld	2 (iy), #0x20
;trkplay.c:881: { uint8_t j; for(q=0;q<ninst;q++){ inst_t *I=inst_map((uint8_t)q); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; upload(s);
	xor	a, a
	ld	(_wraddr+3), a
	ld	-3 (ix), a
	ld	-2 (ix), a
00187$:
	ld	hl, #_ninst
	ld	a, -3 (ix)
	sub	a, (hl)
	ld	a, -2 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00144$
	ld	a, -3 (ix)
	call	_inst_map
	inc	sp
	inc	sp
	push	de
	ld	a, -13 (ix)
	add	a, #0x98
	ld	-11 (ix), a
	ld	a, -12 (ix)
	adc	a, #0x00
	ld	-10 (ix), a
	ld	a, -13 (ix)
	add	a, #0xa8
	ld	-9 (ix), a
	ld	a, -12 (ix)
	adc	a, #0x02
	ld	-8 (ix), a
	ld	-1 (ix), #0x00
00184$:
	pop	hl
	push	hl
	ld	a,-1 (ix)
	sub	a,(hl)
	jp	NC, 00188$
	ld	c, -1 (ix)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, bc
	ld	a, l
	add	a, -11 (ix)
	ld	-7 (ix), a
	ld	a, h
	adc	a, -10 (ix)
	ld	-6 (ix), a
	ld	l, -7 (ix)
	ld	h, -6 (ix)
	call	_upload
;trkplay.c:882: if(s->flags&F_CONV) n_conv++; if(s->shift){ n_half++; if(nhalfnames<4){ for(k=0;k<16;k++) halfnames[nhalfnames][k]=I->sname[j][k]; nhalfnames++; } }
	ld	a, -7 (ix)
	add	a, #0x17
	ld	-5 (ix), a
	ld	a, -6 (ix)
	adc	a, #0x00
	ld	-4 (ix), a
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	bit	2, (hl)
	jr	Z, 00131$
	ld	hl, (_n_conv)
	inc	hl
	ld	(_n_conv), hl
00131$:
	ld	c, -7 (ix)
	ld	b, -6 (ix)
	ld	hl, #21
	add	hl, bc
	ld	a, (hl)
	or	a, a
	jr	Z, 00136$
	ld	hl, (_n_half)
	inc	hl
	ld	(_n_half), hl
	ld	a, (_nhalfnames+0)
	sub	a, #0x04
	jr	NC, 00136$
	ld	c, #0x00
00181$:
	ld	a, (_nhalfnames)
	ld	h, #0x00
	ld	l, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	de, #0xca70
	add	hl, de
	ld	a, l
	add	a, c
	ld	e, a
	ld	a, h
	adc	a, #0x00
	ld	d, a
	ld	l, -1 (ix)
	xor	a, a
	ld	h, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	a, l
	add	a, -9 (ix)
	ld	l, a
	ld	a, h
	adc	a, -8 (ix)
	ld	h, a
	ld	b, #0x00
	add	hl, bc
	ld	a, (hl)
	ld	(de), a
	inc	c
	ld	a, c
	sub	a, #0x10
	jr	C, 00181$
	ld	hl, #_nhalfnames
	inc	(hl)
00136$:
;trkplay.c:883: if(s->flags&F_LONG) n_long++; if(s->flags&F_PP) n_pp++; if(s->flags&F_PPFWD) n_ppfwd++; } } }
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	bit	5, (hl)
	jr	Z, 00138$
	ld	hl, (_n_long)
	inc	hl
	ld	(_n_long), hl
00138$:
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	ld	a, (hl)
	rrca
	jr	NC, 00140$
	ld	hl, (_n_pp)
	inc	hl
	ld	(_n_pp), hl
00140$:
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	bit	1, (hl)
	jr	Z, 00185$
	ld	hl, (_n_ppfwd)
	inc	hl
	ld	(_n_ppfwd), hl
00185$:
;trkplay.c:881: { uint8_t j; for(q=0;q<ninst;q++){ inst_t *I=inst_map((uint8_t)q); for(j=0;j<I->nsmp;j++){ smp_t *s=&I->s[j]; upload(s);
	inc	-1 (ix)
	jp	00184$
00188$:
	inc	-3 (ix)
	jp	NZ, 00187$
	inc	-2 (ix)
	jp	00187$
00144$:
;trkplay.c:884: if(quit) return 0;
	ld	a, (_quit+0)
	or	a, a
	jr	Z, 00146$
	xor	a, a
	jp	00201$
00146$:
;trkplay.c:885: vx_setup();
	call	_vx_setup
;trkplay.c:886: hasB=0; scan(); if(!hasB){ int16_t i; for(i=(int16_t)songlen-1;i>=0;i--) if(PLN[order[i]]!=0xFF){ tl_pos=(uint8_t)i; tl_row=PLN[order[i]]; break; } }
	xor	a, a
	ld	(_hasB+0), a
	call	_scan
	ld	a, (_hasB+0)
	or	a, a
	jr	NZ, 00151$
	ld	hl, (_songlen)
	dec	hl
	ld	c, l
	ld	b, h
00190$:
	ld	d, b
	bit	7, d
	jr	NZ, 00151$
	ld	iy, #0xc700
	add	iy, bc
	ld	e, 0 (iy)
	ld	d, #0x79
	ld	a, (de)
	inc	a
	jr	Z, 00191$
	ld	a, l
	ld	(_tl_pos+0), a
	ld	c, 0 (iy)
	ld	b, #0x79
	ld	a, (bc)
	ld	(_tl_row+0), a
	jr	00151$
00191$:
	dec	bc
	ld	l, c
	jr	00190$
00151$:
;trkplay.c:887: if(quit) return 0;
	ld	a, (_quit+0)
	or	a, a
	jr	Z, 00153$
	xor	a, a
	jp	00201$
00153$:
;trkplay.c:888: nhdr=g_fmt==1?(nch<=4?6:(nch<=8?10:24)):24; hgok=1; OFS_CNT=0;
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00203$
	ld	hl, (_nch)
	ld	a, #0x04
	cp	a, l
	ld	a, #0x00
	sbc	a, h
	jr	C, 00205$
	ld	a, #0x06
	jr	00204$
00205$:
	ld	a, #0x08
	cp	a, l
	ld	a, #0x00
	sbc	a, h
	jr	C, 00207$
	ld	a, #0x0a
	jr	00204$
00207$:
	ld	a, #0x18
	jr	00204$
00203$:
	ld	a, #0x18
00204$:
	ld	(_nhdr+0), a
	ld	hl, #_hgok
	ld	(hl), #0x01
	ld	hl, #0xc980
	ld	(hl), #0x00
;trkplay.c:889: { uint8_t j; for(q=0;q<ninst;q++){ inst_t *I=inst_map((uint8_t)q); for(j=0;j<I->nsmp;j++) mkstatic(&I->s[j]); } }
	xor	a, a
	ld	-3 (ix), a
	ld	-2 (ix), a
00196$:
	ld	hl, #_ninst
	ld	a, -3 (ix)
	sub	a, (hl)
	ld	a, -2 (ix)
	inc	hl
	sbc	a, (hl)
	jr	NC, 00155$
	ld	a, -3 (ix)
	call	_inst_map
	ld	c, e
	ld	b, d
	ld	hl, #0x0098
	add	hl, bc
	ex	de, hl
	ld	-1 (ix), #0x00
00193$:
	ld	a, (bc)
	ld	l, a
	ld	a, -1 (ix)
	sub	a, l
	jr	NC, 00197$
	push	de
	ld	e, -1 (ix)
	ld	d, #0x00
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, de
	pop	de
	add	hl, de
	push	bc
	push	de
	call	_mkstatic
	pop	de
	pop	bc
	inc	-1 (ix)
	jr	00193$
00197$:
	inc	-3 (ix)
	jr	NZ, 00196$
	inc	-2 (ix)
	jr	00196$
00155$:
;trkplay.c:890: mkofs();
	call	_mkofs
;trkplay.c:891: if(OFS_CNT){ put_p2(ps_seg); memcpy(P2+0x3800,OFS_BUF,(uint16_t)OFS_CNT*6); put_p2(orig_p2); }
	ld	a, (#0xc980)
	or	a, a
	jr	Z, 00157$
	ld	a, (_ps_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p2
	pop	af
	ld	hl, #0xc980
	ld	c, (hl)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	ld	c, l
	ld	b, h
	ld	de, #0xb800
	ld	hl, #0x7c00
	ld	a, b
	or	a, c
	jr	Z, 00717$
	ldir
00717$:
	ld	a, (_orig_p2)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p2
	pop	af
00157$:
;trkplay.c:892: ld_bar(100); ld_show();
	ld	a, #0x64
	call	_ld_bar
	call	_ld_show
;trkplay.c:894: ps("\x0c");
	ld	hl, #___str_17
	call	_ps
;trkplay.c:895: ps("TRKPLAY v1.8  MSX turboR (R800) + OPL4 "); pn((uint16_t)ramkb8*128); ps("KB      file: "); ps(fname); nl();
	ld	hl, #___str_18
	call	_ps
	ld	a, (_ramkb8)
	ld	e, #0x00
	ld	d, a
	srl	d
	rr	e
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_19
	call	_ps
	ld	hl, #0xc8c0
	ld	a, (0xc8bf)
	dec	a
	jr	NZ, 99$
	ld	hl, #0xc8a0
99$:
	call	_ps
	call	_nl
;trkplay.c:896: ps("MOD / S3M / XM player  -  Vibecoded by Latok in 2026 using Grok Agent"); nl(); nl();
	ld	hl, #___str_20
	call	_ps
	call	_nl
	call	_nl
;trkplay.c:897: ps("Song    : "); ps(songname); ps(g_fmt==1?" [MOD]":(g_fmt==2?" [S3M]":" [XM]")); ps(" ("); pn(songlen); ps(" pos, "); pn(npat); ps(" pat, "); pn(ninst); ps(" ins)"); nl();
	ld	hl, #___str_21
	call	_ps
	ld	hl, #0xc900
	call	_ps
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00209$
	ld	hl, #___str_22+0
	jr	00210$
00209$:
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00211$
	ld	hl, #___str_23+0
	jr	00212$
00211$:
	ld	hl, #___str_24+0
00212$:
00210$:
	call	_ps
	ld	hl, #___str_25
	call	_ps
	ld	de, (_songlen)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_26
	call	_ps
	ld	de, (_npat)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_27
	call	_ps
	ld	de, (_ninst)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_28
	call	_ps
	call	_nl
;trkplay.c:898: ps("Channels: "); pn(nchp); ps(" channels on "); pn(nchp>22?24:nchp); ps(" OPL4 voices"); ps(nchp>22?" (dynamic)":""); if(nch>nchp){ ps("  ignored (>32): "); pn(nch-nchp); } nl();
	ld	hl, #___str_29
	call	_ps
	ld	a, (_nchp)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_30
	call	_ps
	ld	a, #0x16
	ld	hl, #_nchp
	sub	a, (hl)
	jr	NC, 00213$
	ld	e, #0x18
	jr	00214$
00213$:
	ld	a, (_nchp)
	ld	e, a
00214$:
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_31
	call	_ps
	ld	a, #0x16
	ld	hl, #_nchp
	sub	a, (hl)
	jr	NC, 00215$
	ld	hl, #___str_32+0
	jr	00216$
00215$:
	ld	hl, #___str_33+0
00216$:
	call	_ps
	ld	a, (_nchp)
	ld	c, a
	ld	b, #0x00
	ld	a, c
	ld	iy, #_nch
	sub	a, 0 (iy)
	ld	a, b
	sbc	a, 1 (iy)
	jr	NC, 00159$
	ld	hl, #___str_34
	call	_ps
	ld	a, (_nchp)
	ld	hl, (_nch)
	ld	c, a
	ld	b, #0x00
	cp	a, a
	sbc	hl, bc
	ex	de, hl
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
00159$:
	call	_nl
;trkplay.c:899: ps("Tempo   : speed "); pn(tempo); ps(", BPM "); pn(bpm0); ps(flags&1?", linear freq":", Amiga freq"); ps(loopf?"   Loop: on":"   Loop: off"); nl();
	ld	hl, #___str_35
	call	_ps
	ld	de, (_tempo)
	ld	hl, #0x0000
	call	_pn
	ld	hl, #___str_36
	call	_ps
	ld	de, (_bpm0)
	ld	hl, #0x0000
	call	_pn
	ld	hl, (_flags)
	bit	0, l
	jr	Z, 00217$
	ld	hl, #___str_37+0
	jr	00218$
00217$:
	ld	hl, #___str_38+0
00218$:
	call	_ps
	ld	a, (_loopf+0)
	or	a, a
	jr	Z, 00219$
	ld	hl, #___str_39+0
	jr	00220$
00219$:
	ld	hl, #___str_40+0
00220$:
	call	_ps
	call	_nl
;trkplay.c:900: nl(); ps("What was done to fit OPL4:"); nl();
	call	_nl
	ld	hl, #___str_41
	call	_ps
	call	_nl
;trkplay.c:901: ps(g_fmt==1?" - samples: 8-bit signed PCM":(g_fmt==2?" - samples: S3M PCM (c2spd -> rel/fine)":" - samples delta-decoded, 16-bit LE -> BE")); nl();
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00221$
	ld	hl, #___str_42+0
	jr	00222$
00221$:
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00223$
	ld	hl, #___str_43+0
	jr	00224$
00223$:
	ld	hl, #___str_44+0
00224$:
00222$:
	call	_ps
	call	_nl
;trkplay.c:902: if(g_fmt==2 && (s3m_adlib_ins||s3m_adlib_ch)){ ps(" - AdLib FM (OPL3): "); pn(s3m_adlib_ins); ps(" instruments, "); pn(s3m_adlib_ch); ps(" channels"); nl(); }
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00161$
	ld	a, (_s3m_adlib_ins+0)
	or	a, a
	jr	NZ, 00160$
	ld	a, (_s3m_adlib_ch+0)
	or	a, a
	jr	Z, 00161$
00160$:
	ld	hl, #___str_45
	call	_ps
	ld	a, (_s3m_adlib_ins)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_46
	call	_ps
	ld	a, (_s3m_adlib_ch)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_47
	call	_ps
	call	_nl
00161$:
;trkplay.c:903: ps(" - samples converted 16->8 bit: "); pn(n_conv); ps(n_conv?" (12-bit packing not implemented yet)":""); nl();
	ld	hl, #___str_48
	call	_ps
	ld	de, (_n_conv)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	a, (_n_conv+1)
	ld	hl, #_n_conv
	or	a, (hl)
	jr	Z, 00225$
	ld	hl, #___str_49+0
	jr	00226$
00225$:
	ld	hl, #___str_33+0
00226$:
	call	_ps
	call	_nl
;trkplay.c:904: ps(" - samples halved (RAM full): "); pn(n_half); nl();
	ld	hl, #___str_50
	call	_ps
	ld	de, (_n_half)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	call	_nl
;trkplay.c:905: for(k=0;k<nhalfnames;k++){ ps("     \""); ps(halfnames[k]); ps("\""); nl(); }
	ld	-1 (ix), #0x00
00199$:
	ld	a, -1 (ix)
	ld	hl, #_nhalfnames
	sub	a, (hl)
	jr	NC, 00164$
	ld	hl, #___str_51
	call	_ps
	ld	l, -1 (ix)
	xor	a, a
	ld	h, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	bc, #0xca70
	add	hl, bc
	call	_ps
	ld	hl, #___str_52
	call	_ps
	call	_nl
	inc	-1 (ix)
	jr	00199$
00164$:
;trkplay.c:906: if(n_half>nhalfnames){ ps("     ... and "); pn(n_half-nhalfnames); ps(" more"); nl(); }
	ld	a, (_nhalfnames)
	ld	c, a
	ld	b, #0x00
	ld	a, c
	ld	iy, #_n_half
	sub	a, 0 (iy)
	ld	a, b
	sbc	a, 1 (iy)
	jr	NC, 00166$
	ld	hl, #___str_53
	call	_ps
	ld	a, (_nhalfnames)
	ld	hl, (_n_half)
	ld	c, a
	ld	b, #0x00
	cp	a, a
	sbc	hl, bc
	ex	de, hl
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_54
	call	_ps
	call	_nl
00166$:
;trkplay.c:907: ps(" - long samples (>65536 frames) kept full, played in re-pointed windows: "); pn(n_long); nl();
	ld	hl, #___str_55
	call	_ps
	ld	de, (_n_long)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	call	_nl
;trkplay.c:908: ps(" - ping-pong loops unrolled to forward: "); pn(n_pp); if(n_ppfwd){ ps(",  played as forward loop (too long): "); pn(n_ppfwd); } nl();
	ld	hl, #___str_56
	call	_ps
	ld	de, (_n_pp)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	a, (_n_ppfwd+1)
	ld	hl, #_n_ppfwd
	or	a, (hl)
	jr	Z, 00168$
	ld	hl, #___str_57
	call	_ps
	ld	de, (_n_ppfwd)
	ld	hl, #0x0000
	call	_pn
00168$:
	call	_nl
;trkplay.c:909: if(pat_truncated){ ps(" - patterns truncated (>16KB packed): "); pn(pat_truncated); nl(); }
	ld	a, (_pat_truncated+0)
	or	a, a
	jr	Z, 00170$
	ld	hl, #___str_58
	call	_ps
	ld	a, (_pat_truncated)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	call	_nl
00170$:
;trkplay.c:910: ps(" - sample RAM used: "); pn((wraddr-RAMBASE+1023)>>10); ps(" KB of "); pn((uint16_t)ramkb8*128); ps(" KB"); if(used>ramlim-SMPBASE) ps("  (DID NOT FIT: some samples skipped)"); nl();
	ld	hl, #___str_59
	call	_ps
	ld	a, (_wraddr+0)
	add	a, #0xff
	ld	a, (_wraddr+1)
	adc	a, #0x03
	ld	b, a
	ld	a, (_wraddr+2)
	adc	a, #0xe0
	ld	d, a
	ld	a, (_wraddr+3)
	adc	a, #0xff
	ld	l, a
	ld	e, b
	ld	h, #0x00
	ld	b, #0x02
00729$:
	srl	l
	rr	d
	rr	e
	djnz	00729$
	call	_pn
	ld	hl, #___str_60
	call	_ps
	ld	a, (_ramkb8)
	ld	e, #0x00
	ld	d, a
	srl	d
	rr	e
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_61
	call	_ps
	ld	a, (_ramlim+0)
	ld	c,a
	ld	a,(_ramlim+1)
	add	a,#0xfa
	ld	b, a
	ld	a, (_ramlim+2)
	adc	a, #0xdf
	ld	e, a
	ld	a, (_ramlim+3)
	adc	a, #0xff
	ld	d, a
	ld	a, c
	ld	iy, #_used
	sub	a, 0 (iy)
	ld	a, b
	sbc	a, 1 (iy)
	ld	a, e
	sbc	a, 2 (iy)
	ld	a, d
	sbc	a, 3 (iy)
	jr	NC, 00172$
	ld	hl, #___str_62
	call	_ps
00172$:
	call	_nl
;trkplay.c:911: if(pat_nomem){ ps(" - MAPPER RAM LOW: patterns from #"); pn(pat_nomem-1); ps(" not loaded"); if(song_cut){ ps(", song cut to "); pn(songlen); ps(" positions"); } nl(); }
	ld	a, (_pat_nomem+1)
	ld	hl, #_pat_nomem
	or	a, (hl)
	jr	Z, 00176$
	ld	hl, #___str_63
	call	_ps
	ld	de, (_pat_nomem)
	dec	de
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_64
	call	_ps
	ld	a, (_song_cut+0)
	or	a, a
	jr	Z, 00174$
	ld	hl, #___str_65
	call	_ps
	ld	de, (_songlen)
	xor	a, a
	ld	h, a
	ld	l, a
	call	_pn
	ld	hl, #___str_66
	call	_ps
00174$:
	call	_nl
00176$:
;trkplay.c:912: if(inst_nomem){ ps(" - MAPPER RAM LOW: last "); pn(inst_nomem); ps(" instruments not loaded"); nl(); }
	ld	a, (_inst_nomem+0)
	or	a, a
	jr	Z, 00178$
	ld	hl, #___str_67
	call	_ps
	ld	a, (_inst_nomem)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_68
	call	_ps
	call	_nl
00178$:
;trkplay.c:913: vis_ss=aseg(); if(vis_ss!=0xFFFF) nsegs++;
	call	_aseg
	ld	(_vis_ss), de
	ld	hl, (_vis_ss)
	ld	a, l
	and	a, h
	inc	a
	jr	Z, 00180$
	ld	hl, #_nsegs
	inc	(hl)
00180$:
;trkplay.c:914: ps(" - mapper segments used: "); pn(nsegs); ps(" x 16KB"); nl();
	ld	hl, #___str_69
	call	_ps
	ld	a, (_nsegs)
	ld	e, a
	xor	a, a
	ld	l, a
	ld	h, a
	ld	d, a
	call	_pn
	ld	hl, #___str_70
	call	_ps
	call	_nl
;trkplay.c:915: return 1;
	ld	a, #0x01
00201$:
;trkplay.c:916: }
	ld	sp, ix
	pop	ix
	ret
___str_12:
	.ascii "Cannot open file ["
	.db 0x00
___str_13:
	.ascii "]"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_14:
	.ascii "Unknown format (expected XM, MOD or S3M)"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_15:
	.ascii "No OPL4 sample RAM found!"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_16:
	.ascii "Uploading samples to OPL4..."
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_17:
	.db 0x0c
	.db 0x00
___str_18:
	.ascii "TRKPLAY v1.9  MSX turboR (R800) + OPL4 "
	.db 0x00
___str_19:
	.ascii "KB      file: "
	.db 0x00
___str_20:
	.ascii "MOD / S3M / XM player  -  Vibecoded by Latok in 2026 using G"
	.ascii "rok Agent"
	.db 0x00
___str_21:
	.ascii "Song    : "
	.db 0x00
___str_22:
	.ascii " [MOD]"
	.db 0x00
___str_23:
	.ascii " [S3M]"
	.db 0x00
___str_24:
	.ascii " [XM]"
	.db 0x00
___str_25:
	.ascii " ("
	.db 0x00
___str_26:
	.ascii " pos, "
	.db 0x00
___str_27:
	.ascii " pat, "
	.db 0x00
___str_28:
	.ascii " ins)"
	.db 0x00
___str_29:
	.ascii "Channels: "
	.db 0x00
___str_30:
	.ascii " channels on "
	.db 0x00
___str_31:
	.ascii " OPL4 voices"
	.db 0x00
___str_32:
	.ascii " (dynamic)"
	.db 0x00
___str_33:
	.db 0x00
___str_34:
	.ascii "  ignored (>32): "
	.db 0x00
___str_35:
	.ascii "Tempo   : speed "
	.db 0x00
___str_36:
	.ascii ", BPM "
	.db 0x00
___str_37:
	.ascii ", linear freq"
	.db 0x00
___str_38:
	.ascii ", Amiga freq"
	.db 0x00
___str_39:
	.ascii "   Loop: on"
	.db 0x00
___str_40:
	.ascii "   Loop: off"
	.db 0x00
___str_41:
	.ascii "What was done to fit OPL4:"
	.db 0x00
___str_42:
	.ascii " - samples: 8-bit signed PCM"
	.db 0x00
___str_43:
	.ascii " - samples: S3M PCM (c2spd -> rel/fine)"
	.db 0x00
___str_44:
	.ascii " - samples delta-decoded, 16-bit LE -> BE"
	.db 0x00
___str_45:
	.ascii " - AdLib FM (OPL3): "
	.db 0x00
___str_46:
	.ascii " instruments, "
	.db 0x00
___str_47:
	.ascii " channels"
	.db 0x00
___str_48:
	.ascii " - samples converted 16->8 bit: "
	.db 0x00
___str_49:
	.ascii " (12-bit packing not implemented yet)"
	.db 0x00
___str_50:
	.ascii " - samples halved (RAM full): "
	.db 0x00
___str_51:
	.ascii "     "
	.db 0x22
	.db 0x00
___str_52:
	.db 0x22
	.db 0x00
___str_53:
	.ascii "     ... and "
	.db 0x00
___str_54:
	.ascii " more"
	.db 0x00
___str_55:
	.ascii " - long samples (>65536 frames) kept full, played in re-poin"
	.ascii "ted windows: "
	.db 0x00
___str_56:
	.ascii " - ping-pong loops unrolled to forward: "
	.db 0x00
___str_57:
	.ascii ",  played as forward loop (too long): "
	.db 0x00
___str_58:
	.ascii " - patterns truncated (>16KB packed): "
	.db 0x00
___str_59:
	.ascii " - sample RAM used: "
	.db 0x00
___str_60:
	.ascii " KB of "
	.db 0x00
___str_61:
	.ascii " KB"
	.db 0x00
___str_62:
	.ascii "  (DID NOT FIT: some samples skipped)"
	.db 0x00
___str_63:
	.ascii " - MAPPER RAM LOW: patterns from #"
	.db 0x00
___str_64:
	.ascii " not loaded"
	.db 0x00
___str_65:
	.ascii ", song cut to "
	.db 0x00
___str_66:
	.ascii " positions"
	.db 0x00
___str_67:
	.ascii " - MAPPER RAM LOW: last "
	.db 0x00
___str_68:
	.ascii " instruments not loaded"
	.db 0x00
___str_69:
	.ascii " - mapper segments used: "
	.db 0x00
___str_70:
	.ascii " x 16KB"
	.db 0x00
;trkplay.c:917: void ovl_end(void){}
;	---------------------------------
; Function ovl_end
; ---------------------------------
_ovl_end::
	ret
;trkplay.c:919: void calc_dur(void){
;	---------------------------------
; Function calc_dur
; ---------------------------------
_calc_dur::
	call	___sdcc_enter_ix
	ld	hl, #-37
	add	hl, sp
	ld	sp, hl
;trkplay.c:920: uint16_t p=0, r0=0, nr, r, c, left; uint8_t sp, bp; uint32_t tot=0, tail=0;
	xor	a, a
	ld	-33 (ix), a
	ld	-32 (ix), a
	xor	a, a
	ld	-31 (ix), a
	ld	-30 (ix), a
	xor	a, a
	ld	-10 (ix), a
	ld	-9 (ix), a
	ld	-8 (ix), a
	ld	-7 (ix), a
	xor	a, a
	ld	-29 (ix), a
	ld	-28 (ix), a
	ld	-27 (ix), a
	ld	-26 (ix), a
;trkplay.c:921: vis_clr();
	call	_vis_clr
;trkplay.c:922: sp=tempo?(uint8_t)tempo:6; bp=bpm0?(uint8_t)bpm0:125;
	ld	a, (_tempo+1)
	ld	hl, #_tempo
	or	a, (hl)
	jr	Z, 00196$
	ld	a, (_tempo+0)
	jr	00197$
00196$:
	ld	a, #0x06
00197$:
	ld	-25 (ix), a
	ld	a, (_bpm0+1)
	ld	hl, #_bpm0
	or	a, (hl)
	jr	Z, 00198$
	ld	a, (_bpm0+0)
	jr	00199$
00198$:
	ld	a, #0x7d
00199$:
	ld	-24 (ix), a
;trkplay.c:923: while(p<songlen){
00181$:
	ld	hl, #_songlen
	ld	a, -33 (ix)
	sub	a, (hl)
	ld	a, -32 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00184$
;trkplay.c:924: uint8_t pat=order[p]; uint8_t *q; int16_t jp=-1, brk=-1;
	ld	a, -33 (ix)
	ld	-2 (ix), a
	ld	a, -32 (ix)
	add	a, #0xc7
	ld	-1 (ix), a
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	ld	-3 (ix), a
	ld	-23 (ix), #0xff
	ld	-22 (ix), #0xff
	ld	-21 (ix), #0xff
	ld	-20 (ix), #0xff
;trkplay.c:925: if(pat>=npat || patseg[pat]==0xFF){ p++; r0=0; continue; }
	ld	a, -3 (ix)
	ld	-2 (ix), a
	ld	-1 (ix), #0x00
	ld	a, -33 (ix)
	add	a, #0x01
	ld	-19 (ix), a
	ld	a, -32 (ix)
	adc	a, #0x00
	ld	-18 (ix), a
	ld	hl, #_npat
	ld	a, -2 (ix)
	sub	a, (hl)
	inc	hl
	ld	a, #0x00
	sbc	a, (hl)
	jr	NC, 00101$
	ld	a, -3 (ix)
	ld	-2 (ix), a
	ld	-1 (ix), #0xc0
	ld	l, a
	ld	h, #0xc0
	ld	a, (hl)
	inc	a
	jr	NZ, 00102$
00101$:
	ld	a, -19 (ix)
	ld	-33 (ix), a
	ld	a, -18 (ix)
	ld	-32 (ix), a
	xor	a, a
	ld	-31 (ix), a
	ld	-30 (ix), a
	jp	00181$
00102$:
;trkplay.c:926: pat_map(pat); q=P2+patoff[pat]; left=patsize[pat]; nr=patrows[pat];
	ld	a, -3 (ix)
	call	_pat_map
	ld	e, -3 (ix)
	ld	d, #0x00
	ex	de, hl
	add	hl, hl
	ex	de, hl
	ld	hl, #0xc100
	add	hl, de
	ld	a, (hl)
	inc	hl
	ld	c, (hl)
	ld	-6 (ix), a
	ld	a, c
	add	a, #0x80
	ld	-5 (ix), a
	ld	hl, #0xc500
	add	hl, de
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	iy, #0xc300
	add	iy, de
	ld	a, 0 (iy)
	ld	-17 (ix), a
	ld	a, 1 (iy)
	ld	-16 (ix), a
;trkplay.c:927: for(r=0;r<nr && left;r++){
	xor	a, a
	ld	-4 (ix), a
	ld	-3 (ix), a
	ld	de, #0x0000
00190$:
	ld	a, e
	sub	a, -17 (ix)
	ld	a, d
	sbc	a, -16 (ix)
	jp	NC, 00250$
	ld	a, b
	or	a, c
	jp	Z, 00250$
;trkplay.c:928: uint8_t pdel=0;
	ld	-15 (ix), #0x00
;trkplay.c:929: for(c=0;c<nch && left;c++){
	ld	a, e
	sub	a, -31 (ix)
	ld	a, d
	sbc	a, -30 (ix)
	ld	a, #0x00
	rla
	ld	-14 (ix), a
	ld	-13 (ix), a
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00187$:
	ld	hl, #_nch
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	jp	NC, 00155$
	ld	a, b
	or	a, c
	jp	Z, 00155$
;trkplay.c:930: uint8_t fx=0, par=0, b=*q++; left--;
	ld	-11 (ix), #0x00
	ld	-12 (ix), #0x00
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	inc	-6 (ix)
	jr	NZ, 00554$
	inc	-5 (ix)
00554$:
	dec	bc
;trkplay.c:931: if(b&0x80){
	bit	7, a
	jr	Z, 00115$
;trkplay.c:932: if(b&1){ q++; left--; }
	bit	0, a
	jr	Z, 00105$
	inc	-6 (ix)
	jr	NZ, 00557$
	inc	-5 (ix)
00557$:
	dec	bc
00105$:
;trkplay.c:933: if(b&2){ q++; left--; }
	bit	1, a
	jr	Z, 00107$
	inc	-6 (ix)
	jr	NZ, 00559$
	inc	-5 (ix)
00559$:
	dec	bc
00107$:
;trkplay.c:934: if(b&4){ q++; left--; }
	bit	2, a
	jr	Z, 00109$
	inc	-6 (ix)
	jr	NZ, 00561$
	inc	-5 (ix)
00561$:
	dec	bc
00109$:
;trkplay.c:935: if(b&8){ fx=*q++; left--; }
	bit	3, a
	jr	Z, 00111$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	push	af
	ld	a, (hl)
	ld	-11 (ix), a
	pop	af
	inc	-6 (ix)
	jr	NZ, 00563$
	inc	-5 (ix)
00563$:
	dec	bc
00111$:
;trkplay.c:936: if(b&16){ par=*q++; left--; }
	bit	4, a
	jr	Z, 00116$
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	ld	a, (hl)
	ld	-12 (ix), a
	inc	-6 (ix)
	jr	NZ, 00565$
	inc	-5 (ix)
00565$:
	dec	bc
	jr	00116$
00115$:
;trkplay.c:937: } else { fx=q[2]; par=q[3]; q+=4; left-=4; }
	ld	l, -6 (ix)
	ld	h, -5 (ix)
	inc	hl
	inc	hl
	ld	a, (hl)
	ld	-11 (ix), a
	ld	a, -6 (ix)
	ld	iyl, a
	ld	a, -5 (ix)
	ld	iyh, a
	ld	a, 3 (iy)
	ld	-12 (ix), a
	ld	a, -6 (ix)
	add	a, #0x04
	ld	-6 (ix), a
	jr	NC, 00566$
	inc	-5 (ix)
00566$:
	ld	a, c
	add	a, #0xfc
	ld	c, a
	ld	a, b
	adc	a, #0xff
	ld	b, a
00116$:
;trkplay.c:938: if(r<r0) continue;
	ld	a, -13 (ix)
	or	a, a
	jp	NZ, 00154$
;trkplay.c:939: if(fx==0x0F){ if(par){ if(par<32) sp=par; else bp=par; } else if(g_fmt==1) goto done; }
	ld	a, -12 (ix)
	sub	a, #0x20
	ld	a, #0x00
	rla
	ld	l, a
	ld	a, -11 (ix)
	sub	a, #0x0f
	jr	NZ, 00152$
	ld	a, -12 (ix)
	or	a, a
	jr	Z, 00125$
	ld	a, l
	or	a, a
	jr	Z, 00120$
	ld	a, -12 (ix)
	ld	-25 (ix), a
	jp	00154$
00120$:
	ld	a, -12 (ix)
	ld	-24 (ix), a
	jp	00154$
00125$:
	ld	a, (_g_fmt+0)
	dec	a
	jp	Z, 00184$
	jp	00154$
00152$:
;trkplay.c:940: else if(fx==0x22 && par) sp=par;
	ld	a, -11 (ix)
	sub	a, #0x22
	jr	NZ, 00148$
	ld	a, -12 (ix)
	or	a, a
	jr	Z, 00148$
	ld	a, -12 (ix)
	ld	-25 (ix), a
	jp	00154$
00148$:
;trkplay.c:943: else if(par&15){ uint8_t d=par&15; if(par&16) bp=(uint16_t)bp+d>255?255:bp+d; else bp=bp>32+d?bp-d:32; }
	ld	a, -12 (ix)
	and	a, #0x0f
	ld	h, a
;trkplay.c:941: else if(fx==0x23){
	ld	a, -11 (ix)
	sub	a, #0x23
	jr	NZ, 00145$
;trkplay.c:942: if(par>=32) bp=par;
	bit	0, l
	jr	NZ, 00133$
	ld	a, -12 (ix)
	ld	-24 (ix), a
	jp	00154$
00133$:
;trkplay.c:943: else if(par&15){ uint8_t d=par&15; if(par&16) bp=(uint16_t)bp+d>255?255:bp+d; else bp=bp>32+d?bp-d:32; }
	ld	a, -12 (ix)
	and	a, #0x0f
	jp	Z, 00154$
	ld	-11 (ix), h
	bit	4, -12 (ix)
	jr	Z, 00128$
	ld	a, -11 (ix)
	ld	l, #0x00
	ld	h, -24 (ix)
	ld	iyl, #0x00
	add	a, h
	ld	h, a
	jr	NC, 00576$
	inc	l
00576$:
	ld	a, #0xff
	cp	a, h
	ld	a, #0x00
	sbc	a, l
	jr	NC, 00200$
	ld	a, #0xff
	jr	00201$
00200$:
	ld	a, -11 (ix)
	add	a, -24 (ix)
00201$:
	ld	-24 (ix), a
	jr	00154$
00128$:
	ld	a, -11 (ix)
	add	a, #0x20
	ld	l, a
	ld	h, -24 (ix)
	ld	a, l
	sub	a, h
	jr	NC, 00202$
	ld	a, -24 (ix)
	sub	a, -11 (ix)
	jr	00203$
00202$:
	ld	a, #0x20
00203$:
	ld	-24 (ix), a
	jr	00154$
00145$:
;trkplay.c:945: else if(fx==0x0B) jp=par;
	ld	a, -11 (ix)
	sub	a, #0x0b
	jr	NZ, 00142$
	ld	a, -12 (ix)
	ld	-23 (ix), a
	ld	-22 (ix), #0x00
	jr	00154$
00142$:
;trkplay.c:946: else if(fx==0x0D) brk=(int16_t)((par>>4)*10+(par&15));
	ld	a, -11 (ix)
	sub	a, #0x0d
	jr	NZ, 00139$
	ld	a, -12 (ix)
	rlca
	rlca
	rlca
	rlca
	and	a, #0x0f
	ld	l, a
	ld	h, #0x00
	push	de
	ld	e, l
	ld	d, h
	add	hl, hl
	add	hl, hl
	add	hl, de
	add	hl, hl
	pop	de
	ld	a, -12 (ix)
	ld	iyl, #0x00
	and	a, #0x0f
	ld	iyl, #0x00
	add	a, l
	ld	l, a
	ld	a, iyl
	adc	a, h
	ld	-21 (ix), l
	ld	-20 (ix), a
	jr	00154$
00139$:
;trkplay.c:947: else if(fx==0x0E && (par&0xF0)==0xE0) pdel=par&15;
	ld	a, -11 (ix)
	sub	a, #0x0e
	jr	NZ, 00154$
	ld	a, -12 (ix)
	and	a, #0xf0
	sub	a, #0xe0
	jr	NZ, 00154$
	ld	-15 (ix), h
00154$:
;trkplay.c:929: for(c=0;c<nch && left;c++){
	inc	-2 (ix)
	jp	NZ, 00187$
	inc	-1 (ix)
	jp	00187$
00155$:
;trkplay.c:949: if(r<r0) continue;
	ld	a, -14 (ix)
	or	a, a
	jp	NZ, 00169$
;trkplay.c:950: { uint32_t rms=(2500UL*(uint32_t)sp*(uint32_t)(pdel+1))/(uint32_t)bp;
	ld	l, -25 (ix)
	ld	h, #0x00
	ld	iy, #0x0000
	push	bc
	push	de
	push	iy
	push	hl
	ld	de, #0x09c4
	ld	hl, #0x0000
	call	__mullong
	pop	af
	pop	af
	push	de
	pop	iy
	pop	de
	pop	bc
	ld	a, -15 (ix)
	inc	a
	ld	-14 (ix), a
	xor	a, a
	ld	-13 (ix), a
	ld	-12 (ix), a
	ld	-11 (ix), a
	push	bc
	push	de
	push	hl
	ld	hl, #0x0
	ex	(sp), hl
	push	hl
	ld	l, -14 (ix)
	ld	h, #0x00
	ex	(sp), hl
	push	iy
	pop	de
	call	__mullong
	pop	af
	pop	af
	push	de
	pop	iy
	pop	de
	pop	bc
	ld	a, -24 (ix)
	ld	-14 (ix), a
	xor	a, a
	ld	-13 (ix), a
	ld	-12 (ix), a
	ld	-11 (ix), a
	push	bc
	push	de
	push	hl
	ld	hl, #0x0
	ex	(sp), hl
	push	hl
	ld	l, -14 (ix)
	ld	h, #0x00
	ex	(sp), hl
	push	iy
	pop	de
;trkplay.c:951: if(!loopf && tl_pos!=0xFF && (p>tl_pos || (p==tl_pos && r>tl_row))){
	call	__divulong
	pop	af
	pop	af
	ld	-37 (ix), e
	ld	-36 (ix), d
	ld	-35 (ix), l
	ld	-34 (ix), h
	pop	de
	pop	bc
	ld	a, (_loopf+0)
	or	a, a
	jp	NZ, 00161$
	ld	a, (_tl_pos+0)
	inc	a
	jp	Z, 00161$
	ld	a, (_tl_pos)
	ld	l, a
	ld	h, #0x00
	ld	a, l
	sub	a, -33 (ix)
	ld	a, h
	sbc	a, -32 (ix)
	jr	C, 00160$
	ld	a, l
	sub	a, -33 (ix)
	jp	NZ, 00161$
	ld	a, h
	sub	a, -32 (ix)
	jp	NZ, 00161$
	ld	a, (_tl_row)
	ld	l, a
	xor	a, a
	ld	h, a
	sbc	hl, de
	jp	NC, 00161$
00160$:
;trkplay.c:952: if(tail+rms>=5000UL){ tot+=5000UL-tail; goto done; }
	ld	a, -29 (ix)
	add	a, -37 (ix)
	ld	-14 (ix), a
	ld	a, -28 (ix)
	adc	a, -36 (ix)
	ld	-13 (ix), a
	ld	a, #0x00
	adc	a, -35 (ix)
	ld	-12 (ix), a
	ld	a, #0x00
	adc	a, -34 (ix)
	ld	-11 (ix), a
	ld	a, -14 (ix)
	sub	a, #0x88
	ld	a, -13 (ix)
	sbc	a, #0x13
	ld	a, -12 (ix)
	sbc	a, #0x00
	ld	a, -11 (ix)
	sbc	a, #0x00
	jr	C, 00159$
	ld	a, #0x88
	sub	a, -29 (ix)
	ld	c, a
	ld	a, #0x13
	sbc	a, -28 (ix)
	ld	b, a
	ld	a, #0x00
	sbc	a, -27 (ix)
	ld	e, a
	sbc	a, a
	sub	a, -26 (ix)
	ld	d, a
	ld	a, c
	add	a, -10 (ix)
	ld	-10 (ix), a
	ld	a, b
	adc	a, -9 (ix)
	ld	-9 (ix), a
	ld	a, e
	adc	a, -8 (ix)
	ld	-8 (ix), a
	ld	a, d
	adc	a, -7 (ix)
	ld	-7 (ix), a
	jp	00184$
00159$:
;trkplay.c:953: tail+=rms;
	push	de
	push	bc
	ld	hl, #12
	add	hl, sp
	ex	de, hl
	ld	hl, #27
	add	hl, sp
	ld	bc, #4
	ldir
	pop	bc
	pop	de
00161$:
;trkplay.c:955: tot+=rms;
	ld	a, -37 (ix)
	add	a, -10 (ix)
	ld	-10 (ix), a
	ld	a, -36 (ix)
	adc	a, -9 (ix)
	ld	-9 (ix), a
	ld	a, -35 (ix)
	adc	a, -8 (ix)
	ld	-8 (ix), a
	ld	a, -34 (ix)
	adc	a, -7 (ix)
	ld	-7 (ix), a
;trkplay.c:957: if(jp>=0 || brk>=0){ r++; break; }
	ld	h, -22 (ix)
	bit	7, h
	jr	Z, 00166$
	ld	a, -21 (ix)
	ld	-2 (ix), a
	ld	a, -20 (ix)
	ld	-1 (ix), a
	bit	7, -1 (ix)
	jr	NZ, 00169$
00166$:
	inc	-4 (ix)
	jr	NZ, 00250$
	inc	-3 (ix)
	jr	00250$
00169$:
;trkplay.c:927: for(r=0;r<nr && left;r++){
	inc	de
	ld	-4 (ix), e
	ld	-3 (ix), d
	jp	00190$
00250$:
	ld	c, -31 (ix)
	ld	b, -30 (ix)
00192$:
;trkplay.c:959: for(;r0<r;r0++) vis_set((uint8_t)p,(uint8_t)r0);
	ld	a, c
	sub	a, -4 (ix)
	ld	a, b
	sbc	a, -3 (ix)
	jr	NC, 00171$
	ld	l, c
	ld	a, -33 (ix)
	push	bc
	call	_vis_set
	pop	bc
	inc	bc
	jr	00192$
00171$:
;trkplay.c:960: if(jp>=0){
	ld	l, -22 (ix)
;trkplay.c:957: if(jp>=0 || brk>=0){ r++; break; }
	ld	h, -20 (ix)
;trkplay.c:961: p=(uint16_t)jp; r0=brk>=0?(uint16_t)brk:0;
	ld	c, -21 (ix)
	ld	b, -20 (ix)
	ld	a, h
	rlca
	and	a,#0x01
	ld	e, a
;trkplay.c:960: if(jp>=0){
	bit	7, l
	jr	NZ, 00179$
;trkplay.c:961: p=(uint16_t)jp; r0=brk>=0?(uint16_t)brk:0;
	ld	a, -23 (ix)
	ld	-33 (ix), a
	ld	a, -22 (ix)
	ld	-32 (ix), a
	bit	0, e
	jr	Z, 00205$
	ld	bc, #0x0000
00205$:
	ld	-31 (ix), c
	ld	-30 (ix), b
;trkplay.c:962: if(p>=songlen) break;
	ld	hl, #_songlen
	ld	a, -33 (ix)
	sub	a, (hl)
	ld	a, -32 (ix)
	inc	hl
	sbc	a, (hl)
	jr	NC, 00184$
;trkplay.c:963: if(r0>=patrows[order[p]]) r0=0;
	ld	l, -33 (ix)
	ld	a, -32 (ix)
	add	a, #0xc7
	ld	h, a
	ld	l, (hl)
	xor	a, a
	ld	h, a
	add	hl, hl
	ld	bc, #0xc300
	add	hl, bc
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	ld	a, -31 (ix)
	sub	a, c
	ld	a, -30 (ix)
	sbc	a, b
	jr	C, 00175$
	xor	a, a
	ld	-31 (ix), a
	ld	-30 (ix), a
00175$:
;trkplay.c:964: if(vis_tst((uint8_t)p,(uint8_t)r0)) break;
	ld	l, -31 (ix)
	ld	a, -33 (ix)
	call	_vis_tst
	or	a, a
	jp	Z, 00181$
	jr	00184$
00179$:
;trkplay.c:966: p++; r0=brk>=0?(uint16_t)brk:0;
	ld	a, -19 (ix)
	ld	-33 (ix), a
	ld	a, -18 (ix)
	ld	-32 (ix), a
	bit	0, e
	jr	NZ, 00206$
	ld	a, c
	ld	d, b
	jr	00207$
00206$:
	xor	a, a
	ld	d, a
00207$:
	ld	-31 (ix), a
	ld	-30 (ix), d
	jp	00181$
;trkplay.c:969: done:
00184$:
;trkplay.c:970: song_secs=(uint16_t)((tot+500UL)/1000UL);
	ld	a, -10 (ix)
	add	a, #0xf4
	ld	e, a
	ld	a, -9 (ix)
	adc	a, #0x01
	ld	d, a
	ld	a, -8 (ix)
	adc	a, #0x00
	ld	l, a
	ld	a, -7 (ix)
	adc	a, #0x00
	ld	bc, #0x0000
	push	bc
	ld	bc, #0x03e8
	push	bc
	ld	h, a
	call	__divulong
	pop	af
	pop	af
	ld	(_song_secs), de
;trkplay.c:971: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:973: static void set_tempo(uint16_t b){ bpm=b; tper=(uint16_t)(639223UL/b); g_bpm=(uint8_t)b; }
;	---------------------------------
; Function set_tempo
; ---------------------------------
_set_tempo:
	ld	(_bpm), hl
	ld	c, l
	ld	b, h
	xor	a, a
	ld	d, a
	push	hl
	ld	e, a
	push	de
	push	bc
	ld	de, #0xc0f7
	ld	hl, #0x0009
	call	__divulong
	pop	af
	pop	af
	pop	hl
	ld	(_tper), de
	ld	a, l
	ld	(#_g_bpm), a
	ret
;trkplay.c:1006: static void vram_str(uint16_t addr, const char *s){
;	---------------------------------
; Function vram_str
; ---------------------------------
_vram_str:
	ld	a, l
;trkplay.c:1007: __asm__("di");
	di
;trkplay.c:1008: VDPC=(uint8_t)addr; VDPC=(uint8_t)(addr>>8)|0x40;
	out	(_VDPC), a
	ld	a, h
	or	a, #0x40
	out	(_VDPC), a
;trkplay.c:1009: while(*s) VDPD=*s++;
00101$:
	ld	a, (de)
	or	a, a
	jr	Z, 00103$
	out	(_VDPD), a
	inc	de
	jr	00101$
00103$:
;trkplay.c:1010: __asm__("ei");
	ei
;trkplay.c:1011: }
	ret
;trkplay.c:1014: extern void status(void); extern void do_tick(void); extern void next_row(void); extern void open_pattern(void); extern void ch_loop(uint16_t a) __sdcccall(0); void chan_tick_s(uint16_t c) __sdcccall(0){ chan_tick((uint8_t)c); }
;	---------------------------------
; Function chan_tick_s
; ---------------------------------
_chan_tick_s::
	ld	hl, #2
	add	hl, sp
	ld	a, (hl)
	jp	_chan_tick
;trkplay.c:1015: static uint16_t timer(void){ uint8_t h,l,h2; do{ h=TMRH; l=TMRL; h2=TMRH; }while(h!=h2); return ((uint16_t)h<<8)|l; }
;	---------------------------------
; Function timer
; ---------------------------------
_timer:
00101$:
	in	a, (_TMRH)
	ld	d, a
	in	a, (_TMRL)
	ld	c, a
	in	a, (_TMRH)
	sub	a, d
	jr	NZ, 00101$
	ld	e, c
	ret
;trkplay.c:1017: static void kilbuf(void){ __asm__("di"); *(uint16_t*)0xF3FA=*(uint16_t*)0xF3F8; __asm__("ei"); }
;	---------------------------------
; Function kilbuf
; ---------------------------------
_kilbuf:
	di
	ld	hl, (#0xf3f8)
	ld	(0xf3fa), hl
	ei
	ret
;trkplay.c:1018: static void silence(void){ uint8_t c; __asm__("ei"); memend(); for(c=0;c<9;c++){ fmw0(0xB0+c,0); fmw(0xB0+c,0); } ow(0xF8,0x3F); for(c=0;c<NHW;c++){ ow(0x68+c,0x40); ow(0x50+c,0xFF); } for(c=0;c<NHW;c++) ow(0x68+c,0x00); memend(); }
;	---------------------------------
; Function silence
; ---------------------------------
_silence:
	ei
	call	_memend
	ld	c, #0x00
00104$:
	ld	a, c
	add	a, #0xb0
	ld	b, a
	push	bc
	ld	l, #0x00
	ld	a, b
	call	_fmw0
	pop	bc
	push	bc
	ld	l, #0x00
	ld	a, b
	call	_fmw
	pop	bc
	inc	c
	ld	a, c
	sub	a, #0x09
	jr	C, 00104$
	ld	l, #0x3f
	ld	a, #0xf8
	call	_ow
	ld	c, #0x00
00106$:
	ld	b, c
	ld	a, b
	add	a, #0x68
	push	bc
	ld	l, #0x40
	call	_ow
	pop	bc
	ld	a, b
	add	a, #0x50
	push	bc
	ld	l, #0xff
	call	_ow
	pop	bc
	inc	c
	ld	a, c
	sub	a, #0x18
	jr	C, 00106$
	ld	c, #0x00
00108$:
	ld	a, c
	add	a, #0x68
	push	bc
	ld	l, #0x00
	call	_ow
	pop	bc
	inc	c
	ld	a, c
	sub	a, #0x18
	jr	C, 00108$
	jp	_memend
;trkplay.c:1020: static void cleanup(void){ uint8_t w=0, r=0; uint16_t t0=timer(), t;
;	---------------------------------
; Function cleanup
; ---------------------------------
_cleanup:
	call	___sdcc_enter_ix
	push	af
	push	af
	ld	-2 (ix), #0x00
	call	_timer
	inc	sp
	inc	sp
	push	de
;trkplay.c:1021: DB('A'); silence(); vis_vdp(0); DB('B'); put_p1(orig_p1); DB('C'); put_p2(orig_p2); DB('D'); __asm__("ei");
	call	_silence
	xor	a, a
	call	_vis_vdp
	ld	a, (_orig_p1)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p1
	pop	af
	ld	a, (_orig_p2)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p2
	pop	af
	ei
;trkplay.c:1023: while(w<8){ t=timer(); if(t<t0) w++; t0=t; if(esc()) r=0; else if(++r>200) break; { uint16_t d=timer(); while((uint16_t)(timer()-d)<64); } }
	ld	-1 (ix), #0x00
00111$:
	ld	a, -1 (ix)
	sub	a, #0x08
	jr	NC, 00113$
	call	_timer
	ld	a, e
	sub	a, -4 (ix)
	ld	a, d
	sbc	a, -3 (ix)
	jr	NC, 00102$
	inc	-1 (ix)
00102$:
	inc	sp
	inc	sp
	push	de
	call	_esc
	or	a, a
	jr	Z, 00106$
	ld	-2 (ix), #0x00
	jr	00107$
00106$:
	inc	-2 (ix)
	ld	a, #0xc8
	sub	a, -2 (ix)
	jr	C, 00113$
00107$:
	call	_timer
00108$:
	push	de
	call	_timer
	ex	de, hl
	pop	de
	cp	a, a
	sbc	hl, de
	ld	a, l
	sub	a, #0x40
	ld	a, h
	sbc	a, #0x00
	jr	NC, 00111$
	jr	00108$
00113$:
;trkplay.c:1024: DB('E'); kilbuf(); DB('F'); if(fh!=0xFF){ fclose_(); fh=0xFF; } DB('G');
	call	_kilbuf
	ld	a, (_fh+0)
	inc	a
	jr	Z, 00115$
	call	_fclose_
	ld	hl, #_fh
	ld	(hl), #0xff
00115$:
;trkplay.c:1027: if(cpu0!=0xFF){ set_cpu(cpu0|0x80); } DB('I');
	ld	a, (_cpu0+0)
	inc	a
	jr	Z, 00118$
	ld	a, (_cpu0)
	ld	c, a
	set	7, c
	xor	a, a
	ld	b, a
	push	bc
	call	_set_cpu
	pop	af
00118$:
;trkplay.c:1031: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1053: static uint8_t fs_fmt(char *n){ while(*n && *n!='.') n++; if(!*n) return 0; n++;
;	---------------------------------
; Function fs_fmt
; ---------------------------------
_fs_fmt:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	af
00102$:
	ld	c, (hl)
	ex	de, hl
	inc	de
	ld	a, c
	or	a, a
	jr	Z, 00104$
	ld	a, c
	sub	a, #0x2e
	jr	Z, 00104$
	ex	de, hl
	jr	00102$
00104$:
	ld	a, c
	or	a,a
	jr	Z, 00121$
;trkplay.c:1054: if(n[0]=='M'&&n[1]=='O'&&n[2]=='D'&&!n[3]) return 1; if(n[0]=='S'&&n[1]=='3'&&n[2]=='M'&&!n[3]) return 2; if(n[0]=='X'&&n[1]=='M'&&!n[2]) return 3; return 0; }
	ld	a, (de)
	ld	c, a
	ld	l, e
	ld	h, d
	inc	hl
	ex	(sp), hl
	ld	hl, #0x0002
	add	hl, de
	ld	-2 (ix), l
	ld	-1 (ix), h
	inc	de
	inc	de
	inc	de
	ld	a, c
	sub	a, #0x4d
	jr	NZ, 00108$
	pop	hl
	push	hl
	ld	a, (hl)
	sub	a, #0x4f
	jr	NZ, 00108$
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	sub	a, #0x44
	jr	NZ, 00108$
	ld	a, (de)
	or	a, a
	jr	NZ, 00108$
	ld	a, #0x01
	jr	00121$
00108$:
	ld	a, c
	sub	a, #0x53
	jr	NZ, 00113$
	pop	hl
	push	hl
	ld	a, (hl)
	sub	a, #0x33
	jr	NZ, 00113$
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	a, (hl)
	sub	a, #0x4d
	jr	NZ, 00113$
	ld	a, (de)
	or	a, a
	jr	NZ, 00113$
	ld	a, #0x02
	jr	00121$
00113$:
	ld	a, c
	sub	a, #0x58
	jr	NZ, 00118$
	pop	hl
	push	hl
	ld	a, (hl)
	sub	a, #0x4d
	jr	NZ, 00118$
	pop	bc
	pop	hl
	push	hl
	push	bc
	ld	a, (hl)
	or	a, a
	ld	a, #0x03
	jr	Z, 00121$
00118$:
	xor	a, a
00121$:
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1055: static int8_t fs_cmp(uint8_t *a, uint8_t *b){ uint8_t n=14; while(--n && *a==*b){ if(!*a) return 0; a++; b++; } return *a<*b?-1:(*a>*b?1:0); }
;	---------------------------------
; Function fs_cmp
; ---------------------------------
_fs_cmp:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	af
	push	af
	dec	sp
	ld	c, l
	ld	b, h
	inc	sp
	inc	sp
	push	de
	ld	-5 (ix), c
	ld	-4 (ix), b
	ld	a, -7 (ix)
	ld	-3 (ix), a
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	-1 (ix), #0x0e
00104$:
	dec	-1 (ix)
	jr	Z, 00106$
	pop	de
	pop	hl
	push	hl
	push	de
	ld	a, (hl)
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	e, (hl)
	cp	a, e
	jr	NZ, 00106$
	or	a,a
	jr	Z, 00107$
	inc	-5 (ix)
	jr	NZ, 00157$
	inc	-4 (ix)
00157$:
	pop	hl
	pop	bc
	push	bc
	push	hl
	inc	-3 (ix)
	jr	NZ, 00158$
	inc	-2 (ix)
00158$:
	ld	a, -3 (ix)
	ld	-7 (ix), a
	ld	a, -2 (ix)
	ld	-6 (ix), a
	jr	00104$
00106$:
	ld	a, (bc)
	ld	e, a
	pop	hl
	push	hl
	ld	c, (hl)
	ld	a, e
	sub	a, c
	jr	NC, 00109$
	ld	a, #0xff
	jr	00110$
00109$:
	ld	a, c
	sub	a, e
	jr	NC, 00111$
	ld	a, #0x01
	jr	00112$
00111$:
	xor	a, a
00112$:
00110$:
00107$:
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1056: static void fs_scan(void){ uint16_t i, j; uint8_t *e, k, t[16];
;	---------------------------------
; Function fs_scan
; ---------------------------------
_fs_scan:
	call	___sdcc_enter_ix
	ld	hl, #-20
	add	hl, sp
	ld	sp, hl
;trkplay.c:1057: fs_n=0; FSN[0]='*'; FSN[1]='.'; FSN[2]='*'; FSN[3]=0;
	ld	hl, #0x0000
	ld	(0x7f04), hl
	ld	hl, #0xbf80
	ld	(hl), #0x2a
	ld	l, #0x81
	ld	(hl), #0x2e
	ld	l, #0x82
	ld	(hl), #0x2a
	ld	l, #0x83
	ld	(hl), #0x00
;trkplay.c:1058: if(dosix(0x40,(uint16_t)FSN,0x10,(uint16_t)FIB)==0) do{ char *nm=(char*)FIB+1;
	ld	l, #0x00
	push	hl
	ld	hl, #0x0010
	push	hl
	ld	hl, #0xbf80
	push	hl
	ld	hl, #0x0040
	push	hl
	call	_dosix
	pop	af
	pop	af
	pop	af
	pop	af
	ld	a, l
	or	a, a
	jp	NZ, 00159$
00116$:
	ld	bc, #0xbf01
;trkplay.c:1059: if(FIB[14]&0x10){ if(nm[0]=='.' && !nm[1]) continue; k=nm[0]=='.'?0:1; }
	ld	a, (#0xbf0e)
	bit	4, a
	jr	Z, 00148$
	ld	a, (#0xbf01)
	sub	a, #0x2e
	jr	NZ, 00102$
	ld	a, (#0xbf02)
	or	a, a
	jp	Z, 00117$
00102$:
	ld	a, (bc)
	sub	a, #0x2e
	jr	NZ, 00138$
	xor	a, a
	jr	00139$
00138$:
	ld	a, #0x01
00139$:
	ld	-1 (ix), a
	jr	00112$
;trkplay.c:1060: else { char *c=nm; for(;*c;c++) if(*c>='a'&&*c<='z') *c-=32; if(!fs_fmt(nm)) continue; k=2; }
00148$:
	ld	hl, #0xbf01
00129$:
	ld	a, (hl)
	or	a, a
	jr	Z, 00107$
	cp	a, #0x61
	jr	C, 00130$
	cp	a, #0x7b
	jr	NC, 00130$
	add	a, #0xe0
	ld	(hl), a
00130$:
	inc	hl
	jr	00129$
00107$:
	push	bc
	ld	l, c
	ld	h, b
	call	_fs_fmt
	pop	bc
	or	a, a
	jp	Z, 00117$
	ld	-1 (ix), #0x02
00112$:
;trkplay.c:1061: if(fs_n>=FSMAX) break;
	ld	hl, (#0x7f04)
	ld	e, l
	ld	d, h
	ld	a, e
	sub	a, #0xe8
	ld	a, d
	sbc	a, #0x03
	jp	NC, 00159$
;trkplay.c:1062: e=FSE+(fs_n<<4); e[0]=k; for(j=0;j<13;j++) e[1+j]=nm[j]; e[13]=0;
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	e, l
	ld	a, h
	add	a, #0x80
	ld	d, a
	ld	a, -1 (ix)
	ld	(de), a
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00131$:
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	inc	hl
	add	hl, de
	ld	a, -2 (ix)
	ld	iyl, a
	ld	a, -1 (ix)
	ld	iyh, a
	add	iy, bc
	ld	a, 0 (iy)
	ld	(hl), a
	inc	-2 (ix)
	jr	NZ, 00284$
	inc	-1 (ix)
00284$:
	ld	a, -2 (ix)
	ld	h, -1 (ix)
	sub	a, #0x0d
	ld	a, h
	sbc	a, #0x00
	jr	C, 00131$
	ld	hl, #0x000d
	add	hl, de
	ld	(hl), #0x00
;trkplay.c:1063: { uint32_t z=*(uint32_t*)(FIB+21); z=(z+1023)>>10; *(uint16_t*)(e+14)=z>65535UL?65535:(uint16_t)z; }
	ld	hl, #0xbf15
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	inc	hl
	ld	a, (hl)
	dec	hl
	ld	l, (hl)
	ld	h, a
	ld	a, c
	add	a, #0xff
	ld	a, b
	adc	a, #0x03
	ld	b, a
	jr	NC, 00285$
	inc	hl
00285$:
	ld	-4 (ix), b
	ld	-3 (ix), l
	ld	-2 (ix), h
	ld	-1 (ix), #0x00
	ld	b, #0x02
00286$:
	srl	-2 (ix)
	rr	-3 (ix)
	rr	-4 (ix)
	djnz	00286$
	ld	hl, #0x000e
	add	hl, de
	ex	de, hl
	ld	a, #0xff
	cp	a, -4 (ix)
	sbc	a, -3 (ix)
	ld	a, #0x00
	sbc	a, -2 (ix)
	jr	NC, 00140$
	ld	bc, #0xffff
	jr	00141$
00140$:
	ld	c, -4 (ix)
	ld	b, -3 (ix)
00141$:
	ld	a, c
	ld	(de), a
	inc	de
	ld	a, b
	ld	(de), a
;trkplay.c:1064: fs_n++;
	ld	hl, (#0x7f04)
	inc	hl
	ld	(0x7f04), hl
00117$:
;trkplay.c:1065: } while(dosix(0x41,0,0,(uint16_t)FIB)==0);
	ld	hl, #0xbf00
	push	hl
	ld	h, l
	push	hl
	push	hl
	ld	l, #0x41
	push	hl
	call	_dosix
	pop	af
	pop	af
	pop	af
	pop	af
	ld	a, l
	or	a, a
	jp	Z, 00116$
;trkplay.c:1066: for(i=1;i<fs_n;i++){ memcpy(t,FSE+(i<<4),16); j=i; while(j && fs_cmp(FSE+((j-1)<<4),t)>0){ memcpy(FSE+(j<<4),FSE+((j-1)<<4),16); j--; } memcpy(FSE+(j<<4),t,16); }
00159$:
	ld	bc, #0x0001
00134$:
	ld	hl, (#0x7f04)
	ld	a, c
	sub	a, l
	ld	a, b
	sbc	a, h
	jp	NC, 00125$
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	a, h
	add	a, #0x80
	push	bc
	ex	de, hl
	ld	hl, #2
	add	hl, sp
	ex	de, hl
	ld	h, a
	ld	bc, #0x0010
	ldir
	pop	bc
	ld	l, c
	ld	h, b
00122$:
	ld	e, l
	ld	d, h
	ex	de, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ex	de, hl
	ld	-4 (ix), e
	ld	a, d
	add	a, #0x80
	ld	-3 (ix), a
	ld	a, h
	or	a, l
	jr	Z, 00124$
	ld	e, l
	ld	d, h
	dec	de
	ex	de, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ex	de, hl
	ld	-2 (ix), e
	ld	-1 (ix), d
	ld	iy, #0x8000
	ld	e, -2 (ix)
	ld	d, -1 (ix)
	add	iy, de
	push	hl
	push	bc
	ex	de, hl
	ld	hl, #4
	add	hl, sp
	push	iy
	ex	de, hl
	pop	hl
	call	_fs_cmp
	ld	e, a
	pop	bc
	pop	hl
	xor	a, a
	sub	a, e
	jp	PO, 00288$
	xor	a, #0x80
00288$:
	jp	P, 00124$
	ld	e, -2 (ix)
	ld	a, -1 (ix)
	add	a, #0x80
	push	hl
	push	bc
	ld	l, e
	ld	h, a
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	bc, #0x0010
	ldir
	pop	bc
	pop	hl
	dec	hl
	jr	00122$
00124$:
	push	bc
	ld	e, -4 (ix)
	ld	d, -3 (ix)
	ld	hl, #2
	add	hl, sp
	ld	bc, #0x0010
	ldir
	pop	bc
	inc	bc
	jp	00134$
00125$:
;trkplay.c:1067: R.b=0; R.de=(uint16_t)FSP; if(bdos(0x59,&R)) FSP[0]=0;
	ld	hl, #_R + 1
	ld	(hl), #0x00
	ld	hl, #0xbf40
	ld	((_R + 2)), hl
	ld	bc, #_R
	push	bc
	push	bc
	ld	hl, #0x0059
	push	hl
	call	_bdos
	pop	af
	pop	af
	pop	bc
	ld	a, h
	or	a, l
	jr	Z, 00127$
	ld	hl, #0xbf40
	ld	(hl), #0x00
00127$:
;trkplay.c:1068: bdos(0x19,&R); fs_drv=(uint8_t)R.hl;
	push	bc
	ld	hl, #0x0019
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	a, (#_R + 4)
	ld	(#0x7f06),a
;trkplay.c:1069: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1070: static uint8_t fs_num(char *d, uint16_t v){ char b[6]; uint8_t i=5, n=0; do{ b[--i]='0'+v%10; v/=10; }while(v); while(i<5) d[n++]=b[i++]; return n; }
;	---------------------------------
; Function fs_num
; ---------------------------------
_fs_num:
	push	ix
	ld	ix,#0
	add	ix,sp
	ld	iy, #-9
	add	iy, sp
	ld	sp, iy
	ld	-3 (ix), l
	ld	-2 (ix), h
	ld	c, e
	ld	b, d
	ld	-1 (ix), #0x05
00101$:
	dec	-1 (ix)
	ld	e, -1 (ix)
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	push	hl
	push	bc
	ld	de, #0x000a
	ld	l, c
	ld	h, b
	call	__moduint
	pop	bc
	pop	hl
	ld	a, e
	add	a, #0x30
	ld	(hl), a
	ld	de, #0x000a
	ld	l, c
	ld	h, b
	call	__divuint
	ld	a, e
	ld	c, a
	ld	b, d
	or	a, d
	jr	NZ, 00101$
	ld	d, a
	ld	e, -1 (ix)
00104$:
	ld	a, e
	sub	a, #0x05
	jr	NC, 00106$
	ld	a, -3 (ix)
	add	a, d
	ld	c, a
	ld	a, -2 (ix)
	adc	a, #0x00
	ld	b, a
	inc	d
	push	de
	ld	d, #0x00
	ld	hl, #2
	add	hl, sp
	add	hl, de
	pop	de
	inc	e
	ld	a, (hl)
	ld	(bc), a
	jr	00104$
00106$:
	ld	a, d
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1071: static uint8_t fs_str(char *d, const char *s){ uint8_t n=0; while(*s) d[n++]=*s++; return n; }
;	---------------------------------
; Function fs_str
; ---------------------------------
_fs_str:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	hl
	ld	c, #0x00
00101$:
	ld	a, (de)
	ld	b, a
	or	a, a
	jr	Z, 00103$
	ld	a, -2 (ix)
	add	a, c
	ld	l, a
	ld	a, -1 (ix)
	adc	a, #0x00
	inc	c
	inc	de
	ld	h, a
	ld	(hl), b
	jr	00101$
00103$:
	ld	a, c
	pop	bc
	pop	ix
	ret
;trkplay.c:1072: static void fs_row(uint8_t r, char *L){ uint8_t i; uint16_t a=r*80; __asm__("di"); VDPC=(uint8_t)a; VDPC=(uint8_t)(a>>8)|0x40; for(i=0;i<80;i++) VDPD=L[i]; __asm__("ei"); }
;	---------------------------------
; Function fs_row
; ---------------------------------
_fs_row:
	ld	c, a
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	a, l
	di
	out	(_VDPC), a
	ld	a, h
	or	a, #0x40
	out	(_VDPC), a
	ld	c, #0x00
00102$:
	ld	l, c
	ld	h, #0x00
	add	hl, de
	ld	a, (hl)
	out	(_VDPD), a
	inc	c
	ld	a, c
	sub	a, #0x50
	jr	C, 00102$
	ei
	ret
;trkplay.c:1073: static void fs_draw(void){ char L[80]; uint8_t r, n; uint16_t x;
;	---------------------------------
; Function fs_draw
; ---------------------------------
_fs_draw:
	call	___sdcc_enter_ix
	ld	hl, #-91
	add	hl, sp
	ld	sp, hl
;trkplay.c:1074: memset(L,' ',80); n=fs_str(L,"TRKPLAY  "); L[n++]='A'+fs_drv; L[n++]=':'; L[n++]='\\'; { char *p=FSP; while(*p && n<52) L[n++]=*p++; }
	ld	hl, #0
	add	hl, sp
	ld	b, #0x50
00211$:
	ld	(hl), #0x20
	inc	hl
	djnz	00211$
	ld	de, #___str_71
	ld	hl, #0
	add	hl, sp
	call	_fs_str
	ld	e, a
	ld	c, a
	inc	c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	ex	de, hl
	ld	a, (#0x7f06)
	add	a, #0x41
	ld	(de), a
	ld	e, c
	inc	c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	ld	(hl), #0x3a
	ld	e, c
	inc	c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	ld	(hl), #0x5c
	ld	iy, #0xbf40
00102$:
	ld	b, 0 (iy)
	ld	a, b
	or	a, a
	jr	Z, 00104$
	ld	a, c
	sub	a, #0x34
	jr	NC, 00104$
	ld	e, c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	inc	c
	inc	iy
	ld	(hl), b
	jr	00102$
00104$:
;trkplay.c:1075: n=54+fs_str(L+54,loopf?"Loop: ON":"Loop: OFF"); n=66; n+=fs_num(L+n,fs_n?sel_cur+1:0); L[n++]='/'; fs_num(L+n,fs_n); fs_row(0,L);
	ld	a, (_loopf+0)
	or	a, a
	jr	Z, 00117$
	ld	de, #___str_72+0
	jr	00118$
00117$:
	ld	de, #___str_73+0
00118$:
	ld	hl, #54
	add	hl, sp
	call	_fs_str
	ld	hl, (#0x7f04)
	ld	a, h
	or	a, l
	jr	Z, 00119$
	ld	de, (#0x7f00)
	inc	de
	jr	00120$
00119$:
	ld	de, #0x0000
00120$:
	ld	hl, #66
	add	hl, sp
	call	_fs_num
	add	a, #0x42
	ld	e, a
	ld	c, a
	inc	c
	ld	d, #0x00
	ld	hl, #0
	add	hl, sp
	add	hl, de
	ld	(hl), #0x2f
	ld	de, (#0x7f04)
	push	de
	ld	e, c
	ld	d, #0x00
	ld	hl, #2
	add	hl, sp
	add	hl, de
	pop	de
	call	_fs_num
	ld	hl, #0
	add	hl, sp
	ex	de, hl
	xor	a, a
	call	_fs_row
;trkplay.c:1076: memset(L,'-',80); fs_row(1,L); fs_row(22,L);
	ld	hl, #0
	add	hl, sp
	ld	b, #0x50
00213$:
	ld	(hl), #0x2d
	inc	hl
	djnz	00213$
	ld	hl, #0
	add	hl, sp
	ex	de, hl
	ld	a, #0x01
	call	_fs_row
	ld	hl, #0
	add	hl, sp
	ex	de, hl
	ld	a, #0x16
	call	_fs_row
;trkplay.c:1077: for(r=0;r<20;r++){ memset(L,' ',80); x=sel_top+r;
	ld	-1 (ix), #0x00
00113$:
	ld	hl, #0
	add	hl, sp
	ld	b, #0x50
00215$:
	ld	(hl), #0x20
	inc	hl
	djnz	00215$
	ld	hl, (#0x7f02)
	ld	c, -1 (ix)
	ld	b, #0x00
	add	hl, bc
	ld	-3 (ix), l
	ld	-2 (ix), h
;trkplay.c:1078: if(x<fs_n){ uint8_t *e=FSE+(x<<4); if(x==sel_cur){ L[0]='>'; }
	ld	hl, (#0x7f04)
	ld	a, -3 (ix)
	sub	a, l
	ld	a, -2 (ix)
	sbc	a, h
	jp	NC, 00111$
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	-5 (ix), l
	ld	a, h
	add	a, #0x80
	ld	-4 (ix), a
	ld	hl, (#0x7f00)
	ld	c, -3 (ix)
	ld	b, -2 (ix)
	cp	a, a
	sbc	hl, bc
	jr	NZ, 00106$
	ld	-91 (ix), #0x3e
00106$:
;trkplay.c:1079: if(e[0]<2){ fs_str(L+2,"[DIR] "); fs_str(L+8,(char*)e+1); }
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	ld	a, (hl)
	ld	l, -5 (ix)
	ld	h, -4 (ix)
	inc	hl
	sub	a, #0x02
	jr	NC, 00108$
	push	hl
	ld	de, #___str_74
	ld	hl, #4
	add	hl, sp
	call	_fs_str
	pop	hl
	ex	de, hl
	ld	hl, #8
	add	hl, sp
	call	_fs_str
	jp	00111$
00108$:
;trkplay.c:1080: else { char ss[6]; uint8_t f=fs_fmt((char*)e+1), q; fs_str(L+2,(char*)e+1); fs_str(L+18,f==1?"MOD":f==2?"S3M":"XM");
	push	hl
	call	_fs_fmt
	ld	c, a
	pop	hl
	push	bc
	ex	de, hl
	ld	hl, #4
	add	hl, sp
	call	_fs_str
	pop	bc
	ld	a, c
	dec	a
	jr	NZ, 00121$
	ld	de, #___str_75
	jr	00122$
00121$:
	ld	a, c
	sub	a, #0x02
	jr	NZ, 00123$
	ld	-3 (ix), #<(___str_76)
	ld	-2 (ix), #>(___str_76)
	jr	00124$
00123$:
	ld	-3 (ix), #<(___str_77)
	ld	-2 (ix), #>(___str_77)
00124$:
	ld	e, -3 (ix)
	ld	d, -2 (ix)
00122$:
	ld	hl, #18
	add	hl, sp
	call	_fs_str
;trkplay.c:1081: q=fs_num(ss,*(uint16_t*)(e+14)); memcpy(L+30-q,ss,q); fs_str(L+31,"KB"); } }
	ld	c, -5 (ix)
	ld	b, -4 (ix)
	ld	hl, #14
	add	hl, bc
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	ld	hl, #80
	add	hl, sp
	call	_fs_num
	ld	c, a
	ld	b, c
	push	hl
	push	af
	ld	hl, #34
	add	hl, sp
	pop	af
	ld	a, l
	pop	hl
	sub	a, b
	ld	e, a
	push	hl
	push	af
	ld	hl, #34
	add	hl, sp
	pop	af
	ld	a, h
	pop	hl
	sbc	a, #0x00
	ld	b, #0x00
	ld	d, a
	ld	hl, #80
	add	hl, sp
	ld	a, b
	or	a, c
	jr	Z, 00223$
	ldir
00223$:
	ld	de, #___str_78
	ld	hl, #31
	add	hl, sp
	call	_fs_str
00111$:
;trkplay.c:1082: fs_row(2+r,L); }
	ld	a, -1 (ix)
	add	a, #0x02
	ld	hl, #0
	add	hl, sp
	ex	de, hl
	call	_fs_row
;trkplay.c:1077: for(r=0;r<20;r++){ memset(L,' ',80); x=sel_top+r;
	inc	-1 (ix)
	ld	a, -1 (ix)
	sub	a, #0x14
	jp	C, 00113$
;trkplay.c:1083: memset(L,' ',80); fs_str(L,"[Up/Dn/Lt/Rt] Move [Spc] Play [BS] Up [N] Net [L] Loop [ESC] Quit"); fs_row(23,L);
	ld	hl, #0
	add	hl, sp
	ld	b, #0x50
00224$:
	ld	(hl), #0x20
	inc	hl
	djnz	00224$
	ld	a, (#0x7d01)
	or	a, a
	ld	de, #___str_79
	jr	NZ, 00991$
	ld	de, #___str_79b
00991$:
	ld	hl, #0
	add	hl, sp
	call	_fs_str
	ld	hl, #0
	add	hl, sp
	ex	de, hl
	ld	a, #0x17
	call	_fs_row
;trkplay.c:1084: }
	ld	sp, ix
	pop	ix
	ret
___str_71:
	.ascii "TRKPLAY  "
	.db 0x00
___str_72:
	.ascii "Loop: ON"
	.db 0x00
___str_73:
	.ascii "Loop: OFF"
	.db 0x00
___str_74:
	.ascii "[DIR] "
	.db 0x00
___str_75:
	.ascii "MOD"
	.db 0x00
___str_76:
	.ascii "S3M"
	.db 0x00
___str_77:
	.ascii "XM"
	.db 0x00
___str_78:
	.ascii "KB"
	.db 0x00
___str_79:
	.ascii "[Up/Dn/Lt/Rt] Move [Spc] Play [BS] Up [N] Net [L] Loop [Z] Shuffle [ESC] Quit"
	.db 0x00
___str_79b:
	.ascii "[Up/Dn/Lt/Rt] Move [Spc] Play [BS] Up [L] Loop [Z] Shuffle [ESC] Quit"
	.db 0x00
;trkplay.c:1085: static void fs_cd(char *d){ uint8_t i; char *o=FSN+16, *p=FSP, *b=FSP; uint8_t up=d[0]=='.';
;	---------------------------------
; Function fs_cd
; ---------------------------------
_fs_cd:
	push	ix
	ld	ix,#0
	add	ix,sp
	push	af
	push	af
	push	af
	ld	-3 (ix), l
	ld	-2 (ix), h
	ld	hl, #0xbf90
	ex	(sp), hl
	ld	bc, #0xbf40
	ld	l, -3 (ix)
	ld	h, -2 (ix)
	ld	a, (hl)
	sub	a, #0x2e
	ld	a, #0x01
	jr	Z, 00237$
	xor	a, a
00237$:
	ld	-4 (ix), a
;trkplay.c:1086: if(up){ while(*p){ if(*p=='\\') b=p+1; p++; } for(i=0;i<13 && b[i];i++) o[i]=b[i]; o[i]=0; }
	or	a, a
	jr	Z, 00137$
	ld	de, #0xbf40
00103$:
	ld	a, (de)
	or	a, a
	jr	Z, 00105$
	inc	de
	sub	a, #0x5c
	jr	NZ, 00103$
	ld	c, e
	ld	b, d
	jr	00103$
00105$:
	ld	-1 (ix), #0x00
00117$:
	ld	a, -1 (ix)
	add	a, #0x90
	ld	e, a
	ld	a, #0x00
	adc	a, #0xbf
	ld	d, a
	ld	a, -1 (ix)
	sub	a, #0x0d
	jr	NC, 00106$
	ld	l, -1 (ix)
	ld	h, #0x00
	add	hl, bc
	ld	a, (hl)
	or	a, a
	jr	Z, 00106$
	ld	(de), a
	inc	-1 (ix)
	jr	00117$
00106$:
	xor	a, a
	ld	(de), a
;trkplay.c:1087: for(i=0;i<13 && d[i];i++) FSN[i]=d[i]; FSN[i]=0; R.de=(uint16_t)FSN; bdos(0x5A,&R);
00137$:
	ld	c, #0x00
00121$:
	ld	l, c
	ld	h, #0x00
	ld	de, #0xbf80
	add	hl, de
	ld	a, c
	sub	a, #0x0d
	jr	NC, 00109$
	ld	a, -3 (ix)
	add	a, c
	ld	e, a
	ld	a, -2 (ix)
	adc	a, #0x00
	ld	d, a
	ld	a, (de)
	or	a, a
	jr	Z, 00109$
	ld	(hl), a
	inc	c
	jr	00121$
00109$:
	ld	(hl), #0x00
	ld	hl, #0xbf80
	ld	((_R + 2)), hl
	ld	hl, #_R
	push	hl
	ld	hl, #0x005a
	push	hl
	call	_bdos
	pop	af
	pop	af
;trkplay.c:1088: fs_scan(); sel_cur=0; sel_top=0;
	call	_fs_scan
	ld	hl, #0x0000
	ld	(0x7f00), hl
	ld	(0x7f02), hl
;trkplay.c:1089: if(up) for(i=0;i<fs_n && i<255;i++) if(fs_cmp(FSE+(i<<4)+1,(uint8_t*)o)==0){ sel_cur=i; break; } }
	ld	a, -4 (ix)
	or	a, a
	jr	Z, 00127$
	ld	c, #0x00
00125$:
	ld	de, (#0x7f04)
	ld	l, c
	ld	h, #0x00
	ld	a, l
	sub	a, e
	ld	a, h
	sbc	a, d
	jr	NC, 00127$
	ld	a, c
	sub	a, #0xff
	jr	NC, 00127$
	ld	e, c
	xor	a, a
	ld	d, a
	ex	de, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ex	de, hl
	ld	a, d
	add	a, #0x80
	ld	d, a
	inc	de
	ld	b, e
	ld	a, d
	push	hl
	push	bc
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	l, b
	ld	h, a
	call	_fs_cmp
	pop	bc
	pop	hl
	or	a, a
	jr	NZ, 00126$
	ld	(0x7f00), hl
	jr	00127$
00126$:
	inc	c
	jr	00125$
00127$:
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1090: uint8_t fs_replay(void){
;	---------------------------------
; Function fs_replay
; ---------------------------------
_fs_replay::
;trkplay.c:1091: uint8_t *b=(uint8_t*)0xC9A8; memset(b,' ',80); b[80]=0; vram_str(23*80,(char*)b);
	ld	hl, #0xc9a8
	ld	b, #0x50
00142$:
	ld	(hl), #0x20
	inc	hl
	djnz	00142$
	ld	hl, #0xc9f8
	ld	(hl), #0x00
	ld	de, #0xc9a8
	ld	hl, #0x0730
	call	_vram_str
;trkplay.c:1092: vram_str(23*80,"Replay [SPACE] or return to files [RET]");
	ld	de, #___str_80
	ld	hl, #0x0730
	call	_vram_str
;trkplay.c:1093: kilbuf();
	call	_kilbuf
;trkplay.c:1094: for(;;){ uint8_t c; while(!bdos(0x0B,&R)); bdos(0x08,&R); c=(uint8_t)R.hl;
00101$:
	ld	bc, #_R
	push	bc
	push	bc
	ld	hl, #0x000b
	push	hl
	call	_bdos
	pop	af
	pop	af
	pop	bc
	ld	a, h
	or	a, l
	jr	Z, 00101$
	push	bc
	ld	hl, #0x0008
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	a, (#_R + 4)
;trkplay.c:1095: if(c==' ') return 1;
	cp	a, #0x20
	jr	NZ, 00105$
	ld	a, #0x01
	ret
00105$:
;trkplay.c:1096: if(c==0x0D || c==0x1B) return 0; }
	cp	a, #0x0d
	jr	Z, 00106$
	sub	a, #0x1b
	jr	NZ, 00101$
00106$:
	xor	a, a
;trkplay.c:1097: }
	ret
___str_80:
	.ascii "Replay [SPACE] or return to files [RET]"
	.db 0x00
;trkplay.c:1098: uint8_t fsel(void){ uint8_t c;
;	---------------------------------
; Function fsel
; ---------------------------------
_fsel::
	call	___sdcc_enter_ix
	ld	hl, #-6
	add	hl, sp
	ld	sp, hl
;trkplay.c:1099: net_init();
	call	_net_init
	ld	a, (#0x7ed0)
	or	a, a
	jr	Z, 00992$
	call	_net_enter
	or	a, a
	jr	Z, 00992$
	ld	a, #0x01
	jp	00160$
00992$:
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	call	_fs_scan
	ld	bc, (#0x7f00)
	ld	hl, (#0x7f04)
	ld	a, c
	sub	a, l
	ld	a, b
	sbc	a, h
	jr	C, 00175$
	ld	hl, #0x0000
	ld	(0x7f00), hl
	ld	(0x7f02), hl
00175$:
	call	_shuf_resume
	or	a,a
	jp	NZ, 00160$
00158$:
	ld	bc, (#0x7f00)
;trkplay.c:1101: for(;;){ if(sel_cur<sel_top) sel_top=sel_cur; if(sel_cur>=sel_top+20) sel_top=sel_cur-19;
	ld	hl, (#0x7f02)
	ld	a, c
	sub	a, l
	ld	a, b
	sbc	a, h
	jr	NC, 00104$
	ld	(0x7f02), bc
00104$:
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, #0x7f00
	ld	a, (hl)
	ld	-2 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
;trkplay.c:1101: for(;;){ if(sel_cur<sel_top) sel_top=sel_cur; if(sel_cur>=sel_top+20) sel_top=sel_cur-19;
	ld	hl, #0x7f02
	ld	a, (hl)
	ld	-4 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-3 (ix), a
	ld	a, -4 (ix)
	ld	-6 (ix), a
	ld	a, -3 (ix)
	ld	-5 (ix), a
	ld	a, -6 (ix)
	add	a, #0x14
	ld	-4 (ix), a
	ld	a, -5 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
	ld	a, -2 (ix)
	sub	a, -4 (ix)
	ld	a, -1 (ix)
	sbc	a, -3 (ix)
	jr	C, 00106$
	ld	a, -2 (ix)
	add	a, #0xed
	ld	-4 (ix), a
	ld	a, -1 (ix)
	adc	a, #0xff
	ld	-3 (ix), a
	ld	a, -4 (ix)
	ld	-2 (ix), a
	ld	a, -3 (ix)
	ld	-1 (ix), a
	ld	hl, #0x7f02
	ld	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -1 (ix)
	ld	(hl), a
00106$:
;trkplay.c:1102: fs_draw(); while(!bdos(0x0B,&R)); /* wait via _CONST: no BIOS cursor blinks on the list */ bdos(0x08,&R); c=(uint8_t)R.hl;
	call	_fs_draw
00107$:
	ld	hl, #_R
	push	hl
	ld	hl, #0x000b
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	a, h
	or	a, l
	jr	Z, 00107$
	ld	hl, #_R
	push	hl
	ld	hl, #0x0008
	push	hl
	call	_bdos
	pop	af
	pop	af
	ld	a, (#_R + 4)
;trkplay.c:1103: if(c==0x1B) return 0;
	ld	-1 (ix), a
	sub	a, #0x1b
	jr	NZ, 00111$
	call	_del_temps
	xor	a, a
	jp	00160$
00111$:
;trkplay.c:1104: if(c==0x1E){ if(sel_cur) sel_cur--; }
	ld	a, -1 (ix)
	sub	a, #0x1e
	jr	NZ, 00153$
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, (#0x7f00)
;trkplay.c:1104: if(c==0x1E){ if(sel_cur) sel_cur--; }
	ld	a, h
	or	a, l
	jp	Z, 00158$
	dec	hl
	ld	(0x7f00), hl
	jp	00158$
00153$:
;trkplay.c:1105: else if(c==0x1F){ if(sel_cur+1<fs_n) sel_cur++; }
	ld	a, -1 (ix)
	sub	a, #0x1f
	jr	NZ, 00150$
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, #0x7f00
	ld	a, (hl)
	ld	-6 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-5 (ix), a
;trkplay.c:1105: else if(c==0x1F){ if(sel_cur+1<fs_n) sel_cur++; }
	ld	a, -6 (ix)
	ld	-2 (ix), a
	ld	a, -5 (ix)
	ld	-1 (ix), a
	ld	a, -2 (ix)
	add	a, #0x01
	ld	-4 (ix), a
	ld	a, -1 (ix)
	adc	a, #0x00
	ld	-3 (ix), a
	ld	hl, #0x7f04
	ld	a, (hl)
	ld	-2 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
	pop	hl
	pop	bc
	push	bc
	push	hl
	ld	a, c
	sub	a, -2 (ix)
	ld	a, b
	sbc	a, -1 (ix)
	jp	NC, 00158$
	pop	hl
	push	hl
	inc	hl
	ld	(0x7f00), hl
	jp	00158$
00150$:
;trkplay.c:1106: else if(c==0x1D){ sel_cur=sel_cur>=20?sel_cur-20:0; if(sel_top>=20) sel_top-=20; else sel_top=0; }
	ld	a, -1 (ix)
	sub	a, #0x1d
	jp	NZ, 00147$
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, #0x7f00
	ld	a, (hl)
	ld	-2 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
;trkplay.c:1101: for(;;){ if(sel_cur<sel_top) sel_top=sel_cur; if(sel_cur>=sel_top+20) sel_top=sel_cur-19;
	ld	a, -2 (ix)
	ld	-4 (ix), a
	ld	a, -1 (ix)
	ld	-3 (ix), a
;trkplay.c:1106: else if(c==0x1D){ sel_cur=sel_cur>=20?sel_cur-20:0; if(sel_top>=20) sel_top-=20; else sel_top=0; }
	ld	a, -4 (ix)
	sub	a, #0x14
	ld	a, -3 (ix)
	sbc	a, #0x00
	jr	C, 00162$
	ld	a, -4 (ix)
	add	a, #0xec
	ld	-2 (ix), a
	ld	a, -3 (ix)
	adc	a, #0xff
	ld	-1 (ix), a
	jr	00163$
00162$:
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00163$:
	ld	hl, #0x7f00
	ld	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -1 (ix)
	ld	(hl), a
;trkplay.c:1101: for(;;){ if(sel_cur<sel_top) sel_top=sel_cur; if(sel_cur>=sel_top+20) sel_top=sel_cur-19;
	ld	l, #0x02
	ld	a, (hl)
	ld	-2 (ix), a
	inc	hl
	ld	a, (hl)
	ld	-1 (ix), a
;trkplay.c:1106: else if(c==0x1D){ sel_cur=sel_cur>=20?sel_cur-20:0; if(sel_top>=20) sel_top-=20; else sel_top=0; }
	ld	a, -2 (ix)
	ld	-4 (ix), a
	ld	a, -1 (ix)
	ld	-3 (ix), a
	ld	a, -4 (ix)
	sub	a, #0x14
	ld	a, -3 (ix)
	sbc	a, #0x00
	jr	C, 00117$
	ld	a, -4 (ix)
	add	a, #0xec
	ld	-2 (ix), a
	ld	a, -3 (ix)
	adc	a, #0xff
	ld	-1 (ix), a
	ld	hl, #0x7f02
	ld	a, -2 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -1 (ix)
	ld	(hl), a
	jp	00158$
00117$:
	ld	hl, #0x0000
	ld	(0x7f02), hl
	jp	00158$
00147$:
;trkplay.c:1107: else if(c==0x1C){ sel_cur+=20; sel_top+=20; if(sel_cur>=fs_n) sel_cur=fs_n?fs_n-1:0; if(sel_top+20>fs_n) sel_top=fs_n>20?fs_n-20:0; }
	ld	a, -1 (ix)
	sub	a, #0x1c
	jr	NZ, 00144$
	ld	hl, (#0x7f00)
	ld	bc, #0x0014
	add	hl, bc
	ld	(0x7f00), hl
	ld	hl, (#0x7f02)
	ld	bc, #0x0014
	add	hl, bc
	ld	(0x7f02), hl
	ld	bc, (#0x7f00)
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, (#0x7f04)
;trkplay.c:1107: else if(c==0x1C){ sel_cur+=20; sel_top+=20; if(sel_cur>=fs_n) sel_cur=fs_n?fs_n-1:0; if(sel_top+20>fs_n) sel_top=fs_n>20?fs_n-20:0; }
	ld	a, c
	sub	a, l
	ld	a, b
	sbc	a, h
	jr	C, 00120$
	ld	a, h
	or	a, l
	jr	Z, 00164$
	dec	hl
	jr	00165$
00164$:
	ld	hl, #0x0000
00165$:
	ld	(0x7f00), hl
00120$:
	ld	bc, (#0x7f02)
	ld	hl, #0x0014
	add	hl, bc
	ex	de, hl
;trkplay.c:1100: fs_scan(); if(sel_cur>=fs_n){ sel_cur=0; sel_top=0; }
	ld	hl, (#0x7f04)
;trkplay.c:1107: else if(c==0x1C){ sel_cur+=20; sel_top+=20; if(sel_cur>=fs_n) sel_cur=fs_n?fs_n-1:0; if(sel_top+20>fs_n) sel_top=fs_n>20?fs_n-20:0; }
	ld	a, l
	sub	a, e
	ld	a, h
	sbc	a, d
	jp	NC, 00158$
	ld	c, l
	ld	a, #0x14
	cp	a, c
	ld	a, #0x00
	sbc	a, h
	jr	NC, 00166$
	ld	a, c
	add	a, #0xec
	ld	l, a
	ld	a, h
	adc	a, #0xff
	ld	h, a
	jr	00167$
00166$:
	ld	hl, #0x0000
00167$:
	ld	(0x7f02), hl
	jp	00158$
00144$:
;trkplay.c:1108: else if((c|32)=='l') loopf^=1;
	ld	a, -1 (ix)
	set	5, a
	cp	a, #0x6c
	jr	NZ, 00141$
	ld	a, (_loopf+0)
	xor	a, #0x01
	ld	(_loopf+0), a
	jp	00158$
00141$:
;trkplay.c:1109: else if((c|32)=='n'){ if(net_enter()) return 1; fs_scan(); }
	sub	a, #0x6e
	jr	NZ, 00138$
	ld	a, (#0x7d01)
	or	a, a
	jp	Z, 00158$
	call	_net_enter
	or	a, a
	jr	Z, 00124$
	ld	a, #0x01
	jr	00160$
00124$:
	call	_fs_scan
	jp	00158$
00138$:
;trkplay.c:1110: else if(c==0x08){ if(FSP[0]) fs_cd(".."); }
	ld	a, -1 (ix)
	sub	a, #0x08
	jr	NZ, 00135$
	ld	a, (#0xbf40)
	or	a, a
	jp	Z, 00158$
	ld	hl, #___str_81
	call	_fs_cd
	jp	00158$
00135$:
;trkplay.c:1111: else if(c==0x20 && fs_n){ uint8_t *e=FSE+(sel_cur<<4);
	ld	a, -1 (ix)
	sub	a, #0x20
	jr	Z, 09135$
	ld	a, -1 (ix)
	call	_shuf_hook
	cp	a,#0x01
	jp	Z, 00160$		; shuffle started, A=1
	jp	00158$
09135$:
	ld	hl, (#0x7f04)
	ld	a, h
	or	a, l
	jp	Z, 00158$
	ld	hl, (#0x7f00)
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ld	c, l
	ld	a, h
	add	a, #0x80
	ld	b, a
;trkplay.c:1112: if(e[0]<2) fs_cd((char*)e+1);
	ld	a, (bc)
	sub	a, #0x02
	jr	NC, 00195$
	ld	l, c
	ld	h, b
	inc	hl
	call	_fs_cd
	jp	00158$
;trkplay.c:1113: else { for(c=0;c<13;c++) fname[c]=e[1+c]; return 1; } }
00195$:
	xor	a, a
	ld	(0xc8bf), a
	ld	e, #0x00
00156$:
	ld	hl, #0xc8c0
	ld	d, #0x00
	add	hl, de
	ld	a, e
	inc	a
	ld	iyl, a
	ld	iyh, #0x00
	add	iy, bc
	ld	a, 0 (iy)
	ld	(hl), a
	inc	e
	ld	a, e
	sub	a, #0x0d
	jr	C, 00156$
	ld	a, #0x01
00160$:
;trkplay.c:1114: } }
	ld	sp, ix
	pop	ix
	ret
___str_81:
	.ascii ".."
	.db 0x00
;trkplay.c:1117: static void snap1(uint8_t sg, uint8_t save, uint8_t *a, uint16_t n){ put_p2(sg); if(save) memcpy(P2,a,n); else memcpy(a,P2,n); }
;	---------------------------------
; Function snap1
; ---------------------------------
_snap1:
	ld	c, l
	push	bc
	push	de
	call	_put_p2s
	di
	pop	af
	pop	bc
	pop	hl
	pop	de
	push	de
	push	hl
	ld	iy, #4
	add	iy, sp
	ld	a, 0 (iy)
	ld	b, 1 (iy)
	inc	c
	dec	c
	jr	Z, 00102$
	ld	l, e
	ld	h, d
	ld	c, a
	ld	de, #0x8000
	ld	a, b
	or	a, c
	jr	Z, 00104$
	ldir
	jr	00104$
00102$:
	ld	c, a
	ld	hl, #0x8000
	ld	a, b
	or	a, c
	jr	Z, 00114$
	ldir
00114$:
00104$:
	pop	hl
	pop	af
	pop	af
	jp	(hl)
;trkplay.c:1118: static void snap(uint8_t save){ __asm__("di"); snap1(sv_seg[0],save,(uint8_t*)0x0180,0x4000); snap1(sv_seg[1],save,(uint8_t*)0x4180,0x77FF-0x4180); put_p2(orig_p2); __asm__("ei"); }
;	---------------------------------
; Function snap
; ---------------------------------
_snap:
	ld	c, a
	di
	ld	de, (#_sv_seg + 0)
	push	bc
	ld	hl, #0x4000
	push	hl
	ld	hl, #0x0180
	push	hl
	ld	l, c
	call	_snap1
	pop	bc
	ld	de, (#_sv_seg + 2)
	ld	hl, #0x367f
	push	hl
	ld	hl, #0x4180
	push	hl
	ld	l, c
	call	_snap1
	ld	a, (_orig_p2)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p2
	pop	af
	ei
	ret
;trkplay.c:1120: void play_run(void){ uint8_t k; uint16_t q;
;	---------------------------------
; Function play_run
; ---------------------------------
_play_run::
	call	___sdcc_enter_ix
	ld	hl, #-6
	add	hl, sp
	ld	sp, hl
;trkplay.c:1121: endf=0; pdn=0; rowpre=0; tl_on=0; tl_t=0; pdelay=0; ploop_row=0; ploop_cnt=0; ejump=0; gvlast=0;
	xor	a, a
	ld	(_endf+0), a
	ld	(_pdn+0), a
	xor	a, a
	ld	(_rowpre+0), a
	ld	(_tl_on+0), a
	xor	a, a
	ld	(_tl_t+0), a
	ld	(_tl_t+1), a
	ld	(_tl_t+2), a
	ld	(_tl_t+3), a
	xor	a, a
	ld	(_pdelay+0), a
	ld	(_ploop_row+0), a
	xor	a, a
	ld	(_ploop_cnt+0), a
	ld	(_ejump+0), a
	xor	a, a
	ld	(_gvlast+0), a
;trkplay.c:1122: speed=tempo?(uint8_t)tempo:6; set_tempo(bpm0?bpm0:125); gvol=g_fmt==2?init_gvol:64; pos=0; row=0; tick=0; jump_pos=-1; brk_row=-1;
	ld	a, (_tempo+1)
	ld	hl, #_tempo
	or	a, (hl)
	jr	Z, 00157$
	ld	a, (_tempo+0)
	jr	00158$
00157$:
	ld	a, #0x06
00158$:
	ld	(_speed+0), a
	ld	a, (_bpm0+1)
	ld	hl, #_bpm0
	or	a, (hl)
	jr	Z, 00159$
	ld	hl, (_bpm0)
	jr	00160$
00159$:
	ld	hl, #0x007d
00160$:
	call	_set_tempo
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00161$
	ld	a, (_init_gvol)
	jr	00162$
00161$:
	ld	a, #0x40
00162$:
	ld	(_gvol+0), a
	xor	a, a
	ld	(_pos+0), a
	ld	(_row+0), a
	xor	a, a
	ld	(_tick+0), a
	ld	hl, #_jump_pos
	ld	(hl), #0xff
	ld	hl, #0xffff
	ld	(_brk_row), hl
;trkplay.c:1123: for(k=0;k<MAXCH;k++){ CH[k].hw_x=0x7FFF; CH[k].hw_tl=127; CH[k].fade=32768; CH[k].keyon=1; CH[k].envv=64; CH[k].cutt=0xFF; CH[k].kt=0xFF; CH[k].pval=32; CH[k].pan=g_fmt==1?(((k&3)==0||(k&3)==3)?0x40:0xC0):(g_fmt==2?INITPAN[k]:128); }
	ld	c, #0x00
00146$:
	ld	iy, (_ovl_base)
	ld	b, #0x00
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	push	iy
	ex	de, hl
	pop	hl
	add	hl, de
	push	de
	ld	de, #0x0037
	add	hl, de
	pop	de
	ld	(hl), #0xff
	inc	hl
	ld	(hl), #0x7f
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x0039
	add	hl, de
	pop	de
	ld	(hl), #0x7f
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x001a
	add	hl, de
	pop	de
	ld	(hl), #0x00
	inc	hl
	ld	(hl), #0x80
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x000a
	add	hl, de
	pop	de
	ld	(hl), #0x01
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x000d
	add	hl, de
	pop	de
	ld	(hl), #0x40
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x000f
	add	hl, de
	pop	de
	ld	(hl), #0xff
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x0089
	add	hl, de
	pop	de
	ld	(hl), #0xff
	ld	hl, (_ovl_base)
	add	hl, de
	push	de
	ld	de, #0x0079
	add	hl, de
	pop	de
	ld	(hl), #0x20
	ld	hl, (_ovl_base)
	add	hl, de
	ld	de, #0x000c
	add	hl, de
	ld	a, (_g_fmt+0)
	dec	a
	jr	NZ, 00163$
	ld	a, c
	and	a, #0x03
	ld	b, a
	ld	e, #0x00
	ld	a, e
	or	a, b
	jr	Z, 00168$
	ld	a, b
	sub	a, #0x03
	or	a, e
	jr	NZ, 00165$
00168$:
	ld	a, #0x40
	jr	00164$
00165$:
	ld	a, #0xc0
	jr	00164$
00163$:
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00170$
	ld	e, c
	ld	d, #0xc8
	ld	a, (de)
	jr	00171$
00170$:
	ld	a, #0x80
00171$:
00164$:
	ld	(hl), a
	inc	c
	ld	a, c
	sub	a, #0x20
	jp	C, 00146$
;trkplay.c:1124: hn_pend=0; memset(hn_pre,0,24);
	ld	hl, #0x0000
	ld	(_hn_pend), hl
	ld	hl, #_hn_pre
	ld	b, #0x18
00478$:
	ld	(hl), #0x00
	inc	hl
	djnz	00478$
;trkplay.c:1125: for(k=0;k<8;k++) ((uint16_t*)ACCB)[k]=0; { uint8_t *z=(uint8_t*)ACCB; for(q=0;q<0x190;q++) z[q]=0; }
	ld	c, #0x00
00148$:
	ld	l, c
	xor	a, a
	ld	h, a
	add	hl, hl
	ld	e, l
	ld	d, #0x7c
	xor	a, a
	ld	(de), a
	inc	de
	ld	(de), a
	inc	c
	ld	a, c
	sub	a, #0x08
	jr	C, 00148$
	ld	bc, #0x0000
00150$:
	ld	hl, #0x7c00
	add	hl, bc
	ld	(hl), #0x00
	inc	bc
	ld	e, c
	ld	d, b
	ld	a, e
	sub	a, #0x90
	ld	a, d
	sbc	a, #0x01
	jr	C, 00150$
;trkplay.c:1126: play_secs=0; play_acc=0; if(song_secs==0xFFFF) calc_dur(); vis_clr(); open_pattern(); g_fnt=(uint16_t)FNT; g_chb=(uint16_t)CH;
	ld	hl, #0x0000
	ld	(_play_secs), hl
	xor	a, a
	ld	(_play_acc+0), a
	ld	(_play_acc+1), a
	ld	(_play_acc+2), a
	ld	(_play_acc+3), a
	ld	hl, (_song_secs)
	ld	a, l
	and	a, h
	inc	a
	jr	NZ, 00105$
	call	_calc_dur
00105$:
	call	_vis_clr
	call	_open_pattern
	ld	bc, (_ovl_base)
	ld	e, c
	ld	d, b
	ld	hl, #0x1d80
	add	hl, de
	ld	(_g_fnt), hl
	ld	(_g_chb), bc
;trkplay.c:1127: { uint8_t n=nchp?nchp:1, i, tot; uint16_t a; vg= n<=8?2:1; i=(uint8_t)((80-(n-1)*vg)/n); vw=i?i:1; tot=n*vw+(n-1)*vg; vl=(80-tot)>>1; vt=80-tot-vl; a=23*80+vl; vdirty=1; fl_any=0; for(i=0;i<32;i++){ ch_fl[i]=0; vaddr[i]=a; a+=vw+vg; } }
	ld	a, (_nchp+0)
	or	a, a
	jr	Z, 00172$
	ld	a, (_nchp)
	ld	b, a
	jr	00173$
00172$:
	ld	b, #0x01
00173$:
	ld	a, #0x08
	sub	a, b
	jr	C, 00174$
	ld	a, #0x02
	jr	00175$
00174$:
	ld	a, #0x01
00175$:
	ld	(_vg+0), a
	ld	l, b
	ld	h, #0x00
	ld	a, l
	add	a, #0xff
	ld	c, a
	ld	a, h
	adc	a, #0xff
	ld	iy, #_vg
	ld	e, 0 (iy)
	ld	d, #0x00
	push	hl
	push	bc
	ld	l, c
	ld	h, a
	call	__mulint
	pop	bc
	pop	hl
	ld	a, #0x50
	sub	a, e
	ld	c, a
	sbc	a, a
	sub	a, d
	push	bc
	ex	de, hl
	ld	l, c
	ld	h, a
	call	__divsint
	pop	bc
	ld	a, e
	or	a, a
	jr	NZ, 00177$
	ld	a, #0x01
00177$:
	ld	(_vw+0), a
	ld	a, (_vw+0)
	multu	a, b
	ld	c, l
	dec	b
	ld	a, (_vg+0)
	multu	a, b
	add	hl, bc
	ld	c, l
	ld	b, #0x00
	ld	a, #0x50
	sub	a, c
	ld	c, a
	sbc	a, a
	sub	a, b
	ld	b, a
	sra	b
	rr	c
	ld	a, c
	ld	(#_vl), a
	ld	a, #0x50
	sub	a, l
	ld	c, a
	ld	a, (_vl+0)
	ld	b, a
	ld	hl, #_vt
	ld	a, c
	sub	a, b
	ld	(hl), a
	ld	a, (_vl+0)
	ld	c, a
	ld	b, #0x00
	ld	hl, #0x0730
	add	hl, bc
	ex	de, hl
	ld	hl, #_vdirty
	ld	(hl), #0x01
	xor	a, a
	ld	(_fl_any+0), a
	ld	c, #0x00
00152$:
	ld	hl, #_ch_fl
	ld	b, #0x00
	add	hl, bc
	ld	(hl), #0x00
	ld	l, c
	ld	h, #0x00
	add	hl, hl
	ld	a, l
	add	a, #<(_vaddr)
	ld	l, a
	ld	a, h
	adc	a, #>(_vaddr)
	ld	h, a
	ld	(hl), e
	inc	hl
	ld	(hl), d
	ld	a, (_vw)
	ld	l, a
	ld	h, #0x00
	ld	a, (_vg)
	ld	b, #0x00
	add	a, l
	ld	l, a
	ld	a, b
	adc	a, h
	ld	h, a
	add	hl, de
	ex	de, hl
	inc	c
	ld	a, c
	sub	a, #0x20
	jr	C, 00152$
;trkplay.c:1128: vis_vdp(1);
	ld	a, #0x01
	call	_vis_vdp
;trkplay.c:1129: g_state=2;
	ld	hl, #_g_state
	ld	(hl), #0x02
;trkplay.c:1130: { uint16_t last=timer(); tk0=last;
	call	_timer
	ld	(_tk0), de
00154$:
;trkplay.c:1132: if(esc()||endf) break;
	push	de
	call	_esc
	pop	de
	or	a, a
	jp	NZ, 00155$
	push	de
	call	_shuf_skip
	pop	de
	or	a, a
	jp	NZ, 00155$
	ld	a, (_endf+0)
	or	a, a
	jp	NZ, 00155$
;trkplay.c:1133: el=timer()-last;
	push	de
	call	_timer
	ex	de, hl
	pop	de
	ld	a, l
	sub	a, e
	ld	-2 (ix), a
	ld	a, h
	sbc	a, d
	ld	-1 (ix), a
;trkplay.c:1134: if(el < tper){ if(!tick && !rowpre && !pdn && !endf && tper-el>2700){ uint16_t b=timer(); svt=0; do_row(); rowpre=1; b=timer()-b-svt; if(b>g_q[0])g_q[0]=b; continue; } continue; }
	ld	hl, #_tper
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	jr	NC, 00119$
	ld	a, (_tick+0)
	or	a, a
	jr	NZ, 00154$
	ld	a, (_rowpre+0)
	or	a, a
	jr	NZ, 00154$
	ld	a, (_pdn+0)
	or	a, a
	jr	NZ, 00154$
	ld	a, (_endf+0)
	or	a, a
	jr	NZ, 00154$
	ld	a, (_tper+0)
	sub	a, -2 (ix)
	ld	c, a
	ld	a, (_tper+1)
	sbc	a, -1 (ix)
	ld	b, a
	ld	a, #0x8c
	cp	a, c
	ld	a, #0x0a
	sbc	a, b
	jr	NC, 00154$
	push	de
	call	_timer
	ld	c, e
	ld	b, d
	pop	de
	ld	hl, #0x0000
	ld	(_svt), hl
	push	bc
	push	de
	call	_do_row
	pop	de
	pop	bc
	ld	hl, #_rowpre
	ld	(hl), #0x01
	push	bc
	push	de
	call	_timer
	ex	de, hl
	pop	de
	pop	bc
	ld	a, l
	sub	a, c
	ld	c, a
	ld	a, h
	sbc	a, b
	ld	b, a
	ld	hl, #_svt
	ld	a, c
	sub	a, (hl)
	inc	hl
	ld	c, a
	ld	a, b
	sbc	a, (hl)
	ld	b, a
	ld	hl, (#0x7d80)
	xor	a, a
	sbc	hl, bc
	jp	NC, 00154$
	ld	(0x7d80), bc
	jp	00154$
00119$:
;trkplay.c:1135: el-=tper; if(el>g_q[2]) g_q[2]=el; if(el>512){ g_p[0]++; g_p[17+(tick&7)]++; }
	ld	hl, #_tper
	ld	a, -2 (ix)
	sub	a, (hl)
	ld	c, a
	ld	a, -1 (ix)
	inc	hl
	sbc	a, (hl)
	ld	b, a
	ld	hl, (#0x7d84)
	xor	a, a
	sbc	hl, bc
	jr	NC, 00121$
	ld	(0x7d84), bc
00121$:
	xor	a, a
	cp	a, c
	ld	a, #0x02
	sbc	a, b
	jr	NC, 00123$
	ld	hl, #0x7d00
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	inc	hl
	ld	a, (hl)
	dec	hl
	ld	l, (hl)
	ld	h, a
	inc	c
	jr	NZ, 00482$
	inc	b
	jr	NZ, 00482$
	inc	hl
00482$:
	ld	(0x7d00), bc
	ld	(0x7d00+2), hl
	ld	a, (_tick)
	and	a, #0x07
	ld	h, #0x00
	ld	l, a
	ld	bc, #0x0011
	add	hl, bc
	add	hl, hl
	add	hl, hl
	ld	-6 (ix), l
	ld	-5 (ix), #0x7d
	pop	hl
	push	hl
	ld	c, (hl)
	inc	hl
	ld	b, (hl)
	inc	hl
	inc	hl
	ld	a, (hl)
	dec	hl
	ld	l, (hl)
	ld	h, a
	ld	a, c
	add	a, #0x01
	ld	-4 (ix), a
	ld	a, b
	adc	a, #0x00
	ld	-3 (ix), a
	ld	a, l
	adc	a, #0x00
	ld	-2 (ix), a
	ld	a, h
	adc	a, #0x00
	ld	-1 (ix), a
	push	de
	ld	e, -6 (ix)
	ld	d, -5 (ix)
	ld	hl, #4
	add	hl, sp
	ld	bc, #0x0004
	ldir
	pop	de
00123$:
;trkplay.c:1136: last+=tper; tk0=last;
	ld	a, e
	ld	iy, #_tper
	add	a, 0 (iy)
	ld	e, a
	ld	a, d
	adc	a, 1 (iy)
	ld	d, a
	ld	(_tk0), de
;trkplay.c:1137: { uint16_t t0=timer(), dt; do_tick(); dt=timer()-t0; g_tsum+=dt; if(dt>g_tmax) g_tmax=dt; }
	push	de
	call	_timer
	ld	c, e
	ld	b, d
	pop	de
	push	bc
	push	de
	call	_do_tick
	call	_timer
	ex	de, hl
	pop	de
	pop	bc
	ld	a, l
	sub	a, c
	ld	c, a
	ld	a, h
	sbc	a, b
	ld	b, a
	ld	-4 (ix), c
	ld	-3 (ix), b
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
	ld	hl, #_g_tsum
	ld	a, (hl)
	add	a, -4 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -3 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -2 (ix)
	ld	(hl), a
	jr	NC, 00483$
	inc	hl
	inc	(hl)
00483$:
	ld	hl, #_g_tmax
	ld	a, (hl)
	inc	hl
	sub	a, c
	ld	a, (hl)
	sbc	a, b
	jr	NC, 00125$
	ld	(_g_tmax), bc
00125$:
;trkplay.c:1138: vis_chk();
	push	de
	call	_vis_chk
	pop	de
;trkplay.c:1139: play_acc+=tper; if(play_acc>=255689UL){ play_acc-=255689UL; if(loopf||!song_secs||play_secs<song_secs) play_secs++; }
	ld	a, (_tper+0)
	ld	-4 (ix), a
	ld	a, (_tper+1)
	ld	-3 (ix), a
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
	ld	hl, #_play_acc
	ld	a, (hl)
	add	a, -4 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -3 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -2 (ix)
	ld	(hl), a
	jr	NC, 00484$
	inc	hl
	inc	(hl)
00484$:
	ld	a, (_play_acc+0)
	sub	a, #0xc9
	ld	a, (_play_acc+1)
	sbc	a, #0xe6
	ld	a, (_play_acc+2)
	sbc	a, #0x03
	ld	a, (_play_acc+3)
	sbc	a, #0x00
	jr	C, 00131$
	ld	hl, #_play_acc
	ld	a, (hl)
	add	a, #0x37
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, #0x19
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, #0xfc
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, #0xff
	ld	(hl), a
	ld	a, (_loopf+0)
	or	a, a
	jr	NZ, 00126$
	ld	a, (_song_secs+1)
	ld	hl, #_song_secs
	or	a, (hl)
	jr	Z, 00126$
	ld	hl, #_song_secs
	ld	a, (_play_secs+0)
	sub	a, (hl)
	inc	hl
	ld	a, (_play_secs+1)
	sbc	a, (hl)
	jr	NC, 00131$
00126$:
	ld	hl, (_play_secs)
	inc	hl
	ld	(_play_secs), hl
00131$:
;trkplay.c:1141: if(!loopf && tl_pos!=0xFF){ if(!tl_on && (pos>tl_pos || (pos==tl_pos && row>tl_row))) tl_on=1; if(tl_on){ tl_t+=tper; if(tl_t>1278000UL) endf=1; } }
	ld	a, (_loopf+0)
	or	a, a
	jp	NZ, 00154$
	ld	a, (_tl_pos+0)
	inc	a
	jp	Z, 00154$
	ld	a, (_tl_on+0)
	or	a, a
	jr	NZ, 00133$
	ld	a, (_tl_pos+0)
	ld	hl, #_pos
	sub	a, (hl)
	jr	C, 00132$
	ld	a, (_pos+0)
	ld	hl, #_tl_pos
	sub	a, (hl)
	jr	NZ, 00133$
	ld	a, (_tl_row+0)
	ld	hl, #_row
	sub	a, (hl)
	jr	NC, 00133$
00132$:
	ld	hl, #_tl_on
	ld	(hl), #0x01
00133$:
	ld	a, (_tl_on+0)
	or	a, a
	jp	Z, 00154$
	ld	hl, #_tl_t
	ld	a, (hl)
	add	a, -4 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -3 (ix)
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, -2 (ix)
	ld	(hl), a
	jr	NC, 00488$
	inc	hl
	inc	(hl)
00488$:
	ld	a, #0x30
	ld	iy, #_tl_t
	cp	a, 0 (iy)
	ld	a, #0x80
	sbc	a, 1 (iy)
	ld	a, #0x13
	sbc	a, 2 (iy)
	ld	a, #0x00
	sbc	a, 3 (iy)
	jp	NC, 00154$
	ld	hl, #_endf
	ld	(hl), #0x01
	jp	00154$
00155$:
;trkplay.c:1146: }
	ld	sp, ix
	pop	ix
	ret
;trkplay.c:1148: static uint8_t song(uint8_t fsel_mode){ uint8_t k; uint16_t q;
;	---------------------------------
; Function song
; ---------------------------------
_song:
	call	___sdcc_enter_ix
	ld	hl, #-7
	add	hl, sp
	ld	sp, hl
	ld	-3 (ix), a
;trkplay.c:1149: { uint8_t r=load_info(); if(r==0) goto out; if(r==2) return 2; }
	call	_load_info
	ld	c, a
	inc	c
	dec	c
	jp	Z, 00127$
	sub	a, #0x02
	jr	NZ, 00104$
	ld	a, #0x02
	jp	00141$
00104$:
;trkplay.c:1151: if(fh!=0xFF){ fclose_(); fh=0xFF; }
	ld	a, (_fh+0)
	inc	a
	jr	Z, 00106$
	call	_fclose_
	ld	hl, #_fh
	ld	(hl), #0xff
00106$:
;trkplay.c:1152: if(MAXCH*sizeof(chan_t)+1536 > 0x4000-OVL){ ps("overlay too small "); pn(sizeof(chan_t)); nl(); return 2; }
	ld	hl, (_ovl_base)
	xor	a, a
	sub	a, l
	ld	c, a
	ld	a, #0x40
	sbc	a, h
	ld	b, a
	ld	a, c
	sub	a, #0x80
	ld	a, b
	sbc	a, #0x23
	jr	NC, 00108$
	ld	hl, #___str_82
	call	_ps
	ld	de, #0x00ec
	ld	hl, #0x0000
	call	_pn
	call	_nl
	ld	a, #0x02
	jp	00141$
00108$:
;trkplay.c:1153: song_secs=0xFFFF;
	ld	hl, #0xffff
	ld	(_song_secs), hl
00139$:
;trkplay.c:1155: { uint16_t i2, f=0; memset((void*)OVL,0,MAXCH*sizeof(chan_t));
	ld	hl, #0x0000
	ex	(sp), hl
	ld	hl, (_ovl_base)
	ld	(hl), #0x00
	ld	e, l
	ld	d, h
	inc	de
	ld	bc, #0x1d7f
	ldir
;trkplay.c:1156: for(i2=0;i2<MAXCH;i2++){ CH[i2].mx=0xFF; CH[i2].v=CHV[i2]; }
	ld	bc, #0x0000
00128$:
	ld	iy, (_ovl_base)
	ld	l, c
	ld	h, b
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, bc
	add	hl, hl
	add	hl, hl
	push	iy
	ex	de, hl
	pop	hl
	add	hl, de
	push	de
	ld	de, #0x004d
	add	hl, de
	pop	de
	ld	(hl), #0xff
	ld	hl, (_ovl_base)
	add	hl, de
	ex	de, hl
	ld	hl, #0x004c
	add	hl, de
	ex	de, hl
	ld	hl, #0xc880
	add	hl, bc
	ld	a, (hl)
	ld	(de), a
	inc	bc
	ld	e, c
	ld	d, b
	ld	a, e
	sub	a, #0x20
	ld	a, d
	sbc	a, #0x00
	jr	C, 00128$
;trkplay.c:1157: for(i2=0;i2<24;i2++) hv_st[i2]=0; hv_nf=0; hv_st[23]=1; for(i2=0;i2<nchp;i2++) if(CHV[i2]<24) hv_st[CHV[i2]]=1;
	ld	bc, #0x0000
00130$:
	ld	hl, #_hv_st
	add	hl, bc
	ld	(hl), #0x00
	inc	bc
	ld	e, c
	ld	d, b
	ld	a, e
	sub	a, #0x18
	ld	a, d
	sbc	a, #0x00
	jr	C, 00130$
	xor	a, a
	ld	(_hv_nf+0), a
	ld	hl, #_hv_st + 23
	ld	(hl), #0x01
	xor	a, a
	ld	-2 (ix), a
	ld	-1 (ix), a
00133$:
	ld	a, (_nchp)
	ld	c, a
	ld	b, #0x00
	ld	a, -2 (ix)
	sub	a, c
	ld	a, -1 (ix)
	sbc	a, b
	jr	NC, 00113$
	ld	a, -2 (ix)
	add	a, #0x80
	ld	-5 (ix), a
	ld	a, -1 (ix)
	adc	a, #0xc8
	ld	-4 (ix), a
	pop	bc
	pop	hl
	push	hl
	push	bc
	ld	a, (hl)
	cp	a, #0x18
	jr	NC, 00134$
	ld	l, a
	ld	h, #0x00
	ld	de, #_hv_st
	add	hl, de
	ld	(hl), #0x01
00134$:
	inc	-2 (ix)
	jr	NZ, 00133$
	inc	-1 (ix)
	jr	00133$
00113$:
;trkplay.c:1158: hv_any=0; for(i2=0;i2<24;i2++) if(!hv_st[i2]) hv_any=1;
	xor	a, a
	ld	(_hv_any+0), a
	ld	c, #0x00
	ld	e, c
00135$:
	ld	hl, #_hv_st
	ld	b, e
	add	hl, bc
	ld	a, (hl)
	or	a, a
	jr	NZ, 00136$
	ld	hl, #_hv_any
	ld	(hl), #0x01
00136$:
	inc	c
	jr	NZ, 00308$
	inc	e
00308$:
	ld	a, c
	ld	d, e
	sub	a, #0x18
	ld	a, d
	sbc	a, #0x00
	jr	C, 00135$
;trkplay.c:1159: for(i2=0;i2<768;i2++){ FNT[i2]=f; f+=(FNTP[i2>>2]>>((i2&3)*2))&3; } }
	ld	de, #0x0000
00137$:
	ld	hl, (_ovl_base)
	ld	bc, #0x1d80
	add	hl, bc
	ld	c, l
	ld	b, h
	ld	l, e
	ld	h, d
	add	hl, hl
	add	hl, bc
	ld	a, -7 (ix)
	ld	(hl), a
	inc	hl
	ld	a, -6 (ix)
	ld	(hl), a
	ld	c, e
	ld	b, d
	srl	b
	rr	c
	srl	b
	rr	c
	ld	hl, #_FNTP
	add	hl, bc
	ld	c, (hl)
	ld	a, e
	and	a, #0x03
	add	a, a
	ld	b, a
	inc	b
	jr	00310$
00309$:
	srl	c
00310$:
	djnz	00309$
	ld	a, c
	and	a, #0x03
	pop	bc
	push	bc
	ld	h, #0x00
	ld	l, a
	add	hl, bc
	ex	(sp), hl
	inc	de
	ld	a, d
	sub	a, #0x03
	jr	C, 00137$
;trkplay.c:1161: if(g_fmt==2 && s3m_adlib_ch){ fmw(5,3); fmw0(1,0x20); ow(0xF8,FM_MIX); }
	ld	a, (_g_fmt+0)
	sub	a, #0x02
	jr	NZ, 00119$
	ld	a, (_s3m_adlib_ch+0)
	or	a, a
	jr	Z, 00119$
	ld	l, #0x03
	ld	a, #0x05
	call	_fmw
	ld	l, #0x20
	ld	a, #0x01
	call	_fmw0
	ld	l, #0x12
	ld	a, #0xf8
	call	_ow
00119$:
;trkplay.c:1162: put_p2(orig_p2); put_p1(ps_seg);
	ld	a, (_orig_p2)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p2
	pop	af
	ld	a, (_ps_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p1
	pop	af
;trkplay.c:1163: play_run();
	call	_shuf_pre
	call	_play_run
;trkplay.c:1164: g_state=3; DBW(endf?'S':'Q'); cleanup();
	ld	hl, #_g_state
	ld	(hl), #0x03
	call	_cleanup
;trkplay.c:1165: if(!fsel_mode || !endf) return 0;
	ld	a, -3 (ix)
	or	a, a
	jr	Z, 00121$
	ld	a, (_endf+0)
	or	a, a
	jr	NZ, 00122$
00121$:
	xor	a, a
	jr	00141$
00122$:
	ld	a,(_shuf)
	or	a,a
	jr	nz,00121$
;trkplay.c:1166: put_p1(fs_seg); k=fs_replay(); put_p1(orig_p1);
	ld	a, (_fs_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p1
	pop	af
	call	_fs_replay
	ld	c, a
	ld	a, (_orig_p1)
	ld	d, #0x00
	push	bc
	ld	e, a
	push	de
	call	_put_p1
	pop	af
	pop	bc
;trkplay.c:1167: if(!k) return 0;
	ld	a, c
	or	a,a
	jp	NZ,00139$
	jr	00141$
;trkplay.c:1169: out:
00127$:
;trkplay.c:1170: g_state=4; DBW('L'); cleanup(); ps(quit?"Aborted (ESC)\r\n":"Load failed\r\n"); return 1;
	ld	hl, #_g_state
	ld	(hl), #0x04
	call	_cleanup
	ld	a, (_quit+0)
	or	a, a
	jr	Z, 00143$
	ld	hl, #___str_83+0
	jr	00144$
00143$:
	ld	hl, #___str_84+0
00144$:
	call	_ps
	ld	a, #0x01
00141$:
;trkplay.c:1171: }
	ld	sp, ix
	pop	ix
	jp	_shuf_after
___str_82:
	.ascii "overlay too small "
	.db 0x00
___str_83:
	.ascii "Aborted (ESC)"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_84:
	.ascii "Load failed"
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:1172: static void banner(void){ ps("\x0c" "TRKPLAY - MOD/S3M/XM player for MSX turboR + OPL4 (v1.8-net)\r\n" "Vibecoded by Latok in 2026 using Grok Agent\r\n\r\n"); }
;	---------------------------------
; Function banner
; ---------------------------------
_banner:
	ld	hl, #___str_85
	jp	_ps
___str_85:
	.db 0x0c
	.ascii "TRKPLAY - MOD/S3M/XM player for MSX turboR + OPL4 (v1.9.1)"
	.db 0x0d
	.db 0x0a
	.ascii "Vibecoded by Latok in 2026 using Grok Agent"
	.db 0x0d
	.db 0x0a
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:1173: static void thanks(void){ ps("\x0c" "\x1b" "y5" "Thank you for using TrackPlay!\r\n"); }
;	---------------------------------
; Function thanks
; ---------------------------------
_thanks:
	ld	hl, #___str_86
	jp	_ps
___str_86:
	.db 0x0c
	.db 0x1b
	.ascii "y5Thank you for using TrackPlay!"
	.db 0x0d
	.db 0x0a
	.db 0x00
;trkplay.c:1175: void main(void){
;	---------------------------------
; Function main
; ---------------------------------
_main::
	call	___sdcc_enter_ix
	push	af
	push	af
;trkplay.c:1176: uint8_t *cl=(uint8_t*)0x80; uint8_t n=*cl, k;
	ld	a, (#0x0080)
	ld	-1 (ix), a
;trkplay.c:1177: cpu0=get_cpu(); set_r800();
	call	_get_cpu
	ld	a, l
	ld	(_cpu0+0), a
	call	_set_r800
;trkplay.c:1178: OPL4 detect moved after LOAD is unpacked
	jp	00104$
00104$:
;trkplay.c:1179: k=0; cl[1+n]=0; cl++;
	ld	-3 (ix), #0x00
	ld	c, -1 (ix)
	xor	a, a
	ld	b, a
	inc	bc
	ld	hl, #0x0080
	add	hl, bc
	ld	(hl), #0x00
	ld	iy, #0x0081
;trkplay.c:1180: while(*cl){ while(*cl==' ') cl++; if(!*cl) break;
00127$:
	ld	a, 0 (iy)
	or	a, a
	jp	Z, 00129$
	push	iy
	pop	bc
00105$:
	ld	a, (bc)
	ld	e, c
	ld	d, b
	inc	de
	cp	a, #0x20
	jr	NZ, 00178$
	ld	c, e
	ld	b, d
	jr	00105$
00178$:
	push	bc
	pop	iy
	or	a, a
	jr	Z, 00129$
;trkplay.c:1181: if(cl[0]=='/' && (cl[1]|32)=='l' && (cl[2]==' '||!cl[2])){ loopf=1; cl+=2; continue; }
	sub	a, #0x2f
	jr	NZ, 00111$
	ld	a, (de)
	set	5, a
	sub	a, #0x6c
	jr	NZ, 00111$
	inc	bc
	inc	bc
	ld	a, (bc)
	cp	a, #0x20
	jr	Z, 00110$
	or	a, a
	jr	NZ, 00111$
00110$:
	ld	a, #0x01
	ld	(_loopf+0), a
	inc	iy
	inc	iy
	jr	00127$
00111$:
;trkplay.c:1182: if(!k) while(*cl && *cl!=' ' && k<63) fname[k++]=*cl++; else while(*cl && *cl!=' ') cl++; }
	ld	a, -3 (ix)
	or	a, a
	jr	NZ, 00168$
	ld	c, -3 (ix)
	push	iy
	pop	hl
00117$:
	ld	e, (hl)
	ld	a, e
	or	a, a
	jr	Z, 00127$
	ld	a, e
	sub	a, #0x20
	jr	Z, 00127$
	ld	a,c
	cp	a,#0x3f
	jr	NC, 00127$
	inc	c
	ld	-3 (ix), c
	add	a, #0xc0
	ld	-2 (ix), a
	ld	a, #0x00
	adc	a, #0xc8
	ld	-1 (ix), a
	inc	hl
	push	hl
	pop	iy
	push	hl
	ld	l, -2 (ix)
	ld	h, -1 (ix)
	ld	(hl), e
	pop	hl
	jr	00117$
00168$:
	push	iy
	pop	hl
00121$:
	ld	a, (hl)
	or	a, a
	jr	Z, 00127$
	sub	a, #0x20
	jp	Z, 00127$
	inc	hl
	push	hl
	pop	iy
	jr	00121$
00129$:
;trkplay.c:1183: fname[k]=0;
	ld	l, -3 (ix)
	ld	h, #0x00
	ld	de, #0xc8c0
	add	hl, de
	ld	(hl), #0x00
;trkplay.c:1184: set_width80();
	call	_set_width80
;trkplay.c:1185: banner();
	call	_banner
;trkplay.c:1186: { uint16_t top=*(uint16_t*)6;
	ld	de, (#0x0006)
;trkplay.c:1187: if(top<0xCC00){ ps("TPA too small for TRKPLAY (top "); pn(top); ps(", need 52224)\r\n"); return; } }
	ld	a, d
	sub	a, #0xcc
	jr	NC, 00131$
	push	de
	ld	hl, #___str_87
	call	_ps
	pop	de
	ld	hl, #0x0000
	call	_pn
	ld	hl, #___str_88
	call	_ps
	jp	00151$
00131$:
	call	_ld_unpack
	xor	a, a
	ld	(0xc8bf), a
;trkplay.c:1188: map_init(); orig_p1=(uint8_t)get_p1(); { uint16_t sg=all_seg(); if(sg==0xFFFF){ oom: ps("Out of mapper memory!\r\n"); return; } ps_seg=(uint8_t)sg; seg_decomp(sg,0x8000,0x4000); seg_decomp(sg,fm_off,0x7D90); }
	call	_map_init
	call	_get_p1
	ld	a, l
	ld	(#_orig_p1), a
	call	_all_seg
	ex	de, hl
	ld	c, e
	ld	b, d
	ld	a, c
	and	a, b
	inc	a
	jr	NZ, 00134$
00132$:
	ld	hl, #___str_89
	call	_ps
	jp	00151$
00134$:
	ld	hl, #_ps_seg
	ld	(hl), e
	push	de
	ld	hl, #0x4000
	push	hl
	ld	hl, (_pl_off)
	push	hl
	push	de
	call	_seg_decomp
	pop	af
	pop	af
	pop	af
	pop	de
	ld	hl, #0x7d90
	push	hl
	ld	hl, (_fm_off)
	push	hl
	push	de
	call	_seg_decomp
	pop	af
	pop	af
	pop	af
;trkplay.c:1189: if(k){ uint8_t r; nseglog=0; r=song(0); free_all(); fre_seg(ps_seg); if(r==2) return; if(!r) thanks(); }
	ld	a, -3 (ix)
	or	a, a
	jr	Z, 00147$
	call	09191$
	call	_ld_finish
	call	_opl_detect
	or	a, a
	jr	NZ, 09104$
	ld	a, (_cpu0+0)
	inc	a
	jr	Z, 09102$
	ld	a, (_cpu0)
	set	7, a
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_set_cpu
	pop	af
09102$:
	call	_print_req
	jp	00151$
09104$:
	xor	a, a
	ld	(0x77FF), a
	call	_song
	ld	c, a
	push	bc
	call	_free_all
	pop	bc
	ld	a, (_ps_seg)
	ld	d, #0x00
	push	bc
	ld	e, a
	push	de
	call	0xC8A0
	pop	af
	pop	bc
	ld	a,c
	cp	a,#0x02
	jp	NZ,09151$
	jp	00151$
09151$:
	or	a, a
	jp	NZ, 00148$
	call	_thanks
	jp	00148$
00147$:
;trkplay.c:1191: fs_seg (primary), vis_seg (primary, optional), pp_seg & sv_seg[0..1] (any slot, dropping vis_seg if needed)
	call	_all_seg
	inc	h
	jp	Z, 00132$
	ld	a, l
	ld	(_fs_seg+0), a
	call	09191$
	call	09192$
	ld	(_pp_seg), hl
	call	09192$
	ld	(#_sv_seg + 0), hl
	call	09192$
	ld	(#_sv_seg + 2), hl
;trkplay.c:1192: seg_decomp(fs_seg,fs_off,0x4000); seg_dup(ps_seg|0x0100,pp_seg);
	ld	a, (_fs_seg)
	ld	b, #0x00
	ld	hl, #0x4000
	push	hl
	ld	hl, (_fs_off)
	push	hl
	ld	c, a
	push	bc
	call	_seg_decomp
	pop	af
	pop	af
	pop	af
	ld	hl, (_pp_seg)
	push	hl
	ld	a, (_ps_seg)
	ld	c, a
	ld	b, #0x01
	push	bc
	call	_seg_dup
	pop	af
	pop	af
;trkplay.c:1193: nseglog=0; snap(1);
	call	_ld_finish
	call	_opl_detect
	or	a, a
	jr	NZ, 09204$
	ld	a, (_cpu0+0)
	inc	a
	jr	Z, 09202$
	ld	a, (_cpu0)
	set	7, a
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_set_cpu
	pop	af
09202$:
	call	_print_req
	jp	00151$
09204$:
	xor	a, a
	ld	(0x77FF), a
	ld	a, #0x01
	call	_snap
00149$:
;trkplay.c:1195: ps("\x1b" "x5"); put_p1(fs_seg); r=fsel(); put_p1(orig_p1);
	ld	hl, #___str_90
	call	_ps
	ld	a, (_fs_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_put_p1
	pop	af
	call	_fsel
	ld	c, a
	ld	a, (_orig_p1)
	ld	d, #0x00
	push	bc
	ld	e, a
	push	de
	call	_put_p1
	pop	af
	pop	bc
;trkplay.c:1196: if(!r) break;
	ld	a, c
	or	a, a
	jr	Z, 00145$
;trkplay.c:1197: lf=loopf; vo=vis_on; snap(0); loopf=lf; vis_on=vo;
	ld	a, (_loopf)
	ld	b, a
	ld	a, (_vis_on)
	ld	c, a
	push	bc
	ld	a,(_shuf)
	push	af
	xor	a, a
	call	_snap
	pop	af
	ld	(_shuf),a
	pop	bc
	ld	hl, #_loopf
	ld	(hl), b
	ld	hl, #_vis_on
	ld	(hl), c
;trkplay.c:1198: set_r800(); banner();
	call	_set_r800
	call	_banner
;trkplay.c:1199: seg_dup(ps_seg,pp_seg);
	ld	hl, (_pp_seg)
	push	hl
	ld	a, (_ps_seg)
	ld	c, a
	ld	b, #0x00
	push	bc
	call	_seg_dup
	pop	af
	pop	af
;trkplay.c:1200: r=song(1);
	ld	a, #0x01
	call	_song
	ld	c, a
;trkplay.c:1201: free_all();
	push	bc
	call	_free_all
	pop	bc
;trkplay.c:1202: if(r){ kilbuf(); bdos(0x08,&R); } /* load failed: message stays on screen until a key */
	ld	a, c
	or	a, a
	jr	Z, 00144$
	call	_kilbuf
	ld	hl, #_R
	push	hl
	ld	hl, #0x0008
	push	hl
	call	_bdos
	pop	af
	pop	af
00144$:
;trkplay.c:1203: kilbuf();
	call	_kilbuf
	jp	00149$
00145$:
;trkplay.c:1205: fre_seg(fs_seg); fre_seg(pp_seg); fre_seg(sv_seg[0]); fre_seg(sv_seg[1]); fre_seg(ps_seg);
	ld	a, (_fs_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_fre_seg
	pop	af
	ld	hl, (_pp_seg)
	push	hl
	call	_fre_seg
	pop	af
	ld	hl, (#_sv_seg + 0)
	push	hl
	call	_fre_seg
	pop	af
	ld	hl, (#_sv_seg + 2)
	push	hl
	call	_fre_seg
	pop	af
	ld	a, (_ps_seg)
	ld	b, #0x00
	ld	c, a
	push	bc
	call	_fre_seg
	pop	af
;trkplay.c:1206: thanks();
	call	_thanks
00148$:
	;trkplay.c:1208: kilbuf(); __asm__("ei"); DB('J');
	call	_kilbuf
	ei
00151$:
	call	vis_free
;trkplay.c:1209: }
	ld	sp, ix
	pop	ix
	ret
09191$:
	call	_all_seg
	ld	a, l
	ld	(vis_seg), a
	inc	h
	ret	z
	ld	de, #0x6000
	push	de
	ld	de, (vis_off)
	push	de
	dec	h
	push	hl
	call	_seg_decomp
	pop	af
	pop	af
	pop	af
	ret
09192$:
	call	_all_seg_any
	inc	h
	jr	nz, 09193$
	ld	a, (vis_seg)
	inc	a
	jr	z, 09194$
	call	vis_free
	call	_all_seg_any
	inc	h
	jr	z, 09194$
09193$:
	dec	h
	ret
09194$:
	pop	af
	jp	00132$
___str_87:
	.ascii "TPA too small for TRKPLAY (top "
	.db 0x00
___str_88:
	.ascii ", need 52224)"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_89:
	.ascii "Out of mapper memory!"
	.db 0x0d
	.db 0x0a
	.db 0x00
___str_90:
	.db 0x1b
	.ascii "x5"
	.db 0x00
	.area _CODE
	.area _INITIALIZER
__xinit__cpu0:
	.db #0xff	; 255
__xinit__ramend:
	.byte #0x00, #0x00, #0x40, #0x00	; 4194304
__xinit__ramlim:
	.byte #0x00, #0x00, #0x40, #0x00	; 4194304
__xinit__fh:
	.db #0xff	; 255
__xinit__ld_pct:
	.db #0xff	; 255
__xinit__tl_pos:
	.db #0xff	; 255
__xinit__nhdr:
	.db #0x18	; 24
__xinit__vis_on:
	.db #0x01	; 1
__xinit__init_gvol:
	.db #0x40	; 64
	.area _CABS (ABS)
