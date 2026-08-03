
// -----------------------------------------------------------------------------
// TOP: one master + one slave, fully connected.
// This is the full AXI4-Lite test topology.
// -----------------------------------------------------------------------------
module top_axi4_lite (
    input  wire        i_clk,
    input  wire        i_resetn,

    input  wire        i_wr,
    input  wire        i_rd,
    input  wire [31:0] i_waddr,
    input  wire [31:0] i_wdata,
    input  wire [3:0]  i_wstrb,
    input  wire [31:0] i_raddr,

    output wire        o_wbusy,
    output wire        o_wdone,
    output wire [1:0]  o_wresp,
    output wire        o_rbusy,
    output wire        o_rdone,
    output wire [31:0] o_rdata,
    output wire [1:0]  o_rresp
);

    wire        awvalid, awready;
    wire [31:0] awaddr;

    wire        wvalid, wready;
    wire [31:0] wdata;
    wire [3:0]  wstrb;

    wire        bvalid, bready;
    wire [1:0]  bresp;

    wire        arvalid, arready;
    wire [31:0] araddr;

    wire        rvalid, rready;
    wire [31:0] rdata;
    wire [1:0]  rresp;

    axi4_lite_master u_master (
        .i_clk        (i_clk),
        .i_resetn     (i_resetn),
        .i_wr         (i_wr),
        .i_waddr      (i_waddr),
        .i_wdata      (i_wdata),
        .i_wstrb      (i_wstrb),
        .o_wbusy      (o_wbusy),
        .o_wdone      (o_wdone),
        .o_wresp      (o_wresp),
        .i_rd         (i_rd),
        .i_raddr      (i_raddr),
        .o_rbusy      (o_rbusy),
        .o_rdone      (o_rdone),
        .o_rdata      (o_rdata),
        .o_rresp      (o_rresp),
        .m_axi_awvalid(awvalid),
        .m_axi_awready(awready),
        .m_axi_awaddr (awaddr),
        .m_axi_wvalid (wvalid),
        .m_axi_wready (wready),
        .m_axi_wdata  (wdata),
        .m_axi_wstrb  (wstrb),
        .m_axi_bvalid (bvalid),
        .m_axi_bready (bready),
        .m_axi_bresp  (bresp),
        .m_axi_arvalid(arvalid),
        .m_axi_arready(arready),
        .m_axi_araddr (araddr),
        .m_axi_rvalid (rvalid),
        .m_axi_rready (rready),
        .m_axi_rdata  (rdata),
        .m_axi_rresp  (rresp)
    );

    axi4_lite_slave_mem u_slave (
        .i_clk        (i_clk),
        .i_resetn     (i_resetn),
        .s_axi_awvalid(awvalid),
        .s_axi_awready(awready),
        .s_axi_awaddr (awaddr),
        .s_axi_wvalid (wvalid),
        .s_axi_wready (wready),
        .s_axi_wdata  (wdata),
        .s_axi_wstrb  (wstrb),
        .s_axi_bvalid (bvalid),
        .s_axi_bready (bready),
        .s_axi_bresp  (bresp),
        .s_axi_arvalid(arvalid),
        .s_axi_arready(arready),
        .s_axi_araddr (araddr),
        .s_axi_rvalid (rvalid),
        .s_axi_rready (rready),
        .s_axi_rdata  (rdata),
        .s_axi_rresp  (rresp)
    );

endmodule
