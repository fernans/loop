package  {
	
	import flash.display.MovieClip;
	import fl.data.DataProvider;
	import flash.events.Event;
	
	public class MenuInicio extends MovieClip {
		
		
		public function MenuInicio() {
			// constructor code
			this.visible=false;
			listaEstilos.setStyle ("cellRenderer",LoopCellRenderer);
		}
		
		public function iniciar(estilos:Array) {
			// lista estilos
			var dp:DataProvider=new DataProvider();
			//dp.addItem({label:"-- Selecciona Estilo --",data:null});
			for (var i:int=0;i<estilos.length;i++)
				dp.addItem({label:estilos[i].titulo, data:estilos[i]});
			listaEstilos.dataProvider=dp;
			listaEstilos.addEventListener(Event.CHANGE, cargarEstilo);
		}
		
		public function open() {
			this.visible=true;
			listaEstilos.selectedItem=-1;
			var p:Loop=(this.parent as Loop);
			if (p.reproducir) p.fPlay(null); // parar
			p.setChildIndex(this,p.numChildren-1); // put on top
		}
		
		public function close() {
			this.visible=false;
		}
		
		public function cargarEstilo(e:Event=null) {
			var estilo:Object=listaEstilos.selectedItem;
			if (estilo!=null && estilo.data!=null) {
				estilo=estilo.data;
				trace("Cargando estilo: "+estilo.titulo);
				(parent as Loop).cargarEstilo(estilo);
			}
		}
	}
	
}
