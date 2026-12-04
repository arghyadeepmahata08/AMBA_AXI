// -----------------------------------------------------------------------------
// Module      : axi4_stream_source
// Description : AMBA AXI4-Stream Master / Source controller.
//               Converts a simple local valid/ready beat interface into a
//               protocol-compliant AXI4-Stream output with zero-bubble throughput
//               and strict payload stability under downstream backpressure.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_source #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1
) (
    input  logic                  aclk,
    input  logic                  aresetn,

    // Local user beat interface
    input  logic                  src_valid,
    output logic                  src_ready,
    input  logic [DATA_WIDTH-1:0] src_data,
    input  logic [KEEP_WIDTH-1:0] src_keep,
    input  logic                  src_last,
    input  logic [ID_WIDTH-1:0]   src_id,
    input  logic [DEST_WIDTH-1:0] src_dest,
    input  logic [USER_WIDTH-1:0] src_user,

    // Statistics
    output logic [31:0]           tx_beat_count,
    output logic [31:0]           tx_packet_count,

    // AXI4-Stream Master interface
    axi4_stream_if.master         m_axis
);

    // Source can accept a new local beat when the output register is empty
    // or when the current beat is completing its handshake this cycle.
    assign src_ready = aresetn && (!m_axis.tvalid || m_axis.tready);

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            m_axis.tvalid   <= 1'b0;
            m_axis.tdata    <= '0;
            m_axis.tkeep    <= '0;
            m_axis.tstrb    <= '0;
            m_axis.tlast    <= 1'b0;
            m_axis.tid      <= '0;
            m_axis.tdest    <= '0;
            m_axis.tuser    <= '0;
            tx_beat_count   <= 32'd0;
            tx_packet_count <= 32'd0;
        end else begin
            // Count completed AXI4-Stream handshakes
            if (m_axis.tvalid && m_axis.tready) begin
                tx_beat_count <= tx_beat_count + 32'd1;
                if (m_axis.tlast) begin
                    tx_packet_count <= tx_packet_count + 32'd1;
                end
            end

            // Capture next beat when local interface is valid and ready
            if (src_valid && src_ready) begin
                m_axis.tvalid <= 1'b1;
                m_axis.tdata  <= src_data;
                m_axis.tkeep  <= src_keep;
                m_axis.tstrb  <= src_keep;
                m_axis.tlast  <= src_last;
                m_axis.tid    <= src_id;
                m_axis.tdest  <= src_dest;
                m_axis.tuser  <= src_user;
            end else if (m_axis.tvalid && m_axis.tready) begin
                // Handshake completed and no new local beat queued
                m_axis.tvalid <= 1'b0;
                m_axis.tlast  <= 1'b0;
            end
            // Otherwise (tvalid && !tready): hold tvalid and payload completely stable
        end
    end

endmodule
