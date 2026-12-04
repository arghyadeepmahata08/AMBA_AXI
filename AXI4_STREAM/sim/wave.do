# ==============================================================================
# File        : wave.do
# Description : QuestaSim / ModelSim waveform window configuration
# ==============================================================================

onerror {resume}
quietly WaveActivateNextPane {} 0

add wave -noupdate -divider "Clock & Reset"
add wave -noupdate /tb_top/aclk
add wave -noupdate /tb_top/aresetn

add wave -noupdate -divider "Source Local Interface"
add wave -noupdate /tb_top/src_valid
add wave -noupdate /tb_top/src_ready
add wave -noupdate -radix hexadecimal /tb_top/src_data
add wave -noupdate -radix binary      /tb_top/src_keep
add wave -noupdate /tb_top/src_last
add wave -noupdate -radix hexadecimal /tb_top/src_id
add wave -noupdate -radix hexadecimal /tb_top/src_dest
add wave -noupdate /tb_top/src_user

add wave -noupdate -divider "AXI4-Stream: Source -> FIFO"
add wave -noupdate /tb_top/dut/src_to_fifo_if/tvalid
add wave -noupdate /tb_top/dut/src_to_fifo_if/tready
add wave -noupdate -radix hexadecimal /tb_top/dut/src_to_fifo_if/tdata
add wave -noupdate -radix binary      /tb_top/dut/src_to_fifo_if/tkeep
add wave -noupdate /tb_top/dut/src_to_fifo_if/tlast
add wave -noupdate -radix hexadecimal /tb_top/dut/src_to_fifo_if/tid
add wave -noupdate -radix hexadecimal /tb_top/dut/src_to_fifo_if/tdest
add wave -noupdate /tb_top/dut/src_to_fifo_if/tuser

add wave -noupdate -divider "FIFO Status"
add wave -noupdate /tb_top/fifo_full
add wave -noupdate /tb_top/fifo_empty
add wave -noupdate -radix unsigned /tb_top/fifo_count

add wave -noupdate -divider "AXI4-Stream: FIFO -> Sink"
add wave -noupdate /tb_top/dut/fifo_to_sink_if/tvalid
add wave -noupdate /tb_top/dut/fifo_to_sink_if/tready
add wave -noupdate -radix hexadecimal /tb_top/dut/fifo_to_sink_if/tdata
add wave -noupdate -radix binary      /tb_top/dut/fifo_to_sink_if/tkeep
add wave -noupdate /tb_top/dut/fifo_to_sink_if/tlast
add wave -noupdate -radix hexadecimal /tb_top/dut/fifo_to_sink_if/tid
add wave -noupdate -radix hexadecimal /tb_top/dut/fifo_to_sink_if/tdest
add wave -noupdate /tb_top/dut/fifo_to_sink_if/tuser

add wave -noupdate -divider "Sink Control & Output"
add wave -noupdate /tb_top/sink_ready_en
add wave -noupdate /tb_top/sink_out_valid
add wave -noupdate -radix hexadecimal /tb_top/sink_out_data
add wave -noupdate -radix binary      /tb_top/sink_out_keep
add wave -noupdate /tb_top/sink_out_last

add wave -noupdate -divider "Beat & Packet Counters"
add wave -noupdate -radix unsigned /tb_top/tx_beat_count
add wave -noupdate -radix unsigned /tb_top/tx_packet_count
add wave -noupdate -radix unsigned /tb_top/rx_beat_count
add wave -noupdate -radix unsigned /tb_top/rx_packet_count

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
configure wave -namecolwidth 240
configure wave -valuecolwidth 110
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
