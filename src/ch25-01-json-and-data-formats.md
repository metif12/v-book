# JSON and Data Formats


Almost every program that talks to the outside world meets JSON: an API response, a config file, a package manifest, a log line. V ships `json2`, a pure V encoder and decoder built on compile-time reflection - it reads your struct's fields while compiling, so decoding costs nothing at run time.


## The Basics

Decoding turns a JSON string into a V value, and the target type is the generic argument:

```v
import json2

struct Point {
	x int
	y int
}

fn main() {
	p := json2.decode[Point]('{"x": 1, "y": 2}') or {
		eprintln('bad json: ${err}')
		return
	}
	println(p.x + p.y) // 3
}
```

Encoding is the other direction, and returns a string:

```v
import json2

struct Point {
	x int
	y int
}

fn main() {
	println(json2.encode(Point{x: 1, y: 2})) // {"x":1,"y":2}
}
```

Arrays, maps and nested structs work the same way: `json2.decode[[]Point](text)` returns a `[]Point`, and `json2.encode(map[string]int{})` writes a JSON object.

## Mapping Field Names

A V field and a JSON key rarely agree exactly. Attributes describe the mapping on the field:

```v
import json2

struct User {
	name      string @[required]
	age       int
	last_name string @[json: lastName]
	nick      string @[skip]
}

fn main() {
	data := '{"name": "Frodo", "lastName": "Baggins", "age": 25}'
	user := json2.decode[User](data) or {
		eprintln('bad json: ${err}')
		return
	}
	println('${user.name} ${user.last_name}, ${user.age}')
}
```

- `@[json: lastName]` maps the field to the key `lastName`.
- `@[skip]` leaves the field out of both encoding and decoding.
- `@[required]` makes decoding fail when the key is absent. Without it a missing key is not an error: the field keeps its default value (`0`, `''`, or the field's default).

## Decoding a File

A config loader shows the shape of a program that tolerates a missing file and bad JSON:

```v
import os
import json2

struct Config {
	port int    = 8080
	host string = 'localhost'
}

fn load(path string) Config {
	text := os.read_file(path) or { return Config{} }
	return json2.decode[Config](text) or { Config{} }
}

fn main() {
	println(load('missing.json').port) // 8080
}
```

Both `or` branches fall back to the defaults, so a fresh checkout and a corrupt file behave the same.

## Protocol Buffers

V also ships `encoding.protobuf`, the Protocol Buffers binary wire format in pure V - no C dependency and no `protoc` at build time. You normally do not write it by hand: `v pbgen` reads a `.proto` file and writes the message structs, their codecs and gRPC service declarations:

```bash
v pbgen -m kv -o kv/codec.v kv.proto
```

Only proto3 is supported. `v help pbgen` documents the options, and `vlib/encoding/protobuf/README.md` documents the runtime.

## Going deeper

`json2` reflects at compile time, which is why an error is a compile error when you decode into a type the module cannot inspect. For deeply nested API payloads, an anonymous struct field or a dedicated struct per response keeps the types honest:

```v
import json2

struct Response {
	data struct {
		id   int
		name string
	}
}

fn main() {
	r := json2.decode[Response]('{"data": {"id": 7, "name": "v"}}') or { return }
	println(r.data.name)
}
```

Encoding takes options as well: `json2.encode(value, escape_unicode: true)` escapes non-ASCII characters, which is what the book's own search index does.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| A field name differs from the key | The field silently keeps its default | `@[json: 'key']`, or `@[required]` to catch it |
| Wrong number type | Decoding fails when the value does not fit | Match the JSON: `i64`, `f64`, or a string |
| Assuming a missing key is an error | It is not, without `@[required]` | Add `@[required]` |
| Ignoring the error | A zero value looks like real data | Handle the `or` branch |

## Reference

| Item | Meaning |
|---|---|
| `json2.decode[T](text) !T` | Parse JSON into a `T` |
| `json2.encode(value) string` | Serialize a V value |
| `@[json: 'name']` | Map a field to a JSON key |
| `@[skip]` | Omit the field in both directions |
| `@[required]` | Fail decoding when the key is missing |

## Exercises

1. Write a `Book` struct with a title, a year and a list of authors, encode it, decode it back, and check it is equal to the original.
2. Read a JSON array of users from a file and print only the ones older than 30 - with a fallback when the file is missing.
3. Add `@[required]` to a field, decode JSON without that key, and read the error message.

## Next

[Terminals and Logging](ch25-02-terminals-and-logging.md) - then [Chapter 28: Time and Randomness](ch25-03-time-and-randomness.md), [Chapter 29: Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md) and [Chapter 30: Data Structures](ch25-05-data-structures.md). The appendices are the reference to keep nearby: [Appendix C: V Syntax Reference](appendix-c-syntax-reference.md) and [Appendix D: Standard Library Overview](ch25-standard-library.md).
