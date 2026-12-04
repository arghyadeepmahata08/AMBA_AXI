# AXI4-Lite Read-Only Architecture

## 1. System Topology (`top`)

`top` (defined in `src/top_read_only.sv`) instantiates `p_m_axi mdut` and `p_s_axi sdut`, connecting the two AXI4-Lite read channels:

- **Read Address Channel (`AR`)**: `m_axi_arvalid`, `m_axi_arready`, `m_axi_araddr[31:0]`
- **Read Data Channel (`R`)**: `m_axi_rvalid`, `m_axi_rready`, `m_axi_rdata[31:0]`, `m_axi_rresp[1:0]`

## 2. Master Operation (`p_m_axi.sv`)

- Initiates a read when `i_wr == 1'b0` and `wait_for_rdata == 1'b0`, asserting `m_axi_arvalid <= 1'b1` and capturing `m_axi_araddr <= i_addrin`.
- Sets `wait_for_rdata <= 1'b1` while `m_axi_arvalid` is active; deasserts `m_axi_arvalid` and `m_axi_araddr` once `m_axi_arready` is sampled high.
- Asserts `m_axi_rready <= 1'b1` for 1 cycle when `m_axi_rvalid` is observed.
- On `m_axi_rvalid && m_axi_rready`, latches `o_rdata <= m_axi_rdata`, `o_resp <= m_axi_rresp`, and clears `wait_for_rdata`.

## 3. Slave Operation (`p_s_axi.sv`)

- **Memory Array**: `reg [31:0] mem [15:0]` initialized on reset (`!s_axi_aresetn`) with `mem[i] <= i * 5`.
- **AR Handshake**: Pulses `s_axi_arready` for 1 cycle when `s_axi_arvalid` arrives.
- **3-State Read FSM (`state`)**:
  - `State 0`: Waits for `s_axi_arvalid`, latches `araddr <= s_axi_araddr`, advances to `State 1`.
  - `State 1`: Reads `rdata <= mem[araddr]`, advances to `State 2`.
  - `State 2`: Sets `data_ready <= 1'b1` (triggering `s_axi_rvalid <= 1'b1`). Returns to `State 0` and clears `data_ready` once `s_axi_rready` is sampled high.
- **Response Decode**: Drives `2'b00` (`OKAY`) if `araddr <= 15`, otherwise `2'b11` (`DECERR`).
