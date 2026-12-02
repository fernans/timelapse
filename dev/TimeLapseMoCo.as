package  {
	import flash.utils.ByteArray;
	import flash.utils.Endian;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.Event;
	
	// Motiontimer5.pm //
//---------------------------------------------------------------------
// OpenMoco::Interface::Motiontimer
// 
// Serial communication library for the OpenMoco Motiontimer Engine
//
// Written by C. A. Church 
// (c) 2009, 2010 C. A. Church
// (c) 2011 Inco
// (c) 2012 Fernans (port to AS3)
//---------------------------------------------------------------------

	// package OpenMoco::Interface::Motiontimer5;
	// Version 0.5
	// For more information, see www.openmoco.org

	public class TimeLapseMoCo {

		public var com:ComSerial=null;
		private var lastError:String="no error";
		private var timeout:Number=10; // default timeout is 10 seconds
		private var timeoutInterval:Number=10; // default check response every 10 ms
		private var VERSION = "0.3";
		
		private var console:TimeLapseConsole;
		
		private var commands:Object;
		private var status_codes:Object;
		private var status_signed:Object;
		private var max_values:Object;
		
		private var total_motors:Number=3; // number of motors, zero-indexed	
		private var total_actions:Number=25; // total # of programmable actions, zero-indexed
		
		private var timerRead:Timer;
		private var timerResponse:Timer;
		private var keepAlive:Timer;
		private const RESPONSE_INIT=0;
		private const RESPONSE_RETURNVALUE=1;
		private const RESPONSE_DATALENGTH=2;
		private const RESPONSE_GETDATA=3;
		private const RESPONSE_COMPLETE=4;
		private const RESPONSE_IDLE=5;
		private var response_status:Number=RESPONSE_IDLE;
		private var response_modes:Array=new Array();
		private var response_mode:Number=NaN;
		private var lastResponse:String=null;
		private var responseFunction:Function=null;
		
		public function TimeLapseMoCo() {
			// constructor code
			_init();
			timerRead=new Timer(timeoutInterval); // check every timeoutInterval, for response receive
			timerResponse=new Timer(timeout*1000); 	// if timeoutInterval segs, launch timeout alert
			timerRead.addEventListener(TimerEvent.TIMER, response_check);
			timerResponse.addEventListener(TimerEvent.TIMER, response_timeout);
			keepAlive=new Timer(30000); // keep-alive cada 30 segundos
			keepAlive.addEventListener(TimerEvent.TIMER, keepAlive_check);
		}
		
		public function setConsole(c:TimeLapseConsole=null) {
			console=c;
			if (com!=null) com.setConsole(c);
		}
		
		public function setResponseFuncion(f:Function=null) {
			responseFunction=f;
		}
		
		public function _delete() {
			timerRead.removeEventListener(TimerEvent.TIMER, response_check);
			timerResponse.removeEventListener(TimerEvent.TIMER_COMPLETE, response_timeout);
			timerResponse.stop();
			keepAlive.removeEventListener(TimerEvent.TIMER, keepAlive_check);
			keepAlive.stop();
			eliminarCom();
		}
		
		public function setTimeout(newTimeout:Number) { // default timeout 10 sec.
			if (!isNaN(newTimeout))
				timeout=newTimeout;
		}
		
		public function isReady():Boolean {
			return ((com!=null)?com.isReady():false);
		}
		
		public function error():String {
			return lastError;
		}
		
		public function crearCom() {
			com=new ComSerial();
			// set port, con, etc...
			com.setConsole(console);
		}
		
		public function eliminarCom() {
			if (com!=null) {
				com._delete();
				com=null;
			}
		}

		public function connect(port:Number=NaN, baud:Number=NaN):Boolean {
			if (com==null) crearCom();
			var val:Boolean=com.connect(port,baud);
			if (val) keepAlive.start() else keepAlive.stop();
			return val;
		}
		
		public function disconnect():Boolean {
			var val:Boolean=com.disconnect();
			if (val) {
				eliminarCom();
				keepAlive.stop(); // send keep alive signals
				timerRead.stop(); // recive responses
				timerResponse.stop(); // timeout
			}
			return val;
		}
		
		public function isConnected():Boolean {
			return ((com!=null)?com.isConnected():false);
		}
		
		/*
		public function getResponse():String {
			return this.lastResponse; 
			// null if no response available yet...
			// on error lastResponse is same as lastError
		}
		//*/
		
		// start()
		// Sends a start program control to the openmoco engine.
		// Takes no arguments.  Returns true on success, returns undef 
		// and sets the error message on error. 
		public function start():String {
			// MOCO-DONE
			 return( program_control('start') );
		}
		
		// stop()
		// Sends a stop/clear program control to the openmoco engine.
		// Takes no arguments.  Returns true on success, returns undef 
		// and sets the error message on error. 
		// Synonymous with clear()
		public function stop():String {
			// MOCO-DONE
 			return( program_control('stop') );
		}
		
		// pause()
		// Sends a pause program control to the openmoco engine.
		// Takes no arguments.  Returns true on success, returns undef 
		// and sets the error message on error. 
		public function pause():String {
			// MOCO-DONE
			 return( program_control('pause') );
		}
		
		// test()
		// Sends a start program control to the openmoco engine.
		// Takes no arguments.  Returns true on success, returns undef 
		// and sets the error message on error. 
		public function test():String {
			// MOCO-DONE
			 return( program_control('test') );
		}
		
		// clear()
		// Sends a stop/clear program control to the openmoco engine.
		// Takes no arguments.  Returns true on success, returns undef 
		// and sets the error message on error. 
		// Synonymous with stop()
		public function clear():String {
			// MOCO-DONE
		 	return( program_control('stop') );
		}

		
		// program_control(TYPE)
		// Sends a program control to the engine. Takes a single scalar 
		// argument: a string that identifies the control to send. Possible 
		// argument values are:
		//  'start'    : start the program running
		//  'stop'     : stop/clear the program running
		//  'pause'    : pause the running program
		//  'cam_on'   : turn on the camera intervalometer
		//  'cam_off'  : turn off the camera intervalometer
		//  'test'     : determine if the engine is listening
		//  'shoot'	 : fire the camera now
		//  				Adds an optional argument, in milliseconds
		// 				    for how long to expose the camera
		// Note: there are short-hand methods provided for many of these controls.
		// See start(), stop(), clear(), pause(), and camera().
		// Returns true on success, returns undef and sets the error message on error.
		public function program_control(comm:String, mot:Number=0,dir:Number=0,step:Number=0):String {
			// MOCO-DONE
			// mot,dir,step
			// these (next) arguments are part of the private interface
			// to this method, called via move_motor(), motor_home(),
			// and step_control()
			///////trace ("program_control:");
			var comOk=( commands.program[1][comm] );
			if (comOk==undefined) {
				lastError="[program_control] ERROR: Invalid command: "+comm;
				return null;
			}
			
			var mode:Number=1;
			
			// main command (program control)
			var command:ByteArray = new ByteArray();
			command.endian = Endian.BIG_ENDIAN;
			// (http://www.misc-perl-info.com/perl-pack.html)
			// (http://perldoc.perl.org/functions/pack.html)
			// pack C = writeByte (unsigned char) (8-bit)
			// pack S/n = writeShort (short integer)(16-bit)
			// pack L = writeInt/writeUnsignedInt (long integer)(32-bit)
			// pack N = (long integer)(32-bit)(big endiand : netword)
			// pack F/D= writeFloat/writeDouble (32-bit)(64-bit)
			command.writeByte(this.commands.program[0]); //pack('C',$self->{'commands'}{'program'}[0]);
			comm=comm.toLocaleLowerCase();
			if (comm=="mot_move") {
				command.writeByte(7); //mot_move // C
					// secondary command (requested action)
				command.writeByte(this.commands.program[1][comm]); // C
				command.writeByte(mot);  // C
				command.writeByte(dir);  // C
				command.writeUnsignedInt(step); // N  network big-endian
				if (mot==0 && step>1000) {
					mode+=(step+2000); // permitir mas de timeout
				}
			} else if (comm=="mot_home" || comm=="mot_kill" || comm=="ramp" || comm=="para") {
				command.writeByte(2);  // C
					// secondary command (requested action)
				command.writeByte(this.commands.program[1][comm]);  // C
				command.writeByte(mot);  // C
			} else if (comm=="min_stp" || comm=="max_stp" || comm=="exp_mod" || comm=="speed") {
				command.writeByte(3);   // C
					// secondary command (requested action)
				command.writeByte(this.commands.program[1][comm]);   // C
				command.writeShort(mot);  // n
			} else if (comm=="shoot") {
				command.writeByte(5);   // C
					// secondary command (requested action)
				command.writeByte(this.commands.program[1][comm]);   // C
				command.writeUnsignedInt(mot);   // N
			} else {
					// all other commands...
					// command data length
				command.writeByte(1);   // C
					// secondary command (requested action)
				command.writeByte(this.commands.program[1][comm]);   // C
			}
			return _openmoco_command(command,mode);
		}

			
		// set_motor(MOTOR, TYPE, VALUE)
		// Sets a motor control value for a specified motor. Takes three
		// arguments: a numeric motor argument that defines the motor to
		// set the control for, a scalar argument that defines the control 
		// to set, and a scalar valueargument that specifies the value for
		// the given control.
		// Motors are indexed at zero, and the possible motor values are 0-2.
		// The following are the possible controls, and their maximum values:
		//  'steps'    : Set the number of steps between shots.
		//               Max = 4294967295
		//  'max_step' : Set the maximum step count for the motor
		//               Max = 4294967295   
		//  'ramp'     : Set the ramp rate for the motor
		//               Value = 1-255   
		//  'dir'      : Set the direction of travel
		//               Value = 0-1   
		//  'enable'   : Enable the motor
		//               Value = n/a   
		//  'disable'  : Disable the motor
		//               Value = n/a 
		//  'home'	 : Set current position of motor as home
		//  			   Value = n/a   
		//  'backlash' : Set the backlash compensation value, in steps
		//  			   Max = 255
		// Returns true on success, returns undef and sets the error message on error.
		public function set_motor(motor:Number,type:String,value:Number=0):String {
			// MOCO-DONE
			if (isNaN(motor) || motor<0 || motor>this.total_motors) {
				// error
				this.lastError="[set_motor] ERROR: Invalid Motor # Specified";
				return null;
			}
			if ((this.commands.data[1].motor[1][type])==undefined) {
				// error
				this.lastError="[set_motor] ERROR: Invalid Motor Setting Type Specified: "+type;
				return null;
			}
			if ((type.toLocaleLowerCase()!="enable" && type.toLocaleLowerCase()!="disable") && value>this.max_values.motor[type]) {
				// error
				this.lastError="[set_motor] ERROR: Value of "+value+" exceeds max value of "+this.max_values.motor[type]+" for "+type;
				return null;
			}
			
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray(); functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].motor[0]);	//   C
			functioncom.writeByte(this.commands.data[1].motor[1][type]);	//   C
			functioncom.writeByte(motor);	//   C						
			
			var mode:Number=1;
			
			type=type.toLocaleLowerCase();
			if (type=="ramp" || type=="dir" || type=="enable" || type=="disable" || type=="home" || type=="backlash" || type=="arranca") {
				functioncom.writeByte(value);	//   C
				if (motor==0 && type=="arranca") {
					mode+=10; // notificar que se recibira doble respuesta (motor 0 arranca dir)(hara 1,0 al arrancar, y 1,0 al pararse luego)
				}
			} else if (type=="steps") {
				// network-order short == 32 bits, big endian
				functioncom.writeUnsignedInt(value);	//   N
			} else if (type=="max_step") {
				// network-order long == 32 bits, big-endian
				functioncom.writeUnsignedInt(value);	// N
			}			
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			return this._openmoco_command(command,mode);
		}
 	
		
		// camera(CONTROL)
		// Turns camera intervalometer on or off.  Takes a single scalar 
		// argument: a string that indicates whether to turn on or off the
		// camera. Possible argument values are:
		//   'on'  : turn on the camera intervalometer
		//   'off' : turn off the camera intervalometer
		//Returns true on success, returns undef and sets the error message on error.
		public function camera(onoff:String):String {
			var on:Boolean=(onoff.toLowerCase()=="on");
			// MOCO-DONE
			if (on) return program_control('cam_on');
			else return program_control('cam_off');
			// error
			return true;
		}


		// set_camera(TYPE, VALUE, ACTION)
		// Sets a camera control value. Takes two mandatory arguments: 
		// a scalar TYPE argument that defines the control to set, and a 
		// scalar VALUE argument that specifies the value for the given 
		// control. A third argument is required for the 'rep_act' and
		// 'rep_com' keys - the action id to call for these arguments.
		// The following are the possible controls, and their maximum values:
		//  'cycle'    : Set the interval time between shots, in seconds.
		//               Max = 65536
		//  'exposure' : Set the exposure time, or shutter trigger time, in mS
		//               Max = 4294967295
		//  'tap'      : Set the pre-focus tap time, in mS
		//               Max = 65536
		//  'shots'    : Set the maximum number of shots
		//               Max = 65535
		//  'post'     : Set the post-exposure delay, in mS
		//               Max = 65535
		//  'focus'	   : Turn on or off focus line w/ shutter
		//  		   	 On  = 1
		//			     Off = 0   
		//  'repeat'   : Set number of shots for repeat cycle
		//   		     No repeat cycle = 0
		//			     Max			   = 255	
		//  'rep_home' : Send motors to starting pos after repeat cycle
		//			     On  = 1
		//			     Off = 0			   
		//  'rep_act'  : Set an action to run between repeat shots
		//				 VALUE is repeat cycle action index (0-3)
		//				 ACTION is action ID to execute				
		//  'rep_com'  : Set an action to run when repeat cycle is complete
		//				 VALUE is cycle complete action index (0-3)
		//				 ACTION is action ID to execute
		// Returns true on success, returns undef and sets the error message on error.
		public function set_camera(type:String,value:Number,act=null):String {
			// MOCO-DONE
			// error
			 if( ( this.commands.data[1].camera[1][type]==undefined ) ) {
				 lastError="[set_camera] ERROR: Invalid Camera Setting Type Specified: "+type;
				 return null;
			 }
			 
			 if (isNaN(value)) {
				lastError="[set_camera] ERROR: You must specify a value for type "+type;
	 			return null;
			 }
			 
			 if( value > this.max_values.camera[type] ) {
				 lastError="[set_camera] ERROR: Value of "+value+" exceeds max value of "+this.max_values.camera[type]+" for "+type;
				 return null;
			 }
			 
			 var command:ByteArray=new ByteArray(); command.endian=Endian.BIG_ENDIAN;
			 command.writeByte(this.commands.data[0]);		// C
			 var functioncom:ByteArray=new ByteArray; functioncom.endian=Endian.BIG_ENDIAN;
			 functioncom.writeByte(this.commands.data[1].camera[0]);	   //  C
			 functioncom.writeByte(this.commands.data[1].camera[1][type]);  //  C
			 
			 if (type.toLocaleLowerCase()=="cycle" || type.toLocaleLowerCase()=="tap" || type.toLocaleLowerCase()=="shots" || type.toLocaleLowerCase()=="post") {
				 // network-order short == 16-bit, big-endian
				 functioncom.writeShort(value);    // n
			 }
			 else if (type.toLocaleLowerCase()=="exposure") {
				 // network-order long == 32-bit, big-endian
				 functioncom.writeUnsignedInt(value);  // N
			 }
			 else if (type.toLocaleLowerCase()=="focus" || type.toLocaleLowerCase()=="repeat" || type.toLocaleLowerCase()=="rep_home") {
				 // single byte
				 functioncom.writeByte(value);   // C
			 }
			 else if (type.toLocaleLowerCase()=="rep_act" || type.toLocaleLowerCase()=="rep_com") {
				 // two single bytes
				 if (act==null) {
					 this.lastError="[set_camera] ERROR: Must Supply Action ID for 'rep_act' and 'rep_com'";
				 	 return null;
				 }
				 functioncom.writeByte(value);   // C
				 functioncom.writeByte(act);     // C
			 }
			 
			 functioncom.position=0;
			 command.writeByte(functioncom.bytesAvailable);
			 command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			 
			return this._openmoco_command(command);
		}
 
		
		// move_motor(MOTOR, DIR, STEPS)
		// Forces a motor to immediately move a number of steps.  Takes three 
		// arguments: the motor to move (zero-indexed), the direction to move
		// (0-1), and a number of steps to take (up to 65,536).
		// Returns true on success, returns undef and sets the error message on error.
		public function move_motor(mot:Number,dir:Number=3,step:Number=0):String {
			// MOCO-DONE
			if (mot<0 || mot>this.total_motors) {
				// error
				this.lastError="[move_motor] ERROR: Invalid motor specified.";
				return null;
			}
			return program_control( "mot_move", mot, dir, step);
		}

		// add_action(TYPE, POSITION, COMMAND, VALUE, MOTOR, DIR)
		// Adds an action to memory, which can be executed later via
		// a keyframe.  There are three required arguments type, position,
		// and command, and up to three more based on the values of the 
		// type and command arguments.
		// The position argument indicates the position of the action, from
		// 0-7.  If you add an action where one already exists, it will be written over.
		// For motor actions, the direction values have the range from 0-3, 
		// with the following meaning:
		//   0 = set direction to '0'
		//   1 = set direction to '1'
		//   2 = invert current direction
		//   3 = leave direction unchanged
		// The following combinations of options are allowed:
		//   type = camera
		//     command = enable
		//       value = n/a
		//     command = disable
		//       value = n/a
		//     command = interval
		//       value = new interval value
		//     command = exposure
		//       value = set exposure (0-65536)
		//     command = exp_mult
		//       value = exposure multiplier (1-65536)
		//   type = motor
		//     command = enable
		//       value = 0
		//       motor = motor # (0-3)
		//       dir   = direction (0-3)
		//     command = disable
		//       value = 0
		//       motor = motor # (0-3)
		//       dir   = direction (0-3)
		//    command = set_move (set # of steps between shots)
		//       value = # of steps (1-65536)
		//       motor = motor # (0-3)
		//       dir   = direction (0-3)  
		//    command = move (move now)
		//       value = # of steps (1-65536)
		// 		 motor = motor # (0-3)
		// 	  	 dir   = direction (0-3)
		//    command = ramp (trigger down ramp)
		//       value = 0
		//       motor = motor # (0-3)
		//       dir   = direction (0-3)
		//    command = set_dir (set direction only)
		//    	  value = 0
		// 		  motor = motor # (0-3)
		// 		  dir   = direction (0-3)	  
		//   type = program
		//     command = stop
		//       value = n/a
		//     command = start
		//       value = n/a
		//     command = pause
		//       value = n/a
		// Returns true on success, returns undef and sets the error message on error.
		public function add_action(type:String,pos:Number=NaN,com:String=null,val:Number=NaN,mot:Number=NaN,dir:Number=NaN):String {
			// MOCO-DONE
			type=type.toLocaleLowerCase();
			if ( this.commands.data[1].action[1][type]!=undefined ) {
				// error
				this.lastError="[add_action] ERROR: Invalid Action Type: "+type;
				return null;
			}
			if ( isNaN(pos) || pos>this.total_actions) {
				// error
				this.lastError="[add_action] ERROR: Invalid Action # "+pos;
				return null;
			}
			
			if (type=="camera") {
				return this._camera_action(pos,com,val);
			} else if (type=="motor") {
				return this._motor_action(pos,mot,com,val,dir);
			} else if (type=="program") {
				return this._program_action(pos,com,val);
			} else if (type=="delete") {
				// since delete is a valid type listed in the contros hash...
				return this.delete_action(pos);
			}
			
			return null;	//?
		}
		
		// add_keyframe(TYPE, POSITION, VALUE, ACTION_POS, MOTOR)
		// Adds a keyframe of the specified type.  There are four required
		// arguments, the type of keyframe, the keyframe index (position) for
		// that type, and which action index (action pos) to trigger. For the
		// type of 'motor', the motor number may also be specified.
		// The following types are supported, and their maximum values:
		//   'camera' : # of shots (0-268435456)
		//   'motor'  : # of steps (0-67108864)
		//   'time'   : # of mS (0-268435456)
		// A keyframe triggers when the specified value for the type of
		// keyframe has been exceeded.  If you add a keyframe to an index
		// position of an existing keyframe for that type, it will be overwritten.
		// Keyframes are removed on the engine once executed.
		// Returns true on success, returns undef and sets the error message on error.
		public function add_keyframe(type:String,pos:Number=NaN,val:Number=NaN,act:Number=NaN,mot:Number=NaN):String {
			// MOCO-DONE
			type=type.toLocaleLowerCase();
			if( isNaN(pos) || pos>this.total_actions ) {
				// error
				this.lastError="[add_keyframe] ERROR: Invalid keyframe #";
				 return null;
			}
			if( isNaN(act) || act > this.total_actions ) {
				// error
				 this.lastError="[add_keyframe] ERROR: Invalid action #";
				 return null;
			}
			if( this.commands.data[1].keyframe[1][type]==undefined ) {
				// error
				 this.lastError="[add_keyframe] ERROR: Invalid Keyframe Type: "+type;
				 return null;
			}
			if( val > this.max_values.keyframe[type] ) {
				// error
				 this.lastError="[add_keyframe] ERROR: Value of "+val+" exceeds max value of "+this.max_values.keyframe[type]+" for "+type;
				 return null;
			}

			if (type=="camera") {
				return _camera_key(pos,val,act);
			} else if (type=="motor") {
				return _motor_key(pos,mot,val,act);
			} else if (type=="time") {
				return _time_key(pos,val,act);
			}
			

			return null;
		}
 		
		// motor_home(MOTOR)
		// Forces a motor to immediately return to its home position.  Takes a 
		// single scalar argument, the motor to send home.
		// Returns true on success, returns undef and sets the error message on error.
		public function motor_home(mot:Number):String {
			// MOCO-DONE
			if (mot<0 || mot>this.total_motors) {
				// error
				this.lastError="[motor_home] ERROR: Invalid motor specified.";
				return null;
			}
			return this.program_control("mot_home", mot);
		}
		
		// step_control(PARAM, VALUE)
		// Sets general stepper motor control values.  Two arguments are
		// specified: the parameter to set, and the value to set it to.
		// The following parameters are provided:
		//	'min_stp' : Minimum step delay
		//				VALUE is minimum delay in microseconds				
		//	'max_stp' : Maximum step delay
		//				VALUE is maximum delay in microseconds
		//  'speed'   : valor para asignar a ms0, ms1, ms2
		// Returns true on success, returns undef and sets the error message on error.
		public function step_control(param:String,val:Number=NaN):String {
			// MOCO-DONE
			if (param!="min_stp" && param!="max_stp" && param!="speed") {
				// error
				this.lastError="[step_control] ERROR: Invalid parameter type: "+param;
				return null;
			}
			if (isNaN(val)) { 
				// error
				this.lastError="[step_control] ERROR: Missing Required VALUE";
				return null;
			}
			if (!this.program_control(param,val)) return null; // no error ?¿
			
			return "true";
		}
 
		
		// get_status(TYPE, argument)
		// Returns the value of a particular operating parameter. The TYPE
		// parameter specifies which parameter type should be returned. 
		// Some types require an extra scalar argument.
		// The following types are supported:			
		//  'version'	: API version
		// 	'running'	: engine currently running
		// 	'time'		: current run time (ms)
		// 	'shots'		: frames taken
		// 	'interval'	: current interval time
		// 	'exposure'	: exposure length
		// 	'post'		: post-exposure delay
		// 	'exposing'	: camera currently exposing
		// The following types are also supported, and require
		// an extra argument specifying the motor axis (0-3):
		// 	'motor'		: motor enabled
		// 	'dir'		: direction
		// 	'moved'		: steps moved total
		// 	'home'		: distance from home (signed)
		// 	'end'		: distance from end (signed)
		// 	'max'		: maximum steps
		// 	'ramp'		: ramp rate
		// 	'backlash'	: backlash compensation
		// Returns the requested vaue on success, returns undef and sets the error message on error.
		public function get_status(type:String,arg_1:Number=NaN):String {
			// MOCO-DONE
			if (type==null || (this.status_codes[type]==undefined)) {
				this.lastError="[get_status] Error: Invalid status type";
				return null;
			}

			var command:ByteArray=new ByteArray(); command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.program[0]);	//   C
			var function_com:ByteArray=new ByteArray();function_com.endian=Endian.BIG_ENDIAN;
			function_com.writeByte(this.commands.program[1].status);	//   C
			function_com.writeByte(this.status_codes[type]);	//   C

			if (this.status_codes[type]>8 && this.status_codes[type]<17) {
				// type takes a single argument - motor #
				if (isNaN(arg_1) || arg_1>this.total_motors) {
					this.lastError="[get_status] ERROR: Invalid motor index for command "+type;
					return null;
				}
				function_com.writeByte(arg_1);	//   C
			}
			
			command.writeByte(function_com.length);	//   C
			command.writeBytes(function_com,0,function_com.length);
			
			// determine if we need to get a signed value back
			var signed:Number=1;
			if ( (this.status_signed[type])!=undefined ) signed=2;
			
			return this._openmoco_command(command,signed);
		}
		
		
		// shoot(MS)
		// Fires camera immediately.  Takes a single scalar 
		// argument: the number of milliseconds to expose the camera for.
		// Returns true on success, returns undef and sets the error message on error.
		public function shoot(param0):String {
			// MOCO-DONE
			var time:Number=0;
			if (param0!=null) time=param0;
			return program_control('shoot', time);
			// error
			// param0 -> ms (obligado)
		}
		
		
		// motor_kill(FLAG)
		// Enables the motor kill (driver sleep) function between moves.  
		// Takes a single scalar argument, a true or false value (turn
		// on or off kill function).
		// If called with no arguments, defaults to 'on'.
		// Returns true on success, returns undef and sets the error message on error.
		public function motor_kill(flag:Number=1):String {
			// MOCO-DONE
			// error (?¿)
			return this.program_control("mot_kill", flag);
		}
		
		
		
		// ramp_motor(MOTOR)
		// Forces a motor to trigger a down ramp now.  Takes one 
		// argument: the motor to move (zero-indexed).
		// Returns true on success, returns undef and sets the error message on error.
		public function ramp_motor(mot:Number):String {
			// MOCO-DONE
			if (mot<0 || mot>this.total_motors) {
				// error
				this.lastError="[ramp_motor] ERROR: Invalid motor specified.";
				return null;
			}
			return this.program_control( "ramp", mot);
		}
 



		// exposure_act_mod(VALUE)
		// Sets the exposure action modifier. Takes a single scalar argument, 
		// the value to set the divisor to.
		// Returns true on success, returns undef and sets the error message on error.	
		public function exposure_act_mod(val:Number):String {
			// MOCO-DONE
			// error (?¿)
			// param0 -> exp_action mod (obligado)
			return this.program_control("exp_mod", val);
		}

		
		// set_alt_in(TYPE, PREDEL, VALUE, MOTOR, DIR)
		// Sets the alt in/out as an input, and specifies what to execute when triggered.
		// It takes three required arguments, TYPE, PREDEL, and VALUE, and
		// up to two more optional arguments, based on TYPE.
		// The type argument is a scalar string, specifying what type of
		// action to take when triggered, and determines the meaning of value.
		// PREDEL defines how many milliseconds to delay after the trigger is
		// recognized before executing the action.
		// The following types are supported:
		//  'camera' : fires the camera when triggered, value is the
		//             length of the exposure in mS from 1-65535
		//  'motor'  : Moves the specified MOTOR in the specified
		//             DIR, for the value specified steps.  value
		//             is from 1-8191
		// The MOTOR and DIR arguments are only used with the 'motor' type.
		// Returns true on success, returns undef and sets the error message on error.
		public function set_alt_in(type:String,pre_del:Number=0,value:Number=0,motor:Number=0,dir:Number=0):String {
			// MOCO-DONE
			type=type.toLocaleLowerCase();
			if (type!="camera" && type!="motor") {
				// error
				this.lastError="[set_alt_in] ERROR: Invalid ALT Control Type: "+type;
				return null;
			}

			var command:ByteArray=new ByteArray(); command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray(); functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].alt[0]);	//   C
			functioncom.writeByte(this.commands.data[1].alt[1]["in"]);	//   C
 
 			if (pre_del>this.max_values.alt.pre) {
				// error
				this.lastError="[set_alt_in] ERROR: Pre-Delay time "+pre_del+" exceeds max value of "+this.max_values.alt.pre;
				return null;
			}

			if (type=="camera") {
				if (value>this.max_values.alt.exp) {
					// error
					this.lastError="[set_alt_in] ERROR: Exposure time "+value+" exceeds max value of "+this.max_values.alt.exp;
					return null;
				}
				// Cnn
				functioncom.writeByte(1);	//   C
				functioncom.writeShort(pre_del);	//   n
				functioncom.writeShort(value);		//   n
			} else {
				if (motor<0 || motor>this.total_motors) {
					// error
					this.lastError="[set_alt_in] ERROR: Invalid Motor # Specified: "+motor;
					return null;
				}
				// make sure we have a valid direction
				dir = (dir>=1)?1:0;
				if (value>this.max_values.alt.step) {
					// error
					this.lastError="[set_alt_in] ERROR: Step count "+value+" exceeds max value of "+this.max_values.alt.step;
					return null;
				}
				//   CCCnn
				functioncom.writeByte(2);		//   C
				functioncom.writeByte(motor);	//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeShort(pre_del);	//   n
				functioncom.writeShort(value);		//   n
			}

			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
 
 			return this._openmoco_command(command);
 
		}

	
		// set_alt_out(TYPE, PREDEL, TIME)
		// Sets the alt in/out as an output, and specifies what type of 
		// trigger will cause it to run.
		// It takes three required arguments: type is a scalar string
		// specifying what type of trigger will cause the alt output
		// to go logic high, predel is a number of mS to delay before
		// bringing the output high, and time is the time in mS to 
		// keep the output high for.
		// The output may be configured to trigger before or after the
		// camera or before or after the motors.
		// The following types are supported:
		//  'pre_cam'    : triggers the alt out before the camera fires
		//  'post_cam'   : triggers the alt out after the camera fires
		//  'pre_mot'    : triggers the alt out after motors move
		//  'post_mot'   : triggers the alt out before motors move
		// Returns true on success, returns undef and sets the error message on error.
		public function set_alt_out(type:String,pre_del:Number=0, time:Number=0):String {
			// MOCO-DONE 
 			type=type.toLocaleLowerCase();
			if (type!="pre_cam" && type!="post_cam" && type!="pre_mot" && type!="post_mot") {
				// error
				this.lastError="[set_alt_out] ERROR: Invalid type specified: "+type;
				return null;
			}
			if (pre_del > this.max_values.alt.pre) {
				// error
				this.lastError="[set_alt_out] ERROR: Pre-Delay time "+pre_del+" exceeds max value of "+this.max_values.alt.pre;
				return null;
			}
			if (time>this.max_values.alt.exp) {
				// error
				this.lastError="[set_alt_in] ERROR: Trigger time "+time+" exceeds max value of "+this.max_values.alt.exp;
				return null;
			}

			var command:ByteArray=new ByteArray(); command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray(); functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].alt[0]);	//   C
			functioncom.writeByte(this.commands.data[1].alt[1].out);	//   C
 
			// pre-cam mode is value 1
			var mode:Number=1;
 			// check to see if some othe type command
			if (type=="post_cam") {
				mode=2;
			} else if (type=="pre_mot") {
				mode=3;
			} else if (type=="post_mot") {
				mode=4;
			}
 
 			//   Cnn
 			functioncom.writeByte(mode);		//   C
			functioncom.writeShort(pre_del);	//   n
			functioncom.writeShort(time);		//   n
 
 			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
 
			return this._openmoco_command(command);
		}	
	
	
		// delete_action(POSITION)
		// Deletes the action stored in the given position.
		// Returns true on success, returns undef and sets the error message on error.
		public function delete_action(pos:Number=Number.MAX_VALUE):String {
			// MOCO-DONE
			 if( pos > this.total_actions ) {
				 // error
				 this.lastError="[delete_action] ERROR: Invalid action ID: "+pos;
				 return null;
			 }
 			
			var command:ByteArray=new ByteArray(); command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			command.writeByte(2);	//   C		// two bytes of data
			command.writeByte(this.commands.data[1].action[1]["delete"]);	//   C
			command.writeByte(pos);		//   C
    
			return this._openmoco_command(command);
		}

		

//---------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------


public function _init() {
	// fill dictionary structures
	
	commands={
			'program':
				[1,  // program controls are command #1
					{
					    // specify second byte value for given command
					  'test':0,	
				      'start':1,
				      'pause':2,
				      'stop':3,
				      'cam_on':4,
				      'cam_off':5,
					  'mot_move':6,
					  'mot_home':7,
					  'shoot':8,
					  'mot_kill':9,
					  'min_stp':10,
					  'max_stp':11,
					  'ramp':12,
					  'exp_mod':13,
                      'speed':14,   
					  'status':100
				    }
				],
			'data': 
			  	[ 2, // data setting operations are command #2
				    {
					    // specify second byte value for
					    // which data item to set
					    // and command data length
				      'camera': [ 1,
							{ 'cycle'    : 1,
							  'exposure' : 2,
							  'tap'      : 3,
							  'shots'    : 4,
							  'post'     : 5,
							  'focus'	 : 6,
							  'repeat'	 : 7,
							  'rep_act'	 : 8,
							  'rep_com'	 : 9,
							  'rep_home' : 10
							} 
						    ],
				      'motor'    : [ 2,
				            { 'steps'    : 1,
							  'ramp'     : 2,
							  'dir'      : 3,
							  'max_step' : 4,
							  'enable'	 : 5,
							  'disable'	 : 6,
							  'home'     : 7,
							  'backlash' : 8,
							  'arranca'  : 9,
					          'para'     : 10
							}
						    ],
				      'action'   : [ 3,
					  		{ 'camera'  : 1,
							  'motor'   : 2,
							  'program' : 3,
							  'delete'  : 4
							}
						    ],
				      'keyframe' : [ 4,
				      		{ 'camera'  : 1,
							  'motor'   : 2,
							  'time'    : 3
							}
						    ],
				      'alt'      : [ 5,
				      		{ 'in'   : 1,
							  'out'  : 2
							}
						    ]
				    }
				]
	}; // fin-commands
	
	// map status requests to serial
	// command values
 	status_codes = {
   				'version'	: 0,
				'running'	: 1,
				'time'		: 2,
				'camera'	: 3,
				'shots'		: 4,
				'interval'	: 5,
				'exposure'	: 6,
				'post'		: 7,
				'exposing'	: 8,
				'motor'		: 9,
				'dir'		: 10,
				'moved'		: 11,
				'home'		: 12,
				'end'		: 13,
				'max'		: 14,
				'ramp'		: 15,
				'backlash'	: 16,
                'speed'     : 17,
				'posicion'  : 22
 	};	// fin-status_codes
 
 	// which of our status types return signed values
	status_signed = {
   				'home' : 1,
				'end'  : 1				
 	}; // fin-status_signed
 
	// maximum values for different data setting types
 	max_values = {
	 			'camera' : {
						'cycle'    : 65535,
						'exposure' : 4294967295,
						'tap'      : 65535,
						'shots'    : 65535,
						'post'     : 65535,
						'focus'	   : 1,
						'repeat'   : 255,
						'rep_act'  : 3,
						'rep_com'  : 1,
						'rep_home' : 1
					    },
				'motor'  : {
						'steps'    : 4294967295,
						'dir'	   : 1,
						'arranca'  : 1,
						'ramp'	   : 255,
						'max_step' : 4294967295,
						'backlash' : 255
					    },
					    
			    'keyframe' : {
				       	'camera'   : 268435455,
						'motor'	   : 67108864,
						'time'	   : 268435455
			       		    },
					    
			     'alt'    : {
						'pre'	: 65535,
						'exp'	: 65535,
						'step'  : 8191
					    }
 		}; // fin-max_values

 // handle any arguments passed in optional href
 //foreach my $set_in ('serial_obj') {
 //	 $self->{$set_in} = $opt_hRef->{$set_in} if( defined($opt_hRef->{$set_in}) );
 //}
 					
}  // fin _init

		
		public function _camera_action(pos:Number,com:String,val:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].action[0]);	//   C
			functioncom.writeByte(this.commands.data[1].action[1].camera);	//   C
			functioncom.writeByte(pos);	//   C
			
			if (com.toLocaleLowerCase()=="enable") {	//   Cn
				functioncom.writeByte(1);	//   C
				functioncom.writeShort(0);	//   n
			} else if (com.toLocaleLowerCase()=="disable") {
				functioncom.writeByte(2);	//   C
			} else if (com.toLocaleLowerCase()=="interval") {	//   Cn
				functioncom.writeByte(1);		//   C
				functioncom.writeShort(val);	//   n
			} else if (com.toLocaleLowerCase()=="exposure") {	//   Cn
				functioncom.writeByte(3);		//   C
				functioncom.writeShort(val);	//   n
			} else if (com.toLocaleLowerCase()=="exp_mult") {	//   Cn
				functioncom.writeByte(4);		//   C
				functioncom.writeShort(val);	//   n
			}
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}
		
		public function _motor_action(pos:Number,mot:Number,com:String,val:Number,dir:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].action[0]);		//   C
			functioncom.writeByte(this.commands.data[1].action[1].motor);	//   C
			functioncom.writeByte(pos);		//   C
			functioncom.writeByte(mot);		//   C
			
			if (com.toLocaleLowerCase()=="enable") {	//   CCC
				functioncom.writeByte(1);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(4);		//   C
			} else if (com.toLocaleLowerCase()=="disable") {	//   CCC
				functioncom.writeByte(0);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(4);		//   C
			} else if (com.toLocaleLowerCase()=="set_move") {	//   CCCn
				functioncom.writeByte(3);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(1);		//   C
				functioncom.writeShort(val);	//   n
			} else if (com.toLocaleLowerCase()=="ramp") {	//   CCC
				functioncom.writeByte(3);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(2);		//   C
			} else if (com.toLocaleLowerCase()=="move") {	//   CCCn
				functioncom.writeByte(3);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(3);		//   C
				functioncom.writeShort(val);	//   n	
			} else if (com.toLocaleLowerCase()=="set_dir") {	//   CCC
				functioncom.writeByte(3);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(4);		//   C
			} else if (com.toLocaleLowerCase()=="arranca") {	//   CCC
				functioncom.writeByte(3);		//   C
				functioncom.writeByte(dir);		//   C
				functioncom.writeByte(4);		//   C
			}
				
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}

		public function _program_action(pos:Number,com:String,val:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].action[0]);		//   C
			functioncom.writeByte(this.commands.data[1].action[1].program);	//   C
			functioncom.writeByte(pos);		//   C
			
			if (com.toLocaleLowerCase()=="stop") {
				functioncom.writeByte(1);		//   C
			} else if (com.toLocaleLowerCase()=="start") {
				functioncom.writeByte(2);		//   C
			} else if (com.toLocaleLowerCase()=="pause") {
				functioncom.writeByte(3);		//   C
			}
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}


		public function _camera_key(pos:Number,val:Number,act:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].keyframe[0]);		//   C
			functioncom.writeByte(this.commands.data[1].keyframe[1].camera);	//   C
			functioncom.writeByte(pos);		//   C
			functioncom.writeUnsignedInt(val);		//   N
			functioncom.writeByte(act);		//   C
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}

		public function _motor_key(pos:Number,mot:Number,val:Number,act:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].keyframe[0]);		//   C
			functioncom.writeByte(this.commands.data[1].keyframe[1].motor);	//   C
			functioncom.writeByte(pos);		//   C
			functioncom.writeByte(mot);		//   C
			functioncom.writeUnsignedInt(val);		//   N
			functioncom.writeByte(act);		//   C
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}
		
		public function _time_key(pos:Number,val:Number,act:Number):String {
			// MOCO-DONE
			var command:ByteArray=new ByteArray();command.endian=Endian.BIG_ENDIAN;
			command.writeByte(this.commands.data[0]);	//   C
			var functioncom:ByteArray=new ByteArray();functioncom.endian=Endian.BIG_ENDIAN;
			functioncom.writeByte(this.commands.data[1].keyframe[0]);		//   C
			functioncom.writeByte(this.commands.data[1].keyframe[1].time);	//   C
			functioncom.writeByte(pos);		//   C
			functioncom.writeUnsignedInt(val);		//   N
			functioncom.writeByte(act);		//   C
			
			functioncom.position=0;
			command.writeByte(functioncom.bytesAvailable);	//   C
			command.writeBytes(functioncom,0,functioncom.bytesAvailable);
			
			return this._openmoco_command(command);
		}

		public function _openmoco_command(com_data:ByteArray, mode:Number=1):String {
			// MOCO-TODO
			if (com_data==null) {
				this.lastError="[_openmoco_command] ERROR: Invalid command";
				return null;
			}
			if ( com==null ) {
				 this.lastError="[_openmoco_command] ERROR: Invalid Serial object";
				 return null;
			}
			  
			com_data.position=0;
			var toSend:Number=com_data.bytesAvailable;
 			var bytes_sent:Number=this.com.write(com_data);
 			//my $bytes_sent = $serial->write($com_data);
			//ssDebug.trace("tras com.write: "+bytes_sent+" ("+toSend+")");
 
			if( toSend!=0 && bytes_sent==0 ) {
				 this.lastError="[_openmoco_command] ERROR: Unable to write to device";
				 return null;
			}
			if( bytes_sent != toSend ) {
				 this.lastError="[_openmoco_command] ERROR: Incomplete data transmission";
				 return null;
			}
			
			
			//this.lastResponse=null;
			response_modes.push(mode); // apilar espera de respuesta
			if (response_status==this.RESPONSE_IDLE) {
				// despertar el lector de respuestas
				this.com.reset();  // vaciar buffer
				response_status=this.RESPONSE_INIT;
				timerResponse.reset(); // start timeout check
				timerResponse.start(); // start timeout check
			}
			// be sure timerRead is running (to receive responses)
			timerRead.reset();
			timerRead.start();
			 // no keepalive signals during command processing
			keepAlive.stop();
			
			return ""; // quedamos a la espera de respuesta (no devolver null, ya que se considera error)
		}
		
		private var ret_val:Number=NaN;
		private var ret_datalength:Number=0;
		private var ret_buffer_acum:ByteArray;
		public function response_check(e:Event) {
			//ttrace("MoCo:response_check : "+response_modes.length.toString())
			var ret_buffer:ByteArray=null;
			if (response_status==this.RESPONSE_INIT) {
				if (response_modes.length>0) {
					response_mode=response_modes.shift();
					if (response_mode>20) {
						var time:int=response_mode;
						ttrace("Special : long timeout ("+response_mode+")");
						time=time*2;
						// 1.55 ... 1.6 millis per step (setting 2 millis per step as a safeward -for slower stepper motors- )
						timerResponse.delay=(time+(timeout*1000)); // extend timeout limit 
					} else timerResponse.delay=(timeout*1000); // set basic timeout limit
					timerResponse.reset();
					timerResponse.start();
					response_status=this.RESPONSE_RETURNVALUE;
				} else {
					// no tenemos peticiones de respuesta en espera
					response_status==this.RESPONSE_IDLE;
				}
			}
			if (response_status==this.RESPONSE_RETURNVALUE) { 

				////local $SIG{'ALRM'} = public function { die("Timeout Reading from engine\n"); };
				//// # get response success/fail from engine	
				//// alarm( $self->timeout() );
			
				// we use a while loop, as the serial object may
				// return nothing if the buffer is empty for a 
				// period of time. wrap entire thing in an alarm
				// so we dont wait forever, and can capture a timeout
				ret_buffer=null;
				ret_buffer=this.com.read(1);
				if (ret_buffer==null || ret_buffer.bytesAvailable<=0) {
					// no tenemos AUN la respuesta
					// volver y seguir esperando RETURNVALUE
				} else { // tenemos return value
					//// # disable alarm
					//// alarm(0);
					// convert return value to number
					ret_val = ret_buffer.readByte();
					///this.com.ttrace("resultado: "+ret_val);
					// esperar data length
					response_status=this.RESPONSE_DATALENGTH;
					// volver y esperar DATALENGTH
				}
			} // fin RETURNVALUE
			if (response_status==this.RESPONSE_DATALENGTH) {
				// we always get data length from engine
				//// alarm( $self->timeout() );
				ret_buffer = null; 
				ret_buffer=this.com.read(1);
				if (ret_buffer==null || ret_buffer.bytesAvailable<=0 ) {
					// no tenemos AUN el dataLength
					// volver y seguir esperando DATALENGTH
				} else { // tenemos data length
					// convert len value to number
					ret_datalength = ret_buffer.readByte();
					if (response_mode>10) {
						if (int(response_mode/10)==1) {
							ttrace("Special : wait for 'motor arranca' second response");
							ret_datalength+=2;
							// no timeout
							timerResponse.stop(); // disable timeout limit
						}
					}
					///this.com.ttrace("length: "+ret_datalength);			
					// esperar tener data (datalength bytes)
					ret_buffer_acum=new ByteArray();
					response_status=this.RESPONSE_GETDATA;
					// volver y esperar DATA
				}
			} // fin DATALENGTH
			if (response_status==this.RESPONSE_GETDATA) {
				// if an unexpected value (anything but 1)
				// is received, die out of the eval
				if (ret_val==0) {
					this.lastError="Engine responded with error";
					this.lastResponse=this.lastError;
					response_status=this.RESPONSE_COMPLETE;
					return;
				}
				if (ret_val!=1) {
					this.lastError="Engine responded with unknown code: "+ret_val;
					this.lastResponse=this.lastError;
					response_status=this.RESPONSE_COMPLETE;
					return;
				}
				
				this.lastResponse="";
				// get specified amount of data
				if (ret_datalength>0) {
					ret_buffer = null; 
					ret_buffer=this.com.read(ret_datalength-ret_buffer_acum.bytesAvailable);
					// agregar respuesta (posiblemente parcial) a la respuesta acumulada
					if (ret_buffer!=null) {
						ret_buffer_acum.position=ret_buffer_acum.bytesAvailable; // add to end
						ret_buffer_acum.writeBytes(ret_buffer,0,ret_buffer.bytesAvailable);
						ret_buffer_acum.position=0; // rewind
					}
					ttrace(ret_buffer_acum.bytesAvailable.toString()+" / "+ret_datalength.toString());
					if (ret_buffer_acum.bytesAvailable<ret_datalength ) {
						// no tenemos AUN el data COMPLETO
						// volver y seguir esperando GETDATA
					} else { // tenemos el data completo disponible
						response_status=this.RESPONSE_COMPLETE;
						///this.com.ttrace("data: "+ret_buffer.toString());
						///this.com.ttrace();
						// if we have a positive value for mode,
						// we will try and convert the data read back
						// into an integer, given the data length
						if (response_mode>0) {
							// a mode of 1 forces the answer to be unsigned and 2 to be signed
							// mode 1..2 and length 1..4 
							var return_value:String;
							response_mode=(response_mode % 10);
							if (response_mode==1) { // UNsigned
								// unpack template (mode=1, unsigned) ['C','n','nC','N']
								if (ret_datalength==1) {
									return_value=Number(ret_buffer_acum.readByte()).toString();	// C
								} else if (ret_datalength==2) {
									return_value=Number(ret_buffer_acum.readUnsignedShort()).toString(); // n
								} else if (ret_datalength==3) { // nC
									return_value=Number(ret_buffer_acum.readUnsignedShort()).toString(); // n
									return_value+=", "+Number(ret_buffer_acum.readByte()).toString();	// C
								} else if (ret_datalength==4) {
									return_value=Number(ret_buffer_acum.readUnsignedInt()).toString();  // N
								}
							} else if (response_mode==2) { // signed
								// unpack template (mode=2, signed) ['c>', 's>', 's>C', 'l>']    >=bigEndian
								if (ret_datalength==1) {
									return_value=Number(ret_buffer_acum.readByte()).toString();	// C>
								} else if (ret_datalength==2) {
									return_value=Number(ret_buffer_acum.readShort()).toString(); // s>
								} else if (ret_datalength==3) { // nC
									return_value=Number(ret_buffer_acum.readShort()).toString(); // s>C
									return_value+=", "+Number(ret_buffer_acum.readByte()).toString();	// C
								} else if (ret_datalength==4) {
									return_value=Number(ret_buffer_acum.readInt()).toString();  // l>
								}
							}
							this.lastResponse=return_value;
						} else {
							// mode being zero means leave the read data untouched
							this.lastResponse=ret_buffer.toString();	// return 1 (as we dont have return data length: and 0 or >1 will throw error)
						}						
						
					}
				} else response_status=this.RESPONSE_COMPLETE;
			} // fin GETDATA
			if (response_status==this.RESPONSE_COMPLETE) {
				///this.com.ttrace("resultado: "+this.lastResponse);
				if (this.responseFunction!=null) this.responseFunction.call(null,this.lastResponse);
				timerResponse.reset(); // detener timer
				if (response_modes.length>0) {
					response_status=this.RESPONSE_INIT; // comenzar siguiente respuesta esperada
					timerResponse.reset(); // volver a dejar tiempo antes de timeout
					timerResponse.start(); // volver a dejar tiempo antes de timeout
				} else {
					response_status=this.RESPONSE_IDLE; // preparar para proxima vez
					timerRead.stop();
					// es bueno vaciar el buffer (por si quedan restos)
					//this.com.reset();
					 // lanzar de nuevo keepalive signals
					 keepAlive.reset();
					 keepAlive.start();
				}
			} // fin COMPLETE
			
		};
		
		public function response_timeout(e:Event) {
			ttrace("MoCo:response_timeout");
			// si no se ha completado todo el ciclo de lectura se considera error (timeout)
			//if (response_status!=this.RESPONSE_INIT && response_status!=this.RESPONSE_COMPLETE && response_status!=this.RESPONSE_IDLE) {
				// no se obtuvo respuesta en el tiempo esperado
				this.lastError="Timeout Reading from engine";
				this.lastResponse=this.lastError;
				this.responseFunction.call(null,this.lastResponse,true); // notificar que es por timeout
			//}
			response_status=this.RESPONSE_COMPLETE;
			response_check(null);
			//timerResponse.stop(); // detener timer
			//timerResponse.reset(); // volver a dejar tiempo antes de nuevo timeout
			//timerResponse.start();
			//response_status=this.RESPONSE_IDLE; // esperar proxima peticion de respuesta
			// es bueno vaciar el buffer (por si quedan restos)
			//this.com.reset();
			
			if (console!=null) console.comando_disconnect(null);
		}
		
		public function keepAlive_check(e:Event) {
			if (response_status==this.RESPONSE_IDLE) {
				test();
			}
		}
		
		public function ttrace(s:String="") {
			 if (console!=null) console.ttrace("MoCo ::: "+s);
		}


	}
	
}
