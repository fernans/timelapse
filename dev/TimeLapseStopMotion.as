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
	
	
	public class TimeLapseStopMotion extends MovieClip {
		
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
		public var destCar:Number=0;
		public var destPan:Number=0;
		public var destTilt:Number=0;
		public var destFrame:Number=0;
		public var bSpeedFine:Boolean=false;
		public const FLECHA_CARMINUS:Number=0;
		public const FLECHA_CARPLUS:Number=1;
		public const FLECHA_PANMINUS:Number=2;
		public const FLECHA_PANPLUS:Number=3;
		public const FLECHA_TILTMINUS:Number=4;
		public const FLECHA_TILTPLUS:Number=5;
		public var flechasPulsadas:Array=[false,false,false,false,false,false];
		public var flechasButtons:Array;
		
		public var outputTime:Date=new Date(0,0,0,0,0,0,0);
		public var fps:Number=25;
		public var frames:Number=0;
		public var cycles:Number=0;
		public var cyclesCount:Number=0;
		public var ramp:Number=1;
		public var exposition:Number=0;
		
		public var frameActual:Number=Number.NaN;
		
		public var stepCar:Number=0;	// pasos entre frames
		public var stepPan:Number=0;
		public var stepTilt:Number=0;
		public var offsetCar:Number=0;	// pasos a descontar (por ramping total)
		public var offsetPan:Number=0;
		public var offsetTilt:Number=0;
		
		public var console:TimeLapseConsole=null;
		public var esperandoRespuesta:Boolean=false;
		public var postFunction:Function=null;
		
		public function TimeLapseStopMotion() {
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
			bCapture.addEventListener(MouseEvent.CLICK, bCaptureClick);
			bFramePrev.addEventListener(MouseEvent.CLICK, bFramePrevClick);
			bFrameNext.addEventListener(MouseEvent.CLICK, bFrameNextClick);
			// textFields
			outputTime.time=0;
			showOutputTime();
			realFrames.restrict="0-9";
			realFrames.text=frames.toString();
			outputFrames.text=frames.toString();
			outputCycles.restrict="0-9";
			outputCycles.text=cycles.toString();
			outputRamp.restrict="0-9";
			outputRamp.text=ramp.toString();
			outputFPS.restrict="0-9";
			outputFPS.text=fps.toString();
			outputExp.restrict="0-9.";
			outputExp.text=exposition.toString();
			tFrameActual.restrict="0-9";
			setFrameActual();
			
			stage.addEventListener(MouseEvent.CLICK, lostFocus);
			realFrames.addEventListener(FocusEvent.FOCUS_OUT, realChange);
			outputFPS.addEventListener(FocusEvent.FOCUS_OUT, outputFPSChange);
			outputCycles.addEventListener(FocusEvent.FOCUS_OUT, outputCyclesChange);
			outputRamp.addEventListener(FocusEvent.FOCUS_OUT, outputRampChange);
			outputExp.addEventListener(FocusEvent.FOCUS_OUT, outputExpChange);
			tFrameActual.addEventListener(FocusEvent.FOCUS_OUT, frameActualChange);
			// movimientos
			flechasButtons=new Array();
			flechasButtons.push(bCarMinus);flechasButtons.push(bCarPlus);
			flechasButtons.push(bPanMinus);flechasButtons.push(bPanPlus);
			flechasButtons.push(bTiltMinus);flechasButtons.push(bTiltPlus);
		}
		
		public function setConsole(c:TimeLapseConsole=null) {
			console=c; // Me guardo la referencia para poder enviar comandos
		}
		
		public function getCommandDelay():Number {
			return console.commandDelay;
		}
		
		public function lostFocus(e:Event=null) {
			if (!(e.target is TextField)) stage.focus=null;
		}
		
		public function frameActualChange(e:Event=null) {
			setFrameActual(Number(tFrameActual.text));
			if (!isNaN(frameActual)) {  // mover al frame indicado
				gotoFrame(frameActual);
			}
		}
		
		public function setFrameActual(f:Number=NaN) {
			frameActual=f;
			if (frameActual<1) frameActual=1;
			if ((frames>0) && (frameActual>frames)) frameActual=frames;
			tFrameActual.text=(isNaN(frameActual)?"-":frameActual.toString());
		}
		
		public function realChange(e:Event=null) {
			var alFinal:Boolean=(frameActual==frames);
			var alInicio:Boolean=(frameActual==0);
			var f:Number=Number(realFrames.text);
			if (!isNaN(f)) frames=f;
			calcOutputTime();
			setFrameActual(); // no determinado
			if (alInicio) setFrameActual(0);
			if (alFinal) setFrameActual(frames);
		}
		
		public function outputFPSChange(e:Event=null) {
			var alFinal:Boolean=(frameActual==frames);
			var alInicio:Boolean=(frameActual==0);
			fps=Number(outputFPS.text);
			calcOutputTime();
			setFrameActual(); // no determinado
			if (alInicio) setFrameActual(0);
			if (alFinal) setFrameActual(frames);
		}
		
		public function calcOutputTime() {
			// corregir tiempo real
			var totalOutputTime:Number=frames/fps;
			outputTime=new Date(0,0,0,0,0,0,0);
			outputTime.time=0;
			outputTime.setSeconds(totalOutputTime);
			outputTime.milliseconds=(totalOutputTime-Math.floor(totalOutputTime))*1000;
			showOutputTime();
		}
		
		public function showOutputTime() {
			outputFrames.text=frames.toString();
			outputH.text=(outputTime.getUTCHours()+(dateDays(outputTime)*24)).toString();
			outputM.text=outputTime.getMinutes().toString();
			outputS.text=outputTime.getSeconds().toString();
			outputF.text=Math.round(outputTime.getMilliseconds()*fps/1000).toString();
		}
		public function dateDays(d:Date):Number {
			return Math.floor(d.time/(1000*60*60*24));
		}
		
		public function outputCyclesChange(e:Event=null) {
			cycles=Number(outputCycles.text);
		}
		
		public function outputRampChange(e:Event=null) {
			var alFinal:Boolean=(frameActual==frames);
			var alInicio:Boolean=(frameActual==1);
			ramp=Number(outputRamp.text);
			if (ramp<0) {ramp=1;outputRamp.text=ramp.toString();}
			setFrameActual(); // no determinado
			if (alInicio) setFrameActual(1);
			if (alFinal) setFrameActual(frames);
		}
		
		public function outputExpChange(e:Event=null) {
			var newVal:Number=Number(outputExp.text);
			if (!isNaN(newVal)) exposition=newVal;
			if (exposition<0.001) exposition=0.001; // minimo 1 ms
			outputExp.text=exposition.toString();
		}
		
		// CALCULAR POSICION		
		public function getFrame(frame:Number=0) {
			//// calculos generales (distancia) (steps)
			// distancia total en base a Start y End
			var distCar:Number=endCar-startCar;
			var distPan:Number=endPan-startPan;
			var distTilt:Number=endTilt-startTilt;
			// dividido por el numero de frames
			var stepCar:Number=Math.floor(distCar/(frames-1));
			var stepPan:Number=Math.floor(distPan/(frames-1));
			var stepTilt:Number=Math.floor(distTilt/(frames-1));
			if (ramp<1) ramp=1;
			var deltaCar:Number=Math.floor(stepCar/ramp);
			var deltaPan:Number=Math.floor(stepPan/ramp);
			var deltaTilt:Number=Math.floor(stepTilt/ramp);
			if (frame<ramp) { // en zona de ramp
				var sumFrame:Number=Math.floor(frame*(frame-1)*0.5);
				destCar=startCar+(deltaCar*sumFrame);
				destPan=startPan+(deltaPan*sumFrame);
				destTilt=startTilt+(deltaTilt*sumFrame);
			} else { // mas alla de zona ramp
				// frame*step - offset
				// offset = (ramp*step)-(sumRamp*delta) <= (posicion sin ramp)-(sumFrame cuando frame=ramp maximo)
				var sumRamp:Number=Math.floor(ramp*(ramp-1)*0.5);
				var offsetCar:Number=(ramp*stepCar)-(sumRamp*deltaCar);
				var offsetPan:Number=(ramp*stepPan)-(sumRamp*deltaPan);
				var offsetTilt:Number=(ramp*stepTilt)-(sumRamp*deltaTilt);
				destCar=startCar+((frame)*stepCar)-offsetCar;
				destPan=startPan+((frame)*stepPan)-offsetPan;
				destTilt=startTilt+((frame)*stepTilt)-offsetTilt;
			}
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
			getActualPosition(bSetStartClick0);
		}
		public function bSetStartClick0() {
			// datos recibidos completos: usar
			startCar=tempCar;
			startPan=tempPan;
			startTilt=tempTilt;
			infoStart.text="Car : "+startCar+"\nPan : "+startPan+"\nTilt: "+startTilt;
			showResult();
			setFrameActual(1);
		}

		
		public function bSetEndClick(e:Event=null) {
			infoEnd.text="...";
			getActualPosition(bSetEndClick0);
		}
		public function bSetEndClick0() {
			// datos recibidos completos: usar
			endCar=tempCar;
			endPan=tempPan;
			endTilt=tempTilt;
			infoEnd.text="Car : "+endCar+"\nPan : "+endPan+"\nTilt: "+endTilt;
			showResult();
			setFrameActual(frames);
		}
		
		
		public function getActualPosition(finalFunction:Function=null) {
			lanzarComando("status home 0",getActualPosition0);
			postFunction=finalFunction;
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
				if (postFunction!=null) postFunction.call(this);
			}
		}
		
		
		
		public function bGoStartClick(e:Event=null) {
			getActualPosition(bGoStartClickFin0);
		}
		public function bGoStartClickFin0() {
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoStartClickFin1]);
			//lanzarComando("move 1 "+((tempPan>startPan)?"0":"1")+" "+Math.abs(tempPan-startPan),bGoStartClickFin1);
		}
		public function bGoStartClickFin1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoStartClickFin2]);
			//else lanzarComando("move 2 "+((tempTilt>startTilt)?"0":"1")+" "+Math.abs(tempTilt-startTilt),bGoStartClickFin2);
		}
		public function bGoStartClickFin2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				setFrameActual(1);
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar),respuestaDefault]);
				//lanzarComando("move 0 "+((tempCar>startCar)?"0":"1")+" "+Math.abs(tempCar-startCar),respuestaDefault);
			}
		}
		
		
		public function bGoEndClick(e:Event=null) {
			getActualPosition(bGoEndClickFin0);
		}
		public function bGoEndClickFin0() {
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>endPan)?"0":"1")+" "+Math.abs(tempPan-endPan),bGoEndClickFin1]);
			//lanzarComando("move 1 "+((tempPan>endPan)?"0":"1")+" "+Math.abs(tempPan-endPan),bGoEndClickFin1);
		}
		public function bGoEndClickFin1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>endTilt)?"0":"1")+" "+Math.abs(tempTilt-endTilt),bGoEndClickFin2]);
			//else lanzarComando("move 2 "+((tempTilt>endTilt)?"0":"1")+" "+Math.abs(tempTilt-endTilt),bGoEndClickFin2);
		}
		public function bGoEndClickFin2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				setFrameActual(frames);
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>endCar)?"0":"1")+" "+Math.abs(tempCar-endCar),respuestaDefault]);
				//lanzarComando("move 0 "+((tempCar>endCar)?"0":"1")+" "+Math.abs(tempCar-endCar),respuestaDefault);
			}
		}

		
		// IR A FRAME
		public function bFramePrevClick(e:Event=null) {
			if (frameActual>1) {
				gotoFrame(frameActual-1);
			}
		}
		
		public function bFrameNextClick(e:Event=null) {
			if (frameActual<frames) {
				gotoFrame(frameActual+1);
			}
		}
		
		public function gotoFrame(dest:Number) {
			destFrame=dest;
			getFrame(dest);  // calcular los valores de destino (destCar, destPan, destTilt)
			getActualPosition(gotoFrame0); // obtiene la posicion real actual de los motores
		}
		public function gotoFrame0() {
			TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 1 "+((tempPan>destPan)?"0":"1")+" "+Math.abs(tempPan-destPan),gotoFrame1]);
			//lanzarComando("move 1 "+((tempPan>destPan)?"0":"1")+" "+Math.abs(tempPan-destPan),gotoFrame1);
		}
		public function gotoFrame1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 2 "+((tempTilt>destTilt)?"0":"1")+" "+Math.abs(tempTilt-destTilt),gotoFrame2]);
			//else lanzarComando("move 2 "+((tempTilt>destTilt)?"0":"1")+" "+Math.abs(tempTilt-destTilt),gotoFrame2);
		}
		public function gotoFrame2(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else {
				setFrameActual(destFrame);
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["move 0 "+((tempCar>destCar)?"0":"1")+" "+Math.abs(tempCar-destCar),respuestaDefault]);
				//lanzarComando("move 0 "+((tempCar>destCar)?"0":"1")+" "+Math.abs(tempCar-destCar),respuestaDefault);
			}
		}

		
		// CAPTURAR IMAGEN
		public function bCaptureClick(e:Event=null) {
			setEsperandoRespuesta(true); // mostrar letrero de espera
			cyclesCount=cycles+1;
			bCaptureClick1(null,false); // iniciar secuencia de fotos
		}
		public function bCaptureClick1(respuesta:Object=null, timeout:Boolean=false) {
			if (timeout) showResult(timeout);
			else if (cyclesCount>0) {
				cyclesCount--;
				var ex:Number=exposition*1000;
				if (ex<100) ex=1000; // tiempo minimo de exposicion = 1000ms
				TweenNano.delayedCall(getCommandDelay(),lanzarComando,["shoot "+ex,bCaptureClick1]);
			} else showResult(timeout);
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
		
		
	}
	
}
