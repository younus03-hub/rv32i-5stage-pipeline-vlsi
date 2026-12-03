addi x1, x0, -1
addi x2, x0, 1
addi x3, x0, 1
lui  x4, 0x80000
beq  x2, x3, L1
addi x10, x0, 1
L1:
beq  x1, x2, L2
addi x11, x0, 1
L2:
bne  x1, x2, L3
addi x12, x0, 1
L3:
bne  x2, x3, L4
addi x13, x0, 1
L4:
blt  x1, x2, L5
addi x14, x0, 1
L5:
blt  x2, x1, L6
addi x15, x0, 1
L6:
bge  x2, x1, L7
addi x16, x0, 1
L7:
bge  x1, x2, L8
addi x17, x0, 1
L8:
bltu x2, x1, L9
addi x18, x0, 1
L9:
bltu x1, x2, L10
addi x19, x0, 1
L10:
bgeu x1, x2, L11
addi x20, x0, 1
L11:
bgeu x2, x1, L12
addi x21, x0, 1
L12:
blt  x4, x2, L13
addi x22, x0, 1
L13:
bltu x4, x2, L14
addi x23, x0, 1
L14:
bge  x4, x2, L15
addi x24, x0, 1
L15:
sw x10, 64(x0)
sw x11, 68(x0)
sw x12, 72(x0)
sw x13, 76(x0)
sw x14, 80(x0)
sw x15, 84(x0)
sw x16, 88(x0)
sw x17, 92(x0)
sw x18, 96(x0)
sw x19, 100(x0)
sw x20, 104(x0)
sw x21, 108(x0)
sw x22, 112(x0)
sw x23, 116(x0)
sw x24, 120(x0)
