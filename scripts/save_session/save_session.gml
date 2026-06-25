enum FILE_ATLAS { SPRITE_AMOUNT, SPRITE };

function save_session(name = string(date_current_datetime()) + ".spl"){
	var buffer = buffer_create(0, buffer_grow, 1);
	
	buffer_write(buffer, buffer_u16, array_length(sprites));
	buffer_write(buffer, buffer_s32, canvas.offset.x);
	buffer_write(buffer, buffer_s32, canvas.offset.y);
	
	var surface = new Surface(0, 0, 1); 
	
	for(var i = 0; i < array_length(sprites); i++) {
		var sprite = sprites[i];
		
		var width = sprite_get_width(sprite.sprite);
		var height = sprite_get_height(sprite.sprite);
		
		buffer_write(buffer, buffer_string, sprite.name);
		buffer_write(buffer, buffer_s32, width);
		buffer_write(buffer, buffer_s32, height);
		
		buffer_write(buffer, buffer_s32, sprite.depth);
		
		buffer_write(buffer, buffer_s32, sprite.frames);
		buffer_write(buffer, buffer_s32, sprite.framesRow);
		buffer_write(buffer, buffer_s32, sprite.rows);
		
		buffer_write(buffer, buffer_s32, sprite.width);
		buffer_write(buffer, buffer_s32, sprite.height);
		
		buffer_write(buffer, buffer_s32, sprite.h);
		buffer_write(buffer, buffer_s32, sprite.v);
		
		buffer_write(buffer, buffer_s32, sprite.x);
		buffer_write(buffer, buffer_s32, sprite.y);
		
		buffer_write(buffer, buffer_s32, sprite.origin.x);
		buffer_write(buffer, buffer_s32, sprite.origin.y);
		
		buffer_write(buffer, buffer_u64, sprite.color);
		buffer_write(buffer, buffer_u8, sprite.alpha * 255);
	
		surface.resize(width, height);
		surface.target() {
			draw_sprite(sprite.sprite, 0, 0, 0);
			surface.reset();
		}
		
		var offset = buffer_tell(buffer);
		buffer_get_surface(buffer, surface.index, offset);
		buffer_seek(buffer, buffer_seek_start, offset + (width * height * 4));
	}

	surface.cleanup();
	
	buffer_save(buffer, name);
	buffer_delete(buffer);
	
	session = name;
}

function load_session(path) {
	if (!file_exists(path)) {
		session = "-1";
		return false;
	}
	
	var buffer = buffer_load(path);	
	
	var length = buffer_read(buffer, buffer_u16);
	canvas.offset.x = buffer_read(buffer, buffer_s32);
	canvas.offset.y = buffer_read(buffer, buffer_s32);
	
	var surface = new Surface(0, 0, 1);
	
	for(var i = 0; i < array_length(sprites); i++) {
		sprite_delete(sprites[i].sprite);
	}
	
	sprites = [];
	
	repeat(length) {
		var state = {}																	
																	
		var name = buffer_read(buffer, buffer_string);			
		var width = buffer_read(buffer, buffer_s32);									
		var height = buffer_read(buffer, buffer_s32);									
		
		surface.resize(width, height);
		
		state.depth = buffer_read(buffer, buffer_s32);
		state.framesN = buffer_read(buffer, buffer_s32);
		state.framesRow = buffer_read(buffer, buffer_s32);
		state.rows = buffer_read(buffer, buffer_s32);
		
		state.frameW = buffer_read(buffer, buffer_s32);
		state.frameH = buffer_read(buffer, buffer_s32);
		
		state.frameSx = buffer_read(buffer, buffer_s32);
		state.frameSy = buffer_read(buffer, buffer_s32);
		
		state.frameX = buffer_read(buffer, buffer_s32);
		state.frameY = buffer_read(buffer, buffer_s32);
		
		state.ox = buffer_read(buffer, buffer_s32);
		state.oy = buffer_read(buffer, buffer_s32);
		
		state.color = buffer_read(buffer, buffer_u64);
		state.alpha = buffer_read(buffer, buffer_u8) / 255;
		
		var offset = buffer_tell(buffer);
		buffer_set_surface(buffer, surface.index, offset);
		buffer_seek(buffer, buffer_seek_start, offset + width * height * 4);
		state.sprite = sprite_create_from_surface(surface.index, 0, 0, width, height, false, false, 0, 0);
		
		spriteMap[$ state.sprite] = {
			path: path,
			name: name,
		}
		
		array_push(sprites, new SpriteElement(state));					
	}
	
	buffer_delete(buffer);
	surface.cleanup();
	session = path;
	return true;
}
