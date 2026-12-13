# Commenti

Il codice si spiega una volta, alla persona che lo scrive. I commenti lo spiegano di nuovo più tardi, a chi lo legge a freddo. La sintassi dei commenti di V è minimale, e le convenzioni qui sotto sono quelle che segue la libreria standard.

## Commenti di riga

`//` inizia un commento che arriva fino alla fine della riga:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V non ha commenti di blocco. Un commento che occuperebbe quattro righe è un indizio che il codice va rinominato, o che la spiegazione appartiene al README.

## Commenti di documentazione

Un commento `//` messo direttamente sopra una dichiarazione è la sua documentazione. Lo leggono `v doc` e `v missdoc`, ed è ciò che gli editor mostrano al passaggio del mouse:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

I commenti di documentazione iniziano con il nome della cosa che documentano, in terza persona presente: "returns", non "Return". Descrivono ciò che il chiamante ottiene, non come funziona la funzione dentro.

Un modulo ha un solo commento di documentazione, in cima al file, dopo la riga `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

Il commento del modulo sta tra la riga `module` e la prima dichiarazione, e descrive il modulo nel suo insieme più che una singola funzione.

> **Nota**
> In un file `module main` il commento di documentazione sopra `fn main` è la descrizione del programma stesso, quindi tienilo a una sola frase.

## Marcare il lavoro incompiuto

Un commento `TODO` o `FIXME` è una nota per il prossimo lettore, e gli editor la sottolineano:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

Tienili accanto alla riga che descrivono, e includi un motivo — "TODO: support negative widths (#42)" è un compito, "TODO" è una decorazione.

## Commenti che si guadagnano il posto

Il commento utile dice perché, dato che il codice dice già cosa:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

Il prossimo lettore può vedere che il ritardo raddoppia. Non può vedere che è deliberato.

## Esercizi

1. Prendi un commento che ripete il codice (`i++ // increment i`) ed eliminalo. Ripeti finché nulla ripete il codice.
2. Scrivi un commento di documentazione per una funzione che hai scritto prima, nello stile che `v doc` si aspetta.
3. Esegui `v doc` su un modulo tuo e controlla che ogni dichiarazione esportata abbia un commento.
