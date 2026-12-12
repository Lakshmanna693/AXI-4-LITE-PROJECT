# Requirements extracted from the source printout

## Expected DUT behavior

- Implement an AXI4-Lite memory slave with a 12-bit address bus and 32-bit data bus.
- Provide 4 KB of storage as 1024 32-bit words.
- Support single outstanding transfers, word-aligned accesses, and byte-wise writes through `WSTRB`.
- Return `OKAY` on successful accesses and `SLVERR` on invalid accesses.
- Produce a registered read response with the documented one-cycle latency.

## Verification environment

The printout specifies an interface and top module, transaction and sequence objects, sequencer, driver, monitor, agent, scoreboard, coverage, environment, and UVM tests. The tests cover write, read, write/read, slave-error write, and slave-error read operations. The aggregate test runs all five cases with ten transactions per case.

## Examples in the source

- Normal accesses use aligned addresses in a small range near the start of memory.
- Error sequences create an unaligned address.
- The write/read scenario writes data and then reads it back.
- The scoreboard keeps a reference memory and compares returned read data.

## Resolved defects and assumptions

- The source declares 12-bit byte addresses, so an out-of-range address cannot be represented. The error scenario is alignment error only.
- The source printout uses inconsistent address widths, resets neither DUT memory nor scoreboard consistently, and does not reliably preserve response handshakes. The project uses 12-bit addresses throughout, resets memory to zero, and implements held `VALID` responses until handshake.
- The supplied coverage class declares a covergroup but never samples the transaction passed to its subscriber. This project samples completed monitored transactions.
- The supplied testbench begins with the aggregate test. Individual named tests are retained and made selectable through `+UVM_TESTNAME`.
- Personal author and contact fields from the printout are excluded from the project files and metadata.
