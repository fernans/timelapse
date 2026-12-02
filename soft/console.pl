#/usr/bin/perl
#
#
# OpenMoco: Slim
#
#   A lightweight OpenMoco user-interface.
#
#  (c) 2009-2010 C. A. Church
#
#    This program is free software: you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation, either version 3 of the License, or
#    (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
#
#------------------------------------------------


	# a begin block to determine which serial port
	# library to open
	
BEGIN {

  if( $^O =~ /MSWin/ ) {
	
		# MSWindows opersting systems
		
  	require Win32::SerialPort;
	import Win32::SerialPort qw( :STAT 0.19 );
	
		# define our connection routine using Win32
		
	*main::connect_serial = sub {
	  		
	  	my $port = shift;
		
		my $com = Win32::SerialPort->new($port);

		if( ! defined($com) ) {
		  die("Unable to initialize COM port.\n");
		}

		return($com);
	};
	
  }
  elsif( $^O =~ /(?:linux|darwin)/ ) {
		# linux or OSX
  	require Device::SerialPort;
	import Device::SerialPort qw( :PARAM :STAT 0.07 );

	*main::connect_serial = sub {
	  		
	  	my $port = shift;
		
		my $com = Device::SerialPort->new($port);

		if( ! defined($com) ) {
		  die("ERROR: Can't Open $port: $^E\n");
		}

		return($com);
	};

  }
  else {
  	die("ERROR: Unsupported System Architecture: $^O\n");
  }
} # end BEGIN block
#-------------------------------------------------


 # turn off stdout/stderr buffering
 
$| = 0; select(STDERR); $| = 0; select(STDOUT);

use lib '.';

use strict;
use warnings;

use Time::HiRes qw(sleep);

use OpenMoco::Interface::motiontimer5;

our $VERSION = '0.12';

my $script_file = shift;

my %top_data;
our %help;

$top_data{'commands'} = {

  		# command => [script mode, min arguments, command, required_conn]
		
	'help'    	  => [0, 0, \&help, 0],
	'exit'    	  => [1, 0, \&scr_exit, 0],
	'sleep'   	  => [1, 1, \&scr_sleep, 0],
	'port'    	  => [1, 1, \&scr_set_port, 0],
	'debug'   	  => [1, 1, \&scr_debug, 0],
	'connect' 	  => [1, 0, \&scr_connect, 0],
	'load'        => [1, 1, \&scr_load , 0],
	'set_motor'   => [1, 1, \&scr_motor, 1],
	'set_camera'  => [1, 1, \&scr_camera, 1],
	'start'		  => [1, 0, \&scr_start, 1],
	'stop'		  => [1, 0, \&scr_stop, 1],
	'pause'		  => [1, 0, \&scr_pause, 1],
	'home'		  => [1, 1, \&scr_home, 1],
	'interval'	  => [1, 1, \&scr_int, 1],
	'keyframe'	  => [1, 4, \&scr_key, 1],
	'action'	  => [1, 2, \&scr_act, 1],
	'move'		  => [1, 3, \&scr_move, 1],
	'echo'		  => [1, 0, \&scr_echo, 0],
	'alt'		  => [1, 2, \&scr_alt, 1],
	'status'	  => [1, 1, \&scr_stat, 1],
	'shoot'		  => [1, 1, \&scr_shoot, 1],
	'kill'		  => [1, 1, \&scr_kill, 1],
	'stepper'	  => [1, 2, \&scr_step, 1],
	'ramp'        => [1, 1, \&scr_ramp, 1],
	'exp_mod'     => [1, 1, \&scr_exp, 1],
	'version'	  => [0, 0, sub{ print "\nOpenMoco Slim v$VERSION\n\n" }, 0],
};

	# available command aliases
	
$top_data{'com_alias'} = {
  
  	'h'		  => 'help',
	'?'		  => 'help',
	'verbose' => 'debug',
	'c'		  => 'connect',
	'quit'	  => 'exit',
	'q'		  => 'exit',
	'int'	  => 'interval',
	'key'	  => 'keyframe',
	'act'	  => 'action',
	'motor'	  => 'set_motor',
	'camera'  => 'set_camera',
	's'		  => 'status',
	'stat'	  => 'status',
	'cam'	  => 'camera'
	
	
};

$top_data{'debug'}       = 0;
$top_data{'silent'}      = 0;
$top_data{'port'}        = undef;
$top_data{'connected'}   = 0;
$top_data{'script_mode'} = ( defined($script_file) && length($script_file) ) ? 1 : 0;
$top_data{'com_cnt'}	 = 1;

$top_data{'om_obj'}      = OpenMoco::Interface::Motiontimer5->new();


require("./slim-help.pl");



  print("OpenMoco Slim Interface Version $VERSION\n");
  print("(c) 2009, 2010 C. A. Church\n");
  print("This program is free software distributed under the terms of the GNU GPL v3\n");

if( ! $top_data{'script_mode'} ) {
  	
  	# not in scripting mode, prompt for input
	
  print("\n\nType 'help' for help\n");
  
  my $input;
  
  while(1) {
	
	print("[$top_data{'com_cnt'}] > ");
	
	chomp($input = <>);
	
	$input =~ s/\r//g;
	
	my @in_arr = split(/\s+/, $input);
	
	interpret_command(\@in_arr);
  }
}
else {
  # in scripting mode

  print("Script Mode: Reading $script_file\n");
  
  if( ! open(TRFH, $script_file) ) {
	print("ERROR: Could not open script file $script_file -> $!\n");
  }
  
  while(<TRFH>) {
	
	my $input = $_;
	
	chomp;
	s/\r//g;

		# skip comments and blank lines
	next if(/^\s*#|^\s*$/);
	
		# trim off trailing comments
	$input = $1 if(/^(.*)\s*#/);
	
	my @in_arr = split(/\s+/, $input);
	
	interpret_command(\@in_arr);
  }
}

	
#---------------------------------
# Core functions
#---------------------------------

sub do_debug {
  
  return($top_data{'debug'});
}

sub do_print {
  
  if( ! $top_data{'silent'} ) {
	print( shift );
  }

 return(1);  
}


sub interpret_command {

 # interpret and execute commands input via the interactive CLI or the
 # script reader
 
  my $aRef = shift;
  
  if( ! defined($aRef) || $#{ $aRef } < 0 || 
	  ! defined($aRef->[0]) || ! length($aRef->[0]) ) {
    	# no actual command was input
	return();
  }
  
  do_debug() && print 'DBG: ' . join(':', @{ $aRef }) . "\n";
  
  my $com = shift(@{ $aRef });
  
  if( ! exists($top_data{'commands'}{$com}) ) {
	  if( ! exists($top_data{'com_alias'}{$com}) ) {
		do_print("Unknown Command: $com\n");
		return(undef);
	  }
	  else {
		$com = $top_data{'com_alias'}{$com};
	  }
  }
  
  my $com_ref = $top_data{'commands'}{$com};
  
  	# check for unsupported scripting commands, e.g. help
  if( $top_data{'script_mode'} && ! $com_ref->[0] ) {
		# we always print this warning, don't use do_print
	print(STDERR "WARNING: Command '$com' not supported in scripting mode.\n");
	return(undef);
  }

	  # make sure that we have the required number of arguments
	
  if( $#{ $aRef } < ( $com_ref->[1] - 1 ) ) {
		# we always print this error, don't use do_print
	print(STDERR "ERROR: Command '$com' requires $com_ref->[1] arguments.\n");
	return(undef);
  }

  	# determine if the command needs to be connected
	# to run
	
  if( $top_data{'connected'} < $com_ref->[3] ) {
		# we always print this warning, don't use do_print
	print(STDERR "WARNING: Command '$com' must be connected to run.\n");
	return(undef);
  }

  
  $top_data{'com_cnt'}++;
  
	
  	# execute given function
	  
  $com_ref->[2]->($aRef);
  
	# delay for commands sending to engine

  sleep(0.25) if($com_ref->[3]);
  
  return(1);
}



#---------------------------------
# Help content
#---------------------------------



sub help {

 my $aRef = shift;
 
 if( !defined($aRef->[0]) || !exists($help{$aRef->[0]}) ) {

   # if no aergument given, or unknown argument is given...
	print <<EOM
Available commands:

 help, version, exit, sleep, port, debug, connect, load, 
 set_motor, set_camera, interval, kill, keyframe, action, home, 
 move, start, stop, pause, status, shoot, step, ramp, exp_mod
 
For help with a specific command, type 'help <command>'

For general information, type 'help general'

EOM
 }
 else {
   
   
   print "$help{$aRef->[0]}\n\n";
 }
 
}


#---------------------------------
# Script/Command functions
#---------------------------------
	
sub scr_exit {
  
  do_print("Goodbye!\n");
  exit();
}

sub scr_sleep {
  
  my $aRef = shift;
  my $tm   = $aRef->[0];
  return(0) if( $tm !~ /^\d+$/ );
  
  do_debug() and do_print("Sleeping $tm\n");
  
  sleep( $tm );
  
  return($tm);
}

sub scr_debug {
 
  my $aRef = shift;
  $top_data{'debug'} = $aRef->[0];
}

sub scr_set_port {
  
  my $aRef = shift;

  do_debug() and do_print("Set COM Port: $aRef->[0]\n");
   
  $top_data{'port'} = $aRef->[0];
}

sub scr_connect {

  my $com;
  
  if( defined($top_data{'port'}) ) {
	eval { $com = connect_serial( $top_data{'port'} ) };
	
	if( $@ ) {
	  do_print("ERROR: [connect] Could not connect to $top_data{'port'}: $@\n");
	  return(0);
	}
	
  }
  else {
    do_debug() and do_print("Connect: No port defined.\n");
	return(0);
  }


 if( ref($com) eq 'Win32::SerialPort' ) {
   		# only do this for Win32
	$com->initialize()
 }
	
 $com->baudrate(115200);
 $com->parity('none');
 $com->databits(8);
 $com->stopbits(1);
 $com->write_settings();

 do_debug() and do_print("Connect: Connected to Engine on port $top_data{'port'}\n");

 	# set serial obj for openmoco api
 $top_data{'om_obj'}->serial_obj($com);

 $top_data{'connected'} = 1;
  
 return(1);
 
}


  # program control
  
sub scr_start {

 do_debug() and do_print("Starting Execution\n");
 
 if( ! $top_data{'om_obj'}->start() ) {
   print(STDERR "ERROR: Could Not Start: " . $top_data{'om_obj'}->error() );
   return(undef);
 }
 
 return(1);
}


sub scr_stop {

 do_debug() and do_print("Stopping Execution\n");
 
 if( ! $top_data{'om_obj'}->stop() ) {
   print(STDERR "ERROR: Could Not Stop: " . $top_data{'om_obj'}->error() );
   return(undef);
 }
 
 return(1);
}

sub scr_pause {

 do_debug() and do_print("Pausing Execution");
 
 if( ! $top_data{'om_obj'}->pause() ) {
   print(STDERR "ERROR: Could Not Pause: " . $top_data{'om_obj'}->error() );
   return(undef);
 }
 
 return(1);
 
}


 # set functions
 
sub scr_motor {
  
 my $aRef = shift;
 
 if( $#{$aRef} < 1 ) {
   print(STDERR "[set_motor] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 my $mot = $aRef->[0];
 
 if( $mot !~ /^\d+$/ || $mot > 4 ) {
   print(STDERR "[set_motor] ERROR: Invalid Motor $mot\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->set_motor($mot, $aRef->[1], $aRef->[2]) ) {
   print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }

 if( do_debug() ) {
   do_print("[set_motor] Set Motor $mot '$aRef->[1]' => '$aRef->[2]'\n");
 }
 
 return(1);
}
   
sub scr_camera {
  
 my $aRef = shift;
 
 	# for on/off command...
 if( defined($aRef->[0]) && $aRef->[0] =~ /on|off/ ) {
   
   if( ! $top_data{'om_obj'}->camera($aRef->[0]) ) {
	 print(STDERR $top_data{'om_obj'}->error() );
	 return(undef);
   }

   if( do_debug() ) {
     do_print("[set_camera] Set Camera Enable/Disable => '$aRef->[0]'\n");
   }
   
   return(1);
 }

 
 if( $#{$aRef} < 1 ) {
   print(STDERR "[set_camera] ERROR: Not Enough Arguments\n");
   return(undef);
 }

 
 if( defined($aRef->[0]) && $aRef->[0] =~ /rep_act|rep_com/ ) { 
   	# extra arguments for rep_act and rep_com
   if( ! $top_data{'om_obj'}->set_camera($aRef->[0], $aRef->[1], $aRef->[2]) ) {
	 print(STDERR $top_data{'om_obj'}->error() );
	 return(undef);
   }
   
   return(1);
 }
   
 
 	# all other commands...
	
 if( ! $top_data{'om_obj'}->set_camera($aRef->[0], $aRef->[1]) ) {
   print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }

 if( do_debug() ) {
   do_print("[set_camera] Set Camera '$aRef->[0]' => '$aRef->[1]'\n");
 }
 
 return(1);
}


sub scr_move {
  
 my $aRef = shift;
 
 if( $#{$aRef} < 2 ) {
   print(STDERR "[move] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->move_motor($aRef->[0], $aRef->[1], $aRef->[2]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[move] Move Motor '$aRef->[0]', Dir '$aRef->[1]', Steps '$aRef->[2]'\n");
 }

 return(1);
}


sub scr_echo {
  
  my $aRef = shift;
  
  my $str = join(' ', @{ $aRef }) . "\n";
  
  print($str);
}

sub scr_load {

  my $aRef = shift;
  
  my $script_file = $aRef->[0];
  
  if( ! open(TRFH, $script_file) ) {
	print("ERROR: Could not open script file $script_file -> $!\n");
	return(undef);
  }
  
  while(<TRFH>) {
	
	
	chomp;
	s/\r//g;

		# skip comments and blank lines
	next if(/^\s*#|^\s*$/);

	my $input = $_;
	
		# trim off trailing comments
	$input = $1 if(/^(.*)\s*#/);
	
	my @in_arr = split(/\s+/, $input);
	
	interpret_command(\@in_arr);
  }

  return(1);
}


sub scr_act {
  
 my $aRef = shift;
 
 if( $#{$aRef} < 1 ) {
   print(STDERR "[action] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->add_action($aRef->[0], $aRef->[1], $aRef->[2], $aRef->[3],$aRef->[4],$aRef->[5]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[action] Added action type '$aRef->[0]' at index '$aRef->[1]'\n");
 }

 return(1);
}


sub scr_key {
  
 my $aRef = shift;
 
 if( $#{$aRef} < 2 ) {
   print(STDERR "[keyframe] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->add_keyframe($aRef->[0], $aRef->[1], $aRef->[2], $aRef->[3],$aRef->[4]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[keyframe] Added keyframe type '$aRef->[0]' at index '$aRef->[1]'\n");
 }

 return(1);
}

sub scr_home {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[home] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->motor_home($aRef->[0]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[home] Sent motor '$aRef->[0]' home\n");
 }

 return(1);

  
}

sub scr_int {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[interval] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->set_camera('cycle', $aRef->[0]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[interval] Set camera cycle interval to '$aRef->[0]' seconds\n");
 }

 return(1);

  
}

sub scr_step {

 my $aRef = shift;
 
 if( $#{$aRef} < 1 ) {
   print(STDERR "[interval] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->step_control($aRef->[0], $aRef->[1]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[stepper] Set step control param '$aRef->[0]' to '$aRef->[1]'\n");
 }

 return(1);

  
}


sub scr_stat {
  
 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[status] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 my $ret = $top_data{'om_obj'}->get_status($aRef->[0], $aRef->[1]);
 
 if( !defined($ret)  ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 else {
   if( $#{ $aRef } > 0 ) {
	 do_print("$aRef->[0], $aRef->[1] = $ret\n");
   }
   else {
	 do_print("$aRef->[0] = $ret\n");
   }
   
 
 return(1);
 }
 
}

sub scr_shoot {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[shoot] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->shoot($aRef->[0]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[shoot] Triggered $aRef->[0] mS exposure\n");
 }

 return(1);
}

 
sub scr_kill {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[kill] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 my $flg = $aRef->[0] ? 1 : 0;
 
 if( ! $top_data{'om_obj'}->motor_kill($flg) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[kill] Turned $aRef->[0] motor kill\n");
 }

 return(1);
}
  

sub scr_ramp {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[ramp] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->ramp_motor($aRef->[0]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[ramp] Triggered ramp for motor # $aRef->[0]\n");
 }

 return(1);
}

sub scr_exp {

 my $aRef = shift;
 
 if( $#{$aRef} < 0 ) {
   print(STDERR "[exp_mod] ERROR: Not Enough Arguments\n");
   return(undef);
 }
 
 if( ! $top_data{'om_obj'}->exposure_act_mod($aRef->[0]) ) {
    print(STDERR $top_data{'om_obj'}->error() );
   return(undef);
 }  
 
 if( do_debug() ) {
   do_print("[exp_mod] Set Exposure Action Modifier to $aRef->[0]\n");
 }

 return(1);
}


sub scr_alt {
  
  print(STDERR "[alt] Whoops. Guess you caught me being lazy.\n");
  return(1);
}


