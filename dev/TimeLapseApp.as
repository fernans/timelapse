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
	import flash.display.NativeWindow;
	
	
	public class TimeLapseApp extends MovieClip {

		public var console:TimeLapseConsole;		// insertados en escenario
		public var easyPanel:TimeLapseEasyPanel;	// insertados en escenario
		public var panelStopMotion:TimeLapseStopMotion; // insertado en escenario
		
		public const PANEL_TIMELAPSE:Number=1;
		public const PANEL_STOPMOTION:Number=2;
		public const PANEL_CONSOLE:Number=3;
		public const PANEL_HELP:Number=4;
		
		// conexion
		public var conectionPort:Number=1;
		public var conectionBaud:Number=115200;
		public var conectionTimeout:Number=10;
		public var commandDelay:Number=0.5;

		public function TimeLapseApp() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
						
			//console = new TimeLapseConsole();
			//this.addChild(console);
			
			//easyPanel=new TimeLapseEasyPanel();
			easyPanel.setConsole(console);
			panelStopMotion.setConsole(console);
			//this.addChild(easyPanel);
			
			// CONEXION
			// leer connectionPort de cache
			conectionPort=1;
			var so:SharedObject = SharedObject.getLocal("TimeLapseApp","/");
			if (!isNaN(so.data.port)) setPort(so.data.port,true);
			if (!isNaN(so.data.baud)) setBaud(so.data.baud);
			if (!isNaN(so.data.timeout)) setTimeout(so.data.timeout);
			if (!isNaN(so.data.commandDelay)) setCommandDelay(so.data.commandDelay);
			bConnect.addEventListener(MouseEvent.CLICK, bConnectClick);
			inputPort.addEventListener(Event.CHANGE, inputPortChange);
			
			
			// PANELES
			bPanelTimelapse.addEventListener(MouseEvent.CLICK, bPanelTimelapseClick);
			bPanelConsole.addEventListener(MouseEvent.CLICK, bPanelConsoleClick);
			bPanelStopMotion.addEventListener(MouseEvent.CLICK, bPanelStopMotionClick);
			bPanelHelp.addEventListener(MouseEvent.CLICK, bPanelHelpClick);
			// GENERAL
			if (stage.nativeWindow!=null) stage.nativeWindow.addEventListener(Event.CLOSING, cerrarApp);
			
			// Boton BIG STOP
			bBigStop.addEventListener(MouseEvent.CLICK, bBigStopClick);
			
			showPanel(this.PANEL_TIMELAPSE);
			
			bConnectClick();
		}
		
		public function showPanel(panel:Number=this.PANEL_TIMELAPSE) {
			if (easyPanel.visible) easyPanel.pararResto();
			console.visible=false;
			easyPanel.visible=false;
			panelStopMotion.visible=false;
			panelHelp.visible=false;
			comunicando.visible=false;
			enviando.visible=false;
			switch (panel) {
				case this.PANEL_CONSOLE:
					console.visible=true;
				break;
				case this.PANEL_TIMELAPSE:
					easyPanel.visible=true;
				case this.PANEL_STOPMOTION:
					panelStopMotion.visible=true;
				case this.PANEL_HELP:
					panelHelp.visible=true;
				break;
			}
		}
		
		public function cerrarApp(e:Event=null):void	{
			if (this.isConnected()) {
				console.comando_disconnect(null);
				console.console("AppExit");
				console._delete();
			}
			NativeApplication.nativeApplication.exit(); 
		}
		
		public function bConnectClick(e:MouseEvent=null) {
			if (console.com.isConnected()) {
				// conectado... desconectar
				bConnectStatus(3); // going OFF
				console.parserCommand("disconnect");
				//comando_disconnect(null);
			} else {
				// desconectado... conectar
				bConnectStatus(1); // going on
				console.parserCommand("connect");
				//comando_connect(null);
			}
		}
		
		public function getConection(ok:Boolean=true) {
			bConnectStatus((ok)?2:0);
		}
		
		public function isConnected():Boolean {
			if (console.com!=null) return console.com.isConnected();
			else return false;
		}
		
		public function bConnectStatus(status:Number=0) {
			switch (status) {
				case 0: // OFF
					bConnect.gotoAndStop("off");
				break;
				case 1: // going ON
					bConnect.gotoAndStop("wait");
				break;
				case 2:	// ON
					bConnect.gotoAndStop("on");
				break;
				case 3: // going OFF
					bConnect.gotoAndStop("wait");			
				break;
				default:
				break;
			}
		}
		
		public function bBigStopClick(e:Event=null) {
			if (console.isConnected()) {
				easyPanel.pararResto();
				panelStopMotion.pararResto();
				console.parserCommand("motor 0 para");
				console.parserCommand("motor 1 para");
				console.parserCommand("motor 2 para");
				console.parserCommand("stop");
			}
		}
		
		public function inputPortChange(e:Event=null) {
			var portString:String=inputPort.text;
			var port:Number=Number(portString);
			if (port<=0) port=conectionPort;
			setPort(port,false);
		}
		
		public function setPort(newPort:Number, updateUI:Boolean=true) {
			conectionPort=newPort;
			if (updateUI) inputPort.text=conectionPort.toString();
			console.conectionPort=conectionPort; // mantener a la consola informada
			// guardar connectionPort en cache
			var so:SharedObject = SharedObject.getLocal("TimeLapseApp","/");
			so.data.port=conectionPort;
			so.flush();
		}
		
		public function setBaud(baud:Number) {
			conectionBaud=baud;
			console.conectionBaud=conectionBaud; // mantener a la consola informada
			// guardar connectionPort en cache
			var so:SharedObject = SharedObject.getLocal("TimeLapseApp","/");
			so.data.baud=conectionBaud;
			so.flush();
		}
		
		public function setTimeout(timeout:Number) {
			conectionTimeout=timeout;
			console.apply_timeout(timeout);
			// guardar timeout en cache
			var so:SharedObject = SharedObject.getLocal("TimeLapseApp","/");
			so.data.timeout=conectionTimeout;
			so.flush();
		}
		
		public function setCommandDelay(delay:Number) {
			commandDelay=delay;
			console.commandDelay=commandDelay;
			// guardar commandDelay en cache
			var so:SharedObject = SharedObject.getLocal("TimeLapseApp","/");
			so.data.commandDelay=commandDelay;
			so.flush();
		}
		
		public function bPanelTimelapseClick(e:MouseEvent=null) {
			showPanel(this.PANEL_TIMELAPSE);
		}
		public function bPanelConsoleClick(e:MouseEvent=null) {
			showPanel(this.PANEL_CONSOLE);
		}
		public function bPanelStopMotionClick(e:MouseEvent=null) {
			showPanel(this.PANEL_STOPMOTION);
		}
		public function bPanelHelpClick(e:MouseEvent=null) {
			showPanel(this.PANEL_HELP);
		}
		
	}
	
}
