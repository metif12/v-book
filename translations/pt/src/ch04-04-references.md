# Referências

Uma referência - escrita `&T` - é um valor que aponta para outro valor. Ela tem
dois usos cotidianos: evitar copiar dados grandes, e deixar uma função mudar o
valor do chamador.

## Endereços e desreferenciamento

`&x` é o endereço de `x`; `*p` lê o valor no endereço `p`:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` é um `&int` e `q` é um `&Point`. O tipo diz o que está do outro lado.

## Referências como parâmetros

Um parâmetro ponteiro evita copiar uma struct grande. Para mudar o valor por trás dele,
tanto o parâmetro quanto o argumento precisam ser marcados `mut`:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

A forma usual é a mesma ideia sem escrever `&` no local da chamada: um parâmetro
struct `mut` já é passado por referência:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` só é permitido para arrays, interfaces, maps, ponteiros, structs e
seus aliases. Um número não pode ser passado mutavelmente - retorne o novo valor:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## Arrays já são parecidos com referência

Uma variável de array guarda um cabeçalho apontando para seu buffer, então uma função com um
parâmetro de array `mut` muda os elementos do chamador:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## Métodos com receptores ponteiro

Métodos são funções com um receptor; `mut` no receptor funciona da mesma
forma (veja [Structs](ch05-structs.md)):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## Tempos de vida: uma referência não deve sobreviver ao seu valor

Uma referência só é válida enquanto o valor para o qual aponta estiver vivo. Retornar o
endereço de uma variável local é um bug - o frame já sumiu quando o chamador o lê:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V não tem anotações de tempo de vida estilo Rust; ele verifica o que consegue em
tempo de compilação, e o resto é sua responsabilidade.

## Aprofundando

- O endereço de um local é um endereço de stack. `&x` é permitido em código seguro, mas
  guardá-lo além da vida da variável não é seguro.
- Aritmética de ponteiros (`p + 1`) só está disponível dentro de `unsafe` - veja
  [Capítulo 12: Recursos Avançados](ch12-advanced-features.md).
- A interop com C passa ponteiros crus (`voidptr`) pela fronteira; as regras para
  mantê-los vivos estão em [Interop com C](ch15-c-interop.md).

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `fn f(mut x int)` | Erro de compilação: argumentos mutáveis só são permitidos para arrays, interfaces, maps, ponteiros, structs ou seus aliases | Retorne o novo valor |
| `bump(c)` para `fn bump(mut c Counter)` | Erro de compilação: o argumento não é mutável | Chame `bump(mut c)` |
| Ler através de um ponteiro obsoleto | Comportamento indefinido | Mantenha o dono vivo |
| Esperar que `&` copie | Ele aponta; não clona | Use `.clone()` para uma cópia |

## Referência

| Forma | Significado |
|---|---|
| `&x` | Endereço de `x` |
| `p := &T{}` | Ponteiro para um novo valor de struct |
| `*p` | O valor para o qual `p` aponta |
| `p.field` | Acesso a campo através de um ponteiro (desreferência automática) |
| `fn f(x &T)` | Ler através de um ponteiro |
| `fn f(mut x &T)` + `f(mut &x)` | Mudar através de um ponteiro |
| `fn f(mut x T)` + `f(mut x)` | A forma usual de mudar um argumento struct |

## Exercícios

1. Escreva `fn swap(mut a int, mut b int)` - depois explique por que não compila, e escreva `swap(a int, b int) (int, int)` no lugar.
2. Faça uma struct `Counter` com métodos `inc()` e `reset()` e chame ambos.
3. Preveja o que `println(*q)` imprime para um `&Point` - depois verifique.

## Próximo

[Memory Internals](ch04-05-memory-internals.md)
