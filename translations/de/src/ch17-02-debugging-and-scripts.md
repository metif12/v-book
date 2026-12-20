# Debuggen und Skripte

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Diagnose: v doctor und v env

`v doctor` gibt die Details aus, die ein Bug-Bericht braucht: die Compilerversion, den Git-Zustand, die Umgebung und die gefundene C-Toolchain. Es meldet auch eine `vlib`, die nicht zur `v`-Executable gehört, oder einen Checkout, der nicht am Commit steht, aus dem V gebaut wurde.

```bash
v doctor
```

`v env` gibt die Einstellungen aus, die der Compiler verwendet, eine pro Zeile, mit dem Wert, auf den V zurückfallen würde, wenn eine Variable nicht gesetzt ist - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Ein Name allein liefert nur seinen Wert, was eine Shell-Substitution will, und `-json` liefert alle als ein Objekt:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Coverage

Coverage ist ein zweistufiger Prozess: mit `-coverage` kompilieren, ausführen, dann die Zähler lesen.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Löschen Sie das Coverage-Verzeichnis zwischen Läufen: Die Zähler werden angehängt, ein veraltetes meldet also Coverage, die es nicht mehr gibt. `-no-skip-unused` ist manchmal nötig, damit Funktionen, die nur über Reflexion erreichbar sind, einkompiliert und gezählt werden.

## Einen Compilerfehler verkleinern

`v reduce` minimiert ein fehlschlagendes Programm auf den kleinsten Quellcode, der den Fehler noch reproduziert:

```bash
v reduce -m 'unknown function' bad.v
```

Ohne `-m` sucht es nur nach einem C-Kompilierfehler, ein Checker-Fehler braucht also seinen Text. Das Ergebnis landet in `rpdc_<file>.v` im aktuellen Ordner. Kombinieren Sie es mit `v bug`, das ein vorausgefülltes Issue auf GitHub öffnet, damit der Bericht einen minimalen Reproduzierer trägt statt der Datei, an der Sie gerade zufällig gearbeitet haben.

## Zeitmessen und Wiederholen

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` ist die Antwort, wenn Sie sich fragen, welcher von zwei Befehlen tatsächlich billiger ist. `v repeat` führt einen Befehl mehrmals aus und meldet Mittelwert und Streuung, mit `-w` Aufwärmläufen, `-s` Serien und `-m`/`-f` Regressionsgrenzen für CI. `v retry` ist für instabile Netzaufrufe oder einen belegten Port; `-r` und `-t` ändern seine Grenzen, und `--` vor dem Befehl hält dessen eigene Flags aus Vs Parser heraus.

## Profiling

Profiling ist ein Build-Flag statt eines Befehls. `-profile` instrumentiert das Programm, schreibt beim Beenden ein Profil, und `-prof` ist die kürzere Schreibweise:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Der Bericht hat fünf Spalten: Aufrufanzahl, Gesamtzeit, exklusive Zeit, Durchschnittszeit und den Funktionsnamen. Die Spalte der exklusiven Zeit zeigt, wo das Programm tatsächlich seine Zeit verbringt, und nach ihr sollten Sie sortieren:

```bash
sort -n -k3 profile.txt | tail
```

Nützliche Begleiter:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Für eine schnelle Messung reicht oft eine Stoppuhr im Programm - [Performance und Benchmarking](ch19-performance-and-benchmarking.md) hat das Muster.

