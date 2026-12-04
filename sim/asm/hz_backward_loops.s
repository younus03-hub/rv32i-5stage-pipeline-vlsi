addi x1, x0, 5         # loop 1: sum 5+4+3+2+1 with a backward BNE
addi x2, x0, 0
loop1:
add  x2, x2, x1
addi x1, x1, -1
bne  x1, x0, loop1     # backward branch, taken 4 times
sw   x2, 64(x0)        # 15
addi x4, x0, 3         # loop 2: backward JAL, forward BEQ exit
addi x5, x0, 0
again:
addi x5, x5, 10
addi x4, x4, -1
beq  x4, x0, done
jal  x0, again         # backward JAL
done:
sw   x5, 68(x0)        # 30
addi x7, x0, 0         # loop 3: signed BLT backward
addi x8, x0, 4
up:
addi x7, x7, 1
blt  x7, x8, up
sw   x7, 72(x0)        # 4
