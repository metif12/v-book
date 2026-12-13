# Arrays

Arrays sind das Arbeitspferd unter den Collections in V. Ein Array ist eine zusammenhängende, wachsende Sequenz von Werten eines Typs, geschrieben `[]T` - und es ist der Typ, den Sie für fast jede Liste in einem Programm verwenden werden. Diese Seite behandelt das dynamische Array, das Array fester Größe, Slices und die Methoden, die die Arbeit damit angenehm machen.

## Die Grundlagen

Ein Array-Literal listet seine Elemente in eckigen Klammern. `<<` hängt an, `.len` zählt, und `[i]` liest ein Element:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

Der Typ lässt sich immer ausschreiben: `[]int`, `[]string`, `[][]f64` (ein Array von Arrays). Der Elementtyp wird aus dem Literal oder aus den Werten abgeleitet, die Sie anhängen.

### Mit einer Größe erzeugen

`[]T{len: n}` erzeugt `n` Nullwerte, `init:` füllt sie, und `cap:` reserviert Platz, ohne die Länge zu ändern:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Bereichsprüfung

Die Indizierung wird geprüft. Über das Ende hinaus zu lesen oder zu schreiben panikt, statt irgendetwas anzufassen, das zufällig im Speicher liegt:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Dieser Panic ist der Punkt: Ein Index außerhalb des Bereichs ist ein lauter Bug, kein stiller.

### Iterieren

`for v in a` liefert Werte, `for i, v in a` liefert auch den Index, und `for mut v in a` liefert eine veränderliche Referenz auf jedes Element:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slices

Ein Slice ist eine Sicht auf die Elemente eines Arrays, geschrieben mit einem Bereich:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

Der Anfang ist inklusiv und das Ende exklusiv, `data[1..4]` enthält also die Elemente 1, 2 und 3. `a[n]` lässt die ersten `n` weg, und `..n` stoppt bei `n`.

### Negative Indizes und das `#`-Gate

Einfache Indizierung lehnt negative Zahlen ab (`error: negative index -1`). Ein `#` zwischen Array und Klammer aktiviert die Form vom Ende her:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` ist das letzte Element, `a#[-3..]` die letzten drei, und `a#[..-3]` lässt die letzten drei weg. Auf einem Slice klemmt die `#`-Form außerdem: `a#[20..30]` auf einem Array mit 10 Elementen ist ein leeres Array, kein Panic.

### Slices teilen den Speicher

Ein Slice zeigt in den Puffer des Eltern-Arrays. Durch ihn zu schreiben schreibt das Eltern-Array:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` hat `a[1]` geändert. Anhängen ist anders: `s << 6` lässt den Slice wachsen, was zuerst den dahinterliegenden Speicher klont, `a` bleibt also unberührt. Der `unsafe`-Block ist nur da, um das Beispiel ruhig zu halten - V gibt einen Hinweis aus, wenn ein Slice von einem veränderlichen Array (oder in eine veränderliche Variable) genommen wird, weil ein späteres Anhängen klonen wird. Verwenden Sie `.clone()`, wenn Sie von Anfang an eine unabhängige Kopie wollen:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Arrays fester Größe

`[N]T` ist ein Array, dessen Länge Teil seines Typs ist. Es wächst nicht, und es ist ein Wert: Zuweisen kopiert das Ganze.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` blieb `[1, 1, 1]`, während `g` zu `[9, 1, 1]` wurde. Verwenden Sie ein festes Array für einen Puffer, dessen Größe Teil der Spezifikation ist - ein 4-Byte-Header, ein Farbtripel - und `[]T` für alles, was wächst.

Zwei Details sind leicht zu übersehen: Ein festes Array wird mit `{}` oder `{init: value}` initialisiert, nicht mit einer Liste (`[3]int{1, 2, 3}` ist ein Fehler: `array initializer elements must use square brackets`), und eines zu slicen ergibt ein normales dynamisches Array: `f[1..]` ist ein `[]int`.

## Methoden, die man sich merken sollte

Die Array-Methoden decken das meiste ab, was ein Programm mit einer Liste tut:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` ist das aktuelle Element in `filter`, `map`, `any`, `all` und `count`. `sort()` sortiert aufsteigend und `sort(a > b)` absteigend. `index` gibt `-1` zurück, wenn der Wert fehlt.

Einfügen und Entfernen verschieben die Elemente:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` entfernt das letzte Element, `pop_left` das erste, `delete(i)` das Element an `i`. `reverse()` gibt eine umgekehrte Kopie zurück und `reverse_in_place()` kehrt das Array selbst um.

## Das Modul arrays

Das `arrays`-Modul der Standardbibliothek enthält die Algorithmen, die nicht zu jedem Array gehören: Suchen, Falten, Aufteilen in Blöcke, Mengenoperationen.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Funktionen, die scheitern können, geben ein Result zurück, sie werden also mit `!` entpackt; die vollständige Liste steht in `v doc arrays`.

## Tiefer gehen

- **Eine Array-Variable ist ein Header, nicht die Daten.** Sie hält einen Pointer, eine Länge und eine Kapazität. `mut b := a` kopiert den Header, `b[0] = 99` ist also auch durch `a` sichtbar. `.clone()` kopiert den Puffer.
- **Vs Ownership-Prüfungen stoppen unsicheres Aliasing.** Ein Array von einer unveränderlichen Variable in eine `mut`-Variable zu kopieren wird abgelehnt: `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **Die Kapazität wächst geometrisch.** Anhängen verdoppelt die Kapazität, wenn das Array voll ist (2, 4, 8, 16...), deshalb ist `<<` im Durchschnitt billig:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Ein Array anzuhängen hängt seine Elemente an.** `a << b`, wo beide `[]int` sind, erweitert `a` um alle Elemente von `b`, und `[0, ...a, 5]` spreizt ein Array in einem Literal:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` ist für Strings.** `['a', 'b'].join('-')` funktioniert, weil der Elementtyp `string` ist; `[1, 2].join('-')` ist `unknown function: join`. Konvertieren Sie zuerst mit `.map(it.str())`.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `a[a.len]` lesen | `V panic: array.get: index out of range` | Nur `0 .. a.len - 1` indizieren |
| `a[-1]` | `error: negative index -1` | `a#[-1]` verwenden |
| `[1, 2].join('-')` | `unknown function: join` | Zuerst zu Strings mappen |
| An ein unveränderliches Array anhängen | `a` is immutable, declare it with `mut` | `mut a := ...` |
| Erwarten, dass `b := a` kopiert | Beide Namen teilen den Puffer | `a.clone()` verwenden |
| An einen Slice anhängen und erwarten, dass das Eltern-Array wächst | Der Slice klont seinen Puffer | Das Eltern-Array behalten oder das Ergebnis des Slices verwenden |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` dann zuweisen, oder `{init: 7}` |

## Referenz

| Form | Bedeutung |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Ein dynamisches Array erzeugen |
| `[N]T{}` / `[N]T{init: v}` | Ein festes Array erzeugen |
| `a << v` | Ein Element anhängen (oder alle Elemente eines Arrays) |
| `a[i]`, `a[i] = v` | Geprüfter Index |
| `a#[-1]` | Vom Ende indizieren |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice vom Ende (geklemmt) |
| `a.len`, `a.cap` | Länge und Kapazität |
| `a.clone()` | Unabhängige Kopie |
| `for v in a`, `for i, v in a`, `for mut v in a` | Iterieren |
| `a.sort()`, `a.sort(a > b)` | Aufsteigend / mit Comparator sortieren |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Funktionale Helfer |
| `a.contains(v)`, `a.index(v)` | Suchen (`index` ist `-1`, wenn fehlend) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Nach Position ändern |

## Übungen

1. Schreiben Sie eine Funktion, die das größte Element von `[]int` zurückgibt, ohne `sort` zu verwenden.
2. Bauen Sie eine `[][]int`-Matrix und schreiben Sie eine Funktion, die sie transponiert.
3. Verwandeln Sie `[1, 2, 3, 4, 5]` nur mit `filter` und `map` in `[4, 8]`.

## Weiter

[Maps](ch08-02-maps.md)
