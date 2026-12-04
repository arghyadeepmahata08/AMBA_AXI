# ==============================================================================
# File        : compile.do
# Description : QuestaSim / ModelSim compilation script for AMBA AXI4-Stream
#               Run from the sim/ directory: do compile.do
# ==============================================================================

# Clean and recreate work library
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Ensure waveform output directory exists
if {![file exists "../results/waveforms"]} {
    file mkdir "../results/waveforms"
}

# Compile RTL sources (interface first, then modules, then top)
vlog -sv +acc ../rtl/axi4_stream_if.sv
vlog -sv +acc ../rtl/axi4_stream_source.sv
vlog -sv +acc ../rtl/axi4_stream_fifo.sv
vlog -sv +acc ../rtl/axi4_stream_sink.sv
vlog -sv +acc ../rtl/axi4_stream_top.sv

# Compile Testbench and SVA checker
vlog -sv +acc +incdir+../tb ../tb/axi4_stream_sva.sv
vlog -sv +acc +incdir+../tb ../tb/axi4_stream_tb.sv
vlog -sv +acc +incdir+../tb ../tb/tb_top.sv

echo "=== Compilation completed successfully ==="
