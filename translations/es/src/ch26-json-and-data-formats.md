# Capítulo 26: JSON y formatos de datos

Almost every program that talks to the outside world meets JSON: an API response, a config file, a package manifest, a log line. V ships `json2`, a pure V encoder and decoder built on compile-time reflection - it reads your struct's fields while compiling, so decoding costs nothing at run time.

## En este capítulo

- [Lo básico](ch26-01-the-basics.md)
- [Mapear nombres de campos](ch26-02-mapping-field-names.md)
- [Decodificar un archivo](ch26-03-decoding-a-file.md)
- [Protocol Buffers](ch26-04-protocol-buffers.md)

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

That is the last chapter. The appendices are the reference to keep nearby: [Appendix C: V Syntax Reference](appendix-c-syntax-reference.md) and [Appendix D: Standard Library Overview](appendix-d-stdlib-overview.md).
