#include "LORA.h"
#include "UART.h"
#include "LPP.h"
#include "stm32f0xx.h"
LORA_Configuration LORA_CurrentConfig;

//USART2 TX PA2 RX PA3 M0 PA4 M1 PA5 AUX PA1

uint8_t CLOCK_Freq = 8;

void LORA_Init(uint16_t BAUD)
{
	//Clocks
	RCC->APB1ENR |= (1<<17); //USART2 Register.
	RCC->AHBENR |= (1<<17); //A Port.
	RCC->AHBENR |= (1<<22); //F Port(For the leds).
	//GPIO
	//PA5 M1 OUTPUT PUSH-PULL MED SPEED NO PULL,PUSH
	GPIOA->MODER |= (1<<10);
	GPIOA->MODER &= ~(1<<11);
	GPIOA->OTYPER &= ~(1<<5);
	GPIOA->OSPEEDR |= (1<<10);
	GPIOA->OSPEEDR &= ~(1<<11);
	GPIOA->PUPDR &= ~(3<<10);
	//PA4 M0 OUTPUT PUSH-PULL MED SPEED NO PULL,PUSH
	GPIOA->MODER |= (1<<8);
	GPIOA->MODER &= ~(1<<9);
	GPIOA->OTYPER &= ~(1<<4);
	GPIOA->OSPEEDR |= (1<<8);
	GPIOA->OSPEEDR &= ~(1<<9);
	GPIOA->PUPDR &= ~(3<<8);
	//PA1 AUX INPUT PUSH-PULL(unnecessary) LOW SPEED(unnecessary) PULL-UP
	GPIOA->MODER &= ~(3<<2);
	GPIOA->OTYPER &= ~(1<<1);
	GPIOA->OSPEEDR &= ~(3<<2);
	GPIOA->PUPDR |= (1<<2);
	GPIOA->PUPDR &= ~(1<<3);
	//PA3 RX ALTERNATE FUNCTION PUSH-PULL VERY HIGH SPEED PULL-UP
	GPIOA->MODER &= ~(1<<6);
	GPIOA->MODER |= (1<<7);
	GPIOA->OTYPER &= ~(1<<3);
	GPIOA->OSPEEDR |= (3<<6);
	GPIOA->PUPDR |= (1<<6);
	GPIOA->PUPDR &= ~(1<<7);
	//PA2 TX ALTERNATE FUNCTION PUSH PULL VERY HIGH SPEED NO PUSH,PULL(unnecessary)
	GPIOA->MODER &= ~(1<<4);
	GPIOA->MODER |= (1<<5);
	GPIOA->OTYPER &= ~(1<<2);
	GPIOA->OSPEEDR |= (3<<4);
	GPIOA->PUPDR &= ~(3<<4);
	//ALTERNATE FUNCTION
	// Önce temizle (bitleri sıfırla)
    GPIOA->AFR[0] &= ~((0xF << (4 * 2)) | (0xF << (4 * 3)));  
    GPIOA->AFR[0] |=  ((0x1 << (4 * 2)) | (0x1 << (4 * 3)));  
	//USART2
	uint32_t pclk1 = HAL_RCC_GetPCLK1Freq(); //CLOCK FREQUENCY
	USART2->BRR = pclk1 / 9600;	
	USART2->CR1 = 0; //ALL 0
	USART2->CR1 |= (1<<2); //RECEIVER ON
	USART2->CR1 |= (1<<3); //TRANSMITTER ON
	USART2->CR1 |= (1<<0); //USART ENABLED
	//LORA
	GPIOA->ODR &= ~((1<<4) | (1<<5)); //OPERATING MODE NORMAL
}
void LORA_SetModes(enum LORA_Mode MODE)
{
	switch(MODE) {
	    case 0:
	    	//NORMAL
	    				GPIOA->ODR &= ~((1<<4) | (1<<5));
	        break;
	    case 1:
	    	//WAKE UP
	    		    	GPIOA->ODR |= (1<<4);
	    		    	GPIOA->ODR &= ~(1<<5);
	        break;
	    case 2:
	    	//POWER SAVING
	    		    	GPIOA->ODR &= ~(1<<4);
	    		    	GPIOA->ODR |= (1<<5);
	    	break;
	    case 3:
	    	//SLEEP
						GPIOA->ODR |= ((1<<4) | (1<<5));
	    	break;

	}
}
void LORA_SetConfig(LORA_Configuration config)
{
	LORA_SetModes(SLEEP);
	HAL_Delay(30);
	while ((GPIOA->IDR & (1 << 1)) == 1);	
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
	while ((GPIOA->IDR & (1 << 1)) == 1);	
	LORA_SetModes(NORMAL);
	while ((GPIOA->IDR & (1 << 1)) == 1);	
}
void LORA_Transmit(uint8_t val)
{
while((GPIOA->IDR & (1<<1)) == 0);
UART_Transmit(val);
}
int8_t LORA_Receive()
{
uint8_t data;
while((GPIOA->IDR & (1<<1)) == 0);
data = UART_Receive();
return (int8_t)data;
}
