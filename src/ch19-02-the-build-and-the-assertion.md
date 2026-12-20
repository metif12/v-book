# The Build and the Assertion

The single biggest win is usually the release build:

```bash
v -prod -o bench bench.v
```

A second, smaller knob is the garbage collector, chosen with `-gc`. The
default is Boehm with its standard mode; `v help build-c` lists the variants:

| Mode | What the help says |
|---|---|
| (default) `-gc boehm` | The default garbage collector |
| `-gc boehm_full` / `boehm_full_opt` | Full collection, optionally optimized |
| `-gc boehm_incr` / `boehm_incr_opt` | Incremental/generational, optionally optimized |
| `-gc boehm_leak` | Leak detection mode, for debugging |
| `-gc none` | No garbage collector at all |

Compare the numbers you get, in that order, before touching a line of code:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Keep an assertion

A benchmark that computes the wrong answer quickly is worthless. Every
example that compares two implementations ends with `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
