///@function texture_inspector
///@param {String} id
///@param {Real}   _sprite
function texture_inspector(_id, _sprite) {
    // Init cache entry
    if (cache[$ _id] == undefined) {
        var sw = sprite_get_width(_sprite);
        var sh = sprite_get_height(_sprite);
        cache[$ _id] = {
            x: sw / 2, y: sh / 2,
            sprite: _sprite, index: 0, zoom: 1,

            camera: camera_create(),
            surface: new Surface(300, 300, 1),
            result:  new Surface(300, 300, 1),
            rescam:  camera_create(),

            resx: 128, resy: 128, reszoom: 1,
            respan: { x: 0, y: 0 }, respanning: false, respos: [0, 0],
            panning: false, pan: { x: 0, y: 0 },
			ressize: 300,
			
            framesN: 1, framesRow: 1, rows: 1,
            frameW: sw, frameH: sh,
            frameX: 0,  frameY: 0,
            frameSx: 0, frameSy: 0, speed: 1,
        };
    }

    texState = cache[$ _id];
    var state = texState;
    state.sprite = _sprite;

    var flags = EImGui_WindowFlags.NoScrollbar | EImGui_WindowFlags.NoScrollWithMouse;
    var pos = get_cursor_screen_pos();
    var mp  = mouse_get_pos();

    // ── UI layout ────────────────────────────────────────────────────────────
    begin_group();
        begin_child(_id, 300, 300, true, flags);
            if (state.surface.exists(true)) surface(state.surface.index);
        end_child();
        same_line();

        begin_group();
            push_item_width(200);
            var lw = 110;
            state.framesN   = int_input("frames",        "framesN",  state.framesN,   lw, 1, 10);
            state.framesRow = int_input("frames per row", "framesPR", state.framesRow, lw, 1, 10,
                function(n) { texState.framesRow = n; _auto_frames(texState); });
            state.rows      = int_input("rows",          "rows",     state.rows,      lw);
            state.frameW    = int_input("frame width",   "frameW",   state.frameW,    lw, 1, 10,
                function() { state.result.resize(state.frameW, state.frameH); });
            state.frameH    = int_input("frame height",  "frameH",   state.frameH,    lw, 1, 10,
                function() { state.result.resize(state.frameW, state.frameH); });
            state.frameX    = int_input("frame x",  "frameX",  state.frameX,  lw);
            state.frameY    = int_input("frame y",  "frameY",  state.frameY,  lw);
            state.frameSx   = int_input("h margin", "frameSx", state.frameSx, lw);
            state.frameSy   = int_input("v margin", "frameSy", state.frameSy, lw);
            pop_item_width();

            begin_group();
                begin_child("spriteResult", state.ressize, state.ressize, true, flags);
                    state.respos = get_cursor_screen_pos();
                    if (state.result.exists(true)) surface(state.result.index, state.ressize, state.ressize);
                end_child();
                push_item_width(state.ressize);
                    state.index = slider_int("image", state.index, 0, state.framesN - 1)[1];
                pop_item_width();
            end_group();
        end_group();
    end_group();

    // ── Cameras ──────────────────────────────────────────────────────────────
    camera_set_view_pos(state.camera,  state.x    - 150 * state.zoom,    state.y    - 150 * state.zoom);
    camera_set_view_size(state.camera, 300 * state.zoom,                  300 * state.zoom);
    camera_set_view_pos(state.rescam,  state.resx - 100 * state.reszoom,  state.resy - 100 * state.reszoom);
    camera_set_view_size(state.rescam, state.ressize * state.reszoom,               state.ressize * state.reszoom);

    // ── Result surface (single frame preview) ────────────────────────────────
    if (state.result.target()) {
        camera_apply(state.rescam);
        draw_clear_alpha(c_black, 0);

        var col = state.index mod state.framesRow;
        var row = min(state.index div state.framesRow, state.rows - 1);
        var tx  = state.frameX + col * (state.frameW + state.frameSx);
        var ty  = state.frameY + row * (state.frameH + state.frameSy);

        draw_sprite_part_ext(state.sprite, 0, tx, ty, state.frameW, state.frameH,
            0, 0, 1, 1, c_white, 1);
		
		var w = state.frameW; var h = state.frameH;
		draw_line(0, 0, w, 0); draw_line(w, 0, w, h);
        draw_line(0, h, w, h); draw_line(0, 0, 0, h);

	    if (point_in_rectangle(mp[0], mp[1], state.respos[0], state.respos[1], state.respos[0] + state.ressize, state.respos[1] + state.ressize)) {
		    state.reszoom = clamp(state.reszoom + (mouse_wheel_down() - mouse_wheel_up()) * 0.1, 0.1, 10);
		}

        _handle_pan(mp, state.respos, state.ressize, state.ressize, state.respanning, state.respan,
            function(dx, dy) { texState.resx -= dx * texState.reszoom; texState.resy -= dy * texState.reszoom; },
            function(v)      { texState.respanning = v; });

        state.result.reset();
    }

    // ── Main surface (full sprite + frame rects) ─────────────────────────────
    if (state.surface.target()) {
        camera_apply(state.camera);
        draw_clear_alpha(c_black, 0);
        draw_sprite(_sprite, 0, 0, 0);

        var w = sprite_get_width(_sprite), h = sprite_get_height(_sprite);
        draw_line(0, 0, w, 0); draw_line(w, 0, w, h);
        draw_line(0, h, w, h); draw_line(0, 0, 0, h);

        for (var i = 0; i < state.framesN; i++) {
            var col = i mod state.framesRow;
            var row = min(i div state.framesRow, state.rows - 1);
            var tx  = state.frameX + col * (state.frameW + state.frameSx);
            var ty  = state.frameY + row * (state.frameH + state.frameSy);
            draw_rectangle(tx, ty, tx + state.frameW, ty + state.frameH, true);
        }

        state.surface.reset();
    }

    // ── Main viewport zoom/pan ───────────────────────────────────────────────
    if (point_in_rectangle(mp[0], mp[1], pos[0], pos[1], pos[0] + 300, pos[1] + 300)) {
        state.zoom = clamp(state.zoom + (mouse_wheel_down() - mouse_wheel_up()) * 0.1, 0.1, 10);

        if (mouse_check_button_pressed(mb_middle)) {
            state.panning = true;
            state.pan.x = mp[0]; state.pan.y = mp[1];
        }
    }

    if (state.panning) {
        state.x -= (mp[0] - state.pan.x) * state.zoom;
        state.y -= (mp[1] - state.pan.y) * state.zoom;
        state.pan.x = mp[0]; state.pan.y = mp[1];
        if (mouse_check_button_released(mb_middle)) state.panning = false;
    }
}


/// Shared pan helper — called inside a surface.target() block
function _handle_pan(_mp, _bounds, _bw, _bh, _active, _origin, _on_move, _on_toggle) {
    if (_active) {
        _on_move(_mp[0] - _origin.x, _mp[1] - _origin.y);
        _origin.x = _mp[0]; _origin.y = _mp[1];
        if (mouse_check_button_released(mb_middle)) _on_toggle(false);
    }
    if (point_in_rectangle(_mp[0], _mp[1], _bounds[0], _bounds[1],
            _bounds[0] + _bw, _bounds[1] + _bh)
        and mouse_check_button_pressed(mb_middle)) {
        _on_toggle(true);
        _origin.x = _mp[0]; _origin.y = _mp[1];
    }
}


function _auto_frames(_state) {
    var spr_w = sprite_get_width(_state.sprite);
    var spr_h = sprite_get_height(_state.sprite);
    _state.rows   = ceil(_state.framesN / _state.framesRow);
    _state.frameW = floor((spr_w - _state.frameX - _state.frameSx * (_state.framesRow - 1)) / _state.framesRow);
    _state.frameH = floor((spr_h - _state.frameY - _state.frameSy * (_state.rows     - 1)) / _state.rows);
}

function mouse_get_pos() {
    return [device_mouse_x_to_gui(0), device_mouse_y_to_gui(0)];
}