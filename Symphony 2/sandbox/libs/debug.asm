;;jmp EOF

const A_PTR_META_CURSOR = 0x01FC
const A_OFFSET_SCREEN = 0x0200
const U_LEN_SCREEN = 0x0F00 
const A_SCREEN_END = 0x1100 ; A_OFFSET_SCREEN + U_LEN_SCREEN
const U_LEN_LINE = 0x60

;;;; TESTING ;;;;
call init

call print
"Test 
me 
hard!"
U8 0xFF

call print
"Hello World!"
U8 0xFF

;;;; TESTING END ;;;;



pub print:
	pop flags
	const print_ptr_text = r13 ; ptr to iterate over string
	push print_ptr_text
	const print_ptr_cursor = r12
	push print_ptr_cursor 
	const print_char = r11
	push print_char
	
	mov print_ptr_text, flags ; get instruction after print call, whish should be ASCII data.
	;mov print_ptr_cursor, A_OFFSET_SCREEN
	load_32 print_ptr_cursor, [A_PTR_META_CURSOR]
	
	print_loop:
		load_8 print_char, [print_ptr_text]

		; special char checks
		cmp print_char, 0xFF ; end of file
		je print_loop_end

		cmp print_char, 0xA ; new line
		jne print_ifnot_newline
			call scroll
		print_ifnot_newline:
		je print_if_newline
			store_8 [print_ptr_cursor], print_char
		print_if_newline:
		
		cmp print_ptr_cursor, A_SCREEN_END
		jne print_ifnot_line_end ; line end
			call scroll
		print_ifnot_line_end:

		; update pointers
		add print_ptr_text, print_ptr_text, 1
		add print_ptr_cursor, print_ptr_cursor, 1
		jmp print_loop
	print_loop_end:
	mov flags, print_ptr_text
	add flags, flags, 1
	
	store_32 [A_PTR_META_CURSOR], print_ptr_cursor
	
	
	pop print_ptr_cursor 	
	pop print_char 
	pop print_ptr_text
	push flags
	ret

scroll: ; uses print registers
	;sub print_ptr_cursor, print_ptr_cursor, U_LEN_LINE
	
	
	
	scroll_loop:
		
	
	ret
	
	

pub init:
	const init_w1 = r13
	push init_w1 

	; do: set screen mode
	; use: init_w1
	mov init_w1 , 0
	screen0 init_w1 , 0
	mov init_w1 , 1
	screen0 init_w1 , A_OFFSET_SCREEN 
	; end: 
	; free: init_w1

	; set cursor pointer
	mov init_w1, A_OFFSET_SCREEN
	;mov init_w1, 0x10A0;
	
	store_32 [A_PTR_META_CURSOR], init_w1
	
	; return
	pop init_w1 
	ret



EOF: