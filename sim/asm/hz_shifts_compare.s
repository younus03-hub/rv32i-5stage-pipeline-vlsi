addi x1, x0, -8
addi x2, x0, 2
addi x9, x0, 1
sll  x3, x1, x2
srl  x4, x1, x2
sra  x5, x1, x2
srai x6, x1, 1
srli x7, x1, 28
slli x8, x9, 31
slt  x10, x1, x2
sltu x11, x1, x2
slti x12, x1, -4
sltiu x13, x1, -4
slti x14, x2, -1
sltiu x15, x2, -1
sw x3, 64(x0)
sw x4, 68(x0)
sw x5, 72(x0)
sw x6, 76(x0)
sw x7, 80(x0)
sw x8, 84(x0)
sw x10, 88(x0)
sw x11, 92(x0)
sw x12, 96(x0)
sw x13, 100(x0)
sw x14, 104(x0)
sw x15, 108(x0)
