# Stack und Heap

Jeder Wert, den ein Programm erzeugt, lebt irgendwo im Speicher. V verwendet dafür zwei Regionen, und der Unterschied erklärt den Großteil dessen, was „Speicherverwaltung" bedeutet: Der **Stack** ist schnell, klein und automatisch; der **Heap** ist groß, flexibel und braucht eine Richtlinie zum Freigeben.

## Der Stack

Jeder Funktionsaufruf bekommt einen Frame auf dem Stack, der seine lokalen Variablen und die Rücksprungadresse hält. Der Stack wächst und schrumpft mit den Aufrufen, und ein Frame wird in dem Moment freigegeben, in dem seine Funktion zurückkehrt - keine Buchhaltung, kein Collector.

Was dort lebt: Werte, deren Größe zur Kompilierzeit bekannt ist - Zahlen, Booleans, Runes, Struct-Werte, Arrays fester Größe, Pointer.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## Der Heap

Der Heap ist für Dinge, deren Größe oder Lebensdauer beim Kompilieren der Funktion nicht bekannt ist: ein Array, das wächst, ein zur Laufzeit gebauter String, Daten, die aus einer Funktion zurückkommen und verwendet werden, nachdem ihr Frame verschwunden ist.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

Allokation auf dem Heap ist langsamer als ein Stack-Push, und - das ist der wichtige Teil - etwas muss entscheiden, wann der Speicher wieder freigegeben wird. Das ist die Aufgabe des [Garbage Collectors](ch04-02-garbage-collection.md), von [Autofree](ch04-03-autofree.md) oder von Ihnen.

## Eine Variable ist nicht die Daten

Bei dynamischen Typen hält die Variable einen kleinen Header - Pointer, Länge, Kapazität - während die Elemente in einem Heap-Puffer leben. Die Variable zu kopieren kopiert den Header, nicht den Puffer:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Beide Namen sehen `[99, 2, 3]`. [Referenzen](ch04-04-references.md) geht tiefer darauf ein, was geteilt und was kopiert wird.

## Entweichende Werte

Ein Wert, der seine Funktion überleben muss, kann nicht auf dem Stack-Frame dieser Funktion bleiben, also legt V ihn auf den Heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Sie platzieren Werte nicht selbst

Es gibt kein `new` oder `malloc` in normalem V-Code. Der Compiler entscheidet, wohin ein Wert geht; Sie wählen die Speicher-*Richtlinie* (GC-Modus) und, wenn Sie sie brauchen, fragen Sie mit `&` nach einer Adresse.

## Tiefer gehen

- Der Stack ist klein (höchstens ein paar Megabyte) und der Heap ist durch die Maschine begrenzt. Tiefe Rekursion lässt den Stack wachsen; große Daten gehören auf den Heap.
- `unsafe { &x }` gibt Ihnen die Adresse eines Stack-Werts. Diese Adresse ist nur gültig, solange der Frame lebt - geben Sie sie nie zurück.
- `v -stats run main.v` meldet Allokationen, das ist der ehrliche Weg zu sehen, ob ein heißer Pfad heap-lastig ist, bevor man optimiert.

## Referenz

| | Stack | Heap |
|---|---|---|
| Größe | Klein, fest pro Frame | Groß, wächst bei Bedarf |
| Geschwindigkeit | Sehr schnell | Langsamer |
| Freigegeben | Automatisch beim Return | Durch GC-Modus, Autofree oder Sie |
| Enthält | Zahlen, Bools, Runes, Structs, feste Arrays, Pointer | Array-Puffer, Map-Tabellen, Strings, entweichende Werte |
| Zwischen Aufrufen geteilt | Nein | Ja, über Header und Pointer |

## Übungen

1. Sagen Sie voraus, wo `x := 5`, `[2]int{}` und `[1, 2, 3]` leben, und erklären Sie dann jedes.
2. Schreiben Sie eine Funktion, die einen lokal gebauten String zurückgibt, und erklären Sie, warum der String den Return überlebt.

## Weiter

[Garbage Collection](ch04-02-garbage-collection.md)
