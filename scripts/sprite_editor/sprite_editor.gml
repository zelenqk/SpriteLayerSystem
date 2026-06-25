function sprite_editor(){
	var spr = controller.selected.sprite;
	if (spr == pointer_null) return;
	
	var width = 300;
	var height = 400;
	var padding = 10;
	set_next_window_pos(display_get_gui_width() - width - padding, headerSize[1] + (height + padding * 2));
	set_next_window_size(width, height);
	
	var flags = EImGui_WindowFlags.NoResize | EImGui_WindowFlags.NoMove | EImGui_WindowFlags.NoCollapse;
	start("sprite settings", undefined, flags);
		spr.name = textbox(spr.name, "sprName");
		spr.color = color_editor("blend", "edtSprCol" + string(spr.sprite), spr.color);
		spr.alpha = slider_float("alpha", spr.alpha, 0, 1)[1];
	finish();
}