# Full AXI4-Lite Timing Diagrams

## 1. Write Transaction Flow

```
i_clk       : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_
i_wr        : ___/‾‾‾\_________________________
m_axi_awvalid: _______/‾‾‾‾‾‾‾\________________
m_axi_awready: ___________/‾‾‾\________________
m_axi_wvalid : _______/‾‾‾‾‾‾‾\________________
m_axi_wready : ___________/‾‾‾\________________
s_axi_bvalid : ___________________/‾‾‾\________
m_axi_bready : _______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\________
o_wdone      : _______________________/‾‾‾\____
                  |   |   |   |   |   |
                  |   |   |   |   +--- B handshake (o_wdone pulses)
                  |   |   |   +------- Slave writes mem[idx], drives bvalid=1
                  |   |   +----------- AW & W handshakes complete
                  |   +--------------- Master drives AW/W channels
                  +------------------- Local write request sampled
```

## 2. Read Transaction Flow

```
i_clk       : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_
i_rd        : ___/‾‾‾\_________________________
m_axi_arvalid: _______/‾‾‾‾‾‾‾\________________
m_axi_arready: ___________/‾‾‾\________________
s_axi_rvalid : _______________/‾‾‾‾‾‾‾\________
m_axi_rready : ___________________/‾‾‾\________
o_rdone      : _______________________/‾‾‾\____
                  |   |   |   |   |   |
                  |   |   |   |   +--- R handshake (o_rdata, o_rdone valid)
                  |   |   |   +------- Master asserts rready upon seeing rvalid
                  |   |   +----------- Slave fetches mem[idx], asserts rvalid=1
                  |   +--------------- AR handshake completes
                  +------------------- Master drives ARVALID & ARADDR
```
