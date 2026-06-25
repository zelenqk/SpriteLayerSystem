function EditorInterface(cntrl) : EditorPrefabs() constructor{
	controller = cntrl;
	
	step = function(){
		update();
		
		headerSize = mainMenu();
		
		sprite_list();
		sprite_editor();
		
		sprite_timeline();
		
		//popups
		sprite_add_widget();
		
		
		return (is_any_item_active() or is_window_hovered(EImGui_HoveredFlags.AnyWindow));
	}
	
	
	draw = function() {
		render();	
	}
}