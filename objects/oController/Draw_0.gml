grid.draw();

for(var i = 0; i < array_length(sprites); i++) {
	var spr = sprites[i];
	spr.depth = i;
	
	spr.draw(0, 0, canvas.image, canvas.scale, (selected.sprite == spr ? 1 : 0));
}
