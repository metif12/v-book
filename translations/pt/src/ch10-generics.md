# Capítulo 10: Generics

Generics permitem que você escreva código que funciona com qualquer tipo. Um parâmetro de tipo - o
`T` em `[T]` - representa um tipo concreto escolhido pelo chamador, então uma definição de `Stack`
serve `Stack[int]`, `Stack[string]` e todo outro tipo de elemento
sem abrir mão da tipagem estática.

V resolve generics em tempo de compilação. Para cada tipo que você usa, o compilador
produz uma versão concreta do código - a saída C de um programa que chama
`max[int]` e `max[f64]` contém duas funções separadas, uma por tipo.

## O básico

Uma função genérica declara seus parâmetros de tipo entre colchetes:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` é inferido a partir dos argumentos, então `max(3, 7)` é `max[int]`. Você também pode
nomear o tipo explicitamente: `max[int](3, 7)`.

## Structs genéricas

Uma struct também pode carregar parâmetros de tipo, e métodos os repetem:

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
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

O tipo do elemento precisa ser escrito no local de construção: `Stack{}` não consegue
inferir `T` do nada.

Uma struct pode ter vários parâmetros, e um método vê todos eles:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## O que um parâmetro de tipo pode fazer

V não tem sintaxe de restrição: `fn sum[T: int]` é um erro de sintaxe. Em vez disso, `T`
pode fazer o que os tipos com que você o instancia suportarem:

- Operadores: `>` funciona para `int`, `f64` e `string`, então `max[T]` funciona para
  eles. Uma struct sem `>` falha na instanciação.
- Métodos: uma função genérica pode chamar um método em `T` se todo tipo com que ela é
  chamada o tiver:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Conversões e reflexão: `T(0)` converte um literal (para tipos numéricos),
  e `T.name` é o nome do tipo em tempo de compilação:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Ramos de tempo de compilação: `$if T is int` é resolvido por instanciação:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Aprofundando

**A inferência funciona a partir dos argumentos, não do lado esquerdo.** `Stack{}` falha
com "could not infer generic type `T` in generic struct `Stack[T]`"; escreva
`Stack[int]{}`.

**Funções genéricas se compõem.** Uma função pode receber outra função, e os
parâmetros de tipo fluem:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Helpers genéricos de map precisam de dois parâmetros.** O tipo da chave e o do valor são
independentes:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**Métodos podem adicionar seu próprio parâmetro.** O `T` do receptor e o
`U` do método são separados:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Structs genéricas podem guardar options**, que é como um contêiner expressa um
slot vazio:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Outras formas genéricas existem**: interfaces (`interface Speaker[T]`), aliases de tipo
soma (`type Value[T] = Foo | Bar`), e aliases simples (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**Reflexão sobre uma struct genérica** está disponível em tempo de compilação:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `Stack{}` | Erro de compilação: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Erro de sintaxe: unexpected token `:` | V não tem restrições; use as operações de que precisa |
| `a > b` em uma struct `T` | Erro de compilação na instanciação | Dê ao tipo a operação, ou use outro tipo |
| Chamar `x.hello()` em um `T` sem `hello()` | Erro de compilação na instanciação | Só passe tipos que o implementam |
| Esquecer o tipo em um literal de struct | Erro de inferência | Escreva `Stack[int]{}` |

## Referência

| Forma | Significado |
|---|---|
| `fn f[T](x T) T` | Uma função genérica |
| `f[int](x)` | Instanciação explícita |
| `struct S[T] { }` | Uma struct genérica |
| `S[int]{}` | Instancie-a |
| `fn (s S[T]) m() T` | Um método em uma struct genérica |
| `fn (s S[T]) m[U](...)` | Um método com seu próprio parâmetro |
| `interface I[T] { }` | Uma interface genérica |
| `type L[T] = []T` | Um alias genérico |
| `T(0)`, `sizeof(T)`, `T.name` | Operações dentro de código genérico |
| `$if T is int { }` | Ramo de tipo em tempo de compilação |
| `$for field in T.fields { }` | Reflexão de campos em tempo de compilação |

## Exercícios

1. Escreva `min[T]` e chame com valores `int`, `f64` e `string`.
2. Escreva uma `Queue[T]` genérica com `push` e `pop() ?T`, e drene-a até ela
   retornar `none`.
3. Escreva `contains[T](items []T, x T) bool` usando `==`. Com quais tipos ela pode ser
   chamada, e por quê?
