package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.desktop.NativeApplication;
	import flash.ui.Keyboard;
	import flash.events.KeyboardEvent;
	import flash.events.MouseEvent;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.text.TextField;
	import flash.net.SharedObject;
	import flash.globalization.DateTimeFormatter;
	import flash.globalization.LocaleID;
	
	public class TimeLapseConsole extends MovieClip {
		
		public var com:TimeLapseMoCo;
		public var conectionPort:Number=1;
		public var conectionBaud:Number=115200;
		public var commandDelay:Number=1;
				
		public var lastCommand:Array=new Array();
		public var lastCommandIndex:Number=0;
		public var modeDebug:Boolean=false;
		public var flagSleeping:Boolean=false;
		public var responses:Array=new Array();	// Object command:String [response:Function] [result:String]
		// responseFunction(Object,timeout) => con los atributos indicados arriba
		public var timer:Timer;
		public var postSleep:Array=new Array();
		
		public const VERSION:String="0.12";
		
		public function TimeLapseConsole() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			
			output.text="";
			checkDebug.selected=modeDebug;
			
			input.text="";
			stage.focus=input;
			
			timer = new Timer(1000);
			timer.addEventListener(TimerEvent.TIMER,sleep_done);
			
			input.addEventListener(KeyboardEvent.KEY_DOWN, kdown);
			input.addEventListener(KeyboardEvent.KEY_UP, kup);
			bEnviar.addEventListener(MouseEvent.CLICK, bEnviarClick);
			bVaciar.addEventListener(MouseEvent.CLICK, bVaciarClick);
			checkDebug.addEventListener(MouseEvent.CLICK, checkDebugChange);
			bStop.addEventListener(MouseEvent.CLICK, bStopClick);
			bPlay.addEventListener(MouseEvent.CLICK, bPlayClick);
			bPause.addEventListener(MouseEvent.CLICK, bPauseClick);
			
			// crear objeto conexion
			com=new TimeLapseMoCo();
			com.setConsole(this);
			com.setResponseFuncion(response_received);
		}
		
		public function _delete() {
			timer.removeEventListener(TimerEvent.TIMER,sleep_done);
			timer.stop();
			this.com._delete();
		}
		
		public function isConnected():Boolean {
			if (this.com!=null)	return this.com.isConnected();
			else return false;
		}
				
		public function bVaciarClick(e:MouseEvent=null) {
			parserCommand("clear");
		}
				

		public function checkDebugChange(e:Event=null) {
			modeDebug=!modeDebug;
			checkDebug.gotoAndStop((modeDebug)?"on":"off");
			stage.focus=input;
		}
		
		public function bStopClick(e:Event=null) {
			parserCommand("stop");
			//comando_stop(null);
		}
		
		public function bPlayClick(e:Event=null) {
			parserCommand("start");
			//comando_start(null);
		}
		
		public function bPauseClick(e:Event=null) {
			parserCommand("pause");
			//comando_pause(null);
		}
		
		public function kdown(e:KeyboardEvent=null) {
			if (e.keyCode==Keyboard.ENTER) execInput();
			if (e.keyCode==Keyboard.UP && lastCommand.length>0) {
				lastCommandIndex++;
				if (lastCommandIndex>lastCommand.length) lastCommandIndex=lastCommand.length;
				input.text=lastCommand[lastCommand.length-lastCommandIndex];		
			}
			if (e.keyCode==Keyboard.DOWN) {
				lastCommandIndex--;
				if (lastCommandIndex<0) lastCommandIndex=0;
				if (lastCommandIndex>0)
					input.text=lastCommand[lastCommand.length-lastCommandIndex];
				else
					input.text="";
			}
		}
		
		public function kup(e:KeyboardEvent=null) {
				//stage.focus=input.textField;
				if (e.keyCode==Keyboard.UP || e.keyCode==Keyboard.DOWN)
					input.setSelection(input.text.length,input.text.length);
		}
		
		public function bEnviarClick(e:MouseEvent=null) {
			if (input.text.length>0) execInput();
			stage.focus=input;
		}
		
		
		public function execInput() {
			var line:String=input.text;
			input.text="";
			
			if (line!="") { // ignorar lineas vacias
				var re1:RegExp = /^\s*#|^\s*$/;
				if (re1.test(line)) return; // ignorar comentarios
				
				lastCommand.push(line);lastCommandIndex=0;
				parserCommand(line);
			}
		}
		
		public function parserCommand(line:String=null, responseFunction:Function=null):Boolean {
			if (flagSleeping) {
				postSleep.push(line);
				return true;
			} else {
				var lineparams:Array=line.split(" ");
				var command:String=lineparams.shift();
				var re1:RegExp = /^\s*#|^\s*$/;
				if (re1.test(command)) return false; // ignorar comentarios
				command=getAlias(command);
				console(">>> "+line);
				var getResponse:Boolean=true;
				switch (command) {
					case "exit":
						getResponse=comando_exit(lineparams);
						getResponse=false;
					break;
					case "help":
						getResponse=comando_help(lineparams);
						getResponse=false;
					break;
					case "sleep":
						getResponse=comando_sleep(lineparams);
						getResponse=false;
					break;
					case "debug":
						getResponse=comando_debug(lineparams);
						getResponse=false;
					break;
					case "clear":
						getResponse=comando_clear(lineparams);
						getResponse=false;
					break;
					case "set_port":
						getResponse=comando_set_port(lineparams);
						getResponse=false;
					break;
					case "set_baud":
						getResponse=comando_set_baud(lineparams);
						getResponse=false;
					break;
					case "timeout":
						getResponse=comando_timeout(lineparams);
						getResponse=false;
					break;
					case "command_delay":
						getResponse=comando_commandDelay(lineparams);
						getResponse=false;
					break;
					case "connect":
						getResponse=comando_connect(lineparams);
						getResponse=false;
					break;
					case "disconnect":
						getResponse=comando_disconnect(lineparams);
						getResponse=false;
					break;
					case "start":
						getResponse=comando_start(lineparams);
					break;
					case "stop":
						getResponse=comando_stop(lineparams);
					break;
					case "pause":
						getResponse=comando_pause(lineparams);
					break;
					case "test":
						getResponse=comando_test(lineparams);
					break;
					case "set_motor":
						getResponse=comando_set_motor(lineparams);
					break;
					case "set_camera":
						getResponse=comando_set_camera(lineparams);
					break;
					case "move":
						getResponse=comando_move(lineparams);
					break;
					case "echo":
						getResponse=comando_echo(lineparams);
						getResponse=false;
					break;
					case "load":
						getResponse=comando_load(lineparams);
						getResponse=false;
					break;
					case "action":
						getResponse=comando_action(lineparams);
					break;
					case "keyframe":
						getResponse=comando_keyframe(lineparams);
					break;
					case "home":
						getResponse=comando_home(lineparams);
					break;
					case "interval":
						getResponse=comando_interval(lineparams);
					break;
					case "stepper":
						getResponse=comando_stepper(lineparams);
					break;
					case "status":
						getResponse=comando_status(lineparams);
					break;
					case "shoot":
						getResponse=comando_shoot(lineparams);
					break;
					case "kill":
						getResponse=comando_kill(lineparams);
					break;
					case "ramp":
						getResponse=comando_ramp(lineparams);
					break;
					case "exp_mod":
						getResponse=comando_exp_mod(lineparams);
					break;
					case "alt":
						getResponse=comando_alt(lineparams);
						getResponse=false;
					break;
					case "version":
						getResponse=comando_version(lineparams);
						getResponse=false;
					break;
					default:
						console("-- command not valid --");
						getResponse=false;
					break;
				}
				if (getResponse) { // si se necesita esperar la respuesta...
					responses.push({command:line, response:responseFunction}); // que comando, y a quien informar con la respuesta
				}
				return getResponse; // devolver si se espera respuesta o no hace falta
			}
		}
		
		public function response_received(r:String=null, timeout:Boolean=false) {
			if (responses.length>0) { // si teniamos respuestas en espera
				var response:Object = responses.shift() as Object;
				response.result=r;
				console("[  "+response.command+"  =  "+response.result+"  ]");//: +response.response);
				if (response.response!=null) response.response.call(this,response,timeout);
			}
			if (timeout) {
				// timeout, se cancelan todas las respuestas que se esperasen
				while (responses.length>0) {
					var rr:Object=responses.shift() as Object;
					rr.result=r; // mensaje de timeout
					console("[  "+rr.command+"  =  "+rr.result+"  ]");//: +response.response);
					if (rr.response!=null) rr.response.call(this,rr,timeout);
				}
				// el buffer debe quedar vacio
				responses=new Array();
			}
		}
		
				
		public function ttrace(texto:String="") {
			trace(texto);
			if (modeDebug) {
				console("DBG: "+texto);
			}
		}
		
		public function console(texto:String="") {
			var timestamp:Date=new Date();
			var tf:DateTimeFormatter=new DateTimeFormatter( LocaleID.DEFAULT);
			tf.setDateTimePattern("HH:mm:ss");
			output.appendText("["+tf.format(timestamp)+"]   "+texto+"\n");
			output.verticalScrollPosition=output.maxVerticalScrollPosition;
			var p:TimeLapseApp = parent as TimeLapseApp;
			if (p!=null) p.lastLog.text=texto;
		}
		
		//---------------------------------------- COMANDOS ----------------------
		
		//------------  get ALIAS  ----
		public function getAlias(command:String):String {
			var index:int=alias_name.indexOf(command.toLocaleLowerCase());
			if (index>-1) command=alias_cmd[index];
			return command;
		}
		public var alias_name:Array=["h","?","verbose","port","c","quit","q","int","key",
									 "act","motor","camera","s","stat","cam","baud"];
		public var alias_cmd:Array=["help","help","debug","set_port","connect","eixt","exit","interval","keyframe",
									 "action","set_motor","set_camera","status","status","camera","set_baud"];
		
		//---------------------------------------- HELP ----------------------
		public function comando_help(lineparams:Array):Boolean {
			var comando:String=lineparams.shift();
			if (comando==null) comando="help";
			var indice:int = help_commands.indexOf(comando);
			//ttrace("indice de la ayuda: "+indice);
			if (indice>=0) console(help_textos[indice]);
			else console("help command not valid");
			console(); // salto de linea final
			return false;
		}
		public var help_commands:Array=["help","exit","sleep","port","debug","connect","load",
										"set_motor","set_camera","start","stop","pause","home",
										"interval","keyframe","action","move","echo","alt",
										"status","shoot","kill","stepper","ramp","exp_mod",
										"version","scripting","repeat","general","set_baud","timeout","command_delay"];
		public var help_textos:Array=[
"Available commands:\n"+   
"help, version, exit, echo, sleep, port, debug(clear), connect(disconnect), load, \n"+
"set_baud, timeout, command_delay \n"+
"set_motor, set_camera, interval, kill, keyframe, action, home, \n"+
"move, start, stop, pause, status, shoot, stepper, ramp, exp_mod \n"+
"scripting, repeat, general \n"+
"\n"+
"For help with a specific command, type 'help <command>' \n"+
"For general information, type 'help general'"
, //-------------------------------------------------------------------
"exit\n"+
"  \n"+
"  Exits program."
, //-------------------------------------------------------------------
"sleep <seconds>\n"+
"  \n"+
"  Sleep for a given number of seconds.\n"+
"  \n"+
"  Note: this only sleeps within the Slim program, the\n"+
"  TimeLapse Engine is unaffect.  This command is particularly\n"+
"  useful only within scripts."
, //-------------------------------------------------------------------
"port <name>\n"+
"  \n"+
"  Sets serial port to use.\n"+
"  \n"+
"  <name> is the name of the port.\n"+
"  For Windows use format 'COMx', and for Linux/OSX use format '/dev/comxx'.\n"+
"  Example:\n"+
"  > port COM9"
, //-------------------------------------------------------------------
"debug <value> \n"+
"  \n"+
"  Turn on or off debugging output.\n"+
"  \n"+
"  <value> = 1 turns on debugging\n"+
"  <value> = 0 turns off debugging."
, //-------------------------------------------------------------------
"connect\n"+
"	\n"+
"  Connects to the OpenMoco engine, via the Serial port as set\n"+
"  using 'port'.  If the port command has not been used to set\n"+
"  the serial port before calling connect, an error will be\n"+
"  generated."
, //-------------------------------------------------------------------
"load <file>\n"+
"	\n"+
"  Loads a file containing any supported commands, one per line,\n"+
"  and executes it as a script.  The load command works either\n"+
"  in prompt mode, or from a file already loaded.\n"+
"  For more information about scripting, see 'help scripting'\n"+
"  \n"+
"  Examples:\n"+
"  	> load /tmp/foo.slim\n"+
"	> load c:/scripts/test.slim\n"+
"	\n"+
"	  -- note that in windows, we can use forward slashes\n"+
"	     as well as back slashes."
, //-------------------------------------------------------------------
"set_motor <motor> <parameter> [arguments...]\n"+
"    motor <motor> <parameter> [arguments...]\n"+
"	\n"+
"  Sets a specified parameter for a given motor. \n"+
"  Motor is an integer, from 0 to 3.\n"+
"  \n"+
"  The following parameters are provided:\n"+
"  	steps <count>\n"+
"		# of steps to take between exposures\n"+
"		at maximum speed.\n"+
"		\n"+
"	max_step <count>\n"+
"		maximum # of steps to move given motor \n"+
"		axis.\n"+
"		\n"+
"	ramp <rate>\n"+
"		linear ramp up/down rate for moving up\n"+
"		to maximum distance between exposures.\n"+
"		\n"+
"		This setting determines how fast the given\n"+
"		motor axis moves up to maximum speed.  An\n"+
"		integer rate is the number of exposure \n"+
"		cyrcles to use to ramp up to full speed.\n"+
"		For example, a <rate> of 100 would cause the\n"+
"		motor axis to ramp up and down from 0 to <count>\n"+
"		steps during the course of 100 exposures.\n"+
"  \n"+
"	dir <direction>\n"+
"		sets direction, either 0 or 1.\n"+
"		\n"+
"	enable\n"+
"		enables the given motor axis\n"+
"		\n"+
"	disable\n"+
"		disables the given motor axis\n"+
"		\n"+
"	home\n"+
"		sets current motor axis position as home.\n"+
"		You may later ask the motor to return to this\n"+
"		position by using the 'home' command.\n"+
"		\n"+
"	backlash <steps>\n"+
"		sets backlash compensation. Takes an extra\n"+
"		<steps> steps the first time it moves the \n"+
"		axis after a direction change.\n"+
"		\n"+
"  Examples:\n"+
"  	> set_motor 0 home\n"+
"		sets the current position of motor axis 0 as \n"+
"		home\n"+
"	> motor 1 max_step 50000\n"+
"		sets the maximum number of steps for motor axis\n"+
"		1 as 50,000 steps.  Note that 'motor' is short-hand\n"+
"		for 'set_motor'."
, //-------------------------------------------------------------------
"set_camera <parameter> [arguments...]\n"+
"    camera <parameter> [arguments...]\n"+
"	\n"+
"  Sets a specified parameter for the camera. \n"+
"  \n"+
"  The following parameters are provided:\n"+
"  	cycle <seconds>	\n"+
"		set the interval time between shots, in seconds.		\n"+
"	exposure <milliseconds>	\n"+
"		set the exposure, or shutter trigger, time in\n"+
"		milliseconds.	\n"+
"	tap <milliseconds>	\n"+
"		set pre-focus-tap time in milliseconds. Pre-focus\n"+
"		tap determines how long to trigger the focus line\n"+
"		on the camera remote before triggering the shutter.\n"+
"		This can be used to focus the camera, or wake it up\n"+
"		in certain models.	\n"+
"	shots <count>	\n"+
"		set maximum # of shots to take		\n"+
"	post <milliseconds>	\n"+
"		set post exposure delay in milliseconds. Post exposure\n"+
"		is useful when exposure is controlled by the camera, and\n"+
"		you only use the engine to trigger the shutter.  In this\n"+
"		case you would set the exposure time in the minimum\n"+
"		number of milliseconds required to trigger the camera,\n"+
"		and post to a safe amount of time to wait after exposure.\n"+
"	focus <flag>	\n"+
"		turn on or off the focus line engaged w/ shutter.  If this\n"+
"		is on, the focus line will be connected when the shutter line\n"+
"		is connected.  This is essential for some cameras, including \n"+
"		some made by Nikon. Use 1 for the flag to turn it on, and 0\n"+
"		for the flag to turn it off.		\n"+
"	on	\n"+
"		enable camera, it is off by default		\n"+
"	off	\n"+
"		disable camera, it is off by default	\n"+
"	repeat <count>	\n"+
"		enable repeat of camera exposure every cycle\n"+
"		setting to 0 turns off camera repeat, otherwise\n"+
"		camera exposure repeats <count> every cycle.  you\n"+
"		can use this to trigger multiple exposures one\n"+
"		after another, without having to affect your normal\n"+
"		program. the maximum count for this value is 255		\n"+
"		For more information, see 'help repeat'		\n"+
"	rep_home <flag>	\n"+
"		send the motors back to where they started after\n"+
"		a repeat cycle. to turn this feature on, set the\n"+
"		flag to 1, otherwise use 0 for <flag> to turn this\n"+
"		feature off.		\n"+
"		For more information, see 'help repeat'		\n"+
"	rep_act <index> <action id>	\n"+
"		cause an action to be called between exposures in\n"+
"		a repeat exposure cycle.  store an action to call\n"+
"		at <index>. The index may range from 0-3.\n"+
"		For more information, see 'help repeat'		\n"+
"	rep_com <index> <action id>	\n"+
"		cause an action to be called upon completiong of\n"+
"		a repeat exposure cycle.  store an action to call\n"+
"		at <index>. The index may range from 0-1.	\n"+
"		For more information, see 'help repeat'				\n"+
"		\n"+
"  Examples:\n"+  
"  	> set_camera exposure 100	\n"+
"		Sets exposure time to 1/10th second		\n"+
"	> camera shots 5000	\n"+
"		Maximum exposures is 5,000.  Note: 'camera' is\n"+
"		short-hand for 'set_camera.'"
, //-------------------------------------------------------------------
"start \n"+
"	 \n"+
"  Starts execution of the current program, or resumes from \n"+
"  pause."
, //-------------------------------------------------------------------
"stop \n"+
"	 \n"+
"  Completely stops execution of the current program. You may \n"+
"  not resume without first re-adding any keyframes or actions."
, //-------------------------------------------------------------------
"pause \n"+
"	 \n"+
"  Pauses execution of the current program. You may resume from \n"+
"  the current point using the 'start' command."
, //-------------------------------------------------------------------
"home <motor> \n"+
"	 \n"+
"  Immediately sends the given motor axis to the home position. \n"+
"  If no home position has been set, it will move to the position \n"+
"  where it was when the program began.  \n"+
"   \n"+
"  Motor is an integer, from 0 to 3. \n"+
"  For setting the home position for a given motor \n"+
"  axis, see the set_motor command."
, //-------------------------------------------------------------------
"interval <seconds> \n"+
"	 \n"+
"  Sets the interval time between exposures, in seconds. \n"+
"   \n"+
"  Equivalent to 'set_camera cycles <seconds>'."
, //-------------------------------------------------------------------
"keyframe <type> <keyframe index> [arguments] \n"+
"	 \n"+
"  Adds or overwrites a keyframe at a given index. \n"+
"   \n"+
"  A keyframe indicates when to run an action.  Keyframes \n"+
"  can be associated with motor steps taken, camera \n"+
"  shots fired, or program time elapsed. \n"+
"   \n"+
"  An action associated with a keyframe is executed \n"+
"  whenever the event that it is referencing has \n"+
"  passed.  This also means that they can be set \n"+
"  for an event that has already occurred, and they \n"+
"  will trigger on the next event of that type.  For  \n"+
"  example, one can set a keyframe to trigger at 1 \n"+
"  camera exposure, half way through their program,  \n"+
"  and it will trigger on the next shot. \n"+
"   \n"+
"  You may store up to 16 keyframes of each type, and \n"+
"  they are indexed starting with 0, from 0-15.  \n"+
"   \n"+
"  Once a keyframe has triggered, it is deleted on the \n"+
"  engine and the index may be re-used.  If you store \n"+
"  a new keyframe at the location of a previous  \n"+
"  keyframe, it will overwrite the existing one. \n"+
"   \n"+
"  There are three primary types of keyframe: \n"+
"  camera : \n"+
"  		Provide the number of shots to trigger the keyframe,  \n"+
"		and the action id (see 'help action') to call \n"+
"		when the keyframe is triggered.		 \n"+
"		Example: 	 \n"+
"			Set keyframe at camera keyframes index 5 \n"+
"			on 5,000 shots, execute action 0			 \n"+
"		> keyframe camera 5 5000 0 \n"+
"		 \n"+
"  motor :  \n"+
"  		Provide the number of steps to trigger the keyframe, \n"+
"		the action id to call when the keyframe is triggered, \n"+
"		and the motor number (0-3) to reference for the \n"+
"		keyframe.		 \n"+
"		Example:		 \n"+
"			Set keyframe at motor keyframes index 0, \n"+
"			on 5,000 steps by motor 3, execute action 1		 \n"+	
"		> keyframe motor 0 5000 1 3 \n"+
"		 \n"+
"  time :   \n"+
"  		Provide the number of mS run time to trigger the \n"+
"		keyframe, and the action id to call when the \n"+
"		keyframe is triggered."
, //-------------------------------------------------------------------
"action <type> <action index> [arguments] \n"+
"	 \n"+
"  Adds or overwrites an action at a given index. \n"+
"   \n"+
"  An action can be called by one or more keyframes, it \n"+
"  provides a means for triggering changes in the program \n"+
"  execution while its running. An action may only be  \n"+
"  called via a keyframe.  \n"+
"   \n"+
"  You may store up to sixteen actions, and they are located \n"+
"  via the action index, an integer value from 0 to 15 If you \n"+
"  supply an index that you have already used, you will over- \n"+
"  write the existing action entry. \n"+
"   \n"+
"  There are three primary types of actions: camera, motor, and  \n"+
"  program control.   \n"+
" \n"+
"  camera action types: \n"+
"    enable		 \n"+
"	  Enables the camera	   \n"+
"	disable	 \n"+
"	  Disables the camera	   \n"+
"	interval <time>	 \n"+
"	  Set interval time	   \n"+
"	exposure <value>	 \n"+
"	  Set exposure time to <value>, 1 to 65,536	   \n"+
"	exp_mult <multiplier>	 \n"+
"	  Multiply exposure time by <multiplier>, 1 to 65,536	   \n"+
" \n"+
"  motor action types:   \n"+
"      -- note: every motor command accepts a direction \n"+
"	           argument. You can use this to combine a \n"+
"			   direction change with any given motor \n"+
"			   action.		    \n"+
"	   <direction> is specified as an integer, with \n"+
"				   a value from 0-3.  The meanings of these values:			    \n"+
"			   0 = set motor dir to 0 \n"+
"			   1 = set motor dir to 1 \n"+
"			   2 = invert motor direction \n"+
"			   3 = do not change motor direction		   		 \n"+
"	  -- note: step arguments below have a value from 1-65,536	   \n"+
"    enable <motor> <direction>	 \n"+
"	  Enables <motor> for motion in given <direction>. Direction \n"+
"	  is supplied as either 0 or 1.  This action is also the \n"+
"	  means by which you would change direction only on a keyframe.	   \n"+
"	disable <motor> <direction>	 \n"+
"	  Disables <motor> for motion.  	 \n"+  
"	set_move <steps> <motor> <direction>	 \n"+
"	  Sets # of steps between shots for a given <motor>.	   \n"+
"	move <steps> <motor> <direction>	 \n"+
"	  Move <motor> <steps> in the given direction	   \n"+
"	ramp <motor>	 \n"+
"	  Trigger a down-ramp by the specified <motor> at the next \n"+
"	  available opportunity.  This ramp is the same as would  \n"+
"	  normally be executed as a the given motor axis began to \n"+
"	  approach its maximum step count.  Use this action type \n"+
"	  to trigger an axis to ramp down and stop when a keyframe \n"+
"	  is reached.	   \n"+
"	set_dir <steps> <motor> <direction>	 \n"+
"	  Set the direction for the given motor.  Note that <steps> \n"+
"	  is an ignored, but required, argument.	   \n"+
"   \n"+
"  program action types:   \n"+
"    stop \n"+
"	  Stop program	   \n"+
"	pause	 \n"+
"	  Pause program	   \n"+
" \n"+
"  Examples:  \n"+
"  	> action camera 0 disable	 \n"+
"		action index 0 = disable camera	 \n"+
"	> action motor 1 set_move 200 0 1	 \n"+
"		action index 1 = set motor zero to move 200 \n"+
"		steps, at max rate, between shots and go in  \n"+
"		direction 1	 \n"+
"	> action program 2 pause	 \n"+
"		action index 2 = pause program		 \n"+
"	> action camera 3 exp_mult 2 \n"+
"		action index 3 = multiple camera exposure 2x"
, //-------------------------------------------------------------------
"move <motor> <direction> <steps>\n"+
"  \n"+
"  Moves given motor a specified number of steps\n"+
"  in the provided direction.\n"+
"  \n"+
"  Motor is an integer, from 0-3.\n"+
"  Direction is either 0 or 1."
, //-------------------------------------------------------------------
"echo <word> <word> <word> ...\n"+
"	\n"+
"  Prints back some words to the screen.  Used when scripting."
, //-------------------------------------------------------------------
"alt"
, //-------------------------------------------------------------------
"status <parameter> [motor] \n"+
"stat   <parameter> [motor] \n"+
"s      <parameter> [motor] \n"+
"	 \n"+
"  Queries the engine and returns the value of the given \n"+
"  parameter. \n"+
"   \n"+
"  For the following parameters, only the parameter name \n"+
"  need be supplied: \n"+
"    version \n"+
"		serial API version \n"+
"	running \n"+
"		whether the engine is currently running \n"+
"	time \n"+
"		current run time (ms) \n"+
"	shots \n"+
"		frames taken in program execution \n"+
"	interval \n"+
"		current interval time \n"+
"	exposure \n"+
"		current exposure length \n"+
"	post \n"+
"		current post-exposure delay \n"+
"	exposing \n"+
"		camera currently exposing \n"+
"   \n"+
"  For the following parameters, you must also specify \n"+
"  a motor # (0-3): \n"+
"  	motor <motor> \n"+
"		motor enabled for <motor> \n"+
"	dir <motor> \n"+
"		current direction (0,1) \n"+
"	moved <motor> \n"+
"		total steps moved \n"+
"	home <motor> \n"+
"		distance from home (signed) \n"+
"	end <motor> \n"+
"		distance from end (signed) \n"+
"	max <motor> \n"+
"		maximum steps \n"+
"	ramp <motor> \n"+
"		ramp rate \n"+
"	backlash <motor> \n"+
"		backlash comp. step amount \n"+
"		 \n"+
"  Examples: \n"+
"  	> status moved 1 \n"+
"		Determine how many steps motor 1 has \n"+
"		moved during the program		 \n"+
"	> stat shots	 \n"+
"		Report how many shots have been taken in \n"+
"		the program cycle"
, //-------------------------------------------------------------------
"shoot <mS> \n"+
"	 \n"+
"  Fires a shot immediately (exposes the camera) for \n"+
"  the given number of milliseconds."
, //-------------------------------------------------------------------
"kill <on/off> \n"+
"	 \n"+
"  Engages or disengages the motor kill function, which \n"+
"  puts the stepper drivers to sleep between movements \n"+
"  to save power.  Use on or off as an \n"+
"  argument. \n"+
"   \n"+
"  Examples:   \n"+
"  	> kill on \n"+
"		Engage motor kill function	 \n"+
"	> kill off \n"+
"		Disengage motor kill function."
, //-------------------------------------------------------------------
"stepper <param> <value>\n"+
"	\n"+
"  Controls stepper parameters.  Allows you to configure how\n"+
"  the engine controls stepper motors.\n"+
"  \n"+
"  The following parameters are provided:\n"+
"  	min_stp <value>\n"+
"		Set the minimum delay between steps, in\n"+
"		microseconds\n"+
"	max_stp <value>\n"+
"		Set the maximum delay between steps, in\n"+
"		microseconds\n"+
" \n"+
" Example:\n"+
" 	> stepper min_stp 250"
, //-------------------------------------------------------------------
"ramp <motor>\n"+
"	\n"+
"  Causes given motor to begin down ramp, if currently moving.\n"+
"  \n"+
"  Motor is an integer, from 0-3."
, //-------------------------------------------------------------------
"exp_mod <value>\n"+
"	\n"+
"  Sets the exposure action modifier value.\n"+
"  \n"+
"  The exposure action modifier is a divisor used to reduce the\n"+
"  exposure multiplier value when used in an action.  That is,\n"+
"  if you wish to increase the exposure value by 10%, you would\n"+
"  create an action that multiplied exposure value by 1, and\n"+
"  set the exposure action modifier to 10.  Resulting in the\n"+
"  action multiplying exposure time by 0.1.\n"+
"  \n"+
"  Valid values range from 1-65,536."
, //-------------------------------------------------------------------
"version\n"+
"  \n"+
"  Prints program version number. No arguments.\n"+
"  \n"+
"  Note: Can not be run in scripting mode."
, //-------------------------------------------------------------------
"scripting"
, //-------------------------------------------------------------------
"  The camera repeat function allows you to take multiple\n"+
"  exposures at each point in the camera cycle.  The \n"+
"  repeat function is enabled and controlled by the \n"+
"  set_camera parameters 'repeat', 'rep_home', 'rep_act', \n"+
"  and 'rep_com'.  \n"+
"  \n"+
"  If you set a repeat count to be greater than zero, \n"+
"  every time the camera exposes during normal program \n"+
"  execution (i.e. every time the interval is elapsed and \n"+
"  the camera is fired while running), the exposure will \n"+
"  be repeated that many times.  In and of its self, it can \n"+
"  be used trigger bracketing on-camera, or other multiple \n"+
"  exposure needs.   \n"+
"   > set_camera repeat 5 \n"+
"	  Take a total of six shots every cycle (repeat \n"+
"	  the cycle exposure five times)   \n"+
"	> set_camera repeat 0 \n"+
"	  Turn off the repeat cycle (its off by default) \n"+
"	     \n"+
"  When any exposure is made during the repeat cycle, \n"+
"  the camera post exposure delay is applied after the \n"+
"  exposure.  Exposures that are part of the repeat cycle \n"+
"  do not increment the shot counter - that is, they dont \n"+
"  count towards keyframes - only normal shots do. \n"+
"   \n"+
"  You may also specify up to four actions to be run \n"+
"  between the exposures in the repeat cycle.  All of \n"+
"  the (up to) four actions you specify are run between \n"+
"  shots.  They are are run before the first repeated shot \n"+
"  in the cycle, but not after the last. \n"+
"    > action motor 1 move 150 0 1 \n"+
"	  Set an action to move motor #0 150 \n"+
"	  steps in the 1 direction   \n"+
"    > set_camera rep_act 0 1 \n"+
"	  Store action ID 1 at position zero to be \n"+
"	  called between repeat cycles.  Note: \n"+
"	  action id 0 cannot be used. \n"+
"   \n"+
"  If any of the actions you call cause one or more motor  \n"+
"  axes to be moved, you may specify that all motor axes \n"+
"  should return back to their starting positions, before \n"+
"  the actions in the repeat cycle were called.  This  \n"+
"  functionality is controlled by the 'rep_home' set_camera \n"+
"  parameter. \n"+
"    > set_camera rep_home 1 \n"+
"	  Send motors back to their starting point after  \n"+
"	  a cycle \n"+
"    > set_camera rep_home 0 \n"+
"	  Leave motors where they lay \n"+
"	 \n"+
"  Note: if any action causes your motor to change the \n"+
"  direction it would normally operate in between cycles, \n"+
"  it will be reset back to the programmed direction after \n"+
"  the actions are executed - whether or not rep_home \n"+
"  is set. \n"+
"   \n"+
"  The use of actions between camera cycles can be used to  \n"+
"  achieve panoramic photos, stereoscopic timelapses, or to  \n"+
"  modify exposure time for bulb-controlled HDR shooting,  \n"+
"  to name a few uses. \n"+
"   \n"+
"  Finally, you may set up to two actions to be performed \n"+
"  after the cycle completes.  This is facilitated by the \n"+
"  'rep_com' command. \n"+
"   \n"+
"  Example workflow: \n"+
"   > camera on \n"+
"	> camera cycle 3 \n"+
"	> camera exposure 80 \n"+
"	> camera post 200 \n"+
"	> camera repeat 2 \n"+
"		Store an action to use...  \n"+
"		Note: cannot use action id 0 here. \n"+
"	> action motor 1 move 150 0 1 \n"+
"	> camera rep_act 0 1 \n"+
"		Store action id 1 in position 0 \n"+
"	> start"
, //-------------------------------------------------------------------
"OpenMoco Slim is a basic, textual user-interface for communicating with \n"+
"  an OpenMoco Timelapse Engine.  It provides all configuration capabilites \n"+
"  of the timelapse engine, and full control over program execution to any \n"+
"  serially-connected computer or netbook.   \n"+
"   \n"+
"  You can either run slim in an interactive mode (the default), entering \n"+
"  one command at a time, through pre-recorded scripts, or any combination \n"+
"  of the two. For help with scripting, run the command 'help scripting'. \n"+
"   \n"+
"  The basic workflow for using OpenMoco slim is as follows: \n"+
"   \n"+
"  1: Set serial port \n"+
"  	> port COM9 \n"+
"	 \n"+
"  2: Connect \n"+
"  	> connect \n"+
"	 \n"+
"  3: Set up motors \n"+
"  	> set_motor 0 dir 1 \n"+
"	> set_motor 0 steps 50 \n"+
"	> set_motor 0 ramp 100 \n"+
"	> set_motor 0 enable \n"+
" \n"+
"  4: Set up camera \n"+
"  	> interval 2 \n"+
"	> set_camera exposure 250 \n"+
"	> set_camera shots 5000 \n"+
"	> set_camera on \n"+
"	 \n"+
"  5: Add any actions or keyframes \n"+
"  	See 'help action', 'help keyframe' or http://openmoco.org/ \n"+
"	for more information on keyframes/actions. \n"+
"	 \n"+
"  6: Start program \n"+
"  	> start \n"+
"   \n"+
"  Note that you can change any parameter while the program is running \n"+
"  on the OpenMoco engine, and it will take effect at the next available \n"+
"  opportunity. This allows you to alter exposure time, change motor movement \n"+
"  rate, start or stop motors, etc. without stopping overall program  \n"+
"  execution.  You may also use this capability to overwrite actions or \n"+
"  keyframes, or even replace ones that have already been used."
, //-------------------------------------------------------------------
"set_baud <baud>\n"+
"  \n"+
"  Sets serial port baudrate to use.\n"+
"  \n"+
"  <baud> is the baudrate of the port.\n"+
"  Must match the internal baudrate on the hardware side.\n"+
"  Example:\n"+
"  > set_baud 115200"
, //-------------------------------------------------------------------
"timeout <time>\n"+
"  \n"+
"  Sets max time to wait for a hardware response.\n"+
"  \n"+
"  <time> is the number of seconds to wait.\n"+
"  After that time, if no response arrived, it will be set to 'disconnected'\n"+
"  Example:\n"+
"  > timeout 10"
, //-------------------------------------------------------------------
"command_delay <time>\n"+
"  \n"+
"  Sets time to wait between consecutive commands sending to hardware.\n"+
"  \n"+
"  <time> is the number of seconds of delay between commands.\n"+
"  It is used internally when multiple commands are needed to send at once.\n"+
"  Example:\n"+
"  > command_delay 0.5"
									  ];
									  
		//---------------------------------------- SLEEP ----------------------
		public function comando_sleep(lineparams:Array):Boolean  {
			var timeString:String=lineparams.shift();
			var time:Number=Number(timeString);
			if (time>0) {
				ttrace("Sleeping "+time);
				flagSleeping=true;
				timer.stop();
				timer.delay=time*1000;
				timer.start();
			}
			return false;
		}
		public function sleep_done(e:Event=null) {
			if (flagSleeping) {
				ttrace("sleeping done");
				console(); // salto de linea final
				flagSleeping=false;
			}
			if (postSleep.length>0) {
				timer.delay=1;
				parserCommand(postSleep.shift());
			} else {
				timer.stop();
			}
		}
		
		//---------------------------------------- DEBUG ----------------------
		public function comando_debug(lineparams:Array):Boolean  {
			var debugValueString:String=lineparams.shift();
			if (debugValueString!=null) {
				var debugValue:Boolean=(debugValueString.toLowerCase()=="true");
				modeDebug=debugValue;
				checkDebug.gotoAndStop((modeDebug)?"on":"off");
				ttrace("Debug set to "+modeDebug);
			}
			return false;
		}
		public function comando_clear(lineparams:Array):Boolean  {
			//// Activar para vaciar el buffer de ordenes, al limpiar la consola
			//lastCommand=new Array();
			//lastCommandIndex=0;
			console();
			output.text="";
			stage.focus=input;
			return false;
		}
		
		//---------------------------------------- EXIT ----------------------
		public function comando_exit(lineparams:Array):Boolean  {
			var p:TimeLapseApp = parent as TimeLapseApp;
			if (p!=null) {
				p.cerrarApp();
				//p.dispatchEvent(new Event(Event.EXITING));
			}
			return false;
		}

		function onQuit(ret_obj, cb_obj, err_obj)
		{
			
			// Make sure the window is visible.
			//ssCore.Win.show();
			////var return_obj = ssCore.App.showMsgBox({icon:"question", buttons:"YesNo", defaultButton:"button2", prompt:"¿Salir de la Aplicacion?"});
			///if (return_obj.result=="YES")	{
			//	comando_disconnect(null);
			//	ssCore.App.forceQuit();
			//}
		} 
		
		//---------------------------------------- SET_PORT ----------------------
		public function comando_set_port(lineparams:Array):Boolean  {
			var portString:String=lineparams.shift();
			var port:Number=Number(portString);
			if (port>0) {
				ttrace("Set COM Port: "+port);
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.setPort(port);
			}
			return false;
		}
		
		//---------------------------------------- SET_BAUD ----------------------
		public function comando_set_baud(lineparams:Array):Boolean {
			var baudString:String=lineparams.shift();
			var baud:Number=Number(baudString);
			if (baud>0) {
				ttrace("set COM baudrate: "+baud);
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.setBaud(baud);
			}
			return false;
		}
		
		//---------------------------------------- set COMMANDDELAY ----------------------
		public function comando_commandDelay(lineparams:Array):Boolean {
			var delayString:String=lineparams.shift();
			var delay:Number=Number(delayString);
			if (delay>0) {
				ttrace("set Command Delay (seconds) to "+delay);
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.setCommandDelay(delay); // recordar valor para futuras sesiones
			}
			return false;
		}

		//---------------------------------------- set TIMEOUT ----------------------
		public function comando_timeout(lineparams:Array):Boolean {
			var timeoutString:String=lineparams.shift();
			var timeout:Number=Number(timeoutString);
			if (timeout>0) {
				ttrace("set Timeout (seconds) to "+timeout);
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.setTimeout(timeout); // recordar valor para futuras sesiones
			}
			return false;
		}
		public function apply_timeout(timeout:Number) {
			this.com.setTimeout(timeout); // comenzar a usar timeout
		}

		//---------------------------------------- CONNECT ----------------------
		public function comando_connect(lineparams:Array):Boolean  {
			if (!(conectionPort>=0)) {
				console("Connect: No port defined.");
			} else if (!(conectionBaud>=0)) {
				console("Connect: No baudrate defined.");
			} else { // nueva conexion
				//if (com.isReady()) {
					if (com.connect(conectionPort,conectionBaud)) {
						console("connecting...");			
						// esperar a que intente conectarse
						var timeout:Timer=new Timer(1000,10);
						timeout.addEventListener(TimerEvent.TIMER,comando_connect_check);
						timeout.addEventListener(TimerEvent.TIMER_COMPLETE,comando_connect_timeout);
						timeout.start();
					} else {
						comando_connect_timeout(null);
						//ttrace("ERROR: The Serial (COM) plugin is not ready (not loaded)");
					}
				//} else ttrace("ERROR: The Serial (COM) plugin doesnt works");
			}
			return false;
		}
		
		public function comando_connect_check(e:TimerEvent) {
			if (this.com.isConnected()) {
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.getConection(true);
				console("Connect: Connected to Engine on port com:"+conectionPort+" (baudrate:"+conectionBaud+")");
				(e.target as Timer).stop();
			} else ttrace("...");
		}
		
		public function comando_connect_timeout(e:TimerEvent) {
			if (!this.com.isConnected()) {
				var p:TimeLapseApp = parent as TimeLapseApp;
				if (p!=null) p.getConection(false);
				console("ERROR: [connect] Could not connect to com"+conectionPort+" (baudrate:"+conectionBaud+")");
			}
			if (e!=null) (e.target as Timer).stop();
		}
		
		public function comando_disconnect(lineparams:Array):Boolean  {
			if (com.isConnected()) {
				com.disconnect();
				console("Disconnected");
			} else console("MUST BE CONNECTED TO DISCONNECT!");
			var p:TimeLapseApp = parent as TimeLapseApp;
			if (p!=null) p.getConection(false);
			return false;
		}
		
		//---------------------------------------- START, STOP, PAUSE ----------------------
		public function comando_start(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			ttrace("Starting Execution");
			if (null==com.start()) {
				console("ERROR: Could Not Start");
				console(com.error());
				return false;
			}
			return true;
		}
		public function comando_stop(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			ttrace("Stopping Execution");
			if (null==com.stop()) {
				console("ERROR: Could Not Stop");
				console(com.error());
				return false;
			}
			return true;
		}
		public function comando_pause(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			ttrace("Paussing Execution");
			if (null==com.pause()) {
				console("ERROR: Could Not Pause");
				console(com.error());
				return false;
			}
			return true;
		}
		
		//---------------------------------------- TEST ----------------------
		public function comando_test(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			ttrace("Keep-alive signal");
			if (null==com.test()) {
				console("ERROR: Conection lost");
				console(com.error());
				return false;
			}
			return true;
		}
		
		//---------------------------------------- SET_MOTOR ----------------------
		public function comando_set_motor(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[set_motor] ERROR: Not Enough Arguments");
   				return false;
 			}
			
			var motorString:String=lineparams.shift();
			var motor:Number=Number(motorString);
			if (motor>4) {
   				console("[set_motor] ERROR: Invalid Motor "+motor);
   				return false;
 			}
			var param1=lineparams.shift();
			var param2=lineparams.shift();
			if (com.set_motor(motor,param1,param2)==null) {
   				console(com.error());
   				return false;
 			}
   			ttrace("[set_motor] Set Motor "+motor+" '"+param1+"' => '"+param2+"'");
			return true;
		}	
		
		//---------------------------------------- SET_CAMERA ----------------------
		public function comando_set_camera(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[set_camera] ERROR: Not Enough Arguments");
   				return false;
 			}
			
			var param0:String=lineparams.shift();
			var param1=lineparams.shift();
			var param2=lineparams.shift();
			if (param0!=null) {
				switch (param0.toLowerCase()) {
					case "on":
					case "off":
						if (null==com.camera(param0))  {
					 		console(com.error());
							return false;
						} else
				   			ttrace("[set_camera] Set Camera Enable/Disable => '"+param0+"'");
					break;
					case "rep_act":
					case "rep_com":
						if (null==com.set_camera(param0,param1,param2)) {
	 						console(com.error());
	 						return false;
						} else
							ttrace("[set_camera] Set Camera "+param0+" => '"+param1+"' '"+param2+"'");
					break;
					default:
						if (null==com.set_camera(param0,param1)) {
							console(com.error());
							return false;
						} else
						ttrace("[set_camera] Set Camera "+param0+" => '"+param1+"'");
					break;
				}
			}
			return true;
		}
		
		//---------------------------------------- MOVE ----------------------
		// scr_move
		public function comando_move(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<2) {
   				console("[move] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:Number=lineparams.shift();
			var param1=lineparams.shift();
			var param2=lineparams.shift();
			if (null==com.move_motor(param0,param1,param2)) {
 				console(com.error() );
   				return false;
			}
 	  		ttrace("[move] Move Motor '"+param0+"', Dir '"+param1+"', Steps '"+param2+"'");
			return true;
		}
		
		//---------------------------------------- ECHO ----------------------
		// scr_echo		
		public function comando_echo(lineparams:Array):Boolean  {
  			console(lineparams.join(" "));
			return false;
		}
		
		//---------------------------------------- LOAD ----------------------
		// scr_load 
		public function comando_load(lineparams:Array):Boolean  {
			if (lineparams.length<1) {
   				console("[load] ERROR: Not Enough Arguments");
   				return false;
 			}
			var script_file:String=lineparams.shift();

			//var return_obj = ssCore.FileSys.readFile({path:"startdir://"+script_file});
			// LEER ARCHIVO DE TEXTO
			var return_obj:Object=new Object(); return_obj.success=false;
			
			if (!return_obj.success) {
				console("ERROR: Could not open script file "+script_file);
				return false;
			}
			
			ttrace("===== lanzando script...");
			var scriptLines:Array=String(return_obj.result).split(/\r?\n/);
			while (scriptLines.length>0) {
				var scriptLine:String=scriptLines.shift();
				parserCommand(scriptLine);
			}
			ttrace("===== fin del script =====");
			//  while(<TRFH>) {
			//	chomp;
			//	s/\r//g;
			//		# skip comments and blank lines
			//	next if(/^\s*#|^\s*$/);
			//	my $input = $_;
			//		# trim off trailing comments
			//	$input = $1 if(/^(.*)\s*#/);
			//	my @in_arr = split(/\s+/, $input);
			//	interpret_command(\@in_arr);
			//  }
			return false;
		}		
		
		//---------------------------------------- ACTION ----------------------
		// scr_act 
		public function comando_action(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<2) {
   				console("[action] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			var param1=lineparams.shift();
			var param2=lineparams.shift();
			var param3=lineparams.shift();
			var param4=lineparams.shift();
			var param5=lineparams.shift();
			
			 if (null==com.add_action(param0, param1,param2,param3,param4,param5)) {
				console(com.error() );
				return false;
			 }			 
			 ttrace("[action] Added action type '"+param0+"' at index '"+param1+"'"); 
			 return true;
		}
		
		//---------------------------------------- KEYFRAME ----------------------		
		// scr_key 
		public function comando_keyframe(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<2) {
   				console("[keyframe] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			var param1=lineparams.shift();
			var param2=lineparams.shift();
			var param3=lineparams.shift();
			var param4=lineparams.shift();
			
			 if (null==com.add_keyframe(param0, param1,param2,param3,param4)) {
				console(com.error() );
				return false;
			 }			 
			 ttrace("[keyframe] Added keyframe type '"+param0+"' at index '"+param1+"'"); 
			 return true;
		}
		
		//---------------------------------------- HOME ----------------------		
		// scr_home 		
		public function comando_home(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[home] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:Number=lineparams.shift();
			
			 if (null==com.motor_home(param0)) {
				console(com.error() );
				return false;
			 }			 
			 ttrace("[home] Sent motor '"+param0+"' home"); 
			 return true;
		}	

		//---------------------------------------- INTERVAL ----------------------		
		// scr_interval
		public function comando_interval(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[interval] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:Number=lineparams.shift();
			
			if (null==com.set_camera("cycle",param0)) {
				console(com.error() );
				return false;
			}			 
			ttrace("[interval] Sent camera cycle interval to '"+param0+"' seconds"); 
			return true;
		}

		//---------------------------------------- STEPPER ----------------------		
		// scr_step
		public function comando_stepper(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<2) {
   				console("[stepper] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			var param1=lineparams.shift();
			
			if (null==com.step_control(param0,param1)) {
				console(com.error() );
				return false;
			}			 
			ttrace("[stepper] Set step control param '"+param0+"' to '"+param1+"'"); 
			return true;
		}		
		
		//---------------------------------------- STATUS ----------------------		
		// scr_stat
		public function comando_status(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[status] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			var param1=lineparams.shift();
			
			var ret = com.get_status(param0,param1);
			if (ret==null) {
				console(com.error() );
				return false;
			} else {
				if (param1!=null)
					console(""+param0+", "+param1+" = "+ret);  
				else
					console(""+param0+" = "+ret);
			}
			return true
		}	
   
		//---------------------------------------- SHOOT ----------------------		
		// scr_shoot
		public function comando_shoot(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[shoot] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			
			if (null==com.shoot(param0)) {
				console(com.error() );  
				return false;
			}
			ttrace("[shoot] Triggered "+param0+" mS exposure"); 
			return true;
		}	
		
		//---------------------------------------- KILL ----------------------		
		// scr_kill
		public function comando_kill(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[kill] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:String=lineparams.shift();
			
			var flag = 0;
			if (param0.toLocaleLowerCase()=="on") flag=1;
			
			if (null==com.motor_kill(flag)) {
				console(com.error() );  
				return false;
			}
			ttrace("[kill] Turned "+param0+" motor kill");  
			return true;
		}
  
 		//---------------------------------------- RAMP ----------------------		
		// scr_ramp
		public function comando_ramp(lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[ramp] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:Number=lineparams.shift();
			
			if (null==com.ramp_motor(param0)) {
				console(com.error() );  
				return false;
			}
			ttrace("[ramp] Triggered ramp for motor #"+param0+" ");  
			return true;
		}	
		 
 		//---------------------------------------- EXP_MOD ----------------------		
		// scr_exp
		public function comando_exp_mod (lineparams:Array):Boolean  {
			if (!this.com.isConnected()) {console("MUST BE CONNECTED!");return false;}
			if (lineparams.length<1) {
   				console("[exp_mod] ERROR: Not Enough Arguments");
   				return false;
 			}
			var param0:Number=lineparams.shift();
			
			if (null==com.exposure_act_mod(param0)) {
				console(com.error() );  
				return false;
			}
			ttrace("[exp_mod] Set Exposure Action Modifier to '"+param0+"'");  
			return true;
		}	
 
 		//---------------------------------------- ALT ----------------------		
		// scr_alt
		public function comando_alt (lineparams:Array):Boolean  {
			console("[alt] Whoops. Guess you caught me being lazy. [as in the original 'console.pl']");  
			return false;
		}	
		
		//---------------------------------------- VERSION ----------------------		
		public function comando_version (lineparams:Array):Boolean  {
			console("   OpenMoco Slim v: "+VERSION);
			console("   User Interface   v: "+getAppVersion()); 
			return false;
		}	
		
		private function getAppVersion():String {
			var appXml:XML = NativeApplication.nativeApplication.applicationDescriptor;
			var ns:Namespace = appXml.namespace();
			var appVersion:String = appXml.ns::versionNumber[0];
			return appVersion;
		}
		
	}
	
}
