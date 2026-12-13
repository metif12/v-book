# Prestazioni e Benchmarking

Ottimizza ciò che hai misurato, e fermati quando la misura dice che puoi
fermarti. Questo capitolo mostra come misurare un programma V, cosa puntano di solito
i numeri, e quali cambiamenti valgono quasi sempre la pena.

Due regole lo attraversano. Primo, un programma più veloce deve comunque calcolare la stessa
risposta - ogni benchmark qui mantiene la sua asserzione. Secondo, un numero da una sola
esecuzione è rumore: i tempi variano con la macchina, la build e il meteo, quindi il
libro non ti promette mai uno speed-up specifico, solo un modo di trovare il tuo.

## Le basi

### Un micro-benchmark

Un cronometro, un ciclo, e abbastanza iterazioni che il rumore del timer sparisca:

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` avvia un orologio, e `sw.elapsed()` restituisce un
`time.Duration` con gli accessor `nanoseconds()`, `microseconds()` e `milliseconds()`. Il blocco è `v no_run` perché il suo output sono dati di timing - eseguilo
tu, diverse volte.

Eseguilo più volte e prendi il numero migliore invece della media: il rumore
aggiunge sempre tempo, quindi il minimo è il più vicino alla verità.

### La build conta più del codice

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

### Mantieni un'asserzione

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

## Approfondimento

### Dove va di solito il tempo

Quattro cose spiegano la maggior parte dei percorsi lenti in un programma V:

1. **Allocazione in un ciclo.** Ogni `s += 'x'`, ogni letterale array dentro un
   ciclo, e le interpolazioni di stringhe che il compilatore segnala allocano.
2. **Una copia passata per errore.** Una struct grande passata senza `&` viene copiata
   a ogni chiamata.
3. **Una ricerca lineare che potrebbe essere una lookup.** Una chiave di mappa è una ricerca
   hash; una scansione di slice è `O(n)`.
4. **Una collezione ricostruita a ogni uso.** Ordinare la stessa slice due volte,
   riparsare lo stesso file.

### Stringhe: `+=` versus `strings.Builder`

`slow += part` può allocare un nuovo buffer e copiare i vecchi contenuti a ogni
iterazione. `strings.Builder` fa crescere invece un unico buffer:

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` prende una capacità iniziale, `write_string` aggiunge,
e `str()` restituisce la stringa finita. La stessa forma vale per gli array.

### Slice e capacità

Un array cresce riallocando e copiando quando esaurisce la capacità. Riservare
in anticipo trasforma molte piccole riallocazioni in una:

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` è quanti elementi sono memorizzati; `cap` è quanti ci stanno prima che il
buffer debba crescere. `[]T{cap: n}` riserva senza cambiare `len`. Usalo quando la
dimensione finale è nota - costruire una lista di 10 000 record dovrebbe riservare 10 000.

### Riferimenti invece di copie

Una struct di qualche decina di byte è economica da copiare; una struct che contiene
un array, una mappa o una stringa lunga no. Passare un riferimento tiene la chiamata
economica senza rinunciare all'immutabilità:

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` è di sola lettura: il chiamato non può cambiare il valore del chiamante,
quindi la copia sparisce senza il rischio di mutabilità. Un receiver `mut` è l'altra
metà - è anch'esso passato per riferimento, ecco perché `add` non copia la slice a
ogni chiamata.

### Prima l'algoritmo

Una ricerca in mappa sostituisce una scansione lineare quando la collezione è grande:

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

La versione con mappa paga per costruire la mappa una volta e poi risponde in tempo
costante; quella lineare paga per ogni query. Per una ricerca la scansione vince, per molte
vince la mappa - che è esattamente il tipo di decisione che una misura,
non un'intuizione, dovrebbe risolvere.

### Lascia aiutare il compilatore

`-warn-about-allocs` avvisa delle allocazioni che il sorgente non mostra:
inizializzazione di array, interpolazione di stringhe, concatenazione di stringhe, cast a
interfacce, e locali spostate sull'heap perché il loro indirizzo sfugge:

```bash
v -warn-about-allocs main.v
```

Leggi la lista una volta prima di una release; ogni avviso nomina una riga e un
genere (`allocation (array initialization)`, `allocation (string interpolation)`),
e molti sono innocui. Il punto è vedere quelli dentro i cicli.

`-profile file.txt` scrive un profilo per funzione dopo che il programma è girato. Ogni
riga ha il numero di chiamate, il tempo totale, la media per chiamata e il nome della
funzione, ordinati per nome:

```bash
v -profile profile.txt main.v
```

Leggilo per tempo totale, non per media: la funzione che ha consumato più
tempo complessivo è quella su cui vale lavorare. Il profiler non è thread-safe, quindi
tratta con sospetto i profili di programmi concorrenti. `-profile -` scrive su stdout,
e `-profile-fns a,b` limita il report a funzioni selezionate e ai loro chiamati.

### Attributi che aiutano - con cautela

Due attributi vale la pena conoscerli:

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` chiede al compilatore di inlineare una funzione piccola.
`@[direct_array_access]` disattiva il controllo dei limiti dentro quella funzione,
ecco perché dovrebbe contenere solo codice che dimostrabilmente resta in intervallo. Il
flag `-no-bounds-checking` del compilatore fa lo stesso globalmente, e il testo di
help nota che l'impatto sulle prestazioni del controllo dei limiti è di solito sotto
il 3% - quindi è un ultimo ricorso dopo la profilazione, non una prima mossa.

### Fare benchmark onestamente

- Scalda, poi misura: le prime iterazioni pagano cache e setup pigro.
- Fissa l'input; un benchmark che cambia i suoi dati tra un'esecuzione e l'altra misura i dati.
- Cronometra il lavoro, non il setup: avvia il cronometro dopo aver costruito l'input.
- Confronta la stessa modalità di build e la stessa macchina.
- Mantieni l'asserzione nel programma cronometrato.
- Se un cambiamento non emerge oltre il rumore, non è avvenuto.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Cronometrare una build di debug | I numeri descrivono il binario sbagliato | Confronta build `-prod` |
| Una sola esecuzione, un solo numero | Il rumore decide il "vincitore" | Esegui più volte, prendi il migliore |
| Includere il setup nella regione cronometrata | Il parsing fa sembrare minuscolo il codice sotto test | Avvia il cronometro dopo il setup |
| Benchmark senza un'asserzione | Risposte veloci e sbagliate | `assert` il risultato |
| `arr.len` usato come capacità | Riallocazioni che non ti aspettavi | Riserva con `[]T{cap: n}` |
| Ottimizzare prima di profilare | Tempo speso su codice freddo | `-profile`, poi lavora sulla cima |
| `-prod` con TinyCC | `tcc is not allowed with -prod` | Usa gcc o clang |
| `@[direct_array_access]` su codice non sicuro | L'accesso fuori intervallo non viene più intercettato | Verifica tu gli indici |

## Riferimento

| Elemento | Significato |
|---|---|
| `time.new_stopwatch()` | Avvia un timer |
| `sw.elapsed()` | Un `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | Accessor della durata |
| `strings.new_builder(cap)` | Buffer di stringa crescibile |
| `b.write_string(s)` / `b.str()` | Aggiungi / finisci |
| `[]T{cap: n}` | Array con capacità riservata |
| `-prod` | Build di release |
| `-gc none` | Nessun garbage collector |
| `-profile file.txt` | Profilo per funzione |
| `-profile-fns a,b` | Limita la profilazione alle funzioni |
| `-warn-about-allocs` | Avvisa dove il codice alloca |
| `-no-bounds-checking` | Disabilita i controlli dei limiti globalmente |
| `@[inline]` | Suggerisce l'inlining |
| `@[direct_array_access]` | Nessun controllo dei limiti in quella funzione |

## Esercizi

1. Fai il benchmark di una ricerca lineare in slice, poi dello stesso lavoro con una mappa, e
   confronta - a quale dimensione dell'input vince la mappa?
2. Riscrivi un ciclo `s += part` con `strings.Builder` e conferma che il risultato è
   identico con un `assert`.
3. Esegui `v -profile out.txt` su un tuo programma e nomina le tre
   funzioni con il tempo totale più alto.
