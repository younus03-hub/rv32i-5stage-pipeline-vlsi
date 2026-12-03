addi x1, x0, 5
add  x2, x1, x1      # x1 from EX/MEM -> 10
add  x3, x2, x1      # x2 EX/MEM, x1 MEM/WB -> 15
sub  x4, x3, x2      # x3 EX/MEM, x2 MEM/WB -> 5
add  x5, x4, x4      # both operands from EX/MEM -> 10
sw   x2, 64(x0)
sw   x3, 68(x0)
sw   x4, 72(x0)
sw   x5, 76(x0)
