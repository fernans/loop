package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	
	
	public class Loop extends MovieClip {
		
		
		public function Loop() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event) {
			addEventListener(Event.ADDED_TO_STAGE, init);
			// crear control main
			var m:Master=new Master();
			m.x=m.width/2; m.y=m.height/2;
			addChild(m);
			// crear pistas
			var ty=0;
			for (var i:int=0; i<5; i++) {
				var p:Pista=new Pista();
				ty+=(p.height/2)+(50);
				p.x=p.width/2; p.y=ty;
				addChild(p);
				m.pistas.push(p);
			}
			
		}
	}
	
}
