#ifndef LPP_H
#define LPP_H
#include <stdint.h>

// Data types
typedef enum
{
	  	DIGITAL_INPUT      = 00,
	    DIGITAL_OUTPUT     = 01,
	    ANALOG_INPUT       = 02,
	    ANALOG_OUTPUT      = 03,
	    LUMINOSITY         = 65,
	    PRESENCE           = 66,
	    TEMPERATURE        = 67,
	    HUMIDITY           = 68,
	    ACCELEROMETER      = 71,
	    BAROMETER          = 73,
	    GYROMETER          = 86,
	    GPS                = 88
} DataType;
//Datas
typedef struct
{

} LPP_Packet;
void LPP_SendPacket(uint8_t channel , DataType , float data);
void LPP_SendPacketGPS(uint8_t channel , float latitude , float longitude , float altitude);
void LPP_SendPacketGyro(uint8_t channel, float xvel, float yvel, float zvel);;
void LPP_SendPacketAccelerometer(uint8_t channel, float xacc, float yacc, float zacc);
#endif
