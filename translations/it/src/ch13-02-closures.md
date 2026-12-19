# Closures

Una closure è una funzione che usa variabili dall'esterno. V richiede che siano
elencate tra parentesi quadre dopo `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La cattura è una **copia**. `inc` possiede il proprio `count` e lo incrementa, ecco
perché stampa 1 e 2 - mentre `count` in `main` è ancora 0. La cattura non
condivide lo stato all'indietro.

Una closure che viene restituita tiene viva la sua copia catturata:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
