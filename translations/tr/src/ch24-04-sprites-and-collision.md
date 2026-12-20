# Sprite'lar ve çarpışma

A sprite is an image drawn at a position, and `gg.Image` is loaded once, in
`init_fn`, because the context has to exist before it can upload a texture:

```v no_run
import gg

struct Game {
mut:
	ctx  &gg.Context = unsafe { nil }
	hero gg.Image
}

fn (mut g Game) init() {
	g.hero = g.ctx.create_image('hero.png') or { panic(err) }
}

fn (mut g Game) draw() {
	g.ctx.begin()
	g.ctx.draw_image(100, 100, 64, 64, &g.hero)
	g.ctx.end()
}

fn main() {
	mut game := &Game{}
	game.ctx = gg.new_context(
		window_title: 'Sprites'
		width:        640
		height:       480
		user_data:    game
		init_fn:      game.init
		frame_fn:     game.draw
	)
	game.ctx.run()
}
```

`draw_image` takes the top-left corner and the destination size, so the same
image can be a 16 pixel icon or a 64 pixel hero. Load every texture once and
draw it many times; loading a file per frame is the classic first-game bug.

## Collision

Two rectangles overlap when each one's left edge is before the other's right
edge, on both axes. That is the whole of AABB collision:

```v
struct Rect {
	x f64
	y f64
	w f64
	h f64
}

fn (a Rect) overlaps(b Rect) bool {
	return a.x < b.x + b.w && a.x + a.w > b.x &&
		a.y < b.y + b.h && a.y + a.h > b.y
}

fn main() {
	player := Rect{10, 10, 32, 32}
	coin := Rect{30, 24, 12, 12}
	wall := Rect{100, 0, 20, 200}
	println(player.overlaps(coin))
	println(player.overlaps(wall))
}
```
```output
true
false
```

For circles, compare the distance between the centres with the sum of the
radii - `Vec2.length` from above does the work. Rectangles are cheaper and good
enough for most 2D games.
