# AXI4-Lite UVM Memory Slave

SystemVerilog AXI4-Lite memory slave and UVM verification environment.

## Features

- 4 KB memory with 32-bit data and 12-bit byte addresses
- Independent write-address and write-data handshakes with byte strobes
- Registered read response and one outstanding response per direction
- OKAY responses for aligned accesses and SLVERR for unaligned accesses
- UVM sequencer, driver, monitor, scoreboard and functional coverage
- Write, read, write-then-read and unaligned-access test scenarios

## Simulation with Questa

Set `UVM_HOME` to the UVM distribution directory containing `src/uvm_macros.svh`. Use a Questa installation with UVM support and run from the repository root.

```text
python scripts/check_project.py
vsim -c -do "do sim/questa.do axi_base_test"
vsim -c -do "do sim/questa.do axi_write_test"
vsim -c -do "do sim/questa.do axi_read_test"
vsim -c -do "do sim/questa.do axi_read_write_test"
vsim -c -do "do sim/questa.do axi_slverr_write_test"
vsim -c -do "do sim/questa.do axi_slverr_read_test"
```

The base test runs all five scenarios. The Tcl script compiles the design and testbench, runs the selected test and saves coverage to `coverage.ucdb`.

## Project layout

```text
rtl/axi4_lite_slave.sv        AXI4-Lite memory slave
tb/axi_interface.sv           Signals and clocking blocks
tb/axi_uvm_pkg.sv             UVM package and class include order
tb/classes/                   UVM components, sequences and tests
tb/axi_top.sv                 Clock, reset, DUT and UVM entry point
sim/questa.do                 Questa compile and run script
docs/requirements.md          Design and verification requirements
docs/images/axi-waveform.png  Waveform capture
```

## Waveform

![AXI4-Lite waveform](docs/images/axi-waveform.png)

## Design notes

Addresses are byte-addressed and word-aligned accesses are supported. Memory resets to zero. Write address and data can be accepted independently. The read result and RVALID are registered after the address handshake.

## License

MIT. See [LICENSE](LICENSE).
