
;;;;; GENERAL ;;;;;
pub const A_FUNC_DATA = 0xEFFC

;;;;; GRAPHICS ;;;;;
; resolution: 28x21
pub const GR_U_RESOLUTION = 5 ; supports up to 47 with current mem layout.
pub const GR_A_OFFSET_SCREEN = 0xEE4C
pub const GR_A_SCREEN_END = 0xEFFC


;;;;; DEBUG ;;;;;
pub const DEBUG_A_PTR_CURSOR = 0xEFFD
pub const DEBUG_A_OFFSET_SCREEN = 0xF000
pub const DEBUG_A_SCREEN_END = 0xFF00 ; A_OFFSET_SCREEN + U_LEN_SCREEN
pub const DEBUG_A_LINE_START = 0xFEA0 ; A_OFFSET_SCREEN + U_LEN_SCREEN - U_LEN_LINE
pub const DEBUG_A_LINE_END = DEBUG_A_SCREEN_END

;;;;; STACK ;;;;;
;;;;; STACK ;;;;;
;;;;; STACK ;;;;;



;;;;; GRAPHICS ;;;;;
; resolution: 28x21
;pub const GR_U_RESOLUTION = 6 ; supports up to 47 with current mem layout.
;pub const GR_A_OFFSET_SCREEN = 0x83FC
;pub const GR_A_SCREEN_END = 0x8647



