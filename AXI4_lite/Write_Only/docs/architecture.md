# AXI4-Lite Write-Only Architecture

## 1. System Topology

`tb_write_only.sv` connects `m_axi dut_m_axi` directly to `s_axi dut_s_axi` across the 3 AXI4-Lite write channels:

- **Write Address Channel (`AW`)**: `awvalid`, `awready`, `awaddr[31:0]`
- **Write Data Channel (`W`)**: `wvalid`, `wready`, `wdata[31:0]`, `strb[3:0]`
- **Write Response Channel (`B`)**: `bvalid`, `bready`, `resp[1:0]`

## 2. Master Operation (`m_axi.sv`)

- When `i_wr` is asserted (and `m_axi_bready == 0`), the master asserts `m_axi_awvalid <= 1'b1`, `m_axi_wvalid <= 1'b1`, `m_axi_bready <= 1'b1`, and latches `i_addrin`, `i_din`, and `i_strb`.
- While `m_axi_bready` is high:
  - Clears `m_axi_awvalid` when `m_axi_awready` is asserted.
  - Clears `m_axi_wvalid` when `m_axi_wready` is asserted.
  - Clears `m_axi_bready` when `m_axi_bvalid` is asserted.

## 3. Slave Operation (`s_axi.sv`)

- **Ready Generation**: Asserts `s_axi_awready` for 1 cycle on `s_axi_awvalid` and `s_axi_wready` for 1 cycle on `s_axi_wvalid`.
- **Address & Data Capture**: Latches `addr_in <= s_axi_awaddr` (`valid_a <= 1'b1`) and `data_in <= s_axi_wdata` (`valid_d <= 1'b1`). Clears both flags on `s_axi_bvalid`.
- **Memory Write & Response**:
  - When `valid_a && valid_d && addr_in <= 15`, updates `mem[addr_in] <= data_in` and asserts `s_axi_bvalid <= 1'b1` with `s_axi_bresp <= 2'b00` (`OKAY`).
  - When `valid_a && valid_d && addr_in > 15`, skips memory write and asserts `s_axi_bvalid <= 1'b1` with `s_axi_bresp <= 2'b11` (`DECERR`).
