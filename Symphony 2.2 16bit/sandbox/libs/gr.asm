lib GR_EOF_0xFFAC537

include ../constants as C
include ./debug
include ./math

;jmp EOF




;const C.GR_U_RESOLUTION = 47 ; supports up to 47
;const C.GR_A_OFFSET_SCREEN = 0x83FC
;const C.GR_A_SCREEN_END = 0xEFFB

;; testing ;;
call debug.init
call init

mov r1, 0
mov r2, 0
mov r3, sprite_test.data
call sprite_draw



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

; stores screen width into f0
;	leaves:
;		f0: screen_width
;		f2: IT
pub screen_width_get:
	load_8 f0, [C.GR_U_RESOLUTION]
	mov f1, 4
	call math.mul
	ret


; draws a sprite to the screen 
; expects:
;	r1: pos_x
;	r2: pos_y
;	r3: p_data_sprite
pub sprite_draw:
	const sd_u_screen_width = f0
	const sd_p_screen_cursor = f1
	
	const SD_RU_SPRITE_POS_X = r1 ; arg
	const SD_RU_SPRITE_POS_Y = r2 ; arg
	const sd_p_sprite_cursor = r3 ; arg
	
	const sd_u_sprite_line_end = r5
	const sd_p_sprite_end = r6
	const sd_u_sprite_width_rnd = r7 ; used to check if line of sprite is done rendering.
	const SD_U_SPRITE_WIDTH = r8
	
	push sd_p_sprite_cursor
	push sd_p_sprite_end
	push SD_U_SPRITE_WIDTH 
	push sd_u_sprite_width_rnd
	push sd_u_sprite_line_end 

	;; load metadata
	call screen_width_get
	mov sd_u_screen_width, f0
	
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x3
	load_16 sd_p_sprite_end, [sd_p_sprite_cursor] ; I1: length, length
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x3
	load_16 SD_U_SPRITE_WIDTH, [sd_p_sprite_cursor] ; width
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x2 ; get to data
	
	;; process metadata
	add sd_p_sprite_end, sd_p_sprite_end, sd_p_sprite_cursor	; I1: FIN
	mov sd_u_sprite_width_rnd, SD_U_SPRITE_WIDTH

	; cut of pixels being left to screen
	cmp SD_RU_SPRITE_POS_X, -0x1
	jg sp_if_greater_1
		add sd_u_sprite_width_rnd, sd_u_sprite_width_rnd, SD_RU_SPRITE_POS_X
		sub sd_p_sprite_cursor, sd_p_sprite_cursor, SD_RU_SPRITE_POS_X
	sp_if_greater_1:


	add sd_p_screen_cursor, SD_RU_SPRITE_POS_X, C.GR_A_OFFSET_SCREEN ; init
	;; TODO ;;
	; cut of pixels being right to screen

	; mov data from sprite_cursor to screen_cursor	
	; if sprite_cursor >= sprite_line_end:
	;	add sprite_cursor + sprite_width - sprite_width_rnd
	; 	add screen_cursor + screen_width - sprite_width_rnd
	; if sprite_cursor >= sprite_end:
	; 	ret
	
	jle sp_if_leseq_1
		
	sp_if_leseq_1:
	
	
	
;	add sd_ptr_sprite_cursor, sd_ptr_sprite_cursor

	

	pop sd_u_sprite_line_end 
	pop sd_u_sprite_width_rnd
	pop SD_U_SPRITE_WIDTH
	pop sd_p_sprite_end 
	pop sd_p_sprite_cursor

pub init:
	call debug.print
	"Initialize graphics"
	U8 0xA, 0x0
	
	const init_w1 = r8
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


include sprite_test

GR_EOF_0xFFAC537: