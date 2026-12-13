# Definindo Structs

Uma struct agrupa valores relacionados sob um nome. É a forma de V de criar um novo
tipo que carrega dados, e é a forma que a maior parte dos dados de um programa assume.
Esta página cobre a declaração em si: campos, literais, padrões, sintaxe de
atualização, e os atributos que mudam como uma struct é construída ou organizada.

## O básico

Uma declaração lista campos como `nome tipo`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Um literal também pode ser posicional - os valores seguem a ordem da declaração - e um
literal vazio preenche todo campo omitido com seu padrão:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Literais posicionais são compactos, mas quebram silenciosamente quando um campo é
reordenado ou inserido. Use campos nomeados para qualquer coisa maior que um par.

Campos são imutáveis por padrão, mesmo através de uma variável `mut`. Para atribuir a um
campo, o campo em si precisa ser declarado sob `mut:` (ou com um `mut`
inline), e a variável precisa ser `mut`:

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

## Valores padrão

O padrão de um campo é escrito na declaração e se aplica sempre que um literal
não define aquele campo:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Sem um padrão, um campo recebe o valor zero do seu tipo: `0`, `false`, `''`,
`[]int{}` e assim por diante. É por isso que `Point{}` compila mesmo sem nomear
campos.

## Campos obrigatórios

`@[required]` remove essa conveniência: o campo precisa ser definido em todo literal.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Literais aninhados

Um campo cujo tipo é outra struct é preenchido com outro literal. O
nome do campo interno é escrito à esquerda, o valor à direita:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` alinha os nomes dos campos de um literal, e é por isso que os exemplos mostram
os dois-pontos em uma coluna.

## Sintaxe de atualização de struct

`...u` copia todo campo de `u` para o novo literal, depois os campos listados
depois dele sobrescrevem o que você quer mudar:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Este é o substituto de V para argumentos opcionais de construtor: a struct de origem
fornece os campos chatos, e o local da chamada nomeia só o que muda.

## Argumentos struct finais

Uma struct marcada `@[params]` pode ser passada como um literal final cujo nome e
chaves são omitidos:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Sem `@[params]`, a última chamada precisaria de pelo menos um campo:
`make_button(text: '')`. É assim que V obtém argumentos nomeados e opcionais
sem adicioná-los à linguagem.

## Literais de referência e structs anônimas

`&T{...}` constrói um valor de struct e produz uma referência a ele; o acesso a campo
parece igual:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Uma struct não precisa de nome quando é usada uma vez, por exemplo como
parâmetro ou tipo de campo:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Elas são convenientes para formas pontuais; uma vez que a forma é reutilizada, dê a ela um
nome.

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

## Próximo

[Métodos](ch05-02-methods.md)
