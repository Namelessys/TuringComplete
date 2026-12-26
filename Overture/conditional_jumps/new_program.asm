const c = r5

imm 0
mov c, r1
imm 37
mov r2, r0
loop:
	mov r1, c
	imm 1
	mov r2, r0
	add
	mov c, r3
	
	mov r1, in
	imm 37
	mov r2, r0
	sub
	imm loop
	jnz 

mov out, c