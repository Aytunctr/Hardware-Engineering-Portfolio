# Hardware Engineering Portfolio

A structured collection of my digital design, RTL verification, bare-metal embedded firmware, and vehicle communication projects.

- **`digital-design-rtl/`** — 13 SystemVerilog RTL designs with self-checking and waveform-driven testbenches.
- **`embedded-systems/`** — 3 bare-metal STM32 (LoRa / Cayenne LPP telemetry) and SPI CAN bus (MCP2515) driver projects.

## Repository Structure

```text
Hardware-Engineering-Portfolio/
├── .gitignore
├── README.md
├── digital-design-rtl/
│   ├── README.md
│   ├── communication/
│   │   ├── axi-uart/
│   │   ├── uart-transceiver/
│   │   ├── uart-fsm-controller/
│   │   └── valid-ready-handshake/
│   ├── memory-and-buffers/
│   │   ├── fifo/
│   │   ├── ram/
│   │   └── ram-fifo-fsm-pipeline/
│   ├── arithmetic-and-control/
│   │   └── riscv-r-type-alu/
│   └── fundamentals/
│       ├── timed-fsm-counter/
│       ├── rgb-traffic-light/
│       ├── counter-0-to-15/
│       ├── programmable-counter/
│       └── mux-2x1/
└── embedded-systems/
    ├── README.md
    ├── stm32h755-lora-tx/
    ├── stm32f042-lora-telemetry-rx/
    └── mcp2515-can-driver/
```

## Featured Projects

| Project | Domain | Key Highlights |
| --- | --- | --- |
| [AXI-Lite UART Peripheral](digital-design-rtl/communication/axi-uart/) | Digital Design & RTL | Memory-mapped register interface (`CPB`, `STP`, `RDR`, `CFG`, `TDR`) wrapping custom UART TX/RX cores via a 5-state AXI-style FSM. |
| [RISC-V R-Type Instruction Decoder & ALU](digital-design-rtl/arithmetic-and-control/riscv-r-type-alu/) | Digital Design & RTL | 3-stage FSM decoding 32-bit RISC-V R-type instructions (`opcode = 7'b0110011`) and executing `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`. |
| [Valid/Ready 8-to-32-bit Stream Packer](digital-design-rtl/communication/valid-ready-handshake/) | Digital Design & RTL | Backpressure-aware handshake buffer packing four 8-bit bytes into 32-bit words; verified across 12,500 random packets including `0x00`. |
| [FIFO-to-RAM FSM Pipeline](digital-design-rtl/memory-and-buffers/ram-fifo-fsm-pipeline/) | Digital Design & RTL | Integrates parameterized FIFO and RAM modules under an FSM controller (`IDLE`, `RECEIVE`, `WAIT`, `WRITE_RAM`) with shadow-memory verification. |
| [STM32H755 Bare-Metal LoRa & LPP Transmitter](embedded-systems/stm32h755-lora-tx/) | Embedded Systems | Direct register-level `RCC`/`GPIO`/`USART6` LoRa driver (Cortex-M7) with Cayenne LPP telemetry encoder and XOR-encoded UART layer. |
| [STM32F042 LoRa Telemetry Receiver](embedded-systems/stm32f042-lora-telemetry-rx/) | Embedded Systems | Bare-metal `USART2` LoRa receiver (Cortex-M0) decoding Cayenne LPP packets (temperature, pressure, GPS, gyro, accel) for ground station telemetry. |
| [Custom MCP2515 CAN Bus Driver](embedded-systems/mcp2515-can-driver/) | Embedded Systems | From-scratch SPI C++ library for MCP2515 (10–1000 kbps bitrate config, TX/RX helpers, bus-off/overflow diagnostics, and technical report PDF). |

For complete catalogs and usage instructions:
- [digital-design-rtl/README.md](digital-design-rtl/README.md) — All 13 SystemVerilog modules and `iverilog` simulation commands.
- [embedded-systems/README.md](embedded-systems/README.md) — Bare-metal STM32 LoRa/LPP firmware and MCP2515 CAN driver details.

## Tools & Technologies

- **HDL & Verification:** SystemVerilog (IEEE 1800-2012), Icarus Verilog (`iverilog`, `vvp`), GTKWave
- **Embedded & Firmware:** C, C++, Bare-Metal STM32 (Cortex-M7 / Cortex-M0), Arduino / PlatformIO
- **Protocols & Buses:** AXI-Lite–style handshaking, CAN Bus (MCP2515), LoRa & Cayenne LPP, SPI, UART, Valid/Ready flow control, FSM, FIFO/RAM, RISC-V R-type decoding

## Quick Start (RTL Simulation)

Run the AXI-Lite UART peripheral testbench with Icarus Verilog:

```bash
cd digital-design-rtl/communication/axi-uart
iverilog -g2012 -o sim.vvp axiuart.sv tb_axiuart.sv ../uart-transceiver/uart_tx.sv ../uart-transceiver/uart_rx.sv
vvp sim.vvp
gtkwave uart_final_test.vcd
```
