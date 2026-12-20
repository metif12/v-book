# Chapter 25: The Standard Library

The modules that ship with V, grouped by what they are for. Everything here is part of `vlib`: it is already installed, works offline, and builds on every platform V supports. Each module is a section, and the chapters that teach one in depth are linked from it.

## In this chapter

- [JSON и форматы данных](ch25-01-json-and-data-formats.md)
- [Terminals and Logging](ch25-02-terminals-and-logging.md)
- [Time and Randomness](ch25-03-time-and-randomness.md)
- [Hashing, Crypto and Encoding](ch25-04-hashing-crypto-and-encoding.md)
- [Data Structures](ch25-05-data-structures.md)
- [Everyday Modules](ch25-06-everyday-modules.md)
- [Concurrency, Network and Tooling](ch25-07-concurrency-network-and-tooling.md)
## Импорт

| Форма | Импортирует |
|---|---|
| `import os` | весь модуль |
| `import net.http` | подмодуль |
| `import os as system` | под псевдонимом |
| `import os { input }` | только конкретные символы |

Константы всегда пишутся с префиксом модуля (`math.pi`, даже
после выборочного импорта).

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

## Ядро языка и рантайм

| Модуль | Что это |
|---|---|
| `builtin` | Доступен всегда: `println`, массивы, словари, строки |
| `runtime` | Внутренности рантайма |
| `arrays` | Помощники для алгоритмов над массивами |
| `maps` | Помощники для словарей |
| `strings` | Построение строк и помощники |
| `strconv` | Преобразования между строками и числами |
| `math` | Константы и числовые функции |
| `time` | Даты, длительности, форматирование |
| `rand` | Случайные числа |
| `semver` | Семантические версии |
| `uuid` | UUID |
| `cmp` | Помощники сравнения |
| `bytes` | Помощники для байтовых буферов |
| `bitfield` | Битовые поля |
| `datatypes` | Обобщённые контейнеры (множества, стеки, очереди) |
| `sync` | `Mutex`, `RwMutex`, `WaitGroup`, `Once`, `Pool`, `arc` (`Arc`, `Weak`, `Atomic`) |
| `pool` | Пулы объектов |
| `arena`, `dlmalloc` | Аллокаторы |
| `coroutines`, `goroutines` | Помощники для корутин |
| `eventbus` | Публикация/подписка |
| `context` | Контексты запросов, дедлайны, отмена |
| `metrics`, `trace` | Наблюдаемость |
| `benchmark` | Измерение времени |

## ОС, ввод-вывод и терминал

| Модуль | Что это |
|---|---|
| `os` | Файлы, каталоги, процессы, окружение |
| `io` | Читатели, писатели, буферизованные потоки |
| `flag` | Флаги командной строки |
| `log` | Логирование |
| `term` | Цвета и управление терминалом |
| `readline` | Интерактивный ввод строк |
| `clipboard` | Системный буфер обмена |
| `path` | Работа с путями |
| `mime` | MIME-типы |
| `config` | Помощники конфигурации |
| `debug` | Помощники отладки |
| `dl` | Загрузка динамических библиотек |

## Форматы данных и текст

| Модуль | Что это |
|---|---|
| `json2` | Кодирование и декодирование JSON |
| `toml`, `yaml` | Форматы конфигурации |
| `regex` | Регулярные выражения |
| `encoding.base64`, `encoding.hex`, `encoding.csv`, `encoding.xml`, `encoding.protobuf`, `encoding.utf8` | Кодировщики и декодировщики |
| `hash` | Помощники хеширования |
| `archive`, `compress` | Архивы и сжатие |

## Веб, сеть и базы данных

| Модуль | Что это |
|---|---|
| `net.http` | HTTP-клиент и сервер (HTTP/2; клиент HTTP/3 с `-d http3`) |
| `net.websocket`, `net.ssl`, `net.urllib`, `net.html` | Связанные сетевые части |
| `veb` | Веб-фреймворк, используемый в этой книге |
| `fasthttp` | Низкоуровневые примитивы HTTP |
| `mcp` | Model Context Protocol (новое в 0.5.2; `v mcp` открывает компилятор через него) |
| `ratelimit` | Ограничение частоты |
| `db`, `orm` | Доступ к базам данных и ORM |

## Криптография

| Модуль | Что это |
|---|---|
| `crypto.sha256`, `crypto.sha512`, `crypto.md5`, ... | Хеши |
| `crypto.aes`, `crypto.chacha20`... | Шифры |
| `crypto.rand` | Криптографическая случайность |
| `crypto.x509` | Сертификаты |

## Платформы и графика

| Модуль | Что это |
|---|---|
| `js` | Обёртки JavaScript API для JS-бэкенда |
| `wasm` | Помощники WebAssembly |
| `ios`, `macos` | API платформ Apple без Objective-C (новое в 0.5.2) |
| `gg` | 2D-графика |
| `sokol`, `fontstash`, `stbi` | Окна, шрифты, изображения |
| `ncurses` | Терминальный UI |
| `simd` | Типы SIMD-векторов фиксированного размера |

## `x` - всё остальное

`vlib/x/` содержит сообщественные и экспериментальные модули, поставляемые с V. Они
импортируются так же (`import x.foo`) и могут меняться свободнее, чем
стандартные модули.

## Как найти модуль

1. Начните с этой карты по задаче: файлы → `os`, JSON → `json2`, HTTP → `net.http`.
2. Загляните в `vlib/<module>/` за исходником и его примерами `*_test.v`.
3. Проверьте `https://modules.vlang.io/` на полный API.

## Упражнения

1. Перепишите пример со `strings` через `+` вместо builder и объясните, какой из них избегает повторного копирования.
2. Импортируйте `math` выборочно и напечатайте `sqrt(2)`.

