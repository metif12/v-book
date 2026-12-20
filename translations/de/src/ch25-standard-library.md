# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON und Datenformate](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importieren

| Form | Importiert |
|---|---|
| `import os` | das ganze Modul |
| `import net.http` | ein Submodul |
| `import os as system` | unter einem Alias |
| `import os { input }` | nur bestimmte Symbole |

Konstanten müssen immer mit ihrem Modulpräfix geschrieben werden (`math.pi`, auch nach einem selektiven Import).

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

## Sprachkern und Runtime

| Modul | Was es ist |
|---|---|
| `builtin` | Immer verfügbar: `println`, Arrays, Maps, Strings |
| `runtime` | Runtime-Interna |
| `arrays` | Helfer für Array-Algorithmen |
| `maps` | Helfer für Maps |
| `strings` | String-Aufbau und Helfer |
| `strconv` | Konvertierungen zwischen Strings und Zahlen |
| `math` | Konstanten und numerische Funktionen |
| `time` | Daten, Dauern, Formatierung |
| `rand` | Zufallszahlen |
| `semver` | Semantische Versionen |
| `uuid` | UUIDs |
| `cmp` | Vergleichshelfer |
| `bytes` | Helfer für Byte-Puffer |
| `bitfield` | Bitfelder |
| `datatypes` | Generische Container (Sets, Stacks, Queues) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Objekt-Pools |
| `arena`, `dlmalloc` | Allokatoren |
| `coroutines`, `goroutines` | Coroutine-Helfer |
| `eventbus` | Publish/Subscribe |
| `context` | Anfrage-Kontexte, Deadlines, Abbruch |
| `metrics`, `trace` | Observability |
| `benchmark` | Zeitmessung |

## OS, I/O und Terminal

| Modul | Was es ist |
|---|---|
| `os` | Dateien, Verzeichnisse, Prozesse, Umgebung |
| `io` | Reader, Writer, gepufferte Streams |
| `flag` | Kommandozeilen-Flags |
| `log` | Logging |
| `term` | Terminalfarben und -steuerung |
| `readline` | Interaktive Zeileneingabe |
| `clipboard` | System-Zwischenablage |
| `path` | Pfadmanipulation |
| `mime` | MIME-Typen |
| `config` | Konfigurationshelfer |
| `debug` | Debugging-Helfer |
| `dl` | Dynamische Bibliotheken laden |

## Datenformate und Text

| Modul | Was es ist |
|---|---|
| `json2` | JSON-Kodierung und -Dekodierung |
| `toml`, `yaml` | Konfigurationsformate |
| `regex` | Reguläre Ausdrücke |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encoder und Decoder |
| `hash` | Hashing-Helfer |
| `archive`, `compress` | Archive und Kompression |

## Web, Netzwerk und Datenbanken

| Modul | Was es ist |
|---|---|
| `net.http` | HTTP-Client und -Server (HTTP/2; HTTP/3-Client mit `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Verwandte Netzwerkteile |
| `veb` | Das in diesem Buch verwendete Web-Framework |
| `fasthttp` | Low-Level-HTTP-Primitive |
| `mcp` | Model Context Protocol (neu in 0.5.2; `v mcp` stellt den Compiler darüber bereit) |
| `ratelimit` | Rate Limiting |
| `db`, `orm` | Datenbankzugriff und das ORM |

## Kryptografie

| Modul | Was es ist |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hashes |
| `crypto.aes`, `crypto.chacha20`... | Chiffren |
| `crypto.rand` | Kryptografische Zufälligkeit |
| `crypto.x509` | Zertifikate |

## Plattformen und Grafik

| Modul | Was es ist |
|---|---|
| `js` | JavaScript-API-Wrapper für das JS-Backend |
| `wasm` | WebAssembly-Helfer |
| `ios`, `macos` | Apple-Plattform-APIs ohne Objective-C (neu in 0.5.2) |
| `gg` | 2D-Grafik |
| `sokol`, `fontstash`, `stbi` | Fenster, Fonts, Bilder |
| `ncurses` | Terminal-UI |
| `simd` | SIMD-Vektortypen fester Größe |

## `x` - alles andere

`vlib/x/` enthält Community- und experimentelle Module, die mit V ausgeliefert werden. Sie werden genauso importiert (`import x.foo`) und dürfen sich freier ändern als die Standardmodule.

## Ein Modul finden

1. Beginnen Sie bei dieser Karte nach Aufgabe: Dateien → `os`, JSON → `json2`, HTTP → `net.http`.
2. Durchsuchen Sie `vlib/<module>/` nach dem Quellcode und seinen `*_test.v`-Beispielen.
3. Prüfen Sie `https://modules.vlang.io/` für die vollständige API.

## Übungen

1. Schreiben Sie das `strings`-Beispiel mit `+` statt eines Builders um und erklären Sie, welches wiederholtes Kopieren vermeidet.
2. Importieren Sie `math` selektiv und geben Sie `sqrt(2)` aus.

