# Tipo Result

Un result è un valore che può portare un fallimento: `!T` è o un `T` o un errore.
A differenza di un'eccezione, l'errore è un valore ordinario restituito al chiamante, quindi
nulla srotola lo stack e nulla viene lanciato oltre il tuo codice. Il compilatore
ti obbliga a guardarlo.

## Le basi

Una funzione che restituisce `!T` o restituisce un valore o un errore:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

Il blocco `or` gira al fallimento. Qui il ramo di fallimento stampa ed esce, quindi
il percorso di successo può usare `n` direttamente.

## Il valore dell'errore

Dentro un blocco `or` il fallimento è disponibile come `err`, un `IError` con un
messaggio e un codice numerico:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` crea un errore con codice 0; `error_with_code` imposta entrambi.
Gli errori che vengono dalla libreria standard spesso portano un codice - un errore `os`
per un file mancante ha codice 2.

Un percorso di fallimento realistico, con il messaggio prodotto dal parser:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Gestire un fallimento

Il blocco `or` può produrre il valore di fallback:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

Può anche lasciare la funzione: `or { return err }` inoltra il fallimento
invariato, e `or { panic(err) }` interrompe.

Una guardia `if` scompatta al successo, e il suo ramo `else` ha `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Propagare

`!` dopo una chiamata restituisce l'errore al tuo chiamante:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` fa la stessa cosa esplicitamente, ed è l'idioma quando devi
eseguire codice in mezzo:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Approfondimento

**Un result può non portare alcun valore.** `!` da solo significa "può fallire, nulla in caso
di successo" - la forma di una validazione o di una scrittura:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Un result può portare più valori.** `!(int, int)` è una coppia o un errore,
e `or` fornisce una coppia:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` non può restituire un result.** `fn main() !` è un errore di compilazione: `main`
non può restituire valori. Gestisci il fallimento dentro `main`.

**`?` e `!` non sono intercambiabili.** Usare `?` su una chiamata result è
deprecato - il compilatore dice "propagating a Result like an Option is
deprecated, use `r(n)!`". Usare `!` su una chiamata option è un errore di compilazione ("to
propagate a Result, the call must also return a Result type").

**I canali possono riportare un fallimento alla chiusura.** `ch.close(error('...'))` memorizza un
errore nel canale; una volta drenato il buffer, leggere da esso esegue il blocco
`or` con quell'errore in `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `x := f()` quando `f` restituisce `!T` | Errore di compilazione: la chiamata deve avere un blocco `or` o `!` | Aggiungi `or { ... }` o `!` |
| Scartare un result come istruzione | Avviso: dovrebbe avere un blocco `or` o `!` | Gestiscilo |
| `r()?` su un Result | Errore di deprecazione | `r()!` |
| `o()!` su un Option | Errore di compilazione: la chiamata deve restituire un Result | `o()?` o `or` |
| `fn main() !` | Errore di compilazione: `main` non può restituire valori | Gestisci l'errore in `main` |
| Usare `err` fuori da `or`/`else` | Nome non definito | Sposta il codice dentro il blocco |
| Un blocco `or` senza valore per una chiamata `!T` | Errore di compilazione: il blocco deve fornire un `T` | Restituisci un valore, o `return`/`panic` |

## Riferimento

| Forma | Significato |
|---|---|
| `!T` | Un `T` o un `IError` |
| `!` | Può fallire, nessun valore di successo |
| `error('message')` | Un errore con codice 0 |
| `error_with_code('message', code)` | Un errore con un codice |
| `x or { fallback }` | Scompatta, o usa il fallback |
| `x or { return err }` | Scompatta, o propaga |
| `x or { panic(err) }` | Scompatta, o interrompi |
| `x!` | Propaga l'errore (il chiamante restituisce `!T`) |
| `if x := f() { } else { }` | Scompatta; `err` è disponibile in `else` |
| `err.msg()`, `err.code()` | Il messaggio e il codice dell'errore |
| `!(A, B)` | Un result con più valori |

## Esercizi

1. Scrivi `safe_div(a int, b int) !int` che restituisce
   `error('division by zero')` quando `b == 0`. Gestiscilo una volta con un default
   e una con `return err`.
2. Scrivi una funzione `!(int, int)` e destrutturala in un blocco `or`.
3. Apri un canale, chiudilo con `error('stopped')`, e stampa il messaggio
   dal blocco `or` di una ricezione.

## Avanti

[Errori Personalizzati](ch09-03-custom-errors.md)
