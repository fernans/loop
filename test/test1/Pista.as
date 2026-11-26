package  {
	
	import flash.display.MovieClip;
	import flash.media.Microphone;
	import flash.media.Sound;
	import flash.utils.ByteArray;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.SampleDataEvent;
	import flash.media.SoundChannel;
	import fl.controls.Slider;
	
	public class Pista extends MovieClip {
		
		public var buffer:ByteArray=null;
		public var mic:Microphone=null;
		public var output:Sound=null;
		public var outChan:SoundChannel=null;
		
		public function Pista() {
			// constructor code
			stop();
			buffer=new ByteArray();
			output=new Sound();
			outChan=new SoundChannel();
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
			playButton.addEventListener(MouseEvent.CLICK, fPlay);
			recButton.addEventListener(MouseEvent.CLICK, fRec);
		}
		
		public function fPlay(e:Event) {
			trace("play Start");
			playButton.removeEventListener(MouseEvent.CLICK, fPlay);
			recButton.removeEventListener(MouseEvent.CLICK, fRec);
			gotoAndStop("play");
			stopPlayButton.addEventListener(MouseEvent.CLICK, fStopPlay);
			//iniciar la reproduccion
			buffer.position=0;
			output.addEventListener(SampleDataEvent.SAMPLE_DATA,fPlayData);
			trace("antes de play");
			outChan=output.play();
			trace("tras play");
			//outChan.addEventListener(Event.SOUND_COMPLETE, fStopPlay);
		}
		
		public function fPlayData(e:SampleDataEvent) {
			if (buffer.bytesAvailable>0) {
				for (var i:int = 0; i < 8192; i++) {
					var sample:Number=0;		
					if (buffer.bytesAvailable>0) {		
					  	sample=buffer.readFloat();	
						sample*=(volumen.value/100);
					}
					e.data.writeFloat(sample);
				}
				if (e.data.length<8192) {
					trace("faltan");
					while (e.data.length<8192) e.data.writeFloat(0);
				}
			} else {
				fStopPlay(null); //detener al final
			}
		}
		
		public function fStopPlay(e:Event) {
			trace("play Stop");
			if (stopPlayButton!=null) stopPlayButton.removeEventListener(MouseEvent.CLICK, fStopPlay);
			outChan.stop();
			output.removeEventListener(SampleDataEvent.SAMPLE_DATA,fPlayData);
			buffer.position=0;
			setStop();
		}
		
		public function fRec(e:Event) {
			trace("rec Start");
			gotoAndStop("rec");
			stopRecButton.addEventListener(MouseEvent.CLICK, fStopRec);
			// iniciar grabacion
			buffer=new ByteArray();
			mic=Microphone.getMicrophone();
			mic.rate=44;
			mic.addEventListener(SampleDataEvent.SAMPLE_DATA,fSaveData);
		}
		
		public function fSaveData(e:SampleDataEvent) {
			buffer.writeBytes(e.data,0,e.data.bytesAvailable);
			trace(buffer.length);
		}
		
		public function fStopRec(e:Event) {
			trace("rec Stop");
			stopRecButton.removeEventListener(MouseEvent.CLICK, fStopRec);
			mic.removeEventListener(SampleDataEvent.SAMPLE_DATA,fSaveData);
			trace(buffer.length/8192);
			setStop();
		}
		
		
	}
	
}
