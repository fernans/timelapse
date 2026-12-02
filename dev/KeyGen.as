package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	public class KeyGen extends MovieClip {
		
		private var req:String=null;
		private var act:String=null;
		
		private var cripto:CriptoLib=new CriptoLib();
		private var formato:Array=[4,4,4,4]; // xxxx-xxxx-xxxx-xxxx
		
		public function KeyGen() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			
			bActivate.addEventListener(MouseEvent.CLICK, bActivateClick);
			bRandom.addEventListener(MouseEvent.CLICK, bRandomClick);
			request.addEventListener(Event.CHANGE, requestChange);
			request.restrict="0-9ABCDEF\\-";
			correccion.gotoAndStop(1);
		}
		
		public function requestChange(e:Event=null) {
			activation.text="";
			decoded.text="";
			correccion.gotoAndStop(1);
		}
		
		public function bActivateClick(e:Event=null) {
			req=cripto.unformat(request.text)
			act=generar(req)
			activation.text=cripto.format(act,formato);
			var res:String=comprobar(req,act)
			correccion.gotoAndStop((res==req)?"ok":"fail");
			decoded.text=cripto.format(res,formato);
		}
		
		public function bRandomClick(e:Event=null) {
			req=cripto.generateRandomKey(16)
			request.text=cripto.format(req,formato);
			bActivateClick(null);
		}		
		
		public function generar(req:String):String {
			return cripto.encryptString(req,req);
		}
		
		public function comprobar(req:String, act:String):String {
			return cripto.decryptString(act,req);
		}
		
		
	}
	
}
