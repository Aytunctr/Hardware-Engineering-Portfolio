#include <Arduino.h>
#include "can.h"
struct {            
    uint8_t temp = 0;
    uint8_t temp1;
    uint8_t current = 0;
    uint8_t current1;
    uint8_t voltage = 0;
    uint8_t voltage1;
    uint8_t battery = 0;
    uint8_t battery1;
    uint8_t watt1 = 0;
    uint8_t watt2 = 0;
    uint8_t acc1;
    uint8_t acc2;  
}data;

void setup()
{
    Serial.begin(9600); 
    MCP2515::init(6 , BAUD_125kbps);
    //randomSeed(analogRead(0));
}

void loop()
{  
    /*data.temp = random(0 , 100);
    data.current = random(0 , 20);
    data.voltage = random(0 , 15);
    data.watt1 = random(0 , 75);
    data.watt2 = random(0 , 60);
    data.acc1 = random(0 , 25);
    data.acc2 = random(0 , 99);*/

    for(int i = 0; i <= 150; i++)
    {
    data.temp = i;
    data.current = i;
    data.voltage = i;
    data.battery = i;
    data.watt1 = i;
    data.watt2 = i;
    MCP2515::messageTransmit(231,210,65,data.current,data.current1,253,253,232);
    MCP2515::messageTransmit(231,210,87,data.watt1,data.watt2,253,253,232);
    MCP2515::messageTransmit(231,210,86,data.voltage,data.voltage1,253,253,232);
    MCP2515::messageTransmit(231,210,66,data.battery,data.battery1,253,253,232);
    MCP2515::messageTransmit(231,210,84,data.temp,data.temp1,253,253,232);
    }
    
    MCP2515::errorMessages(); 
    /*
0    
    uint8_t* array = MCP2515::dataArrayReader();

    for (int i = 0; i < 8; i++) {
        Serial.println(array[i]);
    }
    
    delete[] array;
    delay(50);
    */
}