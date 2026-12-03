addi x1, x0, 7
addi x2, x0, 9
add  x3, x1, x2      # x1 MEM/WB, x2 EX/MEM -> 16
add  x4, x3, x3      # both EX/MEM -> 32
sub  x5, x4, x3      # x4 EX/MEM, x3 MEM/WB -> 16
xor  x6, x5, x4      # x5 EX/MEM, x4 MEM/WB -> 48
sw   x3, 64(x0)
sw   x4, 68(x0)
sw   x5, 72(x0)
sw   x6, 76(x0)
