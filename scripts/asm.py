#!/usr/bin/env python3
"""Tiny RV32I assembler (subset used by this project).
usage: asm.py prog.s > prog.hex      (one 32-bit hex word per line)
Supports labels, '#' comments, nop, .word, and: add sub sll slt sltu xor srl sra or and
addi slti sltiu xori ori andi slli srli srai lw sw beq bne blt bge bltu bgeu jal jalr lui auipc"""
import re, sys

RT = {'add':(0x00,0),'sub':(0x20,0),'sll':(0,1),'slt':(0,2),'sltu':(0,3),
      'xor':(0,4),'srl':(0,5),'sra':(0x20,5),'or':(0,6),'and':(0,7)}
IT = {'addi':0,'slti':2,'sltiu':3,'xori':4,'ori':6,'andi':7}
SH = {'slli':(0x00,1),'srli':(0x00,5),'srai':(0x20,5)}
BR = {'beq':0,'bne':1,'blt':4,'bge':5,'bltu':6,'bgeu':7}
LD = {'lb':0,'lh':1,'lw':2,'lbu':4,'lhu':5}
ST = {'sb':0,'sh':1,'sw':2}

def reg(s):
    s = s.strip().lower()
    if s == 'zero': return 0
    m = re.fullmatch(r'x(\d+)', s)
    if not m or int(m.group(1)) > 31: raise ValueError('bad register: ' + s)
    return int(m.group(1))

def num(s): return int(s.strip(), 0)

def chk(v, bits, signed, what):
    lo, hi = (-(1 << (bits-1)), (1 << (bits-1)) - 1) if signed else (0, (1 << bits) - 1)
    if not lo <= v <= hi: raise ValueError(f'{what} {v} out of range')
    return v

def enc_r(f7,rs2,rs1,f3,rd,op): return (f7<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def enc_i(imm,rs1,f3,rd,op): return ((imm&0xfff)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def enc_s(imm,rs2,rs1,f3,op):
    imm &= 0xfff
    return ((imm>>5)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|((imm&0x1f)<<7)|op
def enc_b(imm,rs2,rs1,f3,op):
    imm &= 0x1fff
    return (((imm>>12)&1)<<31)|(((imm>>5)&0x3f)<<25)|(rs2<<20)|(rs1<<15)|(f3<<12)|(((imm>>1)&0xf)<<8)|(((imm>>11)&1)<<7)|op
def enc_u(imm,rd,op): return ((imm&0xfffff)<<12)|(rd<<7)|op
def enc_j(imm,rd,op):
    imm &= 0x1fffff
    return (((imm>>20)&1)<<31)|(((imm>>1)&0x3ff)<<21)|(((imm>>11)&1)<<20)|(((imm>>12)&0xff)<<12)|(rd<<7)|op

def assemble(text):
    lines, labels = [], {}
    for raw in text.splitlines():
        line = raw.split('#')[0].split('//')[0].strip()
        while True:
            m = re.match(r'^([A-Za-z_]\w*)\s*:\s*(.*)$', line)
            if not m: break
            labels[m.group(1)] = len(lines)
            line = m.group(2).strip()
        if line: lines.append(line)
    out = []
    for idx, line in enumerate(lines):
        pc = idx * 4
        parts = line.replace(',', ' ').split()
        mn, a = parts[0].lower(), parts[1:]
        def target(t):
            if t in labels: return labels[t]*4 - pc
            return num(t)
        try:
            if mn == 'nop': w = enc_i(0,0,0,0,0x13)
            elif mn == '.word': w = num(a[0]) & 0xffffffff
            elif mn in RT: w = enc_r(RT[mn][0],reg(a[2]),reg(a[1]),RT[mn][1],reg(a[0]),0x33)
            elif mn in IT: w = enc_i(chk(num(a[2]),12,True,'imm'),reg(a[1]),IT[mn],reg(a[0]),0x13)
            elif mn in SH: w = enc_i((SH[mn][0]<<5)|chk(num(a[2]),5,False,'shamt'),reg(a[1]),SH[mn][1],reg(a[0]),0x13)
            elif mn in LD or mn in ST:
                m = re.fullmatch(r'(-?\w+)\((\w+)\)', a[1])
                imm, base = chk(num(m.group(1)),12,True,'offset'), reg(m.group(2))
                w = enc_i(imm,base,LD[mn],reg(a[0]),0x03) if mn in LD else enc_s(imm,reg(a[0]),base,ST[mn],0x23)
            elif mn in BR: w = enc_b(chk(target(a[2]),13,True,'branch offset'),reg(a[1]),reg(a[0]),BR[mn],0x63)
            elif mn == 'jal': w = enc_j(chk(target(a[1]),21,True,'jal offset'),reg(a[0]),0x6f)
            elif mn == 'jalr':
                m = re.fullmatch(r'(-?\w+)\((\w+)\)', a[1])
                w = enc_i(chk(num(m.group(1)),12,True,'offset'),reg(m.group(2)),0,reg(a[0]),0x67)
            elif mn in ('lui','auipc'): w = enc_u(chk(num(a[1]),20,False,'imm20'),reg(a[0]),0x37 if mn=='lui' else 0x17)
            else: raise ValueError('unsupported mnemonic ' + mn)
        except Exception as e:
            sys.exit(f'asm error on "{line}": {e}')
        out.append(w & 0xffffffff)
    return out

if __name__ == '__main__':
    for w in assemble(open(sys.argv[1]).read()): print(f'{w:08x}')
