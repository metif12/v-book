# Performance and Benchmarking

Optimise what you have measured, and stop when the measurement says you can
stop. This chapter shows how to measure a V program, what the numbers usually
point at, and which changes are almost always worth making.

Two rules run through it. First, a faster program must still compute the same
answer - every benchmark here keeps its assertion. Second, a number from one
run is noise: timings vary with the machine, the build and the weather, so the
book never promises you a specific speed-up, only a way to find your own.

## The basics

### A micro-benchmark

A stopwatch, a loop, and enough iterations that the timer's noise disappears:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` starts a clock, and `sw.elapsed()` returns a
`time.Duration` with `nanoseconds()`, `microseconds()` and `milliseconds()`
accessors. The block is `v no_run` because its output is timing data - run it
yourself, several times.

Run it several times and take the best number rather than the average: noise
only ever adds time, so the minimum is the closest to the truth.

### The build matters more than the code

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

### Keep an assertion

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

## Going deeper

### Where the time usually goes

Four things account for most slow paths in a V program:

1. **Allocation in a loop.** Every `s += 'x'`, every array literal inside a
   loop, and the string interpolations the compiler flags allocate.
2. **A copy passed by mistake.** A large struct passed without `&` is copied
   on every call.
3. **A search that is linear but could be a lookup.** A map key is a hash
   lookup; a slice scan is `O(n)`.
4. **A collection rebuilt on every use.** Sorting the same slice twice,
   re-parsing the same file.

### Strings: `+=` versus `strings.Builder`

`slow += part` can allocate a new buffer and copy the old contents on every
iteration. `strings.Builder` grows a single buffer instead:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` takes a starting capacity, `write_string` appends,
and `str()` returns the finished string. The same shape applies to arrays.

### Slices and capacity

An array grows by reallocating and copying when it runs out of capacity.
Reserving up front turns many small reallocations into one:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` is how many elements are stored; `cap` is how many fit before the buffer
must grow. `[]T{cap: n}` reserves without changing `len`. Use it when the final
size is known - building a list of 10 000 records should reserve 10 000.

### References instead of copies

A struct of a few dozen bytes is cheap to copy; a struct holding an array, a
map, or a long string is not. Passing a reference keeps the call cheap without
giving up immutability:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` is read-only: the callee cannot change the caller's value, so the
copy disappears without the mutability risk. A `mut` receiver is the other
half - it is also passed by reference, which is why `add` does not copy the
slice on each call.

### Algorithm first

A map lookup replaces a linear scan when the collection is large:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

The map version pays to build the map once and then answers in constant time;
the linear version pays per query. For one lookup the scan wins, for many
lookups the map does - which is exactly the kind of decision a measurement,
not a hunch, should settle.

### Let the compiler help

`-warn-about-allocs` warns about the allocations the source does not show:
array initialization, string interpolation, string concatenation, casts to
interfaces, and locals moved to the heap because their address escapes:

```bash
v -warn-about-allocs main.v
```

Read the list once before a release; each warning names a line and a kind
(`allocation (array initialization)`, `allocation (string interpolation)`),
and many of them are harmless. The point is to see the ones inside loops.

`-profile file.txt` writes a per-function profile after the program runs. Each
line has the call count, the total time, the average per call and the function
name, sorted by name:

```bash
v -profile profile.txt main.v
```

Read it by total time, not by average: the function that consumed the most
time overall is the one worth work. The profiler is not thread-safe, so treat
profiles of concurrent programs with suspicion. `-profile -` writes to stdout,
and `-profile-fns a,b` limits the report to selected functions and their
callees.

### Attributes that help - carefully

Two attributes are worth knowing:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` asks the compiler to inline a small function.
`@[direct_array_access]` turns off bounds checking inside that function, which
is why it should only contain code that provably stays in range. The compiler's
`-no-bounds-checking` flag does the same globally, and the help text notes the
performance impact of bounds checking is usually below 3% - so this is a last
resort after profiling, not a first move.

### Benchmarking honestly

- Warm up, then measure: the first iterations pay for caches and lazy setup.
- Fix the input; a benchmark that changes its data between runs measures the data.
- Time the work, not the setup: start the stopwatch after building the input.
- Compare the same build mode and the same machine.
- Keep the assertion in the timed program.
- If a change does not show up outside the noise, it did not happen.

### Profile-guided optimisation

`-profile` shows where the time goes; PGO lets the C compiler optimise for the paths your program really takes. It needs Clang and a representative workload:

```bash
v -cc clang -prod -cflags -fprofile-generate -o pgo_gen .
./pgo_gen                       # run the workload, once or many times
llvm-profdata merge -o default.profdata *.profraw
v -cc clang -prod -cflags "-fprofile-use=$PWD/default.profdata" -o app .
```

The instrumented build writes `.profraw` files; merged into `default.profdata`, they tell Clang which branches are hot. Compare the result against the plain `-prod` build on the same input: the gain depends on how representative the training run was.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Timing a debug build | The numbers describe the wrong binary | Compare `-prod` builds |
| One run, one number | Noise decides the "winner" | Run several times, take the best |
| Including setup in the timed region | Parsing dwarfs the code under test | Start the stopwatch after setup |
| Benchmark without an assertion | Fast, wrong answers | `assert` the result |
| `arr.len` used as capacity | Reallocations you did not expect | Reserve with `[]T{cap: n}` |
| Optimizing before profiling | Time spent on cold code | `-profile`, then work the top |
| `-prod` with TinyCC | `tcc is not allowed with -prod` | Use gcc or clang |
| `@[direct_array_access]` on unsafe code | Out-of-bounds access is no longer caught | Verify the indices yourself |

## Reference

| Item | Meaning |
|---|---|
| `time.new_stopwatch()` | Start a timer |
| `sw.elapsed()` | A `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Duration accessors |
| `strings.new_builder(cap)` | Growable string buffer |
| `b.write_string(s)` / `b.str()` | Append / finish |
| `[]T{cap: n}` | Array with reserved capacity |
| `-prod` | Release build |
| `-gc none` | No garbage collector |
| `-profile file.txt` | Per-function profile |
| `-profile-fns a,b` | Limit profiling to functions |
| `-warn-about-allocs` | Warn where the code allocates |
| `-no-bounds-checking` | Disable bounds checks globally |
| `@[inline]` | Suggest inlining |
| `@[direct_array_access]` | No bounds checks in that function |

## Exercises

1. Benchmark a linear slice search, then the same job with a map, and
   compare - at what input size does the map win?
2. Rewrite a `s += part` loop with `strings.Builder` and confirm the result is
   identical with an `assert`.
3. Run `v -profile out.txt` over a program of yours and name the three
   functions with the highest total time.
