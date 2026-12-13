# Structs Embutidas

Embedding coloca uma struct dentro de outra sem um nome de campo. Os campos e métodos da struct
interna são promovidos para a externa, que é como V
expressa relações "tem um" sem herança: um `Circle` tem um `Point`
e um raio, e pode usar os campos do ponto diretamente.

## Embutindo um valor

Escreva o nome do tipo sozinho em uma linha dentro da struct externa:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

O campo embutido mantém seu nome de tipo, então `p.Name.first` está sempre disponível
como a forma explícita. A promoção é o que te deixa escrever `p.first`.

## Inicializando campos promovidos

Um literal pode definir os nomes promovidos diretamente em vez de construir a struct interna
à mão:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Os dois estilos são válidos; a forma explícita `Name: Name{...}` é mais clara quando
várias structs embutidas compartilham nomes de campo.

## Embutindo para métodos

O motivo comum para embutir é a promoção de métodos. Um tipo pequeno e reutilizável traz
seu comportamento consigo:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` tem `text` próprio e `age_seconds` de `Timestamp`, sem
declarar nada.

## Resolvendo um conflito de nomes

Quando dois tipos embutidos expõem o mesmo nome, a referência é ambígua e
o compilador a recusa:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

A correção é ser explícito no ponto de uso:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Um campo declarado na própria struct externa vence um único campo embutido
com o mesmo nome:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Aprofundando

### Um método externo sobrepõe um promovido

Se o tipo externo declara um método com o mesmo nome de um método de um tipo embutido,
o externo vence para chamadas diretas. O método embutido continua
alcançável através do nome do campo:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` é o método promovido, `c.describe()` é o de `Child`, e
`c.Base.describe()` é o embutido.

### Através de módulos, membros exportados são promovidos

Embutir uma struct `pub` de outro módulo promove seus campos `pub` e
métodos `pub`, então o tipo externo pode usá-los como se fossem seus:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Embutir não é herança

Uma struct embutida é um valor dentro de uma struct, não uma classe base. Não há
despacho virtual: uma chamada de método em um valor embutido roda o método do próprio
valor. E uma `Note` não pode ser passada onde se espera um `Timestamp` - passe
`note.Timestamp`:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Se você precisa de polimorfismo - uma função aceitando vários tipos - use uma
interface ou um tipo soma; veja
[Capítulo 6](ch06-enums-and-sum-types.md).

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| `o.value` com dois campos `value` embutidos | `` ambiguous field `value` `` | Qualifique: `o.Alpha.value` |
| Esperar que campos promovidos sejam um subtipo | Uma `Note` não é um `Timestamp` | Passe `note.Timestamp` |
| Esquecer de inicializar a struct embutida | Ela recebe seu valor zero | Defina `Name: Name{...}` ou os campos promovidos |
| Assumir que um método externo é sobrescrito virtualmente | O método externo simplesmente vence por nome | Chame `c.Base.describe()` para o interno |

## Referência

| Forma | Significado |
|---|---|
| `struct Outer { Inner }` | Embute `Inner` como um valor |
| `Outer{Inner: Inner{...}}` | Inicializa o valor embutido explicitamente |
| `Outer{field: ...}` | Inicializa campos promovidos diretamente |
| `o.field` | Acesso a campo promovido |
| `o.Inner.field` | Acesso explícito a campo |
| `o.method()` | Chamada de método promovida ou sobrescrita |
| `o.Inner.method()` | Chame o método do tipo embutido explicitamente |

## Exercícios

1. Embute um `Rect` em um `Frame` e mostre um método promovido no `Frame`.
2. Escreva duas structs que ambas embutem `Timestamp`, e chame `age_seconds` em cada.
3. Crie um conflito de nomes deliberado e corrija sendo explícito no local da chamada.

## Próximo

[Modificadores de Acesso](ch05-04-access-modifiers.md)
