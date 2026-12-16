# MIPS32-MultiCycle-FPGA — 32-Bit Multi-Cycle MIPS Processor on Cyclone IV E

[![RTL Simulation CI](https://github.com/khoanguyen8386/MIPS32-MultiCycle-FPGA/actions/workflows/ci-sim.yml/badge.svg)](https://github.com/khoanguyen8386/MIPS32-MultiCycle-FPGA/actions/workflows/ci-sim.yml)
![Verilog-2005](https://img.shields.io/badge/HDL-Verilog--2005-0F172A?style=flat-square)
![Target FPGA](https://img.shields.io/badge/FPGA-Terasic%20DE2--115%20(EP4CE115F29C7)-1D4ED8?style=flat-square)
![Fmax](https://img.shields.io/badge/Fmax-237.53%20MHz%20(Slow%2085C)-10B981?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-64748B?style=flat-square)

A synthesisable **32-bit Multi-Cycle MIPS32 processor** implemented in **Verilog-2005** and verified from unit-level building blocks up to **15-state Moore FSM control (`bne` + `ori` ISA extensions)**, **state-coverage & mutation testing**, and **Intel Quartus Prime 20.1 Place-and-Route** on the **Terasic DE2-115 (`EP4CE115F29C7`)** FPGA.

---

## Key Engineering Highlights

* **Resource-Sharing Multi-Cycle Architecture:** Reuses a single unified instruction/data memory (`src/mem.v`) and one shared 32-bit ALU across 3–5 clock cycles per instruction via non-architectural pipeline/state registers (`IR`, `MDR`, `A`, `B`, `ALUOut`).
* **12-State → 15-State Moore Control FSM (`exp12/`):** Extended the baseline 12-state FSM (`S0..S11`) to 15 states (`S0..S14`) supporting **`bne`** (`PCSrc = (Branch & Zero) | (Bne & ~Zero)`) and **`ori`** (zero-extended immediate via `immext_exp12.v`) at only **`+14 LEs` (`+0.28%`)** and **`0` extra Flip-Flops**.
* **Automated Verification & Mutation Testing (`24/24` Logs PASS):** Verified against a Python golden assembler (`prog/asm.py`), achieving **100% FSM state/transition coverage** (`12/12` base, `15/15` extended) and catching **4/4 injected control/datapath faults**.
* **DE2-115 Hardware Debug Wrapper (`fpga/top_de2_115.v`):** Includes debounced single-step (`KEY[1]`), reset (`KEY[0]`), ~1.5 Hz auto-run (`SW[9]`), 8-way 32-bit inspection mux on `HEX7..HEX0`, and live FSM state LEDs (`LEDR[3:0]`).

---

## Microarchitecture & 15-State Moore FSM

```mermaid
stateDiagram-v2
    [*] --> S0_FETCH
    S0_FETCH --> S1_DECODE
    S1_DECODE --> S2_MEMADR : lw / sw
    S2_MEMADR --> S3_MEMRD : lw
    S3_MEMRD --> S4_MEMWB
    S4_MEMWB --> S0_FETCH
    S2_MEMADR --> S5_MEMWR : sw
    S5_MEMWR --> S0_FETCH
    S1_DECODE --> S6_RTYPEEX : R-type
    S6_RTYPEEX --> S7_RTYPEWB
    S7_RTYPEWB --> S0_FETCH
    S1_DECODE --> S8_BEQEX : beq
    S8_BEQEX --> S0_FETCH
    S1_DECODE --> S9_ADDIEX : addi
    S9_ADDIEX --> S10_ADDIWB
    S10_ADDIWB --> S0_FETCH
    S1_DECODE --> S11_JEX : j
    S11_JEX --> S0_FETCH
    S1_DECODE --> S12_BNEEX : bne (exp12)
    S12_BNEEX --> S0_FETCH
    S1_DECODE --> S13_ORIEX : ori (exp12)
    S13_ORIEX --> S14_ORIWB
    S14_ORIWB --> S0_FETCH
```

---

## Verification, Coverage & Mutation Testing

| Category | Testbench / Benchmark | Measured Verification Result |
| :--- | :--- | :--- |
| **Unit Building Blocks** | `tb_mux2/3/4` (up to `262,144` tests), `tb_signext_sl2` (`65,536` tests), `tb_alu`, `tb_regfile`, `tb_mem`, `tb_lab_demos` | **0 errors → PASS** |
| **Incremental Datapath** | `tb_dp_fetch`, `tb_dp_rtype` (`32` cyc), `tb_dp_mem` (`34` cyc), `tb_dp_full` | **0 errors → PASS** |
| **FSM & Full Base CPU** | `tb_maindec`, `tb_controller`, `tb_top`, `tb_top_cov`, `tb_top_manual` | **`16` inst / `62` cycles (`CPI = 3.875`)** • **`12/12` states & `17/17` transitions** → **PASS** |
| **FPGA Board Wrapper** | `tb_cpu_board` (STEP & RUN modes) | `Mem[84] = 7`, `cycles = 0x3E (62)`, `done = 1` → **PASS** |
| **15-State Extension (`exp12/`)** | `exp12/tb_exp12.v` (`memfile.dat` + `exp12_prog.dat`) | Base regression `62` cyc • Extended: `Mem[80]=6`, `Mem[84]=7` (`72` cyc), `Mem[88]=0x0000FFFF` • **`15/15` states** → **PASS** |

### Fault-Injection / Mutation Matrix (`4/4` Injected Defects Caught)
| Mutant ID | Injected RTL Defect | Caught By | Observed Failure Signature |
| :---: | :--- | :--- | :--- |
| **Base `bug1`** | `BEQEX` drives `PCSrc = 00` instead of `01` | `tb_top_bug1` | Mismatch at `instr 9` (`pc = 0x00` vs `0x28`), `$7 = 0x03` vs `0x07` |
| **Ex12 `BUG1`** | `BNEEX` drives `PCSrc = 00` instead of `01` | `tb_exp12` | `Mem[80] = 0x00000000`, `Mem[84] = 0x00000000` |
| **Ex12 `BUG2`** | Inverted branch polarity `bne & zero` instead of `bne & ~zero` | `tb_exp12` | `Mem[80] = 0x00000063`, `Mem[84] = 0x00000063` (early exit) |
| **Ex12 `BUG3`** | Missing `zeroext = 1` in `ORIEX` | `tb_exp12` | `Mem[88] = 0xFFFFFFFF` (sign-extended instead of `0x0000FFFF`) |

---

## Quartus Prime 20.1 Synthesis & Timing (Terasic DE2-115 — `EP4CE115F29C7`)

Project: [`quartus/lab6.qpf`](quartus/lab6.qpf) (revisions: `lab6_de2_115` and `lab6_exp12`, constraints: [`fpga/de2_115.sdc`](fpga/de2_115.sdc))

| Quartus Prime 20.1 Metric | Base 12-State (`lab6_de2_115`) | Extended 15-State (`lab6_exp12`) | Delta |
| :--- | :---: | :---: | :---: |
| **Total Logic Elements** | `4,932 / 114,480 (4%)` | `4,946 / 114,480 (4%)` | **`+14 LEs (+0.28%)`** |
| **Dedicated Logic Registers** | `3,521 / 114,480 (3%)` | `3,521 / 114,480 (3%)` | **`+0 FFs`** |
| **Memory Bits (M9K)** | `2,048 / 3,981,312 (< 1%)` | `2,048 / 3,981,312 (< 1%)` | `0` |
| **I/O Pins** | `95 / 529 (18%)` | `95 / 529 (18%)` | `0` |
| **Setup Slack (Slow 85°C, `clk50`)** | `+15.790 ns` (`TNS = 0.000`) | `+15.783 ns` (`TNS = 0.000`) | PASS |
| **Fmax (`clk50`, Slow 85°C / 0°C)** | **`237.53 MHz` / `268.60 MHz`** | **`237.14 MHz` / `268.10 MHz`** | PASS |

### Quartus Prime Synthesis & Implementation Evidence
![Quartus Flow Summary](assets/flow_summary_de2_115.png)
*Figure 1: Quartus Prime 20.1 Flow Summary (`4,932 LEs`, `3,521 registers`, `2,048 memory bits`, `95 pins`).*

![Fmax Summary](assets/fmax_237mhz.png)
*Figure 2: Timing Analyzer Slow 1200mV 85°C Fmax Summary (`237.53 MHz` on `clk50`).*

![RTL Viewer](assets/rtl_viewer_de2_115.png)
*Figure 3: Top-level RTL Viewer (`top_de2_115` → `cpu_board`, 8× `hex7seg` decoders, `LEDR[17:0]`).*

![Pin Planner](assets/pin_planner_de2_115.png)
*Figure 4: Cyclone IV E `EP4CE115F29C7` Pin Planner (`CLOCK_50 = PIN_Y2`, `HEX0..7`, `SW`, `KEY`, `LEDR`).*

> **Hardware Verification Status:** RTL simulation (`24/24` logs) and Quartus Prime 20.1 bitstreams verified. *Physical DE2-115 board demonstration photos will be added to `assets/` in the next hardware session.*

---

## Repository Structure

```text
MIPS32-MultiCycle-FPGA/
├── .github/workflows/ci-sim.yml   # Automated Icarus Verilog CI (Base + exp12)
├── src/                           # 19 Base Multi-Cycle MIPS RTL modules
├── exp12/                         # 15-State FSM extension (bne + ori) + mutation TB
├── fpga/                          # DE2-115 / DE10-Lite / Basys 3 board wrappers & SDC
├── quartus/                       # Quartus Prime 20.1 project (lab6.qpf + QSF revisions)
├── prog/                          # Python assembler (asm.py) + golden traces
├── tb/                            # 22 unit, datapath, FSM, and board testbenches
├── assets/                        # Quartus synthesis screenshots (& upcoming kit photos)
└── run_lab.sh                     # Linux/Git Bash simulation runner
```

---

## How to Reproduce

```bash
# 1. Run all 23 Base Multi-Cycle testbenches (Icarus Verilog)
sh run_lab.sh all

# 2. Run 15-State FSM Extension & Mutation Suite
cd exp12
iverilog -g2005 -o tb_exp12.vvp ../src/alu.v ../src/flopenr.v ../src/flopr.v ../src/mux2.v ../src/mux3.v ../src/mux4.v ../src/sl2.v ../fpga/mem_dbg.v ../fpga/regfile_dbg.v aludec_exp12.v immext_exp12.v maindec_exp12.v datapath_dbg_exp12.v mips_dbg_exp12.v tb_exp12.v
vvp -n tb_exp12.vvp

# 3. Synthesize for Terasic DE2-115
# Open quartus/lab6.qpf in Quartus Prime 20.1 (revisions: lab6_de2_115 or lab6_exp12)
```

---

## Future Roadmap

* [ ] Add physical Terasic DE2-115 board demonstration photos/GIFs to `assets/`.
* [ ] Extend ISA with `slt`, `andi`, `lui`, and `jal` states in the Moore FSM.
* [ ] Add UART / 16×2 LCD live instruction-trace monitor peripheral.

---

## Author

* **Lương Khúc Khoa Nguyên** (`ITITIU24039`) — School of Computer Science & Engineering, International University (VNU-HCM)
