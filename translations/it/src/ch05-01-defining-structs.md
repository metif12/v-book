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

## Avanti

[Metodi](ch05-02-methods.md)
