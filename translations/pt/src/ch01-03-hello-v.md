# Olá, V!

Um programa um pouco mais interessante:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Salve como `hello.v` e execute:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Interpolação de strings

`${expr}` dentro de uma string entre aspas simples avalia a expressão e converte
seu resultado em texto:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Qualquer expressão funciona, não só um nome: aritmética, chamadas de função,
acesso a campos.

Para uma variável simples as chaves podem ser omitidas:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` é açúcar para `${name}`; qualquer coisa mais complexa precisa das chaves.

## A interpolação converte; `+` não

`+` exige que os dois lados sejam do mesmo tipo, então um número não pode ser colado a uma
string:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

A interpolação é a solução - ela converte qualquer coisa:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variáveis

`:=` declara uma variável e a inicializa. O tipo é inferido:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Variáveis são imutáveis por padrão - veja
[Variáveis e Mutabilidade](ch03-01-variables.md) para `mut`.

## A interpolação chama `str()`

Para uma struct, `${value}` usa seu método `str()` quando ele existe:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

É assim que tipos customizados se imprimem bonito - veja
[Métodos](ch05-02-methods.md).

## Próximo

[Capítulo 2: Construindo um Projeto](ch02-building-a-project.md)
