function sprite_timeline(){
	var width = 500;
	var height = 60;
	
	set_next_window_size(width, height);
	set_next_window_pos(display_get_gui_width() / 2 - width / 2, display_get_gui_height() - height, EImGui_Cond.FirstUseEver);
	var flags = EImGui_WindowFlags.NoCollapse | EImGui_WindowFlags.NoScrollWithMouse | EImGui_WindowFlags.NoResize;
	
	start("Timeline", undefined, flags);
		var highest = 0;
		
		for(var i = 0; i < array_length(controller.sprites); i++) {
			var spr = controller.sprites[i];	
			highest = max(highest, spr.frames);
		}
		
		controller.canvas.image = slider_int("", controller.canvas.image, 0, highest)[1];
	finish();
}