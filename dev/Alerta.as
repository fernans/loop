package  {
	
	import flash.display.MovieClip;
	
	public class Alerta extends MovieClip {

		public function Alerta() {
			// constructor code
		}
		
		public function mostrar(v:Boolean) {
			visible=v;
			(parent as MovieClip).setChildIndex(this,(parent as MovieClip).numChildren-1);
			(parent as Loop).mute(v);
		}

	}
	
}
