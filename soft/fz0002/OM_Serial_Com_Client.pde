/*


OpenMoco

Time-lapse Core Engine

See www.openmoco.org for more information


(c) 2008, 2009, 2010 C.A. Church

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

 =========================================
 Serial communication functions - receiving protocol
 =========================================
 
*/

/* 

   NOTE: The serial protocol is a BINARY protocol, not an ascii
   protocol.  All data transmitted should be the binary representation.
   
   All multi-byte values shall be transmitted in BIG ENDIAN form,
   that is, always start with the MSB and end with the LSB
   
   No request should start with a byte value of zero (0x00), this is
   invalid.
   
   
   available serial commands:

   serial protocol:
   
   Byte0   = Command code (1-254)
   Byte1   = Command data length (0-254 bytes)
   Byte2-x = <data length bytes>
   
   
   For each request, a response will be sent indicating success or failure.
   A successful request will respond with a binary value of 1, 0x01.  A 
   failed request will result in a response of 0, 0x00.
   
   See the further below for complete details of the response values.
   
   
   Command codes:
   
   1: program control
   
      Data length: 1-4
      
      Data Byte 0 value:

      0 (noop/test)

        Does nothing.  Responds back ok.
        Used for testing if the device is listening
        
      1 (start)
      2 (pause)
      3 (stop)
      4 (camera on)
      5 (camera off)
      6 (move motor now)
      
        Byte 1    : motor #
        Byte 2    : dir (0/1)
        Bytes 3-4 : distance to move
        
      7 (send motor home)
    
        Byte 1 : motor #  
      
      8 (shoot camera now)

        Bytes 1-4  : exposure time
 
      9 (motor kill line)
      
        Byte 1 : enable/disable (1/0)
        
          -- triggers motor sleep line high 
             between motor moves

      10 (motor minimum step delay)

        Bytes 1-2 : microseconds
  
      11 (motor maximum step delay)
        
        Bytes 1-2 : microseconds
        

      12 (trigger down ramp now)

        Byte 1 : motor #
  
      13 (set exposure action mod)

        Bytes 1-2 : divisor
        
        
      100 (get current status)
 
        Byte 1 : status type
   
        Values:
   
           0 (api version)
           
             returns current api version
             
             RESPONSE:
             
               1 byte:
               
                 version
                 
                 
           1 (program run status)
      
              indicates started, stopped, paused
  
              RESPONSE:
              
                1 byte:
                
                  0 (stopped or paused)
                  1 (running)
                  
              
           2 (program run time)
             
              indicates currenrt run time counter
              
              RESPONSE: 
              
                  4 bytes:
                  
                    current run time (unsigned long - 32 bits)
              
           3 (camera enabled status)
      
              indicates camera currently enabled/disabled status
              
              RESPONSE:
              
                  1 byte:
                  
                    0: camera off
                    1: camera on
                    
              
           4 (camera current shot count)
           
              indicates current camera shot count
              
              RESPONSE:
              
                  4  bytes:
                  
                    current shot count (unsigned long)
                    
           5 (camera interval time)
           
              indicates current camera interval time
              
              RESPONSE:
              
                  2 bytes:
                  
                    current interval time (unsigned int)
                    
           6 (camera exposure time)
           
              indicates current camera exposure time
              
              RESPONSE:
              
                  4 bytes:
                  
                    current exposure time (unsigned long)
                    
           7 (camera post time)
           
              indicates current camera post-exposure delay time
              
              RESPONSE:
              
                2 bytes:
                
                  current post delay time (unsigned int)
           
           8 (camera currently firing)
        
            
              indicates whether camera is currently exposing
              
              RESPONSE:
              
                  1 byte:
                  
                    0: camera not currently firing
                    1: camera currently firing
                    
           9 (motor enabled)
           
               Byte 2:  motor #
               
               indicates whether given motor is enabled
               
               RESPONSE
               
                 1 byte:
                   
                    0: motor not enabled
                    1: motor enabled
                    
           10 (motor dir)
           
               Byte 2: motor #
               
               indicates current motor direction
               
               RESPONSE:
               
                 1 byte:
                 
                   motor direction
                   
                   
           11 (motor steps moved)
           
               Byte 2: motor #
               
               indicates total steps moved in program execution
               
               RESPONSE:
               
                 4 bytes:
                   
                     motor steps moved (unsigned long)
                     
           12 (motor dist from home)
           
               Byte 2: motor #
               
                 NOTE: Returns signed value, +/-
               
               indicates current distance from home position
               
               RESPONSE:
               
                 4 bytes:
                 
                   distance from home position (signed long)
                   
           13 (noop - reserved for motor dist from end)
           
           14 (motor max step)
           
               Byte 2: motor #
               
               indicates max step setting for motor
               
               RESPONSE:
               
                 4 bytes:
                 
                   max steps (unsigned long)
               
           15 (motor ramp)
           
               Byte 2: motor #
               
               indicates ramp value for motor
              
               RESPONSE:
               
                 1 byte:
                   
                     motor ramp value
                     
           16 (motor backlash)
          
               Byte 2: motor #
              
               indicates current backlash setting for motor
               
               RESPONSE:
               
                 1 byte:
                 
                   motor backlash value

           17 (motor steps)

              Byte 2: motor #
     
              indicates steps between shots
   
              RESPONSE:
   
                 2 bytes:
      
                  motor steps value           
             
           18 (camera keyframe)

              Byte 2: keyframe index
     
              indicates keyframe at current index
              (0 if not set/already triggered)
   
              RESPONSE:
   
                 8 bytes:
      
                  keyframe value
                  
           19 (time keyframe)

              Byte 2: keyframe index
     
              indicates keyframe at current index
              (0 if not set/already triggered)
   
              RESPONSE:
   
                 8 bytes:
      
                  keyframe value

           20 (motor keyframe)

              Byte 2: keyframe index
     
              indicates keyframe at current index
              (0 if not set/already triggered)
   
              RESPONSE:
   
                 4 bytes:
      
                  keyframe value

           21 (action)

              Byte 2: action index
     
              indicates action data at current index
              (0 if not set)
   
              RESPONSE:
   
                 4 bytes:
      
                  action value
                  
            22 (posicion)
                RESPUESTA:
                16 bytes
                   un entero largo para posición de motor 0
                   un entero largo para posicion de motor 1
                   un entero largo para posicion de motor 2
                   
             
   2: set program data
   
     Data length: ...
     
     Byte 0: setting type
     
       1 (camera)
       2 (motor)
       3 (action)
       4 (keyframe)
       5 (alt in/out)

     Camera Controls (1) :
     
       Data Length: 3-5
       
        Byte 1: 
        
             1 (cycle delay)
             
               Bytes 2-3 : delay time
               
             2 (exposure time)
             
               Bytes 2-5 : exposure time
               
             3 (pre-focus tap time)
               
                Bytes 2-3 : pre-tap time
                
             4 (max shots)
             
               Bytes 2-3 : max shot count
              
             5 (camera post-delay)
               
               Bytes 2-3 : post delay time

             6 (focus high with shutter high)

               Byte 2  : focus w. shutter on/off (1/0)
              
             7 (camera cycle repeat count) 
             
               Byte 2  : count of repeat shots to make in cycle
                         ( 0 = off )
                  
             8 (camera cycle add action)
             
               Byte 2  : cycle action index (0-3)
               Byte 3  : action id
               
             9 (camera cycle add action - complete)
             
               Byte 2  : cycle action index (0-3)
               Byte 3  : action id

             10 (camera cycle return motors home after cycle)

                Byte 2 : on/off (1/0)
                
             11 (camera action exp divisor)
              
               Bytes 2-5  : divisor (float)
               
      Motor Controls (2) : 
      
          Data Length: 2-6
          
          Byte 1: 
          
            1 (set motor steps)
            
              Byte   2   : motor #
              Bytes  3-4 : step count
              
            2 (set motor ramp)
             
              Byte 2    : motor #
              Byte 3    : ramp factor
              
            3 (set motor dir)
            
              Byte 2    : motor #
              Byte 3    : direction
            
            4 (set motor max steps)  
            
              Byte 2    : motor #
              Byte 3-6  : max step count    

            5 (set motor enable)
            
              Byte 2    : motor #
              
            6 (set motor disable)
            
              Byte 2    : motor #
              
            7 (set current position as 'home')
            
              Byte 2    : motor #
              
            8 (set backlash amount in steps)
          
              Byte 2    : motor #
              Byte 3    : backlash steps  
              
      Action Data (3) :

          Data Length: 3-6

          Byte 1:
      
            1 (camera action)
        
              Byte 2  :   action #
              Byte 3 (enable/disable/exp)
                
                1  (enable)
                  Bytes 4-5: interval time
                
                2  (disable)
     
                3  (exp set)
                
                  Byte 4-5 : value (0-65,536)
                  
                4  (exp mult)
                  
                  Byte 4-5 : value (0-65,536)
                    
            2 (motor action)
            
              Byte 2  :  action #
              Byte 3  :  motor #
              Byte 4  : enable /disable (0,1,2,3)
              Byte 5  : dir (0,1,2,3)
              
              Byte 6  (command)
                
                 1 (change move)
                 
                   Byte 7-8 : steps (0-65,536)
                 
                 2 (start down ramp)

                 3 (move now)
                 
                   Byte 7-8 : steps (0-65,536)
              
              
             3 (program action)

              Byte 2   : action #
              Byte 3
     
                 1 (stop program)
                 2 (start program)
                 3 (pause program)             

              4 (delete action)
              
                Byte 2: action #
                

      Keyframes (4) :

          Data Length: 7-8

          Byte 1: keyframe type    
          
            1 (camera)      
              Byte 2:   position            
              Byte 3-6: keyframe
              Byte 7:   action #
              
            2 (motor)
            
              Byte 2:   position
              Byte 3:   motor #
              Byte 4-7: Keyframe
              Byte 8:   action #
            
              
            3 (time)
              
              Byte 2:   position
              Byte 3-6: Keyframe
              Byte 7:   action #
              
      Alt In/Out (5) :
      
      
         Data Length: 6-7
         
         Byte 1: in/out
         
           1 (input)
           
             Byte 2:
             
               1 (trigger camera)
               
                 Bytes 3-4 : pre-delay
                 Bytes 5-6 : exposure time
                 
               2 (trigger motor)
               
                 Byte 3    : motor #
                 Byte 4    : direction
                 Bytes 5-6 : pre-delay
                 Bytes 6-7 : steps (8191 max)
               
              
           2 (output)
           
             Byte 2:
             
               1 (before camera)
               2 (after camera)
               3 (before motors)
               4 (after motors)
               
             Bytes 3-4 : pre-delay
             Bytes 5-6 : trigger time
             

            
  Responses from serial protocol:
  
  All requests will generate a response to the request.
  The response is always generated AFTER the request is
  completed, thus if you request to move a motor X steps,
  the response will be sent after the motor has moved the
  given # of steps.
  
  The serial response has the following structure:
  
  Byte 0: status
  Byte 1: response data len (0-255 bytes)
  Byte 2-x: response data
  
  response status is always either successful (0x01), or
  failed (0x0).
  
  For all requests that set a value or trigger a command,
  (i.e. not status requests) the response data len will be
  0x0.  
  
  For all status requests, the response data len will be
  greater than or equal to 0x01.
  
  
         
       
*/
    

byte serial_got_command() {
 
 byte command_val    = 0;
 byte com_byte_count = 0;

 
 if( Serial.available() ) {
     // hardware serial (host pc?) has data ready for us
   command_val = (byte) Serial.read();
   
   if( command_val > 0 ) {
       // wait until we have data
     while( ! Serial.available() ) { ; }
       // get data length     
     com_byte_count = (byte) Serial.read();
                                                                                        Serial1.print("com_byte_count ="); Serial1.print(com_byte_count,DEC); Serial1.println(".");

   }
      
 }
 else {
     // serial does not have data in the buffer
   return( 0 );
 }

Serial1.println("*");
    // check for overflow
    // note: we will still be in error condition, as
    // there will be values left in the serial buffer
    // on the next read, from this command
    
 if(com_byte_count > SER_COM_BUFFER_LEN)
   com_byte_count = SER_COM_BUFFER_LEN;
       
                    
   // clear out any previous command data
 memset(input_serial_buffer, 0, sizeof(char) * SER_COM_BUFFER_LEN);

 serial_time = millis();
 
   // populate command data buffer
 for( int i = 1; i <= com_byte_count; i++ ) {
     // get com_byte_count character values from the serial
     // buffer
     
       // wait until we have data ready
     while( ! Serial.available() ) { 
       if( millis() - serial_time > SERIAL_TIMEOUT ) {
         // timed out waiting for complete input
             // send 'fail' response
         serial_write((byte)0);
         serial_write((byte)0);
         return( 0 );  
       }
     }
     
     input_serial_buffer[i - 1] = (byte) Serial.read();   
     Serial1.print("byte("); Serial1.print(i-1,DEC);Serial1.print( ") =["); Serial1.print(input_serial_buffer[i - 1],HEX); Serial1.println("]");

  
 }
 Serial1.println("-----------------------------------------"); 
 return( command_val );
}




void serial_execute_command(byte command) {
 Serial1.print("comando = ("); Serial1.print(command,DEC); Serial1.println(")");
 switch(command) {
 
   
   case 1:
           // program control


         serial_program_action();
         break;

   case 2:
   
        serial_program_data();
        break;
        
   default :
   
       serial_write((byte)0);
       serial_write((byte)0);
       break;
       
 }
 
}


void serial_write( byte val ) {
  
    Serial.print(val, BYTE);
  
}
  
void serial_write( unsigned int val ) {
  
    Serial.print( val >> 8, BYTE );
    Serial.print(val, BYTE);
  
}

void serial_write( unsigned long val ) {
  
    Serial.print( val >> 24, BYTE );
    Serial.print( val >> 16, BYTE );
    Serial.print( val >> 8, BYTE );
    Serial.print(val, BYTE);
  
}

void serial_write( long val ) {

    Serial.print( val >> 24, BYTE );
    Serial.print( val >> 16, BYTE );
    Serial.print( val >> 8, BYTE );
    Serial.print(val, BYTE);
  
}
  
void serial_program_data() {

    // used for serial response
  boolean fail = false;
  int isb2 = 0;
                                                                                 Serial1.print("buffer[0] = ("); Serial1.print(input_serial_buffer[0],DEC); Serial1.println(")");
 
  switch( input_serial_buffer[0] ) {
    
    case 1: 
       
            // camera controls
       switch( input_serial_buffer[1] ) {
         
           case 1:
           
                 camera_delay = ( (unsigned int) input_serial_buffer[2] << 8 ) + input_serial_buffer[3];                                  
                 break;
                 
           case 2:
           
                 camera_exp_tm  = ( (unsigned long) input_serial_buffer[2] << 24);
                 camera_exp_tm |= ( (unsigned long) input_serial_buffer[3] << 16);
                 camera_exp_tm |= ( (unsigned long) input_serial_buffer[4] << 8);
                 camera_exp_tm |=   (unsigned long) input_serial_buffer[5];                 
                                                                                 Serial1.print("exposure = ("); Serial1.print(camera_exp_tm,DEC); Serial1.println(")");

                 break;
                 
           case 3: 
           
                 focus_tap_tm  = ( (unsigned int) input_serial_buffer[2] << 8 ) + (unsigned int) input_serial_buffer[3];
                 
                   // turn off focus tap if tap time set to zero
                 if( focus_tap_tm == 0 ) {
                   action_status &= B11111110;
                 }
                 else { 
                     // turn on focus tap setting
                   action_status |= B00000001;
                 }
                   
                 break;
                 
           case 4:
           
                 camera_max_shots  = ( (unsigned int) input_serial_buffer[2] << 8 ) + (unsigned int) input_serial_buffer[3];
                 break;

           case 5:

                 camera_pst_delay =  ( (unsigned int) input_serial_buffer[2] << 8 ) + (unsigned int) input_serial_buffer[3];
                 Serial1.print("camera post = "); Serial1.println(camera_pst_delay,DEC);
                 break;
                                 
           case 6:
           
                   // set focus w. shutter
                 if( (boolean) input_serial_buffer[2] ) { 
                   action_status |= B01000000;
                 }
                 else {
                   action_status &= B10111111;
                 }
                 
                 break;

           case 7:

                  // camera cycle repeat count
                 if( (byte) input_serial_buffer[2] > 0 ) {
                    camera_repeat_count = input_serial_buffer[2];
                    camera_repeat_status |= B10000000;
                 }
                 else {
                     camera_repeat_count = 0;
                     camera_repeat_status &= B01111111;
                 }
                   Serial1.print("camera repeat = "); Serial1.println(camera_repeat_count,DEC);
   
                 break;
                 
           case 8:
             
                 // add/set a camera repeat action
                 
                  // don't try and write to an invalid position
                if( (byte) input_serial_buffer[2] > ( CAMERA_REPEAT_ACTIONS - 1 ) ) {
                  fail = true;
                  break;
                }
                
                  // only take 1st 4 bits for action id
                camera_repeat_action[ input_serial_buffer[2] ] = (input_serial_buffer[3] & B00001111);
                
                break;
                
           case 9:

                // add/set camera repeat cycle complete action
                  // don't try and write to an invalid position
                if( (byte) input_serial_buffer[2] > ( CAMERA_REPEAT_ACTIONS - 1 ) ) {
                  fail = true;
                  break;
                }
       
                camera_repeat_complete[ input_serial_buffer[2] ] = (input_serial_buffer[3] & B00001111);
                
                break;

           case 10:

                // set motors to return back to starting point
                // on completion of repeat cycle
     
               if( (byte) input_serial_buffer[2] == 0 ) {
                 camera_repeat_status &= B10111111;
               }
                else {
                   camera_repeat_status |= B01000000;
                }
           
               break;
           case 12:

                // set motors to return back to starting point
                // on completion of repeat cycle
     
               if( (byte) input_serial_buffer[2] == 1 ) {
                 modo_sm = 1;
                 Serial1.println("estamos en modo sm");
               }
                else {
                 modo_sm = 0;
                 Serial1.println("no estamos en modo sm");
                }
           
               break;
              
           default:
           
                 fail = true;
                 break;
       } // end camera control switch
       
       
       break;


    case 2:

      // motor controls
      

          // need to assign a var for motor
       {
          // motor # is consistent byte position
          byte motor = input_serial_buffer[2];
    
          // determine which motor setting is requested
          
        switch( input_serial_buffer[1] ) {      

            case 1:
                motor_steps[motor]  = (unsigned long) input_serial_buffer[3] << 24;
                motor_steps[motor] |= (unsigned long) input_serial_buffer[4] << 16;
                motor_steps[motor] |= (unsigned long) input_serial_buffer[5] << 8;
                motor_steps[motor] |= (unsigned long) input_serial_buffer[6];
           
                //motor_steps[motor]  = ( (unsigned int) input_serial_buffer[3] << 8 ) + (unsigned int) input_serial_buffer[4];
                 Serial1.print("motor[");Serial1.print(motor,DEC);Serial1.print("] steps  "); Serial1.println(motor_steps[motor],DEC);
               break;
                
            case 2:
            
                motor_ramp_data[motor][0] = input_serial_buffer[3];
                motor_ramp_data[motor][1] = 0;
                
                break;
                
            case 3:
            
                set_motor_dir( motor, input_serial_buffer[3] );
                break;

            case 4:
            
                motor_steps_max[motor]  = (unsigned long) input_serial_buffer[3] << 24;
                motor_steps_max[motor] |= (unsigned long) input_serial_buffer[4] << 16;
                motor_steps_max[motor] |= (unsigned long) input_serial_buffer[5] << 8;
                motor_steps_max[motor] |= (unsigned long) input_serial_buffer[6];
                
                break;
                
            case 5:
                              
                motor_enable(motor, true);
                break;
                
            case 6:
            
                motor_enable(motor, false);
                break;
                
            case 7:
            
                set_motor_home(motor);
                break;

            case 8:

                 motor_backlash[motor] = input_serial_buffer[3];
                 break;
                 
//            case 3:
//            
//                set_motor_dir( motor, input_serial_buffer[3] );
//                break;

            case 9:
                if ((motor == 1)||(motor == 2)) {
                       motor_inicio_mueve[motor] = m_readAxisPosition(motor); // apuntamos la posición en la que estaba el motor antes de empezar a moverlo
                       m_startMoving(motor, input_serial_buffer[3]);
                }
                boolean mi_motor_dir;
                mi_motor_dir = (input_serial_buffer[3] != 0);
                if (motor == 0) moviendo_stepper(motor, mi_motor_dir); // llamamos a moviendo_stepper(motor,dir)
                break;
                
            case 10:
                if ((motor == 1)||(motor == 2)) {
                     m_stopMoving(motor);
                     pos_abs[motor] = pos_abs[motor] + (m_readAxisPosition(motor) - motor_inicio_mueve[motor]);
                     motor_home[motor] = motor_home[motor] + (motor_inicio_mueve[motor] - m_readAxisPosition(motor));
                }

                break;
                
                 
            default:
              
                fail = true;
                break;
                
        } // end motor control code switch statement

      } 
        
      break;  // end motor settings

    case 3:
    
        // set action data

        // don't handle invalid action positions

      if( input_serial_buffer[2] > MAX_KEY_FRAME_ACTIONS )
        break;

      switch( input_serial_buffer[1] ) {
        
        case 1:
          // camera action

          keyframes[ input_serial_buffer[2] ] = ( (unsigned long) 1 << 30);
          
          switch( input_serial_buffer[3] ) {
            
            case 1:

              // enable camera action
              keyframes[ input_serial_buffer[2] ] |= ( (unsigned long) 1 << 28 );
              keyframes[ input_serial_buffer[2] ] |= ( (unsigned long) 1 << 26 );
              
                // add interval time - you only get 16 bits!
              keyframes[ input_serial_buffer[2] ] |= (unsigned long) ( ( (unsigned int) input_serial_buffer[4] << 8 ) + (unsigned int) input_serial_buffer[5] );
              break;
            
            case 2:
            
              //disable camera action
              keyframes[ input_serial_buffer[2] ] |= ( (unsigned long) 1 << 28 );
              break;
              
            case 3:
            
              // set exp
              keyframes[ input_serial_buffer[2] ] |= ( (unsigned long) 2 << 28 );
              keyframes[ input_serial_buffer[2] ] |= (unsigned long) ( ( (unsigned int) input_serial_buffer[4] << 8 ) + (unsigned int) input_serial_buffer[5] );
              break;
              
            case 4:
            
              // exp mult
              keyframes[ input_serial_buffer[2] ] |= ( (unsigned long) 3 << 28);
              keyframes[ input_serial_buffer[2] ] |= (unsigned long) ( ( (unsigned int) input_serial_buffer[4] << 8 ) + (unsigned int) input_serial_buffer[5] );
              break;
              
            default:
            
              fail = true;
              break;
          } // end switch ( camera action type )
          
          break;
          
        case 2:
          // motor action
          isb2 = input_serial_buffer[2];
            // set action as motor control
          keyframes[ isb2 ] = ( (unsigned long) 2 << 30);
   
           // set motor control action data
    
          keyframes[ isb2 ] |= ( (unsigned long) input_serial_buffer[3] << 28 );
          keyframes[ isb2 ] |= ( (unsigned long) input_serial_buffer[5] << 26 );
          keyframes[ isb2 ] |= ( (unsigned long) input_serial_buffer[4] << 24 );
          keyframes[ isb2 ] |= ( (unsigned long) input_serial_buffer[6] << 22 );          
          keyframes[ isb2 ] |= (unsigned long) ( (unsigned int) input_serial_buffer[7] << 8 ) + (unsigned int) input_serial_buffer[8];
          Serial1.print("action motor"); Serial1.print(isb2,DEC); Serial1.println(keyframes[isb2],BIN);
          break;
          
        case 3:

          // program action
          
          keyframes[ input_serial_buffer[2] ] = ( (unsigned long) 3 << 30);
          
          switch( input_serial_buffer[3] ) {
             
             case 1:
               // stop program - nothing needed
               break;            
               
             case 2:
               // start program
               keyframes[ input_serial_buffer[2] ] |= ((unsigned long) 1 << 28);
               break;

             case 3:
                // pause program
               keyframes[ input_serial_buffer[2] ] |= ((unsigned long) 2 << 28);
               break;
               
             default:
               
               fail = true;
               break;
               
           } // end switch ( program action...
           break;

        case 4:

          // delete action
          keyframes[ input_serial_buffer[2] ] = 0;
          break;
      } // end switch( action type )
      
      break;
      
    case 4:

        // key frames    

      
          // don't handle invalid keyframe indexes
      if( input_serial_buffer[2] > MAX_KEY_FRAMES )
        break;
        
      switch( input_serial_buffer[1] ) {
        
        case 1:
        
          // camera keyframe
          
          
          keyframe_cam[ input_serial_buffer[2] ]  = ( (unsigned long) input_serial_buffer[3] << 24);
          keyframe_cam[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[4] << 16);
          keyframe_cam[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[5] << 8);
          keyframe_cam[ input_serial_buffer[2] ] |=   (unsigned long) input_serial_buffer[6];
          
            // move over 4 bits to make room for action #
          keyframe_cam[ input_serial_buffer[2] ] = keyframe_cam[ input_serial_buffer[2] ] << 4;
          
          keyframe_cam[ input_serial_buffer[2] ] |=   (unsigned long) input_serial_buffer[7];
          
          break;
          
        case 2:

          
          // motor keyframe
          
            // get steps value 
          keyframe_mot[ input_serial_buffer[2] ] =  ( (unsigned long) input_serial_buffer[4] << 24);
          keyframe_mot[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[5] << 16 );
          keyframe_mot[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[6] << 8 );
          keyframe_mot[ input_serial_buffer[2] ] |=   (unsigned long) input_serial_buffer[7];

            // move the above value over (chop off 6 high bits) to store the next six bits
            
          keyframe_mot[ input_serial_buffer[2] ]  = keyframe_mot[ input_serial_buffer[2] ] << 6;

            // get motor #
          keyframe_mot[ input_serial_buffer[2] ] |=  input_serial_buffer[3] << 4;
            // get action #
          keyframe_mot[ input_serial_buffer[2] ] |=   input_serial_buffer[8];

          break;
          
        case 3: 
        
          // time keyframe
          
          keyframe_time[ input_serial_buffer[2] ]  = ( (unsigned long) input_serial_buffer[3] << 24);
          keyframe_time[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[4] << 16);
          keyframe_time[ input_serial_buffer[2] ] |= ( (unsigned long) input_serial_buffer[5] << 8);
          keyframe_time[ input_serial_buffer[2] ] |=   (unsigned long) input_serial_buffer[6];
          
            // move over 4 bits to make room for action #
          keyframe_time[ input_serial_buffer[2] ] = keyframe_time[ input_serial_buffer[2] ] << 4;
          
          keyframe_time[ input_serial_buffer[2] ] |=   (unsigned long) input_serial_buffer[7];
          
          break;
          
        default:
      
          fail = true;
          break;
          
      } // end keyframe type switch
      
      break; // end keyframe type (4) case statement
   
   case 5:
   
     // alt in/out settings

      switch( input_serial_buffer[1] ) {
        
        case 1:
                    
          // input trigger
          
            // set as input

          alt_status = B10000000;
          alt_enable_input(true);
                    
          if( input_serial_buffer[2] == 1 ) {
              // camera trigger
    
                // enable camera trigger mode
            alt_status |= B00000010;
                // set camera trigger data
            alt_data  = (unsigned long) ( ( (unsigned int) input_serial_buffer[3] << 8 ) + ( (unsigned int) input_serial_buffer[4] ) ) << 16;
            alt_data |= (unsigned long) ( ( (unsigned int) input_serial_buffer[5] << 8 ) + ( (unsigned int) input_serial_buffer[6] ) ); 
          }
          else {
  
              // enable motor trigger mode
            alt_status |= B00000001;
            
              // build motor alt data setting, pre-delay comes first
            alt_data  = (unsigned long) ( ( (unsigned int) input_serial_buffer[5] << 8 ) + ( (unsigned int) input_serial_buffer[6] ) ) << 16;
              // motor # - 2 bits
            alt_data |= (unsigned long) input_serial_buffer[3] << 14;
              // one bit for direction
            alt_data |= (unsigned long) input_serial_buffer[4] << 13;
              // 12 bits for steps
            alt_data |= (unsigned long) ( ( (unsigned int) input_serial_buffer[7] << 8 ) + ( (unsigned int) input_serial_buffer[8] ) );
          } // end motor trigger mode
          
          break; // end input trigger case
          
       case 2:
         
         // output mode
  
            // set as output mode
            
         alt_status = B01000000;
          
           // set apropriate mode flag
         alt_status |= ( B01000000 >> input_serial_buffer[2] );
         
           // disable any trigger
         alt_enable_input( false );
         
                // set output length data
         alt_data  = (unsigned long) ( ( (unsigned int) input_serial_buffer[3] << 8 ) + ( (unsigned int) input_serial_buffer[4] ) ) << 16;
         alt_data |= (unsigned long) ( ( (unsigned int) input_serial_buffer[5] << 8 ) + ( (unsigned int) input_serial_buffer[6] ) ); 
         
         break; // end output mode case
       
       default:
       
         fail = true;
         break;
         
      } // end alt in/out switch state
      
      break;
  
  default :

      fail = true;
      break;
    
  }

  // send serial response  
 if( fail ) {
   serial_write((byte)0);
   serial_write((byte)0);
 }
 else {
   serial_write((byte)1);
   serial_write((byte)0);
 }
 
}
           
                 
  
void serial_program_action() {

  // used for serial response
  boolean fail = false;
  boolean sent = false;
                                                                                   Serial1.print("serial program action buffer[0] = ("); Serial1.print(input_serial_buffer[0],DEC); Serial1.println(")");

   switch( input_serial_buffer[0] ) {

           case 0:
       
                 break;
                 
           case 1: 
           
                   // start program
                  last_time      = millis();
                  action_status |= B00001000;
                  break;
           
           case 2: 

                   // pause program
                  action_status &= B11110111;
                  break;
                  
            case 3:
            
                   // stop/clear program
                  action_status &= B11110111;
                  run_time     = 0;
                  camera_fired = 0;
                  alt_trigger  = false;
                    // clear out motor moved data
                    
                  for( byte i = 0; i < 3; i++) {
                    motor_steps_moved[i]  = 0;
                    motor_ramp_data[0][i] = 0;
                  }
                  
                  break;

            case 4:
            
                   // camera on
                  kf_cam_disable = false;
                  action_status |= B00000010;
                  break;

            case 5:
            
                   // camera off
                  kf_cam_disable = true;
                  action_status &= B11111101;                                   
                  break;

            case 6:
      
                   // move motor now
                   
                   {
                     // figure out what direction the motor is currently set to,
                     // and how many steps to take
                    boolean      was_dir = ( motor_status >> ( 3 - input_serial_buffer[1] ) ) & B00000001;
                    /*
                    Serial1.print("isb[2] ="); Serial1.print(input_serial_buffer[2],DEC); Serial1.println(".");
                    Serial1.print("isb[3] ="); Serial1.print(input_serial_buffer[3],DEC); Serial1.println(".");
                    Serial1.print("isb[4] ="); Serial1.print(input_serial_buffer[4],DEC); Serial1.println(".");
                    Serial1.print("isb[5] ="); Serial1.print(input_serial_buffer[5],DEC); Serial1.println(".");
                    */
                 unsigned long steps   = 0;      
                 steps = ( (unsigned long) input_serial_buffer[3] << 24);
                 steps |= ( (unsigned long) input_serial_buffer[4] << 16);
                 steps |= ( (unsigned long) input_serial_buffer[5] << 8);
                 steps |=   (unsigned long) input_serial_buffer[6];                 
 
               
                                                                                   Serial1.print("steps = ("); Serial1.print(steps,DEC); Serial1.println(")");
                 
                 
                     // set mnew direction
                    set_motor_dir( input_serial_buffer[1], input_serial_buffer[2] );
                     // move
                    motor_pulse_steps_linear( input_serial_buffer[1], steps );
                     // re-set to original direction
                    set_motor_dir( input_serial_buffer[1], was_dir );
                                        
                   }
                   
                   break;

            case 7:
            
                  // send a motor home
                  
                  send_motor_home( input_serial_buffer[1] );
                  break;

           case 8:

                  // take a photo now
       
                          // if alt output should be triggered
         
                 if( alt_status & B00100000 )
                   alt_trigger_run();
         
                         // if focus pre-tap is set
         
                 if( action_status & B00000001 ) 
                   tap_focus();
                  
                 {
                   
                   unsigned long ths_tm = 0;
                 
                   ths_tm  = (unsigned long) ( ( (unsigned int) input_serial_buffer[1] << 8 ) + ( (unsigned int) input_serial_buffer[2] ) ) << 16;
                   ths_tm |= (unsigned long) ( ( (unsigned int) input_serial_buffer[3] << 8 ) + ( (unsigned int) input_serial_buffer[4] ) ); 
        
                   fire_camera(ths_tm);
                 } 
             
               break;    

           case 9:
           
               // motor kill enable/disable
               
               if( (boolean) input_serial_buffer[1] == true ) {
                 action_status |= B00010000;
                 digitalWrite(MOTOR_SLP, MOTOR_SLEEP_STATE);
               }
               else {
                 action_status &= B11101111;
                   // bring sleep pin back high in case it was previously
                   // brought low after a move - otherwise the motors
                   // wuld never run
                 digitalWrite(MOTOR_SLP, !MOTOR_SLEEP_STATE);
               }
               
               break;

           case 10:
               //motor minimum step delay
               
               motor_min_step = ( (unsigned int) input_serial_buffer[1] << 8 ) + (unsigned int) input_serial_buffer[2];
               break;

           case 11:
               //motor maximum step delay
               
               motor_max_step = ( (unsigned int) input_serial_buffer[1] << 8 ) + (unsigned int) input_serial_buffer[2];
               break;

           case 12:
               // execute a down-ramp immediately
                             
              down_ramp_trigger[input_serial_buffer[1]] = true;        
              break;
              
           case 13:
               // set exposure action mod
               
               camera_exp_mod = ( (unsigned int) input_serial_buffer[1] << 8 ) + (unsigned int) input_serial_buffer[2];
               break;
               
           case 14:
               //motor maximum step delay
               
               motor_speed = ( (unsigned int) input_serial_buffer[1] << 8 ) + (unsigned int) input_serial_buffer[2];
               switch( input_serial_buffer[2] ) {
                      //MS1 	MS2 	MS3 	Microstep Resolution
                      //Low 	Low 	Low 	Full step
                      //High 	Low 	Low 	Half step
                      //Low 	High 	Low 	Quarter step
                      //High 	High 	Low 	Eighth step
                      //High 	High 	High 	Sixteenth step
                       case 0:
                             digitalWrite(MOTOR_MS1, 1);  digitalWrite(MOTOR_MS2, 1);  digitalWrite(MOTOR_MS3, 1);
                             break;
                       case 1: 
                             digitalWrite(MOTOR_MS1, 1);  digitalWrite(MOTOR_MS2, 1);  digitalWrite(MOTOR_MS3, 0);
                              break;
                       
                       case 2: 
                           digitalWrite(MOTOR_MS1, 0);  digitalWrite(MOTOR_MS2, 1);  digitalWrite(MOTOR_MS3, 0);
                           break;
                                                                    
                         case 3: 
                           digitalWrite(MOTOR_MS1, 1);  digitalWrite(MOTOR_MS2, 0);  digitalWrite(MOTOR_MS3, 0);
                           break;
                          case 4: 
                           digitalWrite(MOTOR_MS1, 0);  digitalWrite(MOTOR_MS2, 0);  digitalWrite(MOTOR_MS3, 0);
                           break;
                    default:
                    break;// end switch for speed stepper
                  } 
                    
                    break;
                                                                                   Serial1.print("stepper speed = ("); Serial1.print(motor_speed,DEC); Serial1.println(")");
               break;
              
           case 100:

              // handling status requests

                // for motor status types, check to see
                // that the motor index does not exceed our
                // maximum, so we can safely avoid doing so
                // in our code below (don't want to try and
                // access un-allocated memory)
                
                // also, do the same for keyframe/action indeces
                
              if( input_serial_buffer[1] > 8 && input_serial_buffer[1] < 18 ) {
                               
                  if( input_serial_buffer[2] > MAX_MOTORS ) {
                    fail = true;
                    break;      
                  }            
              }
              else if( input_serial_buffer[1] > 17 && input_serial_buffer[1] < 22 ) {
                               
                  if( input_serial_buffer[2] > MAX_KEY_FRAMES ) {
                    fail = true;
                    break;      
                  }            
              }
           
              
              switch( input_serial_buffer[1] ) {

                case 0:

                  // serial api version
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( (byte) SERIAL_VERSION );
                  
                  sent = true;
                  break;
                
                case 1:
                
                  // program run status
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( (byte) ((action_status & B00001000) >> 3));
                  
                  sent = true;
                  break;
                  
                case 2:
                
                  // current run time
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write(run_time);
                  
                  sent = true;
                  break;
                  

                case 3:
                
                  // camera enabled
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( (byte) ( (action_status >> 1) & B00000001 ) );
                  
                  sent = true;
                  break;

                case 4:
                
                  // current shot count
                  
                  serial_write((byte)1);
                  serial_write((byte)2);
                  
                  serial_write(camera_fired);
                  
                  sent = true;
                  break;
                  
                case 5:
                
                  // camera interval time
                  
                  serial_write((byte)1);
                  serial_write((byte)2);
                  
                  serial_write(camera_delay);
                  
                  sent = true;
                  break;
                  
                case 6:                  
                
                  // camera exposure time
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write(camera_exp_tm);
                  
                  sent = true;
                  break;
                  
                case 7:                  
                  
                  // camera post time
                  
                  serial_write((byte)1);
                  serial_write((byte)2);
                  
                  serial_write(camera_pst_delay);
                  
                  sent = true;
                  break;
                  
                case 8:
                
                  // camera currently exposing
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( (byte) ( (action_status >> 7) & B00000001 ) );
                  
                  sent = true;
                  break;

                case 9:
                
                  // motor enabled

                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                    // get motor status for given motor
                  serial_write( (byte) ( (motor_status >> (7 - input_serial_buffer[2]) ) & B00000001 ) );
                  
                  sent = true;
                  break;
  
                case 10:
                
                  // motor dir
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                    // get motor dir for given motor
                  serial_write( (byte) ( (motor_status >> (3 - input_serial_buffer[2]) ) & B00000001 ) );
                  
                  sent = true;
                  break;

                case 11:
                
                  // motor steps moved
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( motor_steps_moved[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;

                case 12:
                
                  // motor distance from home
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( motor_home[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;


                case 13:

                  break;                  

                case 14:                
  
                  // motor max step
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( motor_steps_max[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;

                case 15:                
  
                  // motor ramp levels
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( motor_ramp_data[input_serial_buffer[2]][0] );
                  
                  sent = true;
                  break;

                case 16:                
  
                  // motor backlash
                  
                  serial_write((byte)1);
                  serial_write((byte)1);
                  
                  serial_write( motor_backlash[input_serial_buffer[2]]);
                  
                  sent = true;
                  break;

                case 17:                
  
                  // motor steps between shots
                  
                  serial_write((byte)1);
                  serial_write((byte)2);
                  
                  serial_write( motor_steps[input_serial_buffer[2]]);
                  
                  sent = true;
                  break;

                case 18:                
  
                  // camera keyframe
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( keyframe_cam[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;

                case 19:                
  
                  // time keyframe
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( keyframe_time[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;

                case 20:                
  
                  // motor keyframe
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( keyframe_mot[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;


                case 21:                
  
                  // action data
                  
                  serial_write((byte)1);
                  serial_write((byte)4);
                  
                  serial_write( keyframes[input_serial_buffer[2]] );
                  
                  sent = true;
                  break;

                case 22:                 
  
                  // posicion, devuelve 4 enteros largos indicando la posicion actual de motor 0,1,2,3
                  
                  serial_write((byte)1);
                  serial_write((byte)16);
                  serial_write( motor_home[0]);
                  serial_write(pos_abs[1]);
                  serial_write(pos_abs[2]);
                  serial_write(pos_abs[3]);
            
                  sent = true;
                  break;

                default:
                
                  fail = true;
                  break;
                  
              } // end switch for current status req type
              
              break;
    
              
           default: 
           
                  fail = true;
                  break;
         }

  // send serial response  
 if( fail == true ) {
   serial_write((byte)0);
   serial_write((byte)0);
 }
 else if( sent == false ) {
   serial_write((byte)1);
  // no data bytes 
  serial_write((byte)0);
 }

 
 return;
}



