# Kapitel 18: Speicherverwaltung im Detail

Jeder Wert in einem Programm lebt irgendwo: im Stack-Frame einer Funktion oder auf dem Heap, wo er den Frame überleben kann, der ihn erzeugt hat. Wer den Heap-Speicher danach freigibt - ein Garbage Collector, der Compiler oder Sie - ist die Wahl, um die es in diesem Kapitel geht. Vs Standardantwort funktioniert für fast jedes Programm; der Rest dieses Kapitels ist für die Fälle, in denen Sie eine andere brauchen.

## Die Grundlagen

### Stack und Heap

Lokale Skalare und kleine Structs leben auf dem Stack. Sie sind billig: Eines zu allokieren verschiebt den Stack-Pointer, und eines freizugeben passiert automatisch, wenn die Funktion zurückkehrt.

Heap-Speicher ist anders. Er wird bei Bedarf allokiert, über Pointer geteilt und getrennt freigegeben. Strings, Arrays und Maps stützen sich auf den Heap, und ein Struct, dessen Adresse eine Funktion verlässt, wird vom Compiler auf den Heap befördert.

Deshalb verhält sich Kopieren für die zwei Gruppen unterschiedlich:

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
    println('a.x = ${a.x}, b.x = ${b.x}')

    mut xs := [1, 2, 3]
    mut ys := xs
    ys[0] = 99
    println(xs)
    println(ys)
}
```
```output
a.x = 1, b.x = 99
[99, 2, 3]
[99, 2, 3]
```

Ein Struct ist ein Wert: `b := a` kopiert es, `a` bleibt also unberührt. Eine Array-Variable ist ein kleiner Header, der auf einen geteilten Puffer zeigt: `ys := xs` kopiert den Header, beide Namen sehen also dieselben Elemente. Verwenden Sie `.clone()`, wenn Sie ein unabhängiges Array wollen.

### Der Standard-Garbage-Collector

Standardmäßig liefert V einen Garbage Collector mit: Heap-Speicher, auf den nichts mehr zeigt, wird für Sie zurückgefordert. Sie allokieren normal und rufen nie `free` auf:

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

Der Standard-Collector ist der Boehm-Demers-Weiser-Collector (`-gc boehm`). Er verfolgt, was das Programm noch erreichen kann, und fordert den Rest zurück: Speicher, auf den nichts zeigt, wird freigegeben, und Speicher, der noch erreichbar ist, bleibt - auch wenn er etwas länger bleibt als unbedingt nötig.

Sie können den Collector fragen, was er tut. `gc_heap_usage()` gibt ein `GCHeapUsage`-Struct zurück und `gc_memory_use()` die in Benutzung befindlichen Bytes:

```v
fn main() {
    mut data := []int{len: 1000, init: 1}
    data << 2
    usage := gc_heap_usage()
    println(usage.heap_size > 0)
    println(usage.total_bytes > 0)
    println(gc_memory_use() > 0)
    gc_collect()
    println(data.len)
}
```
```output
true
true
true
1001
```

Dasselbe Programm mit `-gc none` kompiliert gibt dreimal `false` aus: ohne Collector gibt es nichts zu melden.

### Den Collector abschalten: `-gc none`

`-gc none` deaktiviert den Collector vollständig. Speicher bleibt allokiert, bis Sie ihn freigeben oder der Prozess endet:

```v
fn main() {
    mut data := []int{len: 1000, init: 0}
    for i in 0 .. 1000 {
        data[i] = i * 2
    }
    println(data[500])
    unsafe {
        data.free()
    }
}
```
```output
1000
```

Für ein kurzlebiges Werkzeug - einen Compiler, einen Konverter, ein Skript - ist das oft ein Gewinn: kein Tracing, keine Pausen, und das Betriebssystem fordert beim Beenden alles zurück. Für ein langlebiges Programm ist es ein Leck, sofern Sie nicht sorgfältig freigeben.

`free()` funktioniert auf Pointern und auf den eingebauten Containern. Es gehört in einen `unsafe`-Block - der Compiler warnt, wenn es außerhalb aufgerufen wird:

```bash
v -gc none main.v
```

### Autofree

`-autofree` lässt den Compiler `free`-Aufrufe dort einfügen, wo die Lebensdauer eines Werts endet, sodass weniger Objekte je den Collector erreichen:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Der Compiler gibt frei, was er als tot beweisen kann, und überlässt den Rest dem GC, Autofree ist also kein Schalter, der den Collector entfernt - es ist eine Ergänzung. Es ist weiterhin als Work-in-Progress markiert; der Standard-Collector bleibt die sichere Wahl. `-manualfree` schaltet die eingefügten Frees ab, pro Build oder pro Funktion mit `@[manualfree]`.

### Arena-Allokation: `-prealloc`

`-prealloc` allokiert aus großen Arenen und gibt sie in Massen frei. Es zielt auf kurzlebige, einthreadige Batch-Programme - dieselbe Nische wie `-gc none`, ohne die manuellen Frees:

```v
fn main() {
    $if prealloc {
        println('arena allocation')
    } $else {
        println('default allocation')
    }
}
```
```output
default allocation
```

`v -prealloc run main.v` gibt `arena allocation` aus. Die Bedingung `$if prealloc` lässt Bibliothekscode sich an den Modus anpassen.

Für bereichsbezogene Arenen innerhalb eines Programms importieren Sie das `arena`-Modul. Solange eine Arena auf einem Thread liegt, kommen die Allokationen dieses Threads aus ihr und werden zusammen freigegeben:

```v
import arena

fn main() {
    mut a := arena.new()
    mut results := []string{}
    for i in 0 .. 3 {
        a.push()
        s := 'iteration ${i}: ' + 'x'.repeat(i)
        a.pop()
        results << s.clone()
        a.reset()
    }
    a.free()
    println(results)
}
```
```output
['iteration 0: ', 'iteration 1: x', 'iteration 2: xx']
```

Das `clone()` kopiert jedes Ergebnis aus der Arena heraus, bevor `reset()` ihren Speicher wiederverwendet. Arenen halten den Speicher in langlebigen Programmen begrenzt, die mit `-gc none` gebaut werden.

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
