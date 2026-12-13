# Visibilità

Un modulo è un confine, e la visibilità decide cosa lo attraversa. V nasconde
tutto per impostazione predefinita: una dichiarazione è usabile solo dentro il proprio modulo finché
non la marchi `pub`. Quel default è deliberato - la superficie di un modulo resta piccola
a meno che il suo autore non la apra - e il compilatore lo impone a ogni punto di uso.

## Le basi

Parti da un piccolo modulo libreria e da un programma che lo importa:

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

`helper` viene comunque eseguita - `answer` la chiama dentro il modulo - ma il codice fuori da
`lib` non può nominarla.

### Anche i tipi hanno visibilità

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

Da `main`, `lib.User` e `lib.Role` sono usabili; `lib.Session` e
`lib.Secret` no:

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

### Metodi

Un metodo è una funzione con un receiver, quindi prende `pub` come qualsiasi altra:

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

Da un altro modulo, `inc` è chiamabile e `reset` no
(`method 'lib.Counter.reset' is private`).

### Campi

I campi delle struct hanno la loro visibilità, indipendente da quella della struct. I
modificatori sono intestazioni di sezione o prefissi inline:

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

Dentro il modulo proprietario ogni campo è raggiungibile. Da un altro modulo la
stessa struct si legge molto diversamente:

| Modificatore del campo | Stesso modulo | Altro modulo |
|---|---|---|
| (nessuno) | lettura + scrittura | nessun accesso |
| `mut` | lettura + scrittura | nessun accesso |
| `pub` | lettura + scrittura | lettura |
| `pub mut` | lettura + scrittura | lettura + scrittura |

Due righe sorprendono:

- `pub` è pubblico ma **di sola lettura** fuori dal modulo. Assegnargli fallisce
  con `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` è pubblico **e scrivibile** fuori dal modulo. Non è "mutabile
  solo nel modulo padre".

I letterali di struct seguono le stesse regole. Da un altro modulo puoi impostare i campi
`pub` e `pub mut`, ma nominare un campo privato fallisce con
`cannot access private field 'a' on 'lib.Mixed'`.

## Approfondimento

- **La visibilità è per modulo, non per file.** Due file in `lib/` condividono
  l'accesso. Una funzione privata in `lib.v` è chiamabile da `other.v` nella stessa
  directory.
- **`v doc` è la vista dell'API.** `v doc lib` stampa solo le dichiarazioni
  esportate: costanti, funzioni, tipi, campi e metodi pubblici. Se
  qualcosa manca da quell'output, gli altri moduli non possono usarlo.
- **Gli errori nominano il percorso del modulo.** I messaggi includono il percorso completo, come
  `function 'modC.lib.priv_fn' is private`, che è preciso ma prolisso.
- **`pub` sul tipo è separato da `pub` sui suoi campi.** Una struct pubblica
  con campi privati è normale: i chiamanti possono tenerla e passarla, ma solo il tuo
  modulo può leggere o scrivere lo stato nascosto.
- **Gli alias di tipo sono trasparenti.** Nella 0.5.3 un `type Alias = string` non esportato
  si risolve comunque da un altro modulo, perché l'alias viene sostituito dal suo
  tipo sottostante. Marcalo comunque `pub`: `v doc` omette un alias privato, quindi non
  fa parte dell'API documentata.
- **Preferisci i metodi ai campi `pub mut`.** Un campo pubblico mutabile lascia che qualsiasi
  importatore rompa i tuoi invarianti. Un campo privato più metodi `pub fn` tiene
  i controlli in un unico posto.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Chiamare una funzione privata da un altro modulo | `function 'lib.priv_fn' is private` | Marcala `pub`, o esponi un wrapper pubblico |
| Leggere una costante privata | `constant 'lib.priv_c' is private` | Aggiungi `pub` |
| Usare una struct privata | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Dichiara `pub struct` |
| Leggere un campo privato | `field 'lib.Mixed.a' is not public` | Marca il campo `pub` |
| Scrivere un campo `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | Usa `pub mut` o un metodo setter |
| Aspettarsi che `mut` esporti un campo | Gli altri moduli non possono comunque vederlo | Usa `pub mut` |
| Nominare un campo privato in un letterale | `cannot access private field 'a' on 'lib.Mixed'` | Usa una funzione costruttrice |
| Chiamare un metodo privato | `method 'lib.PubStruct.priv_method' is private` | Aggiungi `pub` al metodo |

## Riferimento

| Dichiarazione | Visibile fuori dal modulo? |
|---|---|
| `fn f()` | No |
| `pub fn f()` | Sì |
| `const c = 1` | No |
| `pub const c = 1` | Sì |
| `struct S {}` | No |
| `pub struct S {}` | Sì |
| `enum E {}` / `pub enum E {}` | No / Sì |
| `type A = int` / `pub type A = int` | L'alias si risolve in entrambi i casi; `pub` lo documenta |
| `fn (s S) m()` | No |
| `pub fn (s S) m()` | Sì |

## Esercizi

1. Costruisci un modulo `bank` con un campo `balance` privato e metodi pubblici
   `balance()` e `deposit()`. Prova a cambiare il saldo da `main`
   e leggi l'errore.
2. Aggiungi un campo `pub` e un campo `pub mut` alla stessa struct. Da un altro
   modulo, scopri quale puoi assegnare e quale no.
3. Esegui `v doc` sul tuo modulo e confronta il suo output con il sorgente. Quali
   dichiarazioni sono sparite?

## Avanti

[VPM](ch07-03-vpm.md)
