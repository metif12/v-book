# The Build and the Assertion

Der größte einzelne Gewinn ist meist der Release-Build:

```bash
v -prod -o bench bench.v
```

Ein zweites, kleineres Stellrad ist der Garbage Collector, gewählt mit `-gc`. Der Standard ist Boehm in seinem Standardmodus; `v help build-c` listet die Varianten:

| Modus | Was die Hilfe sagt |
|---|---|
| (Standard) `-gc boehm` | Der Standard-Garbage-Collector |
| `-gc boehm_full` / `boehm_full_opt` | Vollständige Sammlung, optional optimiert |
| `-gc boehm_incr` / `boehm_incr_opt` | Inkrementell/generationell, optional optimiert |
| `-gc boehm_leak` | Leck-Erkennungsmodus, zum Debuggen |
| `-gc none` | Überhaupt kein Garbage Collector |

Vergleichen Sie die Zahlen, die Sie bekommen, in dieser Reihenfolge, bevor Sie eine Codezeile anfassen:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Eine Assertion behalten

Ein Benchmark, der die falsche Antwort schnell berechnet, ist wertlos. Jedes Beispiel, das zwei Implementierungen vergleicht, endet mit `assert`:

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
