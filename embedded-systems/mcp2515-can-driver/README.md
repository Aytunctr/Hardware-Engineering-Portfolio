# MCP2515 Arduino Library

This repository contains an Arduino library for interfacing with the MCP2515 CAN controller via SPI.

## Features

- Initialize the MCP2515 with a given chip select pin and baud rate
- Send and receive messages over the CAN bus
- Read error messages from the MCP2515
- Configure CAN bus speed

## Requirements

- Arduino board
- MCP2515 CAN controller module
- SPI library (included in Arduino IDE)
- `SPI.h` library (required for SPI communication)

## Installation

1. Copy the `can.h` and `can.cpp` files into your Arduino project directory.
2. Include the library in your sketch using:
   ```cpp
   #include "can.h"
   #include <SPI.h>
   ```
3. Ensure your hardware connections are properly set up between the Arduino and MCP2515 module.

## Usage

### Initialization

```cpp
MCP2515::init(10, BAUD_500kbps);
```

- `10` is the chip select pin
- `BAUD_500kbps` sets the CAN bus speed to 500 kbps

### Sending a Message

```cpp
MCP2515::messageTransmit("HelloCAN");
```

This function sends a string message over the CAN bus.

### Receiving a Message

```cpp
MCP2515::dataReader();
```

This function reads incoming CAN messages and stores them in `MCP2515::receivedMessage`.

### Error Handling

```cpp
MCP2515::errorMessages();
```

This function reads and prints any error messages from the MCP2515.

## Error Messages

Below are the possible error messages and their meanings:

- **No Error Found**: The device is functioning correctly.
- **General Error**: An unspecified error occurred.
- **Receive Error**: Error detected while receiving a message.
- **Transmit Error**: Error detected while transmitting a message.
- **Receive Error-Passive**: CAN controller is in receive error-passive mode.
- **Transmit Error-Passive**: CAN controller is in transmit error-passive mode.
- **Bus Off - Restarting**: The controller has gone into bus-off state and is attempting to restart.
- **Receive Buffer 0 Overflow**: Overflow occurred in receive buffer 0.
- **Receive Buffer 1 Overflow**: Overflow occurred in receive buffer 1.

## License

This library is open-source and available under the MIT License.

## Author

Aytunç Tunçay

