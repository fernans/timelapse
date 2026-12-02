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
 Motor control functions
 =========================================
 
*/

void set_motor_dir( byte motor, boolean dir ) {

  byte dir_pin = MOTOR0_DIR + motor ; 
  //Serial1.print("             m "); Serial1.print(motor,DEC);
  //Serial1.print("pin "); Serial1.println(dir_pin,DEC);
  

 digitalWrite( dir_pin, dir);
 
   // set backlash compensation trigger flag
   // for the given motor if it just changed directions
 if( ( ( motor_status >> ( 3 - motor ) ) & B00000001 ) != dir )
   motor_special |= (B10000000 >> motor);

  // set direction flag to new value
  
 if( ! dir ) {
   motor_status &= (B11111111 ^ (B00001000 >> motor));
 }
 else {
   motor_status |= (B00001000 >> motor);
 }
 
 
}


void move_motors() {
Serial1.println("entro en move_motors");
  if( motor_status & B01000000 ) 
   motor_pulse_steps_linear(1, motor_get_steps(1) );
  //Serial1.println("motor 1 movido");
 if( motor_status & B00100000 )
   motor_pulse_steps_linear(2, motor_get_steps(2) );
  //Serial1.println("motor 2 movido");
 // fin modificaciÃ³n
 
 
 if( motor_status & B10000000 ) 
   motor_pulse_steps_linear(0, motor_get_steps(0) );
   

 if( motor_status & B00010000 )
   motor_pulse_steps_linear(3, motor_get_steps(3) );
 
  Serial1.println("salgo de move_motors");
 return;
}



void motor_pulse_steps_linear( byte motor, unsigned long steps ) {
    
    // moving individual motors with a linear speed ramp
    // this speed ramp is used only to optimize torque,
    // minimize motor noise, missed steps, and prevent
    // excessive motion causes by a motor started and
    // stopped at full-speed.

  // se mira en que direcciÃ³n va 
  byte direccion;
  if( motor_status & (B00001000 >> motor) ) {
        direccion = 1;}
      else { 
        direccion = 0;};  
        
//Serial1.print("motor "); Serial1.print(motor,DEC);
//Serial1.print("  dir "); Serial1.print(direccion,DEC);
//Serial1.print("  pasos "); Serial1.println(steps,DEC);

  if( steps == 0 )
    return;

  byte backlash_val           = 0;

    // bring sleep pin to non-sleeping state if
    // motor kill enabled
  

  if( action_status & B00010000 )  
    digitalWrite(MOTOR_SLP, !MOTOR_SLEEP_STATE);
  
    // determine if we need to employ any backlash
    // compensation
    
  if( motor_special & ( B10000000 >> motor ) ) {
    backlash_val = motor_backlash[motor]; 
      // we only use backlash comp when changing directions,
      // and only once per change, so disable it until the
      // next change
    motor_special &= ( B11111111 ^ ( B10000000 >> motor ) );
  }
  
    // apply backlash value
  steps += backlash_val;

  byte motor_pin          = MOTOR0_STEP + motor;
  
    // shelf where motor speed ramp starts and stops
  unsigned long shelf_lo   = steps / 3;
  unsigned long shelf_hi   = shelf_lo * 2;
  
    // we can't have our ramp rate be zero, which it would be
    // if shelf_lo were >= the difference between min and max
    // ramp rate.  This happens when large moves (thousand+ steps)
    // try to use 1/3rd shelf up and down. So, reduce shelf
    // by ten percent until we get a reasonable range...
    
  while( shelf_lo >= ( motor_max_step - motor_min_step ) ) {
    shelf_lo = shelf_lo - ( (unsigned long) ( (float) shelf_lo * (float) 0.1 ) );
    shelf_hi = steps - shelf_lo;
  }
  
  unsigned long delay_increment = ( motor_max_step - motor_min_step ) / shelf_lo;
  unsigned long delay           = 0;
  
  
   // modificaciÃ³n :  si es el motor 1 Ã³ 2 se envÃ­a al merlin
  if (( motor == 1) || (motor == 2)) {
     if( direccion == 0 ){
        pos_abs[motor] += (long) steps;
           }
     else {
        pos_abs[motor] -= (long) steps;
       }
       
     long envio = pos_abs[motor];

     Serial1.print("M " );
     Serial1.print( motor,DEC );
     Serial1.print( " va a pos " );
     Serial1.print( anterior[motor]);
     Serial1.print("-");
     Serial1.print(envio); Serial1.print(" = ");
     Serial1.println((anterior[motor])-envio);
     anterior[motor] = envio;
     m_driveToPosition(motor,pos_abs[motor]);  
    }
    else {
       digitalWrite(motor_pin,HIGH);
    
        for( unsigned long i = 0; i < steps ; i++ ) {
      
          digitalWrite(motor_pin, HIGH);
          
          if( i < shelf_lo ) {
            
              // we're ramping up to speed 
            delay = ( delay_increment * ( shelf_lo - i ) ) + motor_min_step;
          }
          else if( i > shelf_hi ) {
              // we're ramping down from speed      
            delay = ( delay_increment * ( i - shelf_hi ) ) + motor_min_step;
          }
          else {
              // wer're moving at maximum speed
            delay = motor_min_step;
          }
      
          digitalWrite(motor_pin, LOW);
          delayMicroseconds(delay);
          
        } // end for loop
        
    } // end else (motor == 0) or (motor == 3)    

    // update number of steps moved
    // make sure to remove the ghost steps 
    // we used for backlash compensation
    //
    // we don't count steps taken during repeat cycles
    
  if( ! (action_status & B00100000) )
    motor_steps_moved[motor] += (unsigned long) ( steps - backlash_val );
  
    // update relationship to home --
    // if going in positive direction, increase distance
    // - otherwise decrease distance
    
  if( motor_status & (B00001000 >> motor) ) {
   motor_home[motor] += (long) steps;
     // if we're in a camera repeat cycle, record
     // distance from start position of cycle
   if( action_status & B00100000 )
     camera_repeat_home[motor] += (long) steps;
  }
  else {
   motor_home[motor] -= (long) steps;

   if( action_status & B00100000 )
     camera_repeat_home[motor] -= (long) steps;
  }

    // set sleep pin, if motor kill on
  if( action_status & B00010000 )  
    digitalWrite(MOTOR_SLP, MOTOR_SLEEP_STATE);
  //Serial1.println("salgo de motor_pulse_linear_steps");
  return;
}

      
      


unsigned long motor_get_steps( byte motor ) {

    // determine how many steps to take in the current
    // move - linear ramping up / down


    // don't exceed total requested steps taken
    
  if( motor_steps_max[motor] > 0 && motor_steps_moved[motor] >= motor_steps_max[motor] )
    return(0);
    
   
  unsigned int steps = motor_steps[ motor ];
  byte ramp          = motor_ramp_data[motor][0];
  byte ramp_cur      = motor_ramp_data[motor][1];
  unsigned long max_steps     = motor_steps_max[motor];
  unsigned long steps_moved   = motor_steps_moved[motor];


    // no ramping? short-circuit!
  if( ramp <= 1 )
    return(steps);
        
    // determine how many steps would be
    // moved in a downwards ramp to determine
    // at which point we start ramping down
    // to satisfy a proper linear down ramp 
    // given a maximum number of steps defined
    
  if( max_steps > 0 || down_ramp_trigger[motor] == true ) {

    unsigned long total_down_steps = 0;

    for ( byte i = 1; i <= ramp; i++ )
      total_down_steps += (int) ( ( (float) steps / (float) ramp ) * (float) i );
    
      // ok, so we have to determine if we've created a
      // situation where we start our downward slope too 
      // early or too late.  Just determining total steps on
      // the downslope and subtracting that from max steps
      // can result in a slope starting too late when the 
      // steps taken in between up and down slope can 
      // eat up too much of the max steps, resorting in
      // a shortened slope down.
      //
      // We consider two rules critical:
      // 1) We must do our best to fulfill the entire downslope
      // 2) We must not exceed the max_steps parameter
      // 
      // This means we will err in favor of not quite making
      // max_steps steps, to assure that we have a proper slope
      // downwards, even when our non-sloped step count and slope
      // rate cause odd combinations
    
        // subtract up and down steps, get remainder of steps
        // to be taken at peak step count
        // and figure out how many full cycles we can move
    float move_cnt  = (float) ( max_steps - (total_down_steps * 2) ) / (float) steps;

      // we would have to make a partial step to achieve our proper
      // down slope.  Pull back steps before the partial step point
      // to assure a proper down slope, and not screw things up
      // -- of course, we may not go the entire distance, but for
      // most combinations it should be minimal
    
    if( move_cnt > (int) move_cnt )
      total_down_steps += ( steps * (move_cnt - (int) move_cnt) );
      
    
      // ok, go ahead and get our point where we must start
      // the down ramp
    total_down_steps = (max_steps - total_down_steps);     
      
      
      // if we've moved far enough to be in a downward ramp
      // OR a downward ramp has been triggered...
    if( steps_moved >= total_down_steps || down_ramp_trigger[motor] == true ) {

      
      // reset ramp counter if we've already completed our ramp
      // up and now have moved far enough to qualify to ramp down
      
      if( ramp_cur > ramp ) {
        motor_ramp_data[motor][1] = 0;
        ramp_cur                  = 0;
      }
        
      
        // ramping down! - decrease the steps taken each
        // time
        
      steps = (int) ( (float) ( (float) steps / (float) ramp ) * (float) ( ramp - ramp_cur ) );
      motor_ramp_data[motor][1]++;

      if( motor_ramp_data[motor][1] > ramp && down_ramp_trigger[motor] == true ) {
          // if we triggered a down ramp, and we've achieved our ramp steps
          // don't let the motor continue moving
                  
        down_ramp_trigger[motor] = false;
        motor_ramp_data[motor][1] = 0;
          // disable motor
        motor_enable( motor, 0 );
      }      
      else if( motor_ramp_data[motor][1] > ramp && (steps_moved + steps) < max_steps) {
        // this is where we might lose those steps from above...
        // sometimes we'll have a few steps left on our downward
        // linear ramp
              motor_steps_moved[motor] += max_steps - (steps_moved + steps);
      }
        
              
      return(steps); // go ahead and return step count
    } // end if steps_moved...
    
  } // end if max_steps...
  
  

    // linear ramping _up_ of motor step count  
    // only perform if we have a ramp amount, and we still
    // have ramp steps to take
  
  if( ramp > 1 && ramp_cur <= ramp ) {
    steps = (unsigned int) ( ( (float) steps / (float) ramp ) * (float) ramp_cur);
    motor_ramp_data[motor][1]++;
  }


  return(steps);
}



void motor_enable( byte motor, boolean enable ) {

 if( enable ) {
     // set enable bit flag to true for motor
   motor_status |= (B10000000 >> motor);
   
     // in case motor_enable is called when a motor is
     // already in an up/down ramp, re-set ramp counter.
     
   down_ramp_trigger[motor]  = false;
   motor_ramp_data[motor][1] = 0;

 }
 else {     

     // set enable bit flag for given motor to disabled
   motor_status &= ( B11111111 ^ (B10000000 >> motor) );
 }
    
return;
}


void send_motor_home(byte motor) {
 
 signed long * home_pos;
 
   // if home is called during a camera
   // repeat cycle, the motor goes to its
   // position at the start of the cycle,
   // not its normal home position
   
 if( action_status & B00100000 ) {
   home_pos = &camera_repeat_home[motor];
 }
 else {
   home_pos = &motor_home[motor];
 }
 
   
 if( *home_pos == 0 )
  return;
 
 boolean was_dir = ( motor_status >> ( 3 - motor ) ) & B00000001;
 
   // we have to move in a direction opposite
   // that of which we have gone away from home
   // (i.e. undo our steps)
   
 if( *home_pos < 0 ) {
   set_motor_dir(motor, 1);
 }
 else {
   set_motor_dir(motor, 0);
 }
 
 motor_pulse_steps_linear( motor, (unsigned long) abs(*home_pos) );

  // set motor back to whatever direction it was going
 set_motor_dir( motor, was_dir );
 
  // reset relationship to home
 *home_pos = 0;
 
 return;
}


void set_motor_home( byte motor ) {
  
  motor_home[motor] = 0;
}


void moviendo_stepper( byte motor, boolean dir ) {
    
    // moving individual motors with a linear speed ramp this speed ramp is used only to optimize torque,
    // minimize motor noise, missed steps, and prevent excessive motion causes by a motor started and stopped at full-speed.
  boolean enviado_recibido = false;  // para controlar si se ha enviado o no el ok desde el openmoco al ordenador 
  // se mira en que direcciÃ³n va 
  byte direccion;
  boolean was_dir = ( motor_status >> ( 3 - motor ) ) & B00000001; //guardamos la dirección en la que iba, no sé para que, pero la guardamos
  set_motor_dir( motor, dir );  // ajustamos la dirección a la deseada
  
        

  // despertamos el motor si es que estaba dormido 
  if( action_status & B00010000 )  
    digitalWrite(MOTOR_SLP, !MOTOR_SLEEP_STATE);
  
  
    // determine if we need to employ any backlash
    // compensation
  byte backslash_val           = 0;
  if( motor_special & ( B10000000 >> motor ) ) {
    backslash_val = motor_backlash[motor]; 
      // we only use backlash comp when changing directions,
      // and only once per change, so disable it until the
      // next change
    motor_special &= ( B11111111 ^ ( B10000000 >> motor ) );
  }
  
    // apply backlash value
  // steps += backlash_val;  nosotros no sumamos steps + backslash porque no sabemos cuantos steps van a ser

  byte motor_pin = MOTOR0_STEP + motor;  // esto habrá que revisarlo cuando exista motor focus, para el motor 0 funciona ok
  unsigned long steps = 10000;
    // shelf where motor speed ramp starts and stops
  unsigned long shelf_lo   = steps / 3;
  unsigned long shelf_hi   = shelf_lo * 2;
  
    // we can't have our ramp rate be zero, which it would be if shelf_lo were >= the difference between min and max
    // ramp rate.  This happens when large moves (thousand+ steps) try to use 1/3rd shelf up and down. So, reduce shelf
    // by ten percent until we get a reasonable range...
    
  while( shelf_lo >= ( motor_max_step - motor_min_step ) ) {
    shelf_lo = shelf_lo - ( (unsigned long) ( (float) shelf_lo * (float) 0.1 ) );
    shelf_hi = steps - shelf_lo;
  }
  
  unsigned long delay_increment = ( motor_max_step - motor_min_step ) / shelf_lo;
  unsigned long delay           = 0;
  
  // aquí tiene que empezar el bucle, se sale de él cuando se reciba un nuevo comando
  unsigned long indice = 0; 
  boolean salir = false;
  while (!salir) {
  // lo primero que hay que hacer es mover como mínimo los pasos de backslash
       digitalWrite(motor_pin,HIGH);
    
        for( unsigned long i = 0; i < backslash_val ; i++ ) {
      
          digitalWrite(motor_pin, HIGH);
          
          if( i < shelf_lo ) {
            
              // we're ramping up to speed 
            delay = ( delay_increment * ( shelf_lo - i ) ) + motor_min_step;
          }
          else if( i > shelf_hi ) {
              // we're ramping down from speed      
            delay = ( delay_increment * ( i - shelf_hi ) ) + motor_min_step;
          }
          else {
              // wer're moving at maximum speed
            delay = motor_min_step;
          }
      
          digitalWrite(motor_pin, LOW);
          delayMicroseconds(delay);
          indice = i;
        } // end for loop de mover el backslash
        
        // ya ha movido el backslash, ahora le podemos contestar ok al ordenador
        
        if (!enviado_recibido) {
           serial_write((byte)1);
           serial_write((byte)0);
           enviado_recibido = true;
        }   

       unsigned long pasos_andados = 0;
       while (!salir) { // seguimos moviendo si es necesario
          pasos_andados++; 
          digitalWrite(motor_pin, HIGH);
          
          if( indice < shelf_lo ) {
            
              // we're ramping up to speed 
            delay = ( delay_increment * ( shelf_lo - indice ) ) + motor_min_step;
          }
          else if( indice > shelf_hi ) {
              // we're ramping down from speed      
            delay = ( delay_increment * ( indice - shelf_hi ) ) + motor_min_step;
          }
          else {
              // wer're moving at maximum speed
            delay = motor_min_step;
          }
      
          digitalWrite(motor_pin, LOW);
          delayMicroseconds(delay);
          if( Serial.available() ) { // si hay algo esperando en el serial -> nos vamos, porque tiene que ser "motor para"
            salir = true;
          }
       }       

       if( ! (action_status & B00100000) )
          motor_steps_moved[motor] += pasos_andados;
  
       // update relationship to home --
       // if going in positive direction, increase distance
       // - otherwise decrease distance
    
      if( motor_status & (B00001000 >> motor) ) {
       motor_home[motor] += (long) pasos_andados;
      }
      else {
       motor_home[motor] -= (long) pasos_andados;
      }

    // set sleep pin, if motor kill on
    if( action_status & B00010000 )  
      digitalWrite(MOTOR_SLP, MOTOR_SLEEP_STATE);
    //Serial1.println("salgo de motor_pulse_linear_steps");
    //return;
  } //final segundo while !salir
} 




