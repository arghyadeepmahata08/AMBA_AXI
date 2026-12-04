// -----------------------------------------------------------------------------
// Module      : tb_top
// Description : Top-level simulation harness instantiating:
//                 - Clock generator (100 MHz)
//                 - DUT (axi4_stream_top)
//                 - Testbench stimulus & scoreboard (axi4_stream_tb)
//                 - SVA protocol checkers on both internal AXI4-Stream links
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tb_top;

    localparam int DATA_WIDTH = 32;
    localparam int USER_WIDTH = 1;
    localparam int ID_WIDTH   = 4;
    localparam int DEST_WIDTH = 4;
    localparam int FIFO_DEPTH = 16;
    localparam int KEEP_WIDTH = DATA_WIDTH / 8;

    logic                        aclk = 1'b0;
    logic                        aresetn;

    logic                        src_valid;
    logic                        src_ready;
    logic [DATA_WIDTH-1:0]       src_data;
    logic [KEEP_WIDTH-1:0]       src_keep;
    logic                        src_last;
    logic [ID_WIDTH-1:0]         src_id;
    logic [DEST_WIDTH-1:0]       src_dest;
    logic [USER_WIDTH-1:0]       src_user;

    logic                        sink_ready_en;
    logic                        sink_out_valid;
    logic [DATA_WIDTH-1:0]       sink_out_data;
    logic [KEEP_WIDTH-1:0]       sink_out_keep;
    logic [KEEP_WIDTH-1:0]       sink_out_strb;
    logic                        sink_out_last;
    logic [ID_WIDTH-1:0]         sink_out_id;
    logic [DEST_WIDTH-1:0]       sink_out_dest;
    logic [USER_WIDTH-1:0]       sink_out_user;

    logic                        fifo_full;
    logic                        fifo_empty;
    logic [$clog2(FIFO_DEPTH):0] fifo_count;
    logic [31:0]                 tx_beat_count;
    logic [31:0]                 tx_packet_count;
    logic [31:0]                 rx_beat_count;
    logic [31:0]                 rx_packet_count;

    // 100 MHz clock generation
    always #5 aclk = ~aclk;

    // Waveform dump
    initial begin
        $dumpfile("../results/waveforms/axi4_stream.vcd");
        $dumpvars(0, tb_top);
    end

    // Design Under Test
    axi4_stream_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (
        .aclk           (aclk),
        .aresetn        (aresetn),
        .src_valid      (src_valid),
        .src_ready      (src_ready),
        .src_data       (src_data),
        .src_keep       (src_keep),
        .src_last       (src_last),
        .src_id         (src_id),
        .src_dest       (src_dest),
        .src_user       (src_user),
        .sink_ready_en  (sink_ready_en),
        .sink_out_valid (sink_out_valid),
        .sink_out_data  (sink_out_data),
        .sink_out_keep  (sink_out_keep),
        .sink_out_strb  (sink_out_strb),
        .sink_out_last  (sink_out_last),
        .sink_out_id    (sink_out_id),
        .sink_out_dest  (sink_out_dest),
        .sink_out_user  (sink_out_user),
        .fifo_full      (fifo_full),
        .fifo_empty     (fifo_empty),
        .fifo_count     (fifo_count),
        .tx_beat_count  (tx_beat_count),
        .tx_packet_count(tx_packet_count),
        .rx_beat_count  (rx_beat_count),
        .rx_packet_count(rx_packet_count)
    );

    // Self-Checking Testbench
    axi4_stream_tb #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) u_tb (
        .aclk           (aclk),
        .aresetn        (aresetn),
        .src_valid      (src_valid),
        .src_ready      (src_ready),
        .src_data       (src_data),
        .src_keep       (src_keep),
        .src_last       (src_last),
        .src_id         (src_id),
        .src_dest       (src_dest),
        .src_user       (src_user),
        .sink_ready_en  (sink_ready_en),
        .sink_out_valid (sink_out_valid),
        .sink_out_data  (sink_out_data),
        .sink_out_keep  (sink_out_keep),
        .sink_out_strb  (sink_out_strb),
        .sink_out_last  (sink_out_last),
        .sink_out_id    (sink_out_id),
        .sink_out_dest  (sink_out_dest),
        .sink_out_user  (sink_out_user),
        .fifo_full      (fifo_full),
        .fifo_empty     (fifo_empty),
        .fifo_count     (fifo_count),
        .tx_beat_count  (tx_beat_count),
        .tx_packet_count(tx_packet_count),
        .rx_beat_count  (rx_beat_count),
        .rx_packet_count(rx_packet_count)
    );

    // SVA Checker 1: Source -> FIFO AXI4-Stream Link
    axi4_stream_sva #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH),
        .IF_NAME   ("SRC_TO_FIFO")
    ) u_sva_src_to_fifo (
        .aclk   (aclk),
        .aresetn(aresetn),
        .tvalid (dut.src_to_fifo_if.tvalid),
        .tready (dut.src_to_fifo_if.tready),
        .tdata  (dut.src_to_fifo_if.tdata),
        .tkeep  (dut.src_to_fifo_if.tkeep),
        .tstrb  (dut.src_to_fifo_if.tstrb),
        .tlast  (dut.src_to_fifo_if.tlast),
        .tid    (dut.src_to_fifo_if.tid),
        .tdest  (dut.src_to_fifo_if.tdest),
        .tuser  (dut.src_to_fifo_if.tuser)
    );

    // SVA Checker 2: FIFO -> Sink AXI4-Stream Link
    axi4_stream_sva #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH),
        .IF_NAME   ("FIFO_TO_SINK")
    ) u_sva_fifo_to_sink (
        .aclk   (aclk),
        .aresetn(aresetn),
        .tvalid (dut.fifo_to_sink_if.tvalid),
        .tready (dut.fifo_to_sink_if.tready),
        .tdata  (dut.fifo_to_sink_if.tdata),
        .tkeep  (dut.fifo_to_sink_if.tkeep),
        .tstrb  (dut.fifo_to_sink_if.tstrb),
        .tlast  (dut.fifo_to_sink_if.tlast),
        .tid    (dut.fifo_to_sink_if.tid),
        .tdest  (dut.fifo_to_sink_if.tdest),
        .tuser  (dut.fifo_to_sink_if.tuser)
    );

endmodule
