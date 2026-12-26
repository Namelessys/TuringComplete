lib GR_EOF_0xFFAC537

include ../constants as C
include ./debug

;jmp EOF




;const C.GR_U_RESOLUTION = 47 ; supports up to 47
;const C.GR_A_OFFSET_SCREEN = 0x83FC
;const C.GR_A_SCREEN_END = 0xEFFB

;; testing ;;
call debug.init
call init

mov r1, 0
mov r2, C.GR_A_OFFSET_SCREEN
mov r3, 1
loop:
	store_16 [r2], r1
	add r1, r1, r3
	add r2, r2, 2
	cmp r1, 0xFFFF
	jb loop_ifnot_full
		mov r1, 0
	loop_ifnot_full:
	cmp r2, C.GR_A_SCREEN_END
	jb loop_ifnot_ptr_full
		mov r2, C.GR_A_OFFSET_SCREEN
		add r3, r3, 1
		;call debug.print
		;"screen full
;\0"
	loop_ifnot_ptr_full:
	add r3, r3, r3
	jmp loop


hang:
jmp hang

;; testing end ;;

pub init:
	call debug.print
	"Initialize graphics"
	U8 0xA, 0x0
	
	const init_w1 = r12
	push init_w1
	; do: set screen mode48
	; use: init_w1
	mov init_w1 , 0
	screen1 init_w1 , 2
	mov init_w1 , 1
	screen1 init_w1 , C.GR_A_OFFSET_SCREEN
	mov init_w1 , 2
	screen1 init_w1 , C.GR_U_RESOLUTION
	; end: 
	; free: init_w1

	pop init_w1
	ret

GR_EOF_0xFFAC537: