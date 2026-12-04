# AMBA AXI4-Stream Architecture

## 1. System Overview

Unlike memory-mapped **AXI4-Lite** (which uses 5 address/data/response channels for CSR access), **AMBA AXI4-Stream** is a high-speed, unidirectional point-to-point streaming protocol with **no address channel**. It is designed for continuous packetized or unpacketized data pipelines.

The `axi4_stream_top` design forms a complete 3-stage streaming datapath:

```
  Local Stimulus                                                           Observation / Backpressure
  (src_valid/data)                                                         (sink_ready_en / sink_out_*)
        |                                                                            ^
        v                                                                            |
+-------------------+   src_to_fifo_if   +------------------+   fifo_to_sink_if   +-------------------+
| axi4_stream_source| =================> | axi4_stream_fifo | ==================> | axi4_stream_sink  |
+-------------------+   (AXI4-Stream)    +------------------+    (AXI4-Stream)    +-------------------+
```

## 2. Module Breakdown

### `axi4_stream_if.sv`
Defines the standard AXI4-Stream bus signals and three modports:
- `master`: Drives `tvalid`, `tdata`, `tkeep`, `tstrb`, `tlast`, `tid`, `tdest`, `tuser`; samples `tready`.
- `slave`: Drives `tready`; samples `tvalid` and all payload/sideband signals.
- `monitor`: Read-only access to all signals for passive checking and SVA assertions.

### `axi4_stream_source.sv`
- **Handshaking**: `src_ready = aresetn && (!m_axis.tvalid || m_axis.tready)`. When downstream `tready` is high, the source accepts a new local beat every clock cycle with zero idle bubbles.
- **Protocol Compliance**: On reset (`!aresetn`), `m_axis.tvalid` is cleared to `0`. Whenever `m_axis.tvalid && !m_axis.tready`, all output registers hold their values unchanged until `m_axis.tready` asserts.
- **Counters**: Increments `tx_beat_count` on every `tvalid && tready` and `tx_packet_count` when `tlast` is also high.

### `axi4_stream_fifo.sv`
- **Decoupling**: Isolates timing and absorbs burst/backpressure mismatches between source and sink.
- **FWFT Read Output**: `m_axis.tvalid = aresetn && !fifo_empty`, exposing `mem[rd_ptr]` immediately when non-empty.
- **No Combinational `TREADY` Path**: `s_axis.tready = aresetn && !fifo_full` depends strictly on registered FIFO count—never combinationally on downstream `m_axis.tready`.
- **Full Sideband Preservation**: Packs `{tlast, tuser, tdest, tid, tstrb, tkeep, tdata}` into each memory slot.

### `axi4_stream_sink.sv`
- **Registered Backpressure**: Registers `sink_ready_en` onto `s_axis.tready` on `posedge aclk`.
- **Beat Capture**: When `s_axis.tvalid && s_axis.tready` is sampled high, outputs a 1-cycle `out_valid` pulse along with the captured payload and updates `rx_beat_count` / `rx_packet_count`.

## 3. Verification & SVA Strategy

- **Protocol Assertions (`axi4_stream_sva.sv`)**: Instantiated on both `src_to_fifo_if` and `fifo_to_sink_if` inside `tb_top.sv` to continuously verify:
  - `TVALID == 0` during reset
  - `TVALID` persistence while `!TREADY`
  - Payload (`TDATA`, `TKEEP`, `TSTRB`, `TLAST`, `TID`, `TDEST`, `TUSER`) stability while `TVALID && !TREADY`
  - No `X`/`Z` on `TVALID` or active payloads
- **Scoreboard (`axi4_stream_tb.sv`)**: Maintains a SystemVerilog queue (`expected_q`) populated whenever `src_valid && src_ready` occurs and checked against `sink_out_*` whenever `sink_out_valid` pulses.
