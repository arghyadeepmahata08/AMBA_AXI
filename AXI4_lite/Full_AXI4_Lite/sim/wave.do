# ==============================================================================
# File        : wave.do
# Description : Waveform setup for Full_AXI4_Lite (tb -> top_axi4_lite)
# ==============================================================================

onerror {resume}
quietly WaveActivateNextPane {} 0

add wave -noupdate -divider "Clock & Reset"
add wave -noupdate /tb/clk
add wave -noupdate /tb/resetn

add wave -noupdate -divider "Local Write & Read Controls"
add wave -noupdate /tb/wr
add wave -noupdate -radix hexadecimal /tb/waddr
add wave -noupdate -radix hexadecimal /tb/wdata
add wave -noupdate -radix binary      /tb/wstrb
add wave -noupdate /tb/wbusy
add wave -noupdate /tb/wdone
add wave -noupdate -radix binary      /tb/wresp
add wave -noupdate /tb/rd
add wave -noupdate -radix hexadecimal /tb/raddr
add wave -noupdate /tb/rbusy
add wave -noupdate /tb/rdone
add wave -noupdate -radix hexadecimal /tb/rdata
add wave -noupdate -radix binary      /tb/rresp

add wave -noupdate -divider "AXI4-Lite Write Channels (AW, W, B)"
add wave -noupdate /tb/dut/awvalid
add wave -noupdate /tb/dut/awready
add wave -noupdate -radix hexadecimal /tb/dut/awaddr
add wave -noupdate /tb/dut/wvalid
add wave -noupdate /tb/dut/wready
add wave -noupdate -radix hexadecimal /tb/dut/wdata
add wave -noupdate -radix binary      /tb/dut/wstrb
add wave -noupdate /tb/dut/bvalid
add wave -noupdate /tb/dut/bready
add wave -noupdate -radix binary      /tb/dut/bresp

add wave -noupdate -divider "AXI4-Lite Read Channels (AR, R)"
add wave -noupdate /tb/dut/arvalid
add wave -noupdate /tb/dut/arready
add wave -noupdate -radix hexadecimal /tb/dut/araddr
add wave -noupdate /tb/dut/rvalid
add wave -noupdate /tb/dut/rready
add wave -noupdate -radix hexadecimal /tb/dut/rdata
add wave -noupdate -radix binary      /tb/dut/rresp

TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 220
configure wave -valuecolwidth 110
configure wave -timelineunits ns
update
