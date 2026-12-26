;jmp EOF
nop
include ../constants as C

;const C.DEBUG_A_PTR_CURSOR = 0xEFFD ; C.DEBUG_A_OFFSET_SCREEN - 2
;const C.DEBUG_A_OFFSET_SCREEN = 0xF000
;const C.DEBUG_A_SCREEN_END = 0xFF00 ; C.DEBUG_A_OFFSET_SCREEN + U_LEN_SCREEN
;const C.DEBUG_A_LINE_START = 0xFEA0 ; C.DEBUG_A_OFFSET_SCREEN + U_LEN_SCREEN - U_LEN_LINE
;const C.DEBUG_A_LINE_END = C.DEBUG_A_SCREEN_END


;;;; TESTING ;;;;
call init

call print
"Test 
me 
hard!"
U8 0xA, 0x00

call print
"Hello World!"
U8 0xA, 0x00

hang:
	call print
	"line"
	U8 0xA, 0x00
	jmp hang
;;;; TESTING END ;;;;

pub dump:
	

pub print:
	pop flags
	const print_ptr_text = r13 ; ptr to iterate over string
	push print_ptr_text
	const print_ptr_cursor = r12
	push print_ptr_cursor 
	const print_char = r11
	push print_char
	
	mov print_ptr_text, flags ; get instruction after print call, whish should be ASCII data.
	;mov print_ptr_cursor, C.DEBUG_A_OFFSET_SCREEN
	load_16 print_ptr_cursor, [C.DEBUG_A_PTR_CURSOR]
	
	print_loop:
		load_8 print_char, [print_ptr_text]

		; special char checks
		cmp print_char, 0x00 ; end of file
		je print_loop_end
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
		jmp print_loop
	print_loop_end:
	mov flags, print_ptr_text
	add flags, flags, 1
	
	store_16 [C.DEBUG_A_PTR_CURSOR], print_ptr_cursor
	
	
	pop print_ptr_cursor 	
	pop print_char 
	pop print_ptr_text
	push flags
	ret

scroll:
	;sub print_ptr_cursor, print_ptr_cursor, U_LEN_LINE
	;add print_ptr_cursor, print_ptr_cursor, U_LEN_LINE
	mov print_ptr_cursor, C.DEBUG_A_LINE_START
	sub print_ptr_cursor, print_ptr_cursor, 1 ; god damn give me operators on constants...
	
	const scroll_ptr = r1
	push scroll_ptr
	const scroll_tmp = r2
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



EOF: