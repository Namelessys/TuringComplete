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

mov r1, 1
mov r2, 10
mov r3, sprite_test.data
call sprite_draw

hang:
jmp hang



mov r1, 0
mov r2, C.GR_A_SCREEN_OFFSET 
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
		mov r2, C.GR_A_SCREEN_OFFSET 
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

; stores screen width into stack
pub screen_width_get:
	mov f0, C.GR_U_RESOLUTION
	add f0, f0, 0x1
	mov f1, 4
	call math.mul
	
	ret


; draws a sprite to the screen 
; expects:
;	f1: pos_x
;	f2: pos_y
;	f3: p_data_sprite
pub sprite_draw:
	const sd_tmp = f0
	const sd_p_screen_cursor = f1
	const sd_u_sprite_width_rnd = f2 ; used to check if line of sprite is done rendering.
	
	const SD_RS_SPRITE_POS_X = r1 ; arg1
	const SD_RS_SPRITE_POS_Y = r2 ; arg2
	const sd_p_sprite_cursor = r3 ; arg3
	
	const sd_p_sprite_line_end = r5
	const sd_p_sprite_end = r6
	const SD_U_SPRITE_WIDTH = r7		
	const SD_U_SCREEN_WIDTH = r8
	
	push sd_p_sprite_cursor
	push sd_p_sprite_line_end
	push sd_p_sprite_end
	push SD_U_SPRITE_WIDTH 
	push SD_U_SCREEN_WIDTH


	;; load metadata
	push f1
	call screen_width_get
	mov SD_U_SCREEN_WIDTH, sd_tmp
	pop f1
	
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x3
	load_16 sd_p_sprite_end, [sd_p_sprite_cursor] ; I1: length, length
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x3
	load_16 SD_U_SPRITE_WIDTH, [sd_p_sprite_cursor] ; width
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x2 ; get to data
	
	;; process metadata
	add sd_p_sprite_end, sd_p_sprite_end, sd_p_sprite_cursor	; I1: FIN
	mov sd_u_sprite_width_rnd, SD_U_SPRITE_WIDTH
	mov sd_p_screen_cursor, C.GR_A_SCREEN_OFFSET

	; cut of pixels being left to screen
	cmp SD_RS_SPRITE_POS_X, -0x1
	jg sp_if_greater_1
		add sd_u_sprite_width_rnd, sd_u_sprite_width_rnd, SD_RS_SPRITE_POS_X
		sub sd_p_sprite_cursor, sd_p_sprite_cursor, SD_RS_SPRITE_POS_X
		sub sd_p_screen_cursor, sd_p_screen_cursor, SD_RS_SPRITE_POS_X
	sp_if_greater_1:
	; cut of pixels at top of screen
	cmp SD_RS_SPRITE_POS_Y, -0x1
	jg sp_if_greater_2
		push f1
		neg f1, SD_RS_SPRITE_POS_Y
		mov sd_tmp, SD_U_SPRITE_WIDTH
		cmp SD_RS_SPRITE_POS_Y, -0x1
		je sp_skip_mul_1
			call math.mul
		sp_skip_mul_1:
		add sd_p_sprite_cursor, sd_p_sprite_cursor, sd_tmp
		pop f1
	sp_if_greater_2:

	mov sd_tmp, SD_RS_SPRITE_POS_X
	add sd_tmp, sd_tmp, sd_u_sprite_width_rnd
	cmp sd_tmp, SD_U_SCREEN_WIDTH
	jle sp_if_leeq_1
		sub sd_tmp, sd_tmp, SD_U_SCREEN_WIDTH
		sub sd_u_sprite_width_rnd, sd_u_sprite_width_rnd, sd_tmp
	sp_if_leeq_1:
	
	add sd_p_sprite_line_end, sd_p_sprite_cursor, sd_u_sprite_width_rnd

	add sd_p_screen_cursor, sd_p_screen_cursor, SD_RS_SPRITE_POS_X
	

	push f0
	push f1
	push f2	
	call debug.print
	"drawing sprite at: \0"
	mov sd_tmp, SD_RS_SPRITE_POS_X
	call debug.dump_nicet
	mov sd_tmp, SD_RS_SPRITE_POS_Y
	call debug.dump_nicen
	pop f2
	pop f1
	pop f0
	
	nop
	sd_loop:
		cmp sd_p_sprite_cursor, sd_p_sprite_line_end
		jl sd_if_leeq_2
			nop
			sub sd_tmp, SD_U_SPRITE_WIDTH, sd_u_sprite_width_rnd ; scroll sprite cursor
			add sd_p_sprite_cursor, sd_p_sprite_cursor, sd_tmp
			sub sd_p_screen_cursor, sd_p_screen_cursor, sd_u_sprite_width_rnd ; scroll screen cursor
			add sd_p_screen_cursor, sd_p_screen_cursor, SD_U_SCREEN_WIDTH
			add sd_p_sprite_line_end, sd_p_sprite_line_end, SD_U_SPRITE_WIDTH
		sd_if_leeq_2:
		cmp sd_p_screen_cursor, C.GR_A_SCREEN_END
		jge sd_loop_end
		
		load_8 sd_tmp, [sd_p_sprite_cursor]
		store_8 [sd_p_screen_cursor], sd_tmp
		
		add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x1
		add sd_p_screen_cursor, sd_p_screen_cursor, 0x1
		
		cmp sd_p_sprite_cursor, sd_p_sprite_end
		jl sd_loop
	sd_loop_end:
	nop
	; mov data from sprite_cursor to screen_cursor	
	; if sprite_cursor >= sprite_line_end:
	;	add sprite_cursor + sprite_width - sprite_width_rnd
	; 	add screen_cursor + screen_width - sprite_width_rnd
	; if sprite_cursor >= sprite_end:
	; 	ret
	
	
;	add sd_ptr_sprite_cursor, sd_ptr_sprite_cursor

	
	nop		
	push sd_p_sprite_cursor
	push sd_p_sprite_line_end
	push sd_p_sprite_end
	push SD_U_SPRITE_WIDTH 
	push SD_U_SCREEN_WIDTH
	
	nop
	ret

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
	screen1 init_w1 , C.GR_A_SCREEN_OFFSET 
	mov init_w1 , 2
	screen1 init_w1 , C.GR_U_RESOLUTION
	; end: 
	; free: init_w1

	pop init_w1
	ret


include ./sprite_test

GR_EOF_0xFFAC537: