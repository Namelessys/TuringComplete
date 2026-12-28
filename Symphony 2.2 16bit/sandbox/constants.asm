;;;;; SYS ;;;;;
; range: 0x00 - 0xFF

;;;;; GENERAL ;;;;;
; range: 0x0100 +

;;;;; GRAPHICS ;;;;;
; resolution = 4 * (RES + 1) x 3 * (RES + 1)
pub const GR_U_RESOLUTION = 0x7 ; supports up to 47 with current mem layout.
pub const GR_A_SCREEN_OFFSET = 0xEBFC
pub const GR_A_SCREEN_END = 0xEEFC


;;;;; DEBUG ;;;;;
pub const DEBUG_A_FLAGS = 0xEEFD ; 1: enable
pub const DEBUG_A_OFFSET_SCREEN = 0xEEFE ; DEBUG_A_SCREEN_END - 
pub const DEBUG_A_SCREEN_END = 0xFDFE ; 0xF0
pub const DEBUG_A_LINE_START = 0xFD9E ; DEBUG_A_SCREEN_END - 0x60
pub const DEBUG_A_PTR_CURSOR = 0xFDFF
pub const DEBUG_A_LINE_END = DEBUG_A_SCREEN_END



;;;;; FUNCTION DATA ;;;;;
; starting at 0xFE00
;;;;; STACK ;;;;;
; starting at 0xFFFF
; growing upwards