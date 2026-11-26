package  {
	
	import flash.display.MovieClip;
	import flash.media.Sound;
	import flash.media.Microphone;
	import flash.utils.ByteArray;
	import flash.events.Event;
	import flash.events.SampleDataEvent;
	import flash.events.MouseEvent;
	import flash.events.KeyboardEvent;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.ui.Mouse;
	import flash.ui.Keyboard;
	import flash.net.URLRequest;
	import flash.net.SharedObject;
	
	// arduino
	import net.eriksjodin.arduino.Arduino;
	import net.eriksjodin.arduino.ArduinoWithServo;
	import net.eriksjodin.arduino.events.ArduinoEvent;
	import net.eriksjodin.arduino.events.ArduinoSysExEvent;
	
	import flash.events.IOErrorEvent;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.xml.XMLDocument;
	import flash.net.URLLoader;
	import flash.xml.XMLNode;
	import flash.events.ErrorEvent;
	import flash.system.Security;
	import flash.filesystem.FileStream;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.media.SoundMixer;
	import flash.media.SoundTransform;
	
	
	public class Loop extends MovieClip {
		
		public var STEREO:Boolean=true;	// para los demas = stereo=true
		public var PREFIJO:String="";
		public var OFFSET:Number=(44100*0.5);
		public var ARDUINO_REFRESH:Number=20; // 50 fps
		public var PINA:Number=2;
		public var PINB:Number=3;
		public var PINC:Number=4;
		public var PIND:Number=5;
		public var PULSADO:Number=1;
		
		public var HEIGHT:Number=360*2;
		public var WIDTH:Number=640;
		
		public var output:Sound=new Sound;
		public var ready:Boolean=false;
		public var reproducir:Boolean=false;
		public var grabar:Boolean=false;
		
		public var indiceOutput:Number=0;
		public var indiceReal:Number=OFFSET;
		public var duracion=44100*8;
		
		public var estilos:Array=new Array(); // estilos disponibles
		public var pads:Array=new Array(); // pads (efectos) disponibles para personalizar
		public var extraPlay:Pista=null;	// sonará 1 vez, para probar los pads al configurarlos
		public var extraRec:Pista=new Pista();		// se irá grabando, para grabar pads al configurarlos
		public var pistas:Array=new Array(); // pistas para grabar y mezclar
		public var jingles:Array=new Array(); // efectos en uso (en los pads)
		
		public var input:Microphone=Microphone.getMicrophone();
		public var bufferMicro:Pista=new Pista();
		public var indiceRecStart:Number=0;
		
		public var pistaJingles:Number=-1;
		public var pistaMicro:Number=-1;
		
		// configuracion
		public var configLoader:URLLoader;
		public var configXml:XMLDocument;
		public var so:SharedObject;
		public var numCodigo:Number;
		
		//arduino
		public var arduino:Arduino;
		var arduinoTimer:Timer;
		var lastPINA:Number=1-PULSADO; // suelto
		var lastPINB:Number=1-PULSADO; // suelto
		var lastPINC:Number=1-PULSADO; // suelto
		var lastPIND:Number=1-PULSADO; // suelto
		
		// FUNCTIONS
		
		public function Loop() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,preinit);
			so = SharedObject.getLocal("userData");
			numCodigo=-1;
			if (so.data.number!=null) numCodigo=so.data.number;
			// esconder alertas
			alertaGuardando.mostrar(false);
			alertaGuardado.mostrar(false);
			alertaWait.mostrar(false);
			alertaCargando.mostrar(false);
		}
		
		public function preinit(e:Event) {
			//this.y+=720;
			this.x+=640;
			this.rotation=+90;
			//stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
			//stage.scaleMode = StageScaleMode.EXACT_FIT;
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			Mouse.hide();
			// cargar configuracion XML
			configLoader=new URLLoader();
			configLoader.addEventListener(Event.COMPLETE, cargarXML);
			configLoader.load(new URLRequest("config.xml"));
		}
		
		public function cargarXML(e:Event) {
			// procesar configuracion
			var doc:XMLDocument=new XMLDocument(configLoader.data);
			var node:XMLNode = doc.firstChild;
			while (node!=null) {
				if (node.localName=="general") {	// configuracion general
					if (node.attributes.stereo!=null) STEREO=(node.attributes.stereo=="true");
					if (node.attributes.prefijo!=null) PREFIJO=node.attributes.prefijo;
					if (node.attributes.delay!=null) OFFSET=(44100*Number(node.attributes.delay));
					if (node.attributes.refresh!=null) ARDUINO_REFRESH=Number(node.attributes.refresh);
					if (node.attributes.pina!=null) PINA=Number(node.attributes.pina);
					if (node.attributes.pinb!=null) PINB=Number(node.attributes.pinb);
					if (node.attributes.pinc!=null) PINC=Number(node.attributes.pinc);
					if (node.attributes.pind!=null) PIND=Number(node.attributes.pind);
					if (node.attributes.pulsado!=null) PULSADO=Number(node.attributes.pulsado);
					if (node.attributes.width!=null) WIDTH=Number(node.attributes.width);
					if (node.attributes.height!=null) HEIGHT=Number(node.attributes.height);
				} else
				if (node.localName=="estilo") {
					var obj:Object={titulo:"", base:"", s1:"", s2:"", s3:"", s4:""};
					if (node.attributes.titulo!=null) obj.titulo=node.attributes.titulo;
					if (node.attributes.base!=null) obj.base=node.attributes.base;
					if (node.attributes.s1!=null) obj.s1=node.attributes.s1;
					if (node.attributes.s2!=null) obj.s2=node.attributes.s2;
					if (node.attributes.s3!=null) obj.s3=node.attributes.s3;
					if (node.attributes.s4!=null) obj.s4=node.attributes.s4;
					estilos.push(obj);
				} else
				if (node.localName=="pad") {
					var pad:Object={titulo:"",sonido:""};
					if (node.attributes.titulo!=null) pad.titulo=node.attributes.titulo;
					if (node.attributes.sonido!=null) pad.sonido=node.attributes.sonido;
					pads.push(pad);
				}
				node=node.nextSibling;
			}
			// continuar carga
			init(null);
		}
		
		public function init(e:Event) {
			stage.nativeWindow.width=WIDTH;
			stage.nativeWindow.height=HEIGHT;
			stage.nativeWindow.x=stage.nativeWindow.y=0;
			stage.nativeWindow.alwaysInFront=true;
			
			ready=false; //iniciamos parados
			indiceOutput=0;
			indiceReal=OFFSET;
			// output
			output.addEventListener(SampleDataEvent.SAMPLE_DATA,fOutput);
			output.play();
			// micro
			input.rate=44;
			input.setLoopBack(false);
			input.setSilenceLevel(0);
			input.addEventListener(SampleDataEvent.SAMPLE_DATA, fInput);
			// pistas de salida
			pistas.push(pista1);pista1.addEventListener(Event.COMPLETE,cargaCompleta);
			pista1.radio=67;pista1.color=0xD4B401;
			pistas.push(pista2);pista2.addEventListener(Event.COMPLETE,cargaCompleta);
			pista2.radio=90;pista2.color=0xC55726;
			pistas.push(pista3);pista3.addEventListener(Event.COMPLETE,cargaCompleta);
			pista3.radio=115;pista3.color=0x2A9BAD;
			pistas.push(pista4);pista4.addEventListener(Event.COMPLETE,cargaCompleta);
			pista4.radio=138;pista4.color=0x53B000;
			// controles de volumen
			control1.setRef(pista1);
			control2.setRef(pista2);
			control3.setRef(pista3);
			control4.setRef(pista4);
			// pulsadores
			pulsa1.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){fPulsador(1);} );
			pulsa2.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){fPulsador(2);} );
			pulsa3.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){fPulsador(3);} );
			pulsa4.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){fPulsador(4);} );
			// arduino
			//flash.system.Security.sandboxType=Security.LOCAL_WITH_NETWORK;
			arduino = new Arduino("127.0.0.1", 5331);  // son los "defaults"
			arduino.addEventListener(Event.CONNECT,onSocketConnect); // conectar al puerto
			arduino.addEventListener(IOErrorEvent.IO_ERROR,errorHandler); // error (no serproxy?)
			//arduino.addEventListener(flash.events.ErrorEvent.ERROR, errorHandler);
			arduino.addEventListener(ArduinoEvent.FIRMWARE_VERSION, onReceiveFirmwareVersion); // recibido comunicacion con arduino
			
			// botones play, rec y mezclar
			bPlay.addEventListener(MouseEvent.MOUSE_DOWN, fPlay);
			bGrabar.addEventListener(MouseEvent.MOUSE_DOWN, fGrabar);
			bMezclar.addEventListener(MouseEvent.MOUSE_DOWN, preMezclar);
			bInicio.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){if (ready) menuInicio.open();} );
			bConfigurar.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){if (ready) menuConfigurar.open();});
			bGuardar.addEventListener(MouseEvent.MOUSE_DOWN, preGuardar);
			// menus Inicial y Configurar
			menuInicio.iniciar(estilos);
			menuInicio.open();
			menuConfigurar.iniciar(pads);
			// cargar preset inicial
			//cargarEstilo();
			trace ("FIN CARGAR INICAL");
		}
		
		// arduino
		// triggered when there is an IO Error
		function errorHandler(errorEvent:IOErrorEvent):void 
		{  
			trace("- "+errorEvent.text);
			trace("- Did you start the Serproxy program ?");
		}
		
		// triggered when a serial socket connection has been established
		function onSocketConnect(e:Object):void 
		{ 
			trace("- Connection with Serproxy established. Wait one moment.");
			arduino.requestFirmwareVersion(); // request the firmware version
		}
		
		function onReceiveFirmwareVersion(e:ArduinoEvent):void {
			 trace("- Connection with Arduino - Firmata version: " + String(e.value)); 
			 trace("- Set default pin configuration.");
			 // configurar arduino (pines de entrada)
			 arduino.setPinMode(PINA, Arduino.INPUT);
			 arduino.setPinMode(PINB, Arduino.INPUT);
			 arduino.setPinMode(PINC, Arduino.INPUT);
			 arduino.setPinMode(PIND, Arduino.INPUT);
			 
			 arduino.enableDigitalPinReporting();
			 
			 trace("- Start arduino timer.");
			 arduinoTimer = new Timer(ARDUINO_REFRESH);
			 arduinoTimer.addEventListener(TimerEvent.TIMER, onArduinoTick);
			 arduinoTimer.start();
		}
		
		public function onArduinoTick(e:Event) {
			if (ready) {
				var digitalValue:Number;
				// comprobar estado de los PINes
				// PIN A
				digitalValue = arduino.getDigitalData(PINA);
				if (digitalValue != lastPINA) { // PIN A ha cambiado
					if (digitalValue==PULSADO) { // PIN A -> pasa a pulsado (a 0 o 1)
						trace("PIN:A ");
						fPulsador(1);
					}
					lastPINA=digitalValue; // almacenar estado actual
				}
				// PIN B
				digitalValue = arduino.getDigitalData(PINB);
				if (digitalValue != lastPINB) { // PIN B ha cambiado
					if (digitalValue==PULSADO) { // PIN B -> flanco de subida (de 0 -> 1)
						trace("PIN:B");
						fPulsador(2);
					}
					lastPINB=digitalValue; // almacenar estado actual
				}
				// PIN C
				digitalValue = arduino.getDigitalData(PINC);
				if (digitalValue != lastPINC) { // PIN A ha cambiado
					if (digitalValue==PULSADO) { // PIN C -> flanco de subida (de 0 -> 1)
						trace("PIN:C");
						fPulsador(3);
					}
					lastPINC=digitalValue; // almacenar estado actual
				}
				// PIN D
				digitalValue = arduino.getDigitalData(PIND);
				if (digitalValue != lastPIND) { // PIN A ha cambiado
					if (digitalValue==PULSADO) { // PIN D -> flanco de subida (de 0 -> 1)
						trace("PIN:D");
						fPulsador(4);
					}
					lastPIND=digitalValue; // almacenar estado actual
				}
			}
		}
		
		// fin arduino
		
		public function cargarEstilo(estilo:Object) {
			ready=false; // parar
			if (reproducir) fPlay(null); // parar
			menuInicio.visible=false; // ocultar menu Inicio
			if (estilo!=null) {
				alertaCargando.mostrar(true);
				// jingles
				jingles=new Array(); // vaciar los anteriores
				var p:Pista;
				p=new Pista();p.load(estilo.s1);jingles.push(p);p.addEventListener(Event.COMPLETE,cargaCompleta);
				p=new Pista();p.load(estilo.s2);jingles.push(p);p.addEventListener(Event.COMPLETE,cargaCompleta);
				p=new Pista();p.load(estilo.s3);jingles.push(p);p.addEventListener(Event.COMPLETE,cargaCompleta);
				p=new Pista();p.load(estilo.s4);jingles.push(p);p.addEventListener(Event.COMPLETE,cargaCompleta);
				// cargar pista base
				(pistas[0] as Pista).load(estilo.base);
				// esperar carga total...
			}
		}
		
		public function cargaCompleta(e:Event) {
			// comprobar si carga completa
			for (var i:int=0;i<pistas.length;i++)
				if (!(pistas[i] as Pista).ready) return; //seguir esperando
			for (i=0;i<jingles.length;i++)
				if (!(jingles[i] as Pista).ready) return; //seguir esperando
			// todos cargados
			duracion=((pistas[0] as Pista).buffer.length)/4; // duracion de la pista base
			indiceOutput=0; // rewind
			indiceReal=OFFSET; // rewind
			// vaciar pistas (excepto pista 0=base)
			for (i=1;i<pistas.length;i++) 
				(pistas[i] as Pista).reset(duracion);
			(pistas[0] as Pista).volumen=1;
			// reiniciar controlPista
			(control1 as ControlPista).setRef();
			(control2 as ControlPista).setRef();
			(control3 as ControlPista).setRef();
			(control4 as ControlPista).setRef();
			// todo listo
			ready=true;
			trace("todo cargado");
			
			// eliminar listeners
			for (i=0; i<jingles.length;i++)
				(jingles[i] as Pista).removeEventListener(Event.COMPLETE,cargaCompleta);
			
			alertaCargando.mostrar(false);
			// auto play
			fPlay(null);
		}
		
		// boton Play
		public function fPlay(e:Event) {
			if (ready) {
				if (reproducir) { // enmarcha
					reproducir=false; //parar
					indiceOutput=0;
					indiceReal=OFFSET;
					bPlay.gotoAndStop(1);
				} else { // parado
					if (ready) { // si todo cargado...
						reproducir=true; //iniciar
						indiceOutput=0;
						indiceReal=OFFSET;
						bPlay.gotoAndStop(2);
					}
				}
			}
		}
		
		// boton Grabar
		public function fGrabar(e:Event) {
			if (ready) {
				if (grabar) { // grabando...
					grabar=false; // parar
					if (pistaMicro!=-1) { // si hubo pista de grabacion
						// volcar buffer de micro, sobre pista final
						bufferMicro.libre=false;
						(pistas[pistaMicro] as Pista).mix(bufferMicro,indiceRecStart);
						pistaMicro=-1;
					}
					bGrabar.gotoAndStop(1);
				} else { // no grabando
					if (ready) { // si todo cargado...
						grabar=true; // iniciar
						bGrabar.gotoAndStop(2);
					}
				}
			}
		}
		
		// boton Mezclar
		public function preMezclar(e:Event=null) {
			if (ready) {
				ready=false;
				alertaWait.mostrar(true);
				new Postponer(fMezclar);
			}
		}
		
		public function fMezclar(e:Event=null) {
			// mezclar todo... sobre la primera
			pista1.suma(pista4);
			pista1.suma(pista3);
			pista1.suma(pista2);
			alertaWait.mostrar(false);
			ready=true;
		}
		
		// reproduccion salida (mezcla de pistas)
		
		public function fOutput(e:SampleDataEvent) {
			var p:Pista;
			for (var i:int = 0; i < 4096; i++) {  // 8192
				var sample:Number=0;
				if (reproducir && ready) {
					for (var j:int=0;j<pistas.length;j++) {
						p=pistas[j] as Pista;
						if (!p.mute) {
							p.buffer.position=(indiceReal*4);
							if (p.buffer.bytesAvailable>0) {
								sample+=(p.buffer.readFloat()*p.volumen);
							}
						} //not muted
					} // for j (pistas)
					indiceReal++;
					indiceOutput++;
					if (indiceOutput>=duracion) {
						indiceOutput=0;
						pistaJingles=-1;
					}
					if (indiceReal>=duracion) {
						indiceReal=0;
					}
				} // if ready
				if (menuConfigurar.isPlaying && extraPlay!=null && extraPlay.ready) {
					if (extraPlay.buffer.bytesAvailable>0)
						sample+=extraPlay.buffer.readFloat();
					else {
						menuConfigurar.fPlay(null);
						extraPlay=null; // sonar solo 1 vez
					}
				}
				e.data.writeFloat(sample);
			} // for i (samples)
		}
		
		
		// grabar de micro
		public function fInput(e:SampleDataEvent) {
			if (grabar) {
				if (pistaMicro==-1) {
					// inicio de nueva grabacion (pista nueva)
					for (var i:int=0; i<pistas.length;i++) 
						if ((pistas[i] as Pista).libre) {pistaMicro=i;break;} //encontrada pista libre
					if (pistaMicro!=-1) {
						// encontrada...
						var tp:Pista=(pistas[pistaMicro] as Pista);
						//tp.reset();
						tp.libre=false;
						tp.listaUsos=new Array({ini:(indiceOutput/duracion),fin:(indiceOutput/duracion)});
						indiceRecStart=indiceOutput;
						bufferMicro.reset();
					}
					// no pistas libres
				}
				if (pistaMicro!=-1) {
					var tmp:Pista=(pistas[pistaMicro] as Pista);
					if (tmp.libre) {
						// han hecho "reset" mientras se grababa
						tmp.libre=false;
						tmp.listaUsos=new Array({ini:(indiceOutput/duracion),fin:(indiceOutput/duracion)});
						indiceRecStart=indiceOutput;
						bufferMicro.reset();
					}
					// tenemos pista en la que grabar
					var dist:Number=(indiceRecStart-indiceOutput);
					if (dist>0 && dist<e.data.bytesAvailable) {
						// circulo completo... detener grabacion
						(pistas[pistaMicro] as Pista).listaUsos[0]={ini:0,fin:1};
						(pistas[pistaMicro] as Pista).redibujar();
						trace("circulo completo");
						fGrabar(null);
					} else {
						// seguir grabando
						var t:Number;
						while (e.data.bytesAvailable>0) {
							t=e.data.readFloat();
							bufferMicro.buffer.writeFloat(t);
							if (STEREO) bufferMicro.buffer.writeFloat(t);
						}
						// actualizar grafico
						(pistas[pistaMicro] as Pista).listaUsos[0].fin=(indiceOutput/duracion);
						(pistas[pistaMicro] as Pista).redibujar();
					}
				} else {
					// no se tiene pista
					// marcar "grabar" como parado
					fGrabar(null);
				}
			}
			if (menuConfigurar.isRecording && extraRec!=null) {
				// grabar micro a pista extra (para crear nuevos pads)
				// rebobinar buffer recibido
				var tr:Number; // temp record
				e.data.position=0;
				while (e.data.bytesAvailable>0) {
					tr=e.data.readFloat();
					extraRec.buffer.writeFloat(tr);
					if (STEREO) extraRec.buffer.writeFloat(tr);
				}
				if (extraRec.buffer.length>=(duracion*4)) {
					// grabado suficiente como para una vuelta completa
					// detener : informar a MenuConfigurar
					menuConfigurar.fRec(null);
				}
			}
		}
		
		
		// pulsadores
		
		public function fPulsador(n:Number) {
			if (ready && reproducir) {
				trace("pulsado: "+n+" in "+indiceOutput+"/"+duracion+"="+indiceOutput/duracion);
				if (pistaJingles==-1) {
					// inicio uso de pulsadores (nueva pista)
					for (var i:int=0; i<pistas.length;i++) 
						if ((pistas[i] as Pista).libre) {pistaJingles=i;break;} //encontrada pista libre
					// no pistas libres
				}
				if (pistaJingles!=-1) {
					// grabar en pista disponible
					var j:Pista=(jingles[n-1] as Pista);
					(pistas[pistaJingles] as Pista).mix(j,indiceReal);
				}
			}
		}
		
		
		// guardar WAV
		public function preGuardar(e:Event=null) {
			if (ready && !grabar) {	// mientras se graba de micro.. no se puede volcar a disco
				alertaGuardando.mostrar(true);
				if (reproducir) fPlay(null); // si está en marcha... pararlo
				ready=false;
				new Postponer(fGuardar);
			}
		}
		
		public function fGuardar(e:Event=null) {
				trace("fGuardar");
				// crear pista de salida
				var salida:Pista=new Pista(duracion);
				// mezclar las 4 pistas
				for (var i:int=0;i<pistas.length;i++)
					salida.suma((pistas[i] as Pista));
				salida.buffer.position=0;
				
				// calcular codigo				
				numCodigo=numCodigo+1;	// avanzar numero
				so.data.number=numCodigo; so.flush();	// guardar
				var codigo:String=PREFIJO+zeroPad(numCodigo,4);	// componer con prefijo
				
				// archivo de salida
				var fname:File=File.documentsDirectory;
				fname=fname.resolvePath(codigo+".wav");
				var archivo:FileStream=new FileStream();
				archivo.open(fname,FileMode.WRITE);
				// grabar archivo de salida
				var ww:WAVWriter= new WAVWriter();
				ww.processSamples(archivo,salida.buffer,44100,2);
				// cerrar archivo (por seguridad)
				archivo.close();
				ready=true;
				// mostrar letrero
				alertaGuardando.mostrar(false);
				alertaGuardado.codigo.text=codigo;
				alertaGuardado.mostrar(true);
		}
		
		public function zeroPad(number:int, width:int):String {
		   var ret:String = ""+number;
		   while( ret.length < width )
			   ret="0" + ret;
		   return ret;
		}
		
		public function tecla(e:KeyboardEvent) {
			trace("tecla: "+e.keyCode);
			if (e.keyCode==Keyboard.R && e.altKey && e.ctrlKey) {
				trace("reset");
				numCodigo=-1;
				so.data.number=numCodigo;
				so.flush();
			} else
			if (e.keyCode==Keyboard.ESCAPE) {
				stage.nativeWindow.close();
			} else
			if (e.keyCode==Keyboard.M) {
				trace("silenciar...");
				 mute(true);
			}
		}
		
		public function mute(b:Boolean) {
			SoundMixer.soundTransform = new SoundTransform((b)?0:1);
		}
		
	}
	
}
