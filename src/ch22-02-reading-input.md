# Reading Input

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
