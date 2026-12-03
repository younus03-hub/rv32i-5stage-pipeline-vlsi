#!/usr/bin/env python3
"""Adds LB/LH/LBU/LHU/SB/SH support to the assembler, reference model, random generator
and the two runner scripts. Each edit must match exactly once, otherwise nothing is written."""
import re, sys

def patch(path, edits):
    s = open(path).read()
    for pat, rep, flags in edits:
        s, n = re.subn(pat, lambda m, r=rep: r, s, count=0, flags=flags)
        if n != 1:
            sys.exit(f'{path}: pattern matched {n} times (expected 1): {pat[:60]!r}')
    open(path, 'w').write(s)
    print('patched', path)

# --- assembler ---
patch('scripts/asm.py', [
 (r"BR = \{'beq':0,'bne':1,'blt':4,'bge':5,'bltu':6,'bgeu':7\}\n",
  "BR = {'beq':0,'bne':1,'blt':4,'bge':5,'bltu':6,'bgeu':7}\n"
  "LD = {'lb':0,'lh':1,'lw':2,'lbu':4,'lhu':5}\nST = {'sb':0,'sh':1,'sw':2}\n", 0),
 (r"elif mn in \('lw','sw'\):", "elif mn in LD or mn in ST:", 0),
 (r"w = enc_i\(imm,base,2,reg\(a\[0\]\),0x03\) if mn=='lw' else enc_s\(imm,reg\(a\[0\]\),base,2,0x23\)",
  "w = enc_i(imm,base,LD[mn],reg(a[0]),0x03) if mn in LD else enc_s(imm,reg(a[0]),base,ST[mn],0x23)", 0),
])

# --- reference model ---
NEW_MEM = '''elif op == 0x03:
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
        '''
patch('scripts/rv32i_ref.py', [
 (r"elif op == 0x03:.*?(?=elif op == 0x63:)", NEW_MEM, re.S),
])

# --- random generator: new --subword flag; default behaviour (and old seeds) unchanged ---
patch('scripts/gen_random.py', [
 (r"    ap.add_argument\('--len', type=int, default=60\)\n",
  "    ap.add_argument('--len', type=int, default=60)\n"
  "    ap.add_argument('--subword', action='store_true', help='also use lb/lh/lbu/lhu/sb/sh')\n", 0),
 (r"    def simple\(\):\n        k = r.random\(\)\n",
  "    def sub_mem(is_load):\n"
  "        if is_load: op = r.choice(['lw','lw','lh','lhu','lb','lbu'])\n"
  "        else: op = r.choice(['sw','sw','sh','sb'])\n"
  "        size = 4 if op[1] == 'w' else (2 if op[1] == 'h' else 1)\n"
  "        o = r.randrange(0, 128, size)\n"
  "        if r.random() < 0.15:\n"
  "            t = r.randint(1, 30)\n"
  "            first = f'addi x{t}, x31, {o}'\n"
  "            return [first, f'{op} x{dst() if is_load else src()}, 0(x{t})']\n"
  "        return [f'{op} x{dst() if is_load else src()}, {o}(x31)']\n\n"
  "    def simple():\n        k = r.random()\n", 0),
 (r"        if k < 0\.92:\n            if r\.random\(\) < 0\.15:",
  "        if a.subword and k < 0.92: return sub_mem(True)\n"
  "        if a.subword: return sub_mem(False)\n"
  "        if k < 0.92:\n            if r.random() < 0.15:", 0),
])

# --- runners ---
patch('scripts/run_directed.sh', [(r"for f in sim/hz_\*\.hex; do", "for f in sim/hz_*.hex sim/isa_*.hex; do", 0)])
patch('scripts/run_random.sh', [
 (r'gen_random\.py --seed "\$seed" --len "\$LEN" >', 'gen_random.py --seed "$seed" --len "$LEN" $GENFLAGS >', 0),
 (r"# usage: scripts/run_random\.sh \[first_seed=1\] \[last_seed=200\] \[len=60\]",
  "# usage: [GENFLAGS=--subword] scripts/run_random.sh [first_seed=1] [last_seed=200] [len=60]", 0),
])
