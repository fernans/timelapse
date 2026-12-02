// Declaration of variables 
int pingNumber = 0;
// Var to hold what pin has to change
int lastRead = 0;
// Var to hold the last char read 
int preLastRead = 0; //Var to hold the char before the last 
int botoPin = 2;
char read();
boolean yetRead = true; //Var to hold if we have read the serial data
// Function to convert received bytes to decimal numbers
void readSerialData () { 
        pingNumber = 0;
        if(Serial.available()) { 
                yetRead = false;
                while (Serial.available()){ 
                        preLastRead = lastRead; 
                        lastRead = Serial.read()-48;
                        pingNumber = pingNumber*10+lastRead;
                        Serial.println(pingNumber);
                }
                //At this moment, lastRead was a 0 (to make the end of the data) 
                pingNumber = (pingNumber-lastRead)/10;
                //This is the ping number without the lastChar (1-0 ON-OFF)
                pingNumber = (pingNumber-preLastRead)/10;
                //If want debug, uncomment next line
                Serial.println(pingNumber);
        } 

}
//the setup, declared all pins as output
void setup() {
        Serial.begin(19200); //setup serial conversation at 9600 bauds
       pinMode(12,OUTPUT);
       pinMode(11,OUTPUT);
       pinMode(10,OUTPUT);
       pinMode(9,OUTPUT);
   
}                                                                                                                                                                                                                  
void loop () {
        //Read if something has come
       byte txByte;
        readSerialData();
        //If there's something out there
        if( yetRead == false) {
                Serial.print("Numero ping : "); 
                Serial.print(pingNumber);
                yetRead = true; 
                //Have i to explain this?
                if(preLastRead==1) {
                        Serial.println(" debe estar encendido");
                        digitalWrite(pingNumber, HIGH);
                } else {
                        Serial.println(" debe estar apagado");
                        digitalWrite(pingNumber, LOW);
                }; 
      Serial.flush();  
      } 
  
}
