addi x1, x0, 3
addi x2, x0, 4
sub  x3, x2, x1      # 1
bne  x3, x0, t1      # x3 from EX/MEM -> taken
addi x10, x0, 111    # wrong path
t1:
addi x4, x0, 7
blt  x1, x2, t2      # 3 < 4 -> taken
addi x11, x0, 222    # wrong path
t2:
bge  x1, x2, t3      # 3 >= 4 false -> not taken
addi x5, x0, 5
t3:
sw   x10, 64(x0)     # 0
sw   x11, 68(x0)     # 0
sw   x4, 72(x0)      # 7
sw   x5, 76(x0)      # 5
sw   x3, 80(x0)      # 1
