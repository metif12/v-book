# Definire Struct

Una struct raggruppa valori correlati sotto un unico nome. È il modo di V di creare un nuovo
tipo che porta dati, ed è la forma che prende la maggior parte dei dati di un programma.
Questa pagina copre la dichiarazione in sé: campi, letterali, default, sintassi di
aggiornamento, e gli attributi che cambiano come una struct viene costruita o disposta.

## Le basi

Una dichiarazione elenca i campi come `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Un letterale può anche essere posizionale - i valori seguono l'ordine di dichiarazione - e un
letterale vuoto riempie ogni campo omesso con il suo default:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

I letterali posizionali sono compatti, ma si rompono silenziosamente quando un campo viene
riordinato o inserito. Usa campi con nome per qualsiasi cosa più lunga di una coppia.

I campi sono immutabili per impostazione predefinita, anche attraverso una variabile `mut`. Per assegnare a un
campo, il campo stesso deve essere dichiarato sotto `mut:` (o con un `mut` inline),
e la variabile deve essere `mut`:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## Valori predefiniti

Il default di un campo si scrive nella dichiarazione e si applica ogni volta che un letterale
non imposta quel campo:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Senza un default, un campo ottiene il valore zero del suo tipo: `0`, `false`, `''`,
`[]int{}` e così via. Ecco perché `Point{}` compila anche se non nomina
campi.

## Campi obbligatori

`@[required]` toglie quella comodità: il campo deve essere impostato in ogni letterale.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Letterali annidati

Un campo il cui tipo è un'altra struct si riempie con un altro letterale. Il
nome del campo interno si scrive a sinistra, il valore a destra:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` allinea i nomi dei campi di un letterale, ecco perché gli esempi mostrano
i due punti in una colonna.

## Sintassi di aggiornamento delle struct

`...u` copia ogni campo di `u` nel nuovo letterale, poi i campi elencati
dopo di esso sovrascrivono ciò che vuoi cambiare:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Questo è il sostituto di V per gli argomenti opzionali dei costruttori: la struct sorgente
fornisce i campi noiosi, e il punto di chiamata nomina solo ciò che cambia.

## Argomenti struct finali

Una struct marcata `@[params]` può essere passata come letterale finale di cui si omettono
nome e graffe:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Senza `@[params]`, l'ultima chiamata avrebbe bisogno di almeno un campo:
`make_button(text: '')`. È così che V ottiene argomenti con nome e opzionali
senza aggiungerli al linguaggio.

## Letterali di riferimento e struct anonime

`&T{...}` costruisce un valore struct e ne restituisce un riferimento; l'accesso ai campi
è identico:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Una struct non ha bisogno di un nome quando viene usata una volta, per esempio come
parametro o tipo di un campo:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Sono comode per forme usa e getta; quando la forma viene riusata, dalle un
nome.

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

## Avanti

[Metodi](ch05-02-methods.md)
