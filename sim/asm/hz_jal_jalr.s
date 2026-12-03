jal   x1, L1          # x1 = 4
addi  x10, x0, 1      # wrong path
L1:
auipc x2, 0           # x2 = 8
addi  x2, x2, 17      # x2 = 25 (odd: jalr must clear bit 0)
jalr  x3, 0(x2)       # x3 = 20, target 24; x2 from EX/MEM
addi  x11, x0, 1      # wrong path
addi  x4, x0, 7       # jalr target
sw    x1, 64(x0)
sw    x3, 68(x0)
sw    x10, 72(x0)
sw    x11, 76(x0)
sw    x4, 80(x0)
sw    x2, 84(x0)
