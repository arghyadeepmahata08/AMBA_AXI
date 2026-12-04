// -----------------------------------------------------------------------------
// File        : axi4_stream_tasks.sv
// Description : Reusable task library for driving AXI4-Stream stimulus,
//               controlling downstream backpressure, and waiting for drain.
//               Included directly inside axi4_stream_tb.
// -----------------------------------------------------------------------------

// Apply active-low reset for a specified number of clock cycles
task automatic apply_reset(input int rst_cycles = 4);
    aresetn       <= 1'b0;
    src_valid     <= 1'b0;
    src_data      <= '0;
    src_keep      <= '0;
    src_last      <= 1'b0;
    src_id        <= '0;
    src_dest      <= '0;
    src_user      <= '0;
    sink_ready_en <= 1'b0;
    expected_q.delete();

    repeat (rst_cycles) @(posedge aclk);
    aresetn <= 1'b1;
    @(posedge aclk);
endtask

// Drive a single AXI4-Stream beat into the source and push expected record
task automatic send_beat(
    input logic [DATA_WIDTH-1:0] data,
    input logic [KEEP_WIDTH-1:0] keep,
    input logic                  last,
    input logic [ID_WIDTH-1:0]   id   = '0,
    input logic [DEST_WIDTH-1:0] dest = '0,
    input logic [USER_WIDTH-1:0] user = '0
);
    axis_beat_t exp_beat;

    src_valid <= 1'b1;
    src_data  <= data;
    src_keep  <= keep;
    src_last  <= last;
    src_id    <= id;
    src_dest  <= dest;
    src_user  <= user;

    // Wait until the beat is accepted on a rising clock edge
    do begin
        @(posedge aclk);
    end while (!src_ready);

    exp_beat.data = data;
    exp_beat.keep = keep;
    exp_beat.last = last;
    exp_beat.id   = id;
    exp_beat.dest = dest;
    exp_beat.user = user;
    expected_q.push_back(exp_beat);
endtask

// Deassert source valid cleanly after completing a burst/packet
task automatic stop_source();
    src_valid <= 1'b0;
    src_last  <= 1'b0;
endtask

// Send a multi-beat packet (back-to-back beats with optional idle gap at end)
task automatic send_packet(
    input int                  num_beats,
    input logic [31:0]         base_data,
    input bit                  use_random_data = 1'b0,
    input logic [KEEP_WIDTH-1:0] last_keep     = {KEEP_WIDTH{1'b1}},
    input logic [ID_WIDTH-1:0] id              = 4'h1,
    input logic [DEST_WIDTH-1:0] dest          = 4'h2
);
    logic [DATA_WIDTH-1:0] beat_data;
    logic [KEEP_WIDTH-1:0] beat_keep;
    logic                  beat_last;
    logic [USER_WIDTH-1:0] beat_user;

    for (int i = 0; i < num_beats; i++) begin
        beat_data = use_random_data ? $urandom() : (base_data + i);
        beat_last = (i == (num_beats - 1));
        beat_keep = beat_last ? last_keep : {KEEP_WIDTH{1'b1}};
        beat_user = (i == 0) ? {{(USER_WIDTH-1){1'b0}}, 1'b1} : '0; // SOF marker on beat 0

        send_beat(beat_data, beat_keep, beat_last, id, dest, beat_user);
    end
    stop_source();
endtask

// Wait until all expected beats have been received by the sink
task automatic wait_for_drain(input int timeout_cycles = 200);
    int wait_cnt = 0;
    while ((expected_q.size() > 0 || !fifo_empty) && (wait_cnt < timeout_cycles)) begin
        @(posedge aclk);
        wait_cnt++;
    end

    if (expected_q.size() > 0) begin
        $error("[TB] Timeout waiting for scoreboard drain! Remaining beats: %0d", expected_q.size());
        error_count++;
    end
    // Allow one extra cycle for counters to settle
    @(posedge aclk);
endtask
