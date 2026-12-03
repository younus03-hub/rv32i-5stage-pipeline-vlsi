addi x1, x0, 77
sw   x1, 64(x0)
lw   x2, 64(x0)      # load right after the store
sw   x2, 68(x0)
addi x3, x0, 88
sw   x3, 64(x0)
lw   x4, 64(x0)      # 88
lw   x5, 68(x0)      # 77
sw   x4, 72(x0)
sw   x5, 76(x0)
