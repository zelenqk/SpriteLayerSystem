function sprite_add_widget(){
	if (latestSprite == -1) return;
	
	set_next_window_size(700, 700, EImGui_Cond.FirstUseEver);
	start("sprite editor", undefined, EImGui_WindowFlags.NoScrollWithMouse | EImGui_WindowFlags.NoCollapse);
		texture_inspector("texEdit", latestSprite);
		
		var btn_width = 80 + 60; // button widths + spacing between them
		set_cursor_pos_x(get_content_region_avail()[0] + get_cursor_pos()[0] - btn_width);
		set_cursor_pos_y(get_cursor_pos_y() + 50);
		
		begin_group();
		    var cancel = button("cancel");
		    same_line();
		    var add = button("add sprite");
			
			if (cancel) {
				sprite_delete(latestSprite);
				latestSprite = -1;
			}
			
			if (add) {
				array_push(controller.sprites, new SpriteElement(texState));
				latestSprite = -1;
			}
			
		end_group();
	finish();
}

globalvar shader_outline, u_texel, u_outline, u_width;
shader_outline = shOutline;
u_texel   = shader_get_uniform(shader_outline, "u_texel");
u_outline = shader_get_uniform(shader_outline, "u_outline");
u_width   = shader_get_uniform(shader_outline, "u_width");

function SpriteElement(state) constructor {
	sprite = state.sprite;
	name = spriteMap[$ sprite].name;
	
	frames = state.framesN;
	framesRow = state.framesRow;
	rows = state.rows;
	
	width = state.frameW;
	height = state.frameH;
	
	x = state.frameX;
	y = state.frameY;
	
	origin = {x: state[$ "ox"] ?? 0, y: state[$ "oy"] ?? 0};
	
	color = state[$ "color"] ?? c_white;
	alpha = state[$ "alpha"] ?? 1;
	depth = state[$ "depth"] ?? 0;
	
	h = state.frameSx;
	v = state.frameSy;
	
	image = 0;
	
	static draw = function(_x, _y, _image, scale = 1, outline = 0) {
		var tw = sprite_get_width(sprite);   // or your atlas texture width
		var th = sprite_get_height(sprite);
		
		shader_set(shader_outline);
		shader_set_uniform_f(u_texel,   1/tw, 1/th);
		shader_set_uniform_f(u_outline, 1, 0.5, 0, 1);  // orange outline, full alpha
		shader_set_uniform_f(u_width,   outline);           // pixel thickness
		
		// Your existing draw code goes here unchanged:
		image = _image % frames;
		var col = image mod framesRow;
		var row = min(image div framesRow, rows - 1);
		var tx  = x + col * (width + h);
		var ty  = y + row * (height + v);
		draw_sprite_part_ext(sprite, 0, tx, ty, width, height, origin.x * scale + _x, origin.y * scale + _y, scale, scale, color, alpha);
		
		shader_reset();
	}
}