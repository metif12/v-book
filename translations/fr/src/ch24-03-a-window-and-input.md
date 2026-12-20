# Une fenêtre et les entrées

`gg.start` takes a config, opens a window and calls your functions. `frame_fn`
runs once per frame, between `ctx.begin()` and `ctx.end()`, which bracket every
draw call:

```v no_run
import gg

fn main() {
	gg.start(
		window_title: 'Hello, game'
		width:        640
		height:       480
		bg_color:     gg.Color{18, 22, 34, 255}
		frame_fn:     fn (ctx &gg.Context) {
			ctx.begin()
			ctx.draw_text(24, 48, 'frame ${ctx.frame}', size: 24, color: gg.white)
			ctx.draw_circle_filled(320, 240, 40, gg.Color{255, 200, 60, 255})
			ctx.end()
		}
	)
}
```

`ctx.frame` counts the frames since the window opened, which is also a rough
clock: at 60 frames per second, frame 600 is about ten seconds in. Use it for
animation, not for physics - the frame time is what physics needs.

## Input

The context keeps the keys that are held down right now in `pressed_keys`, a
map from key code to bool. Read it in `update_fn`, where the frame time is
handed to you:

```v no_run
import gg

struct Player {
mut:
	x f32 = 320
	y f32 = 240
}

fn main() {
	mut player := &Player{}
	gg.start(
		window_title: 'Move me'
		width:        640
		height:       480
		update_fn:    fn [mut player] (dt f32, ctx &gg.Context) {
			speed := 220.0 * dt
			if ctx.pressed_keys[gg.KeyCode.right] { player.x += speed }
			if ctx.pressed_keys[gg.KeyCode.left] { player.x -= speed }
			if ctx.pressed_keys[gg.KeyCode.up] { player.y -= speed }
			if ctx.pressed_keys[gg.KeyCode.down] { player.y += speed }
		}
		frame_fn:     fn [mut player] (ctx &gg.Context) {
			ctx.begin()
			ctx.draw_rect_filled(player.x, player.y, 32, 32, gg.white)
			ctx.end()
		}
	)
}
```

Held keys are for movement. For a jump or a shot you want the edge - the frame
the key went down - which `event_fn` or `keydown_fn` gives you; the held map
would fire every frame while the button stays down.
