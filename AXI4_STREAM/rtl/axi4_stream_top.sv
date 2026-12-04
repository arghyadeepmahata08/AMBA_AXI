// -----------------------------------------------------------------------------
// Module      : axi4_stream_top
// Description : Top-level AMBA AXI4-Stream pipeline integrating:
//                 axi4_stream_source -> axi4_stream_fifo -> axi4_stream_sink
//               connected via parameterized axi4_stream_if interfaces.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_top #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int FIFO_DEPTH = 16,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1
) (
    input  logic                        aclk,
    input  logic                        aresetn,

    // Source input interface
    input  logic                        src_valid,
    output logic                        src_ready,
    input  logic [DATA_WIDTH-1:0]       src_data,
    input  logic [KEEP_WIDTH-1:0]       src_keep,
    input  logic                        src_last,
    input  logic [ID_WIDTH-1:0]         src_id,
    input  logic [DEST_WIDTH-1:0]       src_dest,
    input  logic [USER_WIDTH-1:0]       src_user,

    // Sink backpressure control and beat output
    input  logic                        sink_ready_en,
    output logic                        sink_out_valid,
    output logic [DATA_WIDTH-1:0]       sink_out_data,
    output logic [KEEP_WIDTH-1:0]       sink_out_keep,
    output logic [KEEP_WIDTH-1:0]       sink_out_strb,
    output logic                        sink_out_last,
    output logic [ID_WIDTH-1:0]         sink_out_id,
    output logic [DEST_WIDTH-1:0]       sink_out_dest,
    output logic [USER_WIDTH-1:0]       sink_out_user,

    // Status and counters
    output logic                        fifo_full,
    output logic                        fifo_empty,
    output logic [$clog2(FIFO_DEPTH):0] fifo_count,
    output logic [31:0]                 tx_beat_count,
    output logic [31:0]                 tx_packet_count,
    output logic [31:0]                 rx_beat_count,
    output logic [31:0]                 rx_packet_count
);

    // Internal AXI4-Stream interfaces
    axi4_stream_if #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH)
    ) src_to_fifo_if (
        .aclk   (aclk),
        .aresetn(aresetn)
    );

    axi4_stream_if #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH)
    ) fifo_to_sink_if (
        .aclk   (aclk),
        .aresetn(aresetn)
    );

    // AXI4-Stream Master (Source)
    axi4_stream_source #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH)
    ) u_source (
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
        .tx_beat_count  (tx_beat_count),
        .tx_packet_count(tx_packet_count),
        .m_axis         (src_to_fifo_if.master)
    );

    // AXI4-Stream Synchronous FIFO
    axi4_stream_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH),
        .DEPTH     (FIFO_DEPTH)
    ) u_fifo (
        .aclk      (aclk),
        .aresetn   (aresetn),
        .s_axis    (src_to_fifo_if.slave),
        .m_axis    (fifo_to_sink_if.master),
        .fifo_full (fifo_full),
        .fifo_empty(fifo_empty),
        .fifo_count(fifo_count)
    );

    // AXI4-Stream Slave (Sink)
    axi4_stream_sink #(
        .DATA_WIDTH(DATA_WIDTH),
        .USER_WIDTH(USER_WIDTH),
        .ID_WIDTH  (ID_WIDTH),
        .DEST_WIDTH(DEST_WIDTH)
    ) u_sink (
        .aclk           (aclk),
        .aresetn        (aresetn),
        .sink_ready_en  (sink_ready_en),
        .s_axis         (fifo_to_sink_if.slave),
        .out_valid      (sink_out_valid),
        .out_data       (sink_out_data),
        .out_keep       (sink_out_keep),
        .out_strb       (sink_out_strb),
        .out_last       (sink_out_last),
        .out_id         (sink_out_id),
        .out_dest       (sink_out_dest),
        .out_user       (sink_out_user),
        .rx_beat_count  (rx_beat_count),
        .rx_packet_count(rx_packet_count)
    );

endmodule
