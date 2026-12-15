	.build_version macos, 26, 0	sdk_version 26, 5
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__ZplRK7Vector2S1_              ; -- Begin function _ZplRK7Vector2S1_
	.p2align	2
__ZplRK7Vector2S1_:                     ; @_ZplRK7Vector2S1_
	.cfi_startproc
; %bb.0:
	ldr	d0, [x0]
	ldr	d1, [x1]
	fadd.2s	v0, v0, v1
	mov	s1, v0[1]
                                        ; kill: def $s0 killed $s0 killed $q0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__ZmiRK7Vector2S1_              ; -- Begin function _ZmiRK7Vector2S1_
	.p2align	2
__ZmiRK7Vector2S1_:                     ; @_ZmiRK7Vector2S1_
	.cfi_startproc
; %bb.0:
	ldr	d0, [x0]
	ldr	d1, [x1]
	fsub.2s	v0, v0, v1
	mov	s1, v0[1]
                                        ; kill: def $s0 killed $s0 killed $q0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__ZmlRK7Vector2f                ; -- Begin function _ZmlRK7Vector2f
	.p2align	2
__ZmlRK7Vector2f:                       ; @_ZmlRK7Vector2f
	.cfi_startproc
; %bb.0:
	ldp	s1, s3, [x0]
	fmul	s2, s0, s1
	fmul	s1, s0, s3
	mov.16b	v0, v2
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__ZdvRK7Vector2f                ; -- Begin function _ZdvRK7Vector2f
	.p2align	2
__ZdvRK7Vector2f:                       ; @_ZdvRK7Vector2f
	.cfi_startproc
; %bb.0:
	ldp	s1, s3, [x0]
	fdiv	s2, s1, s0
	fdiv	s1, s3, s0
	mov.16b	v0, v2
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__Z11RandomFloatff              ; -- Begin function _Z11RandomFloatff
	.p2align	2
__Z11RandomFloatff:                     ; @_Z11RandomFloatff
	.cfi_startproc
; %bb.0:
	stp	d9, d8, [sp, #-32]!             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset b8, -24
	.cfi_offset b9, -32
	mov.16b	v8, v0
	fsub	s9, s1, s0
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
	scvtf	s0, w0
	mov	w8, #16384                      ; =0x4000
	movk	w8, #17948, lsl #16
	fmov	s1, w8
	fdiv	s0, s0, s1
	fmadd	s0, s9, s0, s8
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp], #32               ; 16-byte Folded Reload
	ret
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ; -- Begin function _Z9LerpColor5ColorS_f
lCPI5_0:
	.long	4294967280                      ; 0xfffffff0
	.long	4294967288                      ; 0xfffffff8
lCPI5_1:
	.long	16                              ; 0x10
	.long	8                               ; 0x8
	.section	__TEXT,__text,regular,pure_instructions
	.globl	__Z9LerpColor5ColorS_f
	.p2align	2
__Z9LerpColor5ColorS_f:                 ; @_Z9LerpColor5ColorS_f
	.cfi_startproc
; %bb.0:
                                        ; kill: def $s0 killed $s0 def $q0
	and	w8, w0, #0xff
	ucvtf	s1, w8
	and	w9, w1, #0xff
	sub	w8, w9, w8
	scvtf	s2, w8
	fmadd	s1, s2, s0, s1
	fcvtzs	w8, s1
	dup.2s	v1, w0
Lloh0:
	adrp	x9, lCPI5_0@PAGE
Lloh1:
	ldr	d2, [x9, lCPI5_0@PAGEOFF]
	ushl.2s	v1, v1, v2
Lloh2:
	adrp	x9, lCPI5_1@PAGE
Lloh3:
	ldr	d3, [x9, lCPI5_1@PAGEOFF]
	dup.2s	v4, w1
	ushl.2s	v2, v4, v2
	movi	d4, #0x0000ff000000ff
	and.8b	v1, v1, v4
	ucvtf.2s	v5, v1
	and.8b	v2, v2, v4
	sub.2s	v1, v2, v1
	scvtf.2s	v1, v1
	fmla.2s	v5, v1, v0[0]
	fcvtzs.2s	v0, v5
	ushl.2s	v0, v0, v3
	dup.2s	v1, v0[1]
	orr.8b	v0, v0, v1
	fmov	w9, s0
	orr	w8, w9, w8
	orr	w0, w8, #0xff000000
	ret
	.loh AdrpLdr	Lloh2, Lloh3
	.loh AdrpAdrp	Lloh0, Lloh2
	.loh AdrpLdr	Lloh0, Lloh1
	.cfi_endproc
                                        ; -- End function
	.globl	__Z11GalaxyColorf               ; -- Begin function _Z11GalaxyColorf
	.p2align	2
__Z11GalaxyColorf:                      ; @_Z11GalaxyColorf
	.cfi_startproc
; %bb.0:
	fmov	s1, #0.50000000
	fcmp	s0, s1
	fmov	s1, #-0.50000000
	fadd	s1, s0, s1
	fadd	s1, s1, s1
	mov	w8, #1126825984                 ; =0x432a0000
	fmov	s2, w8
	mov	w8, #-1029701632                ; =0xc2a00000
	fmov	s3, w8
	fmadd	s2, s1, s3, s2
	mov	w8, #1121714176                 ; =0x42dc0000
	fmov	s3, w8
	mov	w8, #1112014848                 ; =0x42480000
	fmov	s4, w8
	fmadd	s3, s1, s4, s3
	mov	w8, #1132396544                 ; =0x437f0000
	fmov	s4, w8
	movi.2d	v5, #0000000000000000
	fmadd	s1, s1, s5, s4
	fadd	s0, s0, s0
	mov	w8, #-1029046272                ; =0xc2aa0000
	fmov	s5, w8
	fmadd	s4, s0, s5, s4
	mov	w8, #1125515264                 ; =0x43160000
	fmov	s5, w8
	mov	w8, #-1038090240                ; =0xc2200000
	fmov	s6, w8
	fmadd	s5, s0, s6, s5
	mov	w8, #1129447424                 ; =0x43520000
	fmov	s6, w8
	mov	w8, #1110704128                 ; =0x42340000
	fmov	s7, w8
	fmadd	s0, s0, s7, s6
	fcsel	s0, s1, s0, pl
	fcsel	s1, s3, s5, pl
	fcsel	s2, s2, s4, pl
	fcvtzs	w8, s2
	fcvtzs	w9, s1
	fcvtzs	w10, s0
	lsl	w9, w9, #8
	orr	w9, w9, w10, lsl #16
	orr	w8, w9, w8
	orr	w0, w8, #0xff000000
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff ; -- Begin function _Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff
	.p2align	2
__Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff: ; @_Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #304
	stp	d15, d14, [sp, #192]            ; 16-byte Folded Spill
	stp	d13, d12, [sp, #208]            ; 16-byte Folded Spill
	stp	d11, d10, [sp, #224]            ; 16-byte Folded Spill
	stp	d9, d8, [sp, #240]              ; 16-byte Folded Spill
	stp	x22, x21, [sp, #256]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #272]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #288]            ; 16-byte Folded Spill
	add	x29, sp, #288
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset b8, -56
	.cfi_offset b9, -64
	.cfi_offset b10, -72
	.cfi_offset b11, -80
	.cfi_offset b12, -88
	.cfi_offset b13, -96
	.cfi_offset b14, -104
	.cfi_offset b15, -112
	mov.16b	v9, v1
	mov.16b	v15, v0
	mov	x19, x1
	mov	x20, x0
	ldr	q0, [x1]
	str	q0, [sp, #144]
	ldur	d0, [x1, #20]
	rev64.2s	v0, v0
	str	d0, [sp, #160]
	str	xzr, [sp, #168]
	str	wzr, [sp, #176]
	add	x1, sp, #144
	bl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	ldr	w8, [x19, #16]
	cmp	w8, #1
	b.lt	LBB7_3
; %bb.1:
	mov	w21, #0                         ; =0x0
	mov	w8, #16384                      ; =0x4000
	movk	w8, #17948, lsl #16
	fmov	s10, w8
	mov	w8, #4059                       ; =0xfdb
	movk	w8, #16585, lsl #16
	str	w8, [sp, #44]                   ; 4-byte Folded Spill
	mov	w9, #1126825984                 ; =0x432a0000
	mov	w8, #-1029701632                ; =0xc2a00000
	stp	w8, w9, [sp, #36]               ; 8-byte Folded Spill
	mov	w9, #1121714176                 ; =0x42dc0000
	mov	w8, #1112014848                 ; =0x42480000
	stp	w8, w9, [sp, #28]               ; 8-byte Folded Spill
	mov	w8, #1132396544                 ; =0x437f0000
	fmov	s8, w8
	mov	w9, #-1029046272                ; =0xc2aa0000
	mov	w8, #1125515264                 ; =0x43160000
	stp	w8, w9, [sp, #20]               ; 8-byte Folded Spill
	mov	w9, #-1038090240                ; =0xc2200000
	mov	w8, #1129447424                 ; =0x43520000
	stp	w8, w9, [sp, #12]               ; 8-byte Folded Spill
	mov	w8, #1110704128                 ; =0x42340000
	str	w8, [sp, #8]                    ; 4-byte Folded Spill
	fmul	s0, s9, s9
	str	s0, [sp, #4]                    ; 4-byte Folded Spill
	movi.2d	v12, #0000000000000000
LBB7_2:                                 ; =>This Inner Loop Header: Depth=1
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
	scvtf	s0, w0
	fdiv	s0, s0, s10
	ldr	s1, [sp, #44]                   ; 4-byte Folded Reload
	fmadd	s9, s0, s1, s12
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
	scvtf	s0, w0
	fdiv	s14, s0, s10
	fadd	s13, s14, s12
	ldp	s0, s1, [x19, #28]
	fsub	s1, s1, s0
	fmadd	s0, s1, s13, s0
	str	q0, [sp, #80]                   ; 16-byte Folded Spill
	mov.16b	v0, v9
	bl	___sincosf_stret
                                        ; kill: def $s0 killed $s0 def $q0
                                        ; kill: def $s1 killed $s1 def $q1
	stp	q1, q0, [sp, #48]               ; 32-byte Folded Spill
	ldr	s0, [x19, #20]
	fmul	s0, s15, s0
	ldr	q1, [sp, #80]                   ; 16-byte Folded Reload
	fmul	s0, s1, s0
	fmul	s9, s1, s0
	ldr	s0, [sp, #4]                    ; 4-byte Folded Reload
	fmadd	s0, s1, s1, s0
	fmov	s1, #1.50000000
	bl	_powf
	fdiv	s0, s9, s0
	fsqrt	s0, s0
	ldp	q4, q3, [sp, #48]               ; 32-byte Folded Reload
	fneg	s1, s4
	mov.16b	v2, v3
	mov.s	v2[1], v1[0]
	ldrb	w8, [x19, #48]
	fmul.2s	v0, v2, v0[0]
	fneg.2s	v1, v0
	dup.2s	v2, w8
	shl.2s	v2, v2, #31
	cmlt.2s	v2, v2, #0
	bit.8b	v0, v1, v2
	ldp	s9, s1, [x19, #36]
	fsub	s11, s1, s9
	ldr	q1, [x19]
	mov.16b	v2, v4
	mov.s	v2[1], v3[0]
	ldr	q3, [sp, #80]                   ; 16-byte Folded Reload
	fmul.2s	v2, v2, v3[0]
	mov.d	v2[1], v0[0]
	fadd.4s	v0, v1, v2
	str	q0, [sp, #80]                   ; 16-byte Folded Spill
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
	scvtf	s0, w0
	fdiv	s0, s0, s10
	fmadd	s0, s11, s0, s9
	ldr	q1, [sp, #80]                   ; 16-byte Folded Reload
	str	q1, [sp, #96]
	fsqrt	s1, s0
	ldr	s2, [x19, #44]
	fmul	s1, s1, s2
	stp	s1, s0, [sp, #112]
	fmov	s0, #0.50000000
	fcmp	s14, s0
	fmov	s0, #-0.50000000
	fadd	s0, s13, s0
	fadd	s0, s0, s0
	ldp	s2, s1, [sp, #36]               ; 8-byte Folded Reload
	fmadd	s1, s0, s2, s1
	ldp	s3, s2, [sp, #28]               ; 8-byte Folded Reload
	fmadd	s2, s0, s3, s2
	fmadd	s0, s0, s12, s8
	fadd	s3, s13, s13
	ldp	s5, s4, [sp, #20]               ; 8-byte Folded Reload
	fmadd	s4, s3, s4, s8
	ldp	s6, s7, [sp, #12]               ; 8-byte Folded Reload
	fmadd	s5, s3, s7, s5
	ldr	s7, [sp, #8]                    ; 4-byte Folded Reload
	fmadd	s3, s3, s7, s6
	fcsel	s0, s0, s3, pl
	fcsel	s2, s2, s5, pl
	fcsel	s1, s1, s4, pl
	fcvtzs	w8, s1
	fcvtzs	w9, s2
	fcvtzs	w10, s0
	str	xzr, [sp, #120]
	lsl	w10, w10, #16
	orr	w9, w10, w9, lsl #8
	orr	w8, w9, w8
	orr	w8, w8, #0xff000000
	str	w8, [sp, #128]
	add	x1, sp, #96
	mov	x0, x20
	bl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	add	w21, w21, #1
	ldr	w8, [x19, #16]
	cmp	w21, w8
	b.lt	LBB7_2
LBB7_3:
	ldp	x29, x30, [sp, #288]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #272]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #256]            ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #240]              ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #224]            ; 16-byte Folded Reload
	ldp	d13, d12, [sp, #208]            ; 16-byte Folded Reload
	ldp	d15, d14, [sp, #192]            ; 16-byte Folded Reload
	add	sp, sp, #304
	ret
	.cfi_endproc
                                        ; -- End function
	.private_extern	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_ ; -- Begin function _ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	.globl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	.weak_def_can_be_hidden	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	.p2align	2
__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_: ; @_ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE9push_backB9nqe210106ERKS1_
	.cfi_startproc
; %bb.0:
	stp	x24, x23, [sp, #-64]!           ; 16-byte Folded Spill
	stp	x22, x21, [sp, #16]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	mov	x21, x1
	mov	x19, x0
	ldp	x9, x10, [x0, #8]
	cmp	x9, x10
	b.hs	LBB8_2
; %bb.1:
	ldp	q0, q1, [x21]
	ldr	w8, [x21, #32]
	str	w8, [x9, #32]
	stp	q0, q1, [x9]
	add	x21, x9, #36
	b	LBB8_6
LBB8_2:
	mov	x8, #50972                      ; =0xc71c
	movk	x8, #7281, lsl #16
	movk	x8, #29127, lsl #32
	movk	x8, #1820, lsl #48
	ldr	x20, [x19]
	sub	x22, x9, x20
	asr	x9, x22, #2
	mov	x11, #36409                     ; =0x8e39
	movk	x11, #14563, lsl #16
	movk	x11, #58254, lsl #32
	movk	x11, #36408, lsl #48
	mov	x12, #1                         ; =0x1
	madd	x9, x9, x11, x12
	cmp	x9, x8
	b.hi	LBB8_7
; %bb.3:
	sub	x10, x10, x20
	asr	x10, x10, #2
	mul	x10, x10, x11
	lsl	x11, x10, #1
	cmp	x11, x9
	csel	x9, x11, x9, hi
	mov	x11, #58254                     ; =0xe38e
	movk	x11, #36408, lsl #16
	movk	x11, #14563, lsl #32
	movk	x11, #910, lsl #48
	cmp	x10, x11
	csel	x9, x9, x8, lo
	cmp	x9, x8
	b.hi	LBB8_8
; %bb.4:
	add	x8, x9, x9, lsl #3
	lsl	x23, x8, #2
	mov	x0, x23
	bl	__Znwm
	mov	x24, x0
	add	x8, x0, x22
	add	x23, x0, x23
	ldp	q0, q1, [x21]
	stp	q0, q1, [x8]
	ldr	w9, [x21, #32]
	str	w9, [x8, #32]
	add	x21, x8, #36
	mov	x1, x20
	mov	x2, x22
	bl	_memcpy
	stp	x24, x21, [x19]
	str	x23, [x19, #16]
	cbz	x20, LBB8_6
; %bb.5:
	mov	x0, x20
	bl	__ZdlPv
LBB8_6:
	str	x21, [x19, #8]
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #16]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp], #64             ; 16-byte Folded Reload
	ret
LBB8_7:
	bl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
LBB8_8:
	bl	__ZSt28__throw_bad_array_new_lengthB9nqe210106v
	.cfi_endproc
                                        ; -- End function
	.globl	__Z11TotalEnergyRKNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff ; -- Begin function _Z11TotalEnergyRKNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	.p2align	2
__Z11TotalEnergyRKNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff: ; @_Z11TotalEnergyRKNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	.cfi_startproc
; %bb.0:
	ldp	x8, x9, [x0]
	sub	x9, x9, x8
	asr	x9, x9, #2
	mov	x10, #36409                     ; =0x8e39
	movk	x10, #14563, lsl #16
	movk	x10, #58254, lsl #32
	movk	x10, #36408, lsl #48
	mul	x10, x9, x10
	cmp	w10, #1
	b.lt	LBB9_7
; %bb.1:
	mov	x9, #0                          ; =0x0
	and	x10, x10, #0x7fffffff
	add	x11, x8, #36
	sub	x12, x10, #1
	movi.2d	v2, #0000000000000000
	mov	w13, #36                        ; =0x24
	fmov	s3, #0.50000000
	movi.2d	v4, #0000000000000000
	b	LBB9_3
LBB9_2:                                 ;   in Loop: Header=BB9_3 Depth=1
	fmul	s5, s5, s3
	ldp	s6, s7, [x14, #8]
	fmul	s7, s7, s7
	fmadd	s6, s6, s6, s7
	fmadd	s2, s5, s6, s2
	add	x11, x11, #36
	sub	x12, x12, #1
	cmp	x9, x10
	b.eq	LBB9_6
LBB9_3:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB9_5 Depth 2
	madd	x14, x9, x13, x8
	ldr	s5, [x14, #20]
	add	x9, x9, #1
	cmp	x9, x10
	b.hs	LBB9_2
; %bb.4:                                ;   in Loop: Header=BB9_3 Depth=1
	ldp	s6, s7, [x14]
	fmul	s16, s0, s5
	mov	x15, x12
	mov	x16, x11
LBB9_5:                                 ;   Parent Loop BB9_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	s17, s18, [x16]
	fsub	s17, s17, s6
	fsub	s18, s18, s7
	fmul	s18, s18, s18
	fmadd	s17, s17, s17, s18
	fmadd	s17, s1, s1, s17
	fsqrt	s17, s17
	ldr	s18, [x16, #20]
	fmul	s18, s16, s18
	fdiv	s17, s18, s17
	fsub	s4, s4, s17
	add	x16, x16, #36
	subs	x15, x15, #1
	b.ne	LBB9_5
	b	LBB9_2
LBB9_6:
	fadd	s0, s4, s2
	ret
LBB9_7:
	movi.2d	v0, #0000000000000000
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff ; -- Begin function _Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	.p2align	2
__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff: ; @_Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	.cfi_startproc
; %bb.0:
	ldp	x9, x8, [x0]
	sub	x8, x8, x9
	asr	x8, x8, #2
	mov	x9, #36409                      ; =0x8e39
	movk	x9, #14563, lsl #16
	movk	x9, #58254, lsl #32
	movk	x9, #36408, lsl #48
	mul	x9, x8, x9
	cmp	w9, #1
	b.lt	LBB10_7
; %bb.1:
	mov	x8, #0                          ; =0x0
	and	x9, x9, #0x7fffffff
	mov	w10, #36                        ; =0x24
	b	LBB10_3
LBB10_2:                                ;   in Loop: Header=BB10_3 Depth=1
	str	d2, [x12, #24]
	add	x8, x8, #1
	cmp	x8, x9
	b.eq	LBB10_7
LBB10_3:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB10_5 Depth 2
	ldr	x11, [x0]
	madd	x12, x8, x10, x11
	movi	d2, #0000000000000000
	mov	x13, x9
	mov	x14, x8
	b	LBB10_5
LBB10_4:                                ;   in Loop: Header=BB10_5 Depth=2
	sub	x14, x14, #1
	add	x11, x11, #36
	subs	x13, x13, #1
	b.eq	LBB10_2
LBB10_5:                                ;   Parent Loop BB10_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	cbz	x14, LBB10_4
; %bb.6:                                ;   in Loop: Header=BB10_5 Depth=2
	ldr	s3, [x11, #20]
	fmul	s3, s0, s3
	ldr	d4, [x11]
	ldr	d5, [x12]
	fsub.2s	v4, v4, v5
	fmul.2s	v5, v4, v4
	mov	s5, v5[1]
	fmadd	s5, s4, s4, s5
	fmadd	s5, s1, s1, s5
	fmul.2s	v3, v4, v3[0]
	fsqrt	s4, s5
	fmul	s4, s5, s4
	dup.2s	v4, v4[0]
	fdiv.2s	v3, v3, v4
	fadd.2s	v2, v2, v3
	b	LBB10_4
LBB10_7:
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__Z11PhysicsStepRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEfff ; -- Begin function _Z11PhysicsStepRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEfff
	.p2align	2
__Z11PhysicsStepRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEfff: ; @_Z11PhysicsStepRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEfff
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #48
	stp	x20, x19, [sp, #16]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #32]             ; 16-byte Folded Spill
	add	x29, sp, #32
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
                                        ; kill: def $s2 killed $s2 def $q2
	mov	x19, x0
	ldp	x8, x9, [x0]
	cmp	x8, x9
	b.eq	LBB11_3
; %bb.1:
	fmov	s3, #0.50000000
	fmul	s6, s2, s3
LBB11_2:                                ; =>This Inner Loop Header: Depth=1
	ldr	d3, [x8, #24]
	fmul.2s	v3, v3, v6[0]
	ldp	d5, d4, [x8]
	fadd.2s	v3, v3, v4
	fmul.2s	v4, v3, v2[0]
	fadd.2s	v4, v4, v5
	stp	d4, d3, [x8]
	add	x8, x8, #36
	cmp	x8, x9
	b.ne	LBB11_2
LBB11_3:
	str	q2, [sp]                        ; 16-byte Folded Spill
	mov	x0, x19
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	ldp	x12, x8, [x19]
	cmp	x12, x8
	b.eq	LBB11_9
; %bb.4:
	fmov	s0, #0.50000000
	ldr	q1, [sp]                        ; 16-byte Folded Reload
	fmul	s0, s1, s0
	sub	x9, x8, x12
	sub	x10, x9, #36
	mov	x9, x12
	cmp	x10, #36
	b.lo	LBB11_8
; %bb.5:
	mov	x9, #58255                      ; =0xe38f
	movk	x9, #36408, lsl #16
	movk	x9, #14563, lsl #32
	movk	x9, #58254, lsl #48
	umulh	x9, x10, x9
	lsr	x9, x9, #5
	add	x10, x9, #1
	and	x11, x10, #0xffffffffffffffe
	mov	w9, #36                         ; =0x24
	madd	x9, x11, x9, x12
	add	x12, x12, #44
	mov	x13, x11
LBB11_6:                                ; =>This Inner Loop Header: Depth=1
	ldur	d1, [x12, #-20]
	fmul.2s	v1, v1, v0[0]
	ldur	d2, [x12, #-36]
	fadd.2s	v1, v1, v2
	stur	d1, [x12, #-36]
	ldr	d1, [x12, #16]
	fmul.2s	v1, v1, v0[0]
	ldr	d2, [x12]
	fadd.2s	v1, v1, v2
	str	d1, [x12], #72
	subs	x13, x13, #2
	b.ne	LBB11_6
; %bb.7:
	cmp	x10, x11
	b.eq	LBB11_9
LBB11_8:                                ; =>This Inner Loop Header: Depth=1
	ldr	d1, [x9, #24]
	fmul.2s	v1, v1, v0[0]
	ldr	d2, [x9, #8]
	fadd.2s	v1, v1, v2
	str	d1, [x9, #8]
	add	x9, x9, #36
	cmp	x9, x8
	b.ne	LBB11_8
LBB11_9:
	ldp	x29, x30, [sp, #32]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #48
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	__Z5Benchifff                   ; -- Begin function _Z5Benchifff
	.p2align	2
__Z5Benchifff:                          ; @_Z5Benchifff
Lfunc_begin0:
	.cfi_startproc
	.cfi_personality 155, ___gxx_personality_v0
	.cfi_lsda 16, Lexception0
; %bb.0:
	sub	sp, sp, #256
	stp	d15, d14, [sp, #96]             ; 16-byte Folded Spill
	stp	d13, d12, [sp, #112]            ; 16-byte Folded Spill
	stp	d11, d10, [sp, #128]            ; 16-byte Folded Spill
	stp	d9, d8, [sp, #144]              ; 16-byte Folded Spill
	stp	x28, x27, [sp, #160]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #176]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #192]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #208]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #224]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #240]            ; 16-byte Folded Spill
	add	x29, sp, #240
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	.cfi_offset w27, -88
	.cfi_offset w28, -96
	.cfi_offset b8, -104
	.cfi_offset b9, -112
	.cfi_offset b10, -120
	.cfi_offset b11, -128
	.cfi_offset b12, -136
	.cfi_offset b13, -144
	.cfi_offset b14, -152
	.cfi_offset b15, -160
                                        ; kill: def $s2 killed $s2 def $q2
	str	q2, [sp, #32]                   ; 16-byte Folded Spill
	stp	s0, s1, [sp, #48]               ; 8-byte Folded Spill
	mov	x22, x0
	stp	xzr, xzr, [sp, #56]
	str	xzr, [sp, #72]
Ltmp0:
Lloh4:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh5:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
Lloh6:
	adrp	x1, l_.str@PAGE
Lloh7:
	add	x1, x1, l_.str@PAGEOFF
	mov	w2, #38                         ; =0x26
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp1:
; %bb.1:
	mov	x19, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp2:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp3:
; %bb.2:
Ltmp4:
Lloh8:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh9:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp5:
; %bb.3:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp6:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp7:
; %bb.4:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp9:
	mov	x0, x19
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp10:
; %bb.5:
Ltmp11:
	mov	x0, x19
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp12:
; %bb.6:
Ltmp13:
Lloh10:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh11:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
Lloh12:
	adrp	x1, l_.str.1@PAGE
Lloh13:
	add	x1, x1, l_.str.1@PAGEOFF
	mov	w2, #4                          ; =0x4
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp14:
; %bb.7:
Ltmp15:
	mov	x1, x22
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEElsEi
Ltmp16:
; %bb.8:
	mov	x19, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp17:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp18:
; %bb.9:
Ltmp19:
Lloh14:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh15:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp20:
; %bb.10:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp21:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp22:
; %bb.11:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp24:
	mov	x0, x19
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp25:
; %bb.12:
Ltmp26:
	mov	x0, x19
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp27:
; %bb.13:
Ltmp28:
	mov	w0, #42                         ; =0x2a
	bl	_SetRandomSeed
Ltmp29:
; %bb.14:
	str	x22, [sp, #16]                  ; 8-byte Folded Spill
	cbz	w22, LBB12_31
; %bb.15:
	tbnz	w22, #31, LBB12_83
; %bb.16:
	sxtw	x20, w22
	add	x8, x20, x20, lsl #3
	lsl	x0, x8, #2
Ltmp30:
	bl	__Znwm
Ltmp31:
; %bb.17:
	mov	x19, x0
	mov	x25, #50972                     ; =0xc71c
	movk	x25, #7281, lsl #16
	movk	x25, #29127, lsl #32
	movk	x25, #1820, lsl #48
	mov	w8, #36                         ; =0x24
	smaddl	x8, w20, w8, x0
	stp	x0, x0, [sp, #56]
	str	x8, [sp, #72]
	fmov	s10, #-10.00000000
	fmov	s11, #20.00000000
	mov	w26, #1073741824                ; =0x40000000
	mov	w27, #-1                        ; =0xffffffff
	fmov	s12, #1.00000000
	mov	x28, #36409                     ; =0x8e39
	movk	x28, #14563, lsl #16
	movk	x28, #58254, lsl #32
	movk	x28, #36408, lsl #48
	mov	x20, x22
	b	LBB12_20
LBB12_18:                               ;   in Loop: Header=BB12_20 Depth=1
	stp	s13, s14, [x19]
	stp	s15, s9, [x19, #8]
	str	w26, [x19, #16]
	str	s8, [x19, #20]
	str	xzr, [x19, #24]
	str	w27, [x19, #32]
	add	x19, x19, #36
LBB12_19:                               ;   in Loop: Header=BB12_20 Depth=1
	str	x19, [sp, #64]
	subs	w20, w20, #1
	b.eq	LBB12_32
LBB12_20:                               ; =>This Inner Loop Header: Depth=1
Ltmp32:
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
Ltmp33:
; %bb.21:                               ;   in Loop: Header=BB12_20 Depth=1
Ltmp34:
	mov	x21, x0
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
Ltmp35:
; %bb.22:                               ;   in Loop: Header=BB12_20 Depth=1
Ltmp37:
	mov	x22, x0
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
Ltmp38:
; %bb.23:                               ;   in Loop: Header=BB12_20 Depth=1
Ltmp39:
	mov	x23, x0
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
Ltmp40:
; %bb.24:                               ;   in Loop: Header=BB12_20 Depth=1
Ltmp42:
	mov	x24, x0
	mov	w0, #0                          ; =0x0
	mov	w1, #10000                      ; =0x2710
	bl	_GetRandomValue
Ltmp43:
; %bb.25:                               ;   in Loop: Header=BB12_20 Depth=1
	scvtf	s0, w21
	mov	w8, #16384                      ; =0x4000
	movk	w8, #17948, lsl #16
	fmov	s1, w8
	fdiv	s0, s0, s1
	mov	w8, #-1007026176                ; =0xc3fa0000
	fmov	s2, w8
	mov	w8, #1148846080                 ; =0x447a0000
	fmov	s3, w8
	fmadd	s13, s0, s3, s2
	scvtf	s0, w22
	fdiv	s0, s0, s1
	fmadd	s14, s0, s3, s2
	scvtf	s0, w23
	fdiv	s0, s0, s1
	fmadd	s15, s0, s11, s10
	scvtf	s0, w24
	fdiv	s0, s0, s1
	fmadd	s9, s0, s11, s10
	scvtf	s0, w0
	fdiv	s0, s0, s1
	fadd	s8, s0, s12
	ldr	x8, [sp, #72]
	cmp	x19, x8
	b.lo	LBB12_18
; %bb.26:                               ;   in Loop: Header=BB12_20 Depth=1
	ldr	x21, [sp, #56]
	sub	x22, x19, x21
	asr	x9, x22, #2
	mov	x10, #1                         ; =0x1
	madd	x9, x9, x28, x10
	cmp	x9, x25
	b.hi	LBB12_81
; %bb.27:                               ;   in Loop: Header=BB12_20 Depth=1
	sub	x8, x8, x21
	asr	x8, x8, #2
	mul	x8, x8, x28
	lsl	x10, x8, #1
	cmp	x10, x9
	csel	x9, x10, x9, hi
	mov	x10, #58254                     ; =0xe38e
	movk	x10, #36408, lsl #16
	movk	x10, #14563, lsl #32
	movk	x10, #910, lsl #48
	cmp	x8, x10
	csel	x19, x9, x25, lo
	cmp	x19, x25
	b.hi	LBB12_82
; %bb.28:                               ;   in Loop: Header=BB12_20 Depth=1
	add	x8, x19, x19, lsl #3
	lsl	x0, x8, #2
Ltmp44:
	bl	__Znwm
Ltmp45:
; %bb.29:                               ;   in Loop: Header=BB12_20 Depth=1
	mov	x23, x0
	add	x8, x0, x22
	stp	s13, s14, [x8]
	mov	w9, #36                         ; =0x24
	madd	x24, x19, x9, x0
	stp	s15, s9, [x8, #8]
	str	w26, [x8, #16]
	str	s8, [x8, #20]
	str	xzr, [x8, #24]
	add	x19, x8, #36
	str	w27, [x8, #32]
	mov	x1, x21
	mov	x2, x22
	bl	_memcpy
	stp	x23, x19, [sp, #56]
	str	x24, [sp, #72]
	cbz	x21, LBB12_19
; %bb.30:                               ;   in Loop: Header=BB12_20 Depth=1
	mov	x0, x21
	bl	__ZdlPv
	b	LBB12_19
LBB12_31:
	mov	x19, #0                         ; =0x0
LBB12_32:
	add	x0, sp, #56
	ldp	s0, s1, [sp, #48]               ; 8-byte Folded Reload
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	bl	__ZNSt3__16chrono12steady_clock3nowEv
	mov	x21, x0
	ldr	x8, [sp, #16]                   ; 8-byte Folded Reload
	scvtf	d0, w8
	sub	w8, w8, #1
	scvtf	d1, w8
	fmul	d10, d0, d1
	mov	x8, #2147483648                 ; =0x80000000
	movk	x8, #56467, lsl #32
	movk	x8, #16852, lsl #48
	fmov	d0, x8
	fdiv	d0, d0, d10
	fcvtzs	w23, d0
	cmp	w23, #1
	ldr	q3, [sp, #32]                   ; 16-byte Folded Reload
	b.lt	LBB12_43
; %bb.33:
	mov	w20, #0                         ; =0x0
	ldr	x24, [sp, #56]
	fmov	s0, #0.50000000
	fmul	s4, s3, s0
	sub	x8, x19, x24
	sub	x25, x8, #36
	mov	x8, #58255                      ; =0xe38f
	movk	x8, #36408, lsl #16
	movk	x8, #14563, lsl #32
	movk	x8, #58254, lsl #48
	umulh	x8, x25, x8
	lsr	x8, x8, #5
	add	x26, x8, #1
	and	x27, x26, #0xffffffffffffffe
	mov	w8, #36                         ; =0x24
	madd	x28, x27, x8, x24
	add	x22, x24, #44
	str	q4, [sp, #16]                   ; 16-byte Folded Spill
	b	LBB12_36
LBB12_34:                               ;   in Loop: Header=BB12_36 Depth=1
	add	x0, sp, #56
	ldp	s0, s1, [sp, #48]               ; 8-byte Folded Reload
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	ldr	q4, [sp, #16]                   ; 16-byte Folded Reload
LBB12_35:                               ;   in Loop: Header=BB12_36 Depth=1
	add	w20, w20, #1
	cmp	w20, w23
	ldr	q3, [sp, #32]                   ; 16-byte Folded Reload
	b.eq	LBB12_43
LBB12_36:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB12_37 Depth 2
                                        ;     Child Loop BB12_40 Depth 2
                                        ;     Child Loop BB12_42 Depth 2
	mov	x8, x24
	cmp	x24, x19
	b.eq	LBB12_34
LBB12_37:                               ;   Parent Loop BB12_36 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	d0, [x8, #24]
	fmul.2s	v0, v0, v4[0]
	ldp	d2, d1, [x8]
	fadd.2s	v0, v0, v1
	fmul.2s	v1, v0, v3[0]
	fadd.2s	v1, v1, v2
	stp	d1, d0, [x8]
	add	x8, x8, #36
	cmp	x8, x19
	b.ne	LBB12_37
; %bb.38:                               ;   in Loop: Header=BB12_36 Depth=1
	add	x0, sp, #56
	ldp	s0, s1, [sp, #48]               ; 8-byte Folded Reload
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	ldr	q4, [sp, #16]                   ; 16-byte Folded Reload
	mov	x8, x24
	cmp	x25, #36
	b.lo	LBB12_42
; %bb.39:                               ;   in Loop: Header=BB12_36 Depth=1
	mov	x8, x22
	mov	x9, x27
LBB12_40:                               ;   Parent Loop BB12_36 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldur	d0, [x8, #-20]
	fmul.2s	v0, v0, v4[0]
	ldur	d1, [x8, #-36]
	fadd.2s	v0, v0, v1
	stur	d0, [x8, #-36]
	ldr	d0, [x8, #16]
	fmul.2s	v0, v0, v4[0]
	ldr	d1, [x8]
	fadd.2s	v0, v0, v1
	str	d0, [x8], #72
	subs	x9, x9, #2
	b.ne	LBB12_40
; %bb.41:                               ;   in Loop: Header=BB12_36 Depth=1
	mov	x8, x28
	cmp	x26, x27
	b.eq	LBB12_35
LBB12_42:                               ;   Parent Loop BB12_36 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	d0, [x8, #24]
	fmul.2s	v0, v0, v4[0]
	ldr	d1, [x8, #8]
	fadd.2s	v0, v0, v1
	str	d0, [x8, #8]
	add	x8, x8, #36
	cmp	x8, x19
	b.ne	LBB12_42
	b	LBB12_35
LBB12_43:
	bl	__ZNSt3__16chrono12steady_clock3nowEv
	sub	x8, x0, x21
	scvtf	d0, x8
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d1, x8
	fdiv	d8, d0, d1
Ltmp55:
	str	d8, [sp]
Lloh16:
	adrp	x0, l_.str.2@PAGE
Lloh17:
	add	x0, x0, l_.str.2@PAGEOFF
	bl	_TextFormat
Ltmp56:
; %bb.44:
	mov	x20, x0
	bl	_strlen
	mov	x2, x0
Ltmp57:
Lloh18:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh19:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
	mov	x1, x20
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp58:
; %bb.45:
	mov	x20, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp59:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp60:
; %bb.46:
Ltmp61:
Lloh20:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh21:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp62:
; %bb.47:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp63:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp64:
; %bb.48:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp66:
	mov	x0, x20
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp67:
; %bb.49:
Ltmp68:
	mov	x0, x20
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp69:
; %bb.50:
	scvtf	d0, w23
	fdiv	d8, d8, d0
	mov	x8, #70368744177664             ; =0x400000000000
	movk	x8, #16527, lsl #48
	fmov	d0, x8
	fmul	d0, d8, d0
Ltmp70:
	str	d0, [sp]
Lloh22:
	adrp	x0, l_.str.3@PAGE
Lloh23:
	add	x0, x0, l_.str.3@PAGEOFF
	bl	_TextFormat
Ltmp71:
; %bb.51:
	mov	x20, x0
	bl	_strlen
	mov	x2, x0
Ltmp72:
Lloh24:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh25:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
	mov	x1, x20
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp73:
; %bb.52:
	mov	x20, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp74:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp75:
; %bb.53:
Ltmp76:
Lloh26:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh27:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp77:
; %bb.54:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp78:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp79:
; %bb.55:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp81:
	mov	x0, x20
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp82:
; %bb.56:
Ltmp83:
	mov	x0, x20
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp84:
; %bb.57:
	fdiv	d0, d10, d8
Ltmp85:
	str	d0, [sp]
Lloh28:
	adrp	x0, l_.str.4@PAGE
Lloh29:
	add	x0, x0, l_.str.4@PAGEOFF
	bl	_TextFormat
Ltmp86:
; %bb.58:
	mov	x20, x0
	bl	_strlen
	mov	x2, x0
Ltmp87:
Lloh30:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh31:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
	mov	x1, x20
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp88:
; %bb.59:
	mov	x20, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp89:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp90:
; %bb.60:
Ltmp91:
Lloh32:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh33:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp92:
; %bb.61:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp93:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp94:
; %bb.62:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp96:
	mov	x0, x20
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp97:
; %bb.63:
Ltmp98:
	mov	x0, x20
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp99:
; %bb.64:
	ldr	x20, [sp, #56]
	cmp	x20, x19
	b.eq	LBB12_70
; %bb.65:
	sub	x8, x19, x20
	sub	x9, x8, #36
	movi.2d	v0, #0000000000000000
	mov	x8, x20
	cmp	x9, #108
	b.lo	LBB12_69
; %bb.66:
	mov	x8, #58255                      ; =0xe38f
	movk	x8, #36408, lsl #16
	movk	x8, #14563, lsl #32
	movk	x8, #58254, lsl #48
	umulh	x8, x9, x8
	lsr	x8, x8, #5
	add	x9, x8, #1
	and	x10, x9, #0xffffffffffffffc
	mov	w8, #36                         ; =0x24
	madd	x8, x10, x8, x20
	add	x11, x20, #72
	mov	x12, x10
LBB12_67:                               ; =>This Inner Loop Header: Depth=1
	ldp	s1, s2, [x11, #-72]
	ldp	s3, s4, [x11, #-36]
	ldp	s5, s6, [x11]
	ldp	s7, s16, [x11, #36]
	fadd	s1, s1, s2
	fadd	s2, s3, s4
	fadd	s3, s5, s6
	fadd	s4, s7, s16
	fcvt	d1, s1
	fcvt	d2, s2
	fcvt	d3, s3
	fcvt	d4, s4
	fadd	d0, d0, d1
	fadd	d0, d0, d2
	fadd	d0, d0, d3
	fadd	d0, d0, d4
	add	x11, x11, #144
	subs	x12, x12, #4
	b.ne	LBB12_67
; %bb.68:
	cmp	x9, x10
	b.eq	LBB12_71
LBB12_69:                               ; =>This Inner Loop Header: Depth=1
	ldp	s1, s2, [x8], #36
	fadd	s1, s1, s2
	fcvt	d1, s1
	fadd	d0, d0, d1
	cmp	x8, x19
	b.ne	LBB12_69
	b	LBB12_71
LBB12_70:
	movi.2d	v0, #0000000000000000
LBB12_71:
Ltmp101:
	str	d0, [sp]
Lloh34:
	adrp	x0, l_.str.5@PAGE
Lloh35:
	add	x0, x0, l_.str.5@PAGEOFF
	bl	_TextFormat
Ltmp102:
; %bb.72:
	mov	x19, x0
	bl	_strlen
	mov	x2, x0
Ltmp103:
Lloh36:
	adrp	x0, __ZNSt3__14coutE@GOTPAGE
Lloh37:
	ldr	x0, [x0, __ZNSt3__14coutE@GOTPAGEOFF]
	mov	x1, x19
	bl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Ltmp104:
; %bb.73:
	mov	x19, x0
	ldr	x8, [x0]
	ldur	x9, [x8, #-24]
Ltmp105:
	add	x8, sp, #80
	add	x0, x0, x9
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp106:
; %bb.74:
Ltmp107:
Lloh38:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh39:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #80
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp108:
; %bb.75:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp109:
	mov	w1, #10                         ; =0xa
	blr	x8
Ltmp110:
; %bb.76:
	mov	x21, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
Ltmp112:
	mov	x0, x19
	mov	x1, x21
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE3putEc
Ltmp113:
; %bb.77:
Ltmp114:
	mov	x0, x19
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE5flushEv
Ltmp115:
; %bb.78:
	cbz	x20, LBB12_80
; %bb.79:
	mov	x0, x20
	bl	__ZdlPv
LBB12_80:
	ldp	x29, x30, [sp, #240]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #224]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #208]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #192]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #176]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #160]            ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #144]              ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #128]            ; 16-byte Folded Reload
	ldp	d13, d12, [sp, #112]            ; 16-byte Folded Reload
	ldp	d15, d14, [sp, #96]             ; 16-byte Folded Reload
	add	sp, sp, #256
	ret
LBB12_81:
Ltmp49:
	bl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
Ltmp50:
	b	LBB12_84
LBB12_82:
Ltmp47:
	bl	__ZSt28__throw_bad_array_new_lengthB9nqe210106v
Ltmp48:
	b	LBB12_84
LBB12_83:
Ltmp52:
	bl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
Ltmp53:
LBB12_84:
	brk	#0x1
LBB12_85:
Ltmp111:
	b	LBB12_91
LBB12_86:
Ltmp95:
	b	LBB12_91
LBB12_87:
Ltmp80:
	b	LBB12_91
LBB12_88:
Ltmp65:
	b	LBB12_91
LBB12_89:
Ltmp23:
	b	LBB12_91
LBB12_90:
Ltmp8:
LBB12_91:
	mov	x19, x0
	add	x0, sp, #80
	bl	__ZNSt3__16localeD1Ev
	mov	x0, x19
	b	LBB12_99
LBB12_92:
Ltmp116:
	b	LBB12_99
LBB12_93:
Ltmp54:
	b	LBB12_99
LBB12_94:
Ltmp100:
	b	LBB12_99
LBB12_95:
Ltmp51:
	b	LBB12_99
LBB12_96:
Ltmp46:
	b	LBB12_99
LBB12_97:
Ltmp36:
	b	LBB12_99
LBB12_98:
Ltmp41:
LBB12_99:
	ldr	x8, [sp, #56]
	cbz	x8, LBB12_101
; %bb.100:
	mov	x19, x0
	mov	x0, x8
	bl	__ZdlPv
	mov	x0, x19
LBB12_101:
	bl	__Unwind_Resume
	.loh AdrpAdd	Lloh6, Lloh7
	.loh AdrpLdrGot	Lloh4, Lloh5
	.loh AdrpLdrGot	Lloh8, Lloh9
	.loh AdrpAdd	Lloh12, Lloh13
	.loh AdrpLdrGot	Lloh10, Lloh11
	.loh AdrpLdrGot	Lloh14, Lloh15
	.loh AdrpAdd	Lloh16, Lloh17
	.loh AdrpLdrGot	Lloh18, Lloh19
	.loh AdrpLdrGot	Lloh20, Lloh21
	.loh AdrpAdd	Lloh22, Lloh23
	.loh AdrpLdrGot	Lloh24, Lloh25
	.loh AdrpLdrGot	Lloh26, Lloh27
	.loh AdrpAdd	Lloh28, Lloh29
	.loh AdrpLdrGot	Lloh30, Lloh31
	.loh AdrpLdrGot	Lloh32, Lloh33
	.loh AdrpAdd	Lloh34, Lloh35
	.loh AdrpLdrGot	Lloh36, Lloh37
	.loh AdrpLdrGot	Lloh38, Lloh39
Lfunc_end0:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table12:
Lexception0:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	255                             ; @TType Encoding = omit
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end0-Lcst_begin0
Lcst_begin0:
	.uleb128 Ltmp0-Lfunc_begin0             ; >> Call Site 1 <<
	.uleb128 Ltmp3-Ltmp0                    ;   Call between Ltmp0 and Ltmp3
	.uleb128 Ltmp54-Lfunc_begin0            ;     jumps to Ltmp54
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp4-Lfunc_begin0             ; >> Call Site 2 <<
	.uleb128 Ltmp7-Ltmp4                    ;   Call between Ltmp4 and Ltmp7
	.uleb128 Ltmp8-Lfunc_begin0             ;     jumps to Ltmp8
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp9-Lfunc_begin0             ; >> Call Site 3 <<
	.uleb128 Ltmp18-Ltmp9                   ;   Call between Ltmp9 and Ltmp18
	.uleb128 Ltmp54-Lfunc_begin0            ;     jumps to Ltmp54
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp19-Lfunc_begin0            ; >> Call Site 4 <<
	.uleb128 Ltmp22-Ltmp19                  ;   Call between Ltmp19 and Ltmp22
	.uleb128 Ltmp23-Lfunc_begin0            ;     jumps to Ltmp23
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp24-Lfunc_begin0            ; >> Call Site 5 <<
	.uleb128 Ltmp31-Ltmp24                  ;   Call between Ltmp24 and Ltmp31
	.uleb128 Ltmp54-Lfunc_begin0            ;     jumps to Ltmp54
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp32-Lfunc_begin0            ; >> Call Site 6 <<
	.uleb128 Ltmp35-Ltmp32                  ;   Call between Ltmp32 and Ltmp35
	.uleb128 Ltmp36-Lfunc_begin0            ;     jumps to Ltmp36
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp37-Lfunc_begin0            ; >> Call Site 7 <<
	.uleb128 Ltmp40-Ltmp37                  ;   Call between Ltmp37 and Ltmp40
	.uleb128 Ltmp41-Lfunc_begin0            ;     jumps to Ltmp41
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp42-Lfunc_begin0            ; >> Call Site 8 <<
	.uleb128 Ltmp45-Ltmp42                  ;   Call between Ltmp42 and Ltmp45
	.uleb128 Ltmp46-Lfunc_begin0            ;     jumps to Ltmp46
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp45-Lfunc_begin0            ; >> Call Site 9 <<
	.uleb128 Ltmp55-Ltmp45                  ;   Call between Ltmp45 and Ltmp55
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp55-Lfunc_begin0            ; >> Call Site 10 <<
	.uleb128 Ltmp60-Ltmp55                  ;   Call between Ltmp55 and Ltmp60
	.uleb128 Ltmp100-Lfunc_begin0           ;     jumps to Ltmp100
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp61-Lfunc_begin0            ; >> Call Site 11 <<
	.uleb128 Ltmp64-Ltmp61                  ;   Call between Ltmp61 and Ltmp64
	.uleb128 Ltmp65-Lfunc_begin0            ;     jumps to Ltmp65
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp66-Lfunc_begin0            ; >> Call Site 12 <<
	.uleb128 Ltmp75-Ltmp66                  ;   Call between Ltmp66 and Ltmp75
	.uleb128 Ltmp100-Lfunc_begin0           ;     jumps to Ltmp100
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp76-Lfunc_begin0            ; >> Call Site 13 <<
	.uleb128 Ltmp79-Ltmp76                  ;   Call between Ltmp76 and Ltmp79
	.uleb128 Ltmp80-Lfunc_begin0            ;     jumps to Ltmp80
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp81-Lfunc_begin0            ; >> Call Site 14 <<
	.uleb128 Ltmp90-Ltmp81                  ;   Call between Ltmp81 and Ltmp90
	.uleb128 Ltmp100-Lfunc_begin0           ;     jumps to Ltmp100
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp91-Lfunc_begin0            ; >> Call Site 15 <<
	.uleb128 Ltmp94-Ltmp91                  ;   Call between Ltmp91 and Ltmp94
	.uleb128 Ltmp95-Lfunc_begin0            ;     jumps to Ltmp95
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp96-Lfunc_begin0            ; >> Call Site 16 <<
	.uleb128 Ltmp99-Ltmp96                  ;   Call between Ltmp96 and Ltmp99
	.uleb128 Ltmp100-Lfunc_begin0           ;     jumps to Ltmp100
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp101-Lfunc_begin0           ; >> Call Site 17 <<
	.uleb128 Ltmp106-Ltmp101                ;   Call between Ltmp101 and Ltmp106
	.uleb128 Ltmp116-Lfunc_begin0           ;     jumps to Ltmp116
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp107-Lfunc_begin0           ; >> Call Site 18 <<
	.uleb128 Ltmp110-Ltmp107                ;   Call between Ltmp107 and Ltmp110
	.uleb128 Ltmp111-Lfunc_begin0           ;     jumps to Ltmp111
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp112-Lfunc_begin0           ; >> Call Site 19 <<
	.uleb128 Ltmp115-Ltmp112                ;   Call between Ltmp112 and Ltmp115
	.uleb128 Ltmp116-Lfunc_begin0           ;     jumps to Ltmp116
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp49-Lfunc_begin0            ; >> Call Site 20 <<
	.uleb128 Ltmp48-Ltmp49                  ;   Call between Ltmp49 and Ltmp48
	.uleb128 Ltmp51-Lfunc_begin0            ;     jumps to Ltmp51
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp52-Lfunc_begin0            ; >> Call Site 21 <<
	.uleb128 Ltmp53-Ltmp52                  ;   Call between Ltmp52 and Ltmp53
	.uleb128 Ltmp54-Lfunc_begin0            ;     jumps to Ltmp54
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp53-Lfunc_begin0            ; >> Call Site 22 <<
	.uleb128 Lfunc_end0-Ltmp53              ;   Call between Ltmp53 and Lfunc_end0
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end0:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__literal16,16byte_literals
	.p2align	4, 0x0                          ; -- Begin function main
lCPI13_0:
	.long	0x469c4000                      ; float 2.0E+4
	.long	0x41000000                      ; float 8
	.long	0x42480000                      ; float 50
	.long	0x437a0000                      ; float 250
lCPI13_2:
	.long	0xc4160000                      ; float -600
	.long	0x00000000                      ; float 0
	.long	0x41f00000                      ; float 30
	.long	0x41700000                      ; float 15
lCPI13_3:
	.long	0x44160000                      ; float 600
	.long	0x00000000                      ; float 0
	.long	0xc2700000                      ; float -60
	.long	0xc1200000                      ; float -10
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0
lCPI13_1:
	.long	0x3f800000                      ; float 1
	.long	0x40000000                      ; float 2
lCPI13_4:
	.long	0x44200000                      ; float 640
	.long	0x43b40000                      ; float 360
	.section	__TEXT,__text,regular,pure_instructions
	.globl	_main
	.p2align	2
_main:                                  ; @main
Lfunc_begin1:
	.cfi_startproc
	.cfi_personality 155, ___gxx_personality_v0
	.cfi_lsda 16, Lexception1
; %bb.0:
	sub	sp, sp, #496
	stp	d15, d14, [sp, #336]            ; 16-byte Folded Spill
	stp	d13, d12, [sp, #352]            ; 16-byte Folded Spill
	stp	d11, d10, [sp, #368]            ; 16-byte Folded Spill
	stp	d9, d8, [sp, #384]              ; 16-byte Folded Spill
	stp	x28, x27, [sp, #400]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #416]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #432]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #448]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #464]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #480]            ; 16-byte Folded Spill
	add	x29, sp, #480
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	.cfi_offset w27, -88
	.cfi_offset w28, -96
	.cfi_offset b8, -104
	.cfi_offset b9, -112
	.cfi_offset b10, -120
	.cfi_offset b11, -128
	.cfi_offset b12, -136
	.cfi_offset b13, -144
	.cfi_offset b14, -152
	.cfi_offset b15, -160
	add	x23, sp, #176
	cmp	w0, #2
	b.lt	LBB13_13
; %bb.1:
	ldr	x20, [x1, #8]
	mov	x0, x20
	bl	_strlen
	mov	x8, #-9                         ; =0xfffffffffffffff7
	movk	x8, #32767, lsl #48
	cmp	x0, x8
	b.hs	LBB13_91
; %bb.2:
	mov	x19, x0
	cmp	x0, #23
	b.hs	LBB13_4
; %bb.3:
	strb	w19, [sp, #263]
	add	x21, sp, #240
	cbnz	x19, LBB13_5
	b	LBB13_6
LBB13_4:
	orr	x8, x19, #0x7
	cmp	x8, #23
	mov	w9, #25                         ; =0x19
	csinc	x22, x9, x8, eq
	mov	x0, x22
	bl	__Znwm
	mov	x21, x0
	orr	x8, x22, #0x8000000000000000
	stp	x19, x8, [sp, #248]
	str	x0, [sp, #240]
LBB13_5:
	mov	x0, x21
	mov	x1, x20
	mov	x2, x19
	bl	_memmove
LBB13_6:
	strb	wzr, [x21, x19]
	ldrsb	w8, [sp, #263]
	tbnz	w8, #31, LBB13_9
; %bb.7:
	cmp	w8, #7
	b.ne	LBB13_13
; %bb.8:
	ldr	w8, [sp, #240]
	ldur	w9, [x23, #67]
	mov	w10, #11565                     ; =0x2d2d
	movk	w10, #25954, lsl #16
	cmp	w8, w10
	mov	w8, #28261                      ; =0x6e65
	movk	w8, #26723, lsl #16
	ccmp	w9, w8, #0, eq
	b.ne	LBB13_13
	b	LBB13_11
LBB13_9:
	ldp	x0, x8, [sp, #240]
	cmp	x8, #7
	b.ne	LBB13_12
; %bb.10:
	ldr	w8, [x0]
	ldur	w9, [x0, #3]
	mov	w10, #11565                     ; =0x2d2d
	movk	w10, #25954, lsl #16
	cmp	w8, w10
	mov	w8, #28261                      ; =0x6e65
	movk	w8, #26723, lsl #16
	ccmp	w9, w8, #0, eq
	cset	w19, ne
	bl	__ZdlPv
	cbnz	w19, LBB13_13
LBB13_11:
	mov	w8, #1120403456                 ; =0x42c80000
	fmov	s8, w8
	mov	w8, #34953                      ; =0x8889
	movk	w8, #15496, lsl #16
	fmov	s9, w8
	fmov	s1, #5.00000000
	mov	w0, #1000                       ; =0x3e8
	mov.16b	v0, v8
	mov.16b	v2, v9
	bl	__Z5Benchifff
	fmov	s1, #5.00000000
	mov	w0, #2000                       ; =0x7d0
	mov.16b	v0, v8
	mov.16b	v2, v9
	bl	__Z5Benchifff
	fmov	s1, #5.00000000
	mov	w0, #4000                       ; =0xfa0
	mov.16b	v0, v8
	mov.16b	v2, v9
	bl	__Z5Benchifff
	fmov	s1, #5.00000000
	mov	w0, #8000                       ; =0x1f40
	mov.16b	v0, v8
	mov.16b	v2, v9
	bl	__Z5Benchifff
	fmov	s1, #5.00000000
	mov	w0, #16000                      ; =0x3e80
	mov.16b	v0, v8
	mov.16b	v2, v9
	bl	__Z5Benchifff
	b	LBB13_90
LBB13_12:
	bl	__ZdlPv
LBB13_13:
	mov	w19, #48928                     ; =0xbf20
	movk	w19, #2, lsl #16
	mov	w0, #48928                      ; =0xbf20
	movk	w0, #2, lsl #16
	bl	__Znwm
	add	x8, x0, x19
	stp	x0, x0, [x29, #-184]
	stur	x8, [x29, #-168]
	mov	w19, #2000                      ; =0x7d0
Lloh40:
	adrp	x8, lCPI13_0@PAGE
Lloh41:
	ldr	q0, [x8, lCPI13_0@PAGEOFF]
	str	q0, [sp, #64]                   ; 16-byte Folded Spill
	stur	q0, [x23, #84]
Lloh42:
	adrp	x8, lCPI13_1@PAGE
Lloh43:
	ldr	d8, [x8, lCPI13_1@PAGEOFF]
	stur	d8, [x23, #100]
	mov	w20, #1073741824                ; =0x40000000
	str	w19, [sp, #256]
	str	w20, [sp, #284]
	mov	w21, #1                         ; =0x1
	strb	w21, [sp, #288]
Lloh44:
	adrp	x8, lCPI13_2@PAGE
Lloh45:
	ldr	q0, [x8, lCPI13_2@PAGEOFF]
	str	q0, [sp, #240]
Ltmp117:
	mov	w8, #1120403456                 ; =0x42c80000
	fmov	s0, w8
	sub	x0, x29, #184
	add	x1, sp, #240
	fmov	s1, #5.00000000
	bl	__Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff
Ltmp118:
; %bb.14:
	str	w19, [sp, #192]
	ldr	q0, [sp, #64]                   ; 16-byte Folded Reload
	stur	q0, [sp, #196]
	stur	d8, [x23, #36]
	str	w20, [sp, #220]
	strb	w21, [sp, #224]
Lloh46:
	adrp	x8, lCPI13_3@PAGE
Lloh47:
	ldr	q0, [x8, lCPI13_3@PAGEOFF]
	str	q0, [sp, #176]
Ltmp120:
	mov	w8, #1120403456                 ; =0x42c80000
	fmov	s0, w8
	sub	x0, x29, #184
	add	x1, sp, #176
	fmov	s1, #5.00000000
	bl	__Z10MakeGalaxyRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEERK12GalaxyConfigff
Ltmp121:
; %bb.15:
Ltmp122:
Lloh48:
	adrp	x2, l_.str.7@PAGE
Lloh49:
	add	x2, x2, l_.str.7@PAGEOFF
	mov	w0, #1280                       ; =0x500
	mov	w1, #720                        ; =0x2d0
	bl	_InitWindow
Ltmp123:
; %bb.16:
Ltmp124:
	mov	w0, #60                         ; =0x3c
	bl	_SetTargetFPS
Ltmp125:
; %bb.17:
Ltmp127:
	add	x8, sp, #132
	mov	w0, #1280                       ; =0x500
	mov	w1, #720                        ; =0x2d0
	bl	_LoadRenderTexture
Ltmp128:
; %bb.18:
	ldur	q0, [sp, #132]
	ldur	q1, [sp, #148]
	stp	q0, q1, [sp, #80]
	ldur	q0, [sp, #160]
	stur	q0, [sp, #108]
Ltmp129:
	add	x0, sp, #80
	bl	_BeginTextureMode
Ltmp130:
; %bb.19:
Ltmp131:
	mov	w0, #-16777216                  ; =0xff000000
	bl	_ClearBackground
Ltmp132:
; %bb.20:
Ltmp133:
	bl	_EndTextureMode
Ltmp134:
; %bb.21:
	mov	w8, #1120403456                 ; =0x42c80000
	fmov	s0, w8
	sub	x0, x29, #184
	fmov	s1, #5.00000000
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	ldp	x8, x9, [x29, #-184]
	sub	x9, x9, x8
	asr	x9, x9, #2
	mov	x10, #36409                     ; =0x8e39
	movk	x10, #14563, lsl #16
	movk	x10, #58254, lsl #32
	movk	x10, #36408, lsl #48
	mul	x10, x9, x10
	movi.2d	v12, #0000000000000000
	movi.2d	v0, #0000000000000000
	cmp	w10, #1
	b.lt	LBB13_28
; %bb.22:
	mov	x9, #0                          ; =0x0
	and	x10, x10, #0x7fffffff
	sub	x11, x10, #1
	add	x12, x8, #36
	mov	w13, #36                        ; =0x24
	fmov	s1, #0.50000000
	mov	w14, #1120403456                ; =0x42c80000
	fmov	s2, #25.00000000
	movi.2d	v3, #0000000000000000
	b	LBB13_24
LBB13_23:                               ;   in Loop: Header=BB13_24 Depth=1
	fmul	s4, s4, s1
	ldp	s5, s6, [x15, #8]
	fmul	s6, s6, s6
	fmadd	s5, s5, s5, s6
	fmadd	s0, s4, s5, s0
	sub	x11, x11, #1
	add	x12, x12, #36
	cmp	x9, x10
	b.eq	LBB13_27
LBB13_24:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB13_26 Depth 2
	madd	x15, x9, x13, x8
	ldr	s4, [x15, #20]
	add	x9, x9, #1
	cmp	x9, x10
	b.hs	LBB13_23
; %bb.25:                               ;   in Loop: Header=BB13_24 Depth=1
	ldp	s5, s6, [x15]
	fmov	s7, w14
	fmul	s7, s4, s7
	mov	x16, x12
	mov	x17, x11
LBB13_26:                               ;   Parent Loop BB13_24 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	s16, s17, [x16]
	fsub	s16, s16, s5
	fsub	s17, s17, s6
	fmul	s17, s17, s17
	fmadd	s16, s16, s16, s17
	fadd	s16, s16, s2
	fsqrt	s16, s16
	ldr	s17, [x16, #20]
	fmul	s17, s7, s17
	fdiv	s16, s17, s16
	fsub	s3, s3, s16
	add	x16, x16, #36
	subs	x17, x17, #1
	b.ne	LBB13_26
	b	LBB13_23
LBB13_27:
	fadd	s0, s0, s3
LBB13_28:
	str	s0, [sp, #20]                   ; 4-byte Folded Spill
	fabs	s0, s0
	str	s0, [sp, #16]                   ; 4-byte Folded Spill
	mov	w27, #34953                     ; =0x8889
	movk	w27, #15496, lsl #16
	mov	w20, #36                        ; =0x24
	mov	w21, #1120403456                ; =0x42c80000
	fmov	s14, #0.50000000
	fmov	s15, #25.00000000
	mov	w28, #26214                     ; =0x6666
	movk	w28, #16102, lsl #16
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
                                        ; implicit-def: $x22
                                        ; implicit-def: $x23
                                        ; implicit-def: $x24
                                        ; implicit-def: $x25
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
	movi.2d	v11, #0000000000000000
	movi.2d	v13, #0000000000000000
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
                                        ; implicit-def: $x26
                                        ; implicit-def: $x8
                                        ; kill: killed $x8
                                        ; implicit-def: $x19
LBB13_29:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB13_42 Depth 2
                                        ;       Child Loop BB13_43 Depth 3
                                        ;       Child Loop BB13_47 Depth 3
                                        ;       Child Loop BB13_49 Depth 3
                                        ;     Child Loop BB13_37 Depth 2
                                        ;       Child Loop BB13_39 Depth 3
                                        ;     Child Loop BB13_57 Depth 2
                                        ;     Child Loop BB13_70 Depth 2
Ltmp136:
	bl	_WindowShouldClose
Ltmp137:
; %bb.30:                               ;   in Loop: Header=BB13_29 Depth=1
	tbnz	w0, #0, LBB13_86
; %bb.31:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp139:
	bl	_GetFrameTime
Ltmp140:
; %bb.32:                               ;   in Loop: Header=BB13_29 Depth=1
	mov.16b	v8, v0
	mov	w8, #52429                      ; =0xcccd
	movk	w8, #15820, lsl #16
	fmov	s0, w8
	fcmp	s8, s0
	fcsel	s0, s0, s8, gt
	fadd	s13, s13, s0
	fmov	s0, w27
	fcmp	s13, s0
	b.ge	LBB13_40
LBB13_33:                               ;   in Loop: Header=BB13_29 Depth=1
	fadd	s11, s11, s8
	fmov	s0, #1.00000000
	fcmp	s11, s0
	b.le	LBB13_52
; %bb.34:                               ;   in Loop: Header=BB13_29 Depth=1
	ldp	x8, x9, [x29, #-184]
	sub	x9, x9, x8
	asr	x9, x9, #2
	mov	x10, #36409                     ; =0x8e39
	movk	x10, #14563, lsl #16
	movk	x10, #58254, lsl #32
	movk	x10, #36408, lsl #48
	mul	x10, x9, x10
	movi.2d	v11, #0000000000000000
	movi.2d	v0, #0000000000000000
	cmp	w10, #1
	b.lt	LBB13_51
; %bb.35:                               ;   in Loop: Header=BB13_29 Depth=1
	mov	x9, #0                          ; =0x0
	and	x10, x10, #0x7fffffff
	sub	x11, x10, #1
	add	x12, x8, #36
	movi.2d	v1, #0000000000000000
	b	LBB13_37
LBB13_36:                               ;   in Loop: Header=BB13_37 Depth=2
	fmul	s2, s2, s14
	ldp	s3, s4, [x13, #8]
	fmul	s4, s4, s4
	fmadd	s3, s3, s3, s4
	fmadd	s0, s2, s3, s0
	sub	x11, x11, #1
	add	x12, x12, #36
	cmp	x9, x10
	b.eq	LBB13_50
LBB13_37:                               ;   Parent Loop BB13_29 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB13_39 Depth 3
	madd	x13, x9, x20, x8
	ldr	s2, [x13, #20]
	add	x9, x9, #1
	cmp	x9, x10
	b.hs	LBB13_36
; %bb.38:                               ;   in Loop: Header=BB13_37 Depth=2
	ldp	s3, s4, [x13]
	fmov	s5, w21
	fmul	s5, s2, s5
	mov	x14, x12
	mov	x15, x11
LBB13_39:                               ;   Parent Loop BB13_29 Depth=1
                                        ;     Parent Loop BB13_37 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldp	s6, s7, [x14]
	fsub	s6, s6, s3
	fsub	s7, s7, s4
	fmul	s7, s7, s7
	fmadd	s6, s6, s6, s7
	fadd	s6, s6, s15
	fsqrt	s6, s6
	ldr	s7, [x14, #20]
	fmul	s7, s5, s7
	fdiv	s6, s7, s6
	fsub	s1, s1, s6
	add	x14, x14, #36
	subs	x15, x15, #1
	b.ne	LBB13_39
	b	LBB13_36
LBB13_40:                               ;   in Loop: Header=BB13_29 Depth=1
	ldp	x8, x9, [x29, #-184]
	b	LBB13_42
LBB13_41:                               ;   in Loop: Header=BB13_42 Depth=2
	mov	w10, #34953                     ; =0x8889
	movk	w10, #48264, lsl #16
	fmov	s0, w10
	fadd	s13, s13, s0
	fmov	s0, w27
	fcmp	s13, s0
	b.lt	LBB13_33
LBB13_42:                               ;   Parent Loop BB13_29 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB13_43 Depth 3
                                        ;       Child Loop BB13_47 Depth 3
                                        ;       Child Loop BB13_49 Depth 3
	mov	w10, #34953                     ; =0x8889
	movk	w10, #15368, lsl #16
	dup.2s	v9, w10
	cmp	x8, x9
	b.eq	LBB13_44
LBB13_43:                               ;   Parent Loop BB13_29 Depth=1
                                        ;     Parent Loop BB13_42 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	d0, [x8, #24]
	fmul.2s	v0, v0, v9
	ldp	d2, d1, [x8]
	fadd.2s	v0, v0, v1
	dup.2s	v1, w27
	fmul.2s	v1, v0, v1
	fadd.2s	v1, v1, v2
	stp	d1, d0, [x8]
	add	x8, x8, #36
	cmp	x8, x9
	b.ne	LBB13_43
LBB13_44:                               ;   in Loop: Header=BB13_42 Depth=2
	fmov	s0, w21
	sub	x0, x29, #184
	fmov	s1, #5.00000000
	bl	__Z20ComputeAccelerationsRNSt3__16vectorI8ParticleNS_9allocatorIS1_EEEEff
	ldp	x8, x9, [x29, #-184]
	cmp	x8, x9
	b.eq	LBB13_41
; %bb.45:                               ;   in Loop: Header=BB13_42 Depth=2
	sub	x10, x9, x8
	sub	x11, x10, #36
	mov	x10, x8
	cmp	x11, #36
	b.lo	LBB13_49
; %bb.46:                               ;   in Loop: Header=BB13_42 Depth=2
	mov	x10, #58255                     ; =0xe38f
	movk	x10, #36408, lsl #16
	movk	x10, #14563, lsl #32
	movk	x10, #58254, lsl #48
	umulh	x10, x11, x10
	lsr	x10, x10, #5
	add	x11, x10, #1
	and	x12, x11, #0xffffffffffffffe
	madd	x10, x12, x20, x8
	add	x13, x8, #44
	mov	x14, x12
LBB13_47:                               ;   Parent Loop BB13_29 Depth=1
                                        ;     Parent Loop BB13_42 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldur	d0, [x13, #-20]
	fmul.2s	v0, v0, v9
	ldur	d1, [x13, #-36]
	fadd.2s	v0, v0, v1
	stur	d0, [x13, #-36]
	ldr	d0, [x13, #16]
	fmul.2s	v0, v0, v9
	ldr	d1, [x13]
	fadd.2s	v0, v0, v1
	str	d0, [x13], #72
	subs	x14, x14, #2
	b.ne	LBB13_47
; %bb.48:                               ;   in Loop: Header=BB13_42 Depth=2
	cmp	x11, x12
	b.eq	LBB13_41
LBB13_49:                               ;   Parent Loop BB13_29 Depth=1
                                        ;     Parent Loop BB13_42 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	d0, [x10, #24]
	fmul.2s	v0, v0, v9
	ldr	d1, [x10, #8]
	fadd.2s	v0, v0, v1
	str	d0, [x10, #8]
	add	x10, x10, #36
	cmp	x10, x9
	b.ne	LBB13_49
	b	LBB13_41
LBB13_50:                               ;   in Loop: Header=BB13_29 Depth=1
	fadd	s0, s0, s1
LBB13_51:                               ;   in Loop: Header=BB13_29 Depth=1
	ldp	s1, s2, [sp, #16]               ; 8-byte Folded Reload
	fsub	s0, s0, s2
	fdiv	s0, s0, s1
	fmov	s1, w21
	fmul	s12, s0, s1
LBB13_52:                               ;   in Loop: Header=BB13_29 Depth=1
	ldur	q0, [sp, #132]
	ldur	q1, [sp, #148]
	stp	q0, q1, [sp, #80]
	ldur	q0, [sp, #160]
	stur	q0, [sp, #108]
Ltmp141:
	add	x0, sp, #80
	bl	_BeginTextureMode
Ltmp142:
; %bb.53:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp143:
	fmov	s0, #0.25000000
	mov	w0, #-16777216                  ; =0xff000000
	bl	_Fade
Ltmp144:
; %bb.54:                               ;   in Loop: Header=BB13_29 Depth=1
	mov	w8, w0
	ldr	x9, [sp, #24]                   ; 8-byte Folded Reload
	and	x9, x9, #0xffffffff00000000
	orr	x4, x9, x8
Ltmp145:
	mov	w0, #0                          ; =0x0
	mov	w1, #0                          ; =0x0
	mov	w2, #1280                       ; =0x500
	mov	w3, #720                        ; =0x2d0
	str	x4, [sp, #24]                   ; 8-byte Folded Spill
	bl	_DrawRectangle
Ltmp146:
; %bb.55:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp147:
	mov	w0, #1                          ; =0x1
	bl	_BeginBlendMode
Ltmp148:
; %bb.56:                               ;   in Loop: Header=BB13_29 Depth=1
	ldp	x20, x21, [x29, #-184]
	cmp	x20, x21
	b.eq	LBB13_60
LBB13_57:                               ;   Parent Loop BB13_29 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	d10, d9, [x20]
	ldr	s8, [x20, #16]
	ldr	w8, [x20, #32]
	and	x9, x26, #0xffffffff00000000
	orr	x26, x9, x8
Ltmp149:
	fmov	s0, w28
	mov	x0, x26
	bl	_Fade
Ltmp150:
; %bb.58:                               ;   in Loop: Header=BB13_57 Depth=2
Lloh50:
	adrp	x8, lCPI13_4@PAGE
Lloh51:
	ldr	d0, [x8, lCPI13_4@PAGEOFF]
	fadd.2s	v2, v10, v0
	mov	w8, #34953                      ; =0x8889
	movk	w8, #48264, lsl #16
	dup.2s	v0, w8
	fmul.2s	v0, v9, v0
	fadd.2s	v0, v2, v0
	mov	s1, v0[1]
	mov	s3, v2[1]
	mov	w8, w0
	and	x9, x24, #0xffffffff00000000
	orr	x24, x9, x8
Ltmp151:
                                        ; kill: def $s0 killed $s0 killed $q0
                                        ; kill: def $s2 killed $s2 killed $q2
	mov	x0, x24
	mov.16b	v4, v8
	bl	_DrawLineEx
Ltmp152:
; %bb.59:                               ;   in Loop: Header=BB13_57 Depth=2
	add	x20, x20, #36
	cmp	x20, x21
	b.ne	LBB13_57
LBB13_60:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp154:
	bl	_EndBlendMode
Ltmp155:
; %bb.61:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp156:
	bl	_EndTextureMode
Ltmp157:
; %bb.62:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp158:
	bl	_BeginDrawing
Ltmp159:
; %bb.63:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp160:
	mov	w0, #-16777216                  ; =0xff000000
	bl	_ClearBackground
Ltmp161:
; %bb.64:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp162:
	mov	w0, #5                          ; =0x5
	bl	_BeginBlendMode
Ltmp163:
; %bb.65:                               ;   in Loop: Header=BB13_29 Depth=1
	add	x8, sp, #132
	ldur	q0, [x8, #4]
	str	q0, [sp, #80]
	ldur	w8, [x8, #20]
	str	w8, [sp, #96]
Ltmp164:
	mov	w8, #1151336448                 ; =0x44a00000
	fmov	s2, w8
	mov	w8, #-1003225088                ; =0xc4340000
	fmov	s3, w8
	add	x0, sp, #80
	movi.2d	v0, #0000000000000000
	movi.2d	v1, #0000000000000000
	movi.2d	v4, #0000000000000000
	movi.2d	v5, #0000000000000000
	mov	w1, #-1                         ; =0xffffffff
	bl	_DrawTextureRec
Ltmp165:
; %bb.66:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp166:
	bl	_EndBlendMode
Ltmp167:
; %bb.67:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp168:
	mov	w0, #1                          ; =0x1
	bl	_BeginBlendMode
Ltmp169:
; %bb.68:                               ;   in Loop: Header=BB13_29 Depth=1
	ldp	x28, x21, [x29, #-184]
	b	LBB13_70
LBB13_69:                               ;   in Loop: Header=BB13_70 Depth=2
	add	x28, x28, #36
LBB13_70:                               ;   Parent Loop BB13_29 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	cmp	x28, x21
	b.eq	LBB13_79
; %bb.71:                               ;   in Loop: Header=BB13_70 Depth=2
	ldr	s0, [x28, #20]
	mov	w8, #1148846080                 ; =0x447a0000
	fmov	s1, w8
	fcmp	s0, s1
	b.ls	LBB13_69
; %bb.72:                               ;   in Loop: Header=BB13_70 Depth=2
	ldp	s8, s9, [x28]
	mov	x8, #48895                      ; =0xbeff
	movk	x8, #65420, lsl #16
	bfxil	x23, x8, #0, #32
Ltmp170:
	mov	w8, #39322                      ; =0x999a
	movk	w8, #16025, lsl #16
	fmov	s0, w8
	mov	x0, x23
	bl	_Fade
Ltmp171:
; %bb.73:                               ;   in Loop: Header=BB13_70 Depth=2
	mov	x20, x0
	mov	x8, #38655                      ; =0x96ff
	movk	x8, #65380, lsl #16
	bfxil	x22, x8, #0, #32
Ltmp172:
	movi.2d	v0, #0000000000000000
	mov	x0, x22
	bl	_Fade
Ltmp173:
; %bb.74:                               ;   in Loop: Header=BB13_70 Depth=2
	mov	w8, #1142947840                 ; =0x44200000
	fmov	s0, w8
	fadd	s8, s8, s0
	mov	w8, #1135869952                 ; =0x43b40000
	fmov	s0, w8
	fadd	s9, s9, s0
	mov	w8, w20
	ldr	x9, [sp, #56]                   ; 8-byte Folded Reload
	and	x9, x9, #0xffffffff00000000
	orr	x10, x9, x8
	mov	w8, w0
	ldr	x9, [sp, #64]                   ; 8-byte Folded Reload
	and	x9, x9, #0xffffffff00000000
	orr	x1, x9, x8
Ltmp174:
	mov	w8, #1116471296                 ; =0x428c0000
	fmov	s2, w8
	mov.16b	v0, v8
	mov.16b	v1, v9
	stp	x10, x1, [sp, #56]              ; 16-byte Folded Spill
	mov	x0, x10
	bl	_DrawCircleGradient
Ltmp175:
; %bb.75:                               ;   in Loop: Header=BB13_70 Depth=2
	mov	x8, #61695                      ; =0xf0ff
	movk	x8, #65500, lsl #16
	ldr	x0, [sp, #48]                   ; 8-byte Folded Reload
	bfxil	x0, x8, #0, #32
Ltmp176:
	mov	w8, #26214                      ; =0x6666
	movk	w8, #16230, lsl #16
	fmov	s0, w8
	str	x0, [sp, #48]                   ; 8-byte Folded Spill
	bl	_Fade
Ltmp177:
; %bb.76:                               ;   in Loop: Header=BB13_70 Depth=2
	mov	x20, x0
	mov	x8, #51455                      ; =0xc8ff
	movk	x8, #65440, lsl #16
	bfxil	x25, x8, #0, #32
Ltmp178:
	movi.2d	v0, #0000000000000000
	mov	x0, x25
	bl	_Fade
Ltmp179:
; %bb.77:                               ;   in Loop: Header=BB13_70 Depth=2
	mov	w8, w20
	ldr	x9, [sp, #40]                   ; 8-byte Folded Reload
	and	x9, x9, #0xffffffff00000000
	orr	x10, x9, x8
	mov	w8, w0
	ldr	x9, [sp, #32]                   ; 8-byte Folded Reload
	and	x9, x9, #0xffffffff00000000
	orr	x1, x9, x8
Ltmp180:
	fmov	s2, #22.00000000
	mov.16b	v0, v8
	mov.16b	v1, v9
	stp	x1, x10, [sp, #32]              ; 16-byte Folded Spill
	mov	x0, x10
	bl	_DrawCircleGradient
Ltmp181:
; %bb.78:                               ;   in Loop: Header=BB13_70 Depth=2
	orr	x19, x19, #0xffffffff
Ltmp182:
	fmov	s2, #3.00000000
	mov.16b	v0, v8
	mov.16b	v1, v9
	mov	x0, x19
	bl	_DrawCircleV
Ltmp183:
	b	LBB13_69
LBB13_79:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp185:
	bl	_EndBlendMode
Ltmp186:
	mov	w20, #36                        ; =0x24
	mov	w21, #1120403456                ; =0x42c80000
	mov	w28, #26214                     ; =0x6666
	movk	w28, #16102, lsl #16
; %bb.80:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp187:
	bl	_GetFPS
                                        ; kill: def $w0 killed $w0 def $x0
Ltmp188:
; %bb.81:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp189:
	str	x0, [sp]
Lloh52:
	adrp	x0, l_.str.8@PAGE
Lloh53:
	add	x0, x0, l_.str.8@PAGEOFF
	bl	_TextFormat
Ltmp190:
; %bb.82:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp191:
	mov	w1, #20                         ; =0x14
	mov	w2, #20                         ; =0x14
	mov	w3, #20                         ; =0x14
	mov	w4, #10726                      ; =0x29e6
	movk	w4, #65335, lsl #16
	bl	_DrawText
Ltmp192:
; %bb.83:                               ;   in Loop: Header=BB13_29 Depth=1
	fcvt	d0, s12
Ltmp193:
	str	d0, [sp]
Lloh54:
	adrp	x0, l_.str.9@PAGE
Lloh55:
	add	x0, x0, l_.str.9@PAGEOFF
	bl	_TextFormat
Ltmp194:
; %bb.84:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp195:
	mov	w1, #20                         ; =0x14
	mov	w2, #50                         ; =0x32
	mov	w3, #20                         ; =0x14
	mov	w4, #10726                      ; =0x29e6
	movk	w4, #65335, lsl #16
	bl	_DrawText
Ltmp196:
; %bb.85:                               ;   in Loop: Header=BB13_29 Depth=1
Ltmp197:
	bl	_EndDrawing
Ltmp198:
	b	LBB13_29
LBB13_86:
	ldur	q0, [sp, #132]
	ldur	q1, [sp, #148]
	stp	q0, q1, [sp, #80]
	ldur	q0, [sp, #160]
	stur	q0, [sp, #108]
Ltmp200:
	add	x0, sp, #80
	bl	_UnloadRenderTexture
Ltmp201:
; %bb.87:
Ltmp202:
	bl	_CloseWindow
Ltmp203:
; %bb.88:
	ldur	x0, [x29, #-184]
	cbz	x0, LBB13_90
; %bb.89:
	stur	x0, [x29, #-176]
	bl	__ZdlPv
LBB13_90:
	mov	w0, #0                          ; =0x0
	ldp	x29, x30, [sp, #480]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #464]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #448]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #432]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #416]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #400]            ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #384]              ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #368]            ; 16-byte Folded Reload
	ldp	d13, d12, [sp, #352]            ; 16-byte Folded Reload
	ldp	d15, d14, [sp, #336]            ; 16-byte Folded Reload
	add	sp, sp, #496
	ret
LBB13_91:
	bl	__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
LBB13_92:
Ltmp119:
	b	LBB13_100
LBB13_93:
Ltmp204:
	b	LBB13_100
LBB13_94:
Ltmp126:
	b	LBB13_100
LBB13_95:
Ltmp135:
	b	LBB13_100
LBB13_96:
Ltmp138:
	b	LBB13_100
LBB13_97:
Ltmp199:
	b	LBB13_100
LBB13_98:
Ltmp153:
	b	LBB13_100
LBB13_99:
Ltmp184:
LBB13_100:
	ldur	x8, [x29, #-184]
	cbz	x8, LBB13_102
; %bb.101:
	stur	x8, [x29, #-176]
	mov	x19, x0
	mov	x0, x8
	bl	__ZdlPv
	mov	x0, x19
LBB13_102:
	bl	__Unwind_Resume
	.loh AdrpLdr	Lloh44, Lloh45
	.loh AdrpAdrp	Lloh42, Lloh44
	.loh AdrpLdr	Lloh42, Lloh43
	.loh AdrpAdrp	Lloh40, Lloh42
	.loh AdrpLdr	Lloh40, Lloh41
	.loh AdrpLdr	Lloh46, Lloh47
	.loh AdrpAdd	Lloh48, Lloh49
	.loh AdrpLdr	Lloh50, Lloh51
	.loh AdrpAdd	Lloh52, Lloh53
	.loh AdrpAdd	Lloh54, Lloh55
Lfunc_end1:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table13:
Lexception1:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	255                             ; @TType Encoding = omit
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end1-Lcst_begin1
Lcst_begin1:
	.uleb128 Lfunc_begin1-Lfunc_begin1      ; >> Call Site 1 <<
	.uleb128 Ltmp117-Lfunc_begin1           ;   Call between Lfunc_begin1 and Ltmp117
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp117-Lfunc_begin1           ; >> Call Site 2 <<
	.uleb128 Ltmp118-Ltmp117                ;   Call between Ltmp117 and Ltmp118
	.uleb128 Ltmp119-Lfunc_begin1           ;     jumps to Ltmp119
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp120-Lfunc_begin1           ; >> Call Site 3 <<
	.uleb128 Ltmp125-Ltmp120                ;   Call between Ltmp120 and Ltmp125
	.uleb128 Ltmp126-Lfunc_begin1           ;     jumps to Ltmp126
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp127-Lfunc_begin1           ; >> Call Site 4 <<
	.uleb128 Ltmp134-Ltmp127                ;   Call between Ltmp127 and Ltmp134
	.uleb128 Ltmp135-Lfunc_begin1           ;     jumps to Ltmp135
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp136-Lfunc_begin1           ; >> Call Site 5 <<
	.uleb128 Ltmp137-Ltmp136                ;   Call between Ltmp136 and Ltmp137
	.uleb128 Ltmp138-Lfunc_begin1           ;     jumps to Ltmp138
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp139-Lfunc_begin1           ; >> Call Site 6 <<
	.uleb128 Ltmp148-Ltmp139                ;   Call between Ltmp139 and Ltmp148
	.uleb128 Ltmp199-Lfunc_begin1           ;     jumps to Ltmp199
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp149-Lfunc_begin1           ; >> Call Site 7 <<
	.uleb128 Ltmp152-Ltmp149                ;   Call between Ltmp149 and Ltmp152
	.uleb128 Ltmp153-Lfunc_begin1           ;     jumps to Ltmp153
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp154-Lfunc_begin1           ; >> Call Site 8 <<
	.uleb128 Ltmp169-Ltmp154                ;   Call between Ltmp154 and Ltmp169
	.uleb128 Ltmp199-Lfunc_begin1           ;     jumps to Ltmp199
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp170-Lfunc_begin1           ; >> Call Site 9 <<
	.uleb128 Ltmp183-Ltmp170                ;   Call between Ltmp170 and Ltmp183
	.uleb128 Ltmp184-Lfunc_begin1           ;     jumps to Ltmp184
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp185-Lfunc_begin1           ; >> Call Site 10 <<
	.uleb128 Ltmp198-Ltmp185                ;   Call between Ltmp185 and Ltmp198
	.uleb128 Ltmp199-Lfunc_begin1           ;     jumps to Ltmp199
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp200-Lfunc_begin1           ; >> Call Site 11 <<
	.uleb128 Ltmp203-Ltmp200                ;   Call between Ltmp200 and Ltmp203
	.uleb128 Ltmp204-Lfunc_begin1           ;     jumps to Ltmp204
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp203-Lfunc_begin1           ; >> Call Site 12 <<
	.uleb128 Lfunc_end1-Ltmp203             ;   Call between Ltmp203 and Lfunc_end1
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end1:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__text,regular,pure_instructions
	.private_extern	___clang_call_terminate ; -- Begin function __clang_call_terminate
	.globl	___clang_call_terminate
	.weak_def_can_be_hidden	___clang_call_terminate
	.p2align	2
___clang_call_terminate:                ; @__clang_call_terminate
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	bl	___cxa_begin_catch
	bl	__ZSt9terminatev
	.cfi_endproc
                                        ; -- End function
	.private_extern	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev ; -- Begin function _ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
	.globl	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
	.weak_def_can_be_hidden	__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
	.p2align	2
__ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev: ; @_ZNSt3__16vectorI8ParticleNS_9allocatorIS1_EEE20__throw_length_errorB9nqe210106Ev
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh56:
	adrp	x0, l_.str.10@PAGE
Lloh57:
	add	x0, x0, l_.str.10@PAGEOFF
	bl	__ZNSt3__120__throw_length_errorB9nqe210106EPKc
	.loh AdrpAdd	Lloh56, Lloh57
	.cfi_endproc
                                        ; -- End function
	.private_extern	__ZNSt3__120__throw_length_errorB9nqe210106EPKc ; -- Begin function _ZNSt3__120__throw_length_errorB9nqe210106EPKc
	.globl	__ZNSt3__120__throw_length_errorB9nqe210106EPKc
	.weak_def_can_be_hidden	__ZNSt3__120__throw_length_errorB9nqe210106EPKc
	.p2align	2
__ZNSt3__120__throw_length_errorB9nqe210106EPKc: ; @_ZNSt3__120__throw_length_errorB9nqe210106EPKc
Lfunc_begin2:
	.cfi_startproc
	.cfi_personality 155, ___gxx_personality_v0
	.cfi_lsda 16, Lexception2
; %bb.0:
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x20, x0
	mov	w0, #16                         ; =0x10
	bl	___cxa_allocate_exception
	mov	x19, x0
Ltmp205:
	mov	x1, x20
	bl	__ZNSt12length_errorC1B9nqe210106EPKc
Ltmp206:
; %bb.1:
Lloh58:
	adrp	x1, __ZTISt12length_error@GOTPAGE
Lloh59:
	ldr	x1, [x1, __ZTISt12length_error@GOTPAGEOFF]
Lloh60:
	adrp	x2, __ZNSt12length_errorD1Ev@GOTPAGE
Lloh61:
	ldr	x2, [x2, __ZNSt12length_errorD1Ev@GOTPAGEOFF]
	mov	x0, x19
	bl	___cxa_throw
LBB16_2:
Ltmp207:
	mov	x20, x0
	mov	x0, x19
	bl	___cxa_free_exception
	mov	x0, x20
	bl	__Unwind_Resume
	.loh AdrpLdrGot	Lloh60, Lloh61
	.loh AdrpLdrGot	Lloh58, Lloh59
Lfunc_end2:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table16:
Lexception2:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	255                             ; @TType Encoding = omit
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end2-Lcst_begin2
Lcst_begin2:
	.uleb128 Lfunc_begin2-Lfunc_begin2      ; >> Call Site 1 <<
	.uleb128 Ltmp205-Lfunc_begin2           ;   Call between Lfunc_begin2 and Ltmp205
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp205-Lfunc_begin2           ; >> Call Site 2 <<
	.uleb128 Ltmp206-Ltmp205                ;   Call between Ltmp205 and Ltmp206
	.uleb128 Ltmp207-Lfunc_begin2           ;     jumps to Ltmp207
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp206-Lfunc_begin2           ; >> Call Site 3 <<
	.uleb128 Lfunc_end2-Ltmp206             ;   Call between Ltmp206 and Lfunc_end2
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end2:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__text,regular,pure_instructions
	.private_extern	__ZNSt12length_errorC1B9nqe210106EPKc ; -- Begin function _ZNSt12length_errorC1B9nqe210106EPKc
	.globl	__ZNSt12length_errorC1B9nqe210106EPKc
	.weak_def_can_be_hidden	__ZNSt12length_errorC1B9nqe210106EPKc
	.p2align	2
__ZNSt12length_errorC1B9nqe210106EPKc:  ; @_ZNSt12length_errorC1B9nqe210106EPKc
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	bl	__ZNSt11logic_errorC2EPKc
Lloh62:
	adrp	x8, __ZTVSt12length_error@GOTPAGE
Lloh63:
	ldr	x8, [x8, __ZTVSt12length_error@GOTPAGEOFF]
	add	x8, x8, #16
	str	x8, [x0]
	ldp	x29, x30, [sp], #16             ; 16-byte Folded Reload
	ret
	.loh AdrpLdrGot	Lloh62, Lloh63
	.cfi_endproc
                                        ; -- End function
	.private_extern	__ZSt28__throw_bad_array_new_lengthB9nqe210106v ; -- Begin function _ZSt28__throw_bad_array_new_lengthB9nqe210106v
	.globl	__ZSt28__throw_bad_array_new_lengthB9nqe210106v
	.weak_def_can_be_hidden	__ZSt28__throw_bad_array_new_lengthB9nqe210106v
	.p2align	2
__ZSt28__throw_bad_array_new_lengthB9nqe210106v: ; @_ZSt28__throw_bad_array_new_lengthB9nqe210106v
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	mov	w0, #8                          ; =0x8
	bl	___cxa_allocate_exception
	bl	__ZNSt20bad_array_new_lengthC1Ev
Lloh64:
	adrp	x1, __ZTISt20bad_array_new_length@GOTPAGE
Lloh65:
	ldr	x1, [x1, __ZTISt20bad_array_new_length@GOTPAGEOFF]
Lloh66:
	adrp	x2, __ZNSt20bad_array_new_lengthD1Ev@GOTPAGE
Lloh67:
	ldr	x2, [x2, __ZNSt20bad_array_new_lengthD1Ev@GOTPAGEOFF]
	bl	___cxa_throw
	.loh AdrpLdrGot	Lloh66, Lloh67
	.loh AdrpLdrGot	Lloh64, Lloh65
	.cfi_endproc
                                        ; -- End function
	.private_extern	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m ; -- Begin function _ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
	.globl	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
	.weak_def_can_be_hidden	__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
	.p2align	2
__ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m: ; @_ZNSt3__124__put_character_sequenceB9nqe210106IcNS_11char_traitsIcEEEERNS_13basic_ostreamIT_T0_EES7_PKS4_m
Lfunc_begin3:
	.cfi_startproc
	.cfi_personality 155, ___gxx_personality_v0
	.cfi_lsda 16, Lexception3
; %bb.0:
	sub	sp, sp, #112
	stp	x26, x25, [sp, #32]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #48]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #64]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #80]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #96]             ; 16-byte Folded Spill
	add	x29, sp, #96
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	mov	x21, x2
	mov	x20, x1
	mov	x19, x0
Ltmp208:
	add	x0, sp, #8
	mov	x1, x19
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE6sentryC1ERS3_
Ltmp209:
; %bb.1:
	ldrb	w8, [sp, #8]
	cmp	w8, #1
	b.ne	LBB19_10
; %bb.2:
	ldr	x8, [x19]
	ldur	x8, [x8, #-24]
	add	x4, x19, x8
	ldr	x22, [x4, #40]
	ldr	w24, [x4, #8]
	ldr	w23, [x4, #144]
	cmn	w23, #1
	b.ne	LBB19_7
; %bb.3:
Ltmp211:
	add	x8, sp, #24
	mov	x25, x4
	mov	x0, x4
	bl	__ZNKSt3__18ios_base6getlocEv
Ltmp212:
; %bb.4:
Ltmp213:
Lloh68:
	adrp	x1, __ZNSt3__15ctypeIcE2idE@GOTPAGE
Lloh69:
	ldr	x1, [x1, __ZNSt3__15ctypeIcE2idE@GOTPAGEOFF]
	add	x0, sp, #24
	bl	__ZNKSt3__16locale9use_facetERNS0_2idE
Ltmp214:
; %bb.5:
	ldr	x8, [x0]
	ldr	x8, [x8, #56]
Ltmp215:
	mov	w1, #32                         ; =0x20
	blr	x8
Ltmp216:
; %bb.6:
	mov	x23, x0
	add	x0, sp, #24
	bl	__ZNSt3__16localeD1Ev
	mov	x4, x25
	str	w23, [x25, #144]
LBB19_7:
	mov	w8, #176                        ; =0xb0
	and	w8, w24, w8
	add	x3, x20, x21
	cmp	w8, #32
	csel	x2, x3, x20, eq
Ltmp218:
	sxtb	w5, w23
	mov	x0, x22
	mov	x1, x20
	bl	__ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_
Ltmp219:
; %bb.8:
	cbnz	x0, LBB19_10
; %bb.9:
	ldr	x8, [x19]
	ldur	x8, [x8, #-24]
	add	x0, x19, x8
	ldr	w8, [x0, #32]
	mov	w9, #5                          ; =0x5
Ltmp221:
	orr	w1, w8, w9
	bl	__ZNSt3__18ios_base5clearEj
Ltmp222:
LBB19_10:
	add	x0, sp, #8
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE6sentryD1Ev
LBB19_11:
	mov	x0, x19
	ldp	x29, x30, [sp, #96]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #80]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #64]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #48]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #32]             ; 16-byte Folded Reload
	add	sp, sp, #112
	ret
LBB19_12:
Ltmp223:
	b	LBB19_15
LBB19_13:
Ltmp217:
	mov	x20, x0
	add	x0, sp, #24
	bl	__ZNSt3__16localeD1Ev
	b	LBB19_16
LBB19_14:
Ltmp220:
LBB19_15:
	mov	x20, x0
LBB19_16:
	add	x0, sp, #8
	bl	__ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE6sentryD1Ev
	b	LBB19_18
LBB19_17:
Ltmp210:
	mov	x20, x0
LBB19_18:
	mov	x0, x20
	bl	___cxa_begin_catch
	ldr	x8, [x19]
	ldur	x8, [x8, #-24]
Ltmp224:
	add	x0, x19, x8
	bl	__ZNSt3__18ios_base33__set_badbit_and_consider_rethrowEv
Ltmp225:
; %bb.19:
	bl	___cxa_end_catch
	b	LBB19_11
LBB19_20:
Ltmp226:
	mov	x19, x0
Ltmp227:
	bl	___cxa_end_catch
Ltmp228:
; %bb.21:
	mov	x0, x19
	bl	__Unwind_Resume
LBB19_22:
Ltmp229:
	bl	___clang_call_terminate
	.loh AdrpLdrGot	Lloh68, Lloh69
Lfunc_end3:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table19:
Lexception3:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	155                             ; @TType Encoding = indirect pcrel sdata4
	.uleb128 Lttbase0-Lttbaseref0
Lttbaseref0:
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end3-Lcst_begin3
Lcst_begin3:
	.uleb128 Ltmp208-Lfunc_begin3           ; >> Call Site 1 <<
	.uleb128 Ltmp209-Ltmp208                ;   Call between Ltmp208 and Ltmp209
	.uleb128 Ltmp210-Lfunc_begin3           ;     jumps to Ltmp210
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp211-Lfunc_begin3           ; >> Call Site 2 <<
	.uleb128 Ltmp212-Ltmp211                ;   Call between Ltmp211 and Ltmp212
	.uleb128 Ltmp220-Lfunc_begin3           ;     jumps to Ltmp220
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp213-Lfunc_begin3           ; >> Call Site 3 <<
	.uleb128 Ltmp216-Ltmp213                ;   Call between Ltmp213 and Ltmp216
	.uleb128 Ltmp217-Lfunc_begin3           ;     jumps to Ltmp217
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp218-Lfunc_begin3           ; >> Call Site 4 <<
	.uleb128 Ltmp219-Ltmp218                ;   Call between Ltmp218 and Ltmp219
	.uleb128 Ltmp220-Lfunc_begin3           ;     jumps to Ltmp220
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp221-Lfunc_begin3           ; >> Call Site 5 <<
	.uleb128 Ltmp222-Ltmp221                ;   Call between Ltmp221 and Ltmp222
	.uleb128 Ltmp223-Lfunc_begin3           ;     jumps to Ltmp223
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp222-Lfunc_begin3           ; >> Call Site 6 <<
	.uleb128 Ltmp224-Ltmp222                ;   Call between Ltmp222 and Ltmp224
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp224-Lfunc_begin3           ; >> Call Site 7 <<
	.uleb128 Ltmp225-Ltmp224                ;   Call between Ltmp224 and Ltmp225
	.uleb128 Ltmp226-Lfunc_begin3           ;     jumps to Ltmp226
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp225-Lfunc_begin3           ; >> Call Site 8 <<
	.uleb128 Ltmp227-Ltmp225                ;   Call between Ltmp225 and Ltmp227
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp227-Lfunc_begin3           ; >> Call Site 9 <<
	.uleb128 Ltmp228-Ltmp227                ;   Call between Ltmp227 and Ltmp228
	.uleb128 Ltmp229-Lfunc_begin3           ;     jumps to Ltmp229
	.byte	1                               ;   On action: 1
	.uleb128 Ltmp228-Lfunc_begin3           ; >> Call Site 10 <<
	.uleb128 Lfunc_end3-Ltmp228             ;   Call between Ltmp228 and Lfunc_end3
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end3:
	.byte	1                               ; >> Action Record 1 <<
                                        ;   Catch TypeInfo 1
	.byte	0                               ;   No further actions
	.p2align	2, 0x0
                                        ; >> Catch TypeInfos <<
	.long	0                               ; TypeInfo 1
Lttbase0:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__text,regular,pure_instructions
	.private_extern	__ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_ ; -- Begin function _ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_
	.globl	__ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_
	.weak_def_can_be_hidden	__ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_
	.p2align	2
__ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_: ; @_ZNSt3__116__pad_and_outputB9nqe210106IcNS_11char_traitsIcEEEENS_19ostreambuf_iteratorIT_T0_EES6_PKS4_S8_S8_RNS_8ios_baseES4_
Lfunc_begin4:
	.cfi_startproc
	.cfi_personality 155, ___gxx_personality_v0
	.cfi_lsda 16, Lexception4
; %bb.0:
	sub	sp, sp, #112
	stp	x26, x25, [sp, #32]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #48]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #64]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #80]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #96]             ; 16-byte Folded Spill
	add	x29, sp, #96
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	mov	x19, x0
	cbz	x0, LBB20_16
; %bb.1:
	mov	x23, x5
	mov	x20, x4
	mov	x22, x3
	mov	x21, x2
	mov	x24, x1
	ldr	x26, [x4, #24]
	sub	x25, x2, x1
	cmp	x25, #1
	b.lt	LBB20_3
; %bb.2:
	ldr	x8, [x19]
	ldr	x8, [x8, #96]
	mov	x0, x19
	mov	x1, x24
	mov	x2, x25
	blr	x8
	cmp	x0, x25
	b.ne	LBB20_15
LBB20_3:
	sub	x8, x22, x24
	cmp	x26, x8
	b.le	LBB20_12
; %bb.4:
	mov	x9, #-9                         ; =0xfffffffffffffff7
	movk	x9, #32767, lsl #48
	sub	x24, x26, x8
	cmp	x24, x9
	b.hs	LBB20_17
; %bb.5:
	cmp	x24, #23
	b.hs	LBB20_7
; %bb.6:
	strb	w24, [sp, #31]
	add	x25, sp, #8
	b	LBB20_8
LBB20_7:
	orr	x8, x24, #0x7
	cmp	x8, #23
	mov	w9, #25                         ; =0x19
	csinc	x26, x9, x8, eq
	mov	x0, x26
	bl	__Znwm
	mov	x25, x0
	orr	x8, x26, #0x8000000000000000
	stp	x24, x8, [sp, #16]
	str	x0, [sp, #8]
LBB20_8:
	mov	x0, x25
	mov	x1, x23
	mov	x2, x24
	bl	_memset
	strb	wzr, [x25, x24]
	ldrsb	w8, [sp, #31]
	ldr	x9, [sp, #8]
	cmp	w8, #0
	add	x8, sp, #8
	csel	x1, x9, x8, lt
	ldr	x8, [x19]
	ldr	x8, [x8, #96]
Ltmp230:
	mov	x0, x19
	mov	x2, x24
	blr	x8
Ltmp231:
; %bb.9:
	ldrsb	w8, [sp, #31]
	tbnz	w8, #31, LBB20_11
; %bb.10:
	cmp	x0, x24
	b.ne	LBB20_15
	b	LBB20_12
LBB20_11:
	ldr	x8, [sp, #8]
	mov	x23, x0
	mov	x0, x8
	bl	__ZdlPv
	mov	x0, x23
	cmp	x0, x24
	b.ne	LBB20_15
LBB20_12:
	sub	x22, x22, x21
	cmp	x22, #1
	b.lt	LBB20_14
; %bb.13:
	ldr	x8, [x19]
	ldr	x8, [x8, #96]
	mov	x0, x19
	mov	x1, x21
	mov	x2, x22
	blr	x8
	cmp	x0, x22
	b.ne	LBB20_15
LBB20_14:
	str	xzr, [x20, #24]
	b	LBB20_16
LBB20_15:
	mov	x19, #0                         ; =0x0
LBB20_16:
	mov	x0, x19
	ldp	x29, x30, [sp, #96]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #80]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #64]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #48]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #32]             ; 16-byte Folded Reload
	add	sp, sp, #112
	ret
LBB20_17:
	bl	__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
LBB20_18:
Ltmp232:
	mov	x19, x0
	ldrsb	w8, [sp, #31]
	tbz	w8, #31, LBB20_20
; %bb.19:
	ldr	x0, [sp, #8]
	bl	__ZdlPv
LBB20_20:
	mov	x0, x19
	bl	__Unwind_Resume
Lfunc_end4:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table20:
Lexception4:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	255                             ; @TType Encoding = omit
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end4-Lcst_begin4
Lcst_begin4:
	.uleb128 Lfunc_begin4-Lfunc_begin4      ; >> Call Site 1 <<
	.uleb128 Ltmp230-Lfunc_begin4           ;   Call between Lfunc_begin4 and Ltmp230
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp230-Lfunc_begin4           ; >> Call Site 2 <<
	.uleb128 Ltmp231-Ltmp230                ;   Call between Ltmp230 and Ltmp231
	.uleb128 Ltmp232-Lfunc_begin4           ;     jumps to Ltmp232
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp231-Lfunc_begin4           ; >> Call Site 3 <<
	.uleb128 Lfunc_end4-Ltmp231             ;   Call between Ltmp231 and Lfunc_end4
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end4:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__text,regular,pure_instructions
	.private_extern	__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev ; -- Begin function _ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
	.globl	__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
	.weak_def_can_be_hidden	__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
	.p2align	2
__ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev: ; @_ZNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEE20__throw_length_errorB9nqe210106Ev
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh70:
	adrp	x0, l_.str.11@PAGE
Lloh71:
	add	x0, x0, l_.str.11@PAGEOFF
	bl	__ZNSt3__120__throw_length_errorB9nqe210106EPKc
	.loh AdrpAdd	Lloh70, Lloh71
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"--------------------------------------"

l_.str.1:                               ; @.str.1
	.asciz	"N = "

l_.str.2:                               ; @.str.2
	.asciz	"total time: %.9f"

l_.str.3:                               ; @.str.3
	.asciz	"ms per step: %.9f"

l_.str.4:                               ; @.str.4
	.asciz	"interactions per second: %.9f"

l_.str.5:                               ; @.str.5
	.asciz	"checksum: %.6f"

l_.str.6:                               ; @.str.6
	.asciz	"--bench"

l_.str.7:                               ; @.str.7
	.asciz	"N-Body Particle Sim"

l_.str.8:                               ; @.str.8
	.asciz	"FPS: %d"

l_.str.9:                               ; @.str.9
	.asciz	"ED: %.3f%%"

l_.str.10:                              ; @.str.10
	.asciz	"vector"

l_.str.11:                              ; @.str.11
	.asciz	"basic_string"

.subsections_via_symbols
