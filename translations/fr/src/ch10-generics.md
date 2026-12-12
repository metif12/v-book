# Chapitre 10 : Génériques

Les génériques vous permettent d'écrire du code qui fonctionne avec n'importe quel type.

## Fonctions génériques

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
}
```
```output
7
3.14
```
## Structs génériques

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop())
}
```
```output
Option(2)
```
## Contraintes de type

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
}
```
```output
6
6.0
```
## Résumé

Dans ce chapitre, vous avez appris les fonctions et structs génériques. Dans le chapitre suivant, nous explorerons les tests.
