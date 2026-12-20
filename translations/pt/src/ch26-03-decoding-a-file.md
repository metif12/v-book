# Decodificar um arquivo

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
