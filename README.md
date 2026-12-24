# Hardware Engineering Portfolio

A structured collection of my digital design, RTL verification, and hardware engineering projects.

- **Current module:** `digital-design-rtl/` — 13 SystemVerilog designs with self-checking and waveform-driven testbenches.
- **Planned expansion:** Designed to accommodate upcoming embedded systems and Electromobil hardware/firmware projects as separate top-level directories.

## Repository Structure

```text
Hardware-Engineering-Portfolio/
├── .gitignore
├── README.md
└── digital-design-rtl/
    ├── README.md
    ├── communication/
    │   ├── axi-uart/
    │   ├── uart-transceiver/
    │   ├── uart-fsm-controller/
    │   └── valid-ready-handshake/
    ├── memory-and-buffers/
    │   ├── fifo/
    │   ├── ram/
    │   └── ram-fifo-fsm-pipeline/
    ├── arithmetic-and-control/
    │   └── riscv-r-type-alu/
    └── fundamentals/
        ├── timed-fsm-counter/
        ├── rgb-traffic-light/
        ├── counter-0-to-15/
        ├── programmable-counter/
        └── mux-2x1/
```

## Featured Projects

| Project | Category | Key Highlights |
| --- | --- | --- |
| [AXI-Lite UART Peripheral](digital-design-rtl/communication/axi-uart/) | Communication | Memory-mapped register interface (`CPB`, `STP`, `RDR`, `CFG`, `TDR`) wrapping custom UART TX/RX cores via a 5-state AXI-style FSM. |
| [RISC-V R-Type Instruction Decoder & ALU](digital-design-rtl/arithmetic-and-control/riscv-r-type-alu/) | Arithmetic & Control | 3-stage FSM decoding 32-bit RISC-V R-type instructions (`opcode = 7'b0110011`) and executing `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`. |
| [Valid/Ready 8-to-32-bit Stream Packer](digital-design-rtl/communication/valid-ready-handshake/) | Communication | Backpressure-aware handshake buffer packing four 8-bit bytes into 32-bit words; verified across 12,500 random packets including `0x00`. |
| [FIFO-to-RAM FSM Pipeline](digital-design-rtl/memory-and-buffers/ram-fifo-fsm-pipeline/) | Memory & Buffers | Integrates parameterized FIFO and RAM modules under an FSM controller (`IDLE`, `RECEIVE`, `WAIT`, `WRITE_RAM`) with shadow-memory verification. |
| [Configurable-Baud UART Transceiver](digital-design-rtl/communication/uart-transceiver/) | Communication | Independent `uart_tx` and `uart_rx` modules with runtime `CLK_DIV` baud control and loopback corner-case/randomized stress testing. |

For the full catalog of all 13 projects and per-project simulation commands, see [digital-design-rtl/README.md](digital-design-rtl/README.md).

## Tools & Technologies

- **HDL:** SystemVerilog (IEEE 1800-2012)
- **Simulation & Waveforms:** Icarus Verilog (`iverilog`, `vvp`), GTKWave
- **Protocols & Concepts:** AXI-Lite–style handshaking, UART, Valid/Ready flow control, Finite State Machines (FSM), Parameterized FIFO/RAM, RISC-V R-type decoding

## Quick Start

Run the AXI-Lite UART peripheral testbench with Icarus Verilog:

```bash
cd digital-design-rtl/communication/axi-uart
iverilog -g2012 -o sim.vvp axiuart.sv tb_axiuart.sv ../uart-transceiver/uart_tx.sv ../uart-transceiver/uart_rx.sv
vvp sim.vvp
gtkwave uart_final_test.vcd
```
