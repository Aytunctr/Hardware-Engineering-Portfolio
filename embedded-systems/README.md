# Embedded Systems Projects (Bare-Metal STM32 & CAN Bus)

Authored embedded C/C++ drivers and telemetry firmware covering bare-metal STM32 register-level peripheral control, LoRa wireless telemetry with Cayenne LPP encoding/decoding, and SPI-based CAN bus communication.

> **Note:** Vendor STM32Cube HAL/CMSIS boilerplate and compiled build outputs are intentionally omitted to keep this repository focused on authored driver and application code. Sensitive or team-specific radio parameters (XOR key, LoRa address, and LoRa channel) have been replaced with generic placeholder values (`0x5A`, `0x0001`, `0x00`).

## 1. [STM32H755 Bare-Metal LoRa & LPP Transmitter](stm32h755-lora-tx/)
- **Target MCU:** STM32H755 (Cortex-M7 core)
- **Key Files:** `Lib/LORA.h`, `Lib/LORA.c`, `Lib/LPP.h`, `Lib/LPP.c`, `Lib/UART.h`, `Lib/UART.c`, `Src/main.c`
- **Overview:**
  - Direct register-level initialization of `RCC`, `GPIO`, and `USART6` (`PG14`/`PG9` TX/RX, `PB4`/`PB3` `M0`/`M1`, `PD3` `AUX`) without HAL UART wrappers.
  - Runtime LoRa module configuration struct (`SaveParam`, `FixedTransmission`, `PushPullMode`, `FEC`, `Address`, `Channel`, `Parity`, `UARTBaud`, `AirBaud`, `WakeTime`, `TxPower`) and mode switching.
  - Cayenne LPP packet encoder supporting scalar sensor channels, GPS (latitude/longitude/altitude), 3-axis gyroscope, and 3-axis accelerometer payloads.
  - Lightweight XOR payload obfuscation layer implemented inside the UART transmit path (using a placeholder key).

## 2. [STM32F042 Bare-Metal LoRa Telemetry Receiver](stm32f042-lora-telemetry-rx/)
- **Target MCU:** STM32F042 (Cortex-M0 core)
- **Key Files:** `lib/LORA.h`, `lib/LORA.c`, `lib/LPP.h`, `lib/LPP.c`, `lib/UART.h`, `lib/UART.c`, `Src/main.c`
- **Overview:**
  - Direct register-level setup of `GPIOA` and `USART2` (`PA2`/`PA3` TX/RX, `M0`/`M1`, `AUX`) with baud calculation derived from `HAL_RCC_GetPCLK1Freq()`.
  - Matching XOR decoding inside `UART_Receive()` (using a placeholder key).
  - Full Cayenne LPP packet parser decoding `TEMPERATURE`, `BAROMETER`, `HUMIDITY`, `ANALOG_INPUT`/`OUTPUT`, `GPS`, `GYROMETER`, and `ACCELEROMETER` frames into a unified `SensorData` struct.
  - Application entry point structured for integration with USB-CDC ground station forwarding.

## 3. [Custom MCP2515 CAN Bus Controller Library](mcp2515-can-driver/)
- **Platform:** Arduino / AVR (PlatformIO project)
- **Key Files:** `lib/CAN/can.h`, `lib/CAN/can.cpp`, `src/main.cpp`, `platformio.ini`, `README.md`, `nazmi_aytunc_tuncay_rapor.pdf`
- **Overview:**
  - Object-oriented C++ driver interfacing with the MCP2515 CAN controller directly over SPI register read/write transactions.
  - Supports configurable CAN bitrates from `10 kbps` to `1000 kbps`, CS pin management, and normal-mode initialization.
  - Provides overloaded transmit helpers (raw 8-byte frames and string messages), receive readers (string, integer, byte-array), and CAN controller error-flag diagnostics (bus-off, error-passive, RX buffer overflows).
  - Includes the accompanying technical report: [`nazmi_aytunc_tuncay_rapor.pdf`](mcp2515-can-driver/nazmi_aytunc_tuncay_rapor.pdf).
