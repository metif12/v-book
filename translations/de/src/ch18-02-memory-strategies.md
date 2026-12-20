# Speicherstrategien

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

## Autofree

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

## Arena-Allokation: `-prealloc`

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
