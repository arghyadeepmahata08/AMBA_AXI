// -----------------------------------------------------------------------------
// Interface   : axi4_stream_if
// Description : Parameterized AMBA AXI4-Stream interface encapsulating all
//               standard data, framing, routing, and sideband signals.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

interface axi4_stream_if #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4
) (
    input logic aclk,
    input logic aresetn
);

    localparam int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1;

    // Handshake signals
    logic                  tvalid;
    logic                  tready;

    // Payload and framing signals
    logic [DATA_WIDTH-1:0] tdata;
    logic [KEEP_WIDTH-1:0] tkeep;
    logic [KEEP_WIDTH-1:0] tstrb;
    logic                  tlast;

    // Optional routing and sideband signals
    logic [ID_WIDTH-1:0]   tid;
    logic [DEST_WIDTH-1:0] tdest;
    logic [USER_WIDTH-1:0] tuser;

    // Master (Source) perspective
    modport master (
        input  aclk,
        input  aresetn,
        output tvalid,
        input  tready,
        output tdata,
        output tkeep,
        output tstrb,
        output tlast,
        output tid,
        output tdest,
        output tuser
    );

    // Slave (Sink) perspective
    modport slave (
        input  aclk,
        input  aresetn,
        input  tvalid,
        output tready,
        input  tdata,
        input  tkeep,
        input  tstrb,
        input  tlast,
        input  tid,
        input  tdest,
        input  tuser
    );

    // Passive monitor / SVA perspective
    modport monitor (
        input aclk,
        input aresetn,
        input tvalid,
        input tready,
        input tdata,
        input tkeep,
        input tstrb,
        input tlast,
        input tid,
        input tdest,
        input tuser
    );

endinterface
