if (mouse_check_button_pressed(mb_left)) {
	end_interaction();
}

if (interface.step()) exit;

if (bind.add) add_sprite();

if (bind.save) {
	if (session == "-1") session = get_save_filename_external(".spl")
	
	save_session(session);
}

if (bind.move and selected.sprite != pointer_null) {
	offset.x = camera.mouse.x - selected.sprite.origin.x;
	offset.y = camera.mouse.y - selected.sprite.origin.y;
	
	selected.interaction = INTERACT.MOVE;
}

switch (selected.interaction) {
case INTERACT.MOVE:
	var tx = camera.mouse.x - offset.x;
	var ty = camera.mouse.y - offset.y;
	
	if (bind.snap) {
		var snap = grid.snap(tx, ty);
		tx = snap.x;
		ty = snap.y;
	}
	
	selected.sprite.origin.x = tx;
	selected.sprite.origin.y = ty;
	break;
}



camera.step();
