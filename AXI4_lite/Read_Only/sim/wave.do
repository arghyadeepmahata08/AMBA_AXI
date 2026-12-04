# ==============================================================================
# File        : wave.do
# Description : Waveform setup for Read_Only AXI4-Lite (tb -> DUT)
# ==============================================================================

onerror {resume}
quietly WaveActivateNextPane {} 0

add wave -noupdate -divider "Clock & Reset"
add wave -noupdate /tb/m_axi_aclk
add wave -noupdate /tb/m_axi_aresetn

add wave -noupdate -divider "Local Read Request & Output"
add wave -noupdate /tb/i_wr
add wave -noupdate -radix unsigned    /tb/i_addrin
add wave -noupdate -radix unsigned    /tb/o_rdata
add wave -noupdate -radix binary      /tb/o_resp

add wave -noupdate -divider "Read Address Channel (AR)"
add wave -noupdate /tb/DUT/m_axi_arvalid
add wave -noupdate /tb/DUT/m_axi_arready
add wave -noupdate -radix unsigned    /tb/DUT/m_axi_araddr

add wave -noupdate -divider "Read Data Channel (R)"
add wave -noupdate /tb/DUT/m_axi_rvalid
add wave -noupdate /tb/DUT/m_axi_rready
add wave -noupdate -radix unsigned    /tb/DUT/m_axi_rdata
add wave -noupdate -radix binary      /tb/DUT/m_axi_rresp

add wave -noupdate -divider "Slave Internal FSM"
add wave -noupdate -radix unsigned    /tb/DUT/sdut/state
add wave -noupdate /tb/DUT/sdut/data_ready

TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 220
configure wave -valuecolwidth 110
configure wave -timelineunits ns
update
