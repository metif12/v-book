# The Project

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
