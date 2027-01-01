jmp goto_start
test:
	add r1, r1, 1
	ret
	
goto_start:
mov r12, test
call r12
nop
add r2, r2, 1
call test


loop_hang:
	jmp loop_hang