# Modificatori di Accesso

V nasconde tutto per impostazione predefinita. Apri esattamente ciò che intendi condividere, a due
livelli: intere dichiarazioni, e singoli campi di struct.

## Le dichiarazioni sono private al loro modulo

Una funzione, struct, enum, costante o tipo è visibile solo dentro il proprio
modulo a meno che non sia marcato `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Una funzione pubblica può restituire un tipo privato: il chiamante può usare il valore e
i suoi campi pubblici senza nominare il tipo. Vedi
[Sistema di Moduli](ch07-01-module-system.md) per come sono disposti i moduli.

## Campi delle struct: cinque opzioni

I campi delle struct sono privati e immutabili per impostazione predefinita. `pub` e `mut` cambiano
questo, come intestazione di sezione o inline prima di un singolo campo:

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

I modificatori inline mantengono l'ordine di dichiarazione:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Un modificatore inline si applica solo a quel campo (o gruppo separato da virgole); i
campi successivi tornano alle regole della sezione.

## Cosa permette ogni combinazione

| Modificatore del campo | Stesso modulo | Altro modulo |
|---|---|---|
| (nessuno) | lettura | nessun accesso |
| `mut` | lettura + scrittura | nessun accesso |
| `pub` | lettura | lettura |
| `pub mut` | lettura + scrittura | lettura + scrittura |
| `__global` | lettura + scrittura | lettura + scrittura |

Un campo è scrivibile solo se è `mut` o `pub mut` (o `__global`):
dichiarare `mut` la *variabile* non basta. `pub` da solo è di sola lettura
ovunque, anche dentro il suo modulo.

`__global` è deliberatamente brutto - è una via di fuga globaleggiante e non è
raccomandato.

## Un esempio svolto

Tutto qui sotto è un solo modulo, quindi ogni campo è raggiungibile:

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

Da un altro modulo la stessa struct si legge diversamente:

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

## Anche i metodi hanno visibilità

Un metodo è `pub` come qualsiasi funzione:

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

## Approfondimento

- La visibilità è controllata per modulo, non per file: due file nello stesso modulo condividono l'accesso.
- `pub` sulla struct è separato da `pub` sui suoi campi - una struct pubblica può comunque avere campi privati.
- I campi privati sono comunque inizializzabili dall'interno del modulo con un letterale di struct; fuori, il letterale non può nominarli.
- Il V recente permette anche modificatori di campo inline (`pub mut d int`), che vfmt preserva.

## Errori comuni

| Errore | Perché | Correzione |
|---|---|---|
| `u.name` da un altro modulo | I campi privati sono solo del modulo | Aggiungi un metodo pubblico |
| La struct è `pub`, i campi no | I campi hanno la loro visibilità | Marca anche i campi |
| Aspettarsi che `mut` esporti un campo | `mut` è privato al modulo | Usa `pub mut` |
| Scrivere un campo `pub` | `pub` è di sola lettura ovunque | Usa `pub mut` |

## Esercizi

1. Definisci un `BankAccount` il cui saldo è privato, con i metodi `pub` `balance()` e `deposit()`.
2. Spiega cosa espone e cosa non espone `pub` su una struct.
3. Perché `__global` si scrive così?

## Avanti

[Capitolo 6: Enum e Tipi Sum](ch06-enums-and-sum-types.md)
