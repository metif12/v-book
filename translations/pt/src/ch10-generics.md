# Capítulo 10: Generics

Generics permitem que você escreva código que funciona com qualquer tipo. Um parâmetro de tipo - o
`T` em `[T]` - representa um tipo concreto escolhido pelo chamador, então uma definição de `Stack`
serve `Stack[int]`, `Stack[string]` e todo outro tipo de elemento
sem abrir mão da tipagem estática.

V resolve generics em tempo de compilação. Para cada tipo que você usa, o compilador
produz uma versão concreta do código - a saída C de um programa que chama
`max[int]` e `max[f64]` contém duas funções separadas, uma por tipo.

## Neste capítulo

- [Funções genéricas](ch10-01-generic-functions.md)
- [Structs genéricas](ch10-02-generic-structs.md)
- [Parâmetros de tipo](ch10-03-type-parameters.md)
- [Generics e Comptime](ch10-04-by-example-generics-and-comptime.md)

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
