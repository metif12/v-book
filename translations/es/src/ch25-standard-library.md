# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON y formatos de datos](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importar

| Forma | Importa |
|---|---|
| `import os` | el módulo entero |
| `import net.http` | un submódulo |
| `import os as system` | bajo un alias |
| `import os { input }` | solo símbolos específicos |

Las constantes siempre deben escribirse con su prefijo de módulo (`math.pi`, incluso después de una importación selectiva).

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

## Núcleo del lenguaje y runtime

| Módulo | Qué es |
|---|---|
| `builtin` | Siempre disponible: `println`, arrays, maps, strings |
| `runtime` | Interior del runtime |
| `arrays` | Helpers para algoritmos de arrays |
| `maps` | Helpers para maps |
| `strings` | Construcción de strings y helpers |
| `strconv` | Conversiones entre strings y números |
| `math` | Constantes y funciones numéricas |
| `time` | Fechas, duraciones, formateo |
| `rand` | Números aleatorios |
| `semver` | Versiones semánticas |
| `uuid` | UUIDs |
| `cmp` | Helpers de comparación |
| `bytes` | Helpers de buffer de bytes |
| `bitfield` | Campos de bits |
| `datatypes` | Contenedores genéricos (sets, stacks, queues) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Pools de objetos |
| `arena`, `dlmalloc` | Asignadores |
| `coroutines`, `goroutines` | Helpers de corrutinas |
| `eventbus` | Publicación/suscripción |
| `context` | Contextos de petición, deadlines, cancelación |
| `metrics`, `trace` | Observabilidad |
| `benchmark` | Medición de tiempo |

## SO, I/O y la terminal

| Módulo | Qué es |
|---|---|
| `os` | Archivos, directorios, procesos, entorno |
| `io` | Lectores, escritores, streams con buffer |
| `flag` | Banderas de línea de comandos |
| `log` | Registro de logs |
| `term` | Colores y control de terminal |
| `readline` | Entrada interactiva de líneas |
| `clipboard` | Portapapeles del sistema |
| `path` | Manipulación de rutas |
| `mime` | Tipos MIME |
| `config` | Helpers de configuración |
| `debug` | Helpers de depuración |
| `dl` | Carga de bibliotecas dinámicas |

## Formatos de datos y texto

| Módulo | Qué es |
|---|---|
| `json2` | Codificación y decodificación JSON |
| `toml`, `yaml` | Formatos de configuración |
| `regex` | Expresiones regulares |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Codificadores y decodificadores |
| `hash` | Helpers de hashing |
| `archive`, `compress` | Archivos y compresión |

## Web, red y bases de datos

| Módulo | Qué es |
|---|---|
| `net.http` | Cliente y servidor HTTP (HTTP/2; cliente HTTP/3 con `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Piezas de red relacionadas |
| `veb` | El framework web usado en este libro |
| `fasthttp` | Primitivas HTTP de bajo nivel |
| `mcp` | Model Context Protocol (nuevo en 0.5.2; `v mcp` sirve el compilador a través de él) |
| `ratelimit` | Limitación de tasa |
| `db`, `orm` | Acceso a bases de datos y el ORM |

## Criptografía

| Módulo | Qué es |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hashes |
| `crypto.aes`, `crypto.chacha20`... | Cifrados |
| `crypto.rand` | Aleatoriedad criptográfica |
| `crypto.x509` | Certificados |

## Plataformas y gráficos

| Módulo | Qué es |
|---|---|
| `js` | Envoltorios de la API de JavaScript para el backend JS |
| `wasm` | Helpers de WebAssembly |
| `ios`, `macos` | APIs de plataformas Apple sin Objective-C (nuevo en 0.5.2) |
| `gg` | Gráficos 2D |
| `sokol`, `fontstash`, `stbi` | Ventanas, fuentes, imágenes |
| `ncurses` | UI de terminal |
| `simd` | Tipos vectoriales SIMD de tamaño fijo |

## `x` - todo lo demás

`vlib/x/` contiene módulos de la comunidad y experimentales que vienen con V. Se importan igual (`import x.foo`) y pueden cambiar más libremente que los módulos estándar.

## Encontrar un módulo

1. Empieza por este mapa según la tarea: archivos → `os`, JSON → `json2`, HTTP → `net.http`.
2. Explora `vlib/<module>/` para el código fuente y sus ejemplos `*_test.v`.
3. Consulta `https://modules.vlang.io/` para la API completa.

## Ejercicios

1. Reescribe el ejemplo de `strings` con `+` en lugar de un builder, y explica cuál evita copias repetidas.
2. Importa `math` selectivamente e imprime `sqrt(2)`.

