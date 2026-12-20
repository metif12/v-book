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
  Tests first: _test.v and assert | ch16-testing
  Ship a command-line tool | ch22-io-project
  Closures, map, filter and sort with a comparator | ch11-functional-features
```


## Выберите направление

Этапы выше общие для любой программы на V. Что строить дальше, зависит от того, для чего вы хотите использовать V, и каждое направление задействует разные части книги.

```tracks
Web and APIs | Services, APIs and data-backed apps
  Routes, JSON, templates, middleware, static files | ch20-veb-web-framework
  Store data in SQL with the ORM | ch21-orm
  A whole web application | ch23-final-project
  Deploy it | ch18-cross-compilation-and-deployment
CLI tools and automation | Small programs that do one job well
  The toolchain: v -check, v clean, v doctor | ch17-tooling
  Cross-compile and ship one binary | ch18-cross-compilation-and-deployment
  Generics and comptime | ch12-advanced-features
Systems and performance | Memory, C and speed
  Call C, and let C call you | ch15-c-interop
  GC modes, autofree and what a profile says | ch04-ownership-and-memory
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
Games and graphics | The real-time loop, from first window to 60 fps
  Build the loop, draw, collide and keep entities | ch24-game-development
  Goroutines, channels and shared state | ch14-concurrency
  Measure: stopwatches and v -profile | ch19-performance-and-benchmarking
  Call C, and let C call you | ch15-c-interop
Compilers and metaprogramming | Generics, comptime and correctness
  Generics | ch10-generics
  Comptime, reflection and the AST | ch12-advanced-features
  What the compiler checks, and what it cannot prove | ch13-formal-verification
  The toolchain: v -check, v clean, v doctor | ch17-tooling
```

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
