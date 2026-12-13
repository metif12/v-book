# Kommentare

Code erklärt sich selbst einmal, für die Person, die ihn schreibt. Kommentare erklären ihn später noch einmal, für jemanden, der ihn unvorbereitet liest. Die Kommentarsyntax von V ist minimal, und die folgenden Konventionen sind die, denen die Standardbibliothek folgt.

## Zeilenkommentare

`//` beginnt einen Kommentar, der bis zum Zeilenende läuft:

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

V hat keinen Blockkommentar. Ein Kommentar, der vier Zeilen lang wäre, ist ein Hinweis darauf, dass der Code umbenannt werden muss oder die Erklärung ins README gehört.

## Dokumentationskommentare

Ein `//`-Kommentar direkt über einer Deklaration ist ihre Dokumentation. `v doc` und `v missdoc` lesen ihn, und Editoren zeigen ihn beim Darüberfahren:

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

Dokumentationskommentare beginnen mit dem Namen des Dings, das sie dokumentieren, in der dritten Person Präsens: „returns", nicht „Return". Sie beschreiben, was der Aufrufer bekommt, nicht wie die Funktion intern funktioniert.

Ein Modul hat einen Dokumentationskommentar, oben in der Datei, nach der `module`-Zeile:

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

Der Modulkommentar steht zwischen der `module`-Zeile und der ersten Deklaration und beschreibt das Modul als Ganzes statt einer einzelnen Funktion.

> **Hinweis**
> In einer Datei mit `module main` ist der Dokumentationskommentar über `fn main` die eigene Beschreibung des Programms, halten Sie ihn also bei einem Satz.

## Unfertige Arbeit markieren

Ein `TODO`- oder `FIXME`-Kommentar ist eine Notiz an den nächsten Leser, und Editoren unterstreichen ihn:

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

Halten Sie sie neben der Zeile, die sie beschreiben, und geben Sie einen Grund an - „TODO: negative Breiten unterstützen (#42)" ist eine Aufgabe, „TODO" ist eine Dekoration.

## Kommentare, die ihren Platz verdienen

Der nützliche Kommentar sagt warum, denn der Code sagt bereits was:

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

Der nächste Leser sieht, dass sich die Verzögerung verdoppelt. Er sieht nicht, dass das Absicht ist.

## Übungen

1. Nehmen Sie einen Kommentar, der den Code wiederholt (`i++ // increment i`), und löschen Sie ihn. Wiederholen Sie das, bis nichts mehr den Code wiederholt.
2. Schreiben Sie einen Dokumentationskommentar für eine Funktion, die Sie früher geschrieben haben, in dem Stil, den `v doc` erwartet.
3. Führen Sie `v doc` auf einem Modul aus, das Ihnen gehört, und prüfen Sie, ob jede exportierte Deklaration einen Kommentar hat.
