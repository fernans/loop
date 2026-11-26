package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	
	
	public class Metronomo extends MovieClip {
		
		
		public function Metronomo() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			addEventListener(Event.ENTER_FRAME, frame);
		}
		
		public function frame(e:Event) {
			var p:Loop=parent as Loop;
			this.rotation=(p.indiceOutput/p.duracion)*360;
		}
	}
	
}
