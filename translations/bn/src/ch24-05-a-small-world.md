# ছোট্ট একটি দুনিয়া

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
which is covered in [Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md).

The loop does not care whether the game is a platformer or a data visualizer:
fixed updates, frame-independent movement, a world of entities, a draw pass.
Start with the shapes above, add one thing per evening, and keep the update
separate from the drawing - that separation is what makes a game testable.
