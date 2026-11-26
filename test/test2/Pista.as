package  {
	
	import flash.display.MovieClip;
	import flash.utils.ByteArray;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import fl.controls.Slider;
	
	public class Pista extends MovieClip {
		
		public var isPlaying:Boolean=false;
		public var isRecording:Boolean=false;
		public var buffer:ByteArray=null;
		
		public function Pista() {
			// constructor code
			stop();
			buffer=new ByteArray();
			setStop();
			volumen.maximum=200;
			volumen.minimum=0;
			volumen.value=100;
			volumen.snapInterval=0;
			volumen.tickInterval=25;
			volumen.liveDragging=true;
		}
		
		public function setStop() {
			gotoAndStop("stop");
			isPlaying=false;
			isRecording=false;
			buffer.position=0;
			playButton.addEventListener(MouseEvent.CLICK, fPlay);
			recButton.addEventListener(MouseEvent.CLICK, fRec);
		}
		
		public function fPlay(e:Event) {
			trace("play Start");
			playButton.removeEventListener(MouseEvent.CLICK, fPlay);
			recButton.removeEventListener(MouseEvent.CLICK, fRec);
			gotoAndStop("play");
			buffer.position=0;
			isPlaying=true;
			stopPlayButton.addEventListener(MouseEvent.CLICK, fStopPlay);
		}
		
		public function fStopPlay(e:Event) {
			trace("play Stop");
			if (stopPlayButton!=null) stopPlayButton.removeEventListener(MouseEvent.CLICK, fStopPlay);
			setStop();
		}
		
		public function fRec(e:Event) {
			trace("rec Start");
			gotoAndStop("rec");
			buffer=new ByteArray();
			isRecording=true;
			stopRecButton.addEventListener(MouseEvent.CLICK, fStopRec);
			// iniciar grabacion
		}
		
		public function fStopRec(e:Event) {
			trace("rec Stop");
			isRecording=false;
			stopRecButton.removeEventListener(MouseEvent.CLICK, fStopRec);
			setStop();
		}

	}
	
}
