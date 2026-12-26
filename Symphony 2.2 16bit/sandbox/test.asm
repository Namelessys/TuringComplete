nop
include constants as C
include ./libs/debug
text_data:
mov r3, text_data
include ./libs/gr

const ARG1 = r1
const ARG2 = r2
const ARG3 = r3

call debug.init
load_8 sp, [C.DEBUG_A_FLAGS]
and sp, sp, 0b11111111
store_8 [C.DEBUG_A_FLAGS], sp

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
screen1 init_w1 , 32
; end: 
; free: init_w1


mov r1, 0
mov r2, OFF
mov r3, 0x1
loop:
	store_16 [r2], r1
	add r1, r1, r3
	add r2, r2, 2
	cmp r2, 17420
	jb loop_ifnot_ptr_full
		;call debug.print
		;"new frame, new adder: \0"
		mov sp, r3
		call debug.dump_nicet
		
		mov r2, OFF
		add r3, r3, 42
	loop_ifnot_ptr_full:
	jmp loop