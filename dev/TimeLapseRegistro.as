package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.net.SharedObject;
	import flash.desktop.NativeApplication;
	import flash.ui.Keyboard;
	import flash.events.KeyboardEvent;
	import flash.events.MouseEvent;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.text.TextField;	
	
	public class TimeLapseRegistro extends MovieClip {
		
		private const ESTADO_CHECK:Number=0;
		private const ESTADO_ENTERCODE:Number=1;
		private const ESTADO_OK:Number=2;
		private const ESTADO_FAIL:Number=3;
		private const ESTADO_END:Number=4;
		private var estado:Number=-1;
		
		private var so:SharedObject=null;
		private var req:String=null;
		private var act:String=null;
		
		private var cripto:CriptoLib=new CriptoLib();
		private var formato:Array=[4,4,4,4]; // xxxx-xxxx-xxxx-xxxx (seria mejor: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx)
		private var formatoLen:Number=16;	// 16 (32 seria mejor)
		
		public function TimeLapseRegistro() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event=null) {
			addEventListener(Event.ADDED_TO_STAGE, init);
			setEstado(ESTADO_CHECK);
		}
				
		public function setEstado(n:Number) {
			// salir del estado antiguo
			switch (estado) {
				case this.ESTADO_CHECK:
					// nada que hacer
				break;
				case this.ESTADO_ENTERCODE:
					bActivate.removeEventListener(MouseEvent.CLICK, bActivateClick);
				break;
				case this.ESTADO_OK:
					// tras pausa, nada que hacer
				break;
				case this.ESTADO_FAIL:
					// tras pausa, nada que hacer
				break;
				case this.ESTADO_END:
					// nunca se sale de este estado
				break;
				default:break;
			}
			// asignar nuevo estado
			estado=n;
			// entrar al estado nuevo
			switch (estado) {
				case this.ESTADO_CHECK:
					this.gotoAndStop("check");
					// leer informacion de registro
					so = SharedObject.getLocal("TimeLapseApp","/");
					req=so.data.a;
					act=so.data.b;
					if (req==null) {
						// no hay request code, (es el primer arranque): generar codigo request
						req=cripto.generateRandomKey(formatoLen);
						// almacenarlo (para que sea el mismo en otros arranques)
						so.data.a=req;
						so.flush();
					}
					if (!validar(req,act)) { // comprobar codigo
						// no tiene codigo valido... (o request recien creado)
						setEstado(this.ESTADO_ENTERCODE);
					} else { // tiene registro valido...
						setEstado(this.ESTADO_END);
					}
				break;
				case this.ESTADO_ENTERCODE:
					this.gotoAndStop("enterCode");
					bActivate.addEventListener(MouseEvent.CLICK, bActivateClick);
					tRequestCode.text=cripto.format(req,formato);
					tActivationCode.text="";
					tActivationCode.restrict="0-9ABCDEF\\-";
				break;
				case this.ESTADO_OK:
					gotoAndStop("ok");
					so.data.b=act;
					so.flush();
					var t1:Timer=new Timer(3*1000,1);
					t1.addEventListener(TimerEvent.TIMER,finOk);
					t1.start();
				break;
				case this.ESTADO_FAIL:
					gotoAndStop("fail");
					var t2:Timer=new Timer(3*1000,1);
					t2.addEventListener(TimerEvent.TIMER,finFail);
					t2.start();
				break;
				case this.ESTADO_END:
					gotoAndStop("check"); // poner aqui, simplemente por que no tiene nada
					this.visible=false; // ocultar y terminar chequeo
				break;
				default:break;
			}
		}
		
		public function finOk(e:Event=null) {
			setEstado(this.ESTADO_END);
		}
		public function finFail(e:Event=null) {
			setEstado(this.ESTADO_ENTERCODE);
		}
		
		public function bActivateClick(e:Event=null) {
			// chequear codigo de activacion
			act=cripto.unformat(tActivationCode.text);
			if (validar(req,act)) { // codigo valido
				setEstado(this.ESTADO_OK);
			} else { // codigo incorrecto
				setEstado(this.ESTADO_FAIL);
			}
		}
		
		public function validar(req:String=null, act:String=null):Boolean {
			// [decifrar el activation code, por medio de TEA, con clave=req, debe dar el propio req]
			if (act==null) return false; // si no hay act, no vale
			return (req==cripto.decryptString(act,req));
			//return (req==act);
		}
		
	}
	
}
