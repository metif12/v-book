# Struct Internals

## Imprimindo e comparando

`println` imprime uma struct campo a campo, e duas structs do mesmo tipo
comparam com `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Uma struct com um método `str()` imprime através dele - veja
[Métodos](ch05-02-methods.md).

## Aprofundando

### Uma atribuição de struct copia os campos, não os dados por trás deles

Structs são tipos de valor: `b := a` copia todo campo. Para campos escalares isso
é uma cópia completa, mas campos de array, map e string são cabeçalhos apontando para
dados compartilhados, então a cópia faz alias do mesmo buffer:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` continua `1`, mas `h.items` também muda. Clone o campo de array quando
a cópia precisa ser independente: `h2.items = h.items.clone()`.

### Layout e atributos

Campos de struct recebem padding para alinhamento, o que geralmente é o que você quer e
ocasionalmente o que você precisa evitar quando a struct cruza para C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` remove o padding (`5` bytes em vez de `8` aqui). Use-o para
formatos binários e interop com C, onde o layout faz parte do contrato.

Um campo de um byte é escrito `u8`: `byte` não é um tipo em V atual, então
`b byte` falha com um erro de tipo desconhecido.

Um nome de campo pode ser uma palavra-chave como `type` - ela é aceita em posição
de campo:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` em uma struct bloqueia todo literal de fora do seu módulo, então a
única forma de obter um valor é uma função fábrica. É como uma biblioteca impõe um
invariante durante a construção:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `p.x = 5` em um campo declarado `x int` | `` field `x` of struct `Point` is immutable `` | Declare o campo sob `mut:` e a variável `mut` |
| Esquecer um campo marcado `@[required]` | `` field `Request.id` must be initialized `` | Defina-o no literal |
| Literal posicional depois de reordenar campos | Valores caem nos campos errados, ou erro de tipo | Use campos nomeados |
| Esperar que uma cópia de struct copie arrays em profundidade | As duas cópias compartilham o buffer do array | Clone o campo explicitamente |
| Chamar uma função `@[params]` sem campos | Funciona só com `@[params]`; caso contrário `` expected 1 argument, but got 0 `` | Adicione o atributo ou passe um campo |
| Assumir que `@[packed]` é de graça | O layout é exatamente os tamanhos dos campos, sem padding de alinhamento | Use só para dados sensíveis a layout |

## Referência

| Forma | Significado |
|---|---|
| `T{field: value}` | Literal nomeado |
| `T{value1, value2}` | Literal posicional, ordem da declaração |
| `T{}` | Todo campo definido para seu padrão ou valor zero |
| `&T{...}` | Uma referência a um valor de struct; a expressão tem tipo `&T` |
| `...other` | Copia todo campo de `other`, depois sobrescreve |
| `@[required]` | O campo precisa ser definido em todo literal |
| `@[params]` | O argumento struct final pode ser omitido |
| `@[noinit]` | Sem literais fora do módulo declarante |
| `@[packed]` | Sem padding entre campos |
| `struct { ... }` | Tipo de struct anônima |

## Exercícios

1. Modele um retângulo com `width` e `height`, dê a ele um padrão de `1`, e imprima duas instâncias que diferem em um campo.
2. Escreva `fn birthday(u User) User` usando sintaxe de atualização, depois imprima o usuário antigo e o novo.
3. Marque um campo `@[required]`, confirme que o literal vazio falha, depois construa um válido.

## Next

[Capítulo 6: Enums e Tipos Soma](ch06-enums-and-sum-types.md)
