package  {
	
	import flash.display.MovieClip;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	public class AlertaGuardado extends Alerta {
		
		public function AlertaGuardado() {
			// constructor code
			addEventListener(MouseEvent.MOUSE_DOWN, function(e:Event){mostrar(false);} );
		}
		
		/*
		override public function mostrar(v:Boolean) {
			visible=v;
			(parent as MovieClip).setChildIndex(this,(parent as MovieClip).numChildren-1);
			(parent as Loop).mute(v);
		}
		//*/
				
	}
	
}
