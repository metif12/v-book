# Mapper les noms de champs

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
