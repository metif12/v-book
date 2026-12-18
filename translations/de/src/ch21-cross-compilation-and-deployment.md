# Cross-Compilation und Deployment

Eine kompilierte Sprache lohnt sich am Ende der Pipeline: Ein Befehl erzeugt eine Binary ohne Runtime, die installiert werden müsste. Dieses Kapitel behandelt das Zielen auf andere Betriebssysteme, das Bauen einer Release-Binary und das Verpacken des Ergebnisses.

Die eine Idee hinter allem hier: V erzeugt C für das *Ziel*, und eine C-Toolchain linkt es. `-os` und `-arch` wählen das Ziel; ob Sie eine ausführbare Datei bekommen, hängt davon ab, ob ein passender Linker verfügbar ist.

## Die Grundlagen

### Für den Host bauen

Ohne Flags schreibt `v file.v` eine ausführbare Datei neben die Quelle, und `-o` sagt, wohin:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

Dass `-o build/app` das Verzeichnis `build/` erzeugt, ist keine Vermutung: V legt den Ausgabepfad an.

### Ein Ziel wählen

`-os` wählt das Betriebssystem und `-arch` die CPU-Architektur:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Die kontinuierlich getesteten Ziele sind `windows`, `linux` und `macos`. `v help build-c` listet den Rest - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` und mehr - aber ihre Unterstützung ändert sich mit der Zeit, die Hilfe-Ausgabe Ihres eigenen `v` ist also maßgeblich.

Vs eigene Releases enthalten native Windows-ARM64-Binaries, sodass der Compiler auch auf dieser Plattform nativ läuft. Das Cross-Kompilieren *zu* einer Architektur unterliegt weiterhin den unten beschriebenen Regeln der Host-Toolchain.

Was tatsächlich passiert, hängt vom Host ab. Ein Programm, das nur reines V verwendet, braucht keine Zielbibliotheken, um Code zu *erzeugen*, aber das abschließende Linken führt trotzdem einen C-Compiler für das Ziel aus. Auf einem Windows-Host mit dem Standard-Compiler stoppt ein Linux-Ziel beim Linken:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Die Meldung ist die Anweisung. Erzeugen Sie C und übergeben Sie es einer Toolchain, die das Ziel kennt:

```bash
v -os linux -o app.c main.v
```

Auf einem Host mit installiertem passendem Cross-Compiler kann derselbe Befehl direkt linken; `-cc` wählt den C-Compiler, und die Umgebungsvariable `VCROSS_COMPILER_NAME` überschreibt für eine Sitzung den Standard-Cross-Compiler (die Hilfe nennt `x86_64-w64-mingw32-gcc` für Windows-Ziele und `clang` für Linux-Ziele).

### Das Pseudo-Ziel `cross`

`-os cross` verlangt portables C statt einer Binary:

```bash
v -os cross -o app.c main.v
```

Der Hilfetext ist dazu präzise: V löst ein zielabhängiges `$if` beim Erzeugen nicht auf; es behält jeden Zweig und gibt die Bedingung als C-Präprozessor-Guard aus. Sie sehen den Effekt in den erzeugten Dateien - ein `-os linux`-Build enthält nur die Literale des Linux-Zweigs, ein `-os cross`-Build enthält alle. Die Guards haben diese Form:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

So wird das Bootstrap-`vc/v.c` erzeugt: eine C-Datei, die der Compiler jeder Plattform fertigstellen kann.

### Plattformspezifischer Code

`$if` ist Kompilierzeit: Für das Ziel wird nur der passende Zweig ausgegeben.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

Der Block ist `v no_run`, weil seine Ausgabe pro Plattform anders ist, aber genau das ist der Punkt: Der Zweig für die falsche Plattform wird nie ausgegeben, ein Cross-Build muss also nie den Registry-Aufruf unter Linux oder den `epoll`-Aufruf unter Windows kompilieren.

## Tiefer gehen

### Produktions-Builds

`-prod` aktiviert Vs Optimierungen und macht die meisten Warnungen zu Fehlern:

```bash
v -prod -o app main.v
```

Die zweite Hälfte ist in der Praxis der nützliche Teil: Eine unbenutzte Variable, die in einem normalen Build nur eine Warnung ist, stoppt einen Produktions-Build, `-prod` dient also zugleich als Qualitätsschranke. Beheben Sie die Warnung, statt sie stumm zu schalten.

Wissenswert, bevor Sie sich darauf verlassen:

- Die Kompilierzeit steigt.
- `-prod` ist ein Build-Flag, kein Laufmodus: erst bauen, dann die Binary ausführen.
- TinyCC ist kein `-prod`-Compiler; V stoppt mit `tcc is not allowed with -prod`.
- Das optimierte C geht weiterhin durch Ihren C-Compiler. Wenn die Toolchain selbst falsch konfiguriert ist, ist der Fehler ein C-Fehler, kein V-Fehler.

### Konfiguration zur Build-Zeit

`-d flag=value` definiert ein Kompilierzeit-Flag, gelesen mit `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

Derselbe Mechanismus treibt `$if`, inklusive Flags, die es nur in manchen Builds gibt. Das Suffix `?` bedeutet „kann undefiniert sein":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Führen Sie es schlicht aus, gibt es `trace off`; `v -d trace run trace.v` gibt `trace on`. Zwei vordefinierte Flags kommen vom Build-Modus: `$if prod` ist in einem `-prod`-Build wahr, und `$if debug` ist in einem `-g`-Build wahr.

### Debug-Builds und Profile

`-g` behält Debug-Informationen und setzt `$if debug`, den Ort für teure Prüfungen:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` gibt `checks enabled` aus; ein schlichter Build gibt `checks disabled` aus. Dieselbe Aufteilung mit `-profile file.txt` zeichnet Zeiten pro Funktion auf - siehe [Kapitel 22](ch22-performance-and-benchmarking.md).

### Backends

Das Standard-Backend ist `c`. `v help build` listet die anderen, und ihre Reife ist unterschiedlich:

- `-b native` kompiliert zu Maschinencode ohne C. Auf einem amd64-Host ist es auf Linux/amd64 beschränkt: Unter Windows stoppt es mit `the amd64 backend currently supports only linux/amd64`.
- `-b js` erzeugt JavaScript für eine JS-Runtime wie Node. Prüfen Sie `v help build-js`, was Ihr Build unterstützt - das Backend ist experimentell und nicht jedes V-Konstrukt übersteht die Reise.

Fürs Deployment bleibt das C-Backend die sichere Wahl: Es erreicht jede Plattform, die V unterstützt, und die Binary ist eine normale native Executable.

### Die Binary ausliefern

Eine Release-Pipeline für ein kleines CLI:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` scheitert, wenn eine Datei Formatierung braucht, und `v vet` meldet verdächtige Konstrukte - beides gute Schranken. Archivieren Sie jede Binary mit einer Prüfsumme und geben Sie den Dateien Namen, die ein Benutzer ohne README installieren kann.

Eine Produktions-V-Binary trägt die V-Runtime in sich; wogegen sie noch linkt, ist die C-Bibliothek des Betriebssystems. Statisches Linken entfernt auch diese Abhängigkeit und ist eine Aufgabe für die C-Toolchain, durchgereicht von V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` und `-ldflags` gehen wörtlich an den C-Compiler. Auf einem musl-basierten Linux können Sie die libc auch mit `-musl` festnageln, was der `$if musl ?`-Zweig in Bibliothekscode prüft.

### Container-Images

Da eine Release-Binary in sich geschlossen ist, ist die Runtime-Stufe trivial. Ein Multi-Stage-Build hält den Compiler aus dem finalen Image heraus:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Assets einbetten

Ein Server, der eine CSS-Datei und ein Favicon braucht, lässt sich leichter ausliefern, wenn sie in der Binary liegen. `v bin2v` verwandelt Dateien in V-Quellcode:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

Die erzeugte Datei hält jede Datei als Konstante:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` verwandelt das Byte-Array zurück in einen `string`. Die erzeugten Konstanten sind privat zu ihrem Modul, erzeugen Sie sie also in dem Modul, das sie verwendet - üblicherweise `main`, wie oben. Die Binary hat dann keine Überraschungen mit dem Arbeitsverzeichnis: Die Assets sind immer da.

### Die Toolchain aktualisieren

`v up` aktualisiert den Compiler auf die neueste Version aus dem V-Repository und prüft dabei das mitgelieferte TinyCC:

```bash
v up
```

Führen Sie es zwischen Releases aus, nicht mitten in einem - ein neuer Compiler kann Warnungen hinzufügen, die ein `-prod`-Build zu Fehlern macht.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Für ein anderes OS linken, ohne Ziel-Toolchain | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` und mit der Ziel-Toolchain bauen, oder auf dem Ziel bauen |
| `-os linux -arch arm64` von einem Windows-Host | Das mitgelieferte Sysroot hat nur x86_64-Runtime-Dateien | Für arm64 auf dem Ziel oder in CI bauen |
| Erwarten, dass `-os` die Binary ausführt | Ein Cross-Build erzeugt eine Datei, die Sie auf dem Host nicht ausführen können | Sie auf dem Ziel (oder einem Emulator) ausführen |
| `-prod` mit dem Standard-TinyCC | `tcc is not allowed with -prod` | gcc oder clang verwenden |
| Plattformabhängige Ausgabe in einem Test | Die erwartete Ausgabe unterscheidet sich pro OS | Plattformzweige mit `$if` testen und pro Zweig assertieren |
| Committen, bevor formatiert wurde | `v fmt -verify` lässt die Pipeline scheitern | `v fmt -w .` ausführen |

## Referenz

| Flag / Befehl | Bedeutung |
|---|---|
| `-o path` | Ausgabepfad; Elternverzeichnisse werden angelegt |
| `-os <os>` | Ziel-Betriebssystem |
| `-os cross` | Portables C, alle `$if`-Zweige als Guards behalten |
| `-arch <arch>` | Ziel-CPU-Architektur |
| `-cc <compiler>` | Zu verwendender C-Compiler |
| `-prod` | Optimierter Build; die meisten Warnungen werden zu Fehlern |
| `-g` | Debug-Build; setzt `$if debug` |
| `-d flag[=value]` | Kompilierzeit-Define, gelesen mit `$d` |
| `-gc <mode>` | Wahl des Garbage Collectors; `-gc none` deaktiviert ihn |
| `-cflags <flag>` | Ein Flag an den C-Compiler übergeben |
| `-ldflags <flag>` | Ein Flag an den Linker übergeben |
| `-musl` / `-glibc` | Die Ziel-libc festnageln |
| `-b <backend>` | `c` (Standard), `native`, `js`, ... |
| `v bin2v` | Dateien als V-Quellcode einbetten |
| `v up` | Den V-Compiler aktualisieren |
| `v fmt -verify .` / `v vet .` | Schranken für Formatierung und Lint |

## Übungen

1. Cross-kompilieren Sie ein „hello, world" für Windows von Ihrer Maschine und prüfen Sie den Binary-Typ mit `file app.exe`.
2. Fügen Sie einem Programm ein `-d version=`-Define hinzu und geben Sie es aus `$d` aus.
3. Schreiben Sie ein Programm, das das OS ausgibt, für das es *kompiliert* wurde, bauen Sie es für zwei Ziele in `.c`-Ausgabe und finden Sie den gewählten Zweig in jeder erzeugten Datei.
