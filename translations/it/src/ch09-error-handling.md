# Capitolo 9: Gestione degli Errori

Nella maggior parte dei linguaggi un fallimento è un'eccezione: srotola lo stack e può atterrare
ovunque. In V un fallimento è un valore, e il chiamante deve occuparsene. Ci sono
due forme:

- **Option** `?T` - o un `T` o `none`. Usala quando l'unica risposta utile
  è "non c'è nulla".
- **Result** `!T` - o un `T` o un errore. Usala quando qualcosa è andato storto
  e il chiamante può voler sapere perché.

Il compilatore traccia entrambe, quindi non puoi usare il valore di una chiamata che fallisce senza
gestirlo o propagarlo. Questo capitolo copre i due tipi, il blocco `or`
che li gestisce, e come definire i tuoi tipi di errore. Le sue tre sezioni
entrano in dettaglio in ogni parte.

## Le basi

Una funzione option restituisce un valore o `none`:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Una funzione result restituisce un valore o un errore:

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

## Due forme, un'idea

| | Option `?T` | Result `!T` |
|---|---|---|
| Valore di successo | il `T` | il `T` |
| Valore di fallimento | `none` | un `IError` |
| Si propaga con | `?` | `!` |
| Si gestisce con | `or { }`, guardia `if` | `or { }`, guardia `if` |

La sintassi di gestione è la stessa per entrambe. Ciò che cambia è il valore di fallimento:
`none` non porta informazione, un errore porta un messaggio e un codice.

## Gestire un fallimento

`or { }` è il cavallo da tiro. Il blocco gira solo al fallimento, e la sua ultima
espressione è il valore di fallback:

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

Il blocco può anche lasciare la funzione invece di produrre un valore:

- `or { return }` - rinuncia, in una funzione senza valore di ritorno.
- `or { return none }` - trasforma il fallimento in `none`, in una funzione `?T`.
- `or { return err }` - inoltra il fallimento invariato, in una funzione `!T`.
- `or { panic(err) }` - interrompe, quando il fallimento non è recuperabile.

Una guardia `if` scompatta al successo e dà al fallimento il suo ramo:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Propagare

Dentro una funzione option, `?` dopo una chiamata restituisce `none` verso l'alto. Dentro una
funzione result, `!` restituisce l'errore verso l'alto:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` propaga solo un option e `!` propaga solo un result. Il compilatore
controlla che il chiamante restituisca il tipo corrispondente.

## Approfondimento

- **`err` ha uno scope.** Esiste solo dentro un blocco `or` o il ramo `else`
  di una guardia `if`. È un `IError`, con `msg()` e `code()`.
- **`main` non può fallire.** `fn main() !` è un errore di compilazione ("function `main`
  cannot return values"), quindi gestisci il result in `main`.
- **Gli option non sono booleani.** `if x` dove `x` è `?int` è un errore di compilazione;
  usa `if x != none`, una guardia `if`, o `or`.
- **`match` non scompatta.** In `match opt { none { } else { } }` il ramo
  `else` contiene ancora l'option, non il valore.
- **I canali possono portare un fallimento.** `ch.close(error('producer stopped'))`
  fa sì che `<-ch or { }` esponga quell'errore come `err` una volta drenato il buffer.

Un fallimento che non puoi gestire è un errore del programmatore, e `panic` è lo strumento
giusto: uno stato impossibile, un invariante rotto. Restituisci un errore per tutto ciò da cui
un chiamante potrebbe ragionevolmente riprendersi: un file mancante, input sbagliato,
una richiesta fallita. L'I/O della libreria standard restituisce errori; riserva `panic` agli
stati che non dovrebbero mai accadere.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `x := f()` quando `f` restituisce `!T` o `?T` | Errore di compilazione: la chiamata deve avere un blocco `or` o `!`/`?` | Aggiungi `or { ... }` o propaga |
| Scartare un result come istruzione | Avviso: dovrebbe avere un blocco `or` o `!` | Gestiscilo |
| `if x` dove `x` è `?int` | Errore di compilazione: tipo non-bool `?int` usato come condizione if | `if x != none`, o una guardia `if` |
| `or { none }` | Errore di compilazione: il blocco `or` deve fornire un valore di tipo `T` | `or { return none }` |
| `r()?` su un Result | Errore di deprecazione: propagare un Result come un Option | Usa `r()!` |
| `o()!` su un Option | Errore di compilazione: per propagare un Result, la chiamata deve restituire un Result | Usa `o()?` o `or` |
| `fn main() !` | Errore di compilazione: `main` non può restituire valori | Gestisci l'errore dentro `main` |
| Usare `err` fuori da `or`/`else` | Nome non definito | Sposta il codice nel blocco |

## Riferimento

| Forma | Significato |
|---|---|
| `?T` | Option: un `T` o `none` |
| `!T` | Result: un `T` o un `IError` |
| `!` | Result senza valore di successo |
| `none` | L'assenza di un valore |
| `error('message')` | Un valore di errore con un messaggio |
| `error_with_code('message', code)` | Un valore di errore con un messaggio e un codice |
| `x or { fallback }` | Scompatta, o esegue il blocco |
| `x?` | Propaga `none` (il chiamante restituisce `?T`) |
| `x!` | Propaga l'errore (il chiamante restituisce `!T`) |
| `if x := f() { } else { }` | Scompatta nel ramo di successo |
| `if x != none { }` | Controlla un option, scompattato dentro il ramo |
| `err` | Il fallimento dentro `or`/`else` |
| `err.msg()`, `err.code()` | Il messaggio e il codice dell'errore |

## Esercizi

1. Scrivi `half(n int) ?int` che restituisce `none` per un `n` dispari. Chiamala una volta
   con `or { 0 }` e una con `or { return }`.
2. Scrivi `read_text(path string) !string` attorno a `os.read_file`. Chiamala con
   `or { panic(err) }` e con una stringa di fallback.
3. Chiama una funzione `!int` da dentro una funzione `?int`. Leggi l'errore del
   compilatore, poi correggilo con `or { return none }`.

Il resto di questo capitolo copre ogni pezzo in ordine:
[Tipo Option](ch09-01-option-type.md), [Tipo Result](ch09-02-result-type.md),
e [Errori Personalizzati](ch09-03-custom-errors.md).
