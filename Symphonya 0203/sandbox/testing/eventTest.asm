loop:

	event0 r1
	event1 r2
	
	cmp r1, 0xFFFF
	jne halt
	
	jmp loop

halt:
jmp halt