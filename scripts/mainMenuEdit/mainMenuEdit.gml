function mainMenuEdit(){
	mainMenuEditCanvas()
	mainMenuEditGrid();
}


function mainMenuEditCanvas() {
	menu_strip("Canvas", "edtCanvas", function(){
		
		begin_group();
			text("background");
			same_line(100, -1);
			controller.canvas.color = color_editor("", "edtBgCol", controller.canvas.color, function(col){
				layer_background_blend(layer_get_id("Background"), col);
			});
		end_group();
		
		paragraph("Sprite")
		
		begin_group();
			text("scale");
			same_line(100, -1);
			controller.canvas.scale = int_input("", "edtSprScale", controller.canvas.scale, 1, 1, controller.grid.build);
		end_group();
	})	
}
function mainMenuEditGrid() {
	menu_strip("Grid", "edtGrid", function(){
		begin_group();
			controller.grid.enabled = checkbox("enabled", controller.grid.enabled)[1];
		end_group();
		
		begin_group();
			text("size");
			same_line(100, -1);
			controller.grid.size = int_input("", "edtGrdSiz", controller.grid.size, 1, 1, controller.grid.build);
		end_group();
		
		separator();
		
		begin_group();
			text("line color");
			same_line(100, -1);
			controller.grid.line = color_editor("", "edtGrdLin", controller.grid.line, controller.grid.build);
		end_group();
		
		begin_group();
			text("origin color");
			same_line(100, -1);
			controller.grid.origin = color_editor("", "edtGrdOrg", controller.grid.origin, controller.grid.build);
		end_group();
		
	})	
}