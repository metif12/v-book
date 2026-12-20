# Autofree

Autofree ist ein Modus, in dem der Compiler `free`-Aufrufe für Sie einfügt und die Lebensdauer jedes Werts zur Kompilierzeit verfolgt, statt einen Garbage Collector auszuführen.

```bash
v -autofree main.v
```

## Wie es denkt

Jeder Heap-Wert hat einen Besitzer. Wenn der Besitzer den Gültigkeitsbereich verlässt, platziert der Compiler am Ende dieses Bereichs ein Free. Einen Wert zurückzugeben verschiebt den Besitz zum Aufrufer; ihn in einem Struct zu speichern verschiebt ihn dorthin.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## Was es Sie kostet

Der Compiler kann nur freigeben, was er verfolgen kann. Code, der einen Wert auf eine Weise teilt, deren Sicherheit die Analyse nicht beweisen kann, wird abgelehnt statt geleakt, und die Regeln sind strenger als die eines Tracing-Collectors. Deshalb ist Autofree eine Wahl für eingeschränkte Umgebungen, nicht der Standard.

## Wann man es verwendet

- Sie dürfen keinen Collector ausliefern (Embedded-Ziele, WASM, echtzeitnaher Code).
- Sie wollen Speicher deterministisch am Ende eines Gültigkeitsbereichs freigeben.
- Nicht für normale Programme - der Collector ist nachsichtiger ([Garbage Collection](ch04-02-garbage-collection.md)).

## Im Vergleich zum Collector

| | GC (Standard) | Autofree |
|---|---|---|
| Wer freigibt | Der Collector zur Laufzeit | Der Compiler, statisch |
| Folgt geteilten Daten | Ja | Nur dem, was er beweisen kann |
| Pausen | Tracing-Pausen | Keine |
| Einschränkungen für Ihren Code | Keine | Strengere Regeln |

## Referenz

| Flag | Wirkung |
|---|---|
| `-autofree` | Frees am Ende des Gültigkeitsbereichs einfügen statt zu sammeln |

## Übungen

1. Bauen Sie das Beispiel mit und ohne `-autofree` und beobachten Sie, dass beide dasselbe Ergebnis ausgeben.
2. Erklären Sie, warum Autofree einem Array nicht folgen kann, das an zwei Stellen gespeichert ist.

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

## Weiter

[Referenzen](ch04-04-references.md)
