# ==============================================================================
# File        : compile.do
# Description : QuestaSim / ModelSim compilation script for Full_AXI4_Lite
#               Run from Full_AXI4_Lite/sim/: do compile.do
# ==============================================================================

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

if {![file exists "../results/waveforms"]} {
    file mkdir "../results/waveforms"
}

# Compile RTL sources and testbench (unchanged Verilog sources)
vlog +acc ../srcs/axi4_lite_master.v
vlog +acc ../srcs/axi4_lite_slave.v
vlog +acc ../srcs/top.v
vlog +acc ../tb/tb.v

echo "=== Full_AXI4_Lite compilation completed ==="
