; vi: syntax=asm68k

;application globals
vscale	equ	(-$358);(uint16_t).W
hscale	equ	(-$356);(uint16_t).W
ispract	equ	(-$161)	   ;(bool).B
nopause	equ	(-$13a);(bool16_t).W
nlives	equ	(-$108)	  ;(short).W
isexit	equ	(-$103) ;(Boolean).B
nkeys	equ	 (-$e0)	  ;(short).W
health	equ	 (-$de)	;(Fixed16).W
nelix	equ	 (-$dc)	  ;(short).W
nbombs	equ	 (-$d8)	  ;(short).W
ngas	equ	 (-$d6)	;(Fixed32).L
rockblt	equ	 (-$d2)	  ;(short).W
nrox	equ	 (-$cc)	  ;(bcd_t).B
dcobj	equ	 (-$c4)	  ;(Obj *).L
inevt	equ	 (-$c0);(EventRecord
kdefh	equ	 (-$b0)	;(KDEF **).L
;system global
NMouse	equ	$830	  ;(Point).L
;event codes
MOUSEDW	equ	1
MOUSEUP	equ	2
KEYDOWN	equ	3
KEYUP	equ	4
;moditier bits/masks
CMD	equ	8
cmdKey	equ	$0100
SHIFT	equ	9
shiftKey equ	$0200
;DC_JOYF bits
JMP	equ	0
MOU	equ	1
ACT	equ	2
DUK	equ	3
;DC_FLG bits
FB	equ	0
SHD	equ	1
ORB	equ	2
FLL	equ	3
LOW	equ	4

;_D0 Boolean _GetOSEvent(
;	_D0 uint16_t	 mask,
;	_A0 EventRecord *theEvent);

;_D0 Boolean _OSEventAvail((
;	_D0 uint16_t	 mask,
;	_A0 EventRecord *theEvent);

		  ;02/data110[]:2f80
;Keyboard/mouse input handler
;   arg A6(void *): unused
;no ret

ev_input:  ;A3(Hero *): player obj
	movea.l	  dcobj(a5),	a3
	addq.w		#8,	a3
      ;if(!GetOSEvent(0x1e, &inevt))
getevt	lea	  inevt(a5),	a0
	move.w	#%00011110,	d0
	_GetOSEvent
	tst.w			d0
	bne	  .noevent
	;returned FALSE: event
event	move.w	inevt+what(a5),	d0
	cmpi.w	  #KEYDOWN,	d0
	beq.s	  .keydown
	cmpi.w	  #KEYUP,	d0
	beq	  .keyup
	cmpi.w	  #MOUSEDW,	d0
	beq	  .mousedw
	cmpi.w	  #MOUSEUP,	d0
	beq	  .mouseup
	;returned TRUE: no event
noevent	bra	  .traj
	 

	;[#3/KEYDOWN]	     :2fbc
	;D6.W: modifier keys	
keydown	move.w	inevt.mods(a5),	d6
	btst.b		#8,	d6
	bne	  .cmdkey
	;[Command] NOT present
	;get key character -> D0.W
nocmd	move.b inevt.msg+3(a5),	d0
	ext.w			d0
islower	cmpi.w	      #'a',	d0
	blt.s	  .getkdef
	cmpi.w	      #'z',	d0
	bgt.s	  .getkdef
	;make /[a-z]/ uppercase
toupper	subi.w	  #'a'-'A',	d0
	;A0(KDEF *): defined keys
getkdef	movea.l	  kdefh(a5),	a0
	movea.l	       (a0),	a0
	;[W]: joystick UP
keydw2	cmp.w	      0(a0),	d0
	bne.s	  .keydw3
umove	move.w	     #-8, DC_DY(a3)
	bra	  .traj
	;[S]: joystick DOWN
keydw3	cmp.w	    2(a0),	d0
	bne.s	  .keyd4
dmove	move.w	     #+8, DC_DY(a3)
	bra	  .traj
	;[A]: joystick LEFT
keydw4	cmp.w	    4(a0),	d0
	bne.s	  .keydw5
lmove	move.w	     #-8, DC_DX(a3)
	;[Shift]-LEFT: long jump
	btst.b	      #9,	d6
	beq	  .traj
ljump	bset.b	  #JMP, DC_JOYF(a3)
	bra	  .traj
	;[D]: joystick RIGHT
keydw5	cmp.w	    6(a0),	d0
	bne.s	  .keydw6
rmove	move.w	     #+8, DC_DX(a3)
	;[Shift-RIGHT]: long jump 
	btst.b	      #9,	d6
	beq	  .traj
rjump	bset.b	  #JMP, DC_JOYF(a3)
	bra	  .traj
	;[Q]: action key
keydw6	cmp.w	     10(a0),	d0
	bne.s	  .keydw7
action	bset.b	  #ACT, DC_JOYF(a3)
	bra	  .traj
	;[SPACE]: jump key
keydw7	cmp.w	      8(a0),	d0
	bne.s	  .keydw8
jump	bset.b	  #JMP, DC_JOYF(a3)
	bra	  .traj
	;[E]: duck key
keydw8	cmp.w	     12(a0),	d0
	bne.s	  .keydw9
duck	bset.b	  #DUK, DC_JOYF(a3)
	bra	  .traj
	;[TAB]: pause key/frame step
keydw9	cmp.w	     14(a0),	d0
	bne.s	  .unbound
frstep	tst.w		nopause(a5)
	bne	  .traj
	;nopause.W always FALSE
	bra	  .pause ;game
	;key not bound
unbound	bra	  .traj


	;[#4/KEYUP]	     :3084
keyup	move.b inevt.msg+3(a5),	d0
	ext.w			d0
mkupper	cmpi.w	      #'a',	d0
	blt.s	  .keyup2
	cmpi.w	      #'z',	d0
	bgt.s	  .keyup2
	subi.w	  #'a'-'A',	d0
keyup2	movea.l	  kdefh(a5),	a0
	movea.l	       (a0),	a0
	;release [W]
	cmp.w	      0(a0),	d0
	bne.s	  .keyup3
	;if UP, center joystick
	;(DOWN/centered unchanged)
	tst.w		  DC_DY(a3)
	bge	  .traj
ustop	clr.w		  DC_DY(a3)
	bra	  .traj
	;release [S]
keyup3	cmp.w	      2(a0),	d0
	bne.s	  .keyup4
	tst.w		  DC_DY(a3)
	ble	  .traj
	;if DOWN, center joystick
dstop	clr.w		  DC_DY(a3)
	bra	  .traj
	;release [A]
keyup4	cmp.w	      4(a0),	d0
	bne.s	  .keyup5
	tst.w		  DC_DX(a3)
	bge	  .traj
lstop	clr.w		  DC_DX(a3)
	bra	  .traj
	;release [D]
keyup5	cmp.w	      6(a0),	d0
	bne.s	  .keyup6
	tst.w		  DC_DX(a3)
	ble	  .traj
rstop	clr.w		  DC_DX(a3)
	bra	  .traj
	;release [Q]
keyup6	cmp.w	     10(a0),	d0
	bne.s	  .keyup7
noact	bclr.b	  #ACT, DC_JOYF(a3)
	bra	  .traj
	;release [SPACE]
keyup7	cmp.w	      8(a0),	d0
	bne.s	  .keyup8
nojump	bclr.b	  #JMP, DC_JOYF(a3)
	bra	  .traj
	;release [E]
keyup8	cmp.w	     12(a0),	d0
	bne.s	  .unboun2
standup	bclr.b	  #DUK, DC_JOYF(a3)
	;bra	  .traj
	;unbound key up
unboun2	bra	  .traj


	;[Command-] key       :312a
cmdkey	move.b inevt.msg+3(a5),	d0
	ext.w			d0
mkuppr2	cmpi.w	      #'a',	d0
	blt.s	  .cmdkey2
	cmpi.w	      #'z',	d0
	bgt.s	  .cmdkey2
	subi.w	  #'a'-'A',	d0
cmdkey2	movea.l	  kdefh(a5),	a0
	movea.l	       (a0),	a0
	;[Command-Q]: quit game
	cmp.w	     16(a0),	d0
	bne.s	  .cmdkey3
quit	st		 isexit(a5)
	clr.w		 nlives(a5)
	;cheats onlg @ practice mode
cmdkey3	tst.b		ispract(a5)
	beq	  .nocheat
	;[Command-L]: extra life
	cmpi.w	   #'L',	d0
	bne.s	  .cmdkey4
	cmpi.w	    #49, nlives(a5)
	bgt	  .maxitem
oneup	addq.w	     #1, nlives(a5)
	bra	  .cheatok
	;[Command-E]: +5 elixirs
cmdkey4	cmpi.w	       #'E',	d0
	bne.s	  .cmdkey5
	cmpi.w	   #45, nelixir(a5)
	bgt	  .maxitem
addelix	addq.w	    #5, nelixir(a5)
	bra	  .cheatok
	;[Command-R]: +10 rocks
cmdkey5	cmpi.w	   #'R',	d0
	bne.s	  .cmdkey6
	cmpi.b	   #$7f,   nrox(a5)
	bhi	  .maxitem
	;BCD additiom
addrox	move.w	    #2, rockblt(a5)
	move.w	    d6,       -(sp)
	move.b	  #$10,		d6
	move.b nrox(a5),	d7
	;clear carry
	andi.b	#%00000111,    ccr
	abcd	    d6,		d7
	move.b	    d7,    nrox(a5)
	move.w	   (sp)+,	d6
	bra	  .cheatok
	;[Command-G]: +10 gas
cmdkey6	cmpi.w	      #'G',	d0
	bne.s	  .cmdkey7
	cmpi.w	      #90, ngas(a5)
	bge	  .maxitem
addgas	addi.w	      #10, ngas(a5)
	bra	  .cheatok
	;[Command-K]: +5 keys
cmdkey7	cmpi.w	     #'K',	d0
	bne.	  .cmdkey8
	cmpi.w	     #45, nkeys(a5)
	bgt	  .maxitem
addkeys	addq.w	      #5, nkeys(a5)
	bra	  .cheatok
	;[Command-H]: +25% health
cmdkey8	cmpi.w	    #'H',	d0
	bne.s	  .cmdkey9
addhp	addi.w #(25<<8), health(a5)
	cmpi.w #(100<<8),health(a5)
	ble	  .cheatok
maxhp	move.w #(100<<8),health(a5)
	bra	  .cheatok
	;[Command-B]: +5 bombs
cmdkey9	cmpi.w	      #'B',	d0
	bne.s	  .cmdk10
	cmpi.w	    #45, nbombs(a5)
	bgt	  .maxitem
addbomb	addq.w	     #5, nbombs(a5)
	bra	  .cheatok
	;[Command-S]: get shield
cmdk10	cmpi.w	       #'S',	d0
	bne.s	  .cmdky11
	;already got?
	btst.b	   #SHD, DC_FLG(a3)
	bne	  .maxitem
	;A6(Hero *) = *this;
shield	move.l		a6,   -(sp)
	movea.l		a3,	a6
	move.w	      #SHD,	d0
	jsr   03/add_inven:2cf6(a5)
	movea.l        (sp)+,	a6
	bra	  .cheatok
	;[Command-F]: get fireball
cmdk11	cmpi.w	       #'F',	d0
	bne.s	  .badcmd
	btst.b	    #FB, DC_FLG(a3)
	bne	  .maxitem
firebl	move.l		a6,   -(sp)
	movea.l		a3,	a6
	;show FB/#0 in HUD inventory
	clr.w			d0
	jsr   03/add_inven:2cf6(a5)
	movea.l	       (sp)+,	a6
	bra	  .cheatok
	;bad (unbound) key     :3268
badcmd	bra	  .traj
	;real game, cheats disabled
nocheat	bra	  .traj
	;cheat successful
cheatok	bra	  .traj
	;item is maxed out
maxitem	bra	  .traj


	;[#1/MOUSEDW]	       :3278
	;mouse button down
mousedw	bset.b	  #MOU, DC_JOYF(a3)
	bra	  .traj

	;[#2/MOUSEUP]  "  " up :3282
mouseup	bclr.b	  #MOU, DC_JOYF(a3)
	bra	  .traj


	;compute trajectory  :328c
traj	movea.l	  kdefh(a5),	a0
	movea.l	       (a0),	a0
axis	tst.w		     18(a0)
	bne.s	  .vaxis
	;0/horizontal mouse axis
	;Point NMouse { short v,h; }
haxis	move.w	 (NMouse+2).W,	d0
	mulu.w	 hscale(a5),	d0
	bra.s	  .traj2
	;1/vertical mouse axis
vaxis	move.w	 (NMouse+0).W,	d0
	mulu.w	 vscale(a5),	d0
	;map onto [0,511]
traj2	asr.l		#8,	d0
	bpl.s	  .traj3
	clr.w			d0
traj3	cmpi.w	      #512,	d0
	blt.s	  .traj4
	move.w	      #511,	d0
traj4	move.w	     d0, DC_TRJ(a3)
	rts	


	;pause game	       :32c0
pause	jsr	   01/pause_pcm(a5)
	;busywait til key/mouse down
pauselp	lea	  inevt(a5),	a0
	move.w	#%00001010,	d0
	_OSEventAvail
	tst.w			d0
	bne.s	  .pauselp
	;resume game -> handle event
	jsr	  01/resume_pcm(a5)
	bra	  .getevt
