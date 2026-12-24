#include "LPP.h"
#include "LORA.h"
#include "UART.h"
#include "stm32f0xx.h"
#include "main.h"
SensorData data;
void LPP_TakePacket()
{
    //First byte channeldata
    uint8_t channeldata;
    channeldata = UART_Receive();
    //Second byte type
    uint8_t type;
    type = UART_Receive();
     if(type == 71)
        {
            GPIOF->ODR |= (1 << 1);
            GPIOF->ODR |= (1 << 0);
            GPIOA->ODR |= (1 << 0);
        }
    //Datalenght
    uint8_t datasize;
    switch (type) {
		case ANALOG_INPUT:
		case ANALOG_OUTPUT:
		case LUMINOSITY:
		case TEMPERATURE:
		case BAROMETER:
			datasize = 2;
			break;
		case ACCELEROMETER:
        LPP_TakePacketAccelerometer();
        return;
        break;
		case GYROMETER:
        LPP_TakePacketGyro();
        return;
		break;
        case GPS:
        LPP_TakePacketGPS();
        return;
        break;
		default:
		datasize = 1;
		break;
	}
    //Scaled Data
    int16_t scaled_data = 0;
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_data |= ((int16_t)data << (8*i));
    }
    //Data
    switch (type) {
       case TEMPERATURE:
           data.temperature = (float)(scaled_data / 10);
           break;
       case BAROMETER:
           data.barometer = (float)(scaled_data / 10);
           break;
       case HUMIDITY:
           data.humidity = (float)(scaled_data / 2);
           break;
       case ANALOG_INPUT:
           data.analog_input = (float)scaled_data;
           break;
       case ANALOG_OUTPUT:
           data.analog_output = (float)scaled_data;
           break;
       default:
           break;
   }

}
void LPP_TakePacketGPS()
{
    //Datalenght
    uint8_t datasize = 3;
    //Scaled Data
    int32_t scaled_latitude = 0;
    int32_t scaled_longitude = 0;
    int32_t scaled_altitude = 0;

    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_latitude |= ((int32_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_longitude |= ((int32_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_altitude |= ((int32_t)data << (8*i));
    }
    //Data
    data.gps_lat = ((float)scaled_latitude) / 10000.0f;
    data.gps_lon = ((float)scaled_longitude) / 10000.0f;
    data.gps_alt = ((float)scaled_altitude) / 100.0f;
}
void LPP_TakePacketGyro()
{
    //Datalenght
    uint8_t datasize = 2;
    //Scaled Data
    int16_t scaled_xvel = 0;
    int16_t scaled_yvel = 0;
    int16_t scaled_zvel = 0;

    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_xvel |= ((int16_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_yvel |= ((int16_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_zvel |= ((int16_t)data << (8*i));
    }
    //Data
    data.gyro_x = ((float)scaled_xvel) / 100.0f;
    data.gyro_y = ((float)scaled_yvel) / 100.0f;
    data.gyro_z = ((float)scaled_zvel) / 100.0f;
}
void LPP_TakePacketAccelerometer()
{
    //Datalenght
    uint8_t datasize = 2;
    //Scaled Data
    int16_t scaled_xacc = 0;
    int16_t scaled_yacc = 0;
    int16_t scaled_zacc = 0;

    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_xacc |= ((int16_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_yacc |= ((int16_t)data << (8*i));
    }
    for(int i = datasize -1; i >= 0; i--)
    {
        uint8_t data = UART_Receive();
        scaled_zacc |= ((int16_t)data << (8*i));
    }
    //Data
    data.accel_x = ((float)scaled_xacc) / 1000.0f;
    data.accel_y = ((float)scaled_yacc) / 1000.0f;
    data.accel_z = ((float)scaled_zacc) / 1000.0f;
}