package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.display.Sprite;
	import flash.filters.ColorMatrixFilter;
	import flash.geom.ColorTransform;
	import fl.motion.Color;
	import flash.geom.Rectangle;
	
	public class ControlPista extends MovieClip {
		
		public var ref:Pista=null;
		public var dragging:Boolean=false;
		public var draggingControl:Boolean=false;
		public var refX:Number;
		public var refY:Number;
		public var muted:Boolean=false;
		
		private var pistaDestino:ControlPista=null;
		
		public function ControlPista() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			refX=x; refY=y;
			
			// control de volumen
			slider.addEventListener(MouseEvent.MOUSE_DOWN, pulsar);
			slider.addEventListener(MouseEvent.MOUSE_UP, soltar);
			slider.addEventListener(MouseEvent.MOUSE_OUT, soltar);
			slider.addEventListener(MouseEvent.MOUSE_MOVE, mover);
			// reset de pista
			reset.addEventListener(MouseEvent.MOUSE_DOWN, fReset);
			// mute de pista
			mute.addEventListener(MouseEvent.MOUSE_DOWN, fMute);
			// mezcla de pistas (arrastre del control completo)
			//base.addEventListener(MouseEvent.MOUSE_DOWN, pulsarControl);
			//base.addEventListener(MouseEvent.MOUSE_UP, soltarControl);
			//base.addEventListener(MouseEvent.MOUSE_MOVE, moverControl);
			barra.addEventListener(MouseEvent.MOUSE_DOWN, pulsarControl);
			barra.addEventListener(MouseEvent.MOUSE_UP, soltarControl);
			barra.addEventListener(MouseEvent.MOUSE_MOVE, moverControl);
			addEventListener(MouseEvent.MOUSE_OUT, mover);
			
		}
		
		public function setRef(r:Pista=null) {
			if (r!=null) {ref=r;ref.controlador=this;}
			if (ref!=null) {
				var ct:ColorTransform=new ColorTransform();
				ct.color=ref.color;
				(barra as MovieClip).transform.colorTransform=ct;
				slider.y=-ref.volumen*barra.height*0.5;
				barra.alpha = (ref.libre)?0:1;
			}
		}
		
		// mezcla de pistas (arrastre del control completo)
		public function pulsarControl(e:Event) {
			if ((parent as Loop).ready && ref!=null && !ref.libre) {
				barra.startDrag();
				draggingControl=true;
				parent.setChildIndex(this,parent.numChildren-1);
			}
		}
		
		public function soltarControl(e:Event) {
			if (draggingControl) {
				// buscar control destino
				var t:ControlPista=buscarControl(barra.dropTarget);
				// fin de drag
				barra.stopDrag();
				draggingControl=false;
				// volver a la posicion original
				barra.x=barra.y=0;
				barra.alpha=1;
				// realizar mezcla
				if (t!=null && t!=this) {
					pistaDestino=t;
					// retrasar la mezcla
					(parent as Loop).ready=false;
					(parent as Loop).alertaWait.mostrar(true);
					new Postponer(mezclar);
				}
			}
		}
		
		public function mezclar() {
			// pista ref, sobre pista t.ref
			pistaDestino.ref.suma(ref);
			pistaDestino.barra.alpha = (pistaDestino.ref.libre)?0:1; // destino
			pistaDestino=null;
			barra.alpha = (ref.libre)?0:1; // yo
			// fin de la mezcla
			(parent as Loop).alertaWait.mostrar(false);
			(parent as Loop).ready=true;
		}
		
		public function moverControl(e:Event) {
			if (draggingControl) {
				if (buscarControl(barra.dropTarget)!=null) {
					barra.alpha=0.5;
				} else {
					barra.alpha=1;
				}
			}
		}
		
		public function buscarControl(item:Object):ControlPista {
			var t:ControlPista;
			while (item!=null) {
				t=item as ControlPista;
				if (t!=null) break;
				item=item.parent;
			}
			return t;
		}
		
		
		
		// control de volumen
		
		public function pulsar(e:MouseEvent) {
			if ((parent as Loop).ready) {
				var r:Rectangle=barra.getRect(barra);
				r.x+=(r.width*0.5);
				r.width=0;
				slider.startDrag(false,r);
				dragging=true;
			}
		}
		
		public function soltar(e:MouseEvent) {
			if (dragging) {
				slider.stopDrag();
				dragging=false;
			}
		}
		
		public function mover(e:MouseEvent) {
			if (dragging) {
				// ajustar volumen
				if (ref!=null) ref.volumen=(-slider.y*2/barra.height);
			}
		}
		
		public function fReset(e:Event) {
			// vaciar pista
			if ((parent as Loop).ready) {
				trace("reset");
				if (ref!=null) {
					(parent as Loop).ready=false;
					(parent as Loop).alertaWait.mostrar(true);
					new Postponer(vaciarPista);
				}
			}
		}
		
		public function vaciarPista() {
			ref.reset(-1);
			(parent as Loop).ready=true;
			(parent as Loop).alertaWait.mostrar(false);
		}
		
		public function fMute(e:Event) {
			if ((parent as Loop).ready) {
				if (muted) { // mutado... desmutar
					muted=false;
					mute.gotoAndStop(1);
				} else { // en sonido... mutar
					muted=true;
					mute.gotoAndStop(2);
				}
				if (ref!=null) ref.mute=muted;
			}
		}
		
	}
	
}
