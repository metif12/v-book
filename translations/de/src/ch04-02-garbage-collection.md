# Garbage Collection

Jede Heap-Allokation braucht jemanden, der sie freigibt. Vs Standardantwort ist ein Garbage Collector: Er findet Speicher, auf den nichts mehr zeigt, und fordert ihn zurück. Die meisten Programme behalten diesen Standard und denken nie darüber nach.

## Der Standard-Collector

V verwendet den konservativen Boehm-Demers-Weiser-Garbage-Collector, sofern Sie keinen anderen Modus verlangen. „Konservativ" bedeutet, dass er alles, was wie ein Pointer aussieht, als Pointer behandelt: Er hält ein Objekt möglicherweise etwas länger am Leben als nötig, gibt aber nie eines frei, das noch erreichbar ist.

```v
fn main() {
    mut names := []string{}
    for i in 0 .. 100 {
        names << 'name ${i}'
    }
    println(names.len)
}
```
```output
100
```

Sie rufen dafür nie `free()` auf. Der Preis ist etwas CPU für das Tracing und Speicher, der später zurückgegeben wird, als Ihnen lieb ist.

## Einen Modus wählen

| Modus | Flag | Wer freigibt | Am besten für |
|---|---|---|---|
| Boehm GC (Standard) | `-gc boehm` oder nichts | Der Collector | Normale Programme, Server, alles Langlebige |
| Kein Collector | `-gc none` | Sie, oder das OS beim Beenden | Kurzlebige Werkzeuge, Compiler, Batch-Jobs |
| Arena | `-prealloc` | Alles auf einmal, beim Beenden | Einmalige, einthreadige Batch-Arbeit |
| Autofree | `-autofree` | Der Compiler fügt Frees ein | Programme, die keinen Collector ausführen dürfen |

## -gc none

```bash
v -gc none main.v
```

Nichts wird gesammelt. Speicher bleibt, bis Sie ihn freigeben oder der Prozess endet. Für ein Werkzeug, das einmal läuft und endet - ein Compiler, ein Konverter, ein Skript - ist das oft ein großer Gewinn: kein Tracing, keine Pausen, und das Betriebssystem fordert beim Beenden alles zurück.

Was Sie aufgeben: Ein Referenzzyklus leakt, und ein langlebiges Programm wächst unbegrenzt, sofern es nicht manuell mit `unsafe { ptr.free() }` freigibt (siehe [Speicherverwaltung](ch18-memory-management.md)).

## -prealloc

```bash
v -prealloc main.v
```

Allokationen kommen aus großen Arenen, und alles wird beim Beenden des Prozesses freigegeben. Es passt zu kurzlebigen, einthreadigen Batch-Programmen - nicht zu Servern.

## -autofree

Der Compiler fügt Frees ein, wo ein Wert nicht mehr benutzt wird. Er ist strenger als der Collector: Einen Wert auf eine Weise zu teilen, der der Compiler nicht folgen kann, wird abgelehnt statt geleakt. [Autofree](ch04-03-autofree.md) behandelt das.

## Neu in 0.5.x

V 0.5.2 fügte zwei Speicherfunktionen hinzu, die man kennen sollte:

- **VGC** - ein nebenläufiger Tri-Color-Mark-and-Sweep-Collector, in V geschrieben (aus Go übersetzt), neben den klassischen Modi oben.
- **`-ownership`** - ein optionaler Kompilierzeit-Prüfer, der die Verwendung eines Werts nach seinem Move ablehnt:

```bash
v -ownership file.v
```

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

## Race-Builds

`-race` braucht den Standard-Collector: `-gc none` und `-prealloc` verbergen Allokationen vor ThreadSanitizer. Ein Programm, das Sie auf Races testen wollen, ist ein Programm, das Sie unter dem GC ausführen.

## Tiefer gehen

- Boehm hält die Welt an, während es trace't. Eine latenzempfindliche heiße Schleife sollte wenig allokieren, sonst zeigen sich die Pausen im Tail.
- Speicher wird nicht zeitnah an das Betriebssystem zurückgegeben, daher kann der RSS eines Prozesses nach einer Spitze hoch bleiben. Das ist bei Collectors normal.
- `v -stats run main.v` meldet Allokationen - messen Sie, bevor Sie den Modus wechseln.

## Referenz

| Flag | Wirkung |
|---|---|
| (Standard) / `-gc boehm` | Boehm-Tracing-Collector |
| `-gc none` | Kein Collector; manuelle oder OS-Aufräumung |
| `-prealloc` | Arena-Allokation, beim Beenden freigegeben |
| `-autofree` | Vom Compiler eingefügte Frees |
| `-ownership` | Move-Prüfung zur Kompilierzeit (kein Collector) |
| `-race` | Race-Detektor; erfordert den Standard-Collector |

## Übungen

1. Bauen Sie dasselbe Programm mit dem Standard-GC und mit `-gc none` und vergleichen Sie die Ausgabe von `v -stats run`.
2. Erklären Sie, warum ein Server nicht mit `-prealloc` gebaut werden sollte.
3. Warum weigert sich `-race`, mit `-gc none` zu funktionieren?

## Weiter

[Autofree](ch04-03-autofree.md)
