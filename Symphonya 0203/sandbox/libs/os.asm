lib OS_EOF_0FF35F3F

include ../constants as C

;; TESTING ;;
mov f0, 10
call wait

mov f0, 3
call sleep
nop
;; TESTING END ;;

; sleeps for f0 seconds
; expects:
;	f0, sleep_time
pub sleep:
	push f0
	sleep_loop:
		pop f0
		sub f0, f0, 0x1
		cmp f0, 0x0
		je sleep_break
		push f0
		mov f0, 0xFFF6 ;ig?
		call wait
		jmp sleep_loop
	sleep_break:
	ret
	
	

; waits for f0 x 3 ticks
; expects:
;	f0, sleep_time
pub wait:
	wait_loop:
		sub f0, f0, 0x1
		cmp f0, 0x0
		ja wait_loop
	ret
		
OS_EOF_0FF35F3F: