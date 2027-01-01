mov r1, 0xABCD
mov r2, 0x1234

store_8 [0x00F1], r1
store_8 [0x00F0], r2
load_8 r3, [0x00F0]

store_16 [0x00F2], r1
store_16 [0x00F4], r2

load_16 f0, [0x00F2]
load_16 f1, [0x00F4]