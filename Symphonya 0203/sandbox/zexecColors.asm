nop
include constants as C
include ./libs/debug
text_data:
mov r3, text_data
include ./libs/gr
include ./libs/math

const ARG1 = r1
const ARG2 = r2
const ARG3 = r3

call debug.init
load_8 f1, [C.DEBUG_A_FLAGS]
and f1, f1, 0b11111111
store_8 [C.DEBUG_A_FLAGS], f1

call debug.print
"Hello World!"
U8 0xA, 0x00
call debug.print
"Imma draw something! :D"
U8 0xA, 0x00


const OFF = 0x1101
const RES = 47

const init_w1 = r8
; do: set screen mode
; use: init_w1
mov init_w1 , 0
screen1 init_w1 , 2
mov init_w1 , 1
screen1 init_w1 , OFF
mov init_w1 , 2
screen1 init_w1 , RES
; end: 
; free: init_w1


mov r1, 0
mov r2, OFF
mov r3, 0x1
mov r4, RES

add r4, r4, 1
mov f0, r4
mov f1, 3
call math.mul
mov r4, f0
loop:
	store_16 [r2], r1
	add r1, r1, r3
	add r2, r2, 2
	cmp r2, 32000
	jb loop_ifnot_ptr_full
		;call debug.print
		;"new frame, new adder: \0"
		mov f0, r3
		call debug.dump_nicet
		
		mov r2, OFF
		add r3, r3, 1
	loop_ifnot_ptr_full:
	jmp loop