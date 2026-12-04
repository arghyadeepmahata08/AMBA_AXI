// -----------------------------------------------------------------------------
// Module      : axi4_stream_fifo
// Description : Synchronous AXI4-Stream FIFO buffer with full sideband signal
//               propagation (TDATA, TKEEP, TSTRB, TLAST, TID, TDEST, TUSER).
//               Uses First-Word Fall-Through (FWFT) read semantics with no
//               combinational path from downstream TREADY to upstream TREADY.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_fifo #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int DEPTH      = 16,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1
) (
    input  logic                   aclk,
    input  logic                   aresetn,

    // AXI4-Stream Slave (input) interface
    axi4_stream_if.slave           s_axis,

    // AXI4-Stream Master (output) interface
    axi4_stream_if.master          m_axis,

    // FIFO status flags
    output logic                   fifo_full,
    output logic                   fifo_empty,
    output logic [$clog2(DEPTH):0] fifo_count
);

    localparam int ADDR_WIDTH    = $clog2(DEPTH);
    localparam int PAYLOAD_WIDTH = DATA_WIDTH + (2 * KEEP_WIDTH) + 1 + ID_WIDTH + DEST_WIDTH + USER_WIDTH;
    localparam logic [ADDR_WIDTH:0] DEPTH_VAL = (ADDR_WIDTH + 1)'(DEPTH);

    logic [PAYLOAD_WIDTH-1:0] mem [0:DEPTH-1];
    logic [ADDR_WIDTH-1:0]    wr_ptr;
    logic [ADDR_WIDTH-1:0]    rd_ptr;
    logic [ADDR_WIDTH:0]      count;

    logic do_write;
    logic do_read;

    logic [PAYLOAD_WIDTH-1:0] wr_payload;
    logic [PAYLOAD_WIDTH-1:0] rd_payload;

    // Status outputs
    assign fifo_full  = (count == DEPTH_VAL);
    assign fifo_empty = (count == '0);
    assign fifo_count = count;

    // Upstream TREADY depends only on reset and !fifo_full (breaks ready comb loop)
    assign s_axis.tready = aresetn && !fifo_full;

    // Downstream TVALID depends only on !fifo_empty
    assign m_axis.tvalid = aresetn && !fifo_empty;

    assign do_write = s_axis.tvalid && s_axis.tready;
    assign do_read  = m_axis.tvalid && m_axis.tready;

    // Pack incoming stream signals
    assign wr_payload = {
        s_axis.tlast,
        s_axis.tuser,
        s_axis.tdest,
        s_axis.tid,
        s_axis.tstrb,
        s_axis.tkeep,
        s_axis.tdata
    };

    // Unpack head entry for FWFT output
    assign rd_payload = mem[rd_ptr];
    assign {
        m_axis.tlast,
        m_axis.tuser,
        m_axis.tdest,
        m_axis.tid,
        m_axis.tstrb,
        m_axis.tkeep,
        m_axis.tdata
    } = rd_payload;

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            count  <= '0;
        end else begin
            if (do_write) begin
                mem[wr_ptr] <= wr_payload;
                wr_ptr      <= (wr_ptr == ADDR_WIDTH'(DEPTH - 1)) ? '0 : (wr_ptr + 1'b1);
            end

            if (do_read) begin
                rd_ptr <= (rd_ptr == ADDR_WIDTH'(DEPTH - 1)) ? '0 : (rd_ptr + 1'b1);
            end

            case ({do_write, do_read})
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

endmodule
