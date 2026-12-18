# Datentypen

V ist statisch typisiert: Jeder Wert hat einen Typ, den der Compiler kennt, bevor das Programm läuft. Typen entscheiden, was in eine Variable passt, was eine Operation bedeutet und welche Fehler zur Kompilierzeit statt in der Produktion gefangen werden.

## Primitive Typen

| Typ | Größe (Bytes) | Bereich oder Bedeutung |
|---|---|---|
| `i8` | 1 | -128 bis 127 |
| `i16` | 2 | -32.768 bis 32.767 |
| `i32` | 4 | -2^31 bis 2^31-1 |
| `i64` | 8 | -2^63 bis 2^63-1 |
| `int` | Plattformwort | 8 Bytes auf 64-bit, 4 auf 32-bit |
| `u8` | 1 | 0 bis 255 |
| `u16` | 2 | 0 bis 65.535 |
| `u32` | 4 | 0 bis 2^32-1 |
| `u64` | 8 | 0 bis 2^64-1 |
| `f32` | 4 | 32-bit Fließkomma |
| `f64` | 8 | 64-bit Fließkomma |
| `bool` | 1 | `true` oder `false` |
| `rune` | 4 | ein Unicode-Codepoint (`u32`) |
| `string` | Header | UTF-8-Text |

`i128` und `u128` existieren ebenfalls für 128-bit-Ganzzahlen.

Älterer V-Code verwendet `byte`; es wurde entfernt. Schreiben Sie `u8`.

`isize` und `usize` sind die alten Namen für `int` und `uint`; das aktuelle V
stuft sie als veraltet ein. Denken Sie daran, dass `int` die Pointer-Breite des
Ziels hat - verwenden Sie `i64`/`i32` (oder `u64`/`u32`), wenn die Größe nicht
vom Ziel abhängen darf.

## Ganzzahlen

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Ein Literal allein ist ein `int`. Konvertieren Sie mit `T(value)`, wenn Sie eine andere Breite brauchen:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Ganzzahlarithmetik

`/` zwischen Ganzzahlen wirft den Rest weg; `%` gibt ihn zurück:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

Überlauf läuft stillschweigend über - es gibt kein Panic:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Das ist das Minimum von `i64`. Prüfen Sie Ihre Bereiche, bevor Sie Arithmetik auf Werten ausführen, die wachsen können.

## Fließkommazahlen

`f64` ist der Standard-Fließkommatyp; `f32` halbiert den Speicher für weniger Präzision.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Fließkomma ist eine Näherung - vergleichen Sie zwei Floats nie mit `==`.

## Booleans

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` und `||` werten kurzschließend aus: Die rechte Seite wird nicht ausgewertet, wenn die linke das Ergebnis bereits entscheidet.

## Strings

Ein `string` ist eine UTF-8-Bytesequenz. Er ist unveränderlich und kennt seine eigene Länge:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` ist ein Zeichen, aber zwei Bytes, deshalb ist `len` 6 und `runes()` hat 5 Einträge. Verwenden Sie `.runes()`, wenn Ihnen Zeichen wichtig sind.

Bauen Sie Strings mit `+` und hängen Sie mit `+=` an, wenn die Variable `mut` ist:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}`-Interpolation funktioniert in Strings mit einfachen Anführungszeichen und führt jeden Ausdruck aus.

## Runes

Ein `rune` ist ein Unicode-Codepoint, geschrieben mit Backticks:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## Konvertierung ist immer explizit

V konvertiert nie Typen hinter Ihrem Rücken:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Schreiben Sie die Konvertierung, die Sie meinen:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Zusammengesetzte Typen

Primitive Typen sind die Blätter; die folgenden Kapitel fügen die Container hinzu: [Arrays, Maps und Strings](ch08-collections.md), [Structs](ch05-structs.md), [Enums und Sum Types](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Tiefer gehen: Größen

`sizeof(T)` ist eine Kompilierzeit-Konstante. Sie ist nützlich, wenn die Größe eines Typs für den Speicher zählt oder wenn Sie mit C sprechen:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` folgt dem Plattformwort, ist hier also 8 und in einem 32-bit-Build 4 - nehmen Sie nie 4 an. `bool` ist ein Byte, und `rune` ist 4, weil es ein `u32` ist.

## Häufige Fehler

| Fehler | Warum | Lösung |
|---|---|---|
| Annehmen, `int` sei 32-bit | Es ist das Plattformwort | `i32` verwenden, wenn Sie exakt 4 Bytes brauchen |
| `'é'.len` als 1 zählen | `len` zählt Bytes | `.runes()` für Zeichen verwenden |
| `1 + 2.0` | Keine implizite Konvertierung | `f64(1) + 2.0` |
| Floats mit `==` vergleichen | Werte sind Näherungen | Mit einer Toleranz vergleichen |

## Übungen

1. Geben Sie die Größe jedes Ganzzahltyps mit `sizeof` aus.
2. Konvertieren Sie `2.99` nach `int` und erklären Sie das Ergebnis.
3. Geben Sie die Bytelänge und die Rune-Anzahl von `'naïve'` aus.

## Weiter

[Funktionen](ch03-03-functions.md)
