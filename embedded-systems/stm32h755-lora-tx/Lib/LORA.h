#ifndef LORA_H
#define LORA_H
#include <stdbool.h>
#include<stdint.h>
enum LORA_Mode {
	NORMAL,
	WAKE_UP,
	POWER_SAVING,
	SLEEP
};
typedef struct {
    bool SaveParam;
    bool FixedTransmission;
    bool PushPullMode;
    bool FEC;
    uint16_t Address;
    uint8_t Channel;

    enum {
        PARITY_8N1 = 0b00,
        PARITY_8O1 = 0b01,
        PARITY_8E1 = 0b10
    } Parity;

    enum {
        UART_BAUD_1200 = 0b000,
        UART_BAUD_2400 = 0b001,
        UART_BAUD_4800 = 0b010,
        UART_BAUD_9600 = 0b011,
        UART_BAUD_19200 = 0b100,
        UART_BAUD_38400 = 0b101,
        UART_BAUD_57600 = 0b110,
        UART_BAUD_115200 = 0b111
    } UARTBaud;

    enum {
        AIR_BAUD_300 = 0b000,
        AIR_BAUD_1200 = 0b001,
        AIR_BAUD_2400 = 0b010,
        AIR_BAUD_4800 = 0b011,
        AIR_BAUD_9600 = 0b100,
        AIR_BAUD_19200 = 0b101
    } AirBaud;

    enum {
        WAKE_250MS = 0b000,
        WAKE_500MS = 0b001,
        WAKE_750MS = 0b010,
        WAKE_1000MS = 0b011,
        WAKE_1250MS = 0b100,
        WAKE_1500MS = 0b101,
        WAKE_1750MS = 0b110,
        WAKE_2000MS = 0b111
    } WakeTime;

    enum {
        POWER_30dBm = 0b00,
        POWER_27dBm = 0b01,
        POWER_24dBm = 0b10,
        POWER_21dBm = 0b11
    } TxPower;
} LORA_Configuration;
void LORA_Init(uint16_t);
void LORA_SetModes(enum LORA_Mode);
void LORA_SetID();
void LORA_Transmit(uint8_t);
uint8_t LORA_Receive();
void LORA_SetConfig(LORA_Configuration config);
extern LORA_Configuration LORA_CurrentConfig;
#endif
