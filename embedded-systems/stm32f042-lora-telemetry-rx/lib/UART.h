#ifndef UART_H
#define UART_H
#include<stdint.h>

void UART_Transmit(uint8_t);
void UART_Transmit_String(char*);
uint8_t UART_Receive();


#endif
