#!/usr/bin/env python3
"""Random RV32I test-program generator (assembly on stdout), reproducible by seed.
usage: gen_random.py --seed N [--len 60]
Design rules (so the RTL and the reference model must agree exactly):
  * x31 is a reserved data base (=0x100) and is never written after setup.
  * Only forward branches/JALs, so there are no loops.
  * Loads/stores are word-aligned and stay inside 0x100..0x17C.
  * x1..x8 are favoured as sources and destinations to create many hazards.
  * The program ends by storing x1..x30 to 0x204..0x278 (a register 'signature')."""
import argparse, random

RT = ['add','sub','sll','slt','sltu','xor','srl','sra','or','and']
IT = ['addi','slti','sltiu','xori','ori','andi']
SH = ['slli','srli','srai']
BR = ['beq','bne','blt','bge','bltu','bgeu']

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--seed', type=int, required=True)
    ap.add_argument('--len', type=int, default=60)
    ap.add_argument('--subword', action='store_true', help='also use lb/lh/lbu/lhu/sb/sh')
    a = ap.parse_args()
    if a.len > 150: raise SystemExit('--len must be <= 150 (instruction memory is 256 words)')
    r = random.Random(a.seed)
    pool = list(range(1, 9))
    out, nlab = [], [0]

    def dst():
        x = r.random()
        if x < 0.05: return 0
        return r.choice(pool) if x < 0.80 else r.randint(1, 30)
    def src():
        x = r.random()
        if x < 0.05: return 0
        return r.choice(pool) if x < 0.80 else r.randint(1, 30)
    def imm12():
        if r.random() < 0.3: return r.choice([-2048, -1, 0, 1, 2, -2, 2047])
        return r.randint(-2048, 2047)
    def off(): return r.randrange(0, 128, 4)

    def sub_mem(is_load):
        if is_load: op = r.choice(['lw','lw','lh','lhu','lb','lbu'])
        else: op = r.choice(['sw','sw','sh','sb'])
        size = 4 if op[1] == 'w' else (2 if op[1] == 'h' else 1)
        o = r.randrange(0, 128, size)
        if r.random() < 0.15:
            t = r.randint(1, 30)
            first = f'addi x{t}, x31, {o}'
            return [first, f'{op} x{dst() if is_load else src()}, 0(x{t})']
        return [f'{op} x{dst() if is_load else src()}, {o}(x31)']

    def simple():
        k = r.random()
        if k < 0.40: return [f'{r.choice(RT)} x{dst()}, x{src()}, x{src()}']
        if k < 0.65: return [f'{r.choice(IT)} x{dst()}, x{src()}, {imm12()}']
        if k < 0.72: return [f'{r.choice(SH)} x{dst()}, x{src()}, {r.randint(0, 31)}']
        if k < 0.78: return [f'lui x{dst()}, {r.getrandbits(20)}']
        if k < 0.82: return [f'auipc x{dst()}, {r.getrandbits(20)}']
        if a.subword and k < 0.92: return sub_mem(True)
        if a.subword: return sub_mem(False)
        if k < 0.92:
            if r.random() < 0.15:      # address produced by the instruction just before
                t = r.randint(1, 30)
                return [f'addi x{t}, x31, {off()}', f'lw x{dst()}, 0(x{t})']
            return [f'lw x{dst()}, {off()}(x31)']
        if r.random() < 0.15:
            t = r.randint(1, 30)
            return [f'addi x{t}, x31, {off()}', f'sw x{src()}, 0(x{t})']
        return [f'sw x{src()}, {off()}(x31)']

    out.append('addi x31, x0, 256')
    for x in pool:
        out.append(f'lui x{x}, {r.getrandbits(20)}')
        out.append(f'addi x{x}, x{x}, {imm12()}')

    count = 0
    while count < a.len:
        k = r.random()
        if k < 0.80:
            out += simple(); count += 1
        else:
            nlab[0] += 1; lab = f'L{nlab[0]}'
            if k < 0.93:
                out.append(f'{r.choice(BR)} x{src()}, x{src()}, {lab}')
                skip = r.randint(1, 3)
            else:
                out.append(f'jal x{dst()}, {lab}')
                skip = r.randint(1, 2)
            for _ in range(skip): out += simple()
            out.append(f'{lab}:')
            count += skip + 1

    for x in range(1, 31):
        out.append(f'sw x{x}, {512 + 4*x}(x0)')
    print('\n'.join(out))

if __name__ == '__main__':
    main()
