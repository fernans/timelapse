/*


OpenMoco

Time-lapse Core Engine

See www.openmoco.org for more information


(c) 2008, 2009 C.A. Church

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.


*/

/*

  ========================================
  Alt IN/OUT controls
  ========================================
  
*/

void alt_trigger_run() {

  /* Alt Input/Output flags
  
    
    B0 = ALT set as input
    B1 = ALT set as output
    B2 = ALT before camera
    B3 = ALT after camera
    B4 = ALT before motor
    B5 = ALT after motor
    B6 = ALT runs camera
    B7 = ALT runs motor
    
   */
    
  
 if( alt_status & B01000000 ) {
   
     // alt is set as output, trigger alt

    pinMode(ALT_PIN, OUTPUT);
    
     // does alt1 have no associated action?
   if( alt_data == 0 )
     return;
     
     // if there's a pre-delay, execute it
   if( ( alt_data >> 16 ) != 0 )
     delay( alt_data >> 16 );
     
   
   digitalWrite(ALT_PIN, HIGH);
   
   delay( (unsigned int) alt_data );

   digitalWrite(ALT_PIN, LOW);
   
 }
  else if( alt_status & B10000000 ) {
   
     // alt 1 is set as an input trigger, calls motor or
     // camera control
  
     // does alt have no associated action?
   if( alt_data == 0 )
     return;
     
     // if a camera trigger, 

     // if there's a pre-delay, execute it
   if( ( alt_data >> 16 ) != 0 )
     delay( alt_data >> 16 );
     
   if( alt_status & B00000010 ) {
       // camera fire trigger, exposing for given amount of time
     fire_camera( (unsigned int) alt_data );
   }
   else {
            
     // motor move trigger, move given motor in given dir for given # of steps
     
      // determine motor # and direction
     byte motor = ( (unsigned int) alt_data ) >> 14;
     byte dir   = ( ( (unsigned int) alt_data ) >> 12 ) & B00000011;     
     
     set_motor_dir( motor, dir );
     
       // get just last 13 bits for # of steps
     motor_pulse_steps_linear( motor, (unsigned int) alt_data & (unsigned int) 8191 );
   }
   
  } // end else if( alt_status...

}
      

// define our signal handler:



SIGNAL (PCINT1_vect) {

   // signal handler for alt input
   // set a flag so the next loop will
   // catch it.
  
  if( digitalRead(ALT_PIN) == HIGH ) {
    if( alt_pin_state == LOW ) {
        alt_trigger   = true;
        alt_pin_state = HIGH;
    }
  }
  else {
    alt_pin_state = LOW;
  }
  
}  


void alt_enable_input(boolean on) {

  
    // disable interrupts  
  cli();
  
    // turn on or off interupt handler
  if( on ) {
    
    PCMSK1 |= (1<<PCINT13); //  tell pin change mask to listen to pin13 (analog 5)
    PCICR  |= (1<<PCIE1); // enable PCINT interrupt
    
  }
  else {
    PCMSK1 |= (0<<PCINT13); //  tell pin change mask to not listen to pin13 (analog5)
    PCICR  |= (0<<PCIE1); // disable PCINT interrupt
    

  }

    // enable interrupts
  sei();
  
}


