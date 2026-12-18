# Anhang I: Eine Geschichte von V

Man vertraut einer Sprache leichter, wenn man weiß, woher sie kommt. Dieser
Anhang folgt V von einem Nebenprojekt im Jahr 2019 bis zur 0.5-Serie und
erklärt die Entscheidungen, die die Sprache geprägt haben, die Sie gelernt
haben - und die Gründe dahinter.

## Vor V: Volt

V entstand aus [Volt](https://volt-app.com/), einem Desktop-Client für
Messaging-Dienste, den Alexander Medvednikov baute. Ihn in den damals
verfügbaren Sprachen zu schreiben bedeutete, gegen ihre Build-Systeme,
Runtimes und Zeremonie zu kämpfen, also begann er, eine Sprache zu entwerfen,
die zur Aufgabe passte: klein, schnell zu kompilieren, standardmäßig sicher
und in der Lage, mit C zu sprechen. V war ursprünglich für den persönlichen
Gebrauch gedacht; nachdem das Projekt öffentlich erwähnt wurde und das
Interesse wuchs, wurde es geöffnet (siehe den
[Wikipedia-Artikel](https://en.wikipedia.org/wiki/V_(programming_language))).

Die erklärten Vorbilder der Sprache sind zuerst Go, dann Oberon, Swift, Rust,
Kotlin und Python. Wenn Sie Go kennen, wird Ihnen vieles an V vertraut
vorkommen - der [Vergleich](https://vlang.io/compare) auf der Website handelt
davon, wo V sich bewusst unterscheidet.

## Die öffentliche Veröffentlichung

Das Repository `vlang/v` wurde am **8. Februar 2019** erstellt. Das erste
öffentliche Release, **v0.0.12**, kam am **20. Juni 2019** unter der
MIT-Lizenz heraus, mit einem Compiler, der sich bereits selbst kompilieren
konnte.

Die ersten Monate legten das Muster fest, das bis heute gilt: eine kleine
Sprache, ein selbst gehosteter Compiler und ein schneller Release-Rhythmus.
Das Changelog hält fest, dass mit **0.1.7** (27. Juni 2019) aller C-Code im
Compiler und in `vlib` durch V ersetzt worden war, der offizielle Formatter
`vfmt` aktiviert wurde und CI prüfte, dass V sich selbst kompilieren und
seine Tests bestehen konnte. **0.1.9** brachte Windows-Unterstützung über
MinGW-w64.

## Eine Zeitleiste

| Datum | Meilenstein |
|---|---|
| 2019-02-08 | `vlang/v`-Repository erstellt |
| 2019-06-20 | erstes öffentliches Release (v0.0.12) |
| 2019-06/07 | 0.1.x - Self-Hosting, `vfmt`, CI, Windows über MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - Generics, GC-Optionen, Maps mit Nicht-String-Schlüsseln, iOS/Android |
| 2023-07-01 | 0.4 - Coroutinen, Option als First-Class-Typ, anonyme Structs |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - ein großes Release |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - der V3-Compiler ist der Standard |

Die Daten stammen aus den GitHub-Releases; die Merkmalsnotizen aus der
`CHANGELOG.md` des V-Repositorys, die jedes Release bis zurück zu 0.1.7
verzeichnet.

## Entscheidungen und ihre Gründe

### Nach C kompilieren

Vs Haupt-Backend gibt lesbares C aus und überlässt dem C-Compiler des Systems
die Optimierung. Diese eine Entscheidung erkauft Portabilität auf jede
Plattform, die eine C-Toolchain unterstützt, die Wiederverwendung
jahrzehntelanger Compilerarbeit, C-Interop ohne Brücke und einfaches Debugging
- Sie können den erzeugten Code lesen. Native Backends (`-b native`, amd64 und
arm64) und ein JavaScript/WASM-Weg wuchsen daneben, nicht an seiner Stelle.

### Kein null, keine Exceptions

V hat kein null außerhalb von `unsafe` und keine Exceptions. Ein fehlender
Wert ist `?T` (Option), ein Fehlschlag ist `!T` (Result), und der Compiler
verlangt, dass beides behandelt wird. Der Grund ist lokale
Nachvollziehbarkeit: Eine Funktionssignatur sagt, was fehlschlagen kann, und
nichts wickelt den Stack hinter Ihrem Rücken ab. Kapitel 9 lehrt dieses
Modell.

### Standardmäßig unveränderlich

Variablen, Structs und Funktionsargumente sind unveränderlich, sofern sie
nicht mit `mut` markiert sind. Der Preis ist ein Schlüsselwort; der Nutzen
ist, dass sich der größte Teil des Programms nicht unter Ihnen ändern kann -
das macht große Codebasen wartbarer und Nebenläufigkeit weniger
beängstigend.

### Speicherverwaltung als Spektrum

Statt ein Speichermodell zu wählen, lässt V Sie auf einem Spektrum wandern:
der standardmäßige Tracing-GC für Bequemlichkeit, `-autofree`, damit der
Compiler Freigaben einfügt (noch experimentell), `-gc none` für manuelle
Kontrolle, `-prealloc` für Arenas und die optionale `-ownership`-Prüfung für
Rust-ähnliche Move-Prüfung. Der Grund ist, dass ein CLI-Werkzeug, ein
Webserver und ein Kernel unterschiedliche Bedürfnisse haben. Kapitel 18
behandelt jeden Modus.

### Eine kleine Sprache mit einem Stil

`vfmt` ist der offizielle Formatter, und es gibt genau einen Stil. Eine
kleine Sprache plus ein Format bedeuten, dass Code von Fremden vertraut
aussieht - das Wartbarkeitsziel der Homepage, ausgedrückt als Werkzeug.

### Der V3-Compiler

Die größte Entscheidung der letzten Zeit war, Frontend und Checker des
Compilers als **V3** neu zu schreiben. Das Motiv waren Geschwindigkeit und
Speicher: Die Ankündigungen des Projekts aus dem Jahr 2026 berichteten von
einem flachen AST, der etwa 15-mal weniger RAM benötigt, und dann von einem
Compiler, der sich selbst, veb, die Grafikbibliotheken und einen wachsenden
Anteil der Testsuite bauen konnte. V3 wurde im August 2026 unter Linux und
macOS zum Standard und im September 2026 unter jedem Betriebssystem. V 0.5.3
lieferte ihn als einzigen Compiler aus und entfernte den
Kompatibilitäts-Fallback aus 0.5.2 und das Flag `-new-compiler`.

### Werkzeuge als Teil der Sprache

V liefert seinen Formatter, Test-Runner, Dokumentationsgenerator, Profiler,
Paketmanager und Language Server (VLS, in V geschrieben) mit. Die 0.5-Serie
fügte Werkzeuge für Coding-Agenten hinzu: Der Compiler spricht das Model
Context Protocol (`v mcp`) und liefert Agent Skills mit (`v skills`).
Kapitel 19 behandelt beides.

## Die Menschen

V wurde von **Alexander Medvednikov** (`medvednikov` auf GitHub) erschaffen
und wird von ihm geleitet. Es ist kein Ein-Personen-Projekt: GitHub zählte
Ende 2026 **397 Beitragende** zum Haupt-Repository, aus vielen Ländern. Nach
der Zahl der Commits waren `spytheman`, `yuyi98`, `felipensp`,
`joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456` und `kbkpbot` am
aktivsten - Maintainer des Compilers, der Standardbibliothek und der
Werkzeuge.

Rund um das Repository gibt es eine Community, die Dokumentation schreibt,
die Website und dieses Buch übersetzt, Fehler meldet und Fragen beantwortet.
Das offizielle Maskottchen ist **Veasel** - ein V-förmiges Wiesel (der Name
kombiniert V mit dem englischen *weasel*).

## Die Community

Entwicklung, Fragen und Design-Diskussionen finden offen statt: GitHub Issues
und Pull Requests, GitHub Discussions und der Discord-Server
(`discord.gg/vlang`) mit Kanälen für den Compiler, die Syntax, Ideen, das
Web-Framework und jedes Backend. Vorträge und Artikel stellen V seit 2019 auf
Konferenzen und in Printmedien vor; seit 2025 erscheint das Projekt im
TIOBE-Index.

## Quellen

- [V (Programmiersprache)](https://en.wikipedia.org/wiki/V_(programming_language))
  bei Wikipedia (Text unter CC BY-SA 4.0; hier für Fakten genutzt, nicht zitiert)
- Das Repository [`vlang/v`](https://github.com/vlang/v): Erstellungsdatum,
  Releases, Beitragende und Commit-Historie
- Die `CHANGELOG.md`, `ROADMAP.md` und `doc/docs.md` des V-Repositorys
- Der Discord-Server der V Language (`discord.gg/vlang`), `#announcements`
  (gelesen im Dezember 2026; hier ohne Benutzernamen zusammengefasst)
- [vlang.io](https://vlang.io) und [docs.vlang.io](https://docs.vlang.io)

Der Compiler ist die letzte Instanz dafür, was V ist; dieser Anhang erzählt
die Geschichte, wie es dazu kam.
