# AXI4-Lite Write-Only Timing Diagrams

## Write Transaction (`AW`, `W`, and `B` Channels)

```
clk     : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_
wr      : ___/‾‾‾\_________________________
awvalid : _______/‾‾‾‾‾‾‾\_________________
awready : ___________/‾‾‾\_________________
wvalid  : _______/‾‾‾‾‾‾‾\_________________
wready  : ___________/‾‾‾\_________________
valid_a : ___________/‾‾‾‾‾‾‾‾‾‾‾\_________
valid_d : ___________/‾‾‾‾‾‾‾‾‾‾‾\_________
bvalid  : ___________________/‾‾‾\_________
bready  : _______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_________
resp    : -------------------<00|11>-------
             |   |   |   |   |   |
             |   |   |   |   |   +--- B handshake completes; valid_a/valid_d cleared
             |   |   |   |   +------- Slave writes mem[addr_in] (if <= 15) & drives bvalid
             |   |   |   +----------- valid_a & valid_d high
             |   |   +--------------- AW & W handshakes complete
             |   +------------------- Master asserts AWVALID, WVALID, BREADY
             +----------------------- i_wr sampled
```
