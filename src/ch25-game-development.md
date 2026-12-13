# Chapter 25: Games and Graphics

A game is a loop, not a library. Every frame does the same three things: read
the input, update the world, draw it. V gives you the language for that loop,
`gg` (a thin wrapper over `sokol`) for the window and the drawing, and nothing
else you have to install: the same program builds for Windows, macOS, Linux and
the web.

This chapter builds the loop from the pieces up: the timing that keeps a game
the same speed on every machine, the vector math that moves things, a window,
input, sprites, collision, and a small entity system. The examples that open a
window need a display, so they are shown but not run; the rest run anywhere.

## The loop

One frame is: poll input, update, draw. The update should not depend on how
fast the machine draws, because a slow laptop would then run the game in slow
motion. The usual answer is a fixed timestep: update the world in steps of a
fixed size, as many as the elapsed time allows, and draw once.

```v
fn main() {
	tick := 1.0 / 60
	frames := [0.016, 0.033, 0.008, 0.050, 0.016]
	mut accumulator := 0.0
	mut updates := 0
	for dt in frames {
		accumulator += dt
		for accumulator >= tick {
			accumulator -= tick
			updates++
		}
	}
	println('updates: ${updates}')
	println('left over: ${accumulator:.3f}s')
}
```
```output
updates: 7
left over: 0.006s
```

Five frames of irregular length produce a whole number of updates, and the
fraction that did not fill one is carried into the next frame. A 50 ms frame
gives three updates at once: the world catches up, the picture does not skip.

## Movement at any speed

When you move something by a speed, multiply the speed by the frame time. The
result is pixels per second, whatever the frame rate:

```v
fn main() {
	for fps in [30, 60, 144] {
		dt := 1.0 / fps
		println('${fps:3} fps: ${220.0 * dt:6.2f} px this frame')
	}
}
```
```output
30 fps:   7.33 px this frame
 60 fps:   3.67 px this frame
144 fps:   1.53 px this frame
```

A fast machine takes smaller steps, a slow one larger steps, and the square
crosses the screen in the same time on both. Clamp very long frames - a tab
that was asleep can report a `dt` of several seconds - so that nothing jumps
across the world when the reader comes back.

## Vectors

A position, a velocity and a distance are all the same pair of numbers. Give
them operators and the physics reads like the math:

```v
import math

struct Vec2 {
	x f64
	y f64
}

fn (a Vec2) + (b Vec2) Vec2 {
	return Vec2{a.x + b.x, a.y + b.y}
}

fn (v Vec2) scaled(k f64) Vec2 {
	return Vec2{v.x * k, v.y * k}
}

fn (v Vec2) length() f64 {
	return math.sqrt(v.x * v.x + v.y * v.y)
}

fn (v Vec2) normalized() Vec2 {
	l := v.length()
	if l == 0 {
		return Vec2{}
	}
	return Vec2{v.x / l, v.y / l}
}

// str is what println prints for a struct: V looks for this method first.
fn (v Vec2) str() string {
	return '(${v.x}, ${v.y})'
}

fn main() {
	pos := Vec2{10, 20}
	velocity := Vec2{3, 4}
	println(pos + velocity.scaled(2.0))
	println(velocity.length())
	println(velocity.normalized())
}
```
```output
(16.0, 28.0)
5.0
(0.6, 0.8)
```

`normalized` is the direction without the length: multiply it by a speed to
move at that speed in that direction, whatever the original vector measured.

## A window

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

## Sprites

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

## A small world

A game has many things that share a few components. Keep them in one array and
run a system over it: the update is a loop over entities, and adding a new kind
of thing means adding data, not a new branch.

```v
struct Vec2 {
	x f32
	y f32
}

struct Entity {
	id int
mut:
	pos Vec2
	vel Vec2
}

fn main() {
	mut world := [
		Entity{id: 1, pos: Vec2{0, 0}, vel: Vec2{2, 0}},
		Entity{id: 2, pos: Vec2{10, 5}, vel: Vec2{0, 1}},
	]
	for _ in 0 .. 3 {
		for i in 0 .. world.len {
			world[i].pos = Vec2{world[i].pos.x + world[i].vel.x, world[i].pos.y + world[i].vel.y}
		}
	}
	for e in world {
		println('${e.id}: ${e.pos.x}, ${e.pos.y}')
	}
}
```
```output
1: 6.0, 0.0
2: 10.0, 8.0
```

Real engines split the components into separate arrays and let each system walk
only the entities that have what it needs. The shape is the same: data first,
then a loop that updates it.

## Shipping

A finished game is one binary and its assets:

```sh
v -prod -o game.exe game.v
```

`-prod` turns on the optimizations and the bounds-check trade-offs the compiler
offers, and the result is a native executable of a few megabytes. Assets next to
the binary are read at run time, so ship them in the same folder. Cross
compiling works like any other V program - `v -os windows -o game.exe game.v` -
which is covered in [Cross-Compilation and Deployment](ch21-cross-compilation-and-deployment.md).

The loop does not care whether the game is a platformer or a data visualizer:
fixed updates, frame-independent movement, a world of entities, a draw pass.
Start with the shapes above, add one thing per evening, and keep the update
separate from the drawing - that separation is what makes a game testable.
