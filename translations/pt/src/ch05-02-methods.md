# Métodos

Um método é uma função com um receptor: o valor sobre o qual ela é chamada. O
receptor é escrito entre parênteses antes do nome:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` é especial: `println` e a interpolação de strings o chamam quando um tipo
o define, e é por isso que a struct imprime como `(10, 20)` em vez de seus campos
crus.

## Receptores de valor trabalham em uma cópia

Um receptor sem `mut` é uma cópia do valor. O método pode lê-lo, e
mudá-lo mudaria só a cópia:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` tem um receptor `mut`: ele muda o original, e a variável precisa ser
declarada `mut` no local da chamada. `peek` não pode mudar nada.

## Receptores ponteiro

`&T` como receptor passa o endereço em vez do valor - útil para structs grandes
que você só quer ler:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Métodos em aliases

Um alias de tipo também pode ter métodos, que é como você adiciona comportamento a um
primitivo:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

O cast `f64(c)` é necessário: um alias é um tipo distinto, e V converte
explicitamente.

## Encadeamento

Um método que retorna um valor pode ser encadeado:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Aprofundando

- Métodos vivem no namespace do tipo: `Point.str` e `Vec.str` não
  colidem, mas você não pode sobrecarregar um nome no mesmo tipo com diferentes
  tipos de parâmetro.
- Um receptor `mut` é passado por referência - a mesma regra de argumentos de função
  `mut` ([Funções](ch03-03-functions.md)).
- Conjuntos de métodos de interface são feitos de métodos, então um tipo "implementa" uma
  interface por ter os métodos certos (veja
  [Recursos Avançados](ch17-advanced-features.md)).

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Chamar um método `mut` em um valor não-`mut` | Erro de compilação | Declare a variável `mut` |
| Esperar que um receptor de valor mute | Ele muda uma cópia | Use um receptor `mut` |
| `fn str() string` sem receptor | É uma função comum, não um método | Adicione `(p Point)` |
| Esquecer o tipo do receptor | Erro de compilação | Escreva o receptor explicitamente |

## Exercícios

1. Dê a uma struct `Rectangle` métodos `area()` e `scale(factor int)`.
2. Defina `str()` em uma struct `Money` para imprimir como `12.50 USD`.
3. Adicione um alias `Celsius` e os métodos `fahrenheit()` e `kelvin()`.

## Próximo

[Structs Embutidas](ch05-03-embedded-structs.md)
