# AMBA AXI4-Lite Write-Only Implementation

SystemVerilog implementation of a **Write-Only AMBA AXI4-Lite** Master (`m_axi`) and Slave (`s_axi`), exercising the Write Address (`AW`), Write Data (`W`), and Write Response (`B`) channels.

## Folder Structure

```
Write_Only/
├── README.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   └── timing_diagrams.md
├── src/                     # Existing RTL (unchanged)
│   ├── m_axi.sv
│   └── s_axi.sv
├── tb/                      # Existing testbench (unchanged)
│   └── tb_write_only.sv
├── sim/
│   ├── compile.do
│   ├── run.do
│   └── wave.do
└── results/
    └── waveforms/
```

## Key Features

- **Write Master (`m_axi`)**: On `i_wr`, asserts `m_axi_awvalid`, `m_axi_wvalid`, and `m_axi_bready`, driving `m_axi_awaddr`, `m_axi_wdata`, and `m_axi_wstrb`, then clears each channel independently upon handshake completion.
- **Write Slave (`s_axi`)**: Generates `s_axi_awready` and `s_axi_wready` pulses, captures address (`addr_in`/`valid_a`) and data (`data_in`/`valid_d`), writes `mem[0:15]` when both arrive, and returns `s_axi_bresp = 2'b00` (`OKAY`) for `addr_in <= 15` or `2'b11` (`DECERR`) for out-of-range addresses.
- **Testbench (`tb_write_only.sv`)**: Instantiates `m_axi` and `s_axi` directly and drives 10 randomized write transactions across addresses `0..20` (exercising both `OKAY` and `DECERR`).

## Running Simulation (QuestaSim / ModelSim)

From `Write_Only/sim/`:

```bash
# GUI mode with waveforms
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```
