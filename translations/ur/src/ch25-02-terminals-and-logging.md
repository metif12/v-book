# Terminals and Logging

A command-line program has two audiences: the person watching the terminal, and the record that outlives the session. V ships `term` for the first and `log` for the second, and both are small enough to learn in one sitting.

## The basics

### Colors and styles

The color functions do not print anything. Each one returns its string wrapped in ANSI escape codes, so you compose them and print the result:

```v
import term

fn main() {
	println(term.green('ok'))
	println(term.red('failed'))
	println(term.bold('important'))
	println(term.yellow('careful') + ' and ' + term.underline('this'))
}
```

Styles nest: the inner call closes its own codes before the outer one continues.

```v
import term

fn main() {
	println(term.bg_blue(term.white(' white on blue ')))
	println(term.bold(term.cyan('bold cyan')))
}
```

The named colors are `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan` and `white`, each with a `bright_` variant and a `bg_` background form. Any other color comes from `rgb` or `hex`:

```v
import term

fn main() {
	println(term.rgb(255, 128, 0, 'orange'))
	println(term.hex(0x2288cc, 'ocean blue'))
}
```

Three helpers build the messages an installer or a linter prints: `ok_message`, `fail_message` and `warn_message`.

```v
import term

fn main() {
	println(term.ok_message('installed'))
	println(term.warn_message('already exists'))
	println(term.fail_message('permission denied'))
}
```

### Measuring styled text

Escape codes take no space on screen, but they do count as characters in the string. `printable_len` measures what the reader actually sees, which is what column alignment needs:

```v
import term

fn main() {
	colored := term.red('hello')
	assert colored.len > 5
	assert term.printable_len(colored) == 5
	assert term.printable_len(term.bold(term.underline('wide'))) == 4
	println('visible width: ${term.printable_len(term.green('done'))}')
}
```

### Moving the cursor

The cursor functions write their escape codes to stdout directly, so they are statements rather than values:

```v
import term

fn main() {
	term.hide_cursor()
	println('hidden')
	term.show_cursor()
	term.cursor_up(1)
	term.cursor_forward(4)
	println(term.bold('moved'))
}
```

`term.clear()` wipes the screen and `term.set_cursor_position(x: 3, y: 1)` places the cursor at a cell. A full-screen program should call `term.show_cursor_on_exit()` once, so the cursor comes back even if the program exits early. `get_terminal_size()` returns the columns and rows:

```v
import term

fn main() {
	cols, rows := term.get_terminal_size()
	println('terminal: ${cols} columns, ${rows} rows')
}
```

Whether the output is a terminal at all matters more than the size: a program whose output is piped to a file should not write escape codes. `term.can_show_color_on_stdout()` answers that, honoring `NO_COLOR` and `VCOLORS`:

```v
import term

fn main() {
	if term.can_show_color_on_stdout() {
		println(term.green('color is welcome here'))
	} else {
		println('plain text')
	}
}
```

## Logging with `log`

A log line carries a timestamp, a level and the message, and goes to stderr by default, so it never mixes with the program's real output on stdout.

```v
import log

fn main() {
	log.debug('hidden: the default level is info')
	log.info('starting')
	log.warn('disk nearly full')
	log.set_level(.debug)
	log.debug('now visible')
	log.set_level(.warn)
	log.info('hidden again')
}
```

The levels, from most to least severe, are `fatal`, `error`, `warn`, `info` and `debug`, plus `disabled` to turn logging off. A message is printed when its level is at or below the configured one.

### A logger of your own

The package functions use one shared logger. A program that wants its own controls the instance:

```v
import log

fn main() {
	mut l := log.Log{}
	l.set_level(.info)
	l.info('to stderr')
	l.warn('a warning')
}
```

Writing to a file instead is one call. The file is created and appended to:

```v
import log
import os

fn main() {
	path := os.join_path(os.temp_dir(), 'vbook_log_demo.log')
	mut l := log.Log{}
	l.set_level(.info)
	l.set_full_logpath(path)
	l.info('saved to a file')
	l.flush()
	l.close()
	text := os.read_file(path) or { '' }
	println(text.contains('saved to a file'))
	os.rm(path) or {}
}
```

### Structured records

`info_with` and its siblings take a message and a map of fields. Each record is one JSON object per line, which is what log collectors read:

```v
import log

fn main() {
	mut l := log.Log{}
	l.set_level(.info)
	l.info_with('server started', {
		'port': '8080'
		'host': 'localhost'
	})
	l.warn_with('slow request', {
		'ms': '850'
	})
}
```

The built-in `time`, `level` and `msg` keys are always written first, and user fields with those names are ignored, so a record cannot spoof its own metadata.

## Going deeper

- `log.slog` is the richer, Go-style API: handlers decide the format and the destination, attributes are typed, and `AsyncHandler` moves the writing to a worker thread. Import it only when you need it - a program that just `import log` does not link it.
- `term.ui` is the module for interactive TUIs (keyboard and mouse events, a redraw loop). `term` is its building blocks; see `examples/term.ui` in the V repository.
- On Windows the terminal only understands escape codes once virtual terminal processing is enabled; `term` arranges that for you.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Expecting `term.red` to print | Nothing appears | Print the returned string |
| Measuring columns with `.len` | Styled text overflows its cell | `term.printable_len` |
| Coloring when output is piped | Escape codes end up in the file | Check `can_show_color_on_stdout()` |
| Logging secrets at `debug` | They land in log files | Log identifiers, not values |
| Using `rand` for tokens | Predictable after a seed | `crypto.rand` instead |

## Reference

| Item | Meaning |
|---|---|
| `term.<color>(s)` | `s` wrapped in that color |
| `term.bg_<color>(s)` | Background color |
| `term.bold/underline/italic/dim(s)` | Styles, nestable |
| `term.rgb(r, g, b, s)` / `term.hex(n, s)` | Any color |
| `term.ok_message/fail_message/warn_message(s)` | Prefixed status messages |
| `term.printable_len(s)` | Visible width, without escapes |
| `term.get_terminal_size()` | `(columns, rows)` |
| `term.clear()` / `set_cursor_position(x:, y:)` | Screen control |
| `log.info/warn/error/debug/fatal(s)` | Log to the shared logger |
| `log.set_level(level)` | Filter the shared logger |
| `Log.set_full_logpath(path)` | Log to a file |
| `Log.info_with(s, fields)` | One JSON record per line |

## Exercises

1. Write a program that prints a table of three rows with the name in one color and the value right-aligned using `printable_len`.
2. Log a startup message with a `port` field as structured JSON, and send it to a file in the temp directory.
3. Print a colored status line only when the output is a terminal.

## Next

[Time and Randomness](ch25-03-time-and-randomness.md)
