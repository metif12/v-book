# Maps

Eine Map ist eine Sammlung von Schlüssel/Wert-Paaren: Jeder Schlüssel kommt einmal vor, und ein Schlüssel nachzuschlagen ist schnell, egal wie viele Einträge die Map hält. Der Typ ist `map[K]V`, wobei `K` der Schlüsseltyp und `V` der Werttyp ist.

Maps sind das richtige Werkzeug, wenn Sie Dinge zählen, Dinge gruppieren oder sich etwas unter einem Namen merken. Ihre Iterationsreihenfolge ist ein Detail, auf das Sie nicht bauen sollten, und diese eine Tatsache verursacht mehr Bugs als alles andere an ihnen zusammen.

## Die Grundlagen

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

Die erste Zeile erzeugt eine leere Map. Zuweisung fügt ein oder ersetzt, `.len` zählt Einträge, und einen Schlüssel zu lesen, der nie gesetzt wurde, liefert den Nullwert von `V` - hier `0`. Dieses letzte Verhalten ist Absicht: Es erlaubt, einen Zähler als `m[k]++` ohne vorherige Prüfung zu schreiben.

Ein Literal füllt eine Map in einem Ausdruck:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### Existierte der Schlüssel?

Der Nullwert macht einen fehlenden Schlüssel von einer gespeicherten Null ununterscheidbar. Wenn das zählt, prüfen Sie die Zugehörigkeit mit `in` oder lesen Sie mit `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` würde paniken - `V panic: map key does not exist` - weil `!` behauptet, der Schlüssel sei vorhanden. Verwenden Sie `or`, wenn Abwesenheit normal ist, und `!` nur, wenn Abwesenheit ein Bug ist, von dem Sie hören wollen.

### Schreiben

Schreiben braucht `mut`. Die Zuweisung an einen vorhandenen Schlüssel ersetzt seinen Wert:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iterieren

Eine Map-Iteration liefert einen Schlüssel und einen Wert. Sie müssen beide deklarieren - verwenden Sie `_` für das, was Sie nicht brauchen:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` ist ein Kompilierfehler: `declare a key and a value variable when ranging a map`.

**Verlassen Sie sich nicht auf die Iterationsreihenfolge.** Vs Dokumentation beschreibt derzeit die Einfügereihenfolge, aber diese Garantie darf ausdrücklich ändern, bauen Sie also nie Logik darauf, welcher Schlüssel zuerst kommt. Wenn die Ausgabe stabil sein muss, sammeln Sie die Schlüssel und sortieren Sie sie:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Löschen und Leeren

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Werte jedes Typs

Ein Map-Wert kann selbst eine Collection sein, so werden Gruppieren und Zählen üblicherweise geschrieben:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` liest bei einem fehlenden Schlüssel als leeres Array, und `<<` füllt es dann - der Eintrag wird durch das Schreiben erzeugt. Verschachtelte Maps verhalten sich beim Schreiben genauso:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Ein Lesen eines fehlenden verschachtelten Schlüssels liefert weiterhin den Nullwert, `m['missing']['x']` ist also `0`; nur ein Schreiben erzeugt die innere Map.

## Maps sind Referenzen

Eine Map-Variable zeigt auf geteilte Daten, und V 0.5.3 lässt Sie diese Referenz nicht per Zuweisung kopieren:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Verwenden Sie `.clone()` für eine unabhängige Kopie oder übergeben Sie die Map an eine Funktion:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Eine in einem Struct gespeicherte Map wird mit jedem geteilt, der das Feld liest:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Schlüssel

Unterstützte Schlüsseltypen sind unter anderem Strings, Ganzzahlen, Booleans, Runes, Enums und Floats:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Ein Struct ist kein unterstützter Schlüsseltyp: `map key type 'Key' not supported`. Arrays werden in 0.5.3 als Schlüssel akzeptiert, aber sie hashen nach Identität statt nach Inhalt - unter `[1, 2]` zu speichern und ein frisches `[1, 2]`-Literal nachzuschlagen findet den Eintrag nicht. Verwenden Sie stattdessen einen String-, Ganzzahl- oder Enum-Schlüssel.

## Tiefer gehen

- **Reihenfolge ist ein Detail, auf das Sie sich nicht verlassen sollten.** Heute folgt sie der Einfügung, aber die Dokumentation erlaubt Änderungen; behandeln Sie jede Reihenfolge als Zufall.
- **`keys()` und `values()` folgen der Iterationsreihenfolge der Map**, auf die Sie sich nicht verlassen sollten; sortieren Sie sie, bevor Sie sie für die Ausgabe verwenden.
- **Gleichheit vergleicht Inhalte.** `m == n` ist wahr, wenn beide Maps dieselben Schlüssel und Werte haben, auch verschachtelte Werte:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Während der Iteration zu löschen oder einzufügen** geht leicht schief. Sammeln Sie zuerst die Schlüssel und löschen oder aktualisieren Sie dann.
- **`for k, mut v in m` bearbeitet die Werte an Ort und Stelle**, praktisch zum Normalisieren einer Map:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **Ein Map-Lookup ist ein Hash-Lookup.** Die durchschnittlichen Kosten wachsen nicht mit der Anzahl der Einträge, deshalb schlagen Maps das Durchsuchen eines Arrays nach Zugehörigkeit.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` oder `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()` oder sie an eine Funktion übergeben |
| Auf die Map-Iterationsreihenfolge verlassen | Die Dokumentation erlaubt Änderungen der Reihenfolge | Zuerst die Schlüssel sortieren |
| Einen fehlenden Schlüssel als Fehler behandeln | Sie bekommen den Nullwert, oder einen Panic mit `!` | `in` oder `or` verwenden |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` verwenden |
| Struct als Schlüssel | `map key type 'Key' not supported` | Einen String oder ein Enum verwenden |
| Array als Schlüssel und Inhaltsgleichheit erwarten | Lookup geht nach Identität; ein frisches Literal verfehlt | Einen String-Schlüssel verwenden |
| In eine Map ohne `mut` schreiben | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Referenz

| Form | Bedeutung |
|---|---|
| `map[K]V{}` | Leere Map |
| `{'a': 1, 'b': 2}` | Literal (Typ abgeleitet) |
| `m[k]` | Lesen, Nullwert wenn fehlend |
| `m[k] = v` | Einfügen oder ersetzen (braucht `mut`) |
| `m[k]++` | Erhöhen, von null aus |
| `k in m`, `k !in m` | Zugehörigkeit |
| `m[k] or { default }` | Lesen mit Fallback |
| `m[k]!` | Lesen, Panic wenn fehlend |
| `m.len` | Anzahl der Einträge |
| `m.delete(k)`, `m.clear()` | Einen / alle entfernen |
| `m.keys()`, `m.values()` | Schlüssel / Werte (nicht auf die Reihenfolge verlassen) |
| `m.clone()` | Unabhängige Kopie |
| `m == n` | Inhaltsgleichheit |
| `for k, v in m`, `for k, mut v in m` | Iterieren (nicht auf die Reihenfolge verlassen) |

## Übungen

1. Schreiben Sie `fn invert(m map[string]int) map[int]string`.
2. Schreiben Sie eine Funktion, die das häufigste Wort in einem Slice von Strings meldet.
3. Sagen Sie voraus, was `map[[]int]bool` tut, wenn Sie unter einem Array speichern und ein gleiches Literal nachschlagen, prüfen Sie es dann und erklären Sie das Ergebnis.

## Weiter

[Strings](ch08-03-strings.md)
