# Stack, Heap und der Collector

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

## Der Standard-Garbage-Collector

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
