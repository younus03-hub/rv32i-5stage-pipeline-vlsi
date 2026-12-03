addi x1, x0, 100
sw   x1, 64(x0)
nop
nop
lw   x2, 64(x0)
add  x3, x2, x2      # load-use stall -> 200
lw   x4, 64(x0)
sw   x4, 68(x0)      # load -> store data: stall + forward -> 100
lw   x5, 64(x0)
addi x6, x5, 1       # load-use on addi -> 101
lw   x7, 64(x0)
nop
add  x8, x7, x1      # one-instruction gap: MEM/WB forward, no stall -> 200
sw   x3, 72(x0)
sw   x6, 76(x0)
sw   x8, 80(x0)
