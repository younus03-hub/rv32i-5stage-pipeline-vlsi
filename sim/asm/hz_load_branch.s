addi x1, x0, 5
sw   x1, 64(x0)
nop
nop
lw   x2, 64(x0)
beq  x2, x1, taken   # load-use into a branch: stall + forward -> taken
addi x3, x0, 99      # wrong path
taken:
addi x4, x0, 1
sw   x3, 68(x0)      # 0
sw   x4, 72(x0)      # 1
