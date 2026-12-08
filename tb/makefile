SIM ?= verilator
TOPLEVEL_LANG ?= verilog
WAVES ?= 1

# Signal tracing for GTKWave
EXTRA_ARGS += --trace --trace-structs

ifeq ($(SIM),verilator)
    # Flags passed to the Verilator compiler
    COMPILE_ARGS += --trace --trace-structs --public-flat-rw -Wno-fatal
endif

ifeq ($(SIM),icarus)
    COMPILE_ARGS += -g2012
endif

# 1. Package compiled first
VERILOG_SOURCES = $(PWD)/../rtl/package/isa_pkg.sv

# 2. RTL files
VERILOG_SOURCES += $(wildcard $(PWD)/../rtl/core/*.sv)
VERILOG_SOURCES += $(wildcard $(PWD)/../rtl/top_level/*.sv)

# Exact name of the SystemVerilog top-level module
TOPLEVEL = rv32I_top

# Python test module (updated for recent Cocotb versions)
COCOTB_TEST_MODULES = test_top

include $(shell cocotb-config --makefiles)/Makefile.sim