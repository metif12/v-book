# Chapter 12: I/O Project: Building a CLI Tool

A command-line tool is the smallest useful shape of a real program: it reads
arguments, opens files, handles errors, writes output, and returns an exit
code the shell can act on. This chapter builds one - `wordcount`, a small
clone of `wc` - and uses it to practise everything from earlier chapters at
once.

The finished tool counts lines, words and characters in files or on standard
input, accepts `-l`, `-w` and `-c` flags, keeps going when one file is
missing, and exits non-zero when something failed. Every piece is shown as a
complete program, so you can run each one as you read.

## What we are building

```
wordcount/
  v.mod
  main.v
```

One file is enough for a tool this size. `main.v` holds the counting logic,
the argument parser and `fn main`; a test file sits beside it later.

## Project setup

`v init` creates the module file and a hello-world `main.v`:

```bash
mkdir wordcount
cd wordcount
v init
```

It writes a `v.mod` with the project name, and a `main.v` that prints
`Hello World!`. From here on we replace `main.v` with our own code and run it
with `v run .`.

## The basics

### Step 1: read the arguments

`os.args` is the process argument list. Index `0` is the executable itself,
so the user's arguments start at `1`:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

Run with no arguments and you get the usage line. Run as
`wordcount notes.txt` and `os.args[1]` is `notes.txt`.

### Step 2: read a file

`os.read_file` returns a `!string`: either the file's contents or an error.
You must handle the result - V refuses to compile a call whose error is
ignored:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

The `or { ... }` block runs only on failure, and `err` is the error value
inside it. `panic(err)` stops the program and prints the message; a real CLI
prints a friendly line and exits instead, which step 5 does.

### Step 3: count lines, words and characters

The naive version is wrong in two interesting ways. `split('\n')` counts one
extra line for a file that ends with a newline, and `split(' ')` treats every
run of two spaces as an empty word:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` splits on line endings and does not invent an empty last
line. `fields()` splits on any run of whitespace - spaces, tabs, newlines.
`len` on a string is a field: the number of bytes.

Wrap the counters in a struct so the rest of the program can pass them
around as one value:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

The `replace` normalizes Windows line endings before counting. It is not
cosmetic: `split_into_lines()` strips the `\r`, but `fields()` does not, so a
CRLF file would leave a `\r` stuck to the end of each word.

### Step 4: many files, and errors that do not stop the run

A `for` loop plus `continue` in the `or` block gives the usual CLI behaviour:
report the bad file, keep the good ones:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

`exit(1)` would be the production choice for the error, but exiting in the
middle would skip the remaining files, so the tool records the failure and
exits at the end.

### Step 5: stdin and exit codes

With no file arguments a Unix filter reads standard input.
`os.get_raw_stdin()` returns the raw bytes; `bytestr()` turns them into a
string. The block is `v no_run` because it waits for input to end - run it
with a pipe, not interactively:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Piped input such as `echo 'one two' | wordcount` feeds it. Note that
`get_raw_stdin` waits for the input to end - it is meant for pipes and
redirects, not for a prompt. For an interactive question, `os.input('name? ')`
exists instead.

Exit codes are how a CLI reports success to the shell. `exit(0)` means
success, any non-zero value means failure, and the shell sees the number:
`exit(3)` in a V program makes `$LASTEXITCODE` (PowerShell) or `$?` (sh) 3.
Code after `exit` is unreachable, and the compiler warns about it.

### Step 6: flags

Real tools read options as well as paths. A `match` over each argument is
enough for a small tool:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

The standard library also ships a `flag` module for GNU-style parsers; it is
worth using once the option list grows past a handful.

### Step 7: the complete tool

Putting the pieces together - arguments, files or stdin, error reporting and
an exit code:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

This block is marked `v no_run` because it reads stdin when started without
arguments - running it in a test harness would wait for input forever. It is
still compiled by CI, and you can run it yourself:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` writes to standard error, so error lines never mix with the counts
on standard output - the counts stay pipeable.

## Testing the counting code

`assert` is the whole testing framework for a small function:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

In a project, each `test_` function lives in a `_test.v` file and `v test .`
runs them:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Two details matter here. The test file must declare `module main` to see
functions from the sibling files in this V version - without the declaration
`v test .` reports `unknown function: word_count`. And a test file has no
`fn main`; `v test` supplies the runner.

```bash
v test .
```

## Going deeper

**Bytes are not characters.** `text.len` counts UTF-8 bytes, so `'héllo'` is
6 bytes but 5 characters. `len_utf8()` counts code points:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

For a `wc -c` clone bytes are correct; for "characters" in a UI, use
`len_utf8()`. Neither counts grapheme clusters - an emoji with a skin-tone
modifier is several code points - which is why `graphemes()` exists.

**Line endings.** `split_into_lines()` accepts `\n`, `\r\n` and `\r`, and
drops the terminator. `fields()` only treats space, tab and newline as
whitespace, so a stray `\r` stays attached to a word. Normalize early.

**Streaming a large file.** `os.read_file` loads the whole file into memory.
For a multi-gigabyte log, read a buffer at a time:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` fills the buffer and returns how many bytes it read; `0` means end of
file. The same program can count lines by scanning the buffer for `\n`
without ever holding the whole file.

**Reading lines.** When a line is the unit, `os.read_lines` is the short
form - it strips the line terminators:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `text.split('\n').len` | Counts one extra line when the file ends with a newline | `text.split_into_lines().len` |
| `text.split(' ').len` | Counts empty words for repeated spaces, tabs and newlines | `text.fields().len` |
| `os.read_file(path)` with no handler | Compile error: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Add `or { ... }` or `!` |
| `fn main() !` | Compile error: `function main cannot return values` | Handle errors inside `main`, or move logic into a helper that returns `!` |
| Code after `exit()` | Warning: unreachable code after a `@[noreturn]` call | Delete it, or restructure |
| Error handling in `defer` | Compile error: error propagation not allowed inside `defer` blocks | Handle the error there: `os.rm(path) or {}` |
| A `_test.v` file cannot see a sibling function | `v test` reports `unknown function` | Declare `module main` in both files, or move the code into a named module |

## Reference

| API | Signature (as used) | Notes |
|---|---|---|
| `os.args` | `[]string` | `[0]` is the executable |
| `os.read_file(path)` | `!string` | Whole file into memory |
| `os.read_lines(path)` | `![]string` | Terminators stripped |
| `os.write_file(path, text)` | `!` | Creates or truncates |
| `os.open(path)` | `!File` | For streaming reads |
| `os.get_raw_stdin()` | `[]u8` | Bytes from standard input |
| `os.input(prompt)` | `string` | Interactive line |
| `exit(code)` | noreturn | Process exit status |
| `eprintln(s)` | - | Standard error |
| `text.split_into_lines()` | `[]string` | Handles `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Splits on any whitespace |
| `text.len` / `text.len_utf8()` | `int` | Bytes / code points |

## Exercises

1. Add a `-L` flag that prints only the longest line's length, using
   `os.read_lines` and a loop.
2. Make `wordcount` print a per-file line before the total, like
   `a.txt: 2 5 24`, and keep the grand total at the end.
3. Give the tool a `--help` flag that prints the usage and exits with code
   `0`, and make a wrong flag exit with code `2`.

Next, [Chapter 13: Functional Features](ch13-functional-features.md) turns to
the functional side of V.
