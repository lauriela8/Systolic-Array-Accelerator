# 2×2 Systolic Array Accelerator

An educational SystemVerilog implementation of a 2×2 matrix-multiplication accelerator with an AXI4-Lite-style register interface. This project is in progress; it is a simulation-level RTL implementation, not a verified FPGA deployment or AXI4-Lite-compliant IP.

## Architecture

```text
                 ┌──────────────────────┐
AW / W / B ─────►│ AC_AXI_W_Slave      │
                 │ REG_A, REG_B, start  │
                 └──────────┬───────────┘
                            ▼
                 ┌──────────────────────┐
                 │ Systolic_Controller  │
                 │ staggered A/B inputs │
                 └──────────┬───────────┘
                            ▼
                 ┌──────────────────────┐
                 │ PE00 ─────► PE01     │
                 │  │           │       │
                 │  ▼           ▼       │
                 │ PE10 ─────► PE11     │
                 └──────────┬───────────┘
                            ▼
AR / R ◄────────►│ AC_AXI_R_Slave      │
                 │ done, 4 accumulators │
                 └──────────────────────┘
```

- Four processing elements with unsigned 8-bit operands and 32-bit accumulation.
- Controller FSM staggers matrix elements across the array.
- `TOP_AXI` integrates the write/read interface, controller, and array.
- Read/write tasks in `tb_AXI` drive inputs on the falling edge and sample handshakes on the rising edge.

## Register map

| Byte address | Access | Function |
|---|---|---|
| `0x00` | W | Start on bit 0 |
| `0x04` | W | A packed as `{a11,a10,a01,a00}` |
| `0x08` | W | B packed as `{b11,b10,b01,b00}` |
| `0x0C` | R | Sticky done status (cleared when read, unless done is asserted) |
| `0x10` | R | C00 |
| `0x14` | R | C01 |
| `0x18` | R | C10 |
| `0x1C` | R | C11 |

## Simulation

From the repository root, with Icarus Verilog installed:

```sh
iverilog -g2012 -I rtl -s tb_AXI -o sim.vvp rtl/TOP_AXI.sv rtl/AC_AXI4_W_Slave.sv rtl/AC_AXI4_R_Slave.sv rtl/Systolic_Controller.sv rtl/Systolic_Array_2x2.sv tb/tb_AXI.sv
vvp sim.vvp
```

`Systolic_Array_2x2.sv` includes `PE.sv`, which includes `MAC.sv`; do not compile those two files separately in this command.

Test case:

```text
A = [1 2]   B = [5 6]   C = [19 22]
    [3 4]       [7 8]       [43 50]
```

Observed on 2026-12-22 (Icarus Verilog):

```text
done_val=1, result0=19, result1=22, result2=43, result3=50
```

Values match the hand-calculated reference. The current testbench prints results rather than asserting them. This is an end-to-end smoke test for one matrix pair, not proof of protocol compliance or comprehensive functional verification.

## Repository layout

- `rtl/`: current RTL snapshot.
- `tb/tb_AXI.sv`: current integrated smoke-test testbench.
- `archive/tb/`: earlier testbench snapshots; may use obsolete ports or duplicate module names, so do not include these in the current build.
- `Learning_Log.md`: implementation and verification history.

## Next steps / known limitations

- Add a self-checking matrix reference model, response checks, timeout, and additional test patterns (zero, identity, maximum inputs, repeated operations).
- Validate independent AW and W channel timing. Current implementation asserts both READY signals in IDLE but only records a write when AWVALID and WVALID coincide; it does not buffer each channel independently.
- Validate read payload stability under backpressure and done/result timing, including repeated starts and reset behavior. Current PE accumulator/output are cleared by `clear` but not fully initialized by reset alone.
- Add byte strobes and protocol error handling if full AXI4-Lite compatibility is a goal.
- FPGA synthesis, timing analysis and on-board validation have not been performed for this snapshot.
