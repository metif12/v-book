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

## Próximo

[Métodos](ch05-02-methods.md)
