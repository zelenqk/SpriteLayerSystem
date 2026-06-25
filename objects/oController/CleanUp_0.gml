if (session == "-1" and array_length(sprites) > 0) save_session();	

write_config();

grid.cleanup();
camera.cleanup();
interface.destroy();

surface_purge();

for(var i = 0; i < array_length(sprites); i++) {
	var sprite = sprites[i];
	sprite_delete(sprite.sprite);
}