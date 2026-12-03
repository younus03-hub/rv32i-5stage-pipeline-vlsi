addi x0, x0, 5       # must not change x0
add  x1, x0, x0      # 0
addi x2, x0, 8
sw   x2, 64(x0)
lw   x0, 64(x0)      # load into x0 must be ignored
add  x3, x0, x2      # 8
add  x4, x0, x0      # 0
addi x5, x0, 3
add  x0, x5, x5      # write to x0 with an immediate consumer
add  x6, x0, x5      # 0 + 3 = 3
sw   x1, 68(x0)
sw   x3, 72(x0)
sw   x4, 76(x0)
sw   x6, 80(x0)
