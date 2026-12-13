# AXI4-Lite UVM Memory Slave

A small SystemVerilog project containing a 4 KB AXI4-Lite slave memory and a UVM verification environment. The project keeps the behavior described in the supplied printout while correcting handshake, scoreboard, and source-organization problems so it can be built as a repository.

## Features

- 32-bit data, 12-bit byte addresses, and 1024 words of storage.
- Independent write-address and write-data handshakes, byte strobes, and one outstanding write response.
- One outstanding read with a registered response.
- `OKAY` for aligned accesses and `SLVERR` for unaligned accesses.
- UVM sequencer, driver, monitor, scoreboard, and functional coverage subscriber.
- Tests for writes, reads, write-then-read, unaligned write errors, and unaligned read errors.

## Requirements

Use a SystemVerilog simulator with UVM 1.2 (or a compatible IEEE 1800.2 implementation). The supplied environment did not include a simulator, so simulator execution must be done in a licensed simulator installation.

For Questa, set `UVM_HOME` to the UVM source directory and run from this repository root:

```tcl
python scripts/check_project.py
vsim -c -do "do sim/questa.do axi_base_test"
vsim -c -do "do sim/questa.do axi_write_test"
vsim -c -do "do sim/questa.do axi_read_test"
vsim -c -do "do sim/questa.do axi_read_write_test"
vsim -c -do "do sim/questa.do axi_slverr_write_test"
vsim -c -do "do sim/questa.do axi_slverr_read_test"
```

`axi_base_test` runs all five scenarios sequentially. To run one scenario, pass its test name as the first Tcl argument as shown above. The simulator must have UVM enabled and its UVM package available through `UVM_HOME`.

## Project layout

```text
rtl/axi4_lite_slave.sv       AXI4-Lite memory slave DUT
tb/axi_interface.sv          Signals and clocking blocks
tb/axi_uvm_pkg.sv            Package and class include order
tb/classes/                  Transactions, sequences, UVM components, tests
tb/axi_top.sv                Clock, reset, DUT, and UVM entry point
sim/questa.do                Questa compile and run script
docs/requirements.md         Requirements mapped from the source printout
docs/images/axi-waveform.png Sanitized AXI waveform capture
```

## Waveform capture

![AXI4-Lite simulation waveform](docs/images/axi-waveform.png)

## Design notes and assumptions

- The source document uses a 12-bit address and calls its address space 4 KB. This project treats addresses as byte addresses; only word-aligned accesses are valid.
- A 12-bit address cannot represent an address outside that 4 KB space. The error tests therefore use an unaligned address, which the DUT reports as `SLVERR`.
- Memory contents are initialized to zero on reset so reads have deterministic results.
- The write address and write data channels can be accepted independently, as required by AXI4-Lite. This slave accepts no more than one write or read response at a time.
- The printout describes a one-cycle read latency. This implementation registers `RVALID` and the read result after the address handshake.
- The printed sources have inconsistent transaction widths, syntax errors, an unimplemented coverage write method, and scoreboard indexing/response checks that do not match byte addressing. Those are repaired here while keeping the requested scenarios and verification components.

## License

MIT. See [LICENSE](LICENSE).
