globalvar latestSprite, spriteMap;
latestSprite = -1;
spriteMap = {};

function add_sprite(){
	var path = get_open_filename_external();
	show_debug_message("File -" + path + " - checking new line");

	if (path == "") return;
	
	latestSprite = sprite_add(path, 1, false, false, 0, 0);
	spriteMap[$ latestSprite] = {
		path: path,
		name: string_replace(filename_name(path), filename_ext(filename_name(path)), ""),
	}
}