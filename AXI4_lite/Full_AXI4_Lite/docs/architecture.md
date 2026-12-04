# Full AXI4-Lite Architecture

## 1. System Topology (`top_axi4_lite`)

`top_axi4_lite` connects a single `axi4_lite_master` (`u_master`) to a single `axi4_lite_slave_mem` (`u_slave`) over all 5 AMBA AXI4-Lite channels:

- **Write Address (`AW`)**: `awvalid`, `awready`, `awaddr[31:0]`
- **Write Data (`W`)**: `wvalid`, `wready`, `wdata[31:0]`, `wstrb[3:0]`
- **Write Response (`B`)**: `bvalid`, `bready`, `bresp[1:0]`
- **Read Address (`AR`)**: `arvalid`, `arready`, `araddr[31:0]`
- **Read Data (`R`)**: `rvalid`, `rready`, `rdata[31:0]`, `rresp[1:0]`

## 2. Master Microarchitecture (`axi4_lite_master.v`)

The master splits control into two orthogonal 3-state FSMs so reads and writes can execute concurrently without blocking each other:

1. **Write FSM (`wr_state`)**:
   - `WR_IDLE`: Waits for `i_wr`. Latches `i_waddr`, `i_wdata`, `i_wstrb`, asserts `m_axi_awvalid`, `m_axi_wvalid`, `m_axi_bready`, and `o_wbusy`.
   - `WR_WAIT`: Independently clears `m_axi_awvalid` on `awvalid && awready` and `m_axi_wvalid` on `wvalid && wready`. On `bvalid && bready`, latches `m_axi_bresp` into `o_wresp`, pulses `o_wdone`, clears `m_axi_bready`, and enters `WR_RESP`.
   - `WR_RESP`: Deasserts `o_wdone` and returns to `WR_IDLE`.
2. **Read FSM (`rd_state`)**:
   - `RD_IDLE`: Waits for `i_rd`. Latches `i_raddr`, asserts `m_axi_arvalid` and `o_rbusy`.
   - `RD_WAIT`: Clears `m_axi_arvalid` on `arvalid && arready`, asserts `m_axi_rready` when `m_axi_rvalid` is observed, and captures `o_rdata` / `o_rresp` + pulses `o_rdone` on `rvalid && rready`.
   - `RD_RESP`: Returns to `RD_IDLE`.

## 3. Slave Microarchitecture (`axi4_lite_slave_mem.v`)

- **Memory Initialization**: On active-low reset (`!i_resetn`), `mem[0:15]` initializes to `mem[i] = i * 5`.
- **Decoupled Write Capture**: Separate latches (`awaddr_latched`/`aw_seen` and `wdata_latched`/`wstrb_latched`/`w_seen`) handle `AW` arriving before `W`, `W` arriving before `AW`, or simultaneous arrival.
- **Address Decoding & Byte Strobes**: Word index `idx = awaddr_latched[5:2]` (or `araddr_latched[5:2]`). Valid indices `0..15` update selected byte lanes via `wstrb_latched[3:0]` and return `2'b00` (`OKAY`); out-of-range indices return `2'b11` (`DECERR`).
- **Response Handshakes**: `s_axi_bvalid` and `s_axi_rvalid` remain asserted until `s_axi_bvalid && s_axi_bready` or `s_axi_rvalid && s_axi_rready` complete.
