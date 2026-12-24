#include "LORA.h"
#include "UART.h"
#include "LPP.h"
#include "stm32h7xx.h"
LORA_Configuration LORA_CurrentConfig;

//USART6 TX PG14 RX PG9 M0 PB4 M1 PB3 AUX PD3

uint8_t CLOCK_Freq = 64;

void LORA_Init(uint16_t BAUD)
{
	//Clocks
	RCC->APB2ENR |= (1<<5); //USART6 Register.
	RCC->AHB4ENR |= (1<<6); //G Port.
	RCC->AHB4ENR |= (1<<1); //B Port.
	RCC->AHB4ENR |= (1<<3); //D Port.
	//GPIO
	//PB3 M1 OUTPUT PUSH-PULL MED SPEED NO PULL,PUSH
	GPIOB->MODER |= (1<<6);
	GPIOB->MODER &= ~(1<<7);
	GPIOB->OTYPER &= ~(1<<3);
	GPIOB->OSPEEDR |= (1<<6);
	GPIOB->OSPEEDR &= ~(1<<7);
	GPIOB->PUPDR &= ~(3<<6);
	//PB4 M0 OUTPUT PUSH-PULL MED SPEED NO PULL,PUSH
	GPIOB->MODER |= (1<<8);
	GPIOB->MODER &= ~(1<<9);
	GPIOB->OTYPER &= ~(1<<4);
	GPIOB->OSPEEDR |= (1<<8);
	GPIOB->OSPEEDR &= ~(1<<9);
	GPIOB->PUPDR &= ~(3<<8);
	//PD3 AUX INPUT PUSH-PULL(unnecessary) LOW SPEED(unnecessary) PULL-UP
	GPIOD->MODER &= ~(3<<6);
	GPIOD->OTYPER &= ~(1<<3);
	GPIOD->OSPEEDR &= ~(3<<6);
	GPIOD->PUPDR |= (1<<6);
	GPIOD->PUPDR &= ~(1<<7);
	//PG9 RX ALTERNATE FUNCTION PUSH-PULL VERY HIGH SPEED PULL-UP
	GPIOG->MODER &= ~(1<<18);
	GPIOG->MODER |= (1<<19);
	GPIOG->OTYPER &= ~(1<<9);
	GPIOG->OSPEEDR |= (3<<18);
	GPIOG->PUPDR |= (1<<18);
	GPIOG->PUPDR &= ~(1<<19);
	//PG14 TX ALTERNATE FUNCTION PUSH PULL VERY HIGH SPEED NO PUSH,PULL(unnecessary)
	GPIOG->MODER &= ~(1<<28);
	GPIOG->MODER |= (1<<29);
	GPIOG->OTYPER &= ~(1<<14);
	GPIOG->OSPEEDR |= (3<<28);
	GPIOG->PUPDR &= ~(3<<28);
	//ALTERNATE FUNCTION
	GPIOG->AFR[1] &= ~((0xF << 24) | (0xF << 4));
	GPIOG->AFR[1] |=  ((7 << 24) | (7 << 4));
	//USART6
	USART6->BRR = CLOCK_Freq*1000000 / BAUD; //BAUD RATE 9600KBPS
	//USART6 CONTROL REGISTER 1
	USART6->CR1 = 0; //ALL 0
	USART6->CR1 |= (1<<2); //RECEIVER ON
	USART6->CR1 |= (1<<3); //TRANSMITTER ON
	USART6->CR1 |= (1<<0); //USART ENABLED
	//LORA
	GPIOB->ODR &= ~((1<<4) | (1<<3)); //OPERATING MODE NORMAL
}
void LORA_SetModes(enum LORA_Mode MODE)
{
	switch(MODE) {
	    case 0:
	    	//NORMAL
	    				GPIOB->ODR &= ~(1<<4);
						GPIOB->ODR &= ~(1<<3);
	        break;
	    case 1:
	    	//WAKE UP
	    		    	GPIOB->ODR |= (1<<4);
	    		    	GPIOB->ODR &= ~(1<<3);
	        break;
	    case 2:
	    	//POWER SAVING
	    		    	GPIOB->ODR &= ~(1<<4);
	    		    	GPIOB->ODR |= (1<<3);
	    	break;
	    case 3:
	    	//SLEEP
						GPIOB->ODR |= (1<<4);
						GPIOB->ODR |= (1<<3);
	    	break;

	}
}
void LORA_SetConfig(LORA_Configuration config)
{
	LORA_CurrentConfig = config;
	LORA_SetModes(SLEEP);
	HAL_Delay(50);
	while ((GPIOD->IDR & (1 << 3)) == 1); 	
	//Save the parameters
	if(config.SaveParam) //Save
	UART_Transmit(0xC0);
	else //Dont Save
	UART_Transmit(0xC2);
	//Adress
	uint8_t high = (config.Address >> 8) & 0xFF;
	uint8_t low  = config.Address & 0xFF;
	UART_Transmit(high);
	UART_Transmit(low);
	//Speed
	uint8_t reg0 = 0;
	reg0 |= (config.Parity << 6);
	reg0 |= (config.UARTBaud << 3);
	reg0 |= (config.AirBaud);
	UART_Transmit(reg0);
	//Channel
	UART_Transmit(config.Channel);
	//Option
	uint8_t reg1 = 0;
	reg1 |= (config.FixedTransmission << 7); //0 Broadcast all , 1 Broadcast with spesific adress
	reg1 |= (config.PushPullMode << 6);
	reg1 |= (config.WakeTime << 3);
	reg1 |= (config.FEC << 2);
	reg1 |= (config.TxPower);
	UART_Transmit(reg1);
	while ((GPIOD->IDR & (1 << 3)) == 1);
	LORA_SetModes(NORMAL);
	while((GPIOD->IDR & (1 << 3)) == 1);
}
void LORA_SetID()
{
	HAL_Delay(1000);
	uint8_t high = (LORA_CurrentConfig.Address >> 8) & 0xFF;
	uint8_t low  = LORA_CurrentConfig.Address & 0xFF;
	UART_Transmit_Unsafe(high);
	UART_Transmit_Unsafe(low);
	UART_Transmit_Unsafe(LORA_CurrentConfig.Channel);
}
void LORA_Transmit(uint8_t val)
{
UART_Transmit(val);
}
uint8_t LORA_Receive()
{
uint8_t data;
while((GPIOD->IDR & (1<<3)) == 0);
data = UART_Receive();
return data;
}
