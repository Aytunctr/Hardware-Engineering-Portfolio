#include "UART.h"
#include "stm32h7xx.h"
#include "LORA.h"
//Firstly, u need use to LORA_Inıt function
uint8_t key = 0x5A; // Example placeholder XOR key
void UART_Transmit_Unsafe(uint8_t val)
{
	while(!(USART6->ISR & (1<<7)));
	//TX REG EMPTY
	USART6->TDR = val;
}
void UART_Transmit(uint8_t val)
{
	uint8_t encrypted_val = val ^ key;
	while(!(USART6->ISR & (1<<7)));
	//TX REG EMPTY
	USART6->TDR = encrypted_val;	
}
void UART_Transmit_String(char* val){
    for (size_t i = 0; val[i] != '\0'; ++i)
    {
        UART_Transmit(val[i]);
    }
}
uint8_t UART_Receive()
{	uint8_t data;
	while(!(USART6->ISR & (1<<5)));
	//RX REG READY TO READ
	data = USART6->RDR;
	return data;
}

