# AMBA AXI4-Stream Protocol Implementation (SystemVerilog)

A clean, modular SystemVerilog implementation and self-checking verification environment for the **AMBA AXI4-Stream** protocol (ARM IHI 0051), built as a companion module to the AMBA AXI4-Lite project.

## Folder Structure

```
amba_axi4_stream/
│
├── README.md
│
├── docs/
│   ├── architecture.md
│   └── timing_diagrams.md
│
├── rtl/
│   ├── axi4_stream_if.sv
│   ├── axi4_stream_source.sv
│   ├── axi4_stream_sink.sv
│   ├── axi4_stream_fifo.sv
│   └── axi4_stream_top.sv
│
├── tb/
│   ├── tb_top.sv
│   ├── axi4_stream_tb.sv
│   ├── axi4_stream_tasks.sv
│   └── axi4_stream_sva.sv
│
├── sim/
│   ├── compile.do
│   ├── run.do
│   └── wave.do
│
├── results/
│   └── waveforms/
│
└── .gitignore
```

## Key Features

- **Parameterized `axi4_stream_if` Interface**: Supports configurable `DATA_WIDTH`, `USER_WIDTH`, `ID_WIDTH`, and `DEST_WIDTH` with `master`, `slave`, and `monitor` modports.
- **Zero-Bubble AXI4-Stream Source (`axi4_stream_source`)**: Converts local beat requests into fully compliant AXI4-Stream transfers, sustaining 100% single-cycle throughput while holding payload stable during backpressure.
- **Synchronous FWFT Stream FIFO (`axi4_stream_fifo`)**: Buffers full stream payloads (`TDATA`, `TKEEP`, `TSTRB`, `TLAST`, `TID`, `TDEST`, `TUSER`) with no combinational path from downstream `TREADY` to upstream `TREADY`.
- **Backpressure-Capable Sink (`axi4_stream_sink`)**: Drives registered `TREADY` via `sink_ready_en`, captures accepted beats, and tracks beat/packet statistics.
- **Self-Checking Testbench + SVA**: Includes a queue-based scoreboard, reusable task library, and protocol compliance assertions (`axi4_stream_sva`) attached to both internal links.

## Parameters (`axi4_stream_top`)

| Parameter    | Default | Description |
|--------------|---------|-------------|
| `DATA_WIDTH` | `32`    | Width of `TDATA` in bits (must be a multiple of 8) |
| `USER_WIDTH` | `1`     | Width of sideband `TUSER` signal |
| `ID_WIDTH`   | `4`     | Width of stream identifier `TID` |
| `DEST_WIDTH` | `4`     | Width of routing destination `TDEST` |
| `FIFO_DEPTH` | `16`    | Depth of internal synchronous stream FIFO (power of 2) |

## Verification Scenarios (`axi4_stream_tb`)

1. **Test 1 — Single-Beat Packet**: Verifies single-cycle `TLAST` framing and end-to-end data integrity.
2. **Test 2 — Multi-Beat Streaming**: Continuous 8-beat zero-wait-state streaming with `TUSER` start-of-frame marker.
3. **Test 3 — Partial `TKEEP` Framing**: Verifies partial byte-lane enable propagation (`4'b0011`) on the final beat.
4. **Test 4 — Backpressure & FIFO Saturation**: Stalls `sink_ready_en` until `fifo_full` asserts and `src_ready` backpressures the source, then drains all 20 beats in order.
5. **Test 5 — Randomized Streaming**: Variable-length packets with randomized inter-packet gaps and randomized downstream stalls.

## Running Simulation (QuestaSim / ModelSim)

From the `amba_axi4_stream/sim/` directory:

```bash
# GUI mode with waveform viewer
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```

Waveforms are dumped to `results/waveforms/axi4_stream.vcd` (and `.wlf` in QuestaSim).
