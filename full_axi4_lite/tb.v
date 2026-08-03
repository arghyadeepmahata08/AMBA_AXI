`timescale 1ns / 1ps

// -----------------------------------------------------------------------------
// Example self-checking testbench.
// -----------------------------------------------------------------------------
module tb;
    reg         clk = 0;
    reg         resetn = 0;
    reg         wr = 0;
    reg         rd = 0;
    reg [31:0]  waddr = 0;
    reg [31:0]  wdata = 0;
    reg [3:0]   wstrb = 4'hF;
    reg [31:0]  raddr = 0;

    wire        wbusy, wdone;
    wire [1:0]  wresp;
    wire        rbusy, rdone;
    wire [31:0] rdata;
    wire [1:0]  rresp;

    top_axi4_lite dut (
        .i_clk   (clk),
        .i_resetn(resetn),
        .i_wr    (wr),
        .i_rd    (rd),
        .i_waddr (waddr),
        .i_wdata (wdata),
        .i_wstrb (wstrb),
        .i_raddr (raddr),
        .o_wbusy (wbusy),
        .o_wdone (wdone),
        .o_wresp (wresp),
        .o_rbusy (rbusy),
        .o_rdone (rdone),
        .o_rdata (rdata),
        .o_rresp (rresp)
    );

    always #5 clk = ~clk;

    task automatic do_write(input [31:0] addr, input [31:0] data, input [3:0] strobe);
    begin
        @(posedge clk);
        waddr <= addr;
        wdata <= data;
        wstrb <= strobe;
        wr    <= 1'b1;
        @(posedge clk);
        wr    <= 1'b0;
        wait (wdone == 1'b1);
        @(posedge clk);
        if (wresp != 2'b00) $fatal(1, "WRITE failed: addr=%h resp=%b", addr, wresp);
    end
    endtask

    task automatic do_read(input [31:0] addr, output [31:0] data);
    begin
        @(posedge clk);
        raddr <= addr;
        rd    <= 1'b1;
        @(posedge clk);
        rd    <= 1'b0;
        wait (rdone == 1'b1);
        data = rdata;
        @(posedge clk);
        if (rresp != 2'b00) $fatal(1, "READ failed: addr=%h resp=%b", addr, rresp);
    end
    endtask

    reg [31:0] rd_back;

    initial begin
        repeat (4) @(posedge clk);
        resetn <= 1'b0;
        repeat (3) @(posedge clk);
        resetn <= 1'b1;

        do_write(32'h0000_0000, 32'h1111_2222, 4'hF);
        do_write(32'h0000_0004, 32'hAAAA_BBBB, 4'hF);
        do_read (32'h0000_0000, rd_back);
        if (rd_back !== 32'h1111_2222) $fatal(1, "Mismatch at 0x0: got %h", rd_back);
        do_read (32'h0000_0004, rd_back);
        if (rd_back !== 32'hAAAA_BBBB) $fatal(1, "Mismatch at 0x4: got %h", rd_back);

        $display("AXI4-Lite basic read/write test PASSED");
        $finish;
    end
endmodule