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
// Datas
typedef struct {
    float temperature;
    float humidity;
    float barometer;
    float analog_input;
    float analog_output;

    float accel_x;
    float accel_y;
    float accel_z;

    float gyro_x;
    float gyro_y;
    float gyro_z;

    float gps_lat;
    float gps_lon;
    float gps_alt;
} SensorData;
extern SensorData data;
void LPP_TakePacket();
void LPP_TakePacketGPS();
void LPP_TakePacketGyro();
void LPP_TakePacketAccelerometer();
#endif
