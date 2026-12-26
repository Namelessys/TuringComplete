mov r1, 0xFFFF
push r1
nop

call test
pop r3 
stck r1
nop
nop
nop


test: 
	mov r1, 0xAAAA
	push r1
	stck r1
	pop r2
	stck r1
	ret


