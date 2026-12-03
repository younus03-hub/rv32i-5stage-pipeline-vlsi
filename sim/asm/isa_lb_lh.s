lui  x1, 0x80FF0
addi x1, x1, 0x17F      # x1 = 0x80FF017F (bytes 7F 01 FF 80)
sw   x1, 64(x0)
nop
nop
lb   x2, 64(x0)         # 0x0000007F
lb   x3, 65(x0)         # 0x00000001
lb   x4, 66(x0)         # 0xFFFFFFFF
lb   x5, 67(x0)         # 0xFFFFFF80
lbu  x6, 66(x0)         # 0x000000FF
lbu  x7, 67(x0)         # 0x00000080
lh   x8, 64(x0)         # 0x0000017F
lh   x9, 66(x0)         # 0xFFFF80FF
lhu  x10, 66(x0)        # 0x000080FF
lhu  x11, 64(x0)        # 0x0000017F
lw   x12, 64(x0)        # 0x80FF017F
sw   x2, 68(x0)
sw   x3, 72(x0)
sw   x4, 76(x0)
sw   x5, 80(x0)
sw   x6, 84(x0)
sw   x7, 88(x0)
sw   x8, 92(x0)
sw   x9, 96(x0)
sw   x10, 100(x0)
sw   x11, 104(x0)
sw   x12, 108(x0)
