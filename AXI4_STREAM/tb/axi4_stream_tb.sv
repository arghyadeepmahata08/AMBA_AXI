// -----------------------------------------------------------------------------
// Module      : axi4_stream_tb
// Description : Self-checking SystemVerilog testbench for axi4_stream_top.
//               Exercises single-beat packets, multi-beat streaming, partial
//               TKEEP, FIFO full backpressure, and randomized burst traffic.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module axi4_stream_tb #(
    parameter int DATA_WIDTH = 32,
    parameter int USER_WIDTH = 1,
    parameter int ID_WIDTH   = 4,
    parameter int DEST_WIDTH = 4,
    parameter int FIFO_DEPTH = 16,
    parameter int KEEP_WIDTH = (DATA_WIDTH >= 8) ? (DATA_WIDTH / 8) : 1
) (
    input  logic                        aclk,
    output logic                        aresetn,

    // Source user interface
    output logic                        src_valid,
    input  logic                        src_ready,
    output logic [DATA_WIDTH-1:0]       src_data,
    output logic [KEEP_WIDTH-1:0]       src_keep,
    output logic                        src_last,
    output logic [ID_WIDTH-1:0]         src_id,
    output logic [DEST_WIDTH-1:0]       src_dest,
    output logic [USER_WIDTH-1:0]       src_user,

    // Sink control & observation
    output logic                        sink_ready_en,
    input  logic                        sink_out_valid,
    input  logic [DATA_WIDTH-1:0]       sink_out_data,
    input  logic [KEEP_WIDTH-1:0]       sink_out_keep,
    input  logic [KEEP_WIDTH-1:0]       sink_out_strb,
    input  logic                        sink_out_last,
    input  logic [ID_WIDTH-1:0]         sink_out_id,
    input  logic [DEST_WIDTH-1:0]       sink_out_dest,
    input  logic [USER_WIDTH-1:0]       sink_out_user,

    // Status & counters
    input  logic                        fifo_full,
    input  logic                        fifo_empty,
    input  logic [$clog2(FIFO_DEPTH):0] fifo_count,
    input  logic [31:0]                 tx_beat_count,
    input  logic [31:0]                 tx_packet_count,
    input  logic [31:0]                 rx_beat_count,
    input  logic [31:0]                 rx_packet_count
);

    typedef struct {
        logic [DATA_WIDTH-1:0] data;
        logic [KEEP_WIDTH-1:0] keep;
        logic                  last;
        logic [ID_WIDTH-1:0]   id;
        logic [DEST_WIDTH-1:0] dest;
        logic [USER_WIDTH-1:0] user;
    } axis_beat_t;

    axis_beat_t expected_q[$];
    int         error_count = 0;
    int         checked_beats = 0;

    // Include reusable stimulus tasks
    `include "axi4_stream_tasks.sv"

    // -------------------------------------------------------------------------
    // Passive Scoreboard Checker
    // -------------------------------------------------------------------------
    always @(posedge aclk) begin
        if (aresetn && sink_out_valid) begin
            if (expected_q.size() == 0) begin
                $error("[SCOREBOARD] Unexpected beat received at sink! data=0x%08h last=%0b",
                       sink_out_data, sink_out_last);
                error_count++;
            end else begin
                axis_beat_t exp;
                exp = expected_q.pop_front();
                checked_beats++;

                if (sink_out_data !== exp.data ||
                    sink_out_keep !== exp.keep ||
                    sink_out_strb !== exp.keep ||
                    sink_out_last !== exp.last ||
                    sink_out_id   !== exp.id   ||
                    sink_out_dest !== exp.dest ||
                    sink_out_user !== exp.user) begin
                    $error("[SCOREBOARD] MISMATCH @ beat %0d | Exp(data=%h keep=%b last=%b id=%h dest=%h user=%b) != Got(data=%h keep=%b last=%b id=%h dest=%h user=%b)",
                           checked_beats,
                           exp.data, exp.keep, exp.last, exp.id, exp.dest, exp.user,
                           sink_out_data, sink_out_keep, sink_out_last, sink_out_id, sink_out_dest, sink_out_user);
                    error_count++;
                end
            end
        end
    end

    // -------------------------------------------------------------------------
    // Main Directed + Constrained-Random Test Sequence
    // -------------------------------------------------------------------------
    initial begin
        $display("=================================================================");
        $display(" Starting AMBA AXI4-Stream Verification Testbench");
        $display(" DATA_WIDTH=%0d, FIFO_DEPTH=%0d", DATA_WIDTH, FIFO_DEPTH);
        $display("=================================================================");

        apply_reset(5);
        sink_ready_en <= 1'b1;
        @(posedge aclk);

        // ---------------------------------------------------------------------
        // Test 1: Single-Beat Packet Transfer
        // ---------------------------------------------------------------------
        $display("[TEST 1] Single-beat packet transfer...");
        send_packet(.num_beats(1), .base_data(32'hCAFE_0001), .id(4'h1), .dest(4'h3));
        wait_for_drain();

        // ---------------------------------------------------------------------
        // Test 2: Continuous Multi-Beat Packet Transfer (Zero-Wait-State)
        // ---------------------------------------------------------------------
        $display("[TEST 2] Multi-beat (8-beat) packet transfer...");
        send_packet(.num_beats(8), .base_data(32'h1000_0000), .id(4'h2), .dest(4'h5));
        wait_for_drain();

        // ---------------------------------------------------------------------
        // Test 3: Partial TKEEP Byte-Lane Preservation
        // ---------------------------------------------------------------------
        $display("[TEST 3] Multi-beat packet with partial TKEEP on TLAST...");
        send_packet(
            .num_beats(4),
            .base_data(32'hABCD_0000),
            .last_keep(KEEP_WIDTH'(4'b0011)),
            .id       (ID_WIDTH'(4)),
            .dest     (DEST_WIDTH'(7))
        );
        wait_for_drain();

        // ---------------------------------------------------------------------
        // Test 4: Downstream Backpressure & FIFO Fill/Drain Stress
        // ---------------------------------------------------------------------
        $display("[TEST 4] Downstream backpressure (filling FIFO to full)...");
        sink_ready_en <= 1'b0;
        @(posedge aclk);

        // Send 20 beats while sink is stalled (FIFO_DEPTH=16 + 1 source register = 17, 18th stalls src_ready)
        fork
            begin
                send_packet(.num_beats(20), .base_data(32'hDEAD_0000), .id(4'hA), .dest(4'hB));
            end
            begin
                // Hold sink stalled until FIFO reaches full
                wait (fifo_full == 1'b1);
                repeat (6) @(posedge aclk);
                $display("         FIFO full observed (count=%0d, src_ready=%0b). Releasing sink_ready_en...",
                         fifo_count, src_ready);
                sink_ready_en <= 1'b1;
            end
        join
        wait_for_drain(300);

        // ---------------------------------------------------------------------
        // Test 5: Randomized Burst Streaming with Random Backpressure
        // ---------------------------------------------------------------------
        $display("[TEST 5] Randomized multi-packet streaming with random backpressure...");
        fork
            begin
                for (int pkt = 0; pkt < 6; pkt++) begin
                    int pkt_len;
                    pkt_len = $urandom_range(2, 10);
                    send_packet(
                        .num_beats      (pkt_len),
                        .base_data      (32'h0),
                        .use_random_data(1'b1),
                        .last_keep      (KEEP_WIDTH'(4'b0111)),
                        .id             (ID_WIDTH'(pkt)),
                        .dest           (DEST_WIDTH'(15 - pkt))
                    );
                    // Random inter-packet idle gap
                    repeat ($urandom_range(0, 3)) @(posedge aclk);
                end
            end
            begin
                // Toggle sink_ready_en randomly while random packets are flowing
                repeat (80) begin
                    sink_ready_en <= ($urandom_range(0, 99) < 65);
                    @(posedge aclk);
                end
                sink_ready_en <= 1'b1;
            end
        join
        wait_for_drain(400);

        // ---------------------------------------------------------------------
        // Final Summary & Pass/Fail Verdict
        // ---------------------------------------------------------------------
        $display("-----------------------------------------------------------------");
        $display(" Summary: TX Beats=%0d, RX Beats=%0d | TX Pkts=%0d, RX Pkts=%0d",
                 tx_beat_count, rx_beat_count, tx_packet_count, rx_packet_count);
        $display(" Checked Beats=%0d | Scoreboard Errors=%0d", checked_beats, error_count);
        $display("-----------------------------------------------------------------");

        if (error_count == 0 &&
            tx_beat_count == rx_beat_count &&
            tx_packet_count == rx_packet_count &&
            checked_beats == tx_beat_count) begin
            $display("RESULT: ALL AXI4-STREAM TESTS PASSED!");
        end else begin
            $fatal(1, "RESULT: AXI4-STREAM VERIFICATION FAILED!");
        end

        $finish;
    end

endmodule
