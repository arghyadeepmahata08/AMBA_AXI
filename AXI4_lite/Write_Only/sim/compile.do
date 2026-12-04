# ==============================================================================
# File        : compile.do
# Description : QuestaSim / ModelSim compilation script for Write_Only AXI4-Lite
#               Run from Write_Only/sim/: do compile.do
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
vlog -sv +acc ../src/m_axi.sv
vlog -sv +acc ../src/s_axi.sv
vlog -sv +acc ../tb/tb_write_only.sv

echo "=== Write_Only AXI4-Lite compilation completed ==="
