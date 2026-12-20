# Autofree

Autofree es un modo en el que el compilador inserta llamadas a `free` por ti, rastreando la vida de cada valor en tiempo de compilación en lugar de ejecutar un recolector de basura.

```bash
v -autofree main.v
```

## Cómo piensa

Todo valor del heap tiene un dueño. Cuando el dueño sale de ámbito, el compilador coloca un free al final de ese ámbito. Devolver un valor mueve la propiedad al llamador; guardarlo en un struct la mueve allí.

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

## Qué te cuesta

El compilador solo puede liberar lo que puede seguir. El código que comparte un valor de una forma que el análisis no puede probar segura se rechaza en lugar de filtrarse, y las reglas son más estrictas que las de un recolector de rastreo. Por eso autofree es una elección para entornos con restricciones, no el valor por defecto.

## Cuándo usarlo

- No debes enviar un recolector (objetivos embebidos, WASM, código casi de tiempo real).
- Quieres que la memoria se libere de forma determinista al final de un ámbito.
- No para programas ordinarios - el recolector es más indulgente ([Recolección de Basura](ch04-02-garbage-collection.md)).

## Comparado con el recolector

| | GC (por defecto) | Autofree |
|---|---|---|
| Quién libera | El recolector en tiempo de ejecución | El compilador, estáticamente |
| Sigue datos compartidos | Sí | Solo lo que puede probar |
| Pausas | Pausas de rastreo | Ninguna |
| Restricciones sobre tu código | Ninguna | Reglas más estrictas |

## Referencia

| Bandera | Efecto |
|---|---|
| `-autofree` | Inserta liberaciones al final del ámbito en lugar de recolectar |

## Ejercicios

1. Compila el ejemplo con y sin `-autofree` y observa que ambos imprimen el mismo resultado.
2. Explica por qué autofree no puede seguir un array guardado en dos lugares.

## Autofree

`-autofree` hace que el compilador inserte llamadas a `free` donde termina la vida de un valor, así menos objetos llegan al recolector:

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

El compilador libera lo que puede probar que está muerto y deja el resto al GC, así que autofree no es un interruptor que elimina el recolector - es un complemento. Sigue marcado como trabajo en curso; el recolector por defecto sigue siendo la elección segura. `-manualfree` desactiva las liberaciones insertadas, por compilación o por función con `@[manualfree]`.

## Siguiente

[Referencias](ch04-04-references.md)
