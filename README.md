[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
![CI](https://github.com/OlegPetryshyn/riscV_CPU/actions/workflows/ci.yml/badge.svg)
# RISC-V CPU
 
This project implements a **single-cycle** CPU based on the RISC-V **RV32I** architecture.
 
> **Status:** v1.0.0 released; development is on hold. The RISCOF compliance run (riscv-arch-test) is in progress and has not been completed yet.
 
## Key Features
 
- **ISA**: RV32I base integer instruction set, 37 of 40 instructions (FENCE, ECALL and EBREAK are not implemented)
- **Microarchitecture**: single-cycle Harvard, with separate instruction and data memories
- **HDL**: SystemVerilog
- **Verification**: **cocotb** testbench on **Verilator**, waveforms viewable in **GTKWave**, plus **RISCOF** setup for architectural compliance testing (in progress)
- **Clock frequency** in the simulation: 50 MHz (20 ns period)
 
## Microarchitecture
 
The following image shows the complete datapath of the single-cycle CPU.
 
The CPU uses a Harvard architecture (instead of a Von Neumann one). This choice is necessary for a single-cycle implementation: the instruction and its data must be accessed within a single clock cycle.
 
<p align="center">
  <img src="docs/Datapath Single cycle.svg" alt="RISC-V RV32I Single-Cycle Datapath" width="850"/>
</p>
 
## Repository structure
 
The files of the repository are divided into:
 
- rtl/: SystemVerilog source files
- tb/: testbench
- verification/riscof/: RISCOF configuration and plugins for riscv-arch-test
- docs/: datapath diagram and waveform screenshots
 
## RTL
 
The hardware description language used is **SystemVerilog**, chosen for its ease of use and industry recognition.
 
The code structure starts from the top level rv32I_top, which instantiates the core (rv32I_core) and the memories. The core is the heart of the project: it contains instances of all the logic described below.
 
- ALU: the arithmetic logic unit
- control_unit: receives the instruction from the instruction_memory and outputs the necessary control signals
- immediate_generator: extracts the immediate from the instruction; the position of the immediate bits depends on the instruction type
- program_counter: pointer to the next instruction, with branch support
- register_file: the registers used for temporary data manipulation
- rv32I_core: instantiates all the other components and connects the logic together
 
The memory is divided into:
 
- instruction_memory: contains the instructions from which the control unit generates the control signals
- data_memory: contains the operands used by the instructions
 
All the common definitions used across different instances are in the ISA package (isa_pkg.sv).
 
### Supported instructions
 
This project implements the base RV32I integer instruction set, excluding FENCE, ECALL and EBREAK. The supported instructions defined in the ISA package are:
 
- R-type: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
- I-type (immediate): ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI
- I-type (load): LB, LH, LW, LBU, LHU
- S-type (store): SB, SH, SW
- B-type (branches): BEQ, BNE, BLT, BGE, BLTU, BGEU
- J-type (unconditional jumps): JAL
- I-type (indirect jumps): JALR
- U-type: LUI, AUIPC
 
## Testbench
 
The CPU is tested using cocotb (Python). The script simulates a clock source and checks the results produced by the RTL logic, which executes a hex program derived from the assembly test program.
 
The files in the testbench folder (tb/) are:
 
- makefile: contains the information needed to run the simulation, including references to:
  - the program used for the simulation
  - the tool used for trace visualisation
  - all the RTL files to be tested
  - the cocotb Python script
  - the RTL top level
- test_top.py: the Python script that generates the clock and compares the CPU output with the expected results
- test_riscof.py: the Python script dedicated to running RISCOF architectural tests
- test_program.s: the test program, written in RISC-V assembly
- program.hex: the test program converted to hexadecimal
- test_results: the results of the test run
 
## Running the simulation
 
### Requirements
 
- Linux (tested on Ubuntu) with Python 3.12
- [Verilator](https://www.veripool.org/verilator/)
- [cocotb](https://www.cocotb.org/)
- [GTKWave](https://gtkwave.sourceforge.net/) (optional, to view waveforms)
 
 
### Quick start
 
```bash
git clone https://github.com/olegpetryshyn/riscV_CPU.git
cd riscV_CPU
 
python3 -m venv .venv
source .venv/bin/activate
pip install cocotb
 
cd tb
make
```
 
make compiles the RTL (rtl/package/isa_pkg.sv, rtl/core/*.sv, and rtl/top_level/*.sv) with Verilator, using rv32I_top as top module, and runs the cocotb testbench test_top.py.
 
At the end, cocotb prints a summary table: a passing run shows **PASS** for every test and **FAIL=0**.
 
### Viewing the waveform
 
Open the waveform file generated in tb/ with GTKWave:
 
```bash
gtkwave <waveform file>
```
 
### Cleaning up
 
```bash
make clean
```
 
## Simulation results
 
### Baseline single-cycle execution trace
 
Simulation waveform generated with Verilator and cocotb, showing the execution of the test program:
 
![Baseline Single-Cycle Waveform](docs/GTKWAVE_traces.jpg)
 
- **Clock frequency:** 50 MHz (20 ns cycle time)
- **Memory transactions highlighted:**
  - 200 ns – 220 ns (SW): data memory write (dmem_we = 1) to address 0x00001008 with data 0x00000005
  - 220 ns – 240 ns (LW): single-cycle memory load (mem_to_reg = 1) returning 0x00000005 on dmem_rdata, with register write-back (reg_write = 1)
 
## Possible future work
 
- Complete and pass the **riscv-arch-test** suite via RISCOF (in progress; tests for the three unimplemented instructions are excluded)
- Add a memory handshake (valid/ready) with stall support
- FPGA implementation
- Synthesis results (area, frequency, power) with an open-source flow

## Resources
Hera are listed all the resources used for this project.

### RISC-V Architecture & Design
- [RISC-V Unprivileged ISA Specification](https://riscv.org/technical/specifications/) — official RV32I instruction set reference
- [MIT 6.004 Computation Structures (MIT OpenCourseWare)](https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/) — foundational course on digital systems, instruction set design, and CPU architecture

### Verification & Tools
- [Verilator](https://www.veripool.org/verilator/) — open-source SystemVerilog simulator
- [cocotb — First Steps](https://docs.cocotb.org/en/stable/first_steps.html) — official getting-started guide for Python-based coroutine testbenches
- [GTKWave](https://gtkwave.sourceforge.net/) — waveform viewer for simulation traces
- [RISCOF Documentation](https://riscof.readthedocs.io/en/stable/plugins.html) — RISC-V Architectural Test Framework and plugin development guide
- [riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test) — official RISC-V architectural compliance test suite

### Linker Scripts & Toolchain
- [From Zero to main: Demystifying Firmware Linker Scripts](https://interrupt.memfault.com/blog/how-to-write-linker-scripts-for-firmware/) — practical guide to MEMORY, SECTIONS, and symbol placement
- [GNU Linker Scripts Documentation](https://sourceware.org/binutils/docs/ld/Scripts.html) — official reference for GNU linker script syntax and commands
  
## License
This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
 
