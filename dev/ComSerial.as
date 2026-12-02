package  {
	
	import flash.utils.ByteArray;
	import flash.utils.getQualifiedClassName;
	import flash.system.Capabilities;
	
	public class ComSerial {
		
		private var _internal:ComSerial=null;
		
		public function ComSerial() {
			if (getQualifiedClassName(this)=="ComSerial") {
				// base constructor code
				if (_internal!=null) _internal._delete();
				
				_internal=null;
				//CONFIG::Windows {
				//	_internal=new ComSerialWindows(); // in windows
				//}
				//CONFIG::Android {
					_internal = new ComSerialAndroid(); // in android
				//}
				
				/*
				if((Capabilities.os.indexOf("Windows") >= 0)) {
					 _internal=new ComSerialWindows(); // in windows
				} else if((Capabilities.os.indexOf("Mac") >= 0)) {
					// NOT SUPPORTED // in mac
				} else if((Capabilities.os.indexOf("Linux") >= 0)) {
					// NOT SUPPORTED // in linux
				} else if ((Capabilities.manufacturer.indexOf("Android") >=0)) {
					_internal = new ComSerialAndroid(); // in android
				}
				//*/
			}
		}
		
		public function setPort(_port:Number=NaN) {
			if (_internal!=null) _internal.setPort(_port);
		}
		
		public function setBaud(_baudrate:Number=NaN) {
			if (_internal!=null) _internal.setBaud(_baudrate);
		}
		
		public function isReady():Boolean {
			if (_internal!=null) return _internal.isReady();
			else return false;
		}
		
		public function connect(_port:Number=NaN,_baud:Number=NaN):Boolean {
			if (_internal!=null) return _internal.connect(_port,_baud);
			else return false;
		}
		
		public function disconnect():Boolean {
			if (_internal!=null) return _internal.disconnect();
			else return false;
		}
		
		public function isConnected():Boolean {
			if (_internal!=null) return _internal.isConnected();
			return false;
		}
		
		public function _delete() {
			if (_internal!=null) _internal._delete();
			_internal=null;
		}
		
		public function write(comdata:ByteArray=null):Number {
			if (_internal!=null) return _internal.write(comdata);
			else return 0;
		}
		
		public function read(amount:uint=1):ByteArray {
			if (_internal!=null) return _internal.read(amount);
			else return null;
		}
		
		public function reset() {
			if (_internal!=null) _internal.reset();
		}
		
		public function ttrace(s:Object) {
			if (_internal!=null) _internal.ttrace(s);
		}
		
		public function setConsole(c:TimeLapseConsole=null) {
			if (_internal!=null) _internal.setConsole(c);
		}

	}
	
}
