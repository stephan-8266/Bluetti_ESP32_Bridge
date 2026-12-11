#ifndef BTOOTH_H
#define BTOOTH_H
#include "Arduino.h"
#include "NimBLEDevice.h"

typedef struct __attribute__ ((packed)) {
  uint8_t prefix;            // 1 byte   
  uint8_t field_update_cmd;  // 1 byte 
  uint8_t page;              // 1 byte 
  uint8_t offset;            // 1 byte
  uint16_t len;              // 2 bytes  
  uint16_t check_sum;        // 2 bytes  
} bt_command_t;   


void btResetStack();
extern void initBluetooth();
extern void handleBluetooth();
extern void handleBTCommandQueue();
extern void sendBTCommand(bt_command_t command);
extern bool isBTconnected();
extern unsigned long getLastBTMessageTime();
#endif
