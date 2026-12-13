# Kapitel 24: Formale Verifikation und V

## Was formale Verifikation ist

Testen zeigt, dass eine Eigenschaft für die Fälle gilt, die Sie ausprobiert haben. Formale Verifikation zeigt, dass sie für **jede** Ausführung gilt, indem sie das Programm als mathematisches Objekt betrachtet. Die üblichen Zutaten sind eine Spezifikation (Vorbedingungen, Nachbedingungen, Invarianten), ein Modell der Semantik des Programms und ein Werkzeug, das beweist, dass die Spezifikation folgt - ein Typechecker, ein Model Checker, ein SMT-Solver oder ein Proof Assistant.

## Wo V steht

V hat **keinen formalen Verifier**: keine `requires`/`ensures`-Verträge, keine Schleifeninvarianten, keine SMT-Integration, keinen Proof Assistant. Was es hat, ist eine Reihe von Prüfungen, die ganze Fehlerklassen zur Kompilierzeit eliminieren - leichte Verifikation, die Sie bekommen, ohne einen Beweis zu schreiben:

| Garantie | Mechanismus |
|---|---|
| Jeder Wert hat einen Typ | Statische Typisierung, keine impliziten Konvertierungen |
| Keine Null-Dereferenzierung | `?T`-Options |
| Fehlschläge werden behandelt | `!T`-Results |
| Geschlossene Mengen werden behandelt | Sum Types und erschöpfendes `match` |
| Keine Verwendung nach dem Move (opt-in) | `-ownership` |
| Typspezifischer Code ist gültig | `$if` mit `$compile_error` |
| Invarianten an Grenzen | `assert` und Tests |

## Vollständigkeit

Ein Enum plus `match` macht aus einem fehlenden Fall einen Kompilierfehler:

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

Fügen Sie eine vierte Variante hinzu, und diese Funktion kompiliert nicht mehr, bis jeder `match` sie behandelt. Das ist ein Beweis durch Konstruktion: Der Compiler lehnt das unvollständige Programm ab.

## Options statt null

Das Typsystem erzwingt, dass der fehlende Fall behandelt wird:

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

Es gibt keinen Weg, den Wert zu verwenden, ohne zu entscheiden, was `none` bedeutet.

## Kompilierzeit-Guards

`$if` läuft während des Kompilierens, und `$compile_error` macht aus einer verletzten Bedingung einen Build-Fehler - eine einfache Form eines Vertrags auf generischem Code:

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

## Invarianten mit assert

`assert` stellt eine Invariante auf, die an ihrer Stelle gelten muss. Sie wird zur Laufzeit geprüft (und in `-prod`-Builds entfernt), sie dokumentiert also und fängt Bugs an Grenzen - sie beweist die Invariante nicht.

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

## Ownership-Prüfung

`v -ownership` ist eine optionale statische Analyse, die die Verwendung eines Werts nach seinem Move ablehnt - ein Use-after-free, gefangen zur Kompilierzeit:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

Siehe [Garbage Collection](ch04-02-garbage-collection.md) für die Modi.

## Für Verifikation entwerfen

- **Machen Sie illegale Zustände nicht darstellbar.** Bevorzugen Sie einen Sum Type gegenüber einem Struct voller Flags, die sich widersprechen können.
- **Validieren Sie an der Grenze, dann vertrauen Sie dem Typ.** Parsen Sie Eingabe einmal in Typen, die nicht falsch sein können.
- **Assertieren Sie, was Sie glauben.** Ein `assert`, das nie feuert, ist Dokumentation; eines, das feuert, ist ein früh gefundener Bug.
- **Testen Sie Eigenschaften, nicht nur Beispiele.** „Für jede Liste gilt: zweimal sortieren gleich einmal sortieren" fängt mehr als eine Stichprobe.
- **Schalten Sie die Prüfer ein, die Sie haben** (`-ownership`, `-race` für Nebenläufigkeitstests).

## Was V heute nicht beweisen kann

- Funktionsverträge und Schleifeninvarianten.
- Die Abwesenheit von Ganzzahlüberlauf - Arithmetik läuft stillschweigend über.
- Data-Race-Freiheit - `-race` findet Races zur Laufzeit, es beweist nicht ihre Abwesenheit.
- Terminierung.

## Referenz

| Sie wollen | V gibt Ihnen |
|---|---|
| Eine Eigenschaft für alle Werte eines Enums | Erschöpfendes `match` |
| Keine Null-Abstürze | `?T` |
| Behandelte Fehler | `!T` |
| Eine Vorbedingung zur Kompilierzeit | `$if` + `$compile_error` |
| Eine Laufzeit-Invariante | `assert` |
| Einen statisch geprüften Move | `-ownership` |
| Ein beim Testen gefundenes Race | `-race` |

## Übungen

1. Schreiben Sie ein `match` über ein Enum mit drei Formen und fügen Sie eine vierte Variante hinzu - lesen Sie den Compilerfehler.
2. Schreiben Sie eine generische Funktion, deren `$else`-Zweig `$compile_error` aufruft, und versuchen Sie, sie mit `bool` zu instanziieren.
3. Fügen Sie einer Funktion, die ein Maximum berechnet, ein `assert` hinzu und erklären Sie, welche Eingabe es brechen würde.

## Weiter

[Anhang A: Schlüsselwörter](appendix-a-keywords.md)
