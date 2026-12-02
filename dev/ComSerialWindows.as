package  {
	import flash.utils.ByteArray;
	import com.quetwo.Arduino.ArduinoConnector;
	import flash.events.ProgressEvent;
	import flash.events.Event;
	
	public class ComSerialWindows extends ComSerial {

		private var arduino:ArduinoConnector=null;
		public var con:TimeLapseConsole=null
		
		private var ready:Boolean=false;
		private var connected:Boolean=false;
		private var port:Number=1;
		private var baudrate:Number=115200; //9600; //115200;
		private var parity:String="none";
		private var databits:Number=8;
		private var stopbits:Number=1;
		
		private var internalBuffer:Vector.<int>=null;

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
				connected=arduino.connect("COM"+port,baudrate);
				ttrace("conectado = "+connected);
				if (connected) {
					internalBuffer=new Vector.<int>();
					arduino.addEventListener(ProgressEvent.SOCKET_DATA,onReceiveHandler);
				} else disconnect();
				return connected;
			} else return false;
		}
		
		override public function disconnect():Boolean {
			//if (connected) {
				 arduino.removeEventListener(ProgressEvent.SOCKET_DATA,onReceiveHandler);
				 arduino.flush(); // clear output buffer
				 if (arduino.bytesAvailable>0) { // clear input buffer
					 while (arduino.bytesAvailable>0) arduino.readByte();
				 }
				 arduino.close();
				 arduino.dispose();
				 arduino=null;
				 /*
				 var ret_obj=ssCore.com.close();
				 while (ret_obj.success==false) {
				 	//ssDebug.trace(ret_obj.success);
				 	ssDebug.trace("ERROR: [disconnect] "+ret_obj.Error.description);
					ssDebug.trace("trying again...");
					ret_obj=ssCore.com.close();
				 }
				 //*/
				 ttrace("disconnected");
				 connected=false;
				 //ready=false;
				 internalBuffer=null;
			//}
			return !connected;
		}
		
		override public function _delete() {
			//if (connected) 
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
			var toSend:Number=comdata.bytesAvailable;
			if (this.ready && arduino.portOpen) {
				var r:Boolean=true;
				while (r && comdata.bytesAvailable>0) {
					var i:int=comdata.readByte();
					ttrace("> "+i.toString(16));
					r=arduino.writeByte(i);
					//ttrace(r);	// true
				}
				arduino.flush();
				//ttrace(arduino.bytesAvailable);
				if (!r) return 0;			
			}
			return toSend;
		}
		
		override public function read(amount:uint=1):ByteArray {
			var ret:ByteArray=null;
			if (internalBuffer!=null) {
				if (internalBuffer.length>=amount) {
					ret=new ByteArray();
					for (var i:uint=0;i<amount;i++) {
						ret.writeByte(internalBuffer.shift());
					}
					ret.position=0;
				}
			}
			return ret;
		}
		
		override public function reset() {
			if (internalBuffer!=null) internalBuffer=new Vector.<int>();
		}
		
		public function onReceiveHandler(e:Event=null) {
			ttrace("onReceiveHandler");
			if (e!=null) {
				var a:ArduinoConnector=(e.target as ArduinoConnector);
				if (internalBuffer!=null && a!=null) {
					//ttrace(a.bytesAvailable);
					while (a.bytesAvailable>0) {
						var i:int=a.readByte();
						internalBuffer.push(i);
						ttrace("< "+i.toString(16));
					}
					//ttrace(a.bytesAvailable);
				}
			}
		}
		
		override public function ttrace(s:Object) {
			/// activar SOLO para depurar (ComSerial en la Consola general)
			 if (con!=null) con.ttrace("ComSerialWin ::: "+s.toString());
		}
		
		override public function setConsole(c:TimeLapseConsole=null) {
			con=c;
		}
		
	} 
	
}
