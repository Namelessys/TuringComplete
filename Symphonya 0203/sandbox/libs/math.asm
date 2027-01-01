lib MATH_EOF_0x7483CFE9

;; testing ;;


mov f0, 0x11
mov f1, 0xA
call mul

hang:
jmp hang
;; testing end ;;

; multiplies %a with %b, stores result in f0.
; expects:
;	f0: %a
;	f1: %b
; leaves:
;	f0: result
;	f1: unchanged
;	f2: unchanged
pub mul:
	push f1
	push f2
	mov f2, f0
	mul_loop:
		add f0, f0, f2
		sub f1, f1, 0x1
		cmp f1, 0x1
		jg mul_loop
	pop f2
	pop f1
	ret



MATH_EOF_0x7483CFE9: