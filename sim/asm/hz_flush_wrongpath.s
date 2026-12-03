addi x1, x0, 1
addi x2, x0, 1
beq  x1, x2, T1
sw   x1, 64(x0)      # wrong path: must not reach memory
addi x5, x0, 5       # wrong path
sw   x1, 68(x0)
T1:
jal  x0, T2
sw   x1, 72(x0)      # wrong path
addi x6, x0, 6
T2:
bne  x1, x2, T3      # not taken
addi x7, x0, 7       # executes
T3:
sw   x5, 76(x0)      # 0
sw   x6, 80(x0)      # 0
sw   x7, 84(x0)      # 7
