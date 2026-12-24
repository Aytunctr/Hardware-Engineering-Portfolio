# Digital Design & RTL Projects (SystemVerilog)

A curated set of 13 SystemVerilog RTL modules and simulation testbenches organized by functional domain. All simulations target **Icarus Verilog** (`-g2012`) and **GTKWave**.

## Communication

### 1. [AXI-Lite UART Peripheral](communication/axi-uart/)
- **Top module:** `axifsm` (`axiuart.sv`)
- **Testbench:** `tb_axifsm` (`tb_axiuart.sv`)
- **Overview:** Wraps `uart_tx` and `uart_rx` behind an AXI-Lite–style read/write channel FSM (`IDLE`, `ADRESS`, `OPERATION`, `TRANSPORTATION`, `RESPONSE`).
- **Register map:**
  | Address | Register | Description |
  | --- | --- | --- |
  | `0` | `UART_CPB` | Clock divider / baud configuration (`CLK_DIV`) |
  | `4` | `UART_STP` | Stop bit configuration register |
  | `8` | `UART_RDR` | Receive data register (read) |
  | `10` | `UART_CFG` | Status / TX completion flag |
  | `12` | `UART_TDR` | Transmit data register (write triggers TX) |
- **Run:**
  ```bash
  cd communication/axi-uart
  iverilog -g2012 -o sim.vvp axiuart.sv tb_axiuart.sv ../uart-transceiver/uart_tx.sv ../uart-transceiver/uart_rx.sv && vvp sim.vvp
  ```

### 2. [Configurable-Baud UART Transceiver](communication/uart-transceiver/)
- **Modules:** `uart_tx` (`uart_tx.sv`), `uart_rx` (`uart_rx.sv`)
- **Testbenches:** `tb_uart_tx` (`tb_uart_tx.sv`), `tb_uart_stress` (`tb_rxtx.sv`)
- **Overview:** Standalone UART transmitter and receiver using a runtime 16-bit `CLK_DIV` input. `tb_rxtx.sv` connects TX directly to RX in loopback mode and tests corner cases (`0x00`, `0xFF`, `0x55`, `0xAA`) plus 50 randomized bytes with timeout protection.
- **Run (TX standalone):**
  ```bash
  cd communication/uart-transceiver
  iverilog -g2012 -o sim_tx.vvp uart_tx.sv tb_uart_tx.sv && vvp sim_tx.vvp
  ```
- **Run (TX-RX loopback stress test):**
  ```bash
  cd communication/uart-transceiver
  iverilog -g2012 -o sim_rxtx.vvp uart_tx.sv uart_rx.sv tb_rxtx.sv && vvp sim_rxtx.vvp
  ```

### 3. [UART FSM Controller](communication/uart-fsm-controller/)
- **Top module:** `uartfsmexample` (`uartfsmexample.sv`)
- **Testbench:** `tb_uartfsmexample` (`tb_uartfsmexample.sv`)
- **Overview:** Integrates `uart_rx` and `uart_tx` with a two-state FSM (`RECEIVE`, `ANALYSIS`) that decodes incoming command bytes to control status LEDs (`LED1`, `LED2`) and echo an acknowledgment byte (`"O"`) over TX.
- **Run:**
  ```bash
  cd communication/uart-fsm-controller
  iverilog -g2012 -o sim.vvp uartfsmexample.sv tb_uartfsmexample.sv ../uart-transceiver/uart_tx.sv ../uart-transceiver/uart_rx.sv && vvp sim.vvp
  ```

### 4. [Valid/Ready 8-to-32-bit Stream Packer](communication/valid-ready-handshake/)
- **Top module:** `handshake` (`handshake.sv`)
- **Testbench:** `tb_handshake_platinum` (`tb_handshake.sv`)
- **Overview:** Buffers incoming 8-bit data with `data_valid`/`data_ready` backpressure and packs four consecutive bytes into a 32-bit word (`data_out`). Verified over 12,500 random packets including `0x00` payloads.
- **Run:**
  ```bash
  cd communication/valid-ready-handshake
  iverilog -g2012 -o sim.vvp handshake.sv tb_handshake.sv && vvp sim.vvp
  ```

---

## Memory & Buffers

### 5. [Parameterized Synchronous FIFO](memory-and-buffers/fifo/)
- **Top module:** `fifoexample` (`fifoexample.sv`)
- **Testbench:** `fifo_tb_array` (`tb_fifoexample.sv`)
- **Overview:** Configurable `RAM_DEPTH` and `RAM_WIDTH` FIFO supporting simultaneous read/write with `full`, `empty`, and `datacount` outputs. Verified against an array-based golden reference model for fill, overflow protection, drain, simultaneous R/W, and 200 cycles of random traffic.
- **Run:**
  ```bash
  cd memory-and-buffers/fifo
  iverilog -g2012 -o sim.vvp fifoexample.sv tb_fifoexample.sv && vvp sim.vvp
  ```

### 6. [Parameterized Synchronous RAM](memory-and-buffers/ram/)
- **Top module:** `ramexample` (`ramexample.sv`)
- **Testbench:** `ramexample_tb` (`tb_ramexample.sv`)
- **Overview:** Single-port synchronous RAM with configurable width (`RAM_WIDHT`) and depth (`RAM_DEPTH`), verified with write, read, and write-then-read sequences across distinct addresses.
- **Run:**
  ```bash
  cd memory-and-buffers/ram
  iverilog -g2012 -o sim.vvp ramexample.sv tb_ramexample.sv && vvp sim.vvp
  ```

### 7. [FIFO-to-RAM FSM Pipeline](memory-and-buffers/ram-fifo-fsm-pipeline/)
- **Top module:** `ramfifofsmexample` (`ramfifofsmexample.sv`)
- **Testbench:** `tb_ramfifofsmexample` (`tb_ramfifofsmexample.sv`)
- **Overview:** Connects `fifoexample` and `ramexample` via a multi-state FSM (`IDLE`, `RECEIVE`, `WAIT`, `WRITE_RAM`) that buffers incoming valid data into the FIFO and drains it into RAM when `ram_rdy` is asserted. The testbench tracks writes using a shadow memory.
- **Run:**
  ```bash
  cd memory-and-buffers/ram-fifo-fsm-pipeline
  iverilog -g2012 -o sim.vvp ramfifofsmexample.sv tb_ramfifofsmexample.sv ../fifo/fifoexample.sv ../ram/ramexample.sv && vvp sim.vvp
  ```

---

## Arithmetic & Control

### 8. [RISC-V R-Type Instruction Decoder & ALU](arithmetic-and-control/riscv-r-type-alu/)
- **Top module:** `calculator` (`calculator.sv`)
- **Testbench:** `tb_calculator` (`tb_calculator.sv`)
- **Overview:** 3-stage FSM (`IDLE`, `DECODING`, `OPERATION`) that unpacks 32-bit RISC-V R-type instructions (`opcode = 7'b0110011`, `funct7`, `funct3`, `rs1`, `rs2`, `rd`) and executes `ADD`, `SUB`, `AND`, `OR`, `XOR`, and `SLT`. Self-checking testbench verifies all operations in a tabular pass/fail report.
- **Run:**
  ```bash
  cd arithmetic-and-control/riscv-r-type-alu
  iverilog -g2012 -o sim.vvp calculator.sv tb_calculator.sv && vvp sim.vvp
  ```

---

## Fundamentals

### 9. [Timed Multi-State FSM Counter](fundamentals/timed-fsm-counter/)
- **Top module:** `fsmexample` (`fsmexample.sv`)
- **Testbench:** `fsmexample_tb` (`tb_fsmexample.sv`)
- **Overview:** Cycles sequentially through `S0` (30 clocks), `S1` (5 clocks), and `S2` (25 clocks) with active-low asynchronous reset.
- **Run:**
  ```bash
  cd fundamentals/timed-fsm-counter
  iverilog -g2012 -o sim.vvp fsmexample.sv tb_fsmexample.sv && vvp sim.vvp
  ```

### 10. [RGB Traffic Light FSM](fundamentals/rgb-traffic-light/)
- **Top module:** `rgbtraffic` (`rgbtrafficlight.sv`)
- **Overview:** Button-triggered 3-state FSM (`RED`, `YELLOW`, `GREEN`) driving active-low RGB LED outputs with active-low reset control. *(RTL module only — no testbench included.)*
- **Syntax / elaboration check:**
  ```bash
  cd fundamentals/rgb-traffic-light
  iverilog -g2012 -o sim.vvp rgbtrafficlight.sv
  ```

### 11. [4-Bit Counter (0–15)](fundamentals/counter-0-to-15/)
- **Top module:** `zeroto15counter` (`clocktask.sv`)
- **Testbench:** `tb_zeroto15counter` (`tb_clocktask.sv`)
- **Overview:** Synchronous 4-bit up-counter wrapping at 15 with active-low asynchronous reset (`nrst`), tested with mid-count reset recovery.
- **Run:**
  ```bash
  cd fundamentals/counter-0-to-15
  iverilog -g2012 -o sim.vvp clocktask.sv tb_clocktask.sv && vvp sim.vvp
  ```

### 12. [Programmable Limit Counter](fundamentals/programmable-counter/)
- **Top module:** `clocktest` (`clocktest.sv`)
- **Testbench:** `clocktest_tb` (`tb_clocktest.sv`)
- **Overview:** 2-bit synchronous counter resetting to `0` when reaching the dynamic `limit` input or when `rst` is low. Testbench sweeps limits `2`, `1`, and `3` plus mid-count reset.
- **Run:**
  ```bash
  cd fundamentals/programmable-counter
  iverilog -g2012 -o sim.vvp clocktest.sv tb_clocktest.sv && vvp sim.vvp
  ```

### 13. [2×1 Multiplexer](fundamentals/mux-2x1/)
- **Top module:** `twox1mux` (`twox1mux.sv`)
- **Testbench:** `twox1mux_tb` (`tb_twox1mux.sv`)
- **Overview:** Combinational 2-to-1 multiplexer implemented with `always_comb` and `case`, verified across all select/input combinations.
- **Run:**
  ```bash
  cd fundamentals/mux-2x1
  iverilog -g2012 -o sim.vvp twox1mux.sv tb_twox1mux.sv && vvp sim.vvp
  ```
