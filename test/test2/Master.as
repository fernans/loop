package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.SampleDataEvent;
	import flash.media.Sound;
	import flash.media.SoundChannel;
	import flash.media.Microphone;
	import fl.controls.progressBarClasses.IndeterminateBar;
	
	public class Master extends MovieClip {
		
		public var pistas:Array=new Array();
		
		private var isPlaying:Boolean=false;
		
		private var output:Sound = new Sound();
		private var outChan:SoundChannel = new SoundChannel;
		private var mic:Microphone;
		
		
		public function Master() {
			// constructor code
			// input (mic)
			mic=Microphone.getMicrophone();
			mic.rate=44;
			mic.addEventListener(SampleDataEvent.SAMPLE_DATA,fSaveData);
			// output (sound)
			output.addEventListener(SampleDataEvent.SAMPLE_DATA, fPlayData);
			outChan=output.play();
			// interfaz
			setStop(null);
		}
		
		public function setStop(e:Event) {
			isPlaying=false;
			for (var i:int=0; i<pistas.length;i++) {
				var p:Pista=pistas[i] as Pista;
				p.fStopPlay(null);
			}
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
				p.fPlay(null);
			}
			isPlaying=true;
		}
		
		public function fPlayData(e:SampleDataEvent) {
			var still:Boolean=false;
			for (var i:int = 0; i < 8192; i++) {
				var sample:Number=0;	
				for (var j:int=0;j<pistas.length;j++) {
					var p:Pista=pistas[j] as Pista;
					if (p.isPlaying) {
						if (p.buffer.bytesAvailable>0) {
							var tempSample:Number=0;
							tempSample=p.buffer.readFloat();	
							tempSample*=(p.volumen.value/100);
							sample+=tempSample;
							still=true;
						} else p.fStopPlay(null);
					}
					if (p.isRecording) still=true;
				} // for j (pistas)
				e.data.writeFloat(sample);
			} // for i (samples)
			if (!still) { // ninguna pista con datos
				trace("sin datos");
				setStop(null); //detener
			}
		}
		
		public function fSaveData(e:SampleDataEvent) {
			for (var j:int=0; j<pistas.length;j++) {
				var p:Pista=pistas[j] as Pista;
				if (p.isRecording) p.buffer.writeBytes(e.data,0,e.data.bytesAvailable);
			}
			//trace(buffer.length);
		}


		/*
		mic.removeEventListener(SampleDataEvent.SAMPLE_DATA,fSaveData);
		//*/
		
	}
	
}
