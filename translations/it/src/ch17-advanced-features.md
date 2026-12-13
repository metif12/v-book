# Capitolo 17: Funzionalità Avanzate

La maggior parte di V è codice ordinario: valori, funzioni, flusso di controllo. Questo capitolo
riguarda lo strato sopra - le parti del linguaggio che girano mentre il programma
viene ancora compilato. Gli attributi dicono qualcosa al compilatore su una
dichiarazione, `$if` e `$for` decidono cosa conterrà il programma, e l'overloading
degli operatori e la reflection a tempo di compilazione lasciano che un tipo si descriva. Usati bene,
rimuovono duplicazione e non costano nulla a runtime.

## Le basi

### Attributi

Un attributo è un'istruzione per il compilatore scritta in `@[...]` direttamente prima di una
dichiarazione. Si applica solo a quella dichiarazione, e diversi possono essere combinati
con `;`.

`@[deprecated]` marca un elemento come vecchio. Il compilatore avvisa ovunque venga
ancora usato, e un argomento aggiunge il motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Gli avvisi sono messaggi a tempo di compilazione su stderr - il programma gira comunque.

`@[inline]` chiede al compilatore C di incollare una funzione piccola nei suoi punti di
chiamata, rimuovendo l'overhead della chiamata al costo di un binario più grande:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca una funzione come una che fa cose pericolose. I chiamanti sono
avvisati a meno che non la chiamino dentro un blocco `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Condizioni a tempo di compilazione: `$if`

`$if` è un `if` che il compilatore valuta e rimuove. Il ramo falso non viene proprio
compilato, quindi può persino contenere codice che esiste solo su
un'altra piattaforma.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` è il flag che imposta `v -g`. `custom ?` è un flag tuo: il `?` significa
"è stato passato `-d custom`?", quindi `v -d custom run main.v` ribalta quel ramo. La
stessa forma funziona per i flag integrati - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - e la lista completa è nella sezione di riferimento.

### Cicli a tempo di compilazione: `$for`

`$for` svolge il suo corpo una volta per ogni elemento di una fonte che il compilatore conosce. Due
fonti quotidiane sono i segmenti di una stringa a tempo di compilazione e i valori di un
enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Ogni iterazione è codice generato: `segment` è un letterale stringa nel proprio
scope, e il `$if` è deciso separatamente per ognuno.

## Approfondimento

### `$if` nel codice generico

Dentro una funzione generica il parametro di tipo `T` è noto a tempo di compilazione, quindi
`$if T is ...` permette a una funzione di avere un corpo diverso per tipo - nessuna interfaccia,
nessun controllo di tipo a runtime:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Leggere i valori `-d` con `$d`

Un flag `-d` può portare un valore, e `$d('name', default)` lo legge a tempo di
compilazione. Il tipo segue il default:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` stampa `level = 3`; senza il flag si usa il default.

### Attributi che dipendono dalla build

`@[if condition]` compila una dichiarazione solo quando la condizione è vera, ed è così che
un helper solo-debug esiste nelle build debug e svanisce in quelle release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Solo le funzioni che non restituiscono nulla possono portare `@[if]`, perché un chiamante
non può usare un valore che potrebbe non esistere.

### Reflection a tempo di compilazione

Ogni struct porta metadati che il compilatore può leggere: i nomi e i tipi dei suoi
campi, e gli attributi scritti su di essi. `$for field in T.fields` percorre quei
metadati, e `$if field.typ is ...` li restringe.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` è l'accesso a un campo tramite un nome a tempo di compilazione. Funziona solo fuori
dall'interpolazione di stringhe - assegnalo prima a una locale.

La stessa macchina scrive il codice di validazione una volta per ogni campo:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

Il ciclo sparisce a tempo di compilazione: il programma finito contiene i controlli
svolti per i tre campi, e nulla che guardi i metadati a runtime.

I tipi sum espongono le loro varianti allo stesso modo:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Anche i metodi possono essere riflessi. `$method()` chiama il metodo che il ciclo sta
attualmente guardando:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Overloading degli operatori

V è deliberatamente conservativo sull'overloading degli operatori, ma lo permette per
una breve lista di operatori su tipi definiti dall'utente. Un operatore è un metodo il cui
nome è l'operatore:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Definire `+` genera anche `+=`, e definire `==` e `<` genera `!=`,
`>`, `<=` e `>=` - ecco perché quei quattro non si possono scrivere da soli:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

L'indicizzazione si sovraccarica con `[]`, e l'assegnazione attraverso un indice con `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `@[if debug]` su una funzione che restituisce un valore | Errore di compilazione: solo le funzioni che NON restituiscono valori possono avere tag `@[if debug]` | Restituisci attraverso un parametro, o sposta `$if` nel corpo |
| `$for x in some_array` | Il corpo non gira mai, silenziosamente - `$for` non è un ciclo a runtime | Usa un normale `for` per gli array |
| `println('${u.$(field.name)}')` | Errore di parsing: unexpected token `${`, expecting name | Leggilo in una locale: `value := u.$(field.name)` |
| Definire `>` o `!=` | Errore di compilazione: sono generati automaticamente da `==` e `<` | Definisci invece `==` e `<` |
| Chiamare una funzione `@[unsafe]` fuori da `unsafe` | Avviso: deve essere chiamata da un blocco `unsafe` | Avvolgi la chiamata in `unsafe { }` |
| `$if sizeof(int) == 1` | Errore di compilazione: impossibile valutare la condizione a tempo di compilazione | Usa un `if` a runtime, o `$compile_error` dentro un `$if` supportato |

## Riferimento

### Attributi

| Attributo | Effetto |
|---|---|
| `@[deprecated]` | Avvisa dove la dichiarazione viene usata |
| `@[deprecated: 'reason']` | Lo stesso, con il motivo nell'avviso |
| `@[inline]` / `@[noinline]` | Chiede al compilatore C di inlineare (o non inlineare) una funzione |
| `@[unsafe]` | Marca una funzione unsafe; i chiamanti sono avvisati fuori da `unsafe` |
| `@[if flag]` | Compila la dichiarazione solo quando `flag` è vera; le funzioni non devono restituire nulla |
| `@[direct_array_access]` | Si fida degli indici di array del programmatore nella funzione, saltando i controlli dei limiti |
| `@[heap]` | Alloca sempre la struct sull'heap (vedi [Capitolo 18](ch18-memory-management.md)) |
| `@[packed]` | Impacchetta i campi della struct senza padding (vedi [Capitolo 18](ch18-memory-management.md)) |

### Forme a tempo di compilazione

| Forma | Significato |
|---|---|
| `$if cond { } $else { }` | Compila solo il ramo corrispondente |
| `$if flag ? { }` | Ramo su un `-d flag` |
| `$if cond { a } $else { b }` | Lo stesso, come espressione |
| `$for field in T.fields` | Svolge sui campi della struct |
| `$for e in T.values` | Svolge sui valori dell'enum |
| `$for v in T.variants` | Svolge sulle varianti del tipo sum |
| `$for m in T.methods` | Svolge sui metodi |
| `$for a in T.attributes` | Svolge sugli attributi della dichiarazione |
| `$for part in 'a/b'.split('/')` | Svolge su una divisione di stringa a tempo di compilazione |
| `$d('name', default)` | Legge il valore di `-d name=value` |
| `$(field.name)` | Accede a un campo con il suo nome riflesso |
| `$method(args)` | Chiama un metodo con il suo nome riflesso |
| `$embed_file(path)` | Incorpora un file nell'eseguibile a tempo di compilazione |
| `$compile_error('msg')` / `$compile_warn('msg')` | Ferma / avvisa la compilazione |

### Condizioni `$if`

| Condizione | Vera quando |
|---|---|
| `windows`, `linux`, `macos` | Si compila per quel sistema operativo |
| `x64` | Si compila per un target a 64 bit |
| `debug` | Compilato con `-g` |
| `test` | Compilato da `v test` |
| `prealloc` | Compilato con `-prealloc` |
| `autofree` | Compilato con `-autofree` |
| `ownership` | Compilato con `-ownership` |
| `gcboehm` | Usa il collector Boehm |
| `vgc` | Usa il collector di V |
| `myflag ?` | Compilato con `-d myflag` |

### Operatori che puoi sovraccaricare

| Operatore | Forma del metodo | Note |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | L'assegnazione composta è generata |
| `< ==` | `fn (a T) < (b T) bool` | Generano `> <= >=` e `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lettura per indice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Scrittura per indice |

## Esercizi

1. Scrivi un wrapper `@[deprecated: 'use area2']` attorno a una funzione, chiamalo, e leggi l'avviso.
2. Scrivi `fn sum[T](values []T) T` che compila solo per `T` numerici usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Aggiungi un metodo `validate` che usa `$for field in Config.fields` per rifiutare stringhe vuote, e un attributo `@[json: 'name']` su un campo che il ciclo stampa.

## Avanti

[Capitolo 18: Gestione della Memoria](ch18-memory-management.md)
