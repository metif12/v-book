# Hallo, Welt

Jedes V-Programm fängt irgendwo an. Diese Seite ist der ganze Ritus, am
Beispiel - die Erklärung steht in [Hallo, Welt!](ch01-02-hello-world.md).

## Das kleinste Programm

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` ist der Einstiegspunkt, und `println` schreibt eine Zeile auf die
Standardausgabe.

## Werte in der Zeile

String-Interpolation nutzt `${...}` in einfachen Anführungszeichen:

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

## Kommentare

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

## Anweisungen laufen der Reihe nach

Geschweifte Klammern gruppieren Anweisungen, es gibt keine Semikolons, und
`main` führt sie von oben nach unten aus:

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

## Weiter

Weiter mit [Kapitel 2: Ein Projekt aufbauen](ch02-building-a-project.md), oder
lesen Sie [Kapitel 1: Erste Schritte](ch01-getting-started.md) für die
vollständige Geschichte.
