# AMBA AXI4-Lite Protocol Projects

Progressive Verilog and SystemVerilog implementations of the **AMBA AXI4-Lite** memory-mapped protocol, organized into three standalone sub-projects: **Read-Only**, **Write-Only**, and **Full AXI4-Lite**.

---

## Sub-Projects Overview

| Folder | Language | Channels Implemented | Description |
|---|---|---|---|
| [`Read_Only/`](./Read_Only/README.md) | SystemVerilog | `AR`, `R` | Read master (`p_m_axi`), 16-word preloaded read slave (`p_s_axi`), and `top` wrapper |
| [`Write_Only/`](./Write_Only/README.md) | SystemVerilog | `AW`, `W`, `B` | Write master (`m_axi`) and 16-word write slave (`s_axi`) |
| [`Full_AXI4_Lite/`](./Full_AXI4_Lite/README.md) | Verilog | `AW`, `W`, `B`, `AR`, `R` | Full-duplex master (`axi4_lite_master`), byte-strobe slave (`axi4_lite_slave_mem`), and `top_axi4_lite` |

---

## Folder Structure

```
AXI4_lite/
├── README.md
│
├── Read_Only/
│   ├── README.md
│   ├── docs/                # architecture.md, timing_diagrams.md
│   ├── src/                 # p_m_axi.sv, p_s_axi.sv, top_read_only.sv
│   ├── tb/                  # tb_read_only.sv
│   ├── sim/                 # compile.do, run.do, wave.do
│   └── results/waveforms/
│
├── Write_Only/
│   ├── README.md
│   ├── docs/                # architecture.md, timing_diagrams.md
│   ├── src/                 # m_axi.sv, s_axi.sv
│   ├── tb/                  # tb_write_only.sv
│   ├── sim/                 # compile.do, run.do, wave.do
│   └── results/waveforms/
│
└── Full_AXI4_Lite/
    ├── README.md
    ├── docs/                # architecture.md, timing_diagrams.md
    ├── srcs/                # axi4_lite_master.v, axi4_lite_slave.v, top.v
    ├── tb/                  # tb.v
    ├── sim/                 # compile.do, run.do, wave.do
    └── results/waveforms/
```

---

## Essential AXI4-Lite Signals

All transfers follow the `VALID && READY` handshake on the rising edge of the clock (`i_clk` / `m_axi_aclk`) with active-low reset (`i_resetn` / `m_axi_aresetn`).

| Channel | Direction | Signals | Purpose |
|---|---|---|---|
| **Global** | System → All | `ACLK`, `ARESETn` | System clock and active-low synchronous reset |
| **Write Address (`AW`)** | Master → Slave | `AWVALID`, `AWREADY`, `AWADDR[31:0]` | Target write address and handshake |
| **Write Data (`W`)** | Master → Slave | `WVALID`, `WREADY`, `WDATA[31:0]`, `WSTRB[3:0]` | 32-bit write payload and byte-lane write enables |
| **Write Response (`B`)** | Slave → Master | `BVALID`, `BREADY`, `BRESP[1:0]` | Write completion status |
| **Read Address (`AR`)** | Master → Slave | `ARVALID`, `ARREADY`, `ARADDR[31:0]` | Target read address and handshake |
| **Read Data (`R`)** | Slave → Master | `RVALID`, `RREADY`, `RDATA[31:0]`, `RRESP[1:0]` | 32-bit read data and read status |

### Response Codes (`BRESP` / `RRESP`)
- `2'b00` (**OKAY**): Valid access within the slave's 16-word memory range (`0..15` word index).
- `2'b11` (**DECERR**): Out-of-range / unmapped address decode error.

---

## How to Simulate (QuestaSim / ModelSim)

Change into the `sim/` folder of the sub-project you want to verify (e.g., `Full_AXI4_Lite/sim/`):

```bash
# GUI mode with waveform layout
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```
