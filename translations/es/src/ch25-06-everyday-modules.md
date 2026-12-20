# Everyday Modules

Some modules are used in almost every program. This page maps them and points at the chapter that teaches each one properly.

## os

The operating system: arguments, environment, files, directories, processes.

```v
import os

fn main() {
	println(os.args.len) // the program and its arguments
	println(os.getenv('HOME') != '')
	path := os.join_path(os.temp_dir(), 'vbook_os_demo.txt')
	os.write_file(path, 'hello')!
	println(os.read_file(path)!)
	os.rm(path)!
	println(os.exists(path))
}
```

`os.args` is what a CLI program parses (see [Chapter 22](ch22-io-project.md)), `os.read_file` and `os.write_file` handle small files, and `os.mkdir_all`, `os.ls`, `os.exists`, `os.rm` and `os.exec` cover directories, listing and running commands. For big files, open a handle with `os.open` and read in chunks.

## io

The interfaces that connect streams: `io.Reader` has `read(mut []u8)`, `io.Writer` has `write([]u8)` and `write_string(string)`. Files, the terminal, buffers and network connections all implement them, so a function that takes an `io.Writer` works on all of them. That is how the `log` module writes to either stderr or a file without knowing which.

## path

Portable path handling: splitting a path into its directory and file name, joining parts, and normalizing separators, so the same code works with `/` and `\`. Use it instead of string concatenation when the path comes from the user.

## math

```v
import math

fn main() {
	println(math.sqrt(2.0))
	println(math.pi)
}
```

Constants and functions: `sqrt`, `pow`, trigonometry, rounding and the limits of the float types. For integer math, most helpers (`abs`, `min`, `max`) are built into the language, not the module.

## strings, arrays, maps

They are part of `builtin` - imported by every program without an `import` - and they are covered in [Chapter 8](ch08-collections.md): array methods like `filter`/`map`/`sort`, string building and escapes, and the map operations.

## regex

Compiles a pattern once, then matches, finds or replaces in strings. Prefer plain string methods when they fit; a regular expression is for the cases they cannot express.

## toml and yaml

The two configuration formats besides JSON: read a document into V structs and write structs back out. Chapter 25's [JSON page](ch25-01-json-and-data-formats.md) shows the pattern, which is the same: a struct describes the document, attributes rename fields, and a decode error means the file does not match.

## semver and uuid

`semver` parses and compares versions like `1.2.3-beta`, which is what a package manager needs. `uuid` generates and parses unique identifiers for records, requests and filenames.

## i18n and text

`i18n` loads message catalogs so an application can speak several languages. `text` collects text utilities - wrapping, alignment, measurement - that do not belong in the language itself.

## Where to look next

The full module index is generated at <https://modules.vlang.io>, and [Appendix D](ch25-standard-library.md) lists what is in `vlib` by area.
