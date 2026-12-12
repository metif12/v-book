# Flusso di Controllo

## If

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```
## If come espressione

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
}
```
```output
adult
```
## Ciclo For

```v
fn main() {
    // Over an array
    fruits := ['apple', 'banana', 'cherry']
    for fruit in fruits {
        println(fruit)
    }

    // Range
    for i in 0 .. 5 {
        println(i)
    }

    // With index
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
}
```
```output
apple
banana
cherry
0
1
2
3
4
0: apple
1: banana
2: cherry
```
## Match

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```
## Avanti

[Capitolo 4: Ownership e Memoria](ch04-ownership-and-memory.md)
