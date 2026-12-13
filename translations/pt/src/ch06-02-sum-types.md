# Tipos Soma

Um tipo soma é um tipo que guarda exatamente um de um conjunto fixo de outros tipos. É
a resposta de V para "este valor é ou um círculo ou um retângulo" sem
recorrer a uma interface ou a um blob sem tipo: o compilador conhece toda
variante possível, e um `match` pode tratar cada uma com os campos certos.

## O básico

Declare um tipo soma com `type Nome = A | B | C`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Passar um `Circle` onde se espera um `Shape` converte implicitamente. Dentro do
ramo `Circle` o compilador estreita `s` para `Circle`, então `s.radius` é legal.
A conversão também pode ser explícita: `Shape(c)`.

## `is` e `as`

`is` testa a variante, e dentro de um `if` estreita o tipo:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` converte um valor soma para uma variante quando você já sabe qual é:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Um cast `as` na variante errada é um panic em tempo de execução, não um erro de compilação.
O panic diz `as cast: cannot cast main.Rectangle to main.Circle`. Prefira
`match` ou uma verificação `is`.

## Várias variantes em um ramo

Um ramo pode listar mais de um tipo quando eles são tratados da mesma forma:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

O ramo não estreita para uma única variante, então você não pode ler campos específicos da variante
dentro dele.

## Métodos em um tipo soma

Métodos se anexam ao tipo soma como a qualquer outro tipo, e cada um faz match em
`self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitivos e arrays como variantes

Variantes não precisam ser structs - qualquer tipo serve, incluindo primitivos,
arrays e referências:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Aprofundando

### Matches precisam ser exaustivos

Toda variante do tipo soma precisa aparecer em um `match`, ou o compilador o rejeita:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Uma vez que toda variante está coberta, adicionar `else` é por si só um erro: o compilador
diz que o match é exaustivo e que `else` é desnecessário. Use `else` só enquanto
alguma variante estiver genuinamente não tratada.

### Igualdade e impressão

Valores soma comparam com `==` e `!=` quando seus payloads comparam, e imprimem como o
tipo soma envolvendo a variante:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Uma declaração `type` de um tipo só é um tipo distinto

`type One = Circle` não é um alias: é um novo tipo nomeado cuja única variante
é `Circle`, e imprime como `One(Circle{...})`.

### Tipos soma podem guardar referências

Uma variante pode ser uma referência, o que evita que uma estrutura recursiva copie
seus filhos:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Faltar uma variante no `match` | `` match must be exhaustive `` | Adicione o ramo ou `else` |
| `else` quando todas as variantes estão cobertas | `` match expression is exhaustive, `else` is unnecessary `` | Remova o `else` |
| `s.radius` sem estreitar | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Use um ramo `Circle` ou `if s is Circle` |
| `s as Circle` em um `Rectangle` | Panic em tempo de execução: `as cast: cannot cast ...` | Verifique com `is` primeiro, ou use `match` |
| Adicionar `none` como variante | `` named sum type cannot have none as its variant `` | Use `?Shape` para um tipo soma opcional |
| Esperar o despacho dinâmico de uma interface | Um tipo soma é um conjunto fechado de tipos concretos | Use uma interface para polimorfismo aberto |

## Referência

| Forma | Significado |
|---|---|
| `type S = A ...` | Declara um tipo soma; variantes são separadas por `|` |
| `S(a)` | Converte uma variante para o tipo soma |
| `match s { A { ... } B { ... } }` | Trata cada variante, estreitada |
| `s is A` | Testa a variante; estreita dentro de `if` |
| `s as A` | Converte para uma variante; entra em panic quando errada |

## Exercícios

1. Defina `type Expr = int | string`, depois escreva `describe(e Expr) string` com um `match`.
2. Adicione uma variante `Square` a `Shape` e um método `perimeter()` que trata toda variante.
3. Chame `as` na variante errada uma vez, leia o panic, depois reescreva com `is`.

## Próximo

[Pattern Matching](ch06-03-pattern-matching.md)
