package  {
	import flash.utils.ByteArray;
	import com.cubensisproject.ANE.arduinoConnector.ArduinoConnector;
	import flash.events.ProgressEvent;
	import flash.events.Event;
	
	public class ComSerialAndroid extends ComSerial {

		private var arduino:ArduinoConnector=null;
		public var con:TimeLapseConsole=null
		
		private var ready:Boolean=false;
		private var connected:Boolean=false;
		private var port:Number=1;
		private var baudrate:Number=115200; //9600; //115200;
		private var parity:String="none";
		private var databits:Number=8;
		private var stopbits:Number=1;
		
		//private var internalBuffer:Vector.<int>=null;

		public function ComSerialWindows() {
			// constructor code
			crearArduinoConnector();
		}
		
		public function crearArduinoConnector() {
			ttrace("creando ArduinoConector");
			/*
			if (arduino!=null) {	// eliminar antiguo, antes de crear nuevo
				arduino.dispose();
				arduino=null;
			}
			//*/
			arduino = new ArduinoConnector();
			if (arduino.isSupported()) {
				ready=true;
			} else {
				ready=false;
			}
			ttrace("ready: "+ready);
		}
		
		override public function setPort(_port:Number=NaN) {
			if (!isNaN(_port)) port=_port;
		}
		
		override public function setBaud(_baudrate:Number=NaN) {
			if (!isNaN(_baudrate)) baudrate=_baudrate;
		}
		
		override public function isReady():Boolean {
			return ready;
		}
		
		override public function connect(_port:Number=NaN,_baud:Number=NaN):Boolean {
			setPort(_port);
			setBaud(_baud);
			if (arduino==null) {
				crearArduinoConnector();
			}
			//var dockIcon:DockIcon = NativeApplication.nativeApplication.icon as DockIcon;
     		//dockIcon.bounce();
			if (ready) {
				ttrace("conectando... COM"+port+" , "+baudrate);
				connected=arduino.connect(port,baudrate);
				//connected=arduino.connect("COM"+port,baudrate);
				ttrace("conectado = "+connected);
				if (connected) {
					arduino.setBaudrate(baudrate);
					//internalBuffer=new Vector.<int>();
					//arduino.addEventListener(ProgressEvent.SOCKET_DATA,onReceiveHandler);
				} else disconnect();
				return connected;
			} else return false;
		}
		
		override public function disconnect():Boolean { 
			if (arduino!=null) {	 
				 if (arduino.isConnected()) {
					 if (arduino.bytesAvailable()>0) { // clear input buffer
						 arduino.reset();
						 //arduino.read(arduino.bytesAvailable());
					 }
					 connected=!arduino.disconnect();
					 ttrace("disconnected");
				 }
			}
			return !connected;
		}
		
		override public function _delete() {
			disconnect();
			arduino.dispose();
			arduino=null;
		}
		
		override public function isConnected():Boolean {
			return connected;
		}
		
		override public function write(comdata:ByteArray=null):Number {
			//ttrace("write: ");
			comdata.position=0;
			var toSend:Number=0;
			if (comdata.bytesAvailable>0) {
				if (this.ready && arduino.isConnected()) {
					toSend=arduino.write(comdata);
					comdata.position=0; // rewind
					while (comdata.bytesAvailable>0) {
						var i:Number=comdata.readByte();
						if (i<0) i+=256;
						ttrace("> "+i.toString());
					}
				}		
			}
			return toSend;
		}
		
		override public function read(amount:uint=1):ByteArray {
			var ret:ByteArray=null;
			if (this.ready && arduino.isConnected() && arduino.bytesAvailable()>0) {
				ret=arduino.read(amount);
				ret.position=0;
				ttrace("< ("+ret.bytesAvailable+"/"+amount+")");
			}
			return ret;
		}
		
		override public function reset() {
			arduino.reset();
		}
		
		override public function ttrace(s:Object) {
			/// activar SOLO para depurar (ComSerial en la Consola general)
			 if (con!=null) con.ttrace("ComSerialAnd ::: "+s.toString());
		}
		
		override public function setConsole(c:TimeLapseConsole=null) {
			con=c;
		}
		
	} 
	
}
