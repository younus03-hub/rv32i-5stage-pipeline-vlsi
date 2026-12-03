#!/usr/bin/env python3
"""Reference model for the supported RV32I subset (separate imem/dmem, 256 words each).
usage: rv32i_ref.py prog.hex                 print every dmem word the program stored to
       rv32i_ref.py prog.hex --emit          same, in .exp format
       rv32i_ref.py prog.hex --exp file.exp  compare against a (hand-derived) .exp file"""
import sys
M = 0xffffffff
def sx(v, b): return v - (1 << b) if v & (1 << (b-1)) else v
def s32(v): return sx(v & M, 32)

def run(words, words_mem=256, max_steps=100000):
    regs, dmem, written, pc, steps = [0]*32, [0]*words_mem, [], 0, 0
    while pc < 4*len(words):
        steps += 1
        if steps > max_steps: sys.exit('model: step limit (loop?)')
        i = words[pc >> 2]
        op, rd, f3 = i & 0x7f, (i>>7)&31, (i>>12)&7
        rs1, rs2, f7 = (i>>15)&31, (i>>20)&31, i>>25
        a, b = regs[rs1], regs[rs2]
        imm_i = sx(i>>20, 12)
        imm_s = sx(((i>>25)<<5)|((i>>7)&31), 12)
        imm_b = sx((((i>>31)&1)<<12)|(((i>>7)&1)<<11)|(((i>>25)&0x3f)<<5)|(((i>>8)&0xf)<<1), 13)
        imm_j = sx((((i>>31)&1)<<20)|(((i>>12)&0xff)<<12)|(((i>>20)&1)<<11)|(((i>>21)&0x3ff)<<1), 21)
        npc, res = pc + 4, None
        def alu(x, y, f3, sub_sra):
            if f3 == 0: return (x - y) if sub_sra else (x + y)
            if f3 == 1: return x << (y & 31)
            if f3 == 2: return int(s32(x) < s32(y))
            if f3 == 3: return int((x & M) < (y & M))
            if f3 == 4: return x ^ y
            if f3 == 5: return (s32(x) >> (y & 31)) if sub_sra else ((x & M) >> (y & 31))
            if f3 == 6: return x | y
            return x & y
        if op == 0x33: res = alu(a, b, f3, bool(f7 & 0x20))
        elif op == 0x13: res = alu(a, imm_i & M, f3, bool(f7 & 0x20) and f3 == 5)
        elif op == 0x37: res = i & 0xfffff000
        elif op == 0x17: res = pc + (i & 0xfffff000)
        elif op == 0x03:
            ad = (a + imm_i) & M
            size = {0: 1, 1: 2, 2: 4, 4: 1, 5: 2}.get(f3)
            assert size and ad % size == 0 and ad >> 2 < words_mem, f'bad load @pc={pc:#x}'
            raw = (dmem[ad >> 2] >> ((ad & 3) * 8)) & ((1 << (8 * size)) - 1)
            res = sx(raw, 8 * size) if f3 in (0, 1) else raw
        elif op == 0x23:
            ad = (a + imm_s) & M
            size = {0: 1, 1: 2, 2: 4}.get(f3)
            assert size and ad % size == 0 and ad >> 2 < words_mem, f'bad store @pc={pc:#x}'
            mask = ((1 << (8 * size)) - 1) << ((ad & 3) * 8)
            dmem[ad >> 2] = (dmem[ad >> 2] & ~mask & M) | ((b << ((ad & 3) * 8)) & mask)
            if ad >> 2 not in written: written.append(ad >> 2)
        elif op == 0x63:
            t = {0: a == b, 1: a != b, 4: s32(a) < s32(b), 5: s32(a) >= s32(b),
                 6: a < b, 7: a >= b}[f3]
            if t: npc = pc + imm_b
        elif op == 0x6f: res, npc = pc + 4, pc + imm_j
        elif op == 0x67: res, npc = pc + 4, (a + imm_i) & M & ~1
        else: sys.exit(f'model: unsupported opcode {op:#x} @pc={pc:#x}')
        if res is not None and rd != 0: regs[rd] = res & M
        pc = npc & M
    return regs, dmem, sorted(written)

if __name__ == '__main__':
    words = [int(l, 16) for l in open(sys.argv[1]) if l.strip()]
    regs, dmem, written = run(words)
    if '--exp' in sys.argv:
        exp = [l.split() for l in open(sys.argv[sys.argv.index('--exp')+1]) if l.strip()]
        bad = 0
        for idx, val in exp:
            if dmem[int(idx)] != int(val, 16):
                print(f'MODEL MISMATCH dmem[{idx}]: exp {val}, model {dmem[int(idx)]:08x}'); bad += 1
        print('MODEL OK' if not bad else 'MODEL DISAGREES'); sys.exit(1 if bad else 0)
    for w in written:
        print(f'{w} {dmem[w]:08x}' if '--emit' in sys.argv else f'dmem[{w}] = {dmem[w]:08x}')
