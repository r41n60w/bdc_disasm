; vi: syntax=asm68k

;sub-states
ATORB	equ	+0
PUTORB	equ	+4

isgate	equ	(-$506)	;(Boolean).B
isdragn	equ	(-$505)	;(Boolean).B
plorbf	equ	(-$154) ;(uint8_t).B
currpg	equ	 (-$60)	 ;(Page *).L

DC_FLG	equ	+0
DC_VST	equ	+48    ;(state4_t).W
DC_VFRC	equ	+50    ;  (mod3_t).W

_TL	equ	 +4
_T0	equ	 +6
_T1	equ	 +6
_T2	equ	+10
F_	equ	  1

ORB	equ	 2
END	equ	-1
NOFR	equ	-1
MKORB	equ	-2

		;02/data107[]:2764
;#PUTORB (orb->plinth) state handler
;  [PL_ORBX tile]

st_putorb:
	movea.l	 currpg(a5),	a0
	move.w	 DC_VST(a6),	d3
	jmp    putorbjt(d3.W)
putorbjt:		  ;[2]:2770
	jmp	  .atorb	;+0
	jmp	  .putorb	;+4


	;[+0/ATORB]	     :2778
atorb	btst.b	  #LOW, DC_FLG (a6)
	bne.s	  .default
	btst.b	  #ACT, DC_JOYF(a6)
	beq.s	  .default
	btst.b	  #ORB, DC_FLG (a6)
	beq.s	  .default
	;action_key(pocket_orb)
	bclr.b	  #ORB, DC_FLG (a6)
	move.w #PUTORB, DC_VST (a6)
	clr.w		DC_VFRC(a6)
	bra.s	  .putorb
	;-> st[#DEFAULT]
default	jmp	  02/st_default(pc)


	;[+4/PUTORB]	     :27a6
	;A4.L(Ani3o *): anim ptr
	;D3.W(mod3_t):  frame offset
putorb	move.w	DC_VFRC(a6),	d3
	addq.w	    #3, DC_VFRC(a6)
	lea	02/putorb_ani,	a4
	adda.w		d3,	a4
orb1spr	move.b	       (a4)+,	d3
	bge.s	  .putorb2

	;-1/[END]: set orb flag
setorbf	move.w	 _T2(a2,d4.W),	d6
	bset.b	     d6, plorbf(a5)
	move.w	     #2,	d0
	;2d12
	jsr	     03/proc178(a5) 
	;all 5 orbs placed?
       cmpi.b #%00011111,plorbf(a5)
	bne.s	  .notall
	;bne	  .notall
	;yes, open gate
gotall	st	        isgate (a5)
	st	        isdragn(a5)
	;no -> st[DEFAULT]
notall	move.w	  #F_, _TL(a2,d4.W)
	clr.w		  DC_ST(a6)
	jmp	  02/st_default(pc)

	;get (Sprite *).L    :27e8
putorb2	lea    spr+79*4(a5),	a1
	ext.w		d3
	adda.w		d3,	a1
	movea.l	       (a1),	a1
	;get ∆.Y for this spr, .X
orb1dy	asr.w		#1,	d3
	add.w putorb_dy(d3.W),  d1
orb1dx	move.w	 _T0(a2,d4.W),	d0
	;get frame #
	;#179/SPR_PUTORB1<.7> 32x40
orb1fr	move.b	       (a4)+,	d2
	ext.w			d2
	;draw fg sprite
bltorb1	jsr	     03/blt_spr(a5)

putorb3	move.b	       (a4)+,	d7
	ext.w			d7
	blt.s	  .noorb2
	cmpi.w	      #$40,	d7
	blt.s	  .putorb4
	;[64,65,66]
	;sound #59/orb pulse
orbsnd	subi.w	      #$40,	d7
	move.w		d0,   -(sp)
	move.w	  #SND_ORB,	d0
	jsr	    01/play_snd(a5)
	move.w	       (sp)+,	d0
	;#236/SPR_ORBSQ2<.6> 32x17px
putorb4	movea.l	spr+36*4(a5),	a1
	move.w		 d7,	d2
	addq.w		 #7,	d0
	addq.w		 #1, 	d1
	;draw glow square @ ∆(+7,+1)
bltorb2	jsr	     03/blt_spr(a5)
	bra	  .endorbx  ;->RTS

	;[-1/NOFR]	     :2832
noorb2	cmpi.w	       #-2,	d7
	bne.s	  .endorbx
	;[-2/MKORB]: create orb
	;#235/SPR_ORB<.1> 32x26px
mkorb	move.w	 _T0(a2,d4.W),	d0
	move.w	 _T1(a2,d4.W),	d1
	clr.w			d2
	movea.l	135*4+spr(a5),	a1
	jsr	  03/new_object(a5)
	;sound #80/orb end tune
	move.w		d0,   -(sp)
	move.w	 #SND_ORB2,	d0
	jsr	    01/play_snd(a5)
	move.w	       (sp)+,	d0
	bra	  .endorbx  ;->RTS


putorb_dy:	   ;dy_t.W[3]:285c
	dc.w	  0   ;SPR_PUTORB1
	dc.w	-17
	dc.w	 -7

		   ;Ani3o[53]:2862
putorb_ani:	;fgspr fgfr bgfr
	dc.b	  +0,   0, NOFR
	dc.b	  +0,   0,  -1
	dc.b	  +0,   1,  -1
	dc.b	  +0,   1,  -1
	dc.b	  +0,   0,  -1
	dc.b	   0,   0,  -1
	dc.b	   0,   2,  -1
	dc.b	   0,   2,  -1
	dc.b	   0,   2,  -1
	dc.b	   0,   2,  -1
	dc.b	   0,   3,  -1
	dc.b	   0,   3,  -1
	dc.b	   8,   0,  -1
	dc.b	   8,   0,  -1
	dc.b	   8,   1,  -1
	dc.b	   8,   1,  -1
	dc.b	   4,   0,  -1
	dc.b	   4,   0,  -1
	dc.b	   4,   1,  -1
	dc.b	   4,   1,  -1
	dc.b	   4,   2,  -1
	dc.b	   4,   2,  -1
	dc.b	   4,   3, NOFR
	dc.b	   4,   3,   0
	dc.b	   4,   3, $41
	dc.b	   4,   3,   2
	dc.b	   4,   3,   3
	dc.b	   4,   3,   4
	dc.b	   4,   3,   5
	dc.b	   4,   3,   4
	dc.b	   4,   3,   3
	dc.b	   4,   3,   2
	dc.b	   4,   3,   1
	dc.b	   4,   3,   0
	dc.b	   4,   3, $41
	dc.b	   4,   3,   2
	dc.b	   4,   3,   3
	dc.b	   4,   3,   4
	dc.b	   4,   3,   5
	dc.b	   4,   3,   4
	dc.b	   4,   3,   3
	dc.b	   4,   3,   2
	dc.b	   4,   3,   1
	dc.b	   4,   3,   0
	dc.b	   8,   2, NOFR
	dc.b	   8,   2, MKORB
	dc.b	   0,   4, NOFR
	dc.b	   0,   4, NOFR
	dc.b	   0,   5, NOFR
	dc.b	   0,   5, NOFR
	dc.b	   0,   6, NOFR
	dc.b	   0,   6, NOFR
	dc.b	 END,   0,   0

	.align 2
endorbx	rts		;:2902
