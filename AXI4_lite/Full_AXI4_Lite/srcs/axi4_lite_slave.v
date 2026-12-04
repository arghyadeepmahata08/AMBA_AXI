// -----------------------------------------------------------------------------
// AXI4-Lite SLAVE: simple 16-word memory model supporting read and write.
// Addressing is byte-based on the bus, word-based internally.
// -----------------------------------------------------------------------------
module axi4_lite_slave_mem (
    input  wire        i_clk,
    input  wire        i_resetn,

    // Write Address Channel
    input  wire        s_axi_awvalid,
    output reg         s_axi_awready,
    input  wire [31:0] s_axi_awaddr,

    // Write Data Channel
    input  wire        s_axi_wvalid,
    output reg         s_axi_wready,
    input  wire [31:0] s_axi_wdata,
    input  wire [3:0]  s_axi_wstrb,

    // Write Response Channel
    output reg         s_axi_bvalid,
    input  wire        s_axi_bready,
    output reg  [1:0]  s_axi_bresp,

    // Read Address Channel
    input  wire        s_axi_arvalid,
    output reg         s_axi_arready,
    input  wire [31:0] s_axi_araddr,

    // Read Data Channel
    output reg         s_axi_rvalid,
    input  wire        s_axi_rready,
    output reg [31:0]  s_axi_rdata,
    output reg [1:0]   s_axi_rresp
);

    reg [31:0] mem [0:15];

    // Latches for one write transaction
    reg [31:0] awaddr_latched;
    reg [31:0] wdata_latched;
    reg [3:0]  wstrb_latched;
    reg        aw_seen;
    reg        w_seen;

    // Latch for one read transaction
    reg [31:0] araddr_latched;
    reg        ar_seen;

    integer i;
    integer idx;

    // Initialize memory once at reset for simulation friendliness
    always @(posedge i_clk) begin
        if (!i_resetn) begin
            for (i = 0; i < 16; i = i + 1)
                mem[i] <= i * 5;
        end
    end

    // READY generation and handshakes
    always @(posedge i_clk) begin
        if (!i_resetn) begin
            s_axi_awready <= 1'b0;
            s_axi_wready   <= 1'b0;
            s_axi_bvalid   <= 1'b0;
            s_axi_bresp    <= 2'b00;
            awaddr_latched <= 32'd0;
            wdata_latched  <= 32'd0;
            wstrb_latched  <= 4'd0;
            aw_seen        <= 1'b0;
            w_seen         <= 1'b0;

            s_axi_arready  <= 1'b0;
            s_axi_rvalid   <= 1'b0;
            s_axi_rdata    <= 32'd0;
            s_axi_rresp    <= 2'b00;
            araddr_latched <= 32'd0;
            ar_seen        <= 1'b0;
        end else begin
            // -------------------- WRITE ADDRESS --------------------
            if (!s_axi_awready && s_axi_awvalid)
                s_axi_awready <= 1'b1;
            else
                s_axi_awready <= 1'b0;

            if (s_axi_awvalid && s_axi_awready) begin
                awaddr_latched <= s_axi_awaddr;
                aw_seen <= 1'b1;
            end

            // -------------------- WRITE DATA -----------------------
            if (!s_axi_wready && s_axi_wvalid)
                s_axi_wready <= 1'b1;
            else
                s_axi_wready <= 1'b0;

            if (s_axi_wvalid && s_axi_wready) begin
                wdata_latched <= s_axi_wdata;
                wstrb_latched <= s_axi_wstrb;
                w_seen <= 1'b1;
            end

            // -------------------- PERFORM WRITE --------------------
            if (aw_seen && w_seen && !s_axi_bvalid) begin
                idx = awaddr_latched[5:2]; // 16 word memory, word-aligned

                if (idx >= 0 && idx < 16) begin
                    if (wstrb_latched[0]) mem[idx][7:0]   <= wdata_latched[7:0];
                    if (wstrb_latched[1]) mem[idx][15:8]  <= wdata_latched[15:8];
                    if (wstrb_latched[2]) mem[idx][23:16] <= wdata_latched[23:16];
                    if (wstrb_latched[3]) mem[idx][31:24] <= wdata_latched[31:24];
                    s_axi_bresp <= 2'b00;
                end else begin
                    s_axi_bresp <= 2'b11;
                end

                s_axi_bvalid <= 1'b1;
                aw_seen <= 1'b0;
                w_seen  <= 1'b0;
            end

            // -------------------- WRITE RESPONSE -------------------
            if (s_axi_bvalid && s_axi_bready)
                s_axi_bvalid <= 1'b0;

            // -------------------- READ ADDRESS ---------------------
            if (!s_axi_arready && s_axi_arvalid)
                s_axi_arready <= 1'b1;
            else
                s_axi_arready <= 1'b0;

            if (s_axi_arvalid && s_axi_arready) begin
                araddr_latched <= s_axi_araddr;
                ar_seen <= 1'b1;
            end

            // -------------------- READ DATA ------------------------
            if (ar_seen && !s_axi_rvalid) begin
                idx = araddr_latched[5:2];
                if (idx >= 0 && idx < 16) begin
                    s_axi_rdata <= mem[idx];
                    s_axi_rresp <= 2'b00;
                end else begin
                    s_axi_rdata <= 32'd0;
                    s_axi_rresp <= 2'b11;
                end
                s_axi_rvalid <= 1'b1;
                ar_seen <= 1'b0;
            end else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
        end
    end

endmodule
