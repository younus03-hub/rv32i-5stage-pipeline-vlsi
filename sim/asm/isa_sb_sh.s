lui  x1, 0x11223
addi x1, x1, 0x344      # x1 = 0x11223344
sw   x1, 64(x0)         # word16 = 0x11223344
addi x2, x0, 0xAA
sb   x2, 64(x0)         # byte0 -> 0x112233AA
sb   x2, 69(x0)         # word17 byte1 -> 0x0000AA00
sb   x2, 74(x0)         # word18 byte2 -> 0x00AA0000
sb   x2, 79(x0)         # word19 byte3 -> 0xAA000000
addi x3, x0, 0x7BC
sh   x3, 80(x0)         # word20 low half  -> 0x000007BC
sh   x3, 86(x0)         # word21 high half -> 0x07BC0000
lui  x4, 0x12345
addi x4, x4, 0x678      # x4 = 0x12345678 (only low byte/half may be stored)
sb   x4, 88(x0)         # word22 -> 0x00000078
sh   x4, 92(x0)         # word23 -> 0x00005678
sb   x4, 97(x0)         # word24 byte1 -> 0x00007800
sh   x3, 66(x0)         # word16 high half -> 0x07BC33AA (other bytes preserved)
