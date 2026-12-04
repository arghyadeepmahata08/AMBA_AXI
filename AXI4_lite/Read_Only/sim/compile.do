# ==============================================================================
# File        : compile.do
# Description : QuestaSim / ModelSim compilation script for Read_Only AXI4-Lite
#               Run from Read_Only/sim/: do compile.do
# ==============================================================================

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

if {![file exists "../results/waveforms"]} {
    file mkdir "../results/waveforms"
}

# Compile RTL sources and testbench (unchanged SystemVerilog sources)
vlog -sv +acc ../src/p_m_axi.sv
vlog -sv +acc ../src/p_s_axi.sv
vlog -sv +acc ../src/top_read_only.sv
vlog -sv +acc ../tb/tb_read_only.sv

echo "=== Read_Only AXI4-Lite compilation completed ==="
