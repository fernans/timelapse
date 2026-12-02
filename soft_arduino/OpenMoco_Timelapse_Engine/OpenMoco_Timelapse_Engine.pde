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


#include <MsTimer2.h>

  // serial api version
  
#define SERIAL_VERSION  1

 // motors pins must be sequential in this order
 // from MOTOR0_STEP...
 
#define MOTOR0_STEP  4
#define MOTOR1_STEP  5
#define MOTOR2_STEP  6
#define MOTOR3_STEP  7

#define MOTOR0_DIR   8
#define MOTOR1_DIR   9
#define MOTOR2_DIR   10
#define MOTOR3_DIR   11

  // pin to tell the motor drivers to go to sleep
#define MOTOR_SLP    12

  // shutter and focus connections
#define CAMERA_PIN  14
#define FOCUS_PIN   15

  // alternate input/output pin
  // we want this on analog 5 (Atmega368p PCINT13) 
  // aka 'digital 19' in arduino land
  // if you change this, make sure you do not
  // conflict with the software serial, and change
  // the interrupt definition in alt_control
  // if you assign it to something other than PCMSK1
  // you'll need to also edit NewSoftSerial.c as
  // they assigned every PCINTx_vect signal
  
#define ALT_PIN  19

  // whether motor sleep pin state is low or
  // high to put drivers to sleep
#define MOTOR_SLEEP_STATE LOW

  // maximum command data length
#define SER_COM_BUFFER_LEN 9


  // maximum number of keyframes for each type
#define MAX_KEY_FRAMES 16

  // maximum number of available actions
#define MAX_KEY_FRAME_ACTIONS 16

 // max # of motor axes
 
#define MAX_MOTORS  4

 // how many mS to wait after moving the motors
 // before it's safe to fire the camera -- avoid
 // variations by not firing right when a motor
 // comes to a halt
 
#define CAMERA_SAFE_WAIT 100

  // how many actions do we allow for camera repeat?
#define CAMERA_REPEAT_ACTIONS 4
  
  // how many ms to wait for a serial command to complete?
#define SERIAL_TIMEOUT 15000

 // necessary control variables
 
unsigned int  camera_delay     = 1;
unsigned int  camera_pst_delay = 0;
unsigned long camera_tm        = 0; 
unsigned long camera_exp_tm    = 0;
unsigned int  camera_fired     = 0;
unsigned int  focus_tap_tm     = 0;
unsigned int  camera_max_shots = 0;
unsigned int  camera_exp_mod   = 1;

 /* time keyframe triggers */
 
unsigned long keyframe_time[16] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

 /* camera keyframe triggers: */
 
unsigned long keyframe_cam[16]  = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

 /* motor keyframe triggers: */
 
unsigned long keyframe_mot[16]  = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

 /* actual keyframe actions */
 
unsigned long keyframes[16]     = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

 // motor step information
 // 
 // steps to take per move between shots
 // 
 
 // distance traveled : 1 step = (1 output rotation) / ( motor steps * micro step rate * gear ratio )
 
unsigned int motor_steps[4]        = {0,0,0,0};

 // total steps moved during program
unsigned long motor_steps_moved[4] = {0,0,0,0};

 // max steps to move during program
 
unsigned long motor_steps_max[4]   = {0,0,0,0};

 // our linear motor ramp settings - controls adding
 // ramps to motor movement. ramps define a linear
 // curve to the number of steps taken between shots -
 // starting at zero, peaking at the motor_steps[] value,
 // and ramping back to zero. you are gauranteed to have
 // at least the defined number of steps in each direction
 // if the motor_steps_max[x] / motor_steps[x] > ramp count.
 //
 // this results in a smooth ramping up to full movement
 // speed in the output video from a fully-stop motion.
 // 
 // if you do not specify a maximum number of steps
 // for a given motor, the ramp will only be applied
 // to the start motion.  you can use an action to trigger
 // a downramp later
 //
 // a ramp division value is the number of equal divisions
 // forming the curve - more divisions and it will take longer
 // to reach full speed. a value of 1 disables this effect, 0
 // should not be used.
 //
 // first dimension is motor #, second is
 // { ramp step divisions, ramp divisions completed }
 
byte motor_ramp_data[4][2] = { {1,0}, {1,0}, {1,0}, {1,0} };

boolean down_ramp_trigger[4] = {false, false, false, false};

 // steps to get to motor home (negative if left of home, positive if right
 // of home)
 
long motor_home[4] = {0,0,0,0};


 //backlash settings for each motor
byte motor_backlash[4] = {0,0,0,0};

 // minimum uSeconds between motor steps
 
unsigned int motor_min_step = 400;
unsigned int motor_max_step = 1500;


 /* 
 
   camera cycle repeat settings.
   
 B0 = repeat enabled
 B1 = return home after repeat
 ...
 
 */
 
byte camera_repeat_status = 0;
 
 // how many shots to repeat
byte camera_repeat_count  = 0;
byte camera_repeat_done   = 0;

 // camera repeat action - up to four
 // actions to perform when repeating 
 // camera exposures during a shot cycle
 
byte camera_repeat_action[4]    = {0,0,0,0};

  // distance to starting point for each
  // motor that moves during repeat cycle
  
signed long  camera_repeat_home[4]      = {0,0,0,0};

  // up to two actions can be run when the cycle complete
  
byte camera_repeat_complete[4]  = {0,0,0,0};

 // program timer counters

unsigned long run_time    = 0;
unsigned long last_time   = 0;
unsigned long serial_time = 0;

 /* Action status flags:
 
    B0 = camera engaged
    B1 = focus high w/ shutter enabled
    B2 = camera repeat cycle in-progress
    B3 = motor kill enabled
    B4 = program running
    B5 = shot cycle complete
    B6 = camera enabled
    B7 = focus pre-tap enabled
    
 */


byte action_status = B0;

  // temp - did camera really fire?
  // or, is it a repeat cycle?
boolean camera_real_fire = true;

 /* Motor status flags:
 
    B0 = motor 0 enabled
    B1 = motor 1 enabled
    B2 = motor 2 enabled
    B3 = motor 3 enabled
    B4 = motor 0 dir
    B5 = motor 1 dir
    B6 = motor 2 dir
    B7 = motor 3 dir
 */   
    
byte motor_status  = B0;

 /* Special motor status flags
 
  B0 = motor 0 switched directions [backlash]
  B1 = motor 1 ""
  B2 = motor 2 ""
  B3 = motor 3 ""
  B4 = motor 0 down-ramp triggered
  B5 = motor 1 ""
  B6 = motor 2 ""
  B7 = motor 3 ""
  
 */

byte motor_special = B0;

  /* Alt Input/Output flags
  
    
    B0 = ALT set as input
    B1 = ALT set as output
    B2 = ALT before camera (out)
    B3 = ALT after camera (out)
    B4 = ALT before motors (out)
    B5 = ALT after motors (out)
    B6 = ALT trigger camera (in)
    B7 = ALT trigger motor  (in)
    
   */
   
byte alt_status    = 0;

 /* Alt input/output data

  ------- output settings ----

  B0-15 = pre_delay, mS (0-65535)
  B16-31 = time, mS (0-65535)
  
  ------- input triggers ----- 
  run motor:
  
   B0-15 = pre-delay, mS (0-65535)
   B16-17  = motor #
   B18    = direction
   B19-31 = steps (0-8191)
   
  run camera:
  
   B0-15  = pre-delay, mS (0-65535)
   B16-31 = time, mS (0-65535)
   
 */
 
unsigned long alt_data = 0;

  // alt input triggered on us
  
boolean alt_trigger    = false;

  // last alt state...
  
boolean alt_pin_state  = LOW;

  // if camera was disabled by keyframe
  
boolean kf_cam_disable = false;

  // data read from software serial
  
byte input_serial_buffer[SER_COM_BUFFER_LEN];





/* 

 =========================================
 Setup and loop functions
 =========================================
 
*/


void setup() {
 
  // setup motor pins
 pinMode(MOTOR0_STEP, OUTPUT);
 pinMode(MOTOR0_DIR, OUTPUT);
 pinMode(MOTOR1_STEP, OUTPUT);
 pinMode(MOTOR1_DIR, OUTPUT);
 pinMode(MOTOR2_STEP, OUTPUT);
 pinMode(MOTOR2_DIR, OUTPUT);
 pinMode(MOTOR3_STEP, OUTPUT);
 pinMode(MOTOR3_DIR, OUTPUT);

 pinMode(MOTOR_SLP, OUTPUT);

 digitalWrite(MOTOR_SLP, !MOTOR_SLEEP_STATE);
 
  // setup camera pins
 pinMode(CAMERA_PIN, OUTPUT); 
 pinMode(FOCUS_PIN, OUTPUT); 
 
  // setup serial connection
  
 Serial.begin(19200);


}





void loop() {


   // alas, we use our own loop, so we
   // can control back to top
   
 while(1) {

   // check to see if we have any commands waiting
   // from the serial interface
   
   byte ser_com = serial_got_command();
   
   if( ser_com ) {
     // we have a command, execute it.
     serial_execute_command( ser_com );
   } 


   
      // if our program is currently running...
      
   if( action_status & B00001000 ) {

            // update run timer
  
   run_time += millis() - last_time;
   last_time = millis();
   
    // TODO: Optimize this so that this function
    // isn't called every loop...
  
    // run time keyframe
  
   time_key();

       // did the alternate input trigger?
       
    if( alt_trigger == true ) {
        // don't keep triggering!
      alt_trigger = false;
        // run whatever we're supposed to trigger
      alt_trigger_run();
    }
      
       // if enough time has passed to fire the camera, and the camera
       // isn't currently exposing... (Deal with exposure time longer than
       // delay time -- just in case someone does that...)
       //
       // Also make sure that we have already cleared our shot cycle completed
       // flag - so that we don't accidentally start another shot when we hit this
       // step imediately after our interrupt to close the shutter has occured. 
       // The check on bit 5 of the action_status flags prevents the unintentional
       // skipping of a motor step due to timing issues.
       
     if( ( action_status & B00000010 ) && ( millis() - camera_tm ) >= ( camera_delay * 1000 )  && ! ( action_status & B10000100 ) && ! ( camera_max_shots > 0  && camera_fired >= camera_max_shots )    ) {

         // if alt output should be triggered
         
       if( alt_status & B00100000 )
         alt_trigger_run();
         
         // if focus pre-tap is set
         
       if( action_status & B00000001 ) 
          tap_focus();
       
       fire_camera(camera_exp_tm);

       camera_real_fire = true;
       
          // reset timer       
       camera_tm = millis();
       
          // increase shot counter
       camera_fired++;
              
     } // end if <camera should fire>
          
       // if a camera shot cycle just completed
       
     if( action_status & B00000100 ) {

           // if repeat camera cycle is enabled
        if( camera_repeat_status & B10000000  && camera_real_fire == true ) {
          
            // if we're currently in a cycle
          if( action_status & B00100000 ) {


              // if we've already shot every shot in the cycle
            if( camera_repeat_done >= ( camera_repeat_count - 1 ) ) {


                // if we're to return to out starting position,
                // send all motors to their positions before
                // the repeat cycle began
                
              if( camera_repeat_status & B01000000 ) {
                for(byte i = 0; i <= MAX_MOTORS; i++) {
                  send_motor_home(i);
                }
              }

 
                // run any actions set for repeat cycle completion
              run_complete_actions();
              
                // clear out repeat cycle flags
              camera_repeat_done = 0;
              action_status &= B11011111;
              camera_real_fire = false;
              
            } // end if repeat cycle count met
            else { 
              // have not yet completed a full repeat cycle

                 // realize a blocking delay sucks, will
                 // resolve later
              if( camera_pst_delay > 0 )
                delay(camera_pst_delay);
              
              run_repeat_actions();
              fire_camera(camera_exp_tm);

              camera_repeat_done++;                          
              
                // return to top of loop
              continue;
            }              
              
          } // end if currently engaged in a camera repeat 
            // cycle
          else {

              // this is our first shot in a repeat cycle

               // realize a blocking delay sucks, will
               // resolve later
            if( camera_pst_delay > 0 )
              delay(camera_pst_delay);
              
              // set status to currently engaged in cycle
            action_status |= B00100000;
            
              // run defined actions and fire camera
            run_repeat_actions();
            fire_camera(camera_exp_tm);

            camera_repeat_done++;
              
              // return to top of loop
            continue;            
            
          }
        } // end if camera repeat cycle engaged
        
             // if alt output should be triggered (after camera -
             // we call it here because we know a camera cycle
             // just completed. we also wait until our camera
             // repeat cycle has completed, if one was defined
             
        if( alt_status & B00010000 )
          alt_trigger_run();

           // clear shot cycle completed flag
        action_status &= B11111011;
       
            // run any camera keyframee
        camera_key();

        if( camera_pst_delay > 0 ) {
            // TODO: replace with a status variable/timer
          delay(camera_pst_delay);
          
        }
     

         // if alt output should be triggered (before motors)
       if( alt_status & B00001000 )
         alt_trigger_run();
            
         // run motors, if needed
       move_motors();
         
        // disable camera long enough to let last moved motor settle
       action_status &= B11111101;
       MsTimer2::set( CAMERA_SAFE_WAIT, camera_enable );
       MsTimer2::start();
       
         // if alt output should be triggered (after motors)
       if( alt_status & B00000100 )
         alt_trigger_run();

        // run motor keyframes
       motor_key();       
     }
     

   } // end if currently running

 }
 
}






