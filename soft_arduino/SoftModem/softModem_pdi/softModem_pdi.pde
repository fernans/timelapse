
#include <SoftModem.h>  

 SoftModem modem;
 int led = 13; 

 void setup ()
 {
 pinMode(led, OUTPUT);
 Serial . begin (57600);
 modem. begin ();
 Serial . println ("Start");
 }  

 void loop ()
 {
 while (modem. available ())
  { // iPhone is receiving data from the check
  //Serial . println ("Data in");
  int c = modem. read (); //1byte Lead
  if (isprint(c))
   {
   Serial . print ((char)c); //PC sends
   }
  else
   {
   Serial . print ("("); //Hex printable characters are displayed in
   Serial . print (c, HEX );
   Serial . print (")");
   }
  }
 while ( Serial . available ())
  { //PC to make sure data is received from
 // Serial . println ("Data out");
  char c = Serial . read (); //1byte Lead
  modem. write (c); //iPhone send
  }
 }
