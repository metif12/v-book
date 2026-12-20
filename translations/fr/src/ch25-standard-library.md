# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON et formats de données](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Importer

| Forme | Importe |
|---|---|
| `import os` | le module entier |
| `import net.http` | un sous-module |
| `import os as system` | sous un alias |
| `import os { input }` | seulement des symboles précis |

Les constantes doivent toujours s'écrire avec leur préfixe de module (`math.pi`, même après un import sélectif).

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

## Langage de base et runtime

| Module | Ce que c'est |
|---|---|
| `builtin` | Toujours disponible : `println`, tableaux, maps, chaînes |
| `runtime` | Internes du runtime |
| `arrays` | Aides pour les algorithmes de tableaux |
| `maps` | Aides pour les maps |
| `strings` | Construction de chaînes et aides |
| `strconv` | Conversions entre chaînes et nombres |
| `math` | Constantes et fonctions numériques |
| `time` | Dates, durées, formatage |
| `rand` | Nombres aléatoires |
| `semver` | Versions sémantiques |
| `uuid` | UUIDs |
| `cmp` | Aides de comparaison |
| `bytes` | Aides pour tampons d'octets |
| `bitfield` | Champs de bits |
| `datatypes` | Conteneurs génériques (ensembles, piles, files) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Pools d'objets |
| `arena`, `dlmalloc` | Allocateurs |
| `coroutines`, `goroutines` | Aides de coroutines |
| `eventbus` | Publication/abonnement |
| `context` | Contextes de requête, échéances, annulation |
| `metrics`, `trace` | Observabilité |
| `benchmark` | Mesure du temps |

## OS, E/S et terminal

| Module | Ce que c'est |
|---|---|
| `os` | Fichiers, répertoires, processus, environnement |
| `io` | Lecteurs, écrivains, flux tamponnés |
| `flag` | Drapeaux de ligne de commande |
| `log` | Journalisation |
| `term` | Couleurs et contrôle du terminal |
| `readline` | Entrée interactive de lignes |
| `clipboard` | Presse-papiers du système |
| `path` | Manipulation de chemins |
| `mime` | Types MIME |
| `config` | Aides de configuration |
| `debug` | Aides de débogage |
| `dl` | Chargement de bibliothèques dynamiques |

## Formats de données et texte

| Module | Ce que c'est |
|---|---|
| `json2` | Encodage et décodage JSON |
| `toml`, `yaml` | Formats de configuration |
| `regex` | Expressions régulières |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Encodeurs et décodeurs |
| `hash` | Aides de hachage |
| `archive`, `compress` | Archives et compression |

## Web, réseau et bases de données

| Module | Ce que c'est |
|---|---|
| `net.http` | Client et serveur HTTP (HTTP/2 ; client HTTP/3 avec `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Pièces réseau associées |
| `veb` | Le framework web utilisé dans ce livre |
| `fasthttp` | Primitives HTTP de bas niveau |
| `mcp` | Model Context Protocol (nouveau en 0.5.2 ; `v mcp` sert le compilateur à travers lui) |
| `ratelimit` | Limitation de débit |
| `db`, `orm` | Accès aux bases de données et l'ORM |

## Cryptographie

| Module | Ce que c'est |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Hachages |
| `crypto.aes`, `crypto.chacha20`... | Chiffrements |
| `crypto.rand` | Aléa cryptographique |
| `crypto.x509` | Certificats |

## Plateformes et graphismes

| Module | Ce que c'est |
|---|---|
| `js` | Enveloppes de l'API JavaScript pour le backend JS |
| `wasm` | Aides WebAssembly |
| `ios`, `macos` | API des plateformes Apple sans Objective-C (nouveau en 0.5.2) |
| `gg` | Graphismes 2D |
| `sokol`, `fontstash`, `stbi` | Fenêtrage, polices, images |
| `ncurses` | Interface en terminal |
| `simd` | Types vectoriels SIMD à taille fixe |

## `x` - tout le reste

`vlib/x/` contient les modules communautaires et expérimentaux livrés avec V. Ils s'importent de la même façon (`import x.foo`) et peuvent changer plus librement que les modules standard.

## Trouver un module

1. Partez de cette carte par tâche : fichiers → `os`, JSON → `json2`, HTTP → `net.http`.
2. Parcourez `vlib/<module>/` pour la source et ses exemples `*_test.v`.
3. Consultez `https://modules.vlang.io/` pour l'API complète.

## Exercices

1. Réécrivez l'exemple `strings` avec `+` au lieu d'un builder, et expliquez lequel évite les copies répétées.
2. Importez `math` sélectivement et affichez `sqrt(2)`.

