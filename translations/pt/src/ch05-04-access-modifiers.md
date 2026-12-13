# Modificadores de Acesso

V esconde tudo por padrão. Você abre exatamente o que pretende compartilhar, em dois
níveis: declarações inteiras, e campos individuais de struct.

## Declarações são privadas ao seu módulo

Uma função, struct, enum, constante ou tipo é visível só dentro do seu próprio
módulo a menos que seja marcado `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Uma função pública pode retornar um tipo privado: o chamador pode usar o valor e
seus campos públicos sem nomear o tipo. Veja
[Sistema de Módulos](ch07-01-module-system.md) para como módulos são organizados.

## Campos de struct: cinco opções

Campos de struct são privados e imutáveis por padrão. `pub` e `mut` mudam
isso, como cabeçalho de seção ou inline antes de um único campo:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Modificadores inline mantêm a ordem da declaração:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Um modificador inline se aplica só àquele campo (ou grupo separado por vírgulas); os
campos seguintes voltam às regras da seção.

## O que cada combinação permite

| Modificador do campo | Mesmo módulo | Outro módulo |
|---|---|---|
| (nenhum) | leitura | sem acesso |
| `mut` | leitura + escrita | sem acesso |
| `pub` | leitura | leitura |
| `pub mut` | leitura + escrita | leitura + escrita |
| `__global` | leitura + escrita | leitura + escrita |

Um campo só é gravável se for `mut` ou `pub mut` (ou `__global`):
declarar a *variável* `mut` não basta. `pub` sozinho é somente leitura
em todo lugar, mesmo dentro do seu próprio módulo.

`__global` é deliberadamente feio - é uma válvula de escape meio global e não é
recomendado.

## Um exemplo completo

Tudo abaixo é um módulo, então todo campo é alcançável:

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
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

De outro módulo a mesma struct se lê de forma diferente:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## Métodos também têm visibilidade

Um método é `pub` como qualquer função:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## Aprofundando

- Visibilidade é verificada por módulo, não por arquivo: dois arquivos no mesmo módulo compartilham acesso.
- `pub` na struct é separado de `pub` nos seus campos - uma struct pública ainda pode ter campos privados.
- Campos privados ainda são inicializáveis de dentro do módulo com um literal de struct; fora, o literal não consegue nomeá-los.
- V recente também permite modificadores inline de campo (`pub mut d int`), que o vfmt preserva.

## Erros comuns

| Erro | Por quê | Correção |
|---|---|---|
| `u.name` de outro módulo | Campos privados são só do módulo | Adicione um método público |
| Struct é `pub`, campos não | Campos têm sua própria visibilidade | Marque os campos também |
| Esperar que `mut` exporte um campo | `mut` é privado ao módulo | Use `pub mut` |
| Escrever em um campo `pub` | `pub` é somente leitura em todo lugar | Use `pub mut` |

## Exercícios

1. Defina um `BankAccount` cujo saldo é privado, com métodos `pub` `balance()` e `deposit()`.
2. Explique o que `pub` em uma struct expõe e o que não expõe.
3. Por que `__global` é escrito assim?

## Próximo

[Capítulo 6: Enums e Tipos Soma](ch06-enums-and-sum-types.md)
