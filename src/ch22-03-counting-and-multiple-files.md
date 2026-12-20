# Counting and Multiple Files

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

## Step 4: many files, and errors that do not stop the run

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

## Step 5: stdin and exit codes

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
