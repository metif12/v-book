# Die V-Roadmap

Ein Weg durch dieses Buch, vom ersten `println` bis zu einem Programm, das Sie jemand anderem zeigen würden. Jeder Schritt nennt das Kapitel, das ihn vermittelt, sodass Roadmap und Buch gemeinsam gelesen werden können.

## Was ein V-Entwickler baut

V ist eine statisch typisierte, kompilierte Sprache für wartbare Software, mit einer Standardbibliothek, die das meiste abdeckt, was ein Programm braucht. Sie kompiliert nach C, daher sind die Binaries so schnell wie C und es gibt keine Runtime zu installieren. Entwickler verwenden sie für Kommandozeilenwerkzeuge, Webdienste, plattformübergreifende Utilities und Software, die mit C sprechen muss - Treiber, Kernel, Grafik, Embedded.

Die Rolle ist größtenteils die Arbeit jeder kompilierten Sprache: den Code schreiben, die Struktur einfach halten, ihn testen, ihn profilen, eine Binary ausliefern. Was sich in V ändert, ist, wie wenig zwischen der Absicht und dem Maschinencode liegt.

## Der Weg

Arbeiten Sie die Stufen der Reihe nach durch. Jede endet mit etwas, das Sie ausführen können.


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


## Wählen Sie einen Pfad

Die Stufen oben sind jedem V-Programm gemeinsam. Was Sie als Nächstes bauen, hängt davon ab, wofür Sie V verwenden wollen, und jeder Pfad nutzt andere Teile des Buchs.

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

## Projekte, nach Schwierigkeit geordnet

1. **Ein Wortzähler** - eine Datei hinein, eine Tabelle hinaus. Stufe 3.
2. **Eine JSON-API mit veb und SQLite** - Routen, Persistenz, Fehlerbehandlung. Stufe 3.
3. **Ein statischer Site-Generator** - Markdown hinein, HTML hinaus, eine CLI darum herum. Dieses Buch ist einer.
4. **Ein Chat-Server** - Goroutines, Channels, ein Port.
5. **Ein Benchmark-Harness** - Stoppuhren, `v -profile` und ein Bericht, den Sie jemandem zeigen würden. Stufe 4.

## Häufig gestellte Fragen

**Wird V in der Produktion verwendet?** V ist vor 1.0 und die Sprache ist stabil, aber Breaking Changes passieren vor dem 1.0-Freeze weiterhin, und die Standardbibliothek wächst danach ohne Brüche. Pinnen Sie eine Version, wenn Sie von einer abhängen, und rechnen Sie damit, ein Changelog zu lesen.

**Worin ist V wirklich gut?** Schnelle Programme mit kleinen Binaries, Code, der lesbar bleibt, und das Aufrufen von C. Wenn ein Projekt ein Kommandozeilenwerkzeug, ein Dienst oder ein Stück Maschinerie ist, das mit einer bestehenden C-Bibliothek sprechen muss, ist V dort am besten.

**Kann ich V für <Ding> verwenden?** Es gibt veb-Apps, Terminal-UIs, Grafikprogramme und Betriebssystemkomponenten, die in V geschrieben sind. Was es noch nicht gibt, ist ein tiefes Paket-Ökosystem: Die Standardbibliothek deckt viel ab, und VPM ist klein, also planen Sie Zeit für den Code ein, den Sie sonst installieren würden.

**Wie lange dauert dieses Buch?** Die Dokumentation von V ist dafür gedacht, an einem Wochenende gelesen zu werden; dieses Buch geht weiter, mit mehr Beispielen und dem Denken dahinter. Jedes Kapitel zu lesen und auszuführen ist ein paar Abende Arbeit, nicht ein paar Stunden.
