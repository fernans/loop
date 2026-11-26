package  {
	
	import fl.controls.listClasses.CellRenderer; 
	import flash.text.TextFormat;
	
	public class LoopCellRenderer extends CellRenderer {

		public function LoopCellRenderer() {
			// constructor code
			 super (); 
		}
		
		override protected function drawLayout ():void
        {
			var linkedFont:arial_bold = new arial_bold();
			textField.defaultTextFormat=new TextFormat(linkedFont.fontName,null,0xFFFFFF);
			// Font.enumerateFonts()[0].fontName
			textField.embedFonts=true;
            textField.wordWrap = true;
            textField.autoSize = "left";
            textField.width = this.width;
            textField.htmlText=this.label;
            super.drawLayout ();
        } 

	}
	
}
