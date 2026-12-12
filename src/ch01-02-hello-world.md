# Hello, World!

The first program every book starts with:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Save it as `hello.v`, then run it:

```bash
v run hello.v
```

## What the program is made of

- `fn main()` - the entry point. Every executable has exactly one `main`
  function; V starts there and stops when it returns.
- `println(...)` - a builtin that prints its argument and a newline.
- `'Hello, World!'` - a string literal. V strings are written in single quotes.

## Running it different ways

| Command | Does |
|---|---|
| `v run hello.v` | Compile in memory and run immediately |
| `v hello.v` | Build `hello.exe` (Windows) or `hello` |
| `v -o hello.exe hello.v` | Build with a chosen name |
| `v -o hello.c hello.v` | Stop at C, write the generated source |

The last one is worth seeing once: V compiles through C. `hello.v` becomes C,
and the C compiler builds the executable. That is why V is fast to compile and
still produces a small native binary.

## Printing to stderr

`println` writes to standard output; `eprintln` writes to standard error,
which is where diagnostics belong:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Both lines appear in a terminal, but a shell can redirect them separately
(`program > out.txt 2> err.txt`).

## Comments

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## A tiny variation

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpolates any expression into a string.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Missing `fn main()` | The linker has no entry point | Add it |
| Writing `main()` without `fn` | Parse error | `fn main() { ... }` |
| Unbalanced parentheses | Parse error pointing at the line | Count `(` and `)` |
| Running `v run` from another folder | The file is not found | Pass the path, or `cd` first |

## Exercises

1. Change the greeting and run it with `v run`.
2. Build it with `v` and run the resulting executable.
3. Write a program that prints your name on stdout and a warning on stderr.

## Next

[Hello, V!](ch01-03-hello-v.md)
