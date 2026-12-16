#!/usr/bin/env python3
"""asm.py - tiny MIPS assembler + MULTICYCLE golden model (instruction-set simulator).
   usage:  python3 asm.py prog.asm [outdir]
   outputs (in outdir, default .):
     memfile.dat      machine code, one hex word per line (loaded into the unified memory)
     cpu_expected.tv  one line per executed instruction: pc_kind_addr_data_cycles
                      kind 1 = register write, 2 = memory write, 0 = none
     cpu_regs.tv      final value of the 32 registers
     cpu_mem.tv       final value of every memory word written by sw: addr_data
     cpu_cycles.txt   one line per clock cycle: cycle state pc
   the program stops when the PC leaves the program or at 'halt: j halt'."""
import sys, re, os
R = {"add": 0x20, "sub": 0x22, "and": 0x24, "or": 0x25, "slt": 0x2A}
OP = {"lw": 0x23, "sw": 0x2B, "beq": 0x04, "addi": 0x08, "j": 0x02}
STATES = {"lw": [0, 1, 2, 3, 4], "sw": [0, 1, 2, 5], "beq": [0, 1, 8], "j": [0, 1, 11],
          "addi": [0, 1, 9, 10], "r": [0, 1, 6, 7]}               # FSM path = cycle count
reg = lambda s: int(s.strip().lstrip("$"))
M32 = 0xFFFFFFFF
s32 = lambda x: x - (1 << 32) if x & 0x80000000 else x

def assemble(path):
    lines, labels = [], {}
    for ln in open(path):
        ln = ln.split("#")[0].strip()
        if not ln: continue
        m = re.match(r"(\w+):\s*(.*)", ln)
        if m: labels[m.group(1)] = 4 * len(lines); ln = m.group(2)
        if ln: lines.append(ln)
    def enc(pc, ln):
        mn, rest = (ln.split(None, 1) + [""])[:2]
        a = [x.strip() for x in rest.split(",")]
        if mn == ".word": return int(a[0], 0) & M32
        if mn in R:  return (reg(a[1]) << 21) | (reg(a[2]) << 16) | (reg(a[0]) << 11) | R[mn]
        val = lambda t: labels[t] if t in labels else int(t, 0)
        if mn == "addi": return (8 << 26) | (reg(a[1]) << 21) | (reg(a[0]) << 16) | (val(a[2]) & 0xFFFF)
        if mn in ("lw", "sw"):
            off, base = re.match(r"(-?\w+)\((\$\d+)\)", a[1]).groups()
            return (OP[mn] << 26) | (reg(base) << 21) | (reg(a[0]) << 16) | (val(off) & 0xFFFF)
        if mn == "beq":
            return (4 << 26) | (reg(a[0]) << 21) | (reg(a[1]) << 16) | (((labels[a[2]] - pc - 4) >> 2) & 0xFFFF)
        if mn == "j": return (2 << 26) | (labels[a[0]] >> 2)
        raise ValueError("unknown instruction: " + ln)
    return [enc(4 * i, l) for i, l in enumerate(lines)], lines

def simulate(code, lines, max_instr=10000):
    """golden model: returns trace lines, cycle list, registers, written memory"""
    rf, mem = [0] * 32, {4 * i: w for i, w in enumerate(code)}     # ONE memory: code + data
    pc, tv, cyc, n, written = 0, [], [], 0, {}
    known = {0}                                                      # registers written so far
    while pc // 4 < len(code) and len(tv) < max_instr:
        w = mem[pc]                                    # fetch from the SAME memory as the data
        op, rs, rt, rd = w >> 26, (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31
        imm = s32((w & 0xFFFF) | (0xFFFF0000 if w & 0x8000 else 0))
        kind, addr, data, npc = 0, 0, 0, pc + 4
        reads = [rs, rt] if op in (0, 4, 0x2B) else [rs] if op in (8, 0x23) else []
        for r in reads:                                              # RTL registers have no reset
            if r not in known: raise ValueError(f"pc {pc:#x}: reads ${r} before it is written (x in RTL)")
        if op == 0:
            x, y = rf[rs], rf[rt]
            f = {0x20: x + y, 0x22: x - y, 0x24: x & y, 0x25: x | y, 0x2A: int(s32(x) < s32(y))}
            if w & 63 not in f: raise ValueError(f"illegal funct {w & 63:#x} at pc {pc:#x}")
            v = f[w & 63]
            kind, addr, data = 1, rd, v & M32; path = "r"
        elif op == 8:  kind, addr, data, path = 1, rt, (rf[rs] + imm) & M32, "addi"
        elif op == 0x23:
            a = (rf[rs] + imm) & M32
            if a not in mem: raise ValueError(f"lw from uninitialised address {a:#x} at pc {pc:#x}")
            kind, addr, data, path = 1, rt, mem[a], "lw"
        elif op == 0x2B:
            kind, addr, data, path = 2, (rf[rs] + imm) & M32, rf[rt], "sw"
            mem[addr] = data; written[addr] = data
        elif op == 4:  npc, path = ((pc + 4 + 4 * imm) if rf[rs] == rf[rt] else pc + 4), "beq"
        elif op == 2:
            npc, path = ((pc + 4) & 0xF0000000) | ((w & 0x3FFFFFF) << 2), "j"
            if npc == pc: break                                      # 'halt: j halt'
        else: raise ValueError(f"illegal opcode at pc {pc:#x}")
        if kind == 1 and addr: rf[addr] = data; known.add(addr)
        for st in STATES[path]: cyc.append((n, st, pc)); n += 1
        tv.append(f"{pc:08x}_{kind}_{addr & 0xFF:02x}_{data:08x}_{len(STATES[path])}")
        pc = npc
    return tv, cyc, rf, written

if __name__ == "__main__":
    out = sys.argv[2] if len(sys.argv) > 2 else "."
    os.makedirs(out, exist_ok=True)
    code, lines = assemble(sys.argv[1])
    try:
        tv, cyc, rf, written = simulate(code, lines)
    except ValueError as e:
        sys.exit(f"golden model ERROR: {e}")
    W = lambda f, s: open(os.path.join(out, f), "w").write(s)
    W("memfile.dat", "".join(f"{w:08x}\n" for w in code))
    W("cpu_expected.tv", "// pc_kind_addr_data_cycles\n" + "\n".join(tv) + "\n")
    W("cpu_regs.tv", "".join(f"{v:08x}\n" for v in rf))
    W("cpu_mem.tv", "// addr_data\n" + "".join(f"{a:08x}_{d:08x}\n" for a, d in sorted(written.items())))
    W("cpu_cycles.txt", "".join(f"{c} S{s} {p:08x}\n" for c, s, p in cyc))
    print(f"{len(code)} words, {len(tv)} instructions executed, {len(cyc)} cycles, CPI = {len(cyc)/max(len(tv),1):.3f}")
