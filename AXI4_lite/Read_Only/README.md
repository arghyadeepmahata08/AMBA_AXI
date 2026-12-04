# AMBA AXI4-Lite Read-Only Implementation

SystemVerilog implementation of a **Read-Only AMBA AXI4-Lite** Master (`p_m_axi`), Slave (`p_s_axi`), and Top wrapper (`top`), exercising the Read Address (`AR`) and Read Data (`R`) channels.

## Folder Structure

```
Read_Only/
├── README.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   └── timing_diagrams.md
├── src/                     # Existing RTL (unchanged)
│   ├── p_m_axi.sv
│   ├── p_s_axi.sv
│   └── top_read_only.sv
├── tb/                      # Existing testbench (unchanged)
│   └── tb_read_only.sv
├── sim/
│   ├── compile.do
│   ├── run.do
│   └── wave.do
└── results/
    └── waveforms/
```

## Key Features

- **Read Master (`p_m_axi`)**: Triggers a read transaction when `i_wr == 1'b0`, drives `m_axi_arvalid` and `m_axi_araddr`, tracks pending response via `wait_for_rdata`, asserts `m_axi_rready` on `m_axi_rvalid`, and latches `o_rdata` / `o_resp`.
- **Read Slave (`p_s_axi`)**: Preloads 16×32-bit words (`mem[i] = i * 5`) on reset, implements a 3-state read FSM (`0 -> 1 -> 2`), checks address range `araddr <= 15` (`OKAY` vs `DECERR`), and drives `s_axi_rdata` / `s_axi_rresp` when `s_axi_rvalid` is high.
- **Testbench (`tb_read_only.sv`)**: Issues 10 randomized read addresses in `[0:15]`.

## Running Simulation (QuestaSim / ModelSim)

From `Read_Only/sim/`:

```bash
# GUI mode with waveforms
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```
