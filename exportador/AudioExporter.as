package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.utils.ByteArray;
	import flash.media.Sound;
	import flash.net.URLRequest;
	import flash.events.SampleDataEvent;
	import flash.events.IOErrorEvent;
	import fl.controls.ProgressBarMode;
	import flash.filesystem.File;
	import flash.net.FileFilter;
	import flash.filesystem.FileStream;
	import flash.filesystem.FileMode;
	
	public class AudioExporter extends MovieClip {
		
		// carga de audios externos
		public var sourceSound:Sound;
		public var tempBuffer:ByteArray;
		public var url:String;
		
		public function AudioExporter() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			bAbrir.addEventListener(MouseEvent.CLICK, fAbrir);
			addEventListener(Event.COMPLETE, fin);
			procesando.visible=false;
			error.visible=false;
			bProgreso.mode=ProgressBarMode.MANUAL;
			bProgreso.setProgress(0,100);
		}
		
		public function fAbrir(e:Event=null) {			
			var f:File=new File();
			f.addEventListener(Event.SELECT, fSelectedFile);
			f.browseForOpen("Archivo MP3 a Exportar",[new FileFilter("Archivos MP3","*.mp3"), new FileFilter("Todos los Archivos","*.*")]);
			// esperar a que el usuario seleccione
		}
		
		public function fSelectedFile(e:Event) {
			bAbrir.enabled=false;
			procesando.visible=true;
			error.visible=false;
			
			url=(e.target as File).url;
			
			sourceSound = new Sound();
			sourceSound.addEventListener(Event.COMPLETE, copiaSonido);
			sourceSound.addEventListener(IOErrorEvent.IO_ERROR,errorHandler); // error (url no encontrado)
			sourceSound.load(new URLRequest(url));
		}
		
		public function errorHandler(e:IOErrorEvent) {
			trace("Error cargando pista: "+e.text);
			procesando.visible=false;
			error.visible=true;
			bAbrir.enabled=true;
		}
		
		public function copiaSonido(e:Event) {
			tempBuffer=new ByteArray();
			var temp:Sound=new Sound();
			temp.addEventListener(SampleDataEvent.SAMPLE_DATA, processSound);
    		temp.play();
		}
		
		public function processSound(e:SampleDataEvent):void
		{
			var t:ByteArray=new ByteArray();
			sourceSound.extract(t,4096);
			if (t.length>0 && t.length>(4096*4)) {
				//trace(tempBuffer.length+"/"+(sourceSound.bytesTotal*4)+":"+sourceSound.length*44.1*4*2);
				t.position=0;
				tempBuffer.writeBytes(t);
				t.position=0;
				e.data.writeBytes(t);
				bProgreso.setProgress(tempBuffer.length,sourceSound.length*44.1*4*2);
			} else {
				// copiar sonido TOTAL del tempBuffer al buffer principal
				bProgreso.setProgress(1,1);
				trace("cargado: "+tempBuffer.length+" ("+sourceSound.url+")");
				(e.target as Sound).removeEventListener(SampleDataEvent.SAMPLE_DATA, processSound);
				dispatchEvent(new Event(Event.COMPLETE));
			}
		}
		
		
		public function fin(e:Event=null) {
			// TODO CARGADO (en tempBuffer);
			// generar url de salida
			var i:Number=url.indexOf(".mp3");
			if (i<0) i=url.indexOf(".MP3");
			if (i>=0) url=url.substring(0,i);
			url=url+".raw";

			// guardar en disco
			tempBuffer.position=0;
			var f:File=new File(url);
			var fs:FileStream=new FileStream();
			fs.open(f,FileMode.WRITE);
			fs.writeBytes(tempBuffer);
			fs.close();
			
			bAbrir.enabled=true;
			procesando.visible=false;
			error.visible=false;
		}
		
	}
	
}
