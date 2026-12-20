# Capítulo 5: Structs

Uma struct é um grupo nomeado de campos: um novo tipo construído a partir de existentes. É
assim que V modela um ponto, um usuário, uma configuração ou um nó de árvore, e é a forma
que a maior parte dos dados de um programa assume. V não tem classes - structs guardam os dados, e
métodos são funções anexadas a um tipo - então este capítulo cobre toda a
história de objetos: definir structs, dar métodos a elas, compô-las por
embedding, e controlar o que outros módulos podem ver.

## O básico

Uma declaração de struct lista campos como `nome tipo`, e um literal de struct os preenche
por nome:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

Campos são lidos com um ponto. Também existe uma forma posicional, `Point{10, 20}`,
que segue a ordem da declaração - útil para tipos curtos, arriscada quando a
ordem muda.

Campos de struct são imutáveis por padrão, e a variável que guarda a
struct também. Mudar um campo exige `mut` nos dois lugares:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` é um cabeçalho de seção: todo campo abaixo dele é mutável em uma
instância `mut`. `pub:`, `pub mut:` e formas inline como `pub mut d int` controlam
visibilidade e são cobertos em [Modificadores de Acesso](ch05-04-access-modifiers.md).

## Métodos

Um método é uma função cujo primeiro parâmetro é seu receptor:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Um receptor de valor trabalha em uma cópia; um receptor `mut` pode mudar o original.
`str()` é especial: `println` e a interpolação de strings o chamam, e é por isso que
`p` imprime como `(3, 4)` em vez do despejo padrão de campos. Os detalhes, incluindo
receptores ponteiro, estão em [Métodos](ch05-02-methods.md).

## Structs embutidas

Embedding coloca uma struct dentro de outra sem um nome de campo. Os campos e métodos do tipo interno
são promovidos para o externo:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Isto é composição, não herança: não há despacho virtual, e um
`Circle` não é um `Point`. Veja [Structs Embutidas](ch05-03-embedded-structs.md).

## Modificadores de acesso

Campos são privados ao seu módulo por padrão. `pub` torna um campo legível
de outros módulos, e `pub mut` o torna legível mas ainda gravável só
dentro do módulo pai:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

A matriz completa, mais a visibilidade de métodos e declarações, está em
[Modificadores de Acesso](ch05-04-access-modifiers.md).

## Aprofundando: uma cópia de struct é rasa

Atribuir uma struct copia seus campos. Campos escalares são copiados por inteiro, mas
campos de array, map e string são cabeçalhos apontando para dados compartilhados, então a cópia
compartilha esses dados:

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
}
```
```output
1
[99, 2]
```

`h.inner.n` continua `1` (a struct interna foi copiada), enquanto `h.items` muda
(o buffer do array é compartilhado). É a mesma divisão valor-versus-referência das
variáveis simples, descrita em
[Variáveis e Mutabilidade](ch03-01-variables.md).

Declarações de struct também aceitam atributos que mudam como literais são construídos
ou como o tipo é organizado. Os mais comuns são `@[required]` (um campo
precisa ser definido em todo literal), `@[params]` (um argumento struct final pode ser
omitido), `@[noinit]` (o tipo não pode ser construído fora do seu módulo) e
`@[packed]` (sem padding entre campos, para interop com C). Cada um é demonstrado em
[Definindo Structs](ch05-01-defining-structs.md).

## Neste capítulo

| Página | O que cobre |
|---|---|
| [Definindo Structs](ch05-01-defining-structs.md) | Declarações, literais, padrões, sintaxe de atualização, atributos |
| [Métodos](ch05-02-methods.md) | Receptores, `str()`, receptores ponteiro, encadeamento |
| [Structs Embutidas](ch05-03-embedded-structs.md) | Promoção de campos e métodos, conflitos de nomes |
| [Modificadores de Acesso](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, fronteiras de módulo |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `p.x = 5` em um campo declarado `x int` | `` field `x` of struct `Point` is immutable `` | Declare o campo sob `mut:` e a variável `mut` |
| Mudar um campo através de uma variável não-`mut` | A variável é imutável | Escreva `mut p := ...` |
| Assumir que uma cópia de struct copia arrays em profundidade | As duas cópias compartilham o buffer do array | Clone o campo: `h2.items = h.items.clone()` |
| Tratar embedding como herança | Um `Circle` não é aceito onde se espera um `Point` | Passe `c.Point`, ou use uma interface |
| Literal posicional depois de reordenar campos | Valores caem nos campos errados, ou erro de tipo | Use campos nomeados: `Point{x: 1, y: 2}` |

## Exercícios

1. Modele um `Book` com `title`, `author` e um campo `tags []string`, depois imprima com um método `str()`.
2. Dê a uma struct `Counter` um método `increment()` com receptor `mut` e chame-o três vezes.
3. Embute uma struct `Timestamp` em uma `Note`, depois chame o método promovido através da `Note`.

## Próximo

[Capítulo 6: Enums e Tipos Soma](ch06-enums-and-sum-types.md)
