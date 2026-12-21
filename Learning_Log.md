# Learning Log

## 2026-12-17–18 — Integrated AXI testbench

- Implemented separate `axi_write` and `axi_read` tasks to exercise register accesses through `TOP_AXI` instead of directly driving the compute core.
- Applied the FIFO testbench timing lesson: drive stimulus at negedge and observe handshake data at posedge; avoid changing stimulus in the same active simulation region as the DUT sampling edge.
- Initialized bus inputs and performed reset before sequencing transactions.
- Wrote packed matrix A and B, issued start, polled done, and read back all four result registers.
- The tasks currently assume simultaneous AW/W acceptance, which matches the smoke-test stimulus but is not a general AXI4-Lite driver.

## 2026-12-22 — Repository baseline and reproduction

- Preserved the original current RTL and `tb_AXI.sv` unchanged; separated earlier testbench snapshots from the active build.
- Compiled the active sources with Icarus Verilog 12.0 (devel) and executed `vvp` (see README for command).
- Observed `done_val=1, result0=19, result1=22, result2=43, result3=50`; matches the expected 2×2 multiplication result for A=[[1,2],[3,4]], B=[[5,6],[7,8]].
- Icarus emitted its constant-select `always_*` sensitivity warning for the write slave; simulation completed normally.
- This result is a manual comparison of one smoke test. No assertion-based pass/fail, randomized testing, protocol compliance verification, FPGA synthesis, or board validation has been claimed.

### Follow-up

1. Make the integrated TB self-checking with reference results, bounded polling and deterministic failure reporting.
2. Diagnose and support independently timed AW/W transactions, then exercise read/write backpressure.
3. Verify reset, repeated runs, result-valid timing and numerical corner cases.
