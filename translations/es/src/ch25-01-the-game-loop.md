# El bucle del juego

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
