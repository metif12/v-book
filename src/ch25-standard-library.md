# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON and Data Formats](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importing

| Form | Imports |
|---|---|
| `import os` | the whole module |
| `import net.http` | a submodule |
| `import os as system` | under an alias |
| `import os { input }` | specific symbols only |

Constants must always be written with their module prefix (`math.pi`, even
after a selective import).

```v
import strings

fn main() {
    mut sb := strings.new_builder(16)
    sb.write_string('hello')
    sb.write_string(', world')
    println(sb.str())
}
```
```output
hello, world
```

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.pi)
}
```
```output
4.0
3.141592653589793
```

## Core language and runtime

| Module | What it is |
|---|---|
| `builtin` | Always available: `println`, arrays, maps, strings |
| `runtime` | Runtime internals |
| `arrays` | Helpers for array algorithms |
| `maps` | Helpers for maps |
| `strings` | String building and helpers |
| `strconv` | Conversions between strings and numbers |
| `math` | Constants and numeric functions |
| `time` | Dates, durations, formatting |
| `rand` | Random numbers |
| `semver` | Semantic versions |
| `uuid` | UUIDs |
| `cmp` | Comparison helpers |
| `bytes` | Byte-buffer helpers |
| `bitfield` | Bit fields |
| `datatypes` | Generic containers (sets, stacks, queues) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Object pools |
| `arena`, `dlmalloc` | Allocators |
| `coroutines`, `goroutines` | Coroutine helpers |
| `eventbus` | Publish/subscribe |
| `context` | Request contexts, deadlines, cancellation |
| `metrics`, `trace` | Observability |
| `benchmark` | Measuring time |

## OS, I/O and the terminal

| Module | What it is |
|---|---|
| `os` | Files, directories, processes, environment |
| `io` | Readers, writers, buffered streams |
| `flag` | Command-line flags |
| `log` | Logging |
| `term` | Terminal colours and control |
| `readline` | Interactive line input |
| `clipboard` | System clipboard |
| `path` | Path manipulation |
| `mime` | MIME types |
| `config` | Configuration helpers |
| `debug` | Debugging helpers |
| `dl` | Loading dynamic libraries |

## Data formats and text

| Module | What it is |
|---|---|
| `json2` | JSON encoding and decoding |
| `toml`, `yaml` | Configuration formats |
| `regex` | Regular expressions |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encoders and decoders |
| `hash` | Hashing helpers |
| `archive`, `compress` | Archives and compression |

## Web, network and databases

| Module | What it is |
|---|---|
| `net.http` | HTTP client and server (HTTP/2; HTTP/3 client with `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Related network pieces |
| `veb` | The web framework used in this book |
| `fasthttp` | Low-level HTTP primitives |
| `mcp` | Model Context Protocol (new in 0.5.2; `v mcp` serves the compiler through it) |
| `ratelimit` | Rate limiting |
| `db`, `orm` | Database access and the ORM |

## Cryptography

| Module | What it is |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hashes |
| `crypto.aes`, `crypto.chacha20`... | Ciphers |
| `crypto.rand` | Cryptographic randomness |
| `crypto.x509` | Certificates |

## Platforms and graphics

| Module | What it is |
|---|---|
| `js` | JavaScript API wrappers for the JS backend |
| `wasm` | WebAssembly helpers |
| `ios`, `macos` | Apple platform APIs without Objective-C (new in 0.5.2) |
| `gg` | 2D graphics |
| `sokol`, `fontstash`, `stbi` | Windowing, fonts, images |
| `ncurses` | Terminal UI |
| `simd` | Fixed-size SIMD vector types |

## `x` - everything else

`vlib/x/` holds community and experimental modules that ship with V. They are
imported the same way (`import x.foo`) and may change more freely than the
standard modules.

## Finding a module

1. Start from this map by task: files → `os`, JSON → `json2`, HTTP → `net.http`.
2. Browse `vlib/<module>/` for the source and its `*_test.v` examples.
3. Check `https://modules.vlang.io/` for the full API.

## Exercises

1. Rewrite the `strings` example with `+` instead of a builder, and explain which one avoids repeated copying.
2. Import `math` selectively and print `sqrt(2)`.

