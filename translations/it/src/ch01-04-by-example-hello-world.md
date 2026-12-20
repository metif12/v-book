# Ciao, Mondo

Ogni programma V inizia da qualche parte. Questa pagina è l'intero rituale, per esempio -
vedi [Ciao, Mondo!](ch01-02-hello-world.md) per la prosa.

## Il programma più piccolo

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` è il punto di ingresso, e `println` scrive una riga sullo standard output.

## Valori nella riga

L'interpolazione delle stringhe usa `${...}` dentro gli apici singoli:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Commenti

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Le istruzioni vengono eseguite in ordine

Le graffe raggruppano le istruzioni, non ci sono punti e virgola, e `main` le esegue
dall'alto verso il basso:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Avanti

Continua con [Capitolo 2: Costruire un Progetto](ch02-building-a-project.md), oppure
leggi [Capitolo 1: Per Iniziare](ch01-getting-started.md) per la storia completa.
