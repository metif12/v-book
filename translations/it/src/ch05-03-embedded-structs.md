# Struct Incorporate

L'incorporamento mette una struct dentro un'altra senza un nome di campo. I campi e i metodi della struct
interna sono promossi a quella esterna, ed è così che V
esprime le relazioni "ha un": un `Circle` ha un `Point`
e un raggio, e può usare direttamente i campi del punto.

## Incorporare un valore

Scrivi il nome del tipo da solo su una riga dentro la struct esterna:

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

Il campo incorporato mantiene il nome del suo tipo, quindi `p.Name.first` è sempre disponibile
come forma esplicita. La promozione è ciò che ti permette di scrivere `p.first`.

## Inizializzare i campi promossi

Un letterale può impostare direttamente i nomi promossi invece di costruire a mano la struct
interna:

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

Entrambi gli stili sono validi; la forma esplicita `Name: Name{...}` è più chiara quando
diverse struct incorporate condividono nomi di campo.

## Incorporare per i metodi

Il motivo comune per incorporare è la promozione dei metodi. Un piccolo tipo riutilizzabile porta
con sé il suo comportamento:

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

`Note` ha il suo `text` e `age_seconds` da `Timestamp`, senza
dichiarare nulla.

## Risolvere un conflitto di nomi

Quando due tipi incorporati espongono lo stesso nome, il riferimento è ambiguo e
il compilatore lo rifiuta:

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

La correzione è essere espliciti al punto di uso:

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

Un campo dichiarato sulla struct esterna stessa vince su un singolo campo incorporato
con lo stesso nome:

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

## Approfondimento

### Un metodo esterno sovrascrive uno promosso

Se il tipo esterno dichiara un metodo con lo stesso nome di un metodo di un tipo
incorporato, quello esterno vince per le chiamate dirette. Il metodo incorporato resta
raggiungibile attraverso il nome del campo:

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

`c.bump()` è il metodo promosso, `c.describe()` è quello di `Child`, e
`c.Base.describe()` è quello incorporato.

### Tra moduli, i membri esportati sono promossi

Incorporare una struct `pub` di un altro modulo promuove i suoi campi `pub` e
i metodi `pub`, così il tipo esterno può usarli come propri:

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

### L'incorporamento non è ereditarietà

Una struct incorporata è un valore dentro una struct, non una classe base. Non c'è
dispatch virtuale: una chiamata di metodo su un valore incorporato esegue il metodo proprio di quel valore.
E una `Note` non si può passare dove ci si aspetta un `Timestamp` - passa
`note.Timestamp` invece:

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

Se ti serve polimorfismo - una funzione che accetta diversi tipi - usa
un'interfaccia o un tipo sum; vedi
[Capitolo 6](ch06-enums-and-sum-types.md).

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `o.value` con due campi `value` incorporati | `` ambiguous field `value` `` | Qualifica: `o.Alpha.value` |
| Aspettarsi che i campi promossi siano un sottotipo | Una `Note` non è un `Timestamp` | Passa `note.Timestamp` |
| Dimenticare di inizializzare la struct incorporata | Ottiene il suo valore zero | Imposta `Name: Name{...}` o i campi promossi |
| Dare per scontato che un metodo esterno sia sovrascritto virtualmente | Il metodo esterno vince semplicemente per nome | Chiama `c.Base.describe()` per quello interno |

## Riferimento

| Forma | Significato |
|---|---|
| `struct Outer { Inner }` | Incorpora `Inner` come valore |
| `Outer{Inner: Inner{...}}` | Inizializza esplicitamente il valore incorporato |
| `Outer{field: ...}` | Inizializza direttamente i campi promossi |
| `o.field` | Accesso a un campo promosso |
| `o.Inner.field` | Accesso esplicito a un campo |
| `o.method()` | Chiamata a un metodo promosso o sovrascritto |
| `o.Inner.method()` | Chiama esplicitamente il metodo del tipo incorporato |

## Esercizi

1. Incorpora un `Rect` in un `Frame` e mostra un metodo promosso sul `Frame`.
2. Scrivi due struct che incorporano entrambe `Timestamp`, e chiama `age_seconds` su ciascuna.
3. Crea un conflitto di nomi deliberato e risolvilo essendo esplicito al punto di chiamata.

## Avanti

[Modificatori di Accesso](ch05-04-access-modifiers.md)
