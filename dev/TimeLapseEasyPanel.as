package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.MouseEvent;
	import fl.controls.Slider;
	import flash.events.FocusEvent;
	import flash.display.SimpleButton;
	import flash.display.DisplayObject;
	import com.greensock.TweenNano;
	
	public class TimeLapseEasyPanel extends MovieClip {
		
		public const STEPS_CAR:Number=100;
		public const STEPS_HEAD:Number=10000;
		
		public var startCar:Number=0;
		public var startPan:Number=0;
		public var startTilt:Number=0;
		public var endCar:Number=0;
		public var endPan:Number=0;
		public var endTilt:Number=0;
		public var tempCar:Number=0;
		public var tempPan:Number=0;
		public var tempTilt:Number=0;
		public var bSpeedFine:Boolean=false;
		public const FLECHA_CARMINUS:Number=0;
		public const FLECHA_CARPLUS:Number=1;
		public const FLECHA_PANMINUS:Number=2;
		public const FLECHA_PANPLUS:Number=3;
		public const FLECHA_TILTMINUS:Number=4;
		public const FLECHA_TILTPLUS:Number=5;
		public var flechasPulsadas:Array=[false,false,false,false,false,false];
		public var flechasButtons:Array;
		
		public var realTime:Date=new Date(0,0,0,0,0,0,0);
		public var outputTime:Date=new Date(0,0,0,0,0,0,0);
		public var fps:Number=25;
		public var frames:Number=0;
		public var interval:Number=1;
		public var cycles:Number=0;
		public var ramp:Number=0;
		public var exposition:Number=0;
		
		public var console:TimeLapseConsole=null;
		public var esperandoRespuesta:Boolean=false;
		public var postFunction:Function=null;
		
		public function TimeLapseEasyPanel() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			
			// botones
			bCarMinus.addEventListener(MouseEvent.CLICK, bCarMinusClick);
			bCarPlus.addEventListener(MouseEvent.CLICK, bCarPlusClick);
			bPanMinus.addEventListener(MouseEvent.CLICK, bPanMinusClick);
			bPanPlus.addEventListener(MouseEvent.CLICK, bPanPlusClick);
			bTiltMinus.addEventListener(MouseEvent.CLICK, bTiltMinusClick);
			bTiltPlus.addEventListener(MouseEvent.CLICK, bTiltPlusClick);
			bCarMinus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bCarMinus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bCarMinus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			bCarPlus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bCarPlus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bCarPlus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			bPanMinus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bPanMinus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bPanMinus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			bPanPlus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bPanPlus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bPanPlus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			bTiltMinus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bTiltMinus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bTiltMinus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			bTiltPlus.addEventListener(MouseEvent.MOUSE_DOWN, mostrarButtonDown);
			bTiltPlus.addEventListener(MouseEvent.MOUSE_OUT, mostrarButtonUp);
			bTiltPlus.addEventListener(MouseEvent.MOUSE_UP, mostrarButtonUp);
			
			bSetStart.addEventListener(MouseEvent.CLICK, bSetStartClick);
			bSetEnd.addEventListener(MouseEvent.CLICK, bSetEndClick);
			bGoStart.addEventListener(MouseEvent.CLICK, bGoStartClick);
			bGoEnd.addEventListener(MouseEvent.CLICK, bGoEndClick);
			bSpeed.addEventListener(MouseEvent.CLICK, bSpeedClick);
			bGo.addEventListener(MouseEvent.CLICK, bGoClick);
			// textFields
			outputH.restrict="0-9";
			outputM.restrict="0-9";
			outputS.restrict="0-9";
			outputF.restrict="0-9";
			outputTime.time=0;
			showOutputTime();
			realH.restrict="0-9";
			realM.restrict="0-9";
			realS.restrict="0-9";
			realTime.time=0;
			showRealTime();
			outputFrames.restrict="0-9";
			outputFrames.text=frames.toString();
			realInterval.restrict="0-9";
			realInterval.text=interval.toString();
			outputCycles.restrict="0-9";
			outputCycles.text=cycles.toString();
			outputRamp.restrict="0-9";
			outputRamp.text=ramp.toString();
			outputFPS.restrict="0-9";
			outputFPS.text=fps.toString();
			outputExp.restrict="0-9.";
			outputExp.text=exposition.toString();
			stage.addEventListener(MouseEvent.CLICK, lostFocus);
			realH.addEventListener(FocusEvent.FOCUS_OUT, realChange);
			realM.addEventListener(FocusEvent.FOCUS_OUT, realChange);
			realS.addEventListener(FocusEvent.FOCUS_OUT, realChange);
			realInterval.addEventListener(FocusEvent.FOCUS_OUT, realIntervalChange);
			outputFPS.addEventListener(FocusEvent.FOCUS_OUT, outputFPSChange);
			outputCycles.addEventListener(FocusEvent.FOCUS_OUT, outputCyclesChange);
			outputRamp.addEventListener(FocusEvent.FOCUS_OUT, outputRampChange);
			outputExp.addEventListener(FocusEvent.FOCUS_OUT, outputExpChange);
			outputFrames.addEventListener(FocusEvent.FOCUS_OUT, outputFramesChange);
			outputH.addEventListener(FocusEvent.FOCUS_OUT, outputChange);
			outputM.addEventListener(FocusEvent.FOCUS_OUT, outputChange);
			outputS.addEventListener(FocusEvent.FOCUS_OUT, outputChange);
			outputF.addEventListener(FocusEvent.FOCUS_OUT, outputChange);
			// movimientos
			flechasButtons=new Array();
			flechasButtons.push(bCarMinus);flechasButtons.push(bCarPlus);
			flechasButtons.push(bPanMinus);flechasButtons.push(bPanPlus);
			flechasButtons.push(bTiltMinus);flechasButtons.push(bTiltPlus);
		}
		
		public function setConsole(c:TimeLapseConsole=null) {
			console=c; // Me guardo la referencia para poder enviar comandos
			// inicializo panel wait_gotoStart
			var p:TimeLapseApp=parent as TimeLapseApp;
			if (p!=null) {
				setWaitGotoStart(false); // inicialmente oculto
				p.wait_gotoStart.bStart.addEventListener(MouseEvent.CLICK, bWaitStartClick);
				p.wait_gotoStart.bCancel.addEventListener(MouseEvent.CLICK, bWaitCancelClick);
			}
		}
		
		public function getCommandDelay():Number {
			return console.commandDelay;
		}
		
		
		public function lostFocus(e:Event=null) {
			if (!(e.target is TextField)) stage.focus=null;
		}
		
		
		public function outputChange(e:Event=null) {
			var h:Number=Number(outputH.text);
			var m:Number=Number(outputM.text);
			var s:Number=Number(outputS.text);
			var f:Number=Number(outputF.text);
			outputTime.time=0;
			outputTime.setUTCHours(h,m,s);
			outputTime.milliseconds=(f*1000/fps);
			showOutputTime();
			calcFramesFromOutput();// from outputTime
		}
		
		public function showOutputTime() {
			//outputTime.time=0;
			trace("date "+outputTime.date);
			trace(outputTime);
			trace(outputTime.getHours());
			trace(outputTime.hoursUTC);
			trace("time "+outputTime.time);
			trace(dateDays(outputTime));
			trace("---");
			outputH.text=(outputTime.hoursUTC+(dateDays(outputTime)*24)).toString();
			outputM.text=outputTime.getMinutes().toString();
			outputS.text=outputTime.getSeconds().toString();
			outputF.text=Math.round(outputTime.getMilliseconds()*fps/1000).toString();
		}
		public function dateDays(d:Date):Number {
			return Math.floor(d.time/(1000*60*60*24));
		}
		
		public function calcFramesFromOutput() {
			// recalcular frames
			// (en base al outputTime/interval)
			frames =(outputTime.hoursUTC+(dateDays(outputTime)*24))*60*60;
			frames+=outputTime.minutes*60;
			frames+=outputTime.seconds;
			frames+=outputTime.milliseconds/1000;
			frames*=fps;
			frames=Math.floor(frames);
			outputFrames.text=frames.toString();
			calcRealTime();
		}
		
		//*/ (posiblemente NO quieran recorregir realTime)
		public function calcRealTime() {
			// corregir tiempo real
			var totalRealTime:Number=interval*frames;
			//realTime=new Date(0,0,0,0,0,0,0);
			realTime.time=0;
			realTime.setUTCSeconds(totalRealTime);
			showRealTime();
		}
		
		
		
		
		public function realChange(e:Event=null) {
			var h:Number=Number(realH.text);
			var m:Number=Number(realM.text);
			var s:Number=Number(realS.text);
			//realTime=new Date(0,0,0,0,0,0,0);
			realTime.time=0;
			realTime.setUTCHours(h,m,s);
			showRealTime();
			calcFrames();
		}
		
		public function showRealTime() {
			realH.text=(realTime.hoursUTC+(dateDays(realTime)*24)).toString();
			realM.text=realTime.getMinutes().toString();
			realS.text=realTime.getSeconds().toString();
		}
		
		public function realIntervalChange(e:Event=null) {
			interval=Number(realInterval.text);
			//calcFrames();
			calcRealTime();
		}
		
		public function calcFrames() {
			// recalcular frames
			// (en base al realFrame/interval)
			frames=(realTime.hoursUTC+(dateDays(realTime)*24))*60*60;
			frames+=realTime.minutes*60;
			frames+=realTime.seconds;
			frames+=realTime.milliseconds/1000;
			frames/=interval;
			frames=Math.floor(frames);
			outputFrames.text=frames.toString();
			calcOutputTime();
		}
		
		public function outputFPSChange(e:Event=null) {
			fps=Number(outputFPS.text);
			calcOutputTime();
		}
		
		public function calcOutputTime() {
			// corregir tiempo real
			var totalOutputTime:Number=frames/fps;
			//outputTime=new Date(0,0,0,0,0,0,0);
			outputTime.time=0;
			outputTime.setUTCSeconds(totalOutputTime);
			outputTime.milliseconds=Math.round((frames-(Math.floor(totalOutputTime)*fps))*1000/fps);
			//outputTime.milliseconds=(totalOutputTime-Math.floor(totalOutputTime))*1000;
			showOutputTime();
		}
		
		
		
		public function outputFramesChange(e:Event=null) {
			frames=Number(outputFrames.text);
			calcOutputTime();
			calcRealTime();
		}
		
	
		/*
		public function calcInterval() {
			// recalcular intervalor (en seg.)
			interval=realTime.hours*60*60;
			interval+=realTime.minutes*60;
			interval+=realTime.seconds;
			interval+=realTime.milliseconds/1000;
			interval/=frames;
			interval=Math.floor(interval);
			
			if (interval<1 || isNaN(interval) || !isFinite(interval) ) interval=1;
			realInterval.text=interval.toString();
			calcRealTime(); // corregir tiempo real
		}
		//*/

		
		public function outputCyclesChange(e:Event=null) {
			cycles=Number(outputCycles.text);
		}
		
		public function outputRampChange(e:Event=null) {
			ramp=Number(outputRamp.text);
		}
		
		public function outputExpChange(e:Event=null) {
			var newVal:Number=Number(outputExp.text);
			if (!isNaN(newVal)) exposition=newVal;
			if (exposition<0.001) exposition=0.001; // minimo 1 ms
			outputExp.text=exposition.toString();
		}
		
		// MOVIMIENTOS
		
		public function bSpeedClick(e:Event=null) {
			bSpeedFine=!bSpeedFine;
			bSpeed.gotoAndStop((bSpeedFine)?"on":"off");
			if (bSpeedFine) pararResto(); // al entrar en "fino", detenemos todos los motores
		}
		
		public function pararResto(excepto:Number=-1) {
			if (console.isConnected()) {
				// parar todos (excepto "quien")
				for (var i:Number=0;i<6;i++) {
					if (excepto!=i && flechasPulsadas[i]) {
						// llamar a parar
						toggleButton(flechasButtons[i],false);
						flechasPulsadas[i]=false;
						flechaParar(i);	// accion de parar esa flecha
					}
				}			
				 // poner en marcha este
				if (excepto>-1) {
					toggleButton(flechasButtons[excepto],true);
					flechasPulsadas[excepto]=true;
				}
			}
		}
		
		public function mostrarButtonDown(e:Event=null) {
			if (bSpeedFine)	toggleButton((e.target as MovieClip),true);
		}
		public function mostrarButtonUp(e:Event=null) {
			if (bSpeedFine) toggleButton((e.target as MovieClip),false);
		}
		
		public function toggleButton(b:MovieClip, estado:Boolean=false) {
			// swap estados
			b.gotoAndStop((estado)?"on":"off");
		}
		
		public function flechaParar(i:Number=-1) {
			// lanza la accion de parar correspondiente a cada flecha
			switch(i) {
				case this.FLECHA_CARMINUS:
					bCarMinusOff();
				break;
				case this.FLECHA_CARPLUS:
					bCarPlusOff();
				break;
				case this.FLECHA_PANMINUS:
					bPanMinusOff();
				break;
				case this.FLECHA_PANPLUS:
					bPanPlusOff();
				break;
				case this.FLECHA_TILTMINUS:
					bTiltMinusOff();
				break;
				case this.FLECHA_TILTPLUS:
					bTiltPlusOff();
				break;
				default:
				break;
			}
		}
					
		
		public function bCarMinusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 0 1 "+this.STEPS_CAR, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_CARMINUS]) { //esta apagado, encender
					pararResto(this.FLECHA_CARMINUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 0 arranca 1");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bCarMinusOff() {
			lanzarComando("motor 0 para");
		}
		
		public function bCarPlusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 0 0 "+this.STEPS_CAR, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_CARPLUS]) { //esta apagado, encender
					pararResto(this.FLECHA_CARPLUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 0 arranca 0");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bCarPlusOff() {
			lanzarComando("motor 0 para");
		}
		
		public function bPanMinusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 1 0 "+this.STEPS_HEAD, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_PANMINUS]) { //esta apagado, encender
					pararResto(this.FLECHA_PANMINUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 1 arranca 0");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bPanMinusOff() {
			lanzarComando("motor 1 para");
		}
		
		public function bPanPlusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 1 1 "+this.STEPS_HEAD, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_PANPLUS]) { //esta apagado, encender
					pararResto(this.FLECHA_PANPLUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 1 arranca 1");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bPanPlusOff() {
			lanzarComando("motor 1 para");
		}
		
		public function bTiltMinusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 2 0 "+this.STEPS_HEAD, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_TILTMINUS]) { //esta apagado, encender
					pararResto(this.FLECHA_TILTMINUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 2 arranca 0");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bTiltMinusOff() {
			lanzarComando("motor 2 para");
		}
		
		public function bTiltPlusClick(e:Event=null) {
			if (bSpeedFine) {// lanzar pasos
				lanzarComando("move 2 1 "+this.STEPS_HEAD, respuestaDefault);  // esperamos fin de pasos
			} else { // arrancar o parar
				if	(!flechasPulsadas[this.FLECHA_TILTPLUS]) { //esta apagado, encender
					pararResto(this.FLECHA_TILTPLUS); // parar todos, menos este (que se enciende)
					lanzarComando("motor 2 arranca 1");
				} else { //encendido, apagar
					pararResto(); // ya llama a la accion de parar
				}
			}
		}
		public function bTiltPlusOff() {
			lanzarComando("motor 2 para");
		}
		
		
		// SET INICIO Y FIN
		public function bSetStartClick(e:Event=null) {
			infoStart.text="...";
			pararResto();
			getActualPosition(bSetStartClick0);
		}
		public function bSetStartClick0() {
			// datos recibidos completos: usar
			startCar=tempCar;
			startPan=tempPan;
			startTilt=tempTilt;
			infoStart.text="Car : "+startCar+"\nPan : "+startPan+"\nTilt: "+startTilt;
			showResult();
			//console.parserCommand("motor 0 home");
			//console.parserCommand("motor 1 home");
			//console.parserCommand("motor 2 home");
		}

		
		public function bSetEndClick(e:Event=null) {
			infoEnd.text="...";
			pararResto();
			getActualPosition(bSetEndClick0);
		}
		public function bSetEndClick0() {
			// datos recibidos completos: usar
			endCar=tempCar;
			endPan=tempPan;
			endTilt=tempTilt;
			infoEnd.text="Car : "+endCar+"\nPan : "+endPan+"\nTilt: "+endTilt;
			showResult();
		}
		
		
		public function getActualPosition(finalFunction:Function=null) {
			postFunction=finalFunction;
			//TweenNano.delayedCall(getCommandDelay(),lanzarComando,["status home 0",getActualPosition0]);
			lanzarComando("status home 0",getActualPosition0);
		}
		public function getActualPosition0(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				tempCar=respuesta.result;
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["status home 1",getActualPosition1]);
				//lanzarComando("status home 1",getActualPosition1);
			}
		}
		public function getActualPosition1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				tempPan=respuesta.result;
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["status home 2",getActualPosition2]);
				//lanzarComando("status home 2",getActualPosition2);
			}
		}
		public function getActualPosition2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				tempTilt=respuesta.result;
				// datos recibidos completos: usar
				//if (postFunction!=null) TweenNano.delayedCall(getCommandDelay(),postFunction,[this]);
				if (postFunction!=null) postFunction.call(this);
			}
		}
		
		
		
		public function bGoStartClick(e:Event=null) {
			pararResto();
			getActualPosition(bGoStartClickFin0);
		}
		public function bGoStartClickFin0() {
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoStartClickFin1]);
			//lanzarComando("move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoStartClickFin1);
		}
		public function bGoStartClickFin1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoStartClickFin2]);
			//lanzarComando("move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoStartClickFin2);
		}
		public function bGoStartClickFin2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar),respuestaDefault]);
			//lanzarComando("move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar),respuestaDefault);
		}
		
		
		public function bGoEndClick(e:Event=null) {
			pararResto();
			setEsperandoRespuesta(true); // mostrar letrero de espera
			getActualPosition(bGoEndClickFin0);
		}
		public function bGoEndClickFin0() {
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>endPan)?"0":"1")+" "+Math.abs(tempPan-endPan),bGoEndClickFin1]);
			//lanzarComando("move 1 "+((tempPan>endPan)?"0":"1")+" "+Math.abs(tempPan-endPan),bGoEndClickFin1);
		}
		public function bGoEndClickFin1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>endTilt)?"0":"1")+" "+Math.abs(tempTilt-endTilt),bGoEndClickFin2]);
			//lanzarComando("move 2 "+((tempTilt>endTilt)?"0":"1")+" "+Math.abs(tempTilt-endTilt),bGoEndClickFin2);
		}
		public function bGoEndClickFin2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>endCar)?"0":"1")+" "+Math.abs(tempCar-endCar),respuestaDefault]);
			//lanzarComando("move 0 "+((tempCar>endCar)?"0":"1")+" "+Math.abs(tempCar-endCar),respuestaDefault);
		}
		
		
		// lanzar configuracion TimeLapse
		public function bGoClick(e:Event=null) {
			pararResto();
			// obtener posicion actual (para ir al origen)
			if (frames>0) getActualPosition(bGoClick1);
			else {
				var p:TimeLapseApp=parent as TimeLapseApp;
				p.lastLog.text="[ Need to be more than 0 frames ]";
			}
		}
		public function bGoClick1() {
			// posicionar en el origen
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoClick2]);
			//lanzarComando("move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoClick2);
		}
		public function bGoClick2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoClick3]);
			//lanzarComando("move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoClick3);
		}
		public function bGoClick3(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				setWaitGotoStart(true);
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar)]); //  ,bGoClick4]);
			}
			//lanzarComando("move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar),bGoClick4);
		}	
		
		public function bWaitCancelClick(e:Event=null) {
			// envio de comandos cancelado (simplemente ocultar panel)
			setWaitGotoStart(false);
		}
		
		public function	bWaitStartClick(e:Event=null) {
			// continuar con envio de comandos
			setWaitGotoStart(false); // pre-ocultar panel
			bGoClick4();
		}
		
				
		public function bGoClick4(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else { // preparar programa
				setEsperandoRespuesta(true); // mostrar letrero de espera
				lanzarComando("stop"); // parar por si hubera uno anterior en marcha
				lanzarComando("motor 0 dir "+((endCar>startCar)?1:0)); // direccion de Travelling
				lanzarComando("motor 0 steps "+Math.floor((Math.abs(endCar-startCar)/frames)/(cycles+1))); // numero de pasos a mover
				lanzarComando("motor 0 ramp "+ramp); // activar ramp (easy-in easy-out)
				lanzarComando("motor 0 enable"); // activar motor
				lanzarComando("motor 1 dir "+((endPan>startPan)?1:0)); // direccion de Pan
				lanzarComando("motor 1 steps "+Math.floor((Math.abs(endPan-startPan)/frames)/(cycles+1))); // numero de pasos a mover
				lanzarComando("motor 1 ramp "+ramp); // activar ramp (easy-in easy-out)
				lanzarComando("motor 1 enable"); // activar motor
				lanzarComando("motor 2 dir "+((endTilt>startTilt)?1:0)); // direccion de Tilt
				lanzarComando("motor 2 steps "+Math.floor((Math.abs(endTilt-startTilt)/frames)/(cycles+1))); // numero de pasos a mover
				lanzarComando("motor 2 ramp "+ramp); // activar ramp (easy-in easy-out)
				lanzarComando("motor 2 enable"); // activar motor
				lanzarComando("camera on"); // activar camara
				lanzarComando("camera shots "+frames); // numero de foto(gramas) a obtener
				lanzarComando("interval "+interval); // intervalo (en seg.) entre fotos [set_camera cycle]
				var ex:Number=exposition*1000;
				if (ex<100) ex=1000; // tiempo minimo de exposicion = 1000ms
				lanzarComando("camera exposure "+ex); // exposicion (en ms) [ en la interfaz pone seg. asi que, convierto a ms ]
				//lanzarComando("ramp "+ramp); // activar posible ramp (easy in - easy out)
				lanzarComando("camera repeat "+cycles); // activar posibles ciclos (para bracketing)
				
				lanzarComando("start",bGoClick5); // lanzar (al terminar, quitara el cartel de enviando comandos...)
				setEsperandoRespuesta(false);
				setEnviandoComandos(true);
			}
		}
		public function bGoClick5(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else setEnviandoComandos(false);
		}
		
		
		
		// COMUNICACION CON CONSOLA 
		public function lanzarComando(comando:String=null, responseFunction:Function=null) {
			if (comando!=null && console!=null) {
				var queremosRespuesta:Boolean;
				queremosRespuesta=console.parserCommand(comando,responseFunction);
				queremosRespuesta=(queremosRespuesta && responseFunction!=null); // si la respuesta es OK, y queremos informarnos
				setEsperandoRespuesta(queremosRespuesta);
			}
		}
		
		public function respuestaDefault(respuesta:Object=null, timeout:Boolean=false) {
				// sirve solo para esperar, mostrar OK o Timeout, y quitar espera
				showResult(timeout);		 
		}
		
		public function showResult(timeout:Boolean=false) {
			setEsperandoRespuesta(false);
			setEnviandoComandos(false);
			setWaitGotoStart(false);
			var p:TimeLapseApp=parent as TimeLapseApp;
			if (p!=null) {
				if (timeout) p.lastLog.text="¡¡¡ TimeOut !!!";
				else p.lastLog.text="OK";
			}
		}
		
		public function setEsperandoRespuesta(w:Boolean=false) {
			esperandoRespuesta=w;
			var p:TimeLapseApp=parent as TimeLapseApp;
			if (p!=null) {
				if (w) { // esperando BLOQUEAR TODO
					p.lastLog.text="Comunicando...";
					p.comunicando.visible=true;
				} else { // fin de espera DESBLOQUEAR
					p.comunicando.visible=false;
				}
			}
		}
		
		public function setEnviandoComandos(w:Boolean=false) {
			var p:TimeLapseApp=parent as TimeLapseApp;
			if (p!=null) {
				if (w) { // enviando comandos BLOQUEAR TODO
					p.lastLog.text="Enviando Comandos...";
					p.enviando.visible=true;
				} else { // fin de espera DESBLOQUEAR
					p.enviando.visible=false;
				}
			}
		}
		
		public function setWaitGotoStart(w:Boolean=false) {
			var p:TimeLapseApp=parent as TimeLapseApp;
			if (p!=null) {
				if (w) { // enviando comandos BLOQUEAR TODO
					p.lastLog.text="Go to Start...";
					p.wait_gotoStart.visible=true;
				} else { // fin de espera DESBLOQUEAR
					p.wait_gotoStart.visible=false;
				}
			}
		}
		
	}
	
}
