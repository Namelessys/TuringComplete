lib GR_EOF_0xFFAC537

include ../constants as C
include ./debug

;jmp EOF




;const C.GR_U_RESOLUTION = 47 ; supports up to 47
;const C.GR_A_OFFSET_SCREEN = 0x83FC
;const C.GR_A_SCREEN_END = 0xEFFB

;; testing ;;
jmp sprite_data_end
pub data_sprite:
pub s_type:
U8 0x02 ; 2 = rrrgggbb, 3 = RGBP, 4 = RGB
pub s_len:
U32 0x00000010 ; length
pub s_width:
U16 0x0004 ; width
pub s_data:
U64 0x7BF67BF47B00CEF4, 0x7B007BF40000007B
sprite_data_end:

call debug.init
call init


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

; draws a sprite to the screen 
; expects:
;	f1: data_sprite
;	r1: pos_x
;	r2: pos_y
pub sprite_draw:
	const sd_p_sprite_cursor = f1
	const SD_RU_SPRITE_POS_X = r1
	const SD_RU_SPRITE_POS_Y = r2
	
	const sd_u_sprite_line_end = r6
	push sd_u_sprite_line_end 
	const sd_p_sprite_end = r7
	push sd_p_sprite_end
	const sd_u_sprite_width = r8
	push sd_u_sprite_width 
	;const sd_ptr_sprite_cursor = r7
	;push sd_ptr_sprite_cursor 
	
	;mov sd_ptr_sprite_cursor, sd_ptr_sprite
	
	;; load metadata
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x3
	load_16 sd_p_sprite_end, [sd_p_sprite_cursor] ; I1: length, length
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x2
	load_16 sd_u_sprite_width, [sd_p_sprite_cursor] ; width	
	add sd_p_sprite_cursor, sd_p_sprite_cursor, 0x2

	;; process metadata
	add sd_p_sprite_end, sd_p_sprite_end, sd_p_sprite_cursor	; I1: FIN
	
	
	
	
;	add sd_ptr_sprite_cursor, sd_ptr_sprite_cursor
	pop sd_u_sprite_width
	pop sd_p_sprite_end 
	pop sd_u_sprite_line_end 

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

GR_EOF_0xFFAC537: