# AXI4-Lite Read-Only Timing Diagrams

## Read Transaction (`AR` and `R` Channels)

```
m_axi_aclk    : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_
i_wr (low)    : _________________________________
m_axi_arvalid : ___/‾‾‾‾‾‾‾\_____________________
m_axi_arready : _______/‾‾‾\_____________________
m_axi_araddr  : ---< ADDR  >---------------------
sdut.state    : [0 ][0 ][ 1 ][ 2 ][ 2 ][ 0 ]
m_axi_rvalid  : _________________/‾‾‾‾‾‾‾\_______
m_axi_rready  : ____________________/‾‾‾\________
m_axi_rdata   : -----------------< RDATA >-------
o_rdata       : ------------------------< RDATA >
                     ^         ^       ^
                     |         |       +--- R handshake (o_rdata, o_resp latched)
                     |         +----------- Slave asserts s_axi_rvalid
                     +--------------------- AR handshake (araddr captured)
```
