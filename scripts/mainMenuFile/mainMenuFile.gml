function mainMenuFile(){
	openFile()
	saveFile()
}

function openFile(){
	if (menu_item("Open")) {
		var fname = get_open_filename_external("Sprite layer files|*spl");
		if (fname == "") return false;
		
		with(controller) load_session(fname);
	}
}

function saveFile(){
	if (menu_item("Export")) {
		var fname = get_save_filename_external("Sprite layer files|*spl");
		
		with(controller) save_session(fname);
	}
}