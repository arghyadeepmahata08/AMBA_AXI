# AMBA AXI Protocol Projects

Hardware design and verification implementations of the **AMBA AXI4-Lite** and **AMBA AXI4-Stream** protocols in Verilog and SystemVerilog.

---

## Projects Included

| Project | Folder | Protocol Type | Key Modules |
|---|---|---|---|
| **AXI4-Lite** | [`AXI4_lite/`](./AXI4_lite/README.md) | Memory-mapped (single-beat CSR/register access) | `Read_Only`, `Write_Only`, `Full_AXI4_Lite` |
| **AXI4-Stream** | [`AXI4_STREAM/`](./AXI4_STREAM/README.md) | High-speed unidirectional streaming (no address channel) | `axi4_stream_source`, `axi4_stream_fifo`, `axi4_stream_sink`, `axi4_stream_top` |

---

## Repository Structure

```
AMBA_AXI/
├── README.md
├── AXI4_lite/
│   ├── README.md
│   ├── Read_Only/           # Read-only AXI4-Lite (AR + R channels)
│   ├── Write_Only/          # Write-only AXI4-Lite (AW + W + B channels)
│   └── Full_AXI4_Lite/      # Full 5-channel AXI4-Lite (Read + Write)
│
└── AXI4_STREAM/             # AXI4-Stream pipeline (Source -> FIFO -> Sink)
    ├── README.md
    ├── docs/                # Architecture and timing diagrams
    ├── rtl/                 # SystemVerilog interface, RTL modules, and top
    ├── tb/                  # Testbench, tasks, and SVA protocol checker
    ├── sim/                 # QuestaSim/ModelSim .do scripts
    └── results/waveforms/   # Simulation waveforms
```

---

## Protocol Comparison & Essential Signals

### 1. AMBA AXI4-Lite (Memory-Mapped)
Used for low-throughput register/memory reads and writes over **5 independent channels**:
- **Write Address (`AW`)**: `AWVALID`, `AWREADY`, `AWADDR`
- **Write Data (`W`)**: `WVALID`, `WREADY`, `WDATA`, `WSTRB`
- **Write Response (`B`)**: `BVALID`, `BREADY`, `BRESP` (`2'b00` OKAY, `2'b11` DECERR)
- **Read Address (`AR`)**: `ARVALID`, `ARREADY`, `ARADDR`
- **Read Data (`R`)**: `RVALID`, `RREADY`, `RDATA`, `RRESP`

### 2. AMBA AXI4-Stream (Packet Streaming)
Used for continuous unidirectional data movement without addresses:
- **Handshake**: `TVALID`, `TREADY` (transfer occurs on `ACLK` rising edge when `TVALID && TREADY`)
- **Payload & Framing**: `TDATA`, `TKEEP`, `TSTRB`, `TLAST`
- **Routing / Sideband**: `TID`, `TDEST`, `TUSER`

---

## How to Simulate (QuestaSim / ModelSim)

Navigate to the `sim/` folder of any project and run:

```bash
# GUI mode with waveform viewer
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```
