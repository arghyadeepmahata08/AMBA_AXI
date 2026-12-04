# ==============================================================================
# File        : run.do
# Description : QuestaSim / ModelSim compile and simulation runner
#               GUI mode : vsim -do run.do
#               Batch    : vsim -c -do "do run.do; quit -f"
# ==============================================================================

# Compile design and testbench
do compile.do

# Load simulation with full visibility and assertion debugging
vsim -voptargs="+acc" -assertdebug work.tb_top

# Log all signals to WLF for waveform inspection
log -r /*

# Load waveform layout when running in GUI mode
if {![batch_mode]} {
    do wave.do
}

# Run until $finish
run -all

# Save waveform database into results/waveforms
if {[file exists vsim.wlf]} {
    dataset save sim ../results/waveforms/axi4_stream.wlf
}

if {![batch_mode]} {
    wave zoom full
}
