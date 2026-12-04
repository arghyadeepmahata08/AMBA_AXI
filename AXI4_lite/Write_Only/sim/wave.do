# ==============================================================================
# File        : wave.do
# Description : Waveform setup for Write_Only AXI4-Lite
# ==============================================================================

onerror {resume}
quietly WaveActivateNextPane {} 0

add wave -noupdate -divider "Clock & Reset"
add wave -noupdate /tb/clk
add wave -noupdate /tb/resetn

add wave -noupdate -divider "Local Write Stimulus"
add wave -noupdate /tb/wr
add wave -noupdate -radix unsigned    /tb/addrin
add wave -noupdate -radix unsigned    /tb/din
add wave -noupdate -radix binary      /tb/strbin

add wave -noupdate -divider "Write Address Channel (AW)"
add wave -noupdate /tb/awvalid
add wave -noupdate /tb/awready
add wave -noupdate -radix unsigned    /tb/awaddr

add wave -noupdate -divider "Write Data Channel (W)"
add wave -noupdate /tb/wvalid
add wave -noupdate /tb/wready
add wave -noupdate -radix unsigned    /tb/wdata
add wave -noupdate -radix binary      /tb/strb

add wave -noupdate -divider "Write Response Channel (B)"
add wave -noupdate /tb/bvalid
add wave -noupdate /tb/bready
add wave -noupdate -radix binary      /tb/resp

add wave -noupdate -divider "Slave Capture Flags"
add wave -noupdate /tb/dut_s_axi/valid_a
add wave -noupdate /tb/dut_s_axi/valid_d
add wave -noupdate -radix unsigned    /tb/dut_s_axi/addr_in
add wave -noupdate -radix unsigned    /tb/dut_s_axi/data_in

TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 220
configure wave -valuecolwidth 110
configure wave -timelineunits ns
update
