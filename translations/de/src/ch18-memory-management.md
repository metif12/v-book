# Kapitel 18: Speicherverwaltung im Detail

Jeder Wert in einem Programm lebt irgendwo: im Stack-Frame einer Funktion oder auf dem Heap, wo er den Frame überleben kann, der ihn erzeugt hat. Wer den Heap-Speicher danach freigibt - ein Garbage Collector, der Compiler oder Sie - ist die Wahl, um die es in diesem Kapitel geht. Vs Standardantwort funktioniert für fast jedes Programm; der Rest dieses Kapitels ist für die Fälle, in denen Sie eine andere brauchen.


## In diesem Kapitel

- [Stack, Heap und der Collector](ch18-01-stack-heap-and-the-collector.md)
- [Speicherstrategien](ch18-02-memory-strategies.md)

## Tiefer gehen

### VGC: Vs eigener Collector

V liefert auch einen eigenen Collector mit, in V geschrieben: `-gc vgc`. Es ist ein nebenläufiger Tri-Color-Mark-and-Sweep-Collector mit parallelem Markieren und Size-Class-Allokation, und weil er V-Code plus ein kleiner Plattform-Header ist, funktioniert er auch beim Cross-Compiling. Er wird explizit gewählt:

```v
fn main() {
    $if vgc ? {
        println('using VGC')
    } $else {
        println('using another mode')
    }
}
```
```output
using another mode
```

Boehm ist weiterhin der Standard; `-gc vgc` ist die Opt-in-Wahl. Die verfügbaren Modi sind in der Referenz aufgelistet.

### Ownership-Prüfung: `-ownership`

V hat ein optionales Ownership-System, von Rust inspiriert, das Use-after-Move zur Kompilierzeit fängt. Es ist standardmäßig aus und wird mit `-ownership` aktiviert. Es verfolgt eigene Werte - Strings, die mit `.to_owned()` oder `.clone()` erzeugt wurden, und Aggregate, die besitzende Felder enthalten - und lehnt die Verwendung eines Werts nach seinem Move ab:

```v ignore
fn main() {
    s1 := 'hello'.to_owned()
    s2 := s1          // s1 is moved into s2
    println(s1)       // error: use of moved value: `s1`
}
```

Einen eigenen Wert zuzuweisen verschiebt ihn; ihn als Wert an eine Funktion zu übergeben verschiebt ihn ebenfalls. `.clone()` macht stattdessen eine unabhängige Kopie, und `&` borgt, ohne zu verschieben:

```v
fn length(s &string) int {
    return s.len
}

fn main() {
    s := 'hello'
    n := length(&s)
    println(n)
    println(s)
}
```
```output
5
hello
```

Der Ownership-Modus definiert ein Kompilierzeit-Flag `ownership`, sodass Code sich anpassen kann:

```v
fn main() {
    $if ownership ? {
        println('ownership checking on')
    } $else {
        println('ownership checking off')
    }
}
```
```output
ownership checking off
```

Es ist ein Prüfer, kein Ersatz für den Collector: Ein Programm kann mit `-ownership` und jedem GC-Modus gebaut werden. Lassen Sie es auf einem Programm laufen, das bereits funktioniert, und beheben Sie, was es meldet - oder lassen Sie es aus, was die meisten Programme tun.

### Struct-Layout: `sizeof`, Packing und Heap-Platzierung

`sizeof` und `__offsetof` legen offen, was der Compiler über einen Typ entschieden hat:

```v
struct Mixed {
    a u8
    b int
    c f64
}

fn main() {
    println(sizeof(int))
    println(sizeof(u8))
    println(sizeof(bool))
    println(sizeof(f64))
    println(sizeof(string))
    println(sizeof([]int))
    println(sizeof(Mixed))
    println(__offsetof(Mixed, a))
    println(__offsetof(Mixed, b))
    println(__offsetof(Mixed, c))
}
```
```output
8
1
1
8
24
48
24
0
8
16
```

Diese Zahlen gelten für einen 64-Bit-Build. Ein Struct wird aufgefüllt, sodass jedes Feld an einem ausgerichteten Offset beginnt - deshalb ist `Mixed` größer als die Summe seiner Felder. `@[packed]` entfernt die Auffüllung, wenn Größe wichtiger ist als Geschwindigkeit:

```v
@[packed]
struct Packed {
    a u8
    b int
}

struct Normal {
    a u8
    b int
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Normal))
}
```
```output
9
16
```

`@[heap]` ist die andere Richtung: Es sagt dem Compiler, ein Struct immer auf dem Heap zu allokieren, was zählt, wenn eine Referenz darauf die erzeugende Funktion überleben muss:

```v
@[heap]
struct Node {
mut:
    value int
}

fn make_node(value int) &Node {
    return &Node{value: value}
}

fn main() {
    node := make_node(7)
    println(node.value)
}
```
```output
7
```

### Struct of arrays: `@[soa]`

Für Daten, die Feld für Feld durchsucht werden - Partikel, Entities, Spalten einer Tabelle - verschwendet ein Array von Structs Cache: jedes Element schleppt alle seine Felder mit. `@[soa]` lässt den C-Backend einen begleitenden Struct-of-Arrays-Typ für ein Struct erzeugen: ein Array pro Feld, plus `len` und `cap`, mit `_new`, `_push`, `_get`, `_free` und verwandten Helfern. Der Begleiter ist ein Typ auf C-Ebene, Sie erreichen ihn also über C-Interop:

```v
@[soa]
struct Particle {
    id   int
    name string
}

@[typedef]
struct C.Particle_SOA {
    len  int
    cap  int
    id   &int
    name &string
}

fn C.Particle_SOA_new(int, int) C.Particle_SOA
fn C.Particle_SOA_push(&C.Particle_SOA, Particle)
fn C.Particle_SOA_get(C.Particle_SOA, int) Particle
fn C.Particle_SOA_free(&C.Particle_SOA)

fn main() {
    mut soa := C.Particle_SOA_new(0, 2)
    for i in 0 .. 5 {
        C.Particle_SOA_push(&soa, Particle{id: i * 10, name: 'p' + i.str()})
    }
    last := C.Particle_SOA_get(soa, 4)
    println('${soa.len}:${soa.cap}:${last.id}:${last.name}')
    C.Particle_SOA_free(&soa)
    println('${soa.len}:${soa.cap}')
}
```
```output
5:8:40:p4
0:0
```

Jedes `id` zu durchlaufen berührt nur das `id`-Array - das ist der Punkt des Layouts.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `byte` verwenden | `byte(65)` ist `unknown function: byte` | `u8` verwenden; `sizeof(u8) == 1` |
| `-gc none` in einem langlebigen Programm | Speicher wächst unbegrenzt | Den Collector behalten, `-autofree` verwenden oder manuell freigeben |
| `-prealloc` in einem Server | Arenen werden in Massen freigegeben, nicht pro Anfrage | Den Collector oder bereichsbezogene `arena`-Arenen verwenden |
| Einen eigenen String mit `-ownership` zweimal übergeben | Kompilierfehler: use of moved value | `.clone()` oder `&s` übergeben |
| Einen Wert nach `free()` verwenden | Undefiniertes Verhalten - der Speicher kann wiederverwendet werden | Nur freigeben, was Sie nicht mehr verwenden |
| Erwarten, dass die Zuweisung eines `[]int` kopiert | Beide Namen teilen den Puffer | `.clone()` aufrufen |
| Eine Adresse ausgeben, als wäre sie stabil | Sie ändert sich zwischen Läufen und Builds | Ausgegebene Adressen nie vergleichen |

## Referenz

### Collector- und Speicher-Flags

| Flag | Wirkung |
|---|---|
| (Standard) / `-gc boehm` | Konservativer Boehm-Collector |
| `-gc boehm_full`, `-gc boehm_incr` | Vollständige / inkrementell-generationelle Sammlung |
| `-gc boehm_full_opt`, `-gc boehm_incr_opt` | Optimierte Varianten der beiden |
| `-gc boehm_leak` | Leck-Erkennungsmodus für `gc_check_leaks()` |
| `-gc none` | Kein Collector; manuell freigeben oder das OS aufräumen lassen |
| `-gc vgc` | Vs eigener nebenläufiger Mark-and-Sweep-Collector |
| `-autofree` | Frees dort einfügen, wo Werte sterben |
| `-manualfree` | Sie nicht einfügen |
| `-prealloc` | Arena-Allokation für kurzlebige Batch-Programme |
| `-ownership` | Move/Borrow-Prüfung zur Kompilierzeit |
| `-race` | Race-Detektor; verwendet keinen GC und kein `-prealloc` |

### Allokationsattribute

| Attribut | Wirkung |
|---|---|
| `@[heap]` | Das Struct immer auf dem Heap allokieren |
| `@[packed]` | Die Auffüllung zwischen Feldern entfernen |
| `@[soa]` | Einen Struct-of-Arrays-Begleittyp erzeugen |

### Laufzeitfunktionen

| Funktion | Bedeutung |
|---|---|
| `gc_collect()` | Jetzt eine Sammlung ausführen (falls es einen Collector gibt) |
| `gc_heap_usage()` | `GCHeapUsage{heap_size, free_bytes, total_bytes, unmapped_bytes, bytes_since_gc}` |
| `gc_memory_use()` | Bytes allokierter Blöcke, die gerade in Benutzung sind |
| `gc_check_leaks()` | Lecks unter `-gc boehm_leak` melden; sonst ein No-op |
| `free(ptr)` | Einen Pointer freigeben (in `unsafe`) |
| `container.free()` | Ein Array, eine Map oder einen String freigeben (in `unsafe`) |

### Kompilierzeit-Bedingungen

| Bedingung | Wahr, wenn |
|---|---|
| `prealloc` | Mit `-prealloc` gebaut |
| `autofree` | Mit `-autofree` gebaut |
| `ownership ?` | Mit `-ownership` gebaut |
| `gcboehm` | Boehm verwendet wird |
| `vgc ?` | VGC verwendet wird |

## Übungen

1. Führen Sie das Heap-Usage-Beispiel mit dem Standard-GC und mit `-gc none` aus und erklären Sie jeden Boolean.
2. Schreiben Sie ein Struct mit einem String-Feld, übergeben Sie es unter `-ownership` zweimal als Wert an eine Funktion, lesen Sie den Fehler und beheben Sie ihn dann mit einem `&`-Parameter.
3. Fügen Sie `@[packed]` zu einem Struct mit einem `u8` und einem `int` hinzu und vergleichen Sie `sizeof` mit und ohne.

## Weiter

[Kapitel 19: Werkzeuge](ch19-tooling.md)
