function sprite_list(){
    var width = 300;
    var height = 400;
    var padding = 10;
    set_next_window_pos(display_get_gui_width() - padding - width, headerSize[1] + padding)
    set_next_window_size(width, height);
    
    var flags = EImGui_WindowFlags.NoMove | EImGui_WindowFlags.NoCollapse | EImGui_WindowFlags.NoResize
    start("SpriteList", undefined, flags);
        var i = 0;
        repeat (array_length(controller.sprites)) {
            var spr = controller.sprites[i];
            
            var pos = get_cursor_pos();
            button("###" + string(spr.sprite), -1, 64);
            
            // Start dragging this item
            if (is_item_active() && !is_item_hovered()) {
                var drag_delta = get_mouse_drag_delta(0, 0);
                var dir = sign(drag_delta[1]);
                var swap_i = i + dir;
                
                if (dir != 0 && swap_i >= 0 && swap_i < array_length(controller.sprites)) {
                    // Swap sprites in the array
                    var tmp = controller.sprites[i];
					tmp.depth = swap_i;
					controller.sprites[swap_i].depth = i;
                    controller.sprites[i] = controller.sprites[swap_i];
                    controller.sprites[swap_i] = tmp;
					
                    reset_mouse_drag_delta(0);
                }
            }
            
            // Click to select
            if (is_item_clicked()) {
                controller.selected.sprite = spr;   
            }
            
            set_cursor_pos(pos[0], pos[1]);
            
            var w = spr.width / sprite_get_width(spr.sprite);
            var h = spr.height / sprite_get_height(spr.sprite);
            
            image(sprite_get_texture(spr.sprite, 0), 64, 64, 0, 0, w, h);
            
            same_line();
            text(spr.name);
            
            i++;
        }
    finish();
}