#include "LPP.h"
#include "LORA.h"
#include "UART.h"
#include "stm32h7xx.h"
void LPP_SendPacket(uint8_t channel, DataType type, float data)
{
    // while((GPIOD->IDR & (1<<3)) == 0);
    // Data Channel-Type
    UART_Transmit(channel);
    UART_Transmit((uint8_t)type);
    // Scaling process.
    int16_t scaled_data;
    switch (type)
    {
    case TEMPERATURE:
    case BAROMETER:
        scaled_data = (int16_t)(data * 10);
        break;
    case HUMIDITY:
        scaled_data = (int16_t)(data * 2);
        break;
    case ANALOG_INPUT:
    case ANALOG_OUTPUT:
    case GYROMETER:
        scaled_data = (int16_t)(data * 100);
        break;
    case ACCELEROMETER:
        scaled_data = (int16_t)(data * 1000);
        break;
    default:
        scaled_data = (int16_t)data;
        break;
    }
    uint8_t datasize;
    // Datasize
    switch (type)
    {
    case ANALOG_INPUT:
    case ANALOG_OUTPUT:
    case LUMINOSITY:
    case TEMPERATURE:
    case BAROMETER:
        datasize = 2;
        break;
    case ACCELEROMETER:
    case GYROMETER:
        datasize = 6;
        break;
    default:
        datasize = 1;
        break;
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_data >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
}
void LPP_SendPacketGPS(uint8_t channel, float latitude, float longitude, float altitude)
{
    // while((GPIOD->IDR & (1<<3)) == 0);
    UART_Transmit(channel);
    UART_Transmit((uint8_t)GPS);
    // Scaling process
    int32_t scaled_latitude;
    int32_t scaled_longitude;
    int32_t scaled_altitude;
    scaled_latitude = (int32_t)(latitude * 10000);
    scaled_longitude = (int32_t)(longitude * 10000);
    scaled_altitude = (int32_t)(altitude * 100);
    // Datasize
    uint8_t datasize = 3;
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_latitude >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_longitude >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_altitude >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
}
void LPP_SendPacketGyro(uint8_t channel, float xvel, float yvel, float zvel)
{
    // while((GPIOD->IDR & (1<<3)) == 0);
    UART_Transmit(channel);
    UART_Transmit((uint8_t)GYROMETER);
    // Scaling process
    int16_t scaled_xvel;
    int16_t scaled_yvel;
    int16_t scaled_zvel;
    scaled_xvel = (int16_t)(xvel * 100);
    scaled_yvel = (int16_t)(yvel * 100);
    scaled_zvel = (int16_t)(zvel * 100);
    // Datasize
    uint8_t datasize = 2;
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_xvel >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_yvel >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_zvel >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
}
void LPP_SendPacketAccelerometer(uint8_t channel, float xacc, float yacc, float zacc)
{
    // while((GPIOD->IDR & (1<<3)) == 0);
    UART_Transmit(channel);
    UART_Transmit((uint8_t)ACCELEROMETER);
    // Scaling process
    int16_t scaled_xacc;
    int16_t scaled_yacc;
    int16_t scaled_zacc;
    scaled_xacc = (int16_t)(xacc * 1000);
    scaled_yacc = (int16_t)(yacc * 1000);
    scaled_zacc = (int16_t)(zacc * 1000);
    // Datasize
    uint8_t datasize = 2;
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_xacc >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_yacc >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
    for (int i = datasize - 1; i >= 0; i--)
    {
        uint8_t byte = (scaled_zacc >> (8 * i)) & 0xFF;
        UART_Transmit(byte);
    }
}
