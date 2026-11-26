package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.SampleDataEvent;
	import flash.media.Sound;
	import flash.media.SoundChannel;
	
	public class Master extends MovieClip {
		
		public var pistas:Array=new Array();
		
		private var output:Sound = new Sound();
		private var outChan:SoundChannel = new SoundChannel;
		
		
		public function Master() {
			// constructor code
			setStop(null);
		}
		
		public function setStop(e:Event) {
			// parar reproduccion (si la hay)
			outChan.stop();
			output.removeEventListener(SampleDataEvent.SAMPLE_DATA,fPlayData);
			outChan.removeEventListener(Event.SOUND_COMPLETE, setStop);
			if (stopButton!=null) stopButton.removeEventListener(MouseEvent.CLICK, setStop);
			gotoAndStop("stop");
			// activar boton play
			playButton.addEventListener(MouseEvent.CLICK, setPlay);
		}
		
		public function setPlay(e:Event) {
			playButton.removeEventListener(MouseEvent.CLICK, setPlay);
			gotoAndStop("play");
			// activar boton stop
			stopButton.addEventListener(MouseEvent.CLICK, setStop);
			// detener y rebobinar todas las pistas
			for (var i:int=0; i<pistas.length;i++) {
				var p:Pista=pistas[i] as Pista;
				p.fStopPlay(null);
			}
			// iniciar reproduccion
			output.addEventListener(SampleDataEvent.SAMPLE_DATA, fPlayData);
			outChan=output.play();
			//outChan.addEventListener(Event.SOUND_COMPLETE, setStop);
			
		}
		
		public function fPlayData(e:SampleDataEvent) {
			trace("playData");
			var still:Boolean=false;
			for (var i:int = 0; i < 8192; i++) {
				var sample:Number=0;	
				for (var j:int=0;j<pistas.length;j++) {
					var p:Pista=pistas[j] as Pista;
					if (p.buffer.bytesAvailable>0) {
						still=true;
						var tempSample:Number=0;
						tempSample=p.buffer.readFloat();	
						tempSample*=(p.volumen.value/100);
						sample+=tempSample;
					}
				} // for j (pistas)
				if (still) e.data.writeFloat(sample);
			} // for i (samples)
			if (!still) { // ninguna pista con datos
				trace("sin datos");
				setStop(null); //detener
			}
		}
		
	}
	
}
