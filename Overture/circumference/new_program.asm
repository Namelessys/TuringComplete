const PI_MULT = 5

const r = in
const c = r5

mov r4, r

imm PI_MULT
mov c, r0
pub mult:
	mov r1, r4
	mov r2, r
	add
	mov r4, r3
	mov r1, c
	imm 1
	mov r2, r0
	sub
	mov c, r3
	imm mult
	jnz

mov out, r4