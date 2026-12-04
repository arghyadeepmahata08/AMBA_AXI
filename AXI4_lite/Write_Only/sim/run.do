# ==============================================================================
# File        : run.do
# Description : QuestaSim / ModelSim simulation runner for Write_Only AXI4-Lite
# ==============================================================================

do compile.do

vsim -voptargs="+acc" work.tb

log -r /*

if {![batch_mode]} {
    do wave.do
}

run -all

if {[file exists vsim.wlf]} {
    dataset save sim ../results/waveforms/write_only_axi4_lite.wlf
}

if {![batch_mode]} {
    wave zoom full
}
