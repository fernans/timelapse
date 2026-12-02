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


void camera_key() {
    // we execute all keyframes that are active at the current shot

 for( int i = 0; i < MAX_KEY_FRAMES; i++ ) {
   
   if( keyframe_cam[i] > 0 ) {
   Serial1.print("***************entro en camera_key("); Serial1.print(i,DEC) ; Serial1.println(")");    
     
     // 32 bits
     // 
     // 28 bits = shot count (lots!)
     // 4  bits = keyframe action #
     if( camera_fired >= (unsigned long) (keyframe_cam[i] >> 4) ) {
         Serial1.println("suficientes disparos para activar este keyframe, voy a ejecutarlo....");
         // enough shots have fired to activate this keyframe

         // execute keyframe action #

       run_keyframe( (byte) ( keyframe_cam[i] & B00001111 ) );
       keyframe_cam[i] = 0;
              
     }
   } 
 }
  
}


void time_key() {

    // we execute all keyframes that are active at the current time point

  
 for( int i = 0; i < MAX_KEY_FRAMES; i++ ) {
   
   if( keyframe_time[i] > 0 ) {
     
     // 32 bits
     // 
     // 28 bits = time (a whole lot of it)
     // 4  bits = keyframe action #
          
          
     if( run_time >= (unsigned long) (keyframe_time[i] >> 4) ) {

         // enough time has passed to activate this keyframe

         // execute keyframe action #
         
       run_keyframe( (byte) ( keyframe_time[i] & B00001111 ) );
       
       keyframe_time[i] = 0;
       
     }
   } 
 }
 
}
  


void motor_key() {


 
    // we execute all keyframes that are active at the current shot
    
 for( int i = 0; i < MAX_KEY_FRAMES; i++ ) {
   
   if( keyframe_mot[i] > 0 ) {
   Serial1.print("********************motor_key("); Serial1.print(i,DEC) ; Serial1.println(")");    
     // 32 bits
     // 
     // 26 bits = total # of steps taken (0-67108864)
     // 2  bits = motor #
     // 4  bits = keyframe action #
     
       // get motor #
     byte motor = (keyframe_mot[i] >> 4) & B00000011;

     if( motor_steps_moved[ motor ] >= (unsigned long) (keyframe_mot[i] >> 6) ) {
                
         // enough steps have been taken for this motor to activate this keyframe
         // execute keyframe action #
         
       run_keyframe( (byte) ( keyframe_mot[i] & B00001111 ) );
         // clear out action
       keyframe_mot[i] = 0;
      
     }
   } 
 }
 
}


void run_repeat_actions() {

 boolean was_dir[4] = {0,0,0,0};

  // record previous direction,
  // in case of direction changes during actions
 for( byte i = 0; i <= 3; i++) {  
   was_dir[i] = ( motor_status >> ( 3 - i ) ) & B00000001;
 }
 
  for( byte i = 0; i <= 3; i++ ) {
    if( camera_repeat_action[i] > 0 )
      run_keyframe( camera_repeat_action[i] );
  }

  // return motor back to its previous direction
 for( byte i = 0; i <= 3; i++) {  
   set_motor_dir(i, was_dir[i]);
 }
 
}

void run_complete_actions() {

    // note: complete actions CAN change motor direction
    // and have these changes stick.
    
  for( byte i = 0; i <= 3; i++ ) {
    if( camera_repeat_complete[i] > 0 )
      run_keyframe( camera_repeat_complete[i] );
  }

}


void run_keyframe( byte key_id ) {

/*

 Possible keyframe actions (long/32 bits)
 
 command type : bits 0-1
 sub-command  : bits 2-3 (or motor # for motor controls)
 data         : bits 4-31  
 
 Note: 0 is invalid as keyframe action data (no action)

 
 camera 0-1 == 1
        en/dis/int 2-3 == 1
           disable     4 == 0
           enable      4 == 1
           
           interval      16-31 ( 0-65,536)
           
          
        exposure  2-3 == 2
          value             16-31 (0-65,536)
        
        exp mult  2-3 = 3
          value            16-31 (0-65,536)
          
 motor 0-1 == 2
       Motor #  2-3 == 0-3
       dir      4-5 == 0-3
       en/dis   6-7   == 0-3

       chg move     7-8   == 1
         steps         16-31 (0-65,536)
       
       down ramp    7-8   == 2
       
       move         7-8   == 3
         steps         16-31 (0-65,536)
                       
           
 program 0-1 == 3
  
        stop program  2-3 == 0
        start program 2-3 == 1
        pause program 2-3 == 2

 
*/

    // do nothing for actions we can't have  
  if( key_id > MAX_KEY_FRAME_ACTIONS )
    return;
    
    // don't do anything if the action
    // is empty
  if( keyframes[key_id] == 0 )
    return;
    
  
    // get command type (first two bits)
  byte com     = keyframes[key_id] >> 30;

  
  if( com == 1 ) {
      // camera controls


     byte cm_typ = (byte) ( keyframes[key_id] >> 28 ) & B00000011;
     
     if( cm_typ == 1 ) {
        // enable/disable
      
      if( ( keyframes[key_id] >> 26 ) & B00000001 ) {
          // enable camera
        kf_cam_disable = false;
        action_status |= B00000010;
  
          // if an interval value was set > 0...
          // grab last 16 bits
        if( ( (unsigned int) keyframes[key_id] ) > 0 )
           camera_delay =  (unsigned int) keyframes[key_id];
           
      }
      else {
          // disable camera

        kf_cam_disable = true;        
        action_status &= B11111101;
      }
     } // end if camera en/dis/int action
     else if( cm_typ == 2 ) {
          // set exposure time
       camera_exp_tm  = (unsigned int) keyframes[key_id];        
     }
     else if( cm_typ == 3 ) {
          // exposure multiply
       camera_exp_tm = camera_exp_tm * (float) ( (unsigned int) keyframes[key_id] ) / camera_exp_mod;
     }        
      
  } // end if( com == 1...
  else if( com == 2 ) {

      // motor control action
      
      // extract motor # and direction
    byte motor  = (keyframes[key_id] >> 28) & B00000011;
    byte dir    = (keyframes[key_id] >> 26) & B00000011;
    byte en     = (keyframes[key_id] >> 24) & B00000011;
    byte cm_typ = (keyframes[key_id] >> 22) & B00000011;
    Serial1.print("motor = "); Serial1.print(motor,DEC); Serial1.print(" dir = "); Serial1.print(dir,DEC);
    Serial1.print(" enable = "); Serial1.print(en,DEC); Serial1.print(" cm_type = "); Serial1.println (dir,DEC);
    boolean was_dir = ( motor_status >> ( 3 - motor ) ) & B00000001;

      // set direction (if requested)
    if ( dir == 0 || dir == 1 ) { 
      set_motor_dir( motor, dir );
    }
    else if( dir == 2 ) {
       // invert direction
      set_motor_dir( motor, !was_dir );
    }

      // set motor enable state (if requested)
    if( en == 1 || en == 0 ) {
      motor_enable( motor, en );
    }
    else if( en == 2 ) {
        // invert enable parameter
      boolean motor_en = ( motor_status >> ( 7 - motor ) ) & B00000001;
      motor_enable( motor, ! motor_en );
    }
    
    
    if( cm_typ == 1 ) {
      
        // change steps per move
      motor_steps[motor] = (unsigned int) keyframes[key_id];
      
      
    }
    else if( cm_typ == 2 ) {
      
        // trigger motor down ramp      
        down_ramp_trigger[motor] = true;        
        
    }
    else if( cm_typ == 3 ) {
      
      // move now
      motor_pulse_steps_linear(motor, (unsigned int) keyframes[key_id]);
        // return back to original motor position
        // allowing for reverse moves without disrupting
        // normal moves (e.g. in camera repeat cycles)
      set_motor_dir( motor, was_dir );
    }
    
  }
  else if( com == 3 ) {
    // program controls

      // start or pause current program
   if( ( (keyframes[key_id] >> 28) & B00000011 ) == 1 ) {
     
     last_time = millis();
       // start program
     action_status |= B00001000;
   }
   else if( ( (keyframes[key_id] >> 28) & B00000011 ) == 2 ) { 
       // pause program
       
     action_status &= B11110111;
   }
   else if( ( (keyframes[key_id] >> 28) & B00000011 ) == 0 ) { 
       // stop/clear program
       
     action_status &= B11110111;
     run_time     = 0;
     camera_fired = 0;
     alt_trigger  = false;
     
       // clear out motor moved data                    
     for( byte i = 0; i < 3; i++) {
       motor_steps_moved[i]  = 0;
       motor_ramp_data[i][1] = 0;
       camera_repeat_home[i] = 0;
     } 

   }// end else if... (stop program)
    
  } // end else if... (program controls
  
    
}



