;;;;; MEMORY MAP ;;;;;
;; GRAPHICS ;;
; resolution: 28x21
pub const RES = 0x5
pub const OFFSET_SCREEN = 0xA000
pub const SCREEN_END = OFFSET_SCREEN + RES * 4 + RES * 3

;; GENERAL ;;
; data section for functions. 64B long.
pub const FUNC_DATA = SCREEN_END + 1

; ...
; some code
; ...

function:
	const ptr_var0 = FUNC_DATA
	const ptr_var1 = FUNC_DATA + 1
	const ptr_var2 = FUNC_DATA + 2
	; more code...