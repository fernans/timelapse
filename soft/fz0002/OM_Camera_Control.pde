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
  Camera control functions
  ========================================
  
*/

void fire_camera(unsigned long exp_tm) {


 Serial1.print("disparo (");
 Serial1.print(camera_fired,DEC); Serial1.print(") ms = ");
 Serial1.println(exp_tm);
// Serial2.print(":O11\r");
   
    // determine if focus pin should be brought high
    // w. the shutter pin (for some nikons, etc.)
    
  if( action_status & B01000000 )
    digitalWrite(FOCUS_PIN, HIGH);
    
  digitalWrite(CAMERA_PIN, HIGH);
  m_sendCommand(":O11\r", resultado_merlin);
  
    // start timer to stop camera exposure
  MsTimer2::set(exp_tm, stop_camera);
  MsTimer2::start();

    // update camera currently enaged
    // (turn on bit)
  action_status |= B10000000;
  
  return;
}


void stop_camera() {
  
  digitalWrite(CAMERA_PIN, LOW);

    // we do this every time, because it's possible that the flag that controls whether or not to trip focus w. shutter may have been reset during our exposure,
    // and failing to do so would keep the focus pin high for a long time.
    
  digitalWrite(FOCUS_PIN, LOW);
  apagar_camara = true;
  
    // turn off timer - we do this after the digitalWrite() to minimize over-shooting in case this takes some unusually-long amount of time
    
  MsTimer2::stop();

    // are we supposed to delay before allowing
    // the motors to move?  Register a timer
    // to clear out status flags, otherwise
    // just clear them out now.
    
    // the delay is used to prevent motor movement
    // when shot timing is controlled by the camera.
    // the post-delay should be set to an amount greater
    // than the max possible camera exposure timing
    
      // update camera currently engaged
  action_status &= B01111111;

      // update camera cycle complete
  action_status |= B00000100;
   
}


void camera_clear() {
  // clears out camera engaged settings
  // so that motor control and other actions can 
  // be undertaken.  Used as a timer whenever
  // a camera post delay is set.
  
 MsTimer2::stop(); // turn off timer
 
      // update camera currently engaged
 action_status &= B01111111;
  
      // update camera cycle complete
 action_status |= B00000100;
     // if alt output should be triggered (after camera)        
 if( alt_status & B00010000 )
    alt_trigger_run();
    
    // run any camera keyframee
  camera_key();

}  

 
void tap_focus() {

    // note: the extra delay at the end
    // is required to allow the camera to recognize
    // a change in the state of the remote trigger
    // -- remember that analog circuits generally need
    // de-bouncing, and your camera de-bounces the input,
    // often seeing too-short delays between the two
    // rising states, thinking the low state was just analog
    // jitter
    
  digitalWrite(FOCUS_PIN, HIGH);

  delay(focus_tap_tm);
  
  digitalWrite(FOCUS_PIN, LOW);
 
  delay(focus_tap_tm);
  
}

void camera_enable() {
  

 if( kf_cam_disable == false )  
    action_status |= B00000010;

 MsTimer2::stop(); // as we're called by mstimer1
                   // in main loop.
}

