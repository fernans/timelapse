package  {
	
		import flash.events.MouseEvent;
		
	public class test2 {

		private var ready:Boolean=false;
		private var connected:Boolean=false;
		private var port:Number=1;
		private var baudrate:Number=115200;
		private var parity:String="none";
		private var databits:Number=8;
		private var stopbits:Number=1;
		
		public function test2() {
			// constructor code
			ssDebug.trace("aqui2")
			ssCore.Plugin.load({plugin:"serialio", alias:"com"},{callback:pluginLoaded});//, scope:this});
		}
				
		public function pluginLoaded(return_obj, callback_obj, error_obj)	{
			ssDebug.trace("pluginLoaded");
		}
		
		public function boton(e:MouseEvent) {
			trace("enter...");
			var ret_obj=ssCore.com.open({port:"com"+port, baudRate:baudrate, parity:parity, dataBits:databits, stopBits:stopbits},{callback:getConnection}); 
			//ssDebug.trace(">>> "+ret_obj.success);
			/*
			ssDebug.trace(ret_obj);
			ssDebug.trace(ret_obj.success);
			ssDebug.trace(ret_obj.result);
			ssDebug.trace("-----");
			connected=ret_obj.success;
			if (!connected) {
				ssDebug.trace(ret_obj.success); 
				ssDebug.trace("ERROR: [connect] "+ret_obj.Error.description);
			} else {
				ssCore.com.setNotify({event:"onReceive"}, {callback:onReceiveHandler});
				ssCore.com.read({}, {sync:false});
				internalBuffer=new ByteArray();
			}
			//*/
		}
		
		public function boton2(e:MouseEvent) {
				var ret_obj=ssCore.com.close();
				 ssDebug.trace(ret_obj.success);
				 if (!ret_obj.success)	 ssDebug.trace("ERROR: [disconnect] "+ret_obj.Error.description);
		}
		
		public function getConnection(return_obj, callback_obj, error_obj)	{
			ssDebug.trace("connection: "+return_obj.success);
			connected=return_obj.success;
			if (!connected) {
				ssDebug.trace("ERROR: [connect] "+return_obj.Error.description);
			} else {
				ssCore.com.setNotify({event:"onReceive"}, {callback:onReceiveHandler});
				ssCore.com.read({}, {sync:false});
			}
		}

		// No data is received by onReceiveHandler function until you call the SerialIO.read function.
		public function onReceiveHandler(ret_obj, cb_obj, err_obj)	{
			ssDebug.trace ("serial received something");
			if (ret_obj.success){
					ssDebug.trace(ret_obj.result);
					//if (internalBuffer!=null) {
					//	internalBuffer.writeBytes(ret_obj.result);
					//}
			}else{
				ssDebug.trace(ret_obj.Error.description);
			}
		}

	}
	
}
