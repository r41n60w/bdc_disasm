; vi: syntax=asm68k

;sub-states[11]
JPOFF	equ	 +0
JPIDLE	equ	 +4
JPTKOFF	equ	 +8
JPHOVER	equ	+12
JPTURN	equ	+16
JPEQUIP	equ	+20
JPUNEQP	equ	+24
JPEMPTY	equ	+28
JPXTREE	equ	+32
JPXSWAM	equ	+36
JPCRASH	equ	+40

;Hero variables
DC_JOYF	equ	+20	;(uint8_t).B
DC_FLG	equ	+21	;(uint8_t).B
DC_DIR	equ	+30	;   (dx_t).W
DC_VST	equ	+48    ;(state4_t).W
DC_VFRC	equ	+50	;  (short).W
DC_VDX	equ	+52	;   (dx_t).W
DC_VREP	equ	+54	;  (ivl_t).W
DC_VTL	equ	+56	; (tile_t).W
DC_VEMP	equ	+58	;(anoff_t).W
DC_VHRZ	equ	+60    ;(bool16_t).W

;[O_JETP] tile fields
_T0	equ	 +6
_T1	equ	 +8
_T2	equ	+10
_T3	equ	+12

ljetpak	equ	(-$52e)	;  (Obj *).L
rjetpak	equ	(-$52a)	;  (Obj *).L
lscroll	equ	(-$512)	; (xpos_t).W
rscroll	equ	(-$510)	; (xpos_t).W
levexit	equ	(-$509)	;   (char).B
entry	equ	(-$15c)	;  (short).W
isexit	equ	(-$103)	;   (bool).B
gas	equ	 (-$d6);(uint32_t).L
roxblt	equ	 (-$d2)	;  (short).W
rox	equ	 (-$cc)	;  (bcd_t).W
checkpt	equ	 (-$ac)	;  (short).W

CLKT	equ	10
WALD	equ	12
SWAM	equ	13

ACT	equ	 2
LOW	equ	 4

F_	equ	 1
W_	equ	27
O_JETP	equ	46	;[O_B212]

SND_B212LP equ	96
SND_X212LP equ	97

NONE	equ	+0
OBJFR	equ	+2
DIRFR	equ	+4
ENDFR	equ	+6


;    $642(A5) -> 08/proc319():09be
;#JETPACK [was #B212] state handler
;   arg	A6.L(Hero *): (*this)
;   arg	A2.L(Map *):	level data
;   arg D0.W(px_t):	player.X
;   arg D1.W(py_t):	player.Y
;   arg D4.W(tile_t):   current tile
;no ret

st_jetpack:
	move.w	 DC_VST(a6),	d3
	jmp	jetpkjt(d3.W)
		 ;data241[11]:09c6
jetpkjt	jmp	  .jpoff	; +0
	jmp	  .jpidle	; +4
	jmp	  .jptkoff	; +8
	jmp	  .jphover	;+12
	jmp	  .jpturn	;+16
	jmp	  .jpequip	;+20
	jmp	  .jpuneqp	;+24
	jmp	  .jpempty	;+28
	jmp	  .jpxtree	;+32
	jmp	  .jpxswam	;+36
	jmp	  .jpcrash	;+40


	;[+0/JPOFF]	     :09f2
jpoff	btst.b	  #LOW, DC_FLG (a6)
	bne.s	  .default
	btst.b	  #ACT, DC_JOYF(a6)
	beq.s	  .default
	;action (standing): equip
equip	bclr.b	  #ACT, DC_JOYF(a6)
       move.w #JPEQUIP, DC_VST (a6)
	clr.w		DC_VFRC(a6)
    move.w _T0(a2,d4.W),DC_DIR (a6)
	clr.w		DC_DX  (a6)
    move.w _T1(a2,d4.W),	d0
	move.w	  d0,   DC_X   (a6)
    move.w _T3(a2,d4.W),DC_VTL (a6)
	bra	  .jpequip

default	jmp	  02/st_default(a5)

	
	;[+20/JPEQUIP]	     :0a32
jpequip	move.w	DC_VFRC(a6),	d3
	addq.w	    #3, DC_VFRC(a6)
	lea   08/jetpequip_ani,	a3
	adda.w		d3,	a3
equipfr	move.b	       (a3)+,	d2
	ext.w			d2
eqpspr	move.b	       (a3)+,	d2
	ext.w			d3
	jmp	equipjt(d3.W)

equipjt:       ;data242[3][6]:0a4c
;+0	#195/SPR_X211<.4> 20x39px
	movea.l	spr+95*4(a5),	a1
	bra.s	  .eqp1spr
;+6	#196/SPR_X212<.5> 20x56px
	movea.l	spr+96*4(a5),	a1
	bra.s	  .eqp2spr
;+12	#197/SPR_X213<.5> 20x56px
	movea.l	spr+97*4(a5),	a1
	nop	
	;@(0,-16)
eqp2spr	subi.w	       #16,	d1
	bra.s	  .equipfr
	;@(-6,+1)
eqp1spr	addq.w		#1,	d1
	subq.w		#6,	d0

eqpmode	move.b	       (a3)+,	d3
	ext.w			d3
	jmp    eqpfrjt(d3.W)
			 ;[4]:0a70
eqpfrjt	bra.s	  .dgequip	;+0
	bra.s	  .delobj	;+2
	bra.s	  .lrequip	;+4
	bra.s	  .endeqp	;+6

	;{+2/OBJFR}	     :0a78
delobj	tst.w	      _T0(a2,d4.W)
	bgt.s	  .rdelobj
ldelobj	movea.l	ljetpak(a5),	a0
	bra.s	  .delobj2
rdelobj	movea.l	rjetpak(a5),	a0
	;delete jetpack object
delobj2	addq.w		#8,	a0
	clr.l		-8+_RUN(a0)
	bra.s	  .dgequip

	;{+4/DIRFR}	     :0a90
lrequip	tst.w		 DC_DIR(a6)
	blt.s	  .lequip
requip	addq.w		#1,	d2
lequip	bra.s	  .dgequip

	;{+6/ENDFR}->[JPIDLE] :0a9a
endeqp	move.w #JPIDLE, DC_VST (a6)
	clr.w		DC_VFRC(a6)
	move.w	   DC_X(a6),	d0
	move.w	   DC_Y(a6),	d1
endeqp2	move.w		d0,   -(sp)
	move.w	#SND_JETPLP,	d0
	jsr	    01/play_snd(a5)
	move.w	       (sp)+,	d0
	bra	  .jpidle

	;{+0/NONE} -> blt,dg :0abc
dgequip	bra	  .dgjetp


jetpequip_ani:  ;data243[28]:0ac0
	dc.b	0,     +0,   NONE
	dc.b	0,     +0,   NONE
	dc.b	1,     +0,   NONE
	dc.b	1,     +0,   NONE
	dc.b	2,     +0,   NONE
	dc.b	2,     +0,   NONE
	dc.b	3,     +0,   NONE
	dc.b	3,     +0,   NONE
	dc.b	3,     +0,  OBJFR
	dc.b	0,     +6,   NONE
	dc.b	0,     +6,   NONE
	dc.b	1,     +6,   NONE
	dc.b	1,     +6,   NONE
	dc.b	2,     +6,   NONE
	dc.b	2,     +6,   NONE
	dc.b	2,     +6,   NONE
	dc.b	3,     +6,   NONE
	dc.b	3,     +6,   NONE
	dc.b	4,     +6,   NONE
	dc.b	4,     +6,   NONE
	dc.b	0,    +12,   NONE
	dc.b	0,    +12,   NONE
	dc.b	1,    +12,   NONE
	dc.b	1,    +12,   NONE
	dc.b	1,    +12,   NONE
	dc.b	2,    +12,  DIRFR
	dc.b	2,    +12,  DIRFR
	dc.b	0,	0,  ENDFR


	;[+24/JPUNEQP]	     :0b14
jpuneqp	move.w	DC_VFRC(a6),	d3
	addq.w	    #3, DC_VFRC(a6)
	lea   08/jetpuneqp_ani,	a3  
	adda.w		d3,	a3
uneqpfr	move.b	       (a3)+,	d2
	ext.w			d2
uneqpsp	move.b	       (a3)+,	d2
	ext.w			d3
	jmp	uneqpjt(d3.W)

uneqpjt:	  ;data244[3]:0b2e
;+0	#195/SPR_X211<.4> 20x39px
	movea.l	spr+95*4(a5),	a1
	bra.s	  .uqp1spr
;+6	#196/SPR_X212<.5> 20x56px
	movea.l	spr+96*4(a5),	a1
	bra.s	  .uqp2spr
;+12	#197/SPR_X213<.5> 20x56px
	movea.l	spr+97*4(a5),	a1
	nop	
uqp2spr	subi.w	       #16,	d1
	bra.s	  .uqpmode

uqp1spr	addq.w		#1,	d1
	subq.w		#6,	d0

uqpmode	move.b	       (a3)+,	d3
	ext.w			d3
	jmp     uqpfrjt(d3.W)
			 ;[4]:0b52
uqpfrjt	bra.s	  .dguneqp	;+0
	bra.s	  .newobj	;+2
	bra.s	  .lruneqp	;+4
	bra.s	  .enduqp	;+6

	;{+2/OBJFR}	     :0b5a
	;#197/SPR_X213[.4] 20x56px
newobj	movem.l	d0-d2/d4/a1-a2,-(sp)
	move.w	  _T1(a2,d4.W),	d0
	move.w	  _T2(a2,d4.W),	d1
	move.w		 #4,	d2
	movea.l	spr+97*4(a5),	a1
	;dock jetpack
	jsr	  03/new_object(a5)
	movem.l	(sp)+,d0-d2/d4/a1-a2
	;-> ret A0(Obj *)
newobj2	tst.w	       _T0(a2,d4.W)
	bgt.s	  .rnewobj
lnewobj	move.l	    a0, ljetpak(a5)
	bra.s	  .newobj3
rnewobj	move.l	    a0, rjetpak(a5)
newobj3	bra.s	  .dguneqp

	;{+4/DIRFR}	     :0b88
lruneqp	tst.w		 DC_DIR(a6)
	blt.s	  .luneqp	
runeqp	addq.w		#1,	d2
luneqp	bra.s	  .dguneqp

	;{+6/ENDFR}->[JPOFF] :0b92
enduqp	clr.w		DC_VST (a6)
	clr.w		DC_VFRC(a6)
	move.w	   DC_X(a6),	d0
	move.w	   DC_Y(a6),	d1
	bra	  .jpoff
	
	;{+0/NONE} -> blt,dg :0ba6
dguneqp	bra	  .dgjetp


jetpuneqp_ani: ;data245[14][3]:0baa
	dc.b	2,    +12,  DIRFR
	dc.b	2,    +12,  DIRFR
	dc.b	1,    +12,   NONE
	dc.b	1,    +12,   NONE
	dc.b	0,    +12,   NONE
	dc.b	0,    +12,   NONE
	dc.b	3,     +6,   NONE
	dc.b	3,     +6,   NONE
	dc.b	2,     +6,   NONE
	dc.b	2,     +6,  OBJFR
	dc.b	3,     +0,     +0
	dc.b	3,     +0,     +0
	dc.b	3,     +0,     +0
	dc.b	0,      0,     +6
	

	;[+4/JPIDLE]	     :0bd4
jpidle	cmpi.w #O_JETP,_TL(a2,d4.W)
	bne.s	  .idle2
	btst.b	  #ACT, DC_JOYF(a6)
	beq.s	  .idle2
	;tl[O_JETP]::action
	;-> unstrap jetpk [JPUNEQP]
unstrap	bclr.b	  #ACT, DC_JOYF(a6)
	move.w #JPUNEQP,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	;align to dock.X
xalign	move.w	_T1(a2,d4.W),	d0
	move.w	    d0, DC_X   (a6)
	;cut engine noise
	move.w	    d0,       -(sp)
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5) 
	move.w	   (sp)+,	d0
	bra	  .jpuneqp
	
	;flying uses .3200 gas/fr
idle2	subi.l	      #900, gas(a5)
	tst.w		    gas(a5)
	bgt.s	  .idle3
	;out of gas, cut engine snd
inogas	clr.l		    gas(a5)
	clr.w			d2
	push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5)
	pop.w			d0
inogas2	addq.w	    #1, DC_VREP(a6)
	cmpi.w	   #40, DC_VREP(a6)
	blt	  .idle5
	;(after 40 frames)
	;blow up -> [BLASTD]
explode	movem.w	    d0-d2,    -(sp)
	move.w	       d4,	d2
	addi.w	      #17,	d1
	move.w	DC_ROW(a6),	d3
	jsr	    03/new_bomb(a5)
	movem.w	       (sp)+,d0-d2
	clr.w		 health(a5)
	move.w	 #BLASTD, DC_ST(a6)
explod2	tst.w		 DC_DIR(a6)
	bgt.s	  .rexplod
	;facing LEFT
lexplod: ;#171/SPR_L211[.0] 24x58px
     move.l spr+71*4(a5),DC_SPR(a6)
	bra.s	  .explod3
	;   "   RIGHT
rexplod: ;#172/SPR_R211[.0] 24x58px
     move.l spr+72*4(a5),DC_SPR(a6)
explod3	subi.w	     #16,	d1
	move.w	      d1, DC_Y (a6)
	clr.w		  DC_FR(a6)
	move.w	      #5,    48(a6)
	move.w	     #15,    50(a6)
	jmp	   02/st_blastd(a5)

data246	bra	  .idle5   ;unused
	
idle3	tst.w		  DC_DY(a6)
	bge.s	  .idle4
	;UP -> take off [JPTKOFF]
takeoff	move.w #JPTKOFF,DC_VST (a6)
	move.w	   #10, DC_VFRC(a6)
	push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5)
;	pop.w			d0
;	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .jptkoff

idle4	move.w	DC_VFRC(a6),	d3
	addq.w	    #1, DC_VFRC(a6)
       move.b jetpidle_fr(d3.W),d2
	ext.w			d2
	bge.s	  .idle5
	;(last frame -ve): wrap
wrapfr	neg.w			d2
	clr.w		DC_VFRC(a6)
	;..
idle5	tst.w		 DC_DIR(a6)
	bgt.s	  .ridle
	;#171/SPR_L211<.5> 24x58px
lidle	movea.l	spr+71*4(a5),	a1
	bra.s	  .dgidle
	;#172/SPR_R211<.5> 24x58px
ridle	movea.l	spr+72*4(a5),	a1
dgidle	subi.w	        #16,	d1
	bra	  .dgaim
	

jetpidle_fr:	  ;data247[3]:0cea
	dc.b	0
	dc.b	1
	dc.b   -2


	.align	2
	;[+8/JPTKOFF]	     :0cee
jptkoff	subq.w	    #1, DC_VFRC(a6)
	bgt.s	  .tkoff2
	;take off -> [JPHOVER]
tohover	subq.w	    #3,		d1
	move.w	    d1, DC_Y   (a6)
	move.w #JPHOVER,DC_VST (a6)
	clr.w		DC_VDX (a6)
	clr.w		DC_VFRC(a6)
	clr.w		DC_VEMP(a6)
	clr.w		DC_VREP(a6)
	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/mute_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	clr.w		DC_VHRZ(a6)
	bra	  .jphover

	;alternate fr[.3|.4]
tkoff2	move.w	DC_VFRC(a6),	d2
	andi.w		#1,	d2
	addq.w		#3,	d2
	tst.w		 DC_DIR(a6)
	bgt.s	  .rtkoff
	;#171/SPR_L211<.5> 24x58px
ltkoff	movea.l	spr+71*4(a5),	a1
	bra.s	  .tkoff3
	;#172/SPR_R211<.5> 24x58px
rtkoff	movea.l	spr+72*4(a5),	a1
tkoff3	subi.w	       #16,	d1
	bra	  .dgaim


	;[+28/JPEMPTY]       :0d52
jpempty	tst.w		 DC_DIR(a6)
	blt.s	  .lempty
;RIGHT	#202/SPR_RE212[.4] 24x56px
rempty	movea.l	spr+102*4(a5),	a1
	bra.s	  .empty2
;LEFT	#203/SPR_LE212[.4] 24x56px
lempty	movea.l	spr+103*4(a5),	a1
	;draw jetpack
empty2	move.w		#4,	d2
	movea.l	 currpg(a5),	a0
	jsr	     03/blt_spr(a5)
	;fall down (.Y += 20)
dempty	addi.w	   #20, DC_Y   (a6)
	cmpi.w	 #WALD, currlev(a5)
	bne.s	  .empty3
	;Black Forest
forest	cmpi.w	  #360,		d1
	ble.s	  .endmpty
	;(.Y > 360) -> [JPXTREE]
xtree	move.w #JPXTREE,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	bra	  .jpxtree
	;Swamp/Clock Tower
empty3	cmpi.w	      #320,	d1
	blt.s	  .endmpty
	;(.Y > 320) -> [JPXSWAM]
xswamp	move.w #JPXSWAM,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	cmpi.w	 #CLKT, currlev(a5)
	beq	  .jpxswam
	;Swamp: hit mud sound
xmudsnd	push.w			d0
	move.w	#SND_SWAMP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .jpxswam
endmpty	bra	  .endjetp  ;->RTS


	;[+40/JPCRASH]	     :0dbe
jpcrash	move.w	DC_VFRC(a6),	d5
	bne.s	  .crash2
	;D5.W: first frame
initfr	move.w	  #128, lscroll(a5)
	move.w	  #350, rscroll(a5)
	push.w			d0
	move.w	#SND_DEAD,	d0
	jsr	    01/play_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/mute_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5)
	pop.w			d0
	;next frame
crash2	addq.w	    #4, DC_VFRC(a6)
	;A4.L(Ani4fsxy *): anim data
	;D5.W(mod4_t):	  curr frame
crash3	lea   08/jetpcrash_ani,	a4
	adda.w		d5,	a4
crashfr	move.b	       (a4)+,	d2
	ext.w			d2
	bge.s	  .crashsp
	;[-1/END]: wrap anim
wrapfr2	clr.w			d5
	move.w	   #+4, DC_VFRC(a6)
	bra	  .crash3
	;#204/SPR_D211<.4> 32x50px
	;#205/SPR_D212<.4> 48x43px
	;#206/SPR_D214<.4> 48x36px
	;#207/SPR_D213<.4> 64x25px
crashsp	move.b	       (a4)+,	d3
	ext.w			d3
	lea   spr+104*4(a5),	a1
	movea.l	    (a1,d3.W),	a1
	;adjust .X/.Y
crashdx	move.b	       (a4)+,	d3
	ext.w			d3
	add.w		d3,	d0
crashdy	move.b	       (a4)+,	d3
	ext.w			d3
	add.w		d3,	d1
crash4	tst.w		 DC_DIR(a6)
	bgt.s	  .rcrash
	;facing LEFT:	[.1|.3]
lcrash	addq.w		#1,	d2
	;facing RIGHT:	[.0|.2]
rcrash	movea.l	 currpg(a5),	a0
	jsr	     03/blt_spr(a5)
	;fall down (.Y += 20)
dcrash	addi.w	   #20, DC_Y   (a6)
	cmpi.w	 #WALD, currlev(a5)
	bne.s	  .crash5
	;Black Forest
forest2	cmpi.w	   #360,	d1
	ble.s	  .endcras
	;(.Y > 360) -> [JPXTREE]
xtree2	move.w #JPXTREE,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	bra	  .jpxtree
	;Swamp/Clock Tower
crash5	cmpi.w	   #320,	d1
	blt.s	  .endcras
	;(.Y > 320) -> [JPXSWAM]
xswamp2	move.w #JPXSWAM,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	cmpi.w	 #CLKT, currlev(a5)
	beq	  .jpxswam
	;hit swamp sound
xmudsd2	push.w			d0
	move.w	#SND_SWAMP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .jpxswam
endcras	bra	  .endjetp  ;->RTS


	;data248(Ani4fsxy)[9]:0e86
jetpcrash_ani: ;fr spr   dX   dY
	dc.b	0,  +0,  +5,  +5
	dc.b	0,  +4,  -5, +14
	dc.b	0, +12, -12, +21
	dc.b	0,  +8,  -9, +25
	dc.b	2,  +0,   0,  +6
	dc.b	2,  +4,  -1, +16
	dc.b	2, +12,  -7, +25
	dc.b	2,  +8,  -3, +15
	dc.b  END,   0,   0,   0


	;[+32/JPXTREE]	     :0eaa
jpxtree	move.w	DC_VFRC(a6),	d3
	bne.s	  .xtree2
	;D3.W: first frame
initfr2	push.w			d0
	move.w	#SND_CANOPY,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	;next frame
xtree2	addq.w	    #1, DC_VFRC(a6)
	cmpi.w	    #4,		d3
	blt.s	  .endtree
	;first/last 4 frames: skip
	cmpi.w	   #24,		d3
	blt.s	  .xtree3
	;(after 24 frames) die
	jmp	   02/lose_life(a5)
	;middle 16 frames: Ani4fxys
xtree3	cmpi.w	   #20,		d3
	bge.s	  .endtree
	subq.w		#4,	d3
	asl.w		#2,	d3
     move.b jetpxtree_ani(d3.W),d2
xtreefr	ext.w			d2
	;#208/SPR_XCANOP1<.3> 48x30
	;#209/SPR_XCANOP2<.6> 48x13
xtreesp	lea	spr+108*4(a5),	a1
   move.b jetpxtree_ani+3(d3.W),d4
	ext.w			d4
	movea.l	    (a1,d4.W),	a1
	;(hero.X ±dX,346 ±dY)
   move.b jetpxtree_ani+1(d3.W),d4
	ext.w			d4
xtreedx	add.w		d4,	d0
	move.w	      #346,	d1
   move.b jetpxtree_ani+2(d3.W),d4
	ext.w			d4
xtreedy	add.w		d4,	d1
	;draw jetpk hitting canopy
	movea.l	 currpg(a5),	a0
	jsr	     03/blt_spr(a5)
endtree	bra	  .endjetp  ;->RTS


       ;data249(Ani4fxys)[16]:0f0e
jetpxtree_ani: ;fr   dX   dY   spr
	dc.b	 0,  -4,  -3,  +0
	dc.b	 1,  -4,   0,  +0
	dc.b	 2,  -4,   0,  +0
	dc.b	 0,  -4,   0,  +4
	dc.b	 1,  -4,   0,  +4
	dc.b	 2,  -4,   0,  +4
	dc.b	 3,  -4,   0,  +4
	dc.b	 3,  -4,   0,  +4
	dc.b	 4,  -4,   0,  +4
	dc.b	 4,  -4,   0,  +4
	dc.b	 5,  -4,  -4,  +4
	dc.b	 5,  -3,  -3,  +4
	dc.b	 5,  -2,  +2,  +4
	dc.b	 5,  -5,  +1,  +4
	dc.b	 5,  -6,   0,  +4
	dc.b	 5,  -5,  +2,  +4
	;08/data250[1]:0f0f
	;08/data251[1]:0f10
	;08/data252[1]:0f11


	;[+36/JPXSWAM]	     :0f4e
jpxswam	move.w	DC_VFRC(a6),	d2
	addq.w	    #1, DC_VFRC(a6)
	;frame_t fr = dc.vfrc+++
	cmpi.w	   #20,		d2
	blt.s	  .swamp2
	;(after 20 frames) die
	jmp	   02/lose_life(a5)

swamp2	cmpi.w	    #3,		d2
	bgt	  .endjetp
	;<CLKT> just wait
	cmpi.w	 #CLKT, currlev(a5)
	beq	  .endjetp
	;<SWAM>	draw[.0-3],then wait
	;@(dc.X-12,346) hit mud
	;#210/SPR_XSWAMP<.4> 64x13px
swamp3	movea.l	   currpg(a5),	a0
	movea.l	spr+110*4(a5),	a1
	move.w	        #346,	d1
	subi.w	         #12,	d0
	jsr	     03/blt_spr(a5)
	bra	  .endjetp  ;->RTS


	;[+12/JPHOVER]	     :0f8a
jphover	move.w	 DC_DIR(a6),	d5
	tst.w		  DC_DX(a6)
	beq	  .dxstill
	;moving left/right
	tst.w		    gas(a5)
	bgt.s	  .hover2
	;gas is empty
nogas	move.w	DC_VEMP(a6),	d7
	lea   08/jetpempty_ani,	a4
	cmpi.b	      #64, (a4,d7.W)
	blt	  .dxstill
	
hover2	tst.w		DC_VHRZ(a6)
	bne.s	  .hover3
	push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	move.w	    #1, DC_VHRZ(a6)
	;.vgas = TRUE;
hover3	cmp.w	  DC_DX(a6),	d5
	beq.s	  .hover4
	;(dc.dX != dc.dir) [JPTuRN]
turn	move.w	#JPTURN, DC_VST(a6)
	clr.w		DC_VFRC(a6)
	move.w DC_DX(a6),DC_DIR(a6)
	clr.w		 DC_VDX(a6)
	move.w	  #128, lscroll(a5)
	move.w	  #350, rscroll(a5)
	bra	  .jpturn

	;(dc.dX == dc.dir)
hover4	tst.w			d5
	bgt	  .rhover
	;flying LEFT
lhover	move.w	 DC_VDX(a6),	d6
	subq.w		#4,	d6
	cmpi.w	      #-16,	d6
	bge.s	  .lhover2
lmax	move.w	      #-16,	d6
	;fly left
lhover2	add.w		d6,	d0
	;find adjacent tile
	move.w	  DC_VTL(a6),	d7
ladj	cmp.w  _RX-18(a2,d7.W),	d0
	bgt	  .lhittl
ladj2	cmp.w  _T0-18(a2,d7.W),	d1
	bge.s	  .ladj3
	;--.vtl;
ltile	subi.w	        #18,	d7
	bra.s	  .ladj
	;cross -> adjacent tile
ladj3	cmpi.w  #1, _TL-18(a2,d7.W)
	bne.s	  .ladj4
	;[#1]
	move.w _RX-18(a2,d7.W),	d0
	move.w #JPCRASH, DC_VST(a6)
	clr.w		DC_VFRC(a6)
	bra	  .jpcrash

ladj4	cmpi.w	#2, _TL-18(a2,d7.W)
	bne.s	  .ladj5
	;[#2] -> exit::<SWAM>
	move.w _RX-18(a2,d7.W),	d0
	move.w	 #SWAM, nextlev(a5)
	clr.w		  entry(a5)
	st		 isexit(a5)
	move.b	   #41, levexit(a5)
	bra.s	  .lhittl

ladj5	cmpi.w #3, _TL-18(a2,d7.W)
	bne.s	  .lstop
	;[#3]: checkpoint
	move.w _T2-18(a2,d7.W),	d3
	cmp.w	checkpt(a5),	d3
	ble	  .ltile
	move.w	    d3, checkpt(a5)
	push.w			d0
	move.w	#SND_CHECKP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .ltile

lstop	move.w	   DC_X(a6),	d0
	bra	  .hover6

lhittl	move.w	     d7, DC_VTL(a6)
	move.w	     d6, DC_VDX(a6)
	move.w	lscroll(a5),	d6
	addq.w		#8,	d6
	cmpi.w	      #348,	d6
	ble.s	  .lscroll
	move.w	      #348,	d6
lscroll	move.w	    d6, lscroll(a5)
	bra	  .hover5

	;flying RIGHT
rhover	move.w	 DC_VDX(a6),	d6
	addq.w	       #+4,	d6
	cmpi.w	      #+16,	d6
	ble.s	  .rhover2
rmax	move.w	      #+16,	d6
rhover2	add.w		d6,	d0

	move.w	 DC_VTL(a6),	d7
radj	cmp.w	 _LX(a2,d7.W),	d0
	blt	  .rhittl
radj2	cmp.w	 _T0(a2,d7.W),	d1
	bge.s	  .radj3
rtile	addi.w	       #18,	d7
	bra.s	  .radj

radj3	cmpi.w	   #1, _TL(a2,d7.W)
	bne.s	  .radj4
	move.w	 _LX(a2,d7.W),	d0
	move.w #JPCRASH,DC_VST (a6)
	clr.w		DC_VFRC(a6)
	bra	  .jpcrash

radj4	cmpi.w	   #2, _TL(a2,d7.W)
	bne.s	  .radj5
	;[#2] -> exit::<WALD>
	move.w	_RX(a2,d7.W),	d0
	move.w	 #WALD, nextlev(a5)
	clr.w		  entry(a5)
	st		 isexit(a5)
	move.b	   #41, levexit(a5)
	bra.s	  .rhittl

radj5	cmpi.w	   #3, _TL(a2,d7.W)
	bne.s	  .rstop
	move.w	 _T2(a2,d7.W),	d3
	cmp.w	checkpt(a5),	d3
	ble	  .rtile
	move.w	    d3, checkpt(a5)
	push.w			d0
	move.w	#SND_CHECKP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .rtile

rstop	move.w	   DC_X(a6),	d0
	bra	  .hover6

rhittl	move.w	    d7, DC_VTL (a6)
	move.w	    d6, DC_VDX (a6)
	move.w	rscroll(a5),	d6
	subq.w	    #8,		d6
	cmpi.w	  #130,		d6
	bge.s	  .rscroll
	move.w	  #130,		d6
rscroll	move.w	    d6, rscroll(a5)
	;..	
	;save dc.X
hover5	move.w	    d0, DC_X   (a6)
	bra.s	  .hover6
	
	;if(!hero.dX)
	;if(empty_ani[.vemp].fr<64)
dxstill	tst.w		DC_VHRZ(a6)
	beq.s	  .dxstil2
	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/mute_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	clr.w		DC_VHRZ(a6)
	;.vhrz = FALSE;
dxstil2	clr.w		 DC_VDX(a6)
	move.w	  #128, lscroll(a5)
	move.w	  #350, rscroll(a5)
	;..
hover6	clr.w 			d2
	clr.w			d6
	subi.l	     #3200, gas(a5)
	tst.w		    gas(a5)
	bgt	  .hover7

	;gas is empty
empty	clr.l		    gas(a5)
	move.w	 DC_VEMP(a6),	d7
	lea   08/jetpempty_ani,	a4
	;repeat frame?
	subq.w	    #1, DC_VREP(a6)
	bgt.s	  .emptysp
	;no, advance frame
	;D3=empty_ani[.vemp++].repc;
	addq.w		#4,	d7
	move.b	   2(a4,d7.W),	d3
	ext.w			d3
	move.w	    d3, DC_VREP(a6)
	move.w	    d7, DC_VEMP(a6)
	cmpi.b	  #$40,   (a4,d7.W)
	blt	  .engnoff

	;[$40]: engine on
	tst.w		DC_VHRZ(a6)
	bne.s	  .horzon
verton	push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra.s	  .emptysp
horzon	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra.s	  .emptysp

	;[$00]: engine off
engnoff	tst.w		DC_VHRZ(a6)
	bne.s	  .horzoff
vertoff	push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/mute_snd(a5)
	pop.w			d0
	bra.s	  .emptysp
horzoff	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/mute_snd(a5)
	pop.w			d0

emptysp	adda.w		d7,	a4
	move.b	      1(a4),	d6
	ext.w			d6
emptyfr	move.b	      0(a4),	d2
	ext.w			d2
	bge.s	  .emptydy
	;[-1/END] -> [JPEMPTY]
toempty	move.w #JPEMPTY, DC_VST(a6)
	push.w			d0
	move.w	 #SND_SFHS,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	bra	  .jpempty

emptydy	cmpi.w	       #64,	d2
	bge.s	  .hoverdy
	;D2.B %[.0.fffff]  adjust .Y
	move.b	      3(a4),	d3
	ext.w			d3
	add.w		d3,	d1
	bra.s	  .hover8

	;D2.W: %[00000000 010fffff]
hoverdy	andi.w	#%00011111,	d2
	;..
	;.vfrc++
hover7	addq.w	    #1, DC_VFRC(a6)
	move.w	DC_VFRC(a6),	d3
	andi.w	#$0001,		d3
	add.w	    d3,		d2
	;handle a[de]scend, powerups
	bsr	  08/dy_jetpack(pc)
	;..
hover8	jmp	jpsprjt(d6.W)

		   ;data253[3]:126a
jpsprjt	bra.s	  .h213spr	;+0
	bra.s	  .e211spr	;+2
	bra.s	  .e212spr	;+4

	;{+0}: SPR_[LR]213   :1270
h213spr	tst.w			d5
	bgt.s	  .l213spr
	;#173/SPR_L213<.4> 24x58px
l213spr	movea.l	spr+73*4(a5),	a1
	bra.s	  .dghover
	;#174/SPR_R213<.4> 24x58px
r213spr	movea.l	spr+74*4(a5),	a1
	bra.s	  .dghover

	;{+2}: SPR_[LR]E211  :1280
e211spr	tst.w			d5
	bgt.s	  .r211spr
	;#201/SPR_LE211<.5> 24x56
l211spr	movea.l	spr+101*4(a5),	a1
	bra.s	  .dghover
	;#200/SPR_RE211<.5> 24x56
r211spr	movea.l	spr+100*4(a5),	a1
	bra.s	  .dghover

	;{+4}: SPR_[LR]E212  :1290
e212spr	tst.w			d5
	bgt.s	  .r212spr
	;#203/SPR_LE212<.5> 24x56
l212spr	movea.l	spr+103*4(a5),	a1
	bra.s	  .dghover
	;#202/SPR_RE212<.5> 24x56
r212spr	movea.l	spr+102*4(a5),	a1
	;..		     :129e
dghover	subi.w	       #16,	d1

jetpempty_ani:  ;08/data254:12a2
	bra	  .dgaim

	      ;Ani4fsry[28]:12a6
	;	fr  spr repc  dY
	dc.b	0,  +2,   1,  +3
	dc.b	0,  +2,   1,  +8
	dc.b  $40,  +0,   3,   0
	dc.b  $41,  +2,  16,   0
	dc.b  $40,  +0,   3,   0
	dc.b  $43,  +2,  23,   0
	dc.b  $40,  +0,  26,   0
	dc.b	0,  +2,   1,  +3
	dc.b	0,  +2,   1,  +8
	dc.b  $40,  +0,   3,   0
	dc.b  $41,  +2,  16,   0
	dc.b  $40,  +0,   3,   0
	dc.b  $43,  +2,  23,   0
	dc.b  $40,  +0,  26,   0
	dc.b	0,  +2,   1,  +1
	dc.b	0,  +2,   1,  +2
	dc.b  $40,  +0,   6,   0
	dc.b	0,  +2,   1,  +1
	dc.b	0,  +2,   1,  +2
	dc.b  $40,  +0,   1,   0
	dc.b	0,  +2,   9,   0
	dc.b	0,  +4,  11,   0
	dc.b	1,  +4,  11,   0
	dc.b	2,  +4,   6,   0
	dc.b	3,  +4,  10,   0
	dc.b	2,  +4,   2,   0
	dc.b	1,  +4,   6,   0
	dc.b  END,   0,   0,   0


		;08/proc320():1316
;Move Jetpack up/down 
;   args same as st_jetpack()
;no ret

dy_jetpack:
	move.w   DC_ROW(a6),	d3
	tst.w		  DC_DY(a6)
	beq	  .dystill  ;->RTS
	bgt.s	  .descend

	;(dc.dX < 0) going UP
ascend	subi.w	       #10,	d1
urow	cmp.w _YROW-4(a2,d3.W),	d1
	bgt.s	  .ascend2
	;(--.row) above
rowabov	subq.w		#4,	d3
	bra	  .urow
	;found row
ascend2	cmpi.w	 #CLKT, currlev(a5)
	beq.s	  .uclkt
	;Swamp OR Forest .Ymax = 84
unoclkt	cmpi.w	       #84,	d1
	bge	  .enddy
unoclk2	move.w	       #84,	d1
	bra	  .enddy
	;<Clock Tower> .Ymax = 18
uclkt	cmpi.w	       #18,	d1
	bge	  .enddy
uclkt2	move.w	       #18,	d1
	bra	  .enddy

	;going DOWN
descend	addi.w	       #10,	d1
drow	cmp.w	  _Y(a2,d3.W),	d1
	blt	  .enddy
	;get row's first tile
	move.w _HEAD(a2,d3.W),	d4
dtile	addi.w	       #18,	d4
	tst.l	 _LX(a2,d4.W)
	beq	  .rowbelw
	cmp.w	 _LX(a2,d4.W),	d0
	blt	  .rowbelw
	cmp.w	 _RX(a2,d4.W),	d0
	bgt	  .dtile
	cmpi.w #F_B212, _TL(a2,d4.W)
	bne.s	  .land
	;[F_B212] -> [JPCRASH]
	move.w #JPCRASH, DC_VST(a6)
	clr.w		DC_VFRC(a6)
	tst.l		       (sp)+
	bra	  .jpcrash

	;land -> [JPIDLE]
land	move.w _YROW(a2,d3.W),	d1
	move.w	    d4, DC_TILE(a6)
	move.w #JPIDLE, DC_VST (a6)
	clr.w		DC_VFRC(a6)
	push.w			d0
	move.w	#SND_X212LP,	d0
	jsr	    01/mute_snd(a5)
	;pop.w			d0
	;push.w			d0
	move.w	#SND_B212LP,	d0
	jsr	    01/play_snd(a5)
	;pop.w			d0
land2	cmpi.w #O_POW, _TL(a2,d4.W)
	bne	  .endland
	cmpi.w	  #12, _T1(a2,d4.W)
	beq.s	  .powgas

	;[O_POW] rock bag
powrox	cmpi.b	 #$7f,      rox(a5)
	bhi.s	  .maxrox
	push.w			d0
	move.w	 #SND_YEAH,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	;+10 rocks
	move.w	     #2, roxblt(a5)
	push.w			d6
	move.b	   #$10,	d6
	move.b	 rox(a5),	d7
	;clear carry
	andi.b	#%00000111,    ccr
	abcd	     d6,	d7
	move.b	     d7,    rox(a5)
	pop.w			d6
	move.w	  #F_, _TL(a2,d4.W)
	bra.s	  .endrox
	;rocks is full
maxrox	push.w			d0
	move.w	#SND_NOROOM,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
endrox	bra	  .endland

	;[O_POW] gas canister
powgas	cmpi.w	       #90, gas(a5)
	bge.s	  .maxgas
	;+10 gas
	push.w			d0
	move.w	 #SND_YEAH,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
	addi.w	       #10, gas(a5)
	move.w	  #F_, _TL(a2,d4.W)
	bra.s	  .endland
	;gas is full
maxgas	push.w			d0
	move.w	#SND_NOROOM,	d0
	jsr	    01/play_snd(a5)
	pop.w			d0
endland	bra.s	  .enddy
	
	;(++.row)
rowbelw	addq.w		#4,	d3
	bra	  .drow

enddy	cmpi.w	 #CLKT, currlev(a5)
	bne.s	  .enddy2
	cmpi.w	  #134,		d1
	ble.s	  .enddy2
	;<CLKT> .Ymax = 134
	move.w	  #134,		d1
enddy2	move.w	     d1, DC_Y  (a6)
	move.w	     d3, DC_ROW(a6)
dystill	rts	


	;[+16/JPTURN] reverse dir.
jpturn	move.w	DC_VFRC(a6),	d3
	addq.w	    #2, DC_VFRC(a6)
	tst.w		DC_DIR (a6)
	bgt.s	  .rturn
lturn	lea    lturn_ani(d3.W),	a3
	bra.s	  .turn2
rturn	lea    rturn_ani(d3.W),	a3
turn2	move.b	       (a3)+,	d2
	ext.w			d2
	bge.s	  .turn3
	;{-1/END} -> [JPHOVER]
endturn	clr.w		DC_VFRC(a6)
	move.w #JPHOVER,DC_VST (a6)
	bra	  .jphover

	;#171/SPR_L211<.5> 24x58px
turn3	lea    spr+71*4(a5),	a4
	move.b	       (a3)+,	d4
	ext.w			d4
	movea.l	    (a4,d4.W),	a1
	bsr	  08/dy_jetpack(pc)
	subi.w	       #16,	d1
	bra	  .dgjetp


rturn_ani:     ;data255[4][2]:14b6
	dc.b	2,	 +8
	dc.b	0,	+16
	dc.b	3,	+12
	dc.b  END,	END

lturn_ani:     ;data256[4][2]:14be
	dc.b	2,	+12
	dc.b	0,	+16
	dc.b	3,	 +8
	dc.b  END,	END


	;draw jetpack w/aiming arm
dgaim	movea.l	 currpg(a5),	a0
	tst.w		 DC_DIR(a6)
	blt.s	  .laim
	;facing RIGHT: arm in front
raim	jsr	     03/blt_spr(a5)
	addq.w		#5,	d0
	addi.w	       #15,	d1
raim2	jsr	   02/aim_kugel(a5)
	subq.w		#5,	d0
	subi.w	       #15,	d1
	bra.s	  .dgpatch
	;" LEFT: arm behind body
laim	addq.w		#1,	d0
	addi.w	       #15,	d1
	jsr	   02/aim_kugel(a5)
laim2	subq.w		#1,	d0
	subi.w	       #15,	d1
	jsr	     03/blt_spr(a5)
	bra.s	  .dgpatch

	;just draw jetpack
dgjetp	movea.l	 currpg(a5),	a0
	jsr	     03/blt_spr(a5)
dgpatch	jmp	 02/dg_dispatch(a5)


;{ 8/proc319  
; 14/proc359
; 23/proc390
; 24/proc391 }

		;08/proc321():1508

endjetp	rts
