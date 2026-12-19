# The Build and the Assertion

Il guadagno singolo più grande è di solito la build di release:

```bash
v -prod -o bench bench.v
```

Una seconda manopola, più piccola, è il garbage collector, scelto con `-gc`. Il
default è Boehm nella sua modalità standard; `v help build-c` elenca le varianti:

| Modalità | Cosa dice l'help |
|---|---|
| (predefinito) `-gc boehm` | Il garbage collector predefinito |
| `-gc boehm_full` / `boehm_full_opt` | Collezione completa, opzionalmente ottimizzata |
| `-gc boehm_incr` / `boehm_incr_opt` | Incrementale/generazionale, opzionalmente ottimizzata |
| `-gc boehm_leak` | Modalità rilevamento perdite, per il debug |
| `-gc none` | Nessun garbage collector |

Confronta i numeri che ottieni, in quell'ordine, prima di toccare una riga di codice:

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## Mantieni un'asserzione

Un benchmark che calcola la risposta sbagliata in fretta non vale nulla. Ogni
esempio che confronta due implementazioni termina con `assert`:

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
