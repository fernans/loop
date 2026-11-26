package  {
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.events.Event;
	
	
	public class Postponer {

		private var t:Timer;
		private var f:Function;
		
		public function Postponer(func:Function, delay:Number=20) {
			// constructor code
			t=new Timer(delay,1);
			t.addEventListener(TimerEvent.TIMER, complete);
			f=func;
			t.start();
		}
		
		private function complete(e:Event=null) {
			f.call();
			t.removeEventListener(TimerEvent.TIMER, complete);
			t=null;
		}

	}
	
}
