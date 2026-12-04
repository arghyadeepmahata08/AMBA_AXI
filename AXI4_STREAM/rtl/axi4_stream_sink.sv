// -----------------------------------------------------------------------------
// Module      : axi4_stream_sink
// Description : AMBA AXI4-Stream Slave / Sink receiver.
//               Drives registered TREADY controlled by sink_ready_en to model
//               downstream backpressure, captures incoming beats on handshake,
//               and tracks beat and packet counts.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_sink #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1
) (
    input  logic                  aclk,
    input  logic                  aresetn,

    // Backpressure control from downstream consumer / testbench
    input  logic                  sink_ready_en,

    // AXI4-Stream Slave interface
    axi4_stream_if.slave          s_axis,

    // Registered beat output for observation / scoreboard
    output logic                  out_valid,
    output logic [DATA_WIDTH-1:0] out_data,
    output logic [KEEP_WIDTH-1:0] out_keep,
    output logic [KEEP_WIDTH-1:0] out_strb,
    output logic                  out_last,
    output logic [ID_WIDTH-1:0]   out_id,
    output logic [DEST_WIDTH-1:0] out_dest,
    output logic [USER_WIDTH-1:0] out_user,

    // Statistics
    output logic [31:0]           rx_beat_count,
    output logic [31:0]           rx_packet_count
);

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_axis.tready   <= 1'b0;
            out_valid       <= 1'b0;
            out_data        <= '0;
            out_keep        <= '0;
            out_strb        <= '0;
            out_last        <= 1'b0;
            out_id          <= '0;
            out_dest        <= '0;
            out_user        <= '0;
            rx_beat_count   <= 32'd0;
            rx_packet_count <= 32'd0;
        end else begin
            // Registered TREADY allows clean backpressure toggling
            s_axis.tready <= sink_ready_en;

            if (s_axis.tvalid && s_axis.tready) begin
                out_valid     <= 1'b1;
                out_data      <= s_axis.tdata;
                out_keep      <= s_axis.tkeep;
                out_strb      <= s_axis.tstrb;
                out_last      <= s_axis.tlast;
                out_id        <= s_axis.tid;
                out_dest      <= s_axis.tdest;
                out_user      <= s_axis.tuser;
                rx_beat_count <= rx_beat_count + 32'd1;

                if (s_axis.tlast) begin
                    rx_packet_count <= rx_packet_count + 32'd1;
                end
            end else begin
                out_valid <= 1'b0;
            end
        end
    end

endmodule
