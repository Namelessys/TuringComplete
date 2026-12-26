nop
include ./libs/debug

const ARG1 = r1
const ARG2 = r2
const ARG3 = r3

mov ARG1, 1 ; mode
mov ARG2, 0x0100 ; offset
call debug.init

call debug.print
"test"
U8 0xFF
call debug.print
"Hello World!"
U8 0xFF
