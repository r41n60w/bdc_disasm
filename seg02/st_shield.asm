; vi: syntax=asm68k

DC_ST0	equ	+44
DC_SHDC	equ	+46

SHD	equ	1
ACT	equ	2
SHIELD	equ	37

SND_SHDLP equ	99

;{ 02/st_default() }

		 ;02/proc134():240a
;Activate shield
;   arg A6.L(Hero *): *this

dc_shield:
	btst.b	   #SHD, DC_DCF(a6)
	beq.s	  .noshd
	;has shield -> st[SHIELD]
gotshd	move.w		d0,   -(sp)
	move.w	    #SND_SHDLP,	d0
	jsr	    01/play_snd(a5)
	move.w	       (sp)+,	d0
	;max duration 30 frames
	move.w	   #30, DC_SHDC(a6)
	move.w DC_ST(a6),DC_ST0(a6)
	move.w	#SHIELD, DC_ST (a6)
	;unwind st_default()
	tst.l		       (sp)+
	bra.s	  .st_shield	
	;no shield
noshd	rts	

			      ;:2436
;#SHIELD state handler
;   arg A6.L(Hero *):  *this
;   arg D0.W(px_t):	hero.X	
;   arg D1.W(py_t):	 "  .Y	
;no ret

st_shield:
	jsr	   02/mov_platf(pc)
	movea.l	 currpg(a5),	a0
	movea.l	DC_SPRV(a6),	a4
	tst.w		 DC_DIR(a6)
	bgt.s	  .rshield
	;#144/SPR_LSHIELD<.2> 40x41
lshield	movea.l	   44*4(a4),	a1
	bra.s	  .shield2
	;#145/SPR_RSHIELD<.2> 40x41
rshield	movea.l	   45*4(a4),	a1
	;D2.W: alternate fr[01]
shield2	move.w	DC_SHDC(a6),	d2
	andi.w		#1,	d2
	subq.w		#3,	d1
	subq.w		#6,	d0
	;draw shielded hero ∆(-6,-3)
	jsr	     03/blt_spr(a5)
shield3	subq.w	    #1, DC_SHDC(a6)
	bgt.s	  .shield4
	;(!--.shdc) deactivate 
deactiv	move.w DC_ST0(a6),DC_ST(a6)
	clr.w		 DC_ST0(a6)
	bclr.b	  #ACT, DC_JOYF(a6)
	push.w			d0
	move.w	#SND_SHDLP,	d0
	jsr	    01/mute_snd(a5)
	pop.w			d0
	bra.s	 .endshd
	;hold action_key?
shield4	btst.b	  #ACT, DC_JOYF(a6)
	beq.s	  .deactiv
endshd	rts	
