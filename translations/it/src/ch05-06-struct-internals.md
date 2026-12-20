# Struct Internals

## Stampare e confrontare

`println` stampa una struct campo per campo, e due struct dello stesso tipo
si confrontano con `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Una struct con un metodo `str()` stampa attraverso di esso - vedi
[Metodi](ch05-02-methods.md).

## Approfondimento

### L'assegnazione di una struct copia i campi, non i dati dietro di essi

Le struct sono tipi valore: `b := a` copia ogni campo. Per i campi scalari è
una copia completa, ma i campi array, mappa e stringa sono header che puntano a
dati condivisi, quindi la copia aliasa lo stesso buffer:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` resta `1`, ma anche `h.items` cambia. Clona il campo array quando
la copia deve essere indipendente: `h2.items = h.items.clone()`.

### Layout e attributi

I campi delle struct sono paddati per l'allineamento, che di solito è ciò che vuoi e
occasionalmente ciò che devi evitare quando la struct passa in C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` rimuove il padding (`5` byte invece di `8` qui). Usalo per
formati binari e interop con C, dove il layout fa parte del contratto.

Un campo di un byte si scrive `u8`: `byte` non è un tipo nel V attuale, quindi
`b byte` fallisce con un errore di tipo sconosciuto.

Un nome di campo può essere una parola chiave come `type` - è accettato in posizione
di campo:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` su una struct blocca ogni letterale dall'esterno del suo modulo, quindi il
solo modo di ottenere un valore è una funzione factory. È così che una libreria impone un
invariante durante la costruzione:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `p.x = 5` su un campo dichiarato `x int` | `` field `x` of struct `Point` is immutable `` | Dichiara il campo sotto `mut:` e la variabile `mut` |
| Manca un campo marcato `@[required]` | `` field `Request.id` must be initialized `` | Impostalo nel letterale |
| Letterale posizionale dopo aver riordinato i campi | I valori finiscono nei campi sbagliati, o errore di tipo | Usa campi con nome |
| Aspettarsi che una copia di struct copi in profondità gli array | Entrambe le copie condividono il buffer dell'array | Clona il campo esplicitamente |
| Chiamare una funzione `@[params]` senza campi | Funziona solo con `@[params]`; altrimenti `` expected 1 argument, but got 0 `` | Aggiungi l'attributo o passa un campo |
| Dare per scontato che `@[packed]` sia gratis | Il layout è esattamente la dimensione dei campi, senza padding di allineamento | Usalo solo per dati sensibili al layout |

## Riferimento

| Forma | Significato |
|---|---|
| `T{field: value}` | Letterale con nome |
| `T{value1, value2}` | Letterale posizionale, ordine di dichiarazione |
| `T{}` | Ogni campo impostato al suo default o valore zero |
| `&T{...}` | Un riferimento a un valore struct; l'espressione ha tipo `&T` |
| `...other` | Copia ogni campo di `other`, poi sovrascrive |
| `@[required]` | Il campo deve essere impostato in ogni letterale |
| `@[params]` | L'argomento struct finale può essere omesso |
| `@[noinit]` | Nessun letterale fuori dal modulo che dichiara |
| `@[packed]` | Nessun padding tra i campi |
| `struct { ... }` | Tipo struct anonimo |

## Esercizi

1. Modella un rettangolo con `width` e `height`, dagli un default di `1`, e stampa due istanze che differiscono in un campo.
2. Scrivi `fn birthday(u User) User` usando la sintassi di aggiornamento, poi stampa l'utente vecchio e quello nuovo.
3. Marca un campo `@[required]`, conferma che il letterale vuoto fallisce, poi costruiscine uno valido.

## Next

[Capitolo 6: Enum e Tipi Sum](ch06-enums-and-sum-types.md)
