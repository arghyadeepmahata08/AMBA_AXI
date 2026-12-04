# AMBA AXI4-Stream Timing Diagrams

## 1. Continuous Zero-Wait-State Streaming

When both `TVALID` and `TREADY` remain HIGH, one data beat transfers on every rising edge of `ACLK`. `TLAST` marks the final beat of the packet.

```
ACLK    : ___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___
TVALID  : _______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_______
TREADY  : _______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_______
TDATA   : -------<  D0  ><  D1  ><  D2  ><  D3  >----
TKEEP   : -------< 1111 >< 1111 >< 1111 >< 0011 >----
TLAST   : _______________________________/‾‾‾‾‾‾\____
Handshake:           ^       ^       ^       ^
                   Beat 0  Beat 1  Beat 2  Beat 3 (EOF)
```

## 2. Downstream Backpressure (`TREADY` Stall)

When `TREADY` drops LOW while `TVALID` is HIGH, the transmitter MUST keep `TVALID`, `TDATA`, `TKEEP`, and `TLAST` completely stable until `TREADY` returns HIGH.

```
ACLK    : ___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___
TVALID  : _______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_______
TREADY  : _______/‾‾‾‾‾‾‾\_______________/‾‾‾‾‾‾‾‾‾‾‾\_______
TDATA   : -------<  D0  ><      D1 (HELD STABLE)    ><  D2  >
TLAST   : ___________________________________________/‾‾‾‾‾‾\
Handshake:           ^                       ^           ^
                   Beat 0                  Beat 1      Beat 2
                        |<-- Stall Cycles -->|
```

## 3. Source-Limited Streaming (`TVALID` Bubbles)

`TREADY` may remain HIGH while the source has no data to send (`TVALID = 0`). No transfer occurs until `TVALID` is asserted.

```
ACLK    : ___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___/‾‾‾\___
TVALID  : _______/‾‾‾‾‾‾‾\_______/‾‾‾‾‾‾‾‾‾‾‾\_______
TREADY  : ___/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\___
TDATA   : -------<  D0  >--------<  D1  ><  D2  >----
TLAST   : _______________________________/‾‾‾‾‾‾\____
Handshake:           ^               ^       ^
                   Beat 0   Idle   Beat 1  Beat 2
```

## 4. FIFO Buffering Under Downstream Stall

When `sink_ready_en` goes LOW, `u_sink` deasserts `fifo_to_sink_if.tready`. `u_fifo` continues accepting beats from `u_source` until `fifo_count == FIFO_DEPTH`, at which point `fifo_full` asserts and `src_to_fifo_if.tready` drops LOW, cleanly stalling `u_source` (`src_ready = 0`) with zero data loss.
