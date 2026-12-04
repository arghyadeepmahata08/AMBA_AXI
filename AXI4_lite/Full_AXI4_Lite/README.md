# Full AMBA AXI4-Lite Protocol (Read & Write)

Complete 5-channel **AMBA AXI4-Lite** Master and Slave memory implementation in Verilog, supporting independent concurrent read and write transactions, byte-lane write strobes (`WSTRB`), decoupled `AW`/`W` arrivals, and `OKAY` / `DECERR` response generation.

## Folder Structure

```
Full_AXI4_Lite/
├── README.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   └── timing_diagrams.md
├── srcs/                    # Existing RTL (unchanged)
│   ├── axi4_lite_master.v
│   ├── axi4_lite_slave.v
│   └── top.v
├── tb/                      # Existing testbench (unchanged)
│   └── tb.v
├── sim/
│   ├── compile.do
│   ├── run.do
│   └── wave.do
└── results/
    └── waveforms/
```

## Key Features

- **Full-Duplex Master (`axi4_lite_master`)**: Independent `wr_state` and `rd_state` FSMs (`IDLE`, `WAIT`, `RESP`) with `o_wbusy`/`o_wdone`/`o_wresp` and `o_rbusy`/`o_rdone`/`o_rdata`/`o_rresp` handshaking.
- **16-Word Byte-Addressable Slave (`axi4_lite_slave_mem`)**: Maps byte addresses `[5:2]` to 16×32-bit registers (`mem[0:15]`), supports decoupled `AW` and `W` channel arrivals (`aw_seen`, `w_seen`), applies `s_axi_wstrb[3:0]` byte enables, and returns `2'b00` (`OKAY`) or `2'b11` (`DECERR`).
- **Self-Checking Testbench (`tb.v`)**: Exercises `do_write` and `do_read` tasks and checks read-back data integrity.

## Running Simulation (QuestaSim / ModelSim)

From `Full_AXI4_Lite/sim/`:

```bash
# GUI mode with waveforms
vsim -do run.do

# Batch / CLI mode
vsim -c -do "do run.do; quit -f"
```
