# Дорожная карта V

Путь через эту книгу, от первого `println` до программы, которую вы покажете другим. Каждый шаг называет главу, которая ему учит, поэтому дорожную карту и книгу можно читать вместе.

## Что создаёт разработчик на V

V — статически типизированный компилируемый язык для поддерживаемого программного обеспечения, со стандартной библиотекой, покрывающей большую часть того, что нужно программе. Он компилируется в C, поэтому бинарники так же быстры, как C, и не требуют установки рантайма. Разработчики используют его для инструментов командной строки, веб-сервисов, кроссплатформенных утилит и программ, которым нужно общаться с C: драйверов, ядер, графики, встраиваемых систем.

Роль в основном та же, что и у любого компилируемого языка: пишите код, держите структуру простой, тестируйте, профилируйте, выпускайте один бинарник. В V меняется то, как мало стоит между замыслом и машинным кодом.

## Путь

Проходите этапы по порядку. Каждый заканчивается чем-то, что можно запустить.


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## Выберите направление

Этапы выше общие для любой программы на V. Что строить дальше, зависит от того, для чего вы хотите использовать V, и каждое направление задействует разные части книги.

| Направление | Что нужно | Где в этой книге |
|-------|---------------|--------------------|
| CLI-инструменты | модуль `os`, аргументы, коды выхода, тесты | [Проект ввода-вывода](ch12-io-project.md), [Тестирование](ch11-testing.md) |
| Веб-сервисы | veb, JSON, SQL | [Veb](ch15-veb-web-framework.md), [ORM](ch23-orm.md) |
| Системное программирование и низкий уровень | память, unsafe, интероперабельность с C | [Интероперабельность с C](ch16-c-interop.md), [Управление памятью](ch18-memory-management.md) |
| Графика и игры | `gg`, `sokol`, модуль UI | [Продвинутые возможности](ch17-advanced-features.md) |
| Скрипты и автоматизация | `.vsh`, `os.exec`, `os.system` | [Инструменты](ch19-tooling.md) |
| Компиляторы и метапрограммирование | comptime `$for`, `$if`, рефлексия | [Продвинутые возможности](ch17-advanced-features.md), [Дженерики](ch10-generics.md) |

## Проекты по возрастанию сложности

1. **Счётчик слов** — файл на входе, таблица на выходе. Этап 3.
2. **JSON API на veb и SQLite** — маршруты, сохранение данных, обработка ошибок.
   Этап 3.
3. **Генератор статического сайта** — Markdown на входе, HTML на выходе, CLI вокруг этого. Эта
   книга и есть такой генератор.
4. **Чат-сервер** — горутины, каналы, один порт.
5. **Стенд для бенчмарков** — секундомеры, `v -profile` и отчёт, который не стыдно
   показать. Этап 4.

## Часто задаваемые вопросы

**Используется ли V в продакшене?** V до версии 1.0, и язык стабилен, но ломающие изменения всё ещё случаются до заморозки 1.0, а стандартная библиотека растёт и после неё без ломающих изменений. Закрепляйте версию, если от неё зависите, и будьте готовы читать changelog.

**В чём V действительно хорош?** Быстрые программы с небольшими бинарниками, код, который остаётся читаемым, и вызов C. Если проект - это инструмент командной строки, сервис или часть механизма, которой нужно общаться с существующей библиотекой на C, V там в лучшей форме.

**Можно ли использовать V для <чего-то>?** На V написаны приложения на veb, терминальные интерфейсы, графические программы и компоненты операционных систем. Чего пока нет - так это глубокой экосистемы пакетов: стандартная библиотека покрывает многое, а VPM невелик, поэтому закладывайте время на код, который иначе просто установили бы.

**Сколько времени займёт эта книга?** Документация V рассчитана на прочтение за выходные; эта книга идёт дальше, с большим числом примеров и объяснением причин за ними. Прочитать и запустить каждую главу - это несколько вечеров работы, а не несколько часов.
