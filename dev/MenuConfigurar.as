package  {
	
	import flash.display.MovieClip;
	import fl.data.DataProvider;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	public class MenuConfigurar extends MovieClip {
		
		public var padSelected:Number=-1;
		public var isPlaying:Boolean=false;
		public var isRecording:Boolean=false;
		
		public function MenuConfigurar() {
			// constructor code
			this.visible=false;
			bVolver.addEventListener(MouseEvent.MOUSE_DOWN,close);
			bPlay.addEventListener(MouseEvent.MOUSE_DOWN, fPlay);
			bRec.addEventListener(MouseEvent.MOUSE_DOWN, fRec);
			pad1.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){seleccionarPad(1);} );
			pad2.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){seleccionarPad(2);} );
			pad3.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){seleccionarPad(3);} );
			pad4.addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){seleccionarPad(4);} );
			listaSonidos.setStyle ("cellRenderer",LoopCellRenderer);
		}
		
		public function open() {
			this.visible=true;
			var p:Loop=(this.parent as Loop);
			if (p.reproducir) p.fPlay(null); // parar
			p.setChildIndex(this,p.numChildren-1); // put on top
			listaSonidos.visible=false;
			padSelected=-1; // ninguno
			bPlay.alpha=0.5;
			bRec.alpha=0.5;
		}
		
		public function close(e:Event=null) {
			if (!isRecording) { // mientras grabas, no puedes salir
				this.visible=false;
				seleccionarPad(-1); // deseleccionar todos
				var p:Loop=(this.parent as Loop);
				if (!p.reproducir) p.fPlay(null); // auto-play
			}
		}
		
		public function iniciar(pads:Array) {
			// lista pads
			var dp:DataProvider=new DataProvider();
			//dp.addItem({label:"-- Selecciona Estilo --",data:null});
			for (var i:int=0;i<pads.length;i++)
				dp.addItem({label:pads[i].titulo, data:pads[i]});
			listaSonidos.dataProvider=dp;
			listaSonidos.addEventListener(Event.CHANGE, cargarPad);
		}
		
		public function seleccionarPad(s:Number) {
			if (!isRecording) { // mientras grabas, no puedes cambiar de pad
				setActive(padSelected,false); // desmarcar
				padSelected=s;
				listaSonidos.visible=true;
				bPlay.alpha=1;
				bRec.alpha=1;
				setActive(padSelected, true); // marcar
			}
		}
		
		public function setActive(n:Number,active:Boolean) {
			var f:Number=(active)?2:1;
			switch (n) {
				case 1:
					pad1.gotoAndStop(f);
				break;
				case 2:
					pad2.gotoAndStop(f);
				break;
				case 3:
					pad3.gotoAndStop(f);
				break;
				case 4:
					pad4.gotoAndStop(f);
				break;
				default:
				break;
			}
		}
		
		public function cargarPad(e:Event=null) {
			if (padSelected!=-1) { // algun Pad seleccionado
				var pad:Object=listaSonidos.selectedItem;
				if (pad!=null && pad.data!=null) {
					pad=pad.data;
					trace("Cargando pad: "+pad.titulo);
					var p:Loop=(parent as Loop);
					var j:Pista=(p.jingles[padSelected-1] as Pista);
					j.load(pad.sonido);
					// indicar la pista para ser reproducida 1 vez
					if (isPlaying) fPlay(null); // primero parar
					fPlay(null); // poner en marcha
				}
			}
			listaSonidos.selectedItem=-1; // deseleccionar (siempre)
		}
		
		public function fPlay(e:Event=null) {
			if (!isRecording) { // mientras grabas, no puedes darle al play
				if (isPlaying) { // parar
					bPlay.gotoAndStop(1);
					isPlaying=false;
					(parent as Loop).extraPlay=null;
				} else { // iniciar
					if (padSelected!=-1) {
						bPlay.gotoAndStop(2);
						// indicar la pista para ser reproducida 1 vez
						var p:Loop=(parent as Loop);
						var j:Pista=(p.jingles[padSelected-1] as Pista);
						j.buffer.position=0;
						p.extraPlay=j;
						isPlaying=true;
					}
				}
			}
		}
		
		public function fRec(e:Event=null) {
			if (isRecording) { // parar
				bRec.gotoAndStop(1);
				isRecording=false;
				// copiar buffer grabado al jingle (del pad) que corresponda
				var p:Loop=(parent as Loop);
				var j:Pista=(p.jingles[padSelected-1] as Pista);
				j.reset(p.extraRec.buffer.length/4);
				p.extraRec.libre=false;
				j.mix(p.extraRec);
			} else { // iniciar
				if (padSelected!=-1) {
					// si se estaba escuchando algo... se para
					if (isPlaying) fPlay(null);
					bRec.gotoAndStop(2);
					// reiniciar buffer de grabado para pads
					(parent as Loop).extraRec.reset();
					isRecording=true;
				}
			}
		}
		
	}
	
}
