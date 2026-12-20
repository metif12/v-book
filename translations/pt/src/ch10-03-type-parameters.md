# Parâmetros de tipo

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
