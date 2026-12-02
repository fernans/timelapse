# OpenMoco::Interface::Motiontimer
# 
# Serial communication library for the OpenMoco Motiontimer Engine
#
# Written by C. A. Church 
# (c) 2009, 2010 C. A. Church
# (c) 2011 Inco
# This package is distributed under the same artistic license
# as perl its self. 
#---------------------------------------------------------------------


package OpenMoco::Interface::Motiontimer5;


=pod

=head1 NAME

OpenMoco::Interface::Motiontimer5 - Perl module for interfacing with the OpenMocotime-lapse engine.


=head1 VERSION

Version 0.5

=head1 DESCRIPTION

B<Interface::Motiontimer5> provides a high-level interface to the serial 
communication protocol used by the OpenMoco time-lapse engine.  This
module is designed to be used in applications and scripting for configuring
and controlling a device running the OpenMoco time-lapse engine software.

This module is intended to support the rapid development or prototypeing
of applications designed to interface with an OpenMoco engine. 

For more information, see www.openmoco.org


=head1 AUTHOR

c. a. church 
modificado por inco

=head1 SYNOPSIS

 
 use OpenMoco::Interface::Motiontimer5;

   # $serial is a valid, connected serial object of
   # Win32::SerialPort or Device::SerialPort
   
 my $moco_obj = OpenMoco::Interface::Motiontimer5->new('serial_obj' => $serial);

 	# add an action to be used later
	
 if( ! $moco_obj->add_action( 'camera', 0, 'interval', 5 ) ) {
	 die( $moco_obj->error() );
 }
	
	# start program execution 
 if( ! $moco_obj->start() ) {
	 die( $moco_obj->error() );
 }
 else {
	 print "Started Engine\n";
 }
 


=head1 COPYING

This package is licensed under the PERL Artistic License.
You may modify and distribute this package under the same terms as PERL its 
self.



=head1 METHODS 


=cut


our $VERSION = '0.3';


#use strict;
#use warnings;


our @ISA = qw();


=head2 new(HREF)

Creates a new instance of the class.  Accepts an optional HASHREF of
initialization arguments.  Returns a blessed instance of the class 
upon success, undef upon error. 

The HREF argument can contain any keys of the following values:

 'serial_obj'   : A valid Win32::SerialPort or Device::SerialPort object

The serial object must be connected with the engine, and the engine must
be operating properly for this module to be used.

B<Example:>

 my $moco_obj = OpenMoco::Interface::Motiontimer5->new( { 'serial_obj' => $serial } );








=cut


sub new {

 my $class = shift;
 my $self  = bless {}, ref($class) || $class;

 $self->_init(@_);
 
 return $self;

}

sub _init {

 my $self     = shift;
 my $opt_hRef = shift;

 $self->{'serial_obj'} = undef;
 $self->{'error'}      = undef;
 	# default timeout is 60 seconds
 $self->{'timeout'}	   = 1;
 
 	# basic protocol information
	
 $self->{'commands'}   = {
 			  'program' => 
			  	[ 1,  # program controls are command #1
				    {
					    # specify second byte value
					    # for given command
					  'test'	 => 0,	
				      'start'    => 1,
				      'pause'    => 2,
				      'stop'     => 3,
				      'cam_on'   => 4,
				      'cam_off'  => 5,
					  'mot_move' => 6,
					  'mot_home' => 7,
					  'shoot'	 => 8,
					  'mot_kill' => 9,
					  'min_stp'  => 10,
					  'max_stp'  => 11,
					  'ramp'     => 12,
					  'exp_mod'  => 13,
                      'speed'    => 14,   
					  'status'	 => 100
				    }
				 ],
 			  'data'    => 
			  	[ 2, # data setting operations are command #2
				    {
					    # specify second byte value for
					    # which data item to set
					    # and command data length
				      'camera'   => [ 1,
							{ 'cycle'    => 1,
							  'exposure' => 2,
							  'tap'      => 3,
							  'shots'    => 4,
							  'post'     => 5,
							  'focus'	 => 6,
							  'repeat'	 => 7,
							  'rep_act'	 => 8,
							  'rep_com'	 => 9,
							  'rep_home' => 10
							} 
						    ],
				      'motor'    => [ 2,
				            { 'steps'    => 1,
							  'ramp'     => 2,
							  'dir'      => 3,
							  'max_step' => 4,
							  'enable'	 => 5,
							  'disable'	 => 6,
							  'home'     => 7,
							  'backlash' => 8,
							  'arranca'  => 9,
					          'para'     => 10,
							}
						    ],
				      'action'   => [ 3,
					  		{ 'camera'  => 1,
							  'motor'   => 2,
							  'program' => 3,
							  'delete'  => 4
							}
						    ],
				      'keyframe' => [ 4,
				      		{ 'camera'  => 1,
							  'motor'   => 2,
							  'time'    => 3
							}
						    ],
				      'alt'      => [ 5,
				      		{ 'in'   => 1,
							  'out'  => 2,
							}
						    ]
				    }
				]
 			 };
			  

	# map status requests to serial
	# command values
	
 $self->{'status_codes'} = {
   
   				'version'	=> 0,,
				'running'	=> 1,
				'time'		=> 2,
				'camera'	=> 3,
				'shots'		=> 4,
				'interval'	=> 5,
				'exposure'	=> 6,
				'post'		=> 7,
				'exposing'	=> 8,
				'motor'		=> 9,
				'dir'		=> 10,
				'moved'		=> 11,
				'home'		=> 12,
				'end'		=> 13,
				'max'		=> 14,
				'ramp'		=> 15,
				'backlash'	=> 16,
                'speed'     => 17,
				'posicion'  => 22
				
 };
 
 	# which of our status types return signed values
	
 $self->{'status_signed'} = {
   				
   				'home' => 1,
				'end'  => 1
				
 };
 
 
	# maximum values for different data setting
	# types
	
 $self->{'max_values'} = {
	 			'camera' => {
						'cycle'    => 65535,
						'exposure' => 4294967295,
						'tap'      => 65535,
						'shots'    => 65535,
						'post'     => 65535,
						'focus'	   => 1,
						'repeat'   => 255,
						'rep_act'  => 3,
						'rep_com'  => 1,
						'rep_home' => 1
					    },
				'motor'  => {
						'steps'    => 4294967295,
						'dir'	   => 1,
						'arranca'  => 1,
						'ramp'	   => 255,
						'max_step' => 4294967295,
						'backlash' => 255,
					    },
					    
			       'keyframe' => {
				       	'camera'   => 268435455,
						'motor'	   => 67108864,
						'time'	   => 268435455
			       		    },
					    
			        'alt'    => {
						'pre'	=> 65535,
						'exp'	=> 65535,
						'step'  => 8191
					    }
 			 };

			 
			 
	# number of motors, zero-indexed			 
 $self->{'total_motors'} = 3;
 
 	# total # of programmable actions, zero-indexed
 $self->{'total_actions'} = 15;
 
 
 	# handle any arguments passed in optional href
	
 foreach my $set_in ('serial_obj') {
	 $self->{$set_in} = $opt_hRef->{$set_in} if( defined($opt_hRef->{$set_in}) );
 }
 
 
 
}


=pod

=head2 serial_obj(SERIAL_OBJECT)

Sets or returns the currently in-use serial object.  If called with no
arguments, returns the object currently in use.  If called with a valid
Win32::SerialPort or Device::SerialPort object, it sets that object as
the one in-use and returns it back.

If you do not pass the 'serial_obj' parameter in the new() method, then
you must call this method with a valid serial object before using any
other method.

B<Example:>
 
 $serial = $moco_obj->serial_obj( $serial );






=cut


sub serial_obj {

 my $self = shift;	
 $self->{'serial_obj'} = $_[0] if( defined($_[0]) );
 return($self->{'serial_obj'});
}


=pod

=head2 error()

Returns the last set error message.  Takes no arguments.

B<Example:>

 my $err = $moco_obj->error();






=cut


sub error {
 
 my $self = shift;
 $self->{'error'} = $_[0] if(defined($_[0]));
 return($self->{'error'});
}



=pod

=head2 timeout(SECONDS)

Sets the timeout for a response from the Engine, in seconds.

Returns the current timeout value, in seconds, when called.

B<Example:>

 my $tm = $moco_obj->timeout();
 
 $moco_obj->timeout(30);

=cut


sub timeout {
 
 my $self = shift;
 $self->{'timeout'} = $_[0] if(defined($_[0]));
 return($self->{'timeout'});
}



=pod

=head2 stop()

Sends a stop/clear program control to the openmoco engine.

Takes no arguments.  Returns true on success, returns undef 
and sets the error message on error. 

Synonymous with clear()


B<Example:>

 if( ! $moco_obj->stop() ) {
	 die( $moco_obj->error() );
 }
 
 
 



=cut


sub stop {
	
 my $self = shift;
 return( $self->program_control('stop') );
}



=pod

=head2 start()

Sends a start program control to the openmoco engine.

Takes no arguments.  Returns true on success, returns undef 
and sets the error message on error. 

B<Example:>

 if( ! $moco_obj->pause() ) {
	 die( $moco_obj->error() );
 }
 


=cut


sub start {
	
 my $self = shift;
 return( $self->program_control('start') );
}



=pod

=head2 pause()

Sends a pause program control to the openmoco engine.

Takes no arguments.  Returns true on success, returns undef 
and sets the error message on error. 

B<Example:>

 if( ! $moco_obj->pause() ) {
	 die( $moco_obj->error() );
 }
 

=cut

sub pause {
	
 my $self = shift;
 return( $self->program_control('pause') );
}




=pod

=head2 clear()


Sends a stop/clear program control to the openmoco engine.

Takes no arguments.  Returns true on success, returns undef 
and sets the error message on error. 

Synonymous with stop()


B<Example:>

 if( ! $moco_obj->clear() ) {
	 die( $moco_obj->error() );
 }
 





=cut

sub clear {
	
 my $self = shift;
 return( $self->program_control('stop') );
}


=pod

=head2 camera(CONTROL)

Turns camera intervalometer on or off.  Takes a single scalar 
argument: a string that indicates whether to turn on or off the
camera. Possible argument values are:

   'on'  : turn on the camera intervalometer
   'off' : turn off the camera intervalometer

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->camera('on') ) {
	 die( $moco_obj->error() );
 }
 
 
 if( ! $moco_obj->camera('off') ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub camera {
	
 my $self  = shift;
 my $which = shift || 'on';
 
 if( $which eq 'off' ) {
	 return( $self->program_control('cam_off') );
 }
 else {
	 return( $self->program_control('cam_on') );
 }
 
}


=head2 shoot(MS)

Fires camera immediately.  Takes a single scalar 
argument: the number of milliseconds to expose the camera
for.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->shoot(72) ) {
	 die( $moco_obj->error() );
 }
 
 






=cut

sub shoot {
	
 my $self  = shift;
 my $time = shift || 0;
 
 
 return( $self->program_control('shoot', $time) );
 
}


=pod

=head2 program_control(TYPE)

Sends a program control to the engine. Takes a single scalar 
argument: a string that identifies the control to send. Possible 
argument values are:

  'start'    : start the program running
  'stop'     : stop/clear the program running
  'pause'    : pause the running program
  'cam_on'   : turn on the camera intervalometer
  'cam_off'  : turn off the camera intervalometer
  'test'     : determine if the engine is listening
  'shoot'	 : fire the camera now

  				Adds an optional argument, in milliseconds
				for how long to expose the camera
				
Note: there are short-hand methods provided for many of these
controls.  See start(), stop(), clear(), pause(), and camera().

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->program_control('start') ) {
	 die( $moco_obj->error() );
 }
 
 if( ! $moco_obj->program_control('shoot', 1000);
	 die( $moco_obj->error() );
 }





=cut


sub program_control {
	
 my $self = shift;
 my $com  = shift;
 	# these next arguments are part of the private interface
	# to this method, called via move_motor(), motor_home(),
	# and step_control()
 my $mot  = shift || 0;
 my $dir  = shift || 0;
 my $step = shift || 0;
 
 if( ! exists( $self->{'commands'}{'program'}[1]{$com} ) ) {
	 $self->error("[program_control] ERROR: Invalid command: $com\n");
	 return(undef);
 }
 
 	# main command (program control)
 my $command  = pack('C',$self->{'commands'}{'program'}[0]);
 
 if( $com eq 'mot_move' ) {
   
    $command .= pack('C', 7);
    	# secondary command (requested action)
    $command .= pack('C',$self->{'commands'}{'program'}[1]{$com});
	$command .= pack('C', $mot);
	$command .= pack('C', $dir);
	$command .= pack('N', $step);
 }
 elsif( $com eq 'mot_home' || $com eq 'mot_kill' || $com eq 'ramp' || $com eq 'para' ) { 
    $command .= pack('C', 2);
    	# secondary command (requested action)
    $command .= pack('C',$self->{'commands'}{'program'}[1]{$com});
	$command .= pack('C', $mot);
 }
 elsif( $com eq 'min_stp' || $com eq 'max_stp' || $com eq 'exp_mod' || $com eq 'speed' ) {
   $command .= pack('C', 3);
    	# secondary command (requested action)
    $command .= pack('C',$self->{'commands'}{'program'}[1]{$com});
	$command .= pack('n', $mot);
 }   
 elsif( $com eq 'shoot') {
   $command .= pack('C', 5);
   $command .= pack('C',$self->{'commands'}{'program'}[1]{$com});
   $command .= pack('N', $mot);
 }
 else {
   		# all other commands...
		
   		# command data length
    $command .= pack('C',1);
    	# secondary command (requested action)
    $command .= pack('C',$self->{'commands'}{'program'}[1]{$com});
 }
   
   
 return( $self->_openmoco_command( $command ) );
}




=pod

=head2 move_motor(MOTOR, DIR, STEPS)

Forces a motor to immediately move a number of steps.  Takes three 
arguments: the motor to move (zero-indexed), the direction to move
(0-1), and a number of steps to take (up to 65,536).

Returns true on success, returns undef and sets the error message
on error.

B<Example:>

 if( ! $moco_obj->move_motor(0, 1, 500) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub move_motor() {
  
  my $self = shift;
  my $mot  = shift;
  my $dir  = shift;
  my $step = shift || 0;
  
  if( !defined($dir) || !length($dir) ) {
	$dir = 3;
  }
  
  if( ! defined($mot) || $mot < 0 || $mot > $self->{'total_motors'} ) {
	$self->error("[move_motor] ERROR: Invalid motor specified.\n");
  }
  
  return( $self->program_control( 'mot_move', $mot, $dir, $step ) );
}




=pod

=head2 ramp_motor(MOTOR)

Forces a motor to trigger a down ramp now.  Takes one 
argument: the motor to move (zero-indexed).

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->ramp_motor(0) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub ramp_motor() {
  
  my $self = shift;
  my $mot  = shift;
  
  if( ! defined($mot) || $mot < 0 || $mot > $self->{'total_motors'} ) {
	$self->error("[ramp_motor] ERROR: Invalid motor specified.\n");
  }
  
  return( $self->program_control( 'ramp', $mot ) );
}




=head2 motor_home(MOTOR)

Forces a motor to immediately return to its home position.  Takes a 
single scalar argument, the motor to send home.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->motor_home(1) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub motor_home {
  
  my $self = shift;
  my $mot  = shift;
  
  if( ! defined($mot) || $mot < 0 || $mot > $self->{'total_motors'} ) {
	$self->error("[motor_home] ERROR: Invalid motor specified.\n");
  }
  
  return( $self->program_control( 'mot_home', $mot ) );
}



=head2 motor_kill(FLAG)

Enables the motor kill (driver sleep) function between moves.  
Takes a single scalar argument, a true or false value (turn
on or off kill function).

If called with no arguments, defaults to 'on'.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->motor_kill(1) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub motor_kill {
  
  my $self = shift;
  my $flag  = shift || 1;
    
  return( $self->program_control( 'mot_kill', $flag ) );
}




=pod

=head2 step_control(PARAM, VALUE)

Sets general stepper motor control values.  Two arguments are
specified: the parameter to set, and the value to set it to.

The following parameters are provided:

	'min_stp' : Minimum step delay
				VALUE is minimum delay in microseconds
				
	'max_stp' : Maximum step delay
				VALUE is maximum delay in microseconds
      'speed'   : valor para asignar a ms0, ms1, ms2
	
Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->step_control('min_stp', 250) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub step_control {

 my $self  = shift;
 my $param = shift;
 my $val   = shift;
 
 if( $param ne 'min_stp' && $param ne 'max_stp'&& $param ne 'speed'  ) {
   $self->error("[step_control] ERROR: Invalid parameter type: $param\n");
   return(undef);
 }
 
 if( ! defined($val) ) {
   $self->error("[step_control] ERROR: Missing Required VALUE\n");
   return(undef);
 }
 
 if( ! $self->program_control($param, $val) ) {
   return(undef);
 }
 
 return(1);
 
}



=head2 exposure_act_mod(VALUE)

Sets the exposure action modifier. Takes a single scalar argument, 
the value to set the divisor to.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 if( ! $moco_obj->exposure_act_mod(50) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub exposure_act_mod {
  
  my $self  = shift;
  my $value = shift;
    
  return( $self->program_control( 'exp_mod', $value ) );
}


=pod

=head2 set_camera(TYPE, VALUE, ACTION)

Sets a camera control value. Takes two mandatory arguments: 
a scalar TYPE argument that defines the control to set, and a 
scalar VALUE argument that specifies the value for the given 
control. A third argument is required for the 'rep_act' and
'rep_com' keys - the action id to call for these arguments.

The following are the possible controls, and their maximum values:

  'cycle'    : Set the interval time between shots, in seconds.
               Max = 65536

  'exposure' : Set the exposure time, or shutter trigger time, in mS
               Max = 4294967295

  'tap'      : Set the pre-focus tap time, in mS
               Max = 65536

  'shots'    : Set the maximum number of shots
               Max = 65535

  'post'     : Set the post-exposure delay, in mS
               Max = 65535

  'focus'	 : Turn on or off focus line w/ shutter
  			   On  = 1
			   Off = 0
			   
  'repeat'	 : Set number of shots for repeat cycle
   			   No repeat cycle = 0
			   Max			   = 255
	
  'rep_home' : Send motors to starting pos after repeat cycle
			   On  = 1
			   Off = 0
			   
  'rep_act'  : Set an action to run between repeat shots
				VALUE is repeat cycle action index (0-3)
				ACTION is action ID to execute
				
  'rep_com'  : Set an action to run when repeat cycle is complete
				VALUE is cycle complete action index (0-3)
				ACTION is action ID to execute
				
	
				
Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 # set intervalometer to 5 seconds

 if( ! $moco_obj->set_camera('cycle', 5) ) {
	 die( $moco_obj->error() );
 }






=cut

sub set_camera {

 my $self  = shift;
 my $type  = shift;
 my $value = shift;
 my $act   = shift;
 
 if( ! exists( $self->{'commands'}{'data'}[1]{'camera'}[1]{$type} ) ) {
	 $self->error("[set_camera] ERROR: Invalid Camera Setting Type Specified: $type\n");
	 return(undef);
 }
 
 if( ! defined( $value ) ) {
	 $self->error("[set_camera] ERROR: You must specify a value for type $type\n");
	 return(undef);
 }
 
 if( $value > $self->{'max_values'}{'camera'}{$type} ) {
	 $self->error("[set_camera] ERROR: Value of $value exceeds max value of $self->{'max_values'}{'camera'}{$type} for $type\n");
	 return(undef);
 }
 
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'camera'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'camera'}[1]{$type} );
 
 if( $type eq 'cycle' || $type eq 'tap' || $type eq 'shots' || $type eq 'post' ) {
	 	# network-order short == 16 bits, big-endian
	 $subcom .= pack('n', $value );
 }
 elsif( $type eq 'exposure' ) {
	 	# network-order long == 32 bits, big-endian
	 $subcom .= pack('N', $value );
 }
 elsif( $type eq 'focus' || $type eq 'repeat' || $type eq 'rep_home' ) {
   		# single byte
	 $subcom .= pack('C', $value);
 }
 elsif( $type eq 'rep_act' || $type eq 'rep_com' ) {
   		# two single bytes

	 if( ! defined($act) ) {		
	 	 $self->error("[set_camera] ERROR: Must Supply Action ID for 'rep_act' and 'rep_home'\n");
		 return(undef);
	 }

	 $subcom .= pack('C', $value);
	 $subcom .= pack('C', $act);
 }
 
 $command .= pack('C', length($subcom) );
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
}
 


=pod

=head2 set_motor(MOTOR, TYPE, VALUE)

Sets a motor control value for a specified motor. Takes three
arguments: a numeric motor argument that defines the motor to
set the control for, a scalar argument that defines the control 
to set, and a scalar valueargument that specifies the value for
the given control.

Motors are indexed at zero, and the possible motor values are 0-2.

The following are the possible controls, and their maximum values:

  'steps'    : Set the number of steps between shots.
               Max = 4294967295

  'max_step' : Set the maximum step count for the motor
               Max = 4294967295
     
  'ramp'     : Set the ramp rate for the motor
               Value = 1-255
     
  'dir'      : Set the direction of travel
               Value = 0-1
     
  'enable'   : Enable the motor
               Value = n/a
     
  'disable'  : Disable the motor
               Value = n/a
	 
  'home'	 : Set current position of motor as home
  			   Value = n/a
     
  'backlash' : Set the backlash compensation value, in steps
  			   Max = 255


Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 # set motor movement to 10 steps
 
 if( ! $moco_obj->set_motor(0, 'steps', 10) ) {
	 die( $moco_obj->error() );
 }







=cut
 
sub set_motor {

 my $self  = shift;
 my $motor = shift;
 my $type  = shift;
 my $value = shift || 0;
  
 if( ! defined($motor) || $motor > $self->{'total_motors'} ) {
	 $self->error("[set_motor] ERROR: Invalid Motor # Specified\n");
	 return(undef);
 }
 
 if( ! exists( $self->{'commands'}{'data'}[1]{'motor'}[1]{$type} ) ) {
	 $self->error("[set_motor] ERROR: Invalid Motor Setting Type Specified: $type\n");
	 return(undef);
 }
 
 
 if( ($type ne 'enable' && $type ne 'disable') && $value > $self->{'max_values'}{'motor'}{$type} ) {
	 $self->error("[set_motor] ERROR: Value of $value exceeds max value of $self->{'max_values'}{'motor'}{$type} for $type\n");
	 return(undef);
 }
 
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'motor'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'motor'}[1]{$type} );
    $subcom  .= pack('C', $motor);
    
 if( $type eq 'ramp' || $type eq 'dir' || $type eq 'enable' || $type eq 'disable' || $type eq 'home' || $type eq 'backlash' || $type eq 'arranca') {
	 $subcom .= pack('C', $value );
 }
 elsif( $type eq 'steps' ) {
	 	# network-order short ==  32 bits, big-endian
	 $subcom .= pack('N', $value);
 }
 elsif( $type eq 'max_step' ) {
	 	# network-order long == 32 bits, big-endian
	 $subcom .= pack('N', $value );
 }
 
 $command .= pack('C', length($subcom) );
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
}



=pod

=head2 set_alt_in(TYPE, PREDEL, VALUE, MOTOR, DIR)

Sets the alt in/out as an input, and specifies what to execute when
triggered.

It takes three required arguments, TYPE, PREDEL, and VALUE, and
up to two more optional arguments, based on TYPE.

The type argument is a scalar string, specifying what type of
action to take when triggered, and determines the meaning of value.
PREDEL defines how many milliseconds to delay after the trigger is
recognized before executing the action.

The following types are supported:
 
  'camera' : fires the camera when triggered, value is the
             length of the exposure in mS from 1-65535

  'motor'  : Moves the specified MOTOR in the specified
             DIR, for the value specified steps.  value
             is from 1-8191
 
The MOTOR and DIR arguments are only used with the 'motor' type.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 
 if( ! $moco_obj->set_alt_in('camera', 0, 1000) ) {
	 die( $moco_obj->error() );
 }
 

 if( ! $moco_obj->set_alt_in('motor', 50, 100, 0, 1) ) {
	 die( $moco_obj->error() );
 }
 






=cut


sub set_alt_in {
	
 my $self      = shift;
 my $type      = shift;
 my $pre_del   = shift || 0;
 my $value     = shift || 0;
 my $motor     = shift || 0;
 my $dir       = shift || 0;

 if( $type ne 'camera' && $type ne 'motor' ) {
	 $self->error("[set_alt_in] ERROR: Invalid ALT Control Type: $type\n");
	 return(undef);
 }
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'alt'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'alt'}[1]{'in'} );
 
 
 if( $pre_del > $self->{'max_values'}{'alt'}{'pre'} ) {
	 $self->error("[set_alt_in] ERROR: Pre-Delay time $pre_del exceeds max value of $self->{'max_values'}{'alt'}{'pre'}\n");
	 return(undef);
 }
 
 if( $type eq 'camera' ) {
	 
	if( $value > $self->{'max_values'}{'alt'}{'exp'} ) {
		$self->error("[set_alt_in] ERROR: Exposure time $value exceeds max value of $self->{'max_values'}{'alt'}{'exp'}\n");
		return(undef);
	}
	
	$subcom .= pack('Cnn', 1, $pre_del, $value);
 }
 else {
	
	if( $motor > $self->{'total_motors'} ) {
		 $self->error("[set_alt_in] ERROR: Invalid Motor # Specified: $motor\n");
		 return(undef);
	}
	
		# make sure we have a valid direction
		
	$dir = $dir >= 1 ? 1 : 0;
	
	if( $value > $self->{'max_values'}{'alt'}{'step'} ) {
		$self->error("[set_alt_in] ERROR: Step count $value exceeds max value of $self->{'max_values'}{'alt'}{'step'}\n");
		return(undef);
	}
	
	
	$subcom .= pack('CCCnn', 2, $motor, $dir, $pre_del, $value);
	
 }
	
 
 $command .= pack('C', length($subcom));
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
 
}
 



=pod

=head2 set_alt_out(TYPE, PREDEL, TIME)

Sets the alt in/out as an output, and specifies what type of 
trigger will cause it to run.

It takes three required arguments: type is a scalar string
specifying what type of trigger will cause the alt output
to go logic high, predel is a number of mS to delay before
bringing the output high, and time is the time in mS to 
keep the output high for.
 
The output may be configured to trigger before or after the
camera or before or after the motors.
 
The following types are supported:
 
  'pre_cam'    : triggers the alt out before the camera fires
  'post_cam'   : triggers the alt out after the camera fires
  'pre_mot'    : triggers the alt out after motors move
  'post_mot'   : triggers the alt out before motors move
		      
Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 
 if( ! $moco_obj->set_alt_out('pre_cam', 0, 1000) ) {
	 die( $moco_obj->error() );
 }






=cut

sub set_alt_out {
	
 my $self    = shift;
 my $type    = shift;
 my $pre_del = shift || 0;
 my $time    = shift || 0;
 
 
 if( $type ne 'pre_cam' && $type ne 'post_cam' && $type ne 'pre_mot' && $type ne 'post_mot' ) {
	 $self->error("[set_alt_out] ERROR: Invalid type specified: $type\n");
	 return(undef);
 }

 if( $pre_del > $self->{'max_values'}{'alt'}{'pre'} ) {
	 $self->error("[set_alt_out] ERROR: Pre-Delay time $pre_del exceeds max value of $self->{'max_values'}{'alt'}{'pre'}\n");
	 return(undef);
 }

 if( $time > $self->{'max_values'}{'alt'}{'exp'} ) {
	 $self->error("[set_alt_in] ERROR: Trigger time $time exceeds max value of $self->{'max_values'}{'alt'}{'exp'}\n");
	 return(undef);
 }
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'alt'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'alt'}[1]{'out'} );

    	# pre-cam mode is value 1
 my $mode = 1;
 
 	# check to see if some other type command
 if( $type eq 'post_cam' ) {
	 $mode = 2;
 }
 elsif( $type eq 'pre_mot' ) {
	 $mode = 3;
 }
 elsif( $type eq 'post_mot' ) {
	 $mode = 4;
 }
 
 $subcom  .= pack('Cnn', $mode, $pre_del, $time);
 
 $command .= pack('C', length($subcom));
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
 
}
 
	 

=pod

=head2 delete_action(POSITION)

Deletes the action stored in the given position.

Returns true on success, returns undef and sets the error message
on error.

B<Example:>

 
 if( ! $moco_obj->delete_action(3) ) {
	 die( $moco_obj->error() );
 }

 





=cut
  
 
sub delete_action {
	
 my $self = shift;
 my $pos = shift;

 if( $pos > $self->{'total_actions'} ) {
	 $self->error("[delete_action] ERROR: Invalid action ID: $pos\n");
	 return(undef);
 }
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
    $command .= pack('C', 2); # two bytes of data
    $command .= pack('C', $self->{'commands'}{'data'}[1]{'action'}[1]{'delete'} );
    $command .= pack('C', $pos);
    
 return( $self->_openmoco_command( $command ) );
}


=pod

=head2 add_action(TYPE, POSITION, COMMAND, VALUE, MOTOR, DIR)

Adds an action to memory, which can be executed later via
a keyframe.  There are three required arguments type, position,
and command, and up to three more based on the values of the 
type and command arguments.

The position argument indicates the position of the action, from
0-7.  If you add an action where one already exists, it will be
written over.
 
For motor actions, the direction values have the range from 0-3, 
with the following meaning:

  0 = set direction to '0'
  1 = set direction to '1'
  2 = invert current direction
  3 = leave direction unchanged

The following combinations of options are allowed:
 
  type = camera

    command = enable
      value = n/a

    command = disable
      value = n/a

    command = interval
      value = new interval value

    command = exposure
      value = set exposure (0-65536)

    command = exp_mult
      value = exposure multiplier (1-65536)

  type = motor

    command = enable
      value = 0
      motor = motor # (0-3)
      dir   = direction (0-3)

    command = disable
      value = 0
      motor = motor # (0-3)
      dir   = direction (0-3)

   command = set_move (set # of steps between shots)
      value = # of steps (1-65536)
      motor = motor # (0-3)
      dir   = direction (0-3)
	  
   command = move (move now)
      value = # of steps (1-65536)
	  motor = motor # (0-3)
	  dir   = direction (0-3)

   command = ramp (trigger down ramp)
      value = 0
      motor = motor # (0-3)
      dir   = direction (0-3)

   command = set_dir (set direction only)
   	  value = 0
	  motor = motor # (0-3)
	  dir   = direction (0-3)
	  
  type = program

    command = stop
      value = n/a

    command = start
      value = n/a

    command = pause
      value = n/a

		
Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 
 if( ! $moco_obj->add_action('program', 0, 'stop') ) {
	 die( $moco_obj->error() );
 }
 
 	# start ramping down motor 2, set direction to 1
	
 if( ! $moco_obj->add_action('motor', 3, 'ramp', 0, 2, 1) ) {
	 die( $moco_obj->error() );
 }

 






=cut

 
sub add_action {
	
 my $self = shift;
 my $type = shift;
 my $pos  = shift;
 my $com  = shift;
 my $val  = shift;
 my $mot  = shift;
 my $dir  = shift;
 
 if( ! exists( $self->{'commands'}{'data'}[1]{'action'}[1]{$type} ) ) {
	 $self->error("[add_action] ERROR: Invalid Action Type: $type\n");
	 return(undef);
 }

 if( !defined($pos) || $pos > $self->{'total_actions'} ) {
	 $self->error("[add_action] ERROR: Invalid Action # $pos\n");
	 return(undef);
 }
  
 if( $type eq 'camera' ) {
	 return( $self->_camera_action($pos, $com, $val) );
 }
 elsif( $type eq 'motor' ) {
	 return( $self->_motor_action($pos, $mot, $com, $val, $dir) );
 }
 elsif( $type eq 'program' ) {
	 return( $self->_program_action($pos, $com, $val) );
 }
 elsif( $type eq 'delete' ) {
	 	# since delete is a valid type listed in the
		# control hash...
	 return( $self->delete_action($pos) );
 }
 
 return(undef); #?
}



=pod

=head2 add_keyframe(TYPE, POSITION, VALUE, ACTION_POS, MOTOR)

Adds a keyframe of the specified type.  There are four required
arguments, the type of keyframe, the keyframe index (position) for
that type, and which action index (action pos) to trigger. For the
type of 'motor', the motor number may also be specified.
 
The following types are supported, and their maximum values:

  'camera' : # of shots (0-268435456)
  'motor'  : # of steps (0-67108864)
  'time'   : # of mS (0-268435456)


A keyframe triggers when the specified value for the type of
keyframe has been exceeded.  If you add a keyframe to an index
position of an existing keyframe for that type, it will be overwritten.

Keyframes are removed on the engine once executed.

Returns true on success, returns undef and sets the error message
on error.


B<Example:>

 # add keyframe at index zero for camera, to trigger
 # action at index 1 when 500 shots are exceeded
 
 if( ! $moco_obj->add_keyframe('camera', 0, 500, 1) ) {
	 die( $moco_obj->error() );
 }
 
 	# add keyframe at index 1 for motor, (monitoring motor 0)
	# to trigger action at index 2 after 13,000 steps
	
 if( ! $moco_obj->add_keyframe('motor', 1, 13000, 2, 0) ) {
	 die( $moco_obj->error() );
 }


 






=cut


sub add_keyframe {
	
 my $self = shift;
 my $type = shift;
 my $pos  = shift;
 my $val  = shift;
 my $act  = shift;
 my $mot  = shift;
 
 if( ! defined($pos) || $pos > $self->{'total_actions'} ) {
	 $self->error("[add_keyframe] ERROR: Invalid keyframe #\n");
	 return(undef);
 }

 if( ! defined($act) || $act > $self->{'total_actions'} ) {
	 $self->error("[add_keyframe] ERROR: Invalid action #\n");
	 return(undef);
 }
 
 if( ! exists( $self->{'commands'}{'data'}[1]{'keyframe'}[1]{$type} ) ) {
	 $self->error("[add_keyframe] ERROR: Invalid Keyframe Type: $type\n");
	 return(undef);
 }
 
 if( $val > $self->{'max_values'}{'keyframe'}{$type} ) {
	 $self->error("[add_keyframe] ERROR: Value of $val exceeds max value of $self->{'max_values'}{'keyframe'}{$type} for $type\n");
	 return(undef);
 }

 
 if( $type eq 'camera' ) {
	 return( $self->_camera_key($pos, $val, $act) );
 }
 elsif( $type eq 'motor' ) {
	 return( $self->_motor_key($pos, $mot, $val, $act) );
 }
 elsif( $type eq 'time' ) {
	 return( $self->_time_key($pos, $val, $act) );
 }
 
 return(undef);
}




=head2 get_status(TYPE, argument)

Returns the value of a particular operating parameter. The TYPE
parameter specifies which parameter type should be returned. 
Some types require an extra scalar argument.

The following types are supported:	
		
   	'version'	: API version
	'running'	: engine currently running
	'time'		: current run time (ms)
	'shots'		: frames taken
	'interval'	: current interval time
	'exposure'	: exposure length
	'post'		: post-exposure delay
	'exposing'	: camera currently exposing
	
The following types are also supported, and require
an extra argument specifying the motor axis (0-3):

	'motor'		: motor enabled
	'dir'		: direction
	'moved'		: steps moved total
	'home'		: distance from home (signed)
	'end'		: distance from end (signed)
	'max'		: maximum steps
	'ramp'		: ramp rate
	'backlash'	: backlash compensation
	
Returns the requested vaue on success, returns undef and sets 
the error message on error.


B<Example:>

 my $version = $moco_obj->get_status('version');
 
 if( ! defined($version) ) {
	 die( $moco_obj->error() );
 }

 my $motor_0_dir = $moco_obj->get_status('dir',0);
 
 if( ! defined($motor_0_dir) ) {
	 die( $moco_obj->error() );
 }
 






=cut

sub get_status {
  
 my $self  = shift;
 my $type  = shift;
 my $arg_1 = shift;
 
 if( ! defined($type) || ! exists($self->{'status_codes'}{$type}) ) {
   $self->error("[get_status] Error: Invalid status type\n");
   return(undef);
 }
 
 
 my $command  =  pack('C',$self->{'commands'}{'program'}[0]);
 my $sub_com  =  pack('C',$self->{'commands'}{'program'}[1]{'status'});
    $sub_com  .= pack('C',$self->{'status_codes'}{$type});
 
 if( $self->{'status_codes'}{$type} > 8 && $self->{'status_codes'}{$type} < 17 ) {
   # type takes a single argument - motor #
   
   if( !defined($arg_1) || $arg_1 > $self->{'total_motors'} ) {
	 $self->error("[get_status] ERROR: Invalid motor index for command '$type'\n");
	 return(undef);
   }
   
   $sub_com .= pack('C', $arg_1);
 }
 
 
 $command .= pack('C', length($sub_com));
 $command .= $sub_com;

 	# determine if we need to get a signed value
	# back
	
 my $signed = 1;
 $signed    = 2 if( exists($self->{'status_signed'}{$type}) );
 
 return( $self->_openmoco_command($command, $signed) );
}


#-----------------------------------------
# private methods
#-----------------------------------------

sub _camera_action {

 my $self = shift;
 my $pos  = shift;
 my $com  = shift;
 my $val  = shift;

 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] ); 
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'action'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'action'}[1]{'camera'} );
    $subcom  .= pack('C', $pos);
    
 if( $com eq 'enable' ) {
	 $subcom .= pack('Cn', 1, 0);
 }
 elsif( $com eq 'disable' ) {
	 $subcom .= pack('C', 2);
 }
 elsif( $com eq 'interval' ) {
	 $subcom .= pack('Cn', 1, $val);
 }
 elsif( $com eq 'exposure' ) {
	 $subcom .= pack('Cn', 3, $val);
 }
 elsif( $com eq 'exp_mult' ) {
	 $subcom .= pack('Cn', 4, $val);
 }
 
 
 $command .= pack('C', length($subcom));
 
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
} 
 

sub _motor_action {

 my $self = shift;
 my $pos  = shift;
 my $mot  = shift;
 my $com  = shift;
 my $val  = shift;
 my $dir  = shift;
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] ); 
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'action'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'action'}[1]{'motor'} );
    $subcom  .= pack('C', $pos);
    $subcom  .= pack('C', $mot);
    
 if( $com eq 'enable' ) {
	 $subcom .= pack('CCC', 1, $dir, 4);
 }
 elsif( $com eq 'disable' ) {
	 $subcom .= pack('CCC', 0, $dir, 4);
 }
 elsif( $com eq 'set_move' ) {
	 $subcom .= pack('CCCn', 3, $dir, 1, $val);
 }
 elsif( $com eq 'ramp' ) {
	 $subcom .= pack('CCC', 3, $dir, 2, 0);
 }
 elsif( $com eq 'move' ) {
	 $subcom .= pack('CCCn', 3, $dir, 3, $val);
 }
 elsif( $com eq 'set_dir' ) {
     $subcom .= pack('CCC', 3, $dir, 4);
 }
 elsif( $com eq 'arranca' ) {
     $subcom .= pack('CCC', 3, $dir, 4);
 }

 
 $command .= pack('C', length($subcom));
 
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
} 

sub _program_action {

 my $self = shift;
 my $pos  = shift;
 my $com  = shift;

 my $command  = pack('C', $self->{'commands'}{'data'}[0] ); 
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'action'}[0] );
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'action'}[1]{'program'} );
    $subcom  .= pack('C', $pos);
    
 if( $com eq 'stop' ) {
	 $subcom .= pack('C', 1);
 }
 elsif( $com eq 'start' ) {
	 $subcom .= pack('C', 2);
 }
 elsif( $com eq 'pause' ) {
	 $subcom .= pack('C', 3);
 }
 
 $command .= pack('C', length($subcom));
 
 $command .= $subcom;
 
 return( $self->_openmoco_command( $command ) );
} 
	 

sub _camera_key {

 my $self = shift;
 my $pos  = shift;
 my $val  = shift;
 my $act  = shift;
 
 
 my $command  = pack('C', $self->{'commands'}{'data'}[0] );
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[0] ); 
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[1]{'camera'} );
    $subcom  .= pack('C', $pos);
    $subcom  .= pack('N', $val);
    $subcom  .= pack('C', $act);
    
    $command .= pack('C', length($subcom));
    $command .= $subcom;
    
 return( $self->_openmoco_command($command) );
}


sub _time_key {

 my $self = shift;
 my $pos  = shift;
 my $val  = shift;
 my $act  = shift;

 my $command  = pack('C', $self->{'commands'}{'data'}[0] ); 
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[0] ); 
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[1]{'time'} );
    $subcom  .= pack('C', $pos);
    	
    $subcom  .= pack('N', $val);
    $subcom  .= pack('C', $act);
    
    $command .= pack('C', length($subcom));
    $command .= $subcom;
    
 return( $self->_openmoco_command($command) );
}

sub _motor_key {

 my $self = shift;
 my $pos  = shift;
 my $mot  = shift;
 my $val  = shift;
 my $act  = shift;

 my $command  = pack('C', $self->{'commands'}{'data'}[0] ); 
 my $subcom   = pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[0] ); 
    $subcom  .= pack('C', $self->{'commands'}{'data'}[1]{'keyframe'}[1]{'motor'} );
    $subcom  .= pack('C', $pos);
    $subcom  .= pack('C', $mot);
    $subcom  .= pack('N', $val);
    $subcom  .= pack('C', $act);
    
    $command .= pack('C', length($subcom));
    $command .= $subcom;
    
 return( $self->_openmoco_command($command) );
}
    
sub _openmoco_command {
 my $self     = shift;
 my $com_data = shift;
 my $mode	  = shift || 1;
 
 if( ! defined($com_data) ) {
	 $self->error("[_openmoco_command] ERROR: Invalid command");
	 return(undef); 
 }
 
 my $serial = $self->serial_obj();
 
 if( ! defined($serial) ) {
	 $self->error("[_openmoco_command] ERROR: Invalid Serial object\n");
	 return(undef);
 }
 my $lectura = undef;
 $lectura = $serial->input;
 
 my $bytes_sent = $serial->write($com_data);
 
 if( ! $bytes_sent ) {
	 $self->error("[_openmoco_command] ERROR: Unable to write to device\n");
	 return(undef);
 }
 
 if( $bytes_sent != length($com_data) ) {
	 $self->error("[_openmoco_command] ERROR: Incomplete data transmission\n");
	 return(undef);
 }

 my $ret_val = undef; 
 my $informe = $lectura;
  eval {
	
	local $SIG{'ALRM'} = sub { die("Timeout Reading from engine\n"); };

		# get response success/fail from engine	
	alarm( $self->timeout() );
	
		# we use a while loop, as the serial object may
		# return nothing if the buffer is empty for a 
		# period of time. wrpa entire thing in an alarm
		# so we don't wait forever, and can capture a timeout
		
	while( ! defined($ret_val) || ! length($ret_val) ) {	
	  $ret_val = $serial->read(1);
	}
	
		# disable alarm
		
	alarm(0);
	

		# convert return value to number	
	$ret_val = unpack('C', $ret_val);
	 	
		# we always get data length from engine	
	
	alarm( $self->timeout() );	
	my $len = undef;
	
	while( ! defined($len) || ! length($len) ) {
	  $len = unpack('C', $serial->read(1));
	}

	alarm(0);

		# if an unexpected value (anything but 1)
		# is received, die out of the eval,
		# setting $@
		
	 if( $ret_val == 0 ) {
	   die("Engine responded with error\n");
	 }
	 elsif( $ret_val != 1 ) {
	   die("Engine responded with unknown code: $ret_val\n");
	 }
	
	
		# get specified amount of data  
  
	 if( $len > 0 ) {
	   
	   $ret_val = undef;
	
	   	# read each byte from the serial port
	  foreach (1..$len) {
		 my $val = undef;
		 
		 alarm( $self->timeout() );	
		 
		 	# handle empty values
		 while( ! defined($val) || ! length($val) ) {
		   $val .= $serial->read(1);
		 }
		 
		 $ret_val .= $val;
		 alarm(0);		 	
	  }
	   
	   if( $mode ) {
		 
		 	# if we have a positive value for mode,
			# we will try and convert the data read back
			# into an integer, given the data length
			
			# a mode of 1 forces the answer to be unsigned
			# and 2 to be signed
			

			# create a map of unpack templates, based on data len and
			# mode. [mode][length] such that each index position is
			# one less than the actual value, thus a mode of 1 and a
			# length of 4 would use index [0][3]
			
		 my @templates = ( ['C','n','nC','N'], ['c>', 's>', 's>C', 'l>'] );
		
		 $ret_val = unpack( $templates[$mode - 1][$len - 1], $ret_val );

	   }
	 
	   # mode being zero means leave the read data untouched
	 }
	 
	 
  };
  
  	# if an error occured in the eval call above
  if( $@ ) {
	$self->error("[_openmoco_command] ERROR: $@");
	return(undef);
  }
	  
 
 return($ret_val);
}
 

 

sub limpia_buffer {
 my $self     = shift;
 my $cuantos_leo = shift;
 my $serial = $self->serial_obj();
 if( ! defined($serial) ) {
	 $self->error("[_openmoco_command] ERROR: Invalid Serial object\n");
	 return("12345678");
 }
 # $self->lookclear;  # clear buffers
# my $ret_val = undef;
# my $antes = undef;
#  eval {
#	local $SIG{'ALRM'} = sub { die("Timeout Reading from engine\n"); };	
#	alarm( $self->timeout() );  # get response success/fail from engine		
#	while( 1 ) {	
#	  $ret_val .= $serial->read(10);
#	}
#	alarm(0); # disable alarm	 
#  };	
#  if( $@ ) {  # if an error occured in the eval call above
#	$self->error("[_openmoco_command] ERROR: $@");
#	return("error : ".$@);
#  } 
# return($ret_val);
}

1;
#sub _openmoco_command {
#
#  # sends a command to the engine
#  # _openmoco_command(command_data, return_data_mode)
#  #
#  # returns whatever value is sent back from the engine,
#  # undef on error.
#  #
#  # mode determines how to re-interpret any data returned
#  # by the engine:
#  # 0 = don't interpret
#  # 1 = unsigned integer of the given length
#  # 2 = signed integer of the given length
#  
#  
# my $self     = shift;
# my $com_data = shift;
# my $mode	  = shift || 1;
# 
# if( ! defined($com_data) ) {
#	 $self->error("[_openmoco_command] ERROR: Invalid command");
#	 return(undef); 
# }
# 
# my $serial = $self->serial_obj();
# 
# if( ! defined($serial) ) {
#	 $self->error("[_openmoco_command] ERROR: Invalid Serial object\n");
#	 return(undef);
# }
# 
# my $bytes_sent = $serial->write($com_data);
# 
# if( ! $bytes_sent ) {
#	 $self->error("[_openmoco_command] ERROR: Unable to write to device\n");
#	 return(undef);
# }
# 
# if( $bytes_sent != length($com_data) ) {
#	 $self->error("[_openmoco_command] ERROR: Incomplete data transmission\n");
#	 return(undef);
# }
# 
# my $ret_val = undef;
# 
# 	# make sure we get a response to our command
#	# read is blocking, so we use an alarm to timeout
#	# the read from serial, time for timeout is set
#	# by timeout method (additionally, we use our own
#	# timeout to accurately describe the error)
#  sleep(2);
#  eval {
#	
#	local $SIG{'ALRM'} = sub { die("Timeout Reading from engine\n"); };
#
#		# get response success/fail from engine	
#	alarm( $self->timeout() );
#	
#		# we use a while loop, as the serial object may
#		# return nothing if the buffer is empty for a 
#		# period of time. wrpa entire thing in an alarm
#		# so we don't wait forever, and can capture a timeout
#		
#	while( ! defined($ret_val) || ! length($ret_val) ) {	
#	  $ret_val = $serial->read(1);
#	}
#	
#		# disable alarm
#		
#	alarm(0);
#	
#
#		# convert return value to number	
#	$ret_val = unpack('C', $ret_val);
#	 	
#		# we always get data length from engine	
#	
#	alarm( $self->timeout() );	
#	my $len = undef;
#	
#	while( ! defined($len) || ! length($len) ) {
#	  $len = unpack('C', $serial->read(1));
#	}
#
#	alarm(0);
#
#		# if an unexpected value (anything but 1)
#		# is received, die out of the eval,
#		# setting $@
#		
#	 if( $ret_val == 0 ) {
#	   die("Engine responded with error\n");
#	 }
#	 elsif( $ret_val != 1 ) {
#	   die("Engine responded with unknown code: $ret_val\n");
#	 }
#	
#	
#		# get specified amount of data  
#  
#	 if( $len > 0 ) {
#	   
#	   $ret_val = undef;
#	
#	   	# read each byte from the serial port
#	  foreach (1..$len) {
#		 my $val = undef;
#		 
#		 alarm( $self->timeout() );	
#		 
#		 	# handle empty values
#		 while( ! defined($val) || ! length($val) ) {
#		   $val .= $serial->read(1);
#		 }
#		 
#		 $ret_val .= $val;
#		 alarm(0);		 	
#	  }
#	   
#	   if( $mode ) {
#		 
#		 	# if we have a positive value for mode,
#			# we will try and convert the data read back
#			# into an integer, given the data length
#			
#			# a mode of 1 forces the answer to be unsigned
#			# and 2 to be signed
#			
#
#			# create a map of unpack templates, based on data len and
#			# mode. [mode][length] such that each index position is
#			# one less than the actual value, thus a mode of 1 and a
#			# length of 4 would use index [0][3]
#			
#		 my @templates = ( ['C','n','nC','N'], ['c>', 's>', 's>C', 'l>'] );
#		
#		 $ret_val = unpack( $templates[$mode - 1][$len - 1], $ret_val );
#
#	   }
#	 
#	   # mode being zero means leave the read data untouched
#	 }
#	 
#	 
#  };
#  
#  	# if an error occured in the eval call above
#  if( $@ ) {
#	$self->error("[_openmoco_command] ERROR: $@");
#	return(undef);
#  }
#	  
# 
# return($ret_val);
#}
 


#eval {
#  	$lectura = $serial->lookfor();
#  	if ($lectura eq "") {die("He enviado pero no tengo respuesta(" .$lectura. ")" );}
#  	$ret_val = unpack('C', $lectura );  # lo convertimos a número
#  	   	 
# 	if( $ret_val == 0 ) { die(" el primer byte es 00\n");	 }
#	elsif( $ret_val != 1 ) { die(" El motion responde con: $ret_val\n"); }
#	$informe .= "primer byte(" .$ret_val. " ";
#    $ret_val = undef; 	
#  	my $len = undef; 
#  	$len = $serial->lookfor();
#  	if ($len eq "") {die("No he recibido datos de longitud\n");}
#  	$len = unpack('C', $len );  # lo convertimos a número
#  	$informe .= "len =(" .$len. ") ";
#  	if (1 != 0) {die($informe)};
#    if( $len > 0 ) {     # get specified amount of data  
#	  foreach (1..$len) { $ret_val .= $serial->lookfor();} # se intentan leer los bytes indicados
#	 }
#	 if ($len != length($ret_val)) {die ("la respuesta es incompleta")}; 
#	 if( $mode ) {
#		my @templates = ( ['C','n','nC','N'], ['c>', 's>', 's>C', 'l>'] );
#		$ret_val = unpack( $templates[$mode - 1][$len - 1], $ret_val );
#	   }   # mode being zero means leave the read data untouched
#	 $informe .= "retval =(" .$ret_val. ")"; 
#	 die($informe);  
#  }; # fin del eval 
#	 
#  # if an error occured in the eval call above
#  if( $@ ) {
#	$self->error("[_openmoco_command] ERROR: $@");
#	return(undef);
#  }  
# return($ret_val);

