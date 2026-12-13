# Visibilidade

Um módulo é uma fronteira, e a visibilidade decide o que a cruza. V esconde
tudo por padrão: uma declaração é usável só dentro do seu próprio módulo até
você marcá-la `pub`. Esse padrão é deliberado - a superfície de um módulo permanece pequena
a menos que seu autor a abra - e o compilador o impõe em cada local de uso.

## O básico

Comece com um pequeno módulo de biblioteca e um programa que o importa:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` ainda roda - `answer` a chama dentro do módulo - mas código fora de
`lib` não consegue nomeá-la.

### Tipos também têm visibilidade

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

De `main`, `lib.User` e `lib.Role` são usáveis; `lib.Session` e
`lib.Secret` não são:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Métodos

Um método é uma função com um receptor, então ele recebe `pub` como qualquer outra:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

De outro módulo, `inc` é chamável e `reset` não é
(`method 'lib.Counter.reset' is private`).

### Campos

Campos de struct têm sua própria visibilidade, independente da da struct. Os
modificadores são cabeçalhos de seção ou prefixos inline:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

Dentro do módulo dono todo campo é alcançável. De outro módulo a
mesma struct se lê bem diferente:

| Modificador do campo | Mesmo módulo | Outro módulo |
|---|---|---|
| (nenhum) | leitura + escrita | sem acesso |
| `mut` | leitura + escrita | sem acesso |
| `pub` | leitura + escrita | leitura |
| `pub mut` | leitura + escrita | leitura + escrita |

Duas linhas surpreendem as pessoas:

- `pub` é público mas **somente leitura** fora do módulo. Atribuir a ele falha
  com `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` é público **e gravável** fora do módulo. Não é "mutável
  só no módulo pai".

Literais de struct seguem as mesmas regras. De outro módulo você pode definir campos `pub`
e `pub mut`, mas nomear um campo privado falha com
`cannot access private field 'a' on 'lib.Mixed'`.

## Aprofundando

- **Visibilidade é por módulo, não por arquivo.** Dois arquivos em `lib/` compartilham
  acesso. Uma função privada em `lib.v` é chamável de `other.v` no mesmo
  diretório.
- **`v doc` é a visão da API.** `v doc lib` imprime só as declarações
  exportadas: constantes, funções, tipos, campos e métodos públicos. Se
  algo falta nessa saída, outros módulos não conseguem usá-lo.
- **Os erros nomeiam o caminho do módulo.** As mensagens incluem o caminho completo, como
  `function 'modC.lib.priv_fn' is private`, que é preciso mas verboso.
- **`pub` no tipo é separado de `pub` nos seus campos.** Uma struct pública
  com campos privados é normal: chamadores podem segurá-la e passá-la, mas só seu
  módulo pode ler ou escrever o estado escondido.
- **Aliases de tipo são transparentes.** Em 0.5.3 um `type Alias = string`
  não exportado ainda resolve de outro módulo, porque o alias é substituído por seu
  tipo subjacente. Marque-o `pub` de qualquer forma: `v doc` omite um alias privado, então ele
  não faz parte da API documentada.
- **Prefira métodos a campos `pub mut`.** Um campo público mutável deixa qualquer
  importador quebrar seus invariantes. Um campo privado mais métodos `pub fn` mantém
  as verificações em um só lugar.

## Erros comuns

| Erro | O que acontece | Correção |
|---|---|---|
| Chamar uma função privada de outro módulo | `function 'lib.priv_fn' is private` | Marque-a `pub`, ou exponha um wrapper público |
| Ler uma constante privada | `constant 'lib.priv_c' is private` | Adicione `pub` |
| Usar uma struct privada | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Declare-a `pub struct` |
| Ler um campo privado | `field 'lib.Mixed.a' is not public` | Marque o campo `pub` |
| Escrever em um campo `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | Use `pub mut` ou um método setter |
| Esperar que `mut` exporte um campo | Outros módulos ainda não conseguem vê-lo | Use `pub mut` |
| Nomear um campo privado em um literal | `cannot access private field 'a' on 'lib.Mixed'` | Use uma função construtora |
| Chamar um método privado | `method 'lib.PubStruct.priv_method' is private` | Adicione `pub` ao método |

## Referência

| Declaração | Visível fora do módulo? |
|---|---|
| `fn f()` | Não |
| `pub fn f()` | Sim |
| `const c = 1` | Não |
| `pub const c = 1` | Sim |
| `struct S {}` | Não |
| `pub struct S {}` | Sim |
| `enum E {}` / `pub enum E {}` | Não / Sim |
| `type A = int` / `pub type A = int` | O alias resolve de qualquer forma; `pub` o documenta |
| `fn (s S) m()` | Não |
| `pub fn (s S) m()` | Sim |

## Exercícios

1. Construa um módulo `bank` com um campo `balance` privado e métodos públicos
   `balance()` e `deposit()`. Tente mudar o saldo de `main`
   e leia o erro.
2. Adicione um campo `pub` e um campo `pub mut` à mesma struct. De outro
   módulo, descubra em qual você consegue atribuir e em qual não.
3. Rode `v doc` no seu módulo e compare a saída com o código-fonte. Quais
   declarações desapareceram?

## Próximo

[VPM](ch07-03-vpm.md)
