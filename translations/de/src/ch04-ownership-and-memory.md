# Kapitel 4: Ownership und Speicher

Jedes Programm verwaltet Speicher: Es erzeugt Werte, verwendet sie und muss sie irgendwann loslassen. Sprachen unterscheiden sich darin, wer für den letzten Schritt verantwortlich ist. Vs Antwort ist standardmäßig sicher - ein Garbage Collector - mit expliziten Wegen, die Kontrolle zu übernehmen, wenn Sie sie brauchen.

Dieses Kapitel baut das mentale Modell auf. Die fünf Abschnitte gehen tiefer:

- [Stack und Heap](ch04-01-stack-and-heap.md) - wo Werte leben.
- [Garbage Collection](ch04-02-garbage-collection.md) - die Standardrichtlinie zum Freigeben von Speicher.
- [Autofree](ch04-03-autofree.md) - Freigeben ohne Collector.
- [Referenzen](ch04-04-references.md) - wie Werte geteilt und geändert werden.
- [Memory Internals](ch04-05-memory-internals.md) - layout, attributes and the collector reference.

## Das Modell in einem Bild

Drei Fragen decken das ganze Kapitel ab:

1. **Wo lebt ein Wert?** Auf dem Stack (schnell, klein, beim Return freigegeben) oder auf dem Heap (dynamisch, geteilt, durch eine Richtlinie freigegeben).
2. **Wer gibt Heap-Speicher frei?** Standardmäßig der Boehm-Garbage-Collector. Sie können stattdessen `-gc none`, `-prealloc` oder `-autofree` wählen.
3. **Wer darf einen Wert ändern?** Nur eine `mut`-Variable oder ein `mut`-Argument - und bei einem Struct-Feld nur ein als `mut` deklariertes Feld.

## Kopieren versus Teilen

Werttypen werden bei Zuweisung kopiert:

```v
struct Point {
mut:
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    mut b := a
    b.x = 99
    println(a)
    println(b)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 99
    y: 2
}
```

`a` ist unverändert: `b` ist eine unabhängige Kopie.

Arrays verhalten sich anders - die Variable ist ein Header, der auf einen geteilten Puffer zeigt:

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

Beide geben `[99, 2, 3]` aus. Verwenden Sie `.clone()`, wenn Sie ein unabhängiges Array wollen. [Referenzen](ch04-04-references.md) erklärt die Details.

## Eine Speicherrichtlinie wählen

| Ihre Situation | Verwenden |
|---|---|
| Ein normales Programm, ein Server | Den Standard-GC - nichts tun |
| Ein kurzlebiges Werkzeug oder Batch-Job | `-gc none` |
| Einmalige, einthreadige Batch-Arbeit | `-prealloc` |
| Sie können keinen Collector ausliefern | `-autofree` |
| Use-after-move zur Kompilierzeit fangen | `-ownership` |
| Sie wollen auf Races testen | Den Standard-GC plus `-race` |

Die Modi werden in [Garbage Collection](ch04-02-garbage-collection.md) verglichen.

## Neu in 0.5.x

V 0.5.2 fügte VGC hinzu (einen nebenläufigen Mark-and-Sweep-Collector) und den optionalen `-ownership`-Prüfer, der die Verwendung eines Werts nach seinem Move ablehnt. Beides wird in [Garbage Collection](ch04-02-garbage-collection.md) behandelt.

## Zusammenfassung

Sie kennen jetzt die Form von Vs Speichergeschichte: Platzierung auf Stack und Heap, standardmäßig ein GC, optionale manuelle Modi und `mut`, das kontrolliert, was sich ändern darf. Im nächsten Kapitel betrachten wir Structs - den wichtigsten Weg, Daten in V zu gruppieren.

## Weiter

[Kapitel 5: Structs](ch05-structs.md)
