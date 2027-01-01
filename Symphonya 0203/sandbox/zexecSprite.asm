nop
include constants as C
include ./libs/os
include ./libs/debug
include ./libs/gr

call debug.init
call gr.init

;const A_DB_OFFSET_1 = 0x100
;const A_DB_OFFSET_2 = 0x101
;const A_DB_END_1 = 0x102
;const A_DB_END_2 = 0x103

const tmp = f0

const u_pos_x = r1
const u_pos_y = r2
const u_width = r8

mov u_pos_x, 0
mov u_pos_y, 0

load_16 u_width, [sprite_prev_cal.sprite_width]

loop_main:
	call draw
	jmp loop_main

draw:	
	load_8 tmp, [C.DEBUG_A_FLAGS]
	and tmp, tmp, 0b01111111
	store_8 [C.DEBUG_A_FLAGS], tmp
	
	call draw_sprites
	mov f0, 3
	call os.sleep
	loop_animation_left:
		sub u_pos_x, u_pos_x, 1
		call draw_sprites
		neg tmp, u_width
		cmp u_pos_x, tmp
		jg loop_animation_left
	mov f0, 3
	call os.sleep
	loop_animation_right:
		add u_pos_x, u_pos_x, 1
		call draw_sprites
		cmp u_pos_x, 0x0
		jl loop_animation_right
	
	load_8 tmp, [C.DEBUG_A_FLAGS]
	or tmp, tmp, 0b10000000
	store_8 [C.DEBUG_A_FLAGS], tmp
	ret

draw_sprites:	
	mov r3, sprite_prev_cal.data
	call gr.sprite_draw
	add u_pos_x, u_pos_x, u_width
	mov r3, sprite_prev_list.data
	call gr.sprite_draw
	sub u_pos_x, u_pos_x, u_width
	ret



include sprites/tpp_prev_list as sprite_prev_list
include sprites/tpp_prev_cal as sprite_prev_cal
