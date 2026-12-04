// -----------------------------------------------------------------------------
// Module      : axi4_stream_sva
// Description : SystemVerilog Assertions (SVA) protocol checker for AMBA
//               AXI4-Stream interfaces. Verifies reset behavior, TVALID
//               persistence, payload stability under backpressure, and X-safety.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_sva #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1,
    parameter string IF_NAME = "AXIS_IF"
) (
    input logic                  aclk,
    input logic                  aresetn,
    input logic                  tvalid,
    input logic                  tready,
    input logic [DATA_WIDTH-1:0] tdata,
    input logic [KEEP_WIDTH-1:0] tkeep,
    input logic [KEEP_WIDTH-1:0] tstrb,
    input logic                  tlast,
    input logic [ID_WIDTH-1:0]   tid,
    input logic [DEST_WIDTH-1:0] tdest,
    input logic [USER_WIDTH-1:0] tuser
);

    // -------------------------------------------------------------------------
    // 1. TVALID must be LOW during reset
    // -------------------------------------------------------------------------
    property p_reset_tvalid_low;
        @(posedge aclk) !aresetn |-> (tvalid === 1'b0);
    endproperty

    ap_reset_tvalid_low : assert property (p_reset_tvalid_low)
        else $error("[%s][SVA] TVALID is not LOW during reset!", IF_NAME);

    // -------------------------------------------------------------------------
    // 2. TVALID must remain asserted until TREADY is sampled HIGH
    // -------------------------------------------------------------------------
    property p_tvalid_stable_until_tready;
        @(posedge aclk) disable iff (!aresetn)
        (tvalid && !tready) |=> tvalid;
    endproperty

    ap_tvalid_stable : assert property (p_tvalid_stable_until_tready)
        else $error("[%s][SVA] TVALID deasserted before TREADY handshake!", IF_NAME);

    // -------------------------------------------------------------------------
    // 3. Payload and sideband signals must remain stable while waiting for TREADY
    // -------------------------------------------------------------------------
    property p_payload_stable_until_tready;
        @(posedge aclk) disable iff (!aresetn)
        (tvalid && !tready) |=> (
            $stable(tdata) &&
            $stable(tkeep) &&
            $stable(tstrb) &&
            $stable(tlast) &&
            $stable(tid)   &&
            $stable(tdest) &&
            $stable(tuser)
        );
    endproperty

    ap_payload_stable : assert property (p_payload_stable_until_tready)
        else $error("[%s][SVA] Payload/sideband changed while TVALID && !TREADY!", IF_NAME);

    // -------------------------------------------------------------------------
    // 4. Control and active payload signals must not contain X/Z after reset
    // -------------------------------------------------------------------------
    property p_tvalid_known;
        @(posedge aclk) disable iff (!aresetn)
        !$isunknown(tvalid);
    endproperty

    ap_tvalid_known : assert property (p_tvalid_known)
        else $error("[%s][SVA] TVALID is X/Z after reset!", IF_NAME);

    property p_active_payload_known;
        @(posedge aclk) disable iff (!aresetn)
        tvalid |-> (!$isunknown(tdata) && !$isunknown(tkeep) && !$isunknown(tlast));
    endproperty

    ap_active_payload_known : assert property (p_active_payload_known)
        else $error("[%s][SVA] Active TDATA/TKEEP/TLAST contains X/Z!", IF_NAME);

    // -------------------------------------------------------------------------
    // Functional Cover Properties
    // -------------------------------------------------------------------------
    cp_handshake    : cover property (@(posedge aclk) disable iff (!aresetn) (tvalid && tready));
    cp_backpressure : cover property (@(posedge aclk) disable iff (!aresetn) (tvalid && !tready));
    cp_tlast        : cover property (@(posedge aclk) disable iff (!aresetn) (tvalid && tready && tlast));

endmodule
