const left = 0
const forw = 1
const right = 2

loop:
	sndi right
	mov r3, in
	imm walk
	jz
	
	sndi left
	mov r3, in
	imm walk
	jz
	
	sndi right
	sndi right
	
	imm loop
	jmp
	
	walk:
		imm forw
		mov out, r0
		imm loop
		jmp