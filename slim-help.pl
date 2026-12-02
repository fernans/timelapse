%help = (
  
  'echo'	=> '
  
  	echo <word> <word> <word> ...
	
  Prints back some words to the screen.  Used when scripting.',
  
  
  'version' => '
  
  	version
  
  Prints program version number. No arguments.
  
  Note: Can not be run in scripting mode.',
  
  'move'	=> '
  
  	move <motor> <direction> <steps>
  
  Moves given motor a specified number of steps
  in the provided direction.
  
  Motor is an integer, from 0-3.
  
  Direction is either 0 or 1.
  ',

  'ramp'	=> '

	ramp <motor>
	
  Causes given motor to begin down ramp, if currently moving.
  
  Motor is an integer, from 0-3.',
  
  'exp_mod' => '
  
    exp_mod <value>
	
  Sets the exposure action modifier value.
  
  The exposure action modifier is a divisor used to reduce the
  exposure multiplier value when used in an action.  That is,
  if you wish to increase the exposure value by 10%, you would
  create an action that multiplied exposure value by 1, and
  set the exposure action modifier to 10.  Resulting in the
  action multiplying exposure time by 0.1.
  
  Valid values range from 1-65,536.',

  
  
  'exit'	=> '
  
  	exit
  
  Exits program.',
  
  'sleep'	=> '
  
  	sleep <seconds>
  
  Sleep for a given number of seconds.
  
  Note: this only sleeps within the Slim program, the
  TimeLapse Engine is unaffect.  This command is particularly
  useful only within scripts.',
  
  'debug'	=> '
  
  	debug <value> 
  
  Turn on or off debugging output.
  
  <value> = 1 turns on debugging
  <value> = 0 turns off debugging.',
  
  'port'	=> '
  
  	port <name>
  
  Sets serial port to use.
  
  <name> is the name of the port.
  
  For Windows use format "COMx", and for Linux/OSX use format
  "/dev/comxx".
  
  Example:
  
  > port COM9',
  
  'connect'	=> '
  
  	connect
	
  Connects to the OpenMoco engine, via the Serial port as set
  using "port".  If the port command has not been used to set
  the serial port before calling connect, an error will be
  generated.',
  
  'stepper' => '
  
  	stepper <param> <value>
	
  Controls stepper parameters.  Allows you to configure how
  the engine controls stepper motors.
  
  The following parameters are provided:
  
  	min_stp <value>
	
		Set the minimum delay between steps, in
		microseconds
		
	max_stp <value>
	
		Set the maximum delay between steps, in
		microseconds
		
 
 Example:
 
 	> stepper min_stp 250',
  
  'load' => '
  	
  	load <file>
	
  Loads a file containing any supported commands, one per line,
  and executes it as a script.  The load command works either
  in prompt mode, or from a file already loaded.
  
  For more information about scripting, see "help scripting"
  
  Examples:
  
  	> load /tmp/foo.slim
	
	> load c:/scripts/test.slim
	
	  -- note that in windows, we can use forward slashes
	     as well as back slashes.',
	

  'set_motor' => '
  
  	set_motor <motor> <parameter> [arguments...]
    motor <motor> <parameter> [arguments...]
	
  Sets a specified parameter for a given motor. 
  
  Motor is an integer, from 0 to 3.
  
  The following parameters are provided:
  
  	steps <count>
	
		# of steps to take between exposures
		at maximum speed.
		
	max_step <count>
	
		maximum # of steps to move given motor 
		axis.
		
	ramp <rate>
	
		linear ramp up/down rate for moving up
		to maximum distance between exposures.
		
		This setting determines how fast the given
		motor axis moves up to maximum speed.  An
		integer rate is the number of exposure 
		cyrcles to use to ramp up to full speed.
		For example, a <rate> of 100 would cause the
		motor axis to ramp up and down from 0 to <count>
		steps during the course of 100 exposures.
  
	dir <direction>
	
		sets direction, either 0 or 1.
		
	enable
	
		enables the given motor axis
		
	disable
	
		disables the given motor axis
		
	home
	
		sets current motor axis position as home.
		You may later ask the motor to return to this
		position by using the "home" command.
		
	backlash <steps>
	
		sets backlash compensation. Takes an extra
		<steps> steps the first time it moves the 
		axis after a direction change.
		

  Examples:
  
  	> set_motor 0 home
	
		sets the current position of motor axis 0 as 
		home
		
	> motor 1 max_step 50000
	
		sets the maximum number of steps for motor axis
		1 as 50,000 steps.  Note that "motor" is short-hand
		for "set_motor".',


  'set_camera' => '
  
  	set_camera <parameter> [arguments...]
    camera <parameter> [arguments...]
	
  Sets a specified parameter for the camera. 
  
  The following parameters are provided:
  
  	cycle <seconds>
	
		set the interval time between shots, in seconds.
		
	exposure <milliseconds>
	
		set the exposure, or shutter trigger, time in
		milliseconds.
		
	tap <milliseconds>
	
		set pre-focus-tap time in milliseconds. Pre-focus
		tap determines how long to trigger the focus line
		on the camera remote before triggering the shutter.
		This can be used to focus the camera, or wake it up
		in certain models.
		
	shots <count>
	
		set maximum # of shots to take
		
	post <milliseconds>
	
		set post exposure delay in milliseconds. Post exposure
		is useful when exposure is controlled by the camera, and
		you only use the engine to trigger the shutter.  In this
		case you would set the exposure time in the minimum
		number of milliseconds required to trigger the camera,
		and post to a safe amount of time to wait after exposure.

	focus <flag>
	
		turn on or off the focus line engaged w/ shutter.  If this
		is on, the focus line will be connected when the shutter line
		is connected.  This is essential for some cameras, including 
		some made by Nikon. Use 1 for the flag to turn it on, and 0
		for the flag to turn it off.
		
	on
	
		enable camera, it is off by default
		
	off
	
		disable camera, it is off by default
	
	repeat <count>
	
		enable repeat of camera exposure every cycle
		setting to 0 turns off camera repeat, otherwise
		camera exposure repeats <count> every cycle.  you
		can use this to trigger multiple exposures one
		after another, without having to affect your normal
		program. the maximum count for this value is 255
		
		For more information, see "help repeat"
		
	rep_home <flag>
	
		send the motors back to where they started after
		a repeat cycle. to turn this feature on, set the
		flag to 1, otherwise use 0 for <flag> to turn this
		feature off.
		
		For more information, see "help repeat"
		
	rep_act <index> <action id>
	
		cause an action to be called between exposures in
		a repeat exposure cycle.  store an action to call
		at <index>. The index may range from 0-3.

		For more information, see "help repeat"
		
	rep_com <index> <action id>
	
		cause an action to be called upon completiong of
		a repeat exposure cycle.  store an action to call
		at <index>. The index may range from 0-1.
		
		For more information, see "help repeat"
				
		
  Examples:
  
  	> set_camera exposure 100
	
		Sets exposure time to 1/10th second
		
	> camera shots 5000
	
		Maximum exposures is 5,000.  Note: "camera" is
		short-hand for "set_camera."',
		
  'repeat'	=> '
  
  The camera repeat function allows you to take multiple 
  exposures at each point in the camera cycle.  The 
  repeat function is enabled and controlled by the 
  set_camera parameters "repeat," "rep_home," "rep_act,"
  and "rep_com." 
  
  If you set a repeat count to be greater than zero, 
  every time the camera exposes during normal program
  execution (i.e. every time the interval is elapsed and
  the camera is fired while running), the exposure will
  be repeated that many times.  In and of its self, it can
  be used trigger bracketing on-camera, or other multiple
  exposure needs.  
  
    > set_camera repeat 5
	
	  Take a total of six shots every cycle (repeat
	  the cycle exposure five times)
	  
	> set_camera repeat 0
	
	  Turn off the repeat cycle (its off by default)
	  
	  
  When any exposure is made during the repeat cycle,
  the camera post exposure delay is applied after the
  exposure.  Exposures that are part of the repeat cycle
  do not increment the shot counter - that is, they dont
  count towards keyframes - only normal shots do.
  
  
  You may also specify up to four actions to be run
  between the exposures in the repeat cycle.  All of
  the (up to) four actions you specify are run between
  shots.  They are are run before the first repeated shot
  in the cycle, but not after the last.
  
  
    > action motor 1 move 150 0 1
	
	  Set an action to move motor #0 150
	  steps in the 1 direction
	  
    > set_camera rep_act 0 1
	
	  Store action ID 1 at position zero to be
	  called between repeat cycles.  Note:
	  action id 0 cannot be used.
	  
  
  If any of the actions you call cause one or more motor 
  axes to be moved, you may specify that all motor axes
  should return back to their starting positions, before
  the actions in the repeat cycle were called.  This 
  functionality is controlled by the "rep_home" set_camera
  parameter.
  
    > set_camera rep_home 1
	 
	  Send motors back to their starting point after 
	  a cycle
	  
    > set_camera rep_home 0
	
	  Leave motors where they lay
	
  Note: if any action causes your motor to change the
  direction it would normally operate in between cycles,
  it will be reset back to the programmed direction after
  the actions are executed - whether or not rep_home
  is set.
  
  
  The use of actions between camera cycles can be used to 
  achieve panoramic photos, stereoscopic timelapses, or to 
  modify exposure time for bulb-controlled HDR shooting, 
  to name a few uses.
  
  Finally, you may set up to two actions to be performed
  after the cycle completes.  This is facilitated by the
  "rep_com" command.
  
  Example workflow:
  
  
    > camera on
	> camera cycle 3
	> camera exposure 80
	> camera post 200
	> camera repeat 2
	
		Store an action to use... 
		Note: cannot use action id 0 here.
	
	> action motor 1 move 150 0 1
		
	> camera rep_act 0 1
	
		Store action id 1 in position 0
		
	> start
  
  ',
  
  'start'	=> '
  
  	start
	
  Starts execution of the current program, or resumes from
  pause.',
  
  'stop'	=> '
  
  	stop
	
  Completely stops execution of the current program. You may
  not resume without first re-adding any keyframes or actions.',
  
  'pause'	=> '
  
  	pause
	
  Pauses execution of the current program. You may resume from
  the current point using the "start" command.',
 
  'home'	=> '
  
  	home <motor>
	
  Immediately sends the given motor axis to the home position.
  If no home position has been set, it will move to the position
  where it was when the program began. 
  
  Motor is an integer, from 0 to 3.',
  
 
  'interval'	=> '
  
  	interval <seconds>
	
  Sets the interval time between exposures, in seconds.
  
  Equivalent to "set_camera cycles <seconds>".',
  
  
  'keyframe'	=> '
  
  	keyframe <type> <keyframe index> [arguments]
	
  Adds or overwrites a keyframe at a given index.
  
  A keyframe indicates when to run an action.  Keyframes
  can be associated with motor steps taken, camera
  shots fired, or program time elapsed.
  
  An action associated with a keyframe is executed
  whenever the event that it is referencing has
  passed.  This also means that they can be set
  for an event that has already occurred, and they
  will trigger on the next event of that type.  For 
  example, one can set a keyframe to trigger at 1
  camera exposure, half way through their program, 
  and it will trigger on the next shot.
  
  You may store up to 16 keyframes of each type, and
  they are indexed starting with 0, from 0-15. 
  
  Once a keyframe has triggered, it is deleted on the
  engine and the index may be re-used.  If you store
  a new keyframe at the location of a previous 
  keyframe, it will overwrite the existing one.
  
  There are three primary types of keyframe:
  
  camera :
  
  		Provide the number of shots to trigger the keyframe, 
		and the action id (see "help action") to call
		when the keyframe is triggered.
		
		Example: 
		
			Set keyframe at camera keyframes index 5
			on 5,000 shots, execute action 0
			
		> keyframe camera 5 5000 0
		
  motor :
  
  		Provide the number of steps to trigger the keyframe,
		the action id to call when the keyframe is triggered,
		and the motor number (0-3) to reference for the
		keyframe.
		
		Example:
		
			Set keyframe at motor keyframes index 0,
			on 5,000 steps by motor 3, execute action 1
			
		> keyframe motor 0 5000 1 3
		
  time :
  
  		Provide the number of mS run time to trigger the
		keyframe, and the action id to call when the
		keyframe is triggered.
		
  ',
  
  'shoot'		=> '
  
  	shoot <mS>
	
  Fires a shot immediately (exposes the camera) for
  the given number of milliseconds.',
  
  'kill'		=> '
  
  	kill <on/off>
	
  Engages or disengages the motor kill function, which
  puts the stepper drivers to sleep between movements
  to save power.  Use on or off as an
  argument.
  
  Examples:
  
  	> kill on
		
		Engage motor kill function
	
	> kill off
	
		Disengage motor kill function.',
		
  'home'		=> '
  
  	home <motor>
	
  Sends <motor> immediately to its home position.
  
  For setting the home position for a given motor
  axis, see the set_motor command.',
  
  
  'action'		=> '
  
  	action <type> <action index> [arguments]
	
  Adds or overwrites an action at a given index.
  
  An action can be called by one or more keyframes, it
  provides a means for triggering changes in the program
  execution while its running. An action may only be 
  called via a keyframe. 
  
  You may store up to sixteen actions, and they are located
  via the action index, an integer value from 0 to 15 If you
  supply an index that you have already used, you will over-
  write the existing action entry.
  
  There are three primary types of actions: camera, motor, and 
  program control.  

  camera action types:

    enable
		
	  Enables the camera
	  
	disable
	
	  Disables the camera
	  
	interval <time>
	
	  Set interval time
	  
	exposure <value>
	
	  Set exposure time to <value>, 1 to 65,536
	  
	exp_mult <multiplier>
	
	  Multiply exposure time by <multiplier>, 1 to 65,536
	  

  motor action types:
  
      -- note: every motor command accepts a direction
	           argument. You can use this to combine a
			   direction change with any given motor
			   action.
			   
			   <direction> is specified as an integer, with
			   a value from 0-3.  The meanings of these values:
			   
			   0 = set motor dir to 0
			   1 = set motor dir to 1
			   2 = invert motor direction
			   3 = do not change motor direction		   
		
	  -- note: step arguments below have a value from 1-65,536
	  
    enable <motor> <direction>
	
	  Enables <motor> for motion in given <direction>. Direction
	  is supplied as either 0 or 1.  This action is also the
	  means by which you would change direction only on a keyframe.
	  
	disable <motor> <direction>
	
	  Disables <motor> for motion.  
	  
	set_move <steps> <motor> <direction>
	
	  Sets # of steps between shots for a given <motor>.
	  
	move <steps> <motor> <direction>
	
	  Move <motor> <steps> in the given direction
	  
	ramp <motor>
	
	  Trigger a down-ramp by the specified <motor> at the next
	  available opportunity.  This ramp is the same as would 
	  normally be executed as a the given motor axis began to
	  approach its maximum step count.  Use this action type
	  to trigger an axis to ramp down and stop when a keyframe
	  is reached.
	  
	set_dir <steps> <motor> <direction>
	
	  Set the direction for the given motor.  Note that <steps>
	  is an ignored, but required, argument.
	  
  
  program action types:
  
    stop

	  Stop program
	  
	pause
	
	  Pause program
	  

  Examples:
  
  	> action camera 0 disable
	
		action index 0 = disable camera
		
	> action motor 1 set_move 200 0 1
	
		action index 1 = set motor zero to move 200
		steps, at max rate, between shots and go in 
		direction 1
	
	> action program 2 pause
	
		action index 2 = pause program
		
	> action camera 3 exp_mult 2
	
		action index 3 = multiple camera exposure 2x',

  'status'	=> '
  
  	status <parameter> [motor]
	stat   <parameter> [motor]
	s      <parameter> [motor]
	
  Queries the engine and returns the value of the given
  parameter.
  
  For the following parameters, only the parameter name
  need be supplied:
  
    version
		
		serial API version
		
	running
	
		whether the engine is currently running
		
	time
	
		current run time (ms)
	
	shots
		
		frames taken in program execution
		
	interval
	
		current interval time
		
	exposure
	
		current exposure length
		
	post
	
		current post-exposure delay
		
	exposing
	
		camera currently exposing

  
  For the following parameters, you must also specify
  a motor # (0-3):
  
  	motor <motor>
	
		motor enabled for <motor>
		
	dir <motor>
	
		current direction (0,1)
		
	moved <motor>
	
		total steps moved
		
	home <motor>
		
		distance from home (signed)
		
	end <motor>
	
		distance from end (signed)
		
	max <motor>
	
		maximum steps
		
	ramp <motor>
	
		ramp rate
		
	backlash <motor>
	
		backlash comp. step amount

		
  Examples:
  
  	> status moved 1
	
		Determine how many steps motor 1 has
		moved during the program
		
	> stat shots
	
		Report how many shots have been taken in
		the program cycle
  ',
  
  'general'	=> '
  
  OpenMoco Slim is a basic, textual user-interface for communicating with
  an OpenMoco Timelapse Engine.  It provides all configuration capabilites
  of the timelapse engine, and full control over program execution to any
  serially-connected computer or netbook.  
  
  You can either run slim in an interactive mode (the default), entering
  one command at a time, through pre-recorded scripts, or any combination
  of the two. For help with scripting, run the command "help scripting".
  
  The basic workflow for using OpenMoco slim is as follows:
  
  1: Set serial port
  	
  	> port COM9
	
  2: Connect
  
  	> connect
	
  3: Set up motors
  
  	> set_motor 0 dir 1
	> set_motor 0 steps 50
	> set_motor 0 ramp 100
	> set_motor 0 enable

  4: Set up camera
  
  	> interval 2
	> set_camera exposure 250
	> set_camera shots 5000
	> set_camera on
	
  5: Add any actions or keyframes
  
  	See "help action", "help keyframe" or http://openmoco.org/
	for more information on keyframes/actions.
	
  6: Start program
  
  	> start
	
  
  Note that you can change any parameter while the program is running
  on the OpenMoco engine, and it will take effect at the next available
  opportunity. This allows you to alter exposure time, change motor movement
  rate, start or stop motors, etc. without stopping overall program 
  execution.  You may also use this capability to overwrite actions or
  keyframes, or even replace ones that have already been used.',
  
  
 
);
