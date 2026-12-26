lib DEBUG_EOF_0xEEC123FC

include ../constants as C

jmp data_end
dump_tbl_lookup:
"0123456789ABCDEF"
data_end:

;;;; TESTING ;;;;
jmp test_data_end

text_data:
"Some cool text data.
Wow, how cool.
I'm almost freezing
\0"
mov r1, r1
;U8 0xA, 0x0
test_data_end:


call init

call print
"Some random values: \0"
mov sp, 0xABC1
call dump_nicet 
load_16 sp, [0x10]
call dump_nice

call print
"
\0"

mov sp, text_data
call printm

call print
"Test 
me 
hard!
\0"

hang:
	call print
	"line"
	U8 0xA, 0x0
	jmp hang
;;;; TESTING END ;;;;

; same as dump, buth with eyecandy.
; expects:
;	sp: number
pub dump_nice:
	push sp
	call print
	"0x\0"
	pop sp
	call dump
	ret
pub dump_nicet:
	call dump_nice
	call print
	", \0"
	ret
pub dump_nicen:
	call dump_nice
	call print
	U8 0xA, 0x0
	ret

; dumps the sp registeras as hex value.
; expects:
;	sp: number
pub dump:
	load_8 flags, [C.DEBUG_A_FLAGS]
	and flags, flags, 0b10000000
	cmp flags, 0x0
	jg dump_run
		ret
	dump_run:
	
	const dump_char = r12
	push dump_char 
	const dump_ptr_counter = r11
	push dump_ptr_counter 
	mov dump_ptr_counter, 0xFF00
	dump_loop:
		and flags, sp, 0xF000
		lsr flags, flags, 12 ; this way data tree can grow upwards.
		mov dump_char, dump_tbl_lookup
		add dump_char, dump_char, flags
		load_8 dump_char, [dump_char]
		store_8 [dump_ptr_counter], dump_char
		add dump_ptr_counter, dump_ptr_counter, 1
		lsl  sp, sp, 4
		cmp dump_ptr_counter, 0xFF04
		jl dump_loop
	mov dump_char, 0x0
	store_8 [0xFF04], dump_char
	mov sp, 0xFF00
	call printm
	
	pop dump_ptr_counter
	pop dump_char
	ret
	

; prints the textblock after the call instruction.
pub print: 
	load_8 flags, [C.DEBUG_A_FLAGS]
	and flags, flags, 0b10000000
	cmp flags, 0x0
	jg print_run
		pop sp
		print_loop:
			load_8 flags, [sp]
			add sp, sp, 1
			cmp flags, 0x0 ; end of file
			je print_loop_end
			jmp print_loop
		print_loop_end:
		push sp
		ret
	print_run:
	
	pop sp
	call printm
	add sp, sp, 1
	push sp
	ret 

; prints a textblock out of memory.
; expects:
;	sp: address of text data 
; leaves:
;	sp: address of text data end
pub printm:
	load_8 flags, [C.DEBUG_A_FLAGS]
	and flags, flags, 0b10000000
	cmp flags, 0x0
	jg printm_run
		ret
	printm_run:

	;const print_ptr_text = r12 ; ptr to iterate over string
	const print_ptr_text = sp
	;push print_ptr_text
	const print_ptr_cursor = r11
	push print_ptr_cursor 
	const print_char = r10
	push print_char
	
	load_16 print_ptr_cursor, [C.DEBUG_A_PTR_CURSOR]
	
	printm_loop:
		load_8 print_char, [print_ptr_text]

		; special char checks
		cmp print_char, 0x0 ; end of file
		je printm_loop_end
		cmp print_ptr_cursor, C.DEBUG_A_LINE_END ; line end
		jne print_ifnot_line_end 
			call scroll
		print_ifnot_line_end:
		cmp print_char, 0xA ; new line
		jne print_ifnot_newline
			call scroll
		print_ifnot_newline:
		cmp print_char, 0xA ; new line
		je print_if_newline ; do not print newline char
			store_8 [print_ptr_cursor], print_char
		print_if_newline:

		; update pointers
		add print_ptr_text, print_ptr_text, 1
		add print_ptr_cursor, print_ptr_cursor, 1
		jmp printm_loop
	printm_loop_end:
	
	store_16 [C.DEBUG_A_PTR_CURSOR], print_ptr_cursor
	
	pop print_ptr_cursor 	
	pop print_char 
	;pop print_ptr_text
	ret

scroll:
	mov print_ptr_cursor, C.DEBUG_A_LINE_START
	sub print_ptr_cursor, print_ptr_cursor, 1 ; god damn give me operators on constants...
	
	const scroll_ptr = r12
	push scroll_ptr
	const scroll_tmp = r11
	push scroll_tmp
	
	mov scroll_ptr, C.DEBUG_A_OFFSET_SCREEN
	add scroll_ptr, scroll_ptr, 0x60
	scroll_loop:
		load_16 scroll_tmp, [scroll_ptr]
		sub scroll_ptr, scroll_ptr, 0x60
		store_16 [scroll_ptr], scroll_tmp
		add scroll_ptr, scroll_ptr, 0x62
		cmp scroll_ptr, C.DEBUG_A_SCREEN_END
		jb scroll_loop
	sub scroll_ptr, scroll_ptr, 0x60
	scroll_loop_2:
		store_16 [scroll_ptr], zr
		add scroll_ptr, scroll_ptr, 0x2
		cmp scroll_ptr, C.DEBUG_A_SCREEN_END
		jb scroll_loop_2		
	
	pop scroll_tmp
	pop scroll_ptr
	ret
	
	

pub init:
	const init_w1 = r13
	push init_w1 
	
	mov flags, 0b10000000
	store_8 [C.DEBUG_A_FLAGS], flags

	; do: set screen mode
	; use: init_w1
	mov init_w1 , 0
	screen0 init_w1 , 0
	mov init_w1 , 1
	screen0 init_w1 , C.DEBUG_A_OFFSET_SCREEN 
	; end: 
	; free: init_w1

	; set cursor pointer
	mov init_w1, C.DEBUG_A_LINE_START
;	mov init_w1, C.DEBUG_A_OFFSET_SCREEN
	;mov init_w1, 0x10A0;
	
	store_16 [C.DEBUG_A_PTR_CURSOR], init_w1
	
	; return
	pop init_w1 
	ret

DEBUG_EOF_0xEEC123FC: