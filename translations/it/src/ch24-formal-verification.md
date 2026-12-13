# Capitolo 24: Verifica Formale e V

## Cos'è la verifica formale

Il testing mostra che una proprietà vale per i casi che hai provato. La verifica
formale mostra che vale per **ogni** esecuzione, ragionando sul programma come
oggetto matematico. Gli ingredienti usuali sono una specifica (precondizioni,
postcondizioni, invarianti), un modello della semantica del programma, e uno
strumento che dimostra che la specifica discende - un type checker, un model
checker, un solver SMT o un proof assistant.

## Dove sta V

V **non ha un verificatore formale**: niente contratti `requires`/`ensures`,
niente invarianti di ciclo, niente integrazione SMT, niente proof assistant. Quello
che ha è un insieme di controlli che eliminano intere classi di bug a tempo di
compilazione - verifica leggera che ottieni senza scrivere una prova:

| Garanzia | Meccanismo |
|---|---|
| Ogni valore ha un tipo | Tipizzazione statica, nessuna conversione implicita |
| Nessun dereference di null | Option `?T` |
| I fallimenti sono gestiti | Result `!T` |
| Gli insiemi chiusi sono gestiti | Tipi sum e `match` esaustivo |
| Nessun use after move (opt-in) | `-ownership` |
| Il codice specifico di un tipo è valido | `$if` con `$compile_error` |
| Invarianti ai confini | `assert` e test |

## Esaustività

Un enum più `match` rende un caso mancante un errore di compilazione:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

Aggiungi una quarta variante e questa funzione smette di compilare finché ogni `match`
non la gestisce. È una prova per costruzione: il compilatore rifiuta il
programma incompleto.

## Option invece di null

Il sistema di tipi forza la gestione del caso mancante:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

Non c'è modo di usare il valore senza decidere cosa significa `none`.

## Guardie a tempo di compilazione

`$if` gira durante la compilazione, e `$compile_error` trasforma una condizione violata
in un fallimento di build - una semplice forma di contratto su codice generico:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## Invarianti con assert

`assert` afferma un invariante che deve valere dove è scritto. È controllato
a runtime (e rimosso nelle build `-prod`), quindi documenta e intercetta bug
ai confini - non dimostra l'invariante.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## Controllo dell'ownership

`v -ownership` è un'analisi statica opt-in che rifiuta l'uso di un valore dopo che
è stato spostato - un use-after-free intercettato a tempo di compilazione:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Vedi [Garbage Collection](ch04-02-garbage-collection.md) per le modalità.

## Progettare per la verifica

- **Rendi irrappresentabili gli stati illegali.** Preferisci un tipo sum a una struct piena
  di flag che possono contraddirsi.
- **Valida al confine, poi fidati del tipo.** Parsa l'input una volta in
  tipi che non possono essere sbagliati.
- **Asserisci ciò che credi.** Un `assert` che non scatta mai è documentazione;
  uno che scatta è un bug trovato presto.
- **Testa proprietà, non solo esempi.** "Per ogni lista, ordinare due volte equivale a
  ordinare una volta" intercetta più di un campione.
- **Attiva i checker che hai** (`-ownership`, `-race` per i test di concorrenza).

## Cosa V non può dimostrare oggi

- Contratti di funzione e invarianti di ciclo.
- L'assenza di overflow intero - l'aritmetica avvolge silenziosamente.
- L'assenza di data race - `-race` rileva le race a runtime, non dimostra
  la loro assenza.
- La terminazione.

## Riferimento

| Vuoi | V ti dà |
|---|---|
| Una proprietà per tutti i valori di un enum | `match` esaustivo |
| Nessun crash da null | `?T` |
| Errori gestiti | `!T` |
| Una precondizione a tempo di compilazione | `$if` + `$compile_error` |
| Un invariante a runtime | `assert` |
| Uno spostamento controllato staticamente | `-ownership` |
| Una race trovata durante i test | `-race` |

## Esercizi

1. Scrivi un `match` su un enum di tre forme e aggiungi una quarta variante - leggi l'errore del compilatore.
2. Scrivi una funzione generica il cui ramo `$else` chiama `$compile_error`, e prova a instanziarla con `bool`.
3. Aggiungi un `assert` a una funzione che calcola un massimo, e spiega quale input lo romperebbe.

## Avanti

[Appendice A: Parole Chiave](appendix-a-keywords.md)
