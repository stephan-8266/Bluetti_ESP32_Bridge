#include "BluettiConfig.h"
#include "BTooth.h"
#include "utils.h"
#include "PayloadParser.h"
#include "BWifi.h"
#include "display.h"

#ifndef BLUETOOTH_SCAN_DURATION_IN_SECONDS
  #define BLUETOOTH_SCAN_DURATION_IN_SECONDS 10
#endif

// The remote Bluetti service we wish to connect to.
static BLEUUID serviceUUID("0000ff00-0000-1000-8000-00805f9b34fb");

// The characteristics of Bluetti Devices
static BLEUUID WRITE_UUID("0000ff02-0000-1000-8000-00805f9b34fb");
static BLEUUID NOTIFY_UUID("0000ff01-0000-1000-8000-00805f9b34fb");

static volatile bool doConnect = false;
static volatile bool connected = false;
static bool doScan = true;          // keep scanning until the Bluetti device was found
static NimBLEAddress bluettiAddress;  // copy of the address, scan results are freed on every new scan
static BLEClient* pClient = nullptr;  // created once and reused for every reconnect
static BLERemoteCharacteristic* pRemoteWriteCharacteristic = nullptr;
static BLERemoteCharacteristic* pRemoteNotifyCharacteristic = nullptr;

int pollTick = 0;

// holds the last polling request, the next 0x03 response belongs to it
QueueHandle_t commandHandleQueue;
QueueHandle_t sendQueue;

static volatile unsigned long lastBTMessage = 0;  // last data received from the Bluetti device
static unsigned long lastBTPoll = 0;              // last polling request sent

class MyClientCallback : public BLEClientCallbacks {
  void onConnect(BLEClient* pclient) {
    Serial.println(F("BLE - onConnect"));
     #ifdef DISPLAYSSD1306
      disp_setBlueTooth(true);
     #endif
  }

  void onDisconnect(BLEClient* pclient) {
    connected = false;
    Serial.println(F("BLE - onDisconnect"));
    #ifdef DISPLAYSSD1306
      disp_setBlueTooth(false);
    #endif
    #ifdef RELAISMODE
      #ifdef DEBUG
        Serial.println(F("deactivate relais contact"));
      #endif
      digitalWrite(RELAIS_PIN, RELAIS_LOW);
    #endif
  }
};

/**
 * Scan for BLE servers and find the first one that advertises the service we are looking for.
 */
class BluettiAdvertisedDeviceCallbacks: public BLEAdvertisedDeviceCallbacks {
 /**
   * Called for each advertising BLE server.
   */
  void onResult(BLEAdvertisedDevice *advertisedDevice) {
    Serial.print(F("[BLE] Advertised Device found: "));
    Serial.println(advertisedDevice->toString().c_str());

     ESPBluettiSettings settings = get_esp32_bluetti_settings();
    // We have found a device, let us now see if it contains the service we are looking for.
    if (advertisedDevice->haveServiceUUID() && advertisedDevice->isAdvertisingService(serviceUUID) && (strcmp(advertisedDevice->getName().c_str(),settings.bluetti_device_id)==0) ) {
      BLEDevice::getScan()->stop();
      bluettiAddress = advertisedDevice->getAddress();
      doConnect = true;
    }
  } 
};

static void startScan(){
  // non-blocking scan, the main loop keeps running while scanning
  BLEDevice::getScan()->start(BLUETOOTH_SCAN_DURATION_IN_SECONDS, nullptr, false);
}

void initBluetooth(){
  commandHandleQueue = xQueueCreate( 1, sizeof(bt_command_t ) );
  sendQueue = xQueueCreate( 5, sizeof(bt_command_t) );

  BLEDevice::init("");
  BLEScan* pBLEScan = BLEDevice::getScan();
  pBLEScan->setAdvertisedDeviceCallbacks(new BluettiAdvertisedDeviceCallbacks());
  pBLEScan->setInterval(1349);
  pBLEScan->setWindow(449);
  pBLEScan->setActiveScan(true);
  startScan();
}


static void notifyCallback(
  BLERemoteCharacteristic* pBLERemoteCharacteristic,
  uint8_t* pData,
  size_t length,
  bool isNotify) {

#ifdef DEBUG
    Serial.println("[BT] F01 - Write Response");
    /* pData Debug... */
    for (int i=1; i<=length; i++){
       
      Serial.printf("%02x", pData[i-1]);
      
      if(i % 2 == 0){
        Serial.print(" "); 
      } 

      if(i % 16 == 0){
        Serial.println();  
      }
    }
    Serial.println();
#endif

    if (length < 2){
      return;
    }
    lastBTMessage = millis();

    if (pData[1] == 0x03){
      // response to a polling request, never block inside the BLE callback
      bt_command_t command_handle;
      if(xQueueReceive(commandHandleQueue, &command_handle, 0)){
        parse_bluetooth_data(command_handle.page, command_handle.offset, pData, length);
      }
    } else {
      // e.g. 0x06 response to a write command, only logged by the parser
      parse_bluetooth_data(0, 0, pData, length);
    }
}

static bool connectToServer() {
    Serial.print(F("[BT] Forming a connection to "));
    Serial.println(bluettiAddress.toString().c_str());

    BLEDevice::setMTU(517); // set client to request maximum MTU from server (default is 23 otherwise)
    if (pClient == nullptr){
      pClient = BLEDevice::createClient();
      if (pClient == nullptr){
        Serial.println(F("[BT] Failed to create client"));
        return false;
      }
      pClient->setClientCallbacks(new MyClientCallback());
      Serial.println(F("[BT] - Created client"));
    }

    // Connect to the remote BLE Server, the address contains the address type (public or random)
    if (!pClient->connect(bluettiAddress)){
      Serial.println(F("[BT] Failed to connect to server"));
      return false;
    }
    Serial.println(F("[BT] - Connected to server"));
  
    // Obtain a reference to the service we are after in the remote BLE server.
    BLERemoteService* pRemoteService = pClient->getService(serviceUUID);
    if (pRemoteService == nullptr) {
      Serial.print(F("[BT] Failed to find our service UUID: "));
      Serial.println(serviceUUID.toString().c_str());
      pClient->disconnect();
      return false;
    }
    Serial.println(F("[BT] - Found our service"));


    // Obtain a reference to the characteristic in the service of the remote BLE server.
    pRemoteWriteCharacteristic = pRemoteService->getCharacteristic(WRITE_UUID);
    if (pRemoteWriteCharacteristic == nullptr) {
      Serial.print(F("[BT] Failed to find our characteristic UUID: "));
      Serial.println(WRITE_UUID.toString().c_str());
      pClient->disconnect();
      return false;
    }
    Serial.println(F("[BT] - Found our Write characteristic"));

    // Obtain a reference to the characteristic in the service of the remote BLE server.
    pRemoteNotifyCharacteristic = pRemoteService->getCharacteristic(NOTIFY_UUID);
    if (pRemoteNotifyCharacteristic == nullptr) {
      Serial.print(F("[BT] Failed to find our characteristic UUID: "));
      Serial.println(NOTIFY_UUID.toString().c_str());
      pClient->disconnect();
      return false;
    }
    Serial.println(F("[BT] - Found our Notify characteristic"));

    // Read the value of the characteristic.
    if(pRemoteWriteCharacteristic->canRead()) {
      std::string value = pRemoteWriteCharacteristic->readValue();
      Serial.print(F("[BT] The characteristic value was: "));
      Serial.println(value.c_str());
    }

    if(pRemoteNotifyCharacteristic->canNotify())
      pRemoteNotifyCharacteristic->registerForNotify(notifyCallback);

    // drop requests left over from a previous connection
    xQueueReset(commandHandleQueue);
    xQueueReset(sendQueue);
    lastBTMessage = millis();
    connected = true;
     #ifdef RELAISMODE
      #ifdef DEBUG
        Serial.println(F("[BT] activate relais contact"));
      #endif
      digitalWrite(RELAIS_PIN, RELAIS_HIGH);
    #endif

    return true;
}


void handleBTCommandQueue(){

    bt_command_t command;
    if(xQueueReceive(sendQueue, &command, 0)) {
      
#ifdef DEBUG
    Serial.print("[BT] Write Request FF02 - Value: ");
    
    for(int i=0; i<8; i++){
       if ( i % 2 == 0){ Serial.print(" "); };
       Serial.printf("%02x", ((uint8_t*)&command)[i]);
    }
    
    Serial.println("");
#endif
      pRemoteWriteCharacteristic->writeValue((uint8_t*)&command, sizeof(command),true);
 
     };  
}

void sendBTCommand(bt_command_t command){
    bt_command_t cmd = command;
    if (xQueueSend(sendQueue, &cmd, 0) != pdTRUE){
      Serial.println(F("[BT] send queue full, command dropped"));
    }
}

void handleBluetooth(){

  if (doConnect == true) {
    doConnect = false;
    if (connectToServer()) {
      Serial.println(F("We are now connected to the Bluetti BLE Server."));
    } else {
      Serial.println(F("We have failed to connect to the server, scanning again."));
    }
  }

  if ((millis() - lastBTMessage) > (MAX_DISCONNECTED_TIME_UNTIL_REBOOT * 60000)){ 
    Serial.println(F("[BT] disconnected over allowed limit, reboot device"));
    #ifdef SLEEP_TIME_ON_BT_NOT_AVAIL
        esp_deep_sleep_start();
    #else
        ESP.restart();
    #endif
  }

  if (connected) {

    // poll for device state
    if ( millis() - lastBTPoll > BLUETOOTH_QUERY_MESSAGE_DELAY){

       bt_command_t command;
       command.prefix = 0x01;
       command.field_update_cmd = 0x03;
       command.page = bluetti_polling_command[pollTick].f_page;
       command.offset = bluetti_polling_command[pollTick].f_offset;
       command.len = (uint16_t) bluetti_polling_command[pollTick].f_size << 8;
       command.check_sum = modbus_crc((uint8_t*)&command,6);

       // the newest request replaces an unanswered one, never blocks
       xQueueOverwrite(commandHandleQueue, &command);
       if (xQueueSend(sendQueue, &command, 0) != pdTRUE){
         Serial.println(F("[BT] send queue full, polling request dropped"));
       }

       if (pollTick == sizeof(bluetti_polling_command)/sizeof(device_field_data_t)-1 ){
           pollTick = 0;
       } else {
           pollTick++;
       }
            
      lastBTPoll = millis();
    }

    handleBTCommandQueue();
    
  }else if(doScan && !doConnect && !BLEDevice::getScan()->isScanning()){
    startScan();
  }
}

void btResetStack()
{
  connected=false;

}

bool isBTconnected(){
  return connected;
}

unsigned long getLastBTMessageTime(){
    return lastBTMessage;
}
