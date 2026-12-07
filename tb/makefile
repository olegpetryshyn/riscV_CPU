MODULE = $(COCOTB_TEST_MODULES)
SIM ?= verilator
TOPLEVEL_LANG ?= verilog
WAVES ?= 1

ifeq ($(SIM),verilator)
    # Flags passed to verilator
    EXTRA_ARGS += --trace --trace-structs --public-flat-rw -Wno-fatal
endif

ifeq ($(SIM),icarus)
    COMPILE_ARGS += -g2012
endif

# 1. Package 
VERILOG_SOURCES = $(PWD)/../rtl/package/isa_pkg.sv

# 2. File RTL
VERILOG_SOURCES += $(wildcard $(PWD)/../rtl/core/*.sv)
VERILOG_SOURCES += $(wildcard $(PWD)/../rtl/top_level/*.sv)

# Top-level module in SystemVerilog
TOPLEVEL = rv32I_top

# Python test script 
COCOTB = test_top
COCOTB_TEST_MODULES = test_top

include $(shell cocotb-config --makefiles)/Makefile.sim
