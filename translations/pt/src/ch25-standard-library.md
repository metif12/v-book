# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON e formatos de dados](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importando

| Forma | Importa |
|---|---|
| `import os` | o módulo inteiro |
| `import net.http` | um submódulo |
| `import os as system` | sob um alias |
| `import os { input }` | só símbolos específicos |

Constantes sempre precisam ser escritas com o prefixo do módulo (`math.pi`, mesmo
depois de um import seletivo).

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

## Núcleo da linguagem e runtime

| Módulo | O que é |
|---|---|
| `builtin` | Sempre disponível: `println`, arrays, maps, strings |
| `runtime` | Internos do runtime |
| `arrays` | Helpers para algoritmos de array |
| `maps` | Helpers para maps |
| `strings` | Construção de strings e helpers |
| `strconv` | Conversões entre strings e números |
| `math` | Constantes e funções numéricas |
| `time` | Datas, durações, formatação |
| `rand` | Números aleatórios |
| `semver` | Versões semânticas |
| `uuid` | UUIDs |
| `cmp` | Helpers de comparação |
| `bytes` | Helpers de buffer de bytes |
| `bitfield` | Campos de bits |
| `datatypes` | Contêineres genéricos (sets, stacks, filas) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Pools de objetos |
| `arena`, `dlmalloc` | Alocadores |
| `coroutines`, `goroutines` | Helpers de corrotina |
| `eventbus` | Publicação/assinatura |
| `context` | Contextos de requisição, prazos, cancelamento |
| `metrics`, `trace` | Observabilidade |
| `benchmark` | Medição de tempo |

## SO, I/O e o terminal

| Módulo | O que é |
|---|---|
| `os` | Arquivos, diretórios, processos, ambiente |
| `io` | Leitores, escritores, streams com buffer |
| `flag` | Flags de linha de comando |
| `log` | Logging |
| `term` | Cores e controle de terminal |
| `readline` | Entrada interativa de linha |
| `clipboard` | Área de transferência do sistema |
| `path` | Manipulação de caminho |
| `mime` | Tipos MIME |
| `config` | Helpers de configuração |
| `debug` | Helpers de depuração |
| `dl` | Carregamento de bibliotecas dinâmicas |

## Formatos de dados e texto

| Módulo | O que é |
|---|---|
| `json2` | Codificação e decodificação JSON |
| `toml`, `yaml` | Formatos de configuração |
| `regex` | Expressões regulares |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Codificadores e decodificadores |
| `hash` | Helpers de hash |
| `archive`, `compress` | Arquivos e compressão |

## Web, rede e bancos de dados

| Módulo | O que é |
|---|---|
| `net.http` | Cliente e servidor HTTP (HTTP/2; cliente HTTP/3 com `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Peças de rede relacionadas |
| `veb` | O framework web usado neste livro |
| `fasthttp` | Primitivas HTTP de baixo nível |
| `mcp` | Model Context Protocol (novo em 0.5.2; `v mcp` serve o compilador através dele) |
| `ratelimit` | Limitação de taxa |
| `db`, `orm` | Acesso a banco de dados e o ORM |

## Criptografia

| Módulo | O que é |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hashes |
| `crypto.aes`, `crypto.chacha20`... | Cifras |
| `crypto.rand` | Aleatoriedade criptográfica |
| `crypto.x509` | Certificados |

## Plataformas e gráficos

| Módulo | O que é |
|---|---|
| `js` | Wrappers da API JavaScript para o backend JS |
| `wasm` | Helpers WebAssembly |
| `ios`, `macos` | APIs de plataformas Apple sem Objective-C (novo em 0.5.2) |
| `gg` | Gráficos 2D |
| `sokol`, `fontstash`, `stbi` | Janelamento, fontes, imagens |
| `ncurses` | UI de terminal |
| `simd` | Tipos de vetor SIMD de tamanho fixo |

## `x` - todo o resto

`vlib/x/` guarda módulos comunitários e experimentais que vêm com V. Eles são
importados da mesma forma (`import x.foo`) e podem mudar mais livremente que os
módulos padrão.

## Encontrando um módulo

1. Comece deste mapa por tarefa: arquivos → `os`, JSON → `json2`, HTTP → `net.http`.
2. Navegue em `vlib/<module>/` para o código-fonte e seus exemplos `*_test.v`.
3. Confira `https://modules.vlang.io/` para a API completa.

## Exercícios

1. Reescreva o exemplo de `strings` com `+` em vez de um builder, e explique qual dos dois evita cópias repetidas.
2. Importe `math` seletivamente e imprima `sqrt(2)`.

