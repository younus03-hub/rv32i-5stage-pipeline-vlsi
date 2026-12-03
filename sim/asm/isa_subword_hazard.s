lui  x1, 0x80FF0
addi x1, x1, 0x17F      # 0x80FF017F
sw   x1, 64(x0)
nop
nop
lb   x2, 67(x0)         # 0xFFFFFF80
add  x3, x2, x2         # load-use stall -> 0xFFFFFF00
lbu  x4, 67(x0)         # 0x80
addi x5, x4, 1          # load-use stall -> 0x81
lh   x6, 66(x0)         # 0xFFFF80FF
sw   x6, 68(x0)         # load -> store data
sb   x6, 72(x0)         # low byte 0xFF -> word18 = 0x000000FF
lhu  x7, 66(x0)         # 0x000080FF
sh   x7, 76(x0)         # word19 low half -> 0x000080FF
sw   x3, 80(x0)
sw   x5, 84(x0)
