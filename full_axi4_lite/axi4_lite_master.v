
`timescale 1ns / 1ps

// -----------------------------------------------------------------------------
// AXI4-Lite MASTER: supports one write transaction and one read transaction.
// Ports on the left side are your local request/response signals.
// Ports on the right side are the AXI4-Lite bus signals.
// -----------------------------------------------------------------------------
module axi4_lite_master (
    input  wire        i_clk,
    input  wire        i_resetn,

    // Local write request
    input  wire        i_wr,
    input  wire [31:0] i_waddr,
    input  wire [31:0] i_wdata,
    input  wire [3:0]  i_wstrb,
    output reg         o_wbusy,
    output reg         o_wdone,
    output reg  [1:0]  o_wresp,

    // Local read request
    input  wire        i_rd,
    input  wire [31:0] i_raddr,
    output reg         o_rbusy,
    output reg         o_rdone,
    output reg  [31:0] o_rdata,
    output reg  [1:0]  o_rresp,

    // AXI4-Lite Write Address Channel
    output reg         m_axi_awvalid,
    input  wire        m_axi_awready,
    output reg [31:0]  m_axi_awaddr,

    // AXI4-Lite Write Data Channel
    output reg         m_axi_wvalid,
    input  wire        m_axi_wready,
    output reg [31:0]  m_axi_wdata,
    output reg [3:0]   m_axi_wstrb,

    // AXI4-Lite Write Response Channel
    input  wire        m_axi_bvalid,
    output reg         m_axi_bready,
    input  wire [1:0]  m_axi_bresp,

    // AXI4-Lite Read Address Channel
    output reg         m_axi_arvalid,
    input  wire        m_axi_arready,
    output reg [31:0]  m_axi_araddr,

    // AXI4-Lite Read Data Channel
    input  wire        m_axi_rvalid,
    output reg         m_axi_rready,
    input  wire [31:0] m_axi_rdata,
    input  wire [1:0]  m_axi_rresp
);

    localparam WR_IDLE  = 2'd0;
    localparam WR_WAIT  = 2'd1;
    localparam WR_RESP  = 2'd2;

    localparam RD_IDLE  = 2'd0;
    localparam RD_WAIT  = 2'd1;
    localparam RD_RESP  = 2'd2;

    reg [1:0] wr_state;
    reg [1:0] rd_state;

    always @(posedge i_clk) begin
        if (!i_resetn) begin
            wr_state      <= WR_IDLE;
            rd_state      <= RD_IDLE;

            m_axi_awvalid <= 1'b0;
            m_axi_wvalid   <= 1'b0;
            m_axi_bready   <= 1'b0;
            m_axi_awaddr   <= 32'd0;
            m_axi_wdata    <= 32'd0;
            m_axi_wstrb    <= 4'd0;
            o_wbusy        <= 1'b0;
            o_wdone        <= 1'b0;
            o_wresp        <= 2'b00;

            m_axi_arvalid  <= 1'b0;
            m_axi_rready   <= 1'b0;
            m_axi_araddr   <= 32'd0;
            o_rbusy        <= 1'b0;
            o_rdone        <= 1'b0;
            o_rdata        <= 32'd0;
            o_rresp        <= 2'b00;
        end else begin
            // defaults: one-cycle done pulses
            o_wdone <= 1'b0;
            o_rdone <= 1'b0;

            // -----------------------------------------------------------------
            // WRITE CHANNEL FSM
            // -----------------------------------------------------------------
            case (wr_state)
                WR_IDLE: begin
                    m_axi_awvalid <= 1'b0;
                    m_axi_wvalid   <= 1'b0;
                    m_axi_bready   <= 1'b0;
                    o_wbusy        <= 1'b0;

                    if (i_wr) begin
                        m_axi_awaddr   <= i_waddr;
                        m_axi_wdata    <= i_wdata;
                        m_axi_wstrb    <= i_wstrb;
                        m_axi_awvalid  <= 1'b1;
                        m_axi_wvalid   <= 1'b1;
                        m_axi_bready   <= 1'b1;
                        o_wbusy        <= 1'b1;
                        wr_state       <= WR_WAIT;
                    end
                end

                WR_WAIT: begin
                    o_wbusy <= 1'b1;

                    if (m_axi_awvalid && m_axi_awready)
                        m_axi_awvalid <= 1'b0;

                    if (m_axi_wvalid && m_axi_wready)
                        m_axi_wvalid <= 1'b0;

                    if (m_axi_bvalid && m_axi_bready) begin
                        o_wresp  <= m_axi_bresp;
                        o_wdone  <= 1'b1;
                        m_axi_bready <= 1'b0;
                        wr_state <= WR_RESP;
                    end
                end

                WR_RESP: begin
                    // wait one cycle with done pulse already generated, then return idle
                    wr_state <= WR_IDLE;
                end

                default: wr_state <= WR_IDLE;
            endcase

            // -----------------------------------------------------------------
            // READ CHANNEL FSM
            // -----------------------------------------------------------------
            case (rd_state)
                RD_IDLE: begin
                    m_axi_arvalid <= 1'b0;
                    m_axi_rready  <= 1'b0;
                    o_rbusy       <= 1'b0;

                    if (i_rd) begin
                        m_axi_araddr  <= i_raddr;
                        m_axi_arvalid <= 1'b1;
                        o_rbusy       <= 1'b1;
                        rd_state      <= RD_WAIT;
                    end
                end

                RD_WAIT: begin
                    o_rbusy <= 1'b1;

                    if (m_axi_arvalid && m_axi_arready)
                        m_axi_arvalid <= 1'b0;

                    if (m_axi_rvalid) begin
                        m_axi_rready <= 1'b1;
                    end

                    if (m_axi_rvalid && m_axi_rready) begin
                        o_rdata <= m_axi_rdata;
                        o_rresp <= m_axi_rresp;
                        o_rdone <= 1'b1;
                        m_axi_rready <= 1'b0;
                        rd_state <= RD_RESP;
                    end
                end

                RD_RESP: begin
                    rd_state <= RD_IDLE;
                end

                default: rd_state <= RD_IDLE;
            endcase
        end
    end

endmodule




