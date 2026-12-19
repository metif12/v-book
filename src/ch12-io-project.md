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

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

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
