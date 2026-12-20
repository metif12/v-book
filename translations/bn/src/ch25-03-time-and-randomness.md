# Time and Randomness

Two questions run through most programs: *when* did something happen, and *which* one of several things should happen next. V answers them with `time` and `rand`, and keeps the unpredictable-but-seedable apart from the cryptographically secure.

## The basics

### Reading the clock

`time.now()` returns a `Time` with calendar fields and a nanosecond part:

```v
import time

fn main() {
	now := time.now()
	println(now.format())
	println(now.format_ss())
	println(now.year)
	println(now.unix())
}
```

`format()` writes `YYYY-MM-DD HH:mm`, `format_ss()` adds seconds, and `format_ss_milli()`, `format_ss_micro()` and `format_ss_nano()` add fractions. `unix()` is seconds since 1970; `unix_milli()` and `unix_nano()` go finer.

### Building a time by hand

Every field can be set, which is how tests and examples get a fixed instant:

```v
import time

fn main() {
	t := time.Time{
		year:   1980
		month:  7
		day:    11
		hour:    21
		minute:  23
		second:  42
	}
	assert t.format() == '1980-07-11 21:23'
	assert t.format_ss() == '1980-07-11 21:23:42'
	assert t.is_zero() == false
	assert time.Time{}.is_zero()
}
```

Time values compare with the usual operators, so `t1 < t2` asks which came first.

### Parsing and formatting

`time.parse` reads the common layouts, and `parse_format` reads a layout you name:

```v
import time

fn main() {
	t := time.parse('2018-01-27 12:48:34') or {
		panic('cannot parse: ${err}')
	}
	println(t.year)
	println(t.month)

	d := time.parse_format('15/07/2024', 'DD/MM/YYYY')!
	assert d.year == 2024
	assert d.month == 7
	assert d.day == 15
}
```
```output
2018
1
```

`parse_iso8601`, `parse_rfc2822` and `parse_rfc3339` read the standard exchange formats. `custom_format` goes the other way with your own layout:

```v
import time

fn main() {
	t := time.Time{ year: 2024 month: 3 day: 9 }
	println(t.custom_format('DD.MM.YYYY'))
	assert t.custom_format('YYYY') == '2024'
}
```
```output
09.03.2024
```

### Durations

A `Duration` is a count of nanoseconds with named units:

```v
import time

fn main() {
	d := time.Duration(time.hour + 30 * time.minute)
	assert d.minutes() == 90
	assert d.seconds() == 5400
	println(d.str())

	parsed := time.parse_duration('1h30m')!
	assert parsed == 90 * time.minute
	assert time.parse_duration('250ms')! == 250 * time.millisecond
}
```
```output
1:30:00
```

The units are `nanosecond`, `microsecond`, `millisecond`, `second`, `minute`, `hour`. Adding a duration to a time value moves it: `t.add(2 * time.hour)`, `t.add_days(1)`, `t.add_seconds(30)`.

### Sleeping and measuring

`time.sleep(d)` pauses. A stopwatch measures without being confused by the wall clock changing:

```v
import time

fn main() {
	sw := time.new_stopwatch()
	time.sleep(20 * time.millisecond)
	elapsed := sw.elapsed()
	assert elapsed.milliseconds() >= 10
	println('slept ${elapsed.milliseconds()} ms')
}
```

### Random numbers

`rand` provides pseudorandom numbers: fast, repeatable from a seed, and not for secrets.

```v
import rand

fn main() {
	die := rand.intn(6)! + 1
	println('rolled ${die}')
	println(rand.int())
	println(rand.f32())
	println(rand.f64())
	small := rand.int_in_range(10, 20)!
	assert small >= 10 && small < 20
}
```

`intn(max)` is in `[0, max)`, `int_in_range(min, max)` is in `[min, max)`, and `u32n`, `i64n`, `f32n`, `f64n` are the same shapes for other types.

A seed makes a run reproducible - the same sequence every time - which is what tests and simulations want:

```v
import rand

fn main() {
	rand.seed([u32(1234), u32(5678)])
	first := rand.int()
	rand.seed([u32(1234), u32(5678)])
	second := rand.int()
	assert first == second
	println('the same seed gives the same number')
}
```
```output
the same seed gives the same number
```

Shuffling and picking work on arrays:

```v
import rand

fn main() {
	rand.seed([u32(42), u32(42)])
	mut deck := [1, 2, 3, 4, 5]
	rand.shuffle(mut deck)!
	assert deck.len == 5
	// Same seed, same shuffle.
	rand.seed([u32(42), u32(42)])
	mut again := [1, 2, 3, 4, 5]
	rand.shuffle(mut again)!
	assert deck == again
}
```

For tokens, passwords or keys, use `crypto.rand`, covered in the next chapter.

## Going deeper

- The default generator is not thread safe. In concurrent code, give each thread its own generator with `rand.new_default(...)` or a specific PRNG from `rand.pcg32`.
- `time.ticks()` and `time.clock()` are monotonic readings for measuring elapsed time; `time.now()` is the wall clock, which can jump when the system adjusts it.
- Timers join concurrency: `time.new_timer(d)` sends once on its channel `c` after `d`, with `reset` and `stop`; `time.new_ticker(d)` sends every `d` while you keep receiving.
- Time zones come from `time.load_location('Asia/Tehran')` and `t.in(location)`; the system zone data is used, or the bundled data with `import time.tzdata as _`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Measuring with `now()` differences | Negative or huge values when the clock jumps | A stopwatch or `time.clock()` |
| Assuming `rand` is secure | Tokens are predictable from a seed | `crypto.rand` |
| Sharing the global generator across threads | Data race | One generator per thread |
| Comparing formatted strings | Locale and padding differ | Compare `Time` or `unix()` values |
| Forgetting `or` on `parse` | The program panics | Handle the error, or `!` where a panic is right |

## Reference

| Item | Meaning |
|---|---|
| `time.now()` | The current time |
| `Time.format()` / `format_ss()` | `YYYY-MM-DD HH:mm[:ss]` |
| `Time.unix()` | Seconds since 1970 |
| `time.parse(s)` / `parse_format(s, layout)` | Text to `Time` |
| `Time.custom_format(layout)` | `Time` to text |
| `time.parse_duration(s)` | `'1h30m'` to a `Duration` |
| `Time.add(d)` / `add_days(n)` | Move a time |
| `time.sleep(d)` | Pause |
| `time.new_stopwatch()` | Measure elapsed time |
| `rand.intn(n)!` | `[0, n)` |
| `rand.int_in_range(a, b)!` | `[a, b)` |
| `rand.seed([u32(1), u32(2)])` | Make a run reproducible |
| `rand.shuffle(mut a)!` | Shuffle in place |

## Exercises

1. Print the day of the week of your birthday with `time.Time{...}.weekday_str()`.
2. Write a function that formats a `Duration` as `1h 05m 09s`.
3. Roll two dice a thousand times with a seeded generator, count each total, and print the histogram.
4. Time two versions of a loop (one with `+=` on a string, one with `strings.Builder`) using a stopwatch.

## Next

[Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
