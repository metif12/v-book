# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON e formati di dati](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importare

| Forma | Importa |
|---|---|
| `import os` | l'intero modulo |
| `import net.http` | un sottomodulo |
| `import os as system` | con un alias |
| `import os { input }` | solo simboli specifici |

Le costanti vanno sempre scritte con il prefisso del loro modulo (`math.pi`, anche
dopo un'importazione selettiva).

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

## Linguaggio core e runtime

| Modulo | Cos'è |
|---|---|
| `builtin` | Sempre disponibile: `println`, array, mappe, stringhe |
| `runtime` | Interni del runtime |
| `arrays` | Helper per algoritmi sugli array |
| `maps` | Helper per le mappe |
| `strings` | Costruzione e helper per le stringhe |
| `strconv` | Conversioni tra stringhe e numeri |
| `math` | Costanti e funzioni numeriche |
| `time` | Date, durate, formattazione |
| `rand` | Numeri casuali |
| `semver` | Versioni semantiche |
| `uuid` | UUID |
| `cmp` | Helper di confronto |
| `bytes` | Helper per buffer di byte |
| `bitfield` | Campi di bit |
| `datatypes` | Contenitori generici (set, stack, code) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Pool di oggetti |
| `arena`, `dlmalloc` | Allocatori |
| `coroutines`, `goroutines` | Helper per coroutine |
| `eventbus` | Publish/subscribe |
| `context` | Contesti di richiesta, scadenze, cancellazione |
| `metrics`, `trace` | Osservabilità |
| `benchmark` | Misura del tempo |

## OS, I/O e il terminale

| Modulo | Cos'è |
|---|---|
| `os` | File, directory, processi, ambiente |
| `io` | Reader, writer, stream bufferizzati |
| `flag` | Flag da riga di comando |
| `log` | Logging |
| `term` | Colori e controllo del terminale |
| `readline` | Input interattivo di riga |
| `clipboard` | Appunti di sistema |
| `path` | Manipolazione dei percorsi |
| `mime` | Tipi MIME |
| `config` | Helper di configurazione |
| `debug` | Helper di debug |
| `dl` | Caricamento di librerie dinamiche |

## Formati di dati e testo

| Modulo | Cos'è |
|---|---|
| `json2` | Codifica e decodifica JSON |
| `toml`, `yaml` | Formati di configurazione |
| `regex` | Espressioni regolari |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encoder e decoder |
| `hash` | Helper di hashing |
| `archive`, `compress` | Archivi e compressione |

## Web, rete e database

| Modulo | Cos'è |
|---|---|
| `net.http` | Client e server HTTP (HTTP/2; client HTTP/3 con `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Pezzi di rete correlati |
| `veb` | Il framework web usato in questo libro |
| `fasthttp` | Primitive HTTP di basso livello |
| `mcp` | Model Context Protocol (nuovo nella 0.5.2; `v mcp` serve il compilatore attraverso di esso) |
| `ratelimit` | Limitazione della frequenza |
| `db`, `orm` | Accesso ai database e l'ORM |

## Crittografia

| Modulo | Cos'è |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hash |
| `crypto.aes`, `crypto.chacha20`... | Cifrari |
| `crypto.rand` | Casualità crittografica |
| `crypto.x509` | Certificati |

## Piattaforme e grafica

| Modulo | Cos'è |
|---|---|
| `js` | Wrapper dell'API JavaScript per il backend JS |
| `wasm` | Helper WebAssembly |
| `ios`, `macos` | API delle piattaforme Apple senza Objective-C (nuove nella 0.5.2) |
| `gg` | Grafica 2D |
| `sokol`, `fontstash`, `stbi` | Finestre, font, immagini |
| `ncurses` | UI per terminale |
| `simd` | Tipi vettoriali SIMD a dimensione fissa |

## `x` - tutto il resto

`vlib/x/` contiene moduli della comunità e sperimentali inclusi con V. Si importano
allo stesso modo (`import x.foo`) e possono cambiare più liberamente dei
moduli standard.

## Trovare un modulo

1. Parti da questa mappa per compito: file → `os`, JSON → `json2`, HTTP → `net.http`.
2. Naviga `vlib/<module>/` per il sorgente e i suoi esempi `*_test.v`.
3. Controlla `https://modules.vlang.io/` per l'API completa.

## Esercizi

1. Riscrivi l'esempio `strings` con `+` invece di un builder, e spiega quale evita copie ripetute.
2. Importa `math` selettivamente e stampa `sqrt(2)`.

