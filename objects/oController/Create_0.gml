
//systems
interface = new EditorInterface(self);
action = new ActionControl();

key = new Keybinds();
bind = key.environment;

grid = new Grid();
grid.set_size(32, 128);

camera = new Camera();
camera.setup();

//setup
key.bind("extrude", "e", false, KEY.PRESS);
key.bind("move", "g", false, KEY.PRESS);
key.bind("add", "a", false, KEY.PRESS);
key.bind("snap", vk_control, false, KEY.HOLD);
key.bind("remove", vk_delete, false, KEY.HOLD);
key.bind("undo", [vk_control, "z"], true, KEY.HOLD);
key.bind("redo", [vk_control, "y"], true, KEY.HOLD);
key.bind("save", [vk_control, "s"], true, KEY.HOLD);

//cache
session = "-1";
read_config();

dimensions = {width: window_get_width(), height: window_get_height()}

offset = {
	x: 0,
	y: 0,
}

canvas = {
	color: layer_background_get_blend(layer_get_id("Background")),
	image: 0,
	scale: 1,
	
	offset: {
		x: 0,
		y: 0,
	}
}

enum MODE { CREATE_RIG, RIG_SPRITE, ANIMATE };
enum INTERACT { MOVE };

sprites = [];
doindex = 0;
dolist = [];

selected = {
	sprite: pointer_null,
	interaction: pointer_null,
}

end_interaction = function() {
	switch (selected.interaction) {
	case INTERACT.MOVE:
		
		break;
	}
	
	selected.sprite = pointer_null;
	selected.interaction = pointer_null;
}


if (session != "-1") load_session(session);
