# Closures

Uma closure é uma função que usa variáveis de fora. V exige que elas sejam
listadas entre colchetes depois de `fn`:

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

A captura é uma **cópia**. `inc` tem seu próprio `count` e o incrementa, que
é por isso que imprime 1 e 2 - enquanto `count` em `main` continua 0. Capturar
não compartilha estado de volta.

Uma closure que é retornada mantém sua cópia capturada viva:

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
