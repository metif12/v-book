# Attributi

Un attributo è un'istruzione per il compilatore scritta in `@[...]` direttamente prima di una
dichiarazione. Si applica solo a quella dichiarazione, e diversi possono essere combinati
con `;`.

`@[deprecated]` marca un elemento come vecchio. Il compilatore avvisa ovunque venga
ancora usato, e un argomento aggiunge il motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Gli avvisi sono messaggi a tempo di compilazione su stderr - il programma gira comunque.

`@[inline]` chiede al compilatore C di incollare una funzione piccola nei suoi punti di
chiamata, rimuovendo l'overhead della chiamata al costo di un binario più grande:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca una funzione come una che fa cose pericolose. I chiamanti sono
avvisati a meno che non la chiamino dentro un blocco `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```
## Attributi che dipendono dalla build

`@[if condition]` compila una dichiarazione solo quando la condizione è vera, ed è così che
un helper solo-debug esiste nelle build debug e svanisce in quelle release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Solo le funzioni che non restituiscono nulla possono portare `@[if]`, perché un chiamante
non può usare un valore che potrebbe non esistere.

