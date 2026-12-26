nop
include constants
include ./libs/debug
include ./libs/gr

const ARG1 = r1
const ARG2 = r2
const ARG3 = r3

call debug.init

call debug.print
"Hello World!"
U8 0xA, 0x00
call debug.print
"Imma draw something! :D"
U8 0xA, 0x00


const OFF = 0x1101

const init_w1 = r13
; do: set screen mode
; use: init_w1
mov init_w1 , 0
screen1 init_w1 , 2
mov init_w1 , 1
screen1 init_w1 , OFF
mov init_w1 , 2
screen1 init_w1 , 48
; end: 
; free: init_w1


mov r1, 0
mov r2, OFF
mov r3, 0xFFFF
loop:
	store_16 [r2], r1
	add r1, r1, 2
	add r2, r2, 1
	cmp r1, 0xFFFF
	jb loop_ifnot_full
		mov r1, 0
	loop_ifnot_full:
	cmp r2, 33200
	jb loop_ifnot_ptr_full
		mov r2, OFF
	loop_ifnot_ptr_full:
	jmp loop