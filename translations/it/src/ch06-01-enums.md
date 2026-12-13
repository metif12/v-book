# Enum

Un enum è un tipo con un insieme fisso di valori con nome. Trasforma un insieme di
costanti in un tipo che il compilatore può controllare, quindi una funzione che accetta un
`Color` non può ricevere un giorno della settimana. Ogni variante ha un valore intero
sotto il cofano, il che rende gli enum economici, hashable e facili da convertire.

## Dichiarare un enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

Dentro un ramo di `match`, `.up` significa `Direction.up` - il tipo è già
noto dal valore su cui si fa match. La scorciatoia funziona anche nelle assegnazioni
quando il tipo di destinazione è noto (`steps = .left`).

## Valori e conversione

Per impostazione predefinita la prima variante è `0` e ogni successiva è una in più, quindi un
enum si converte in `int`:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

Dopo un valore esplicito, la numerazione continua da lì:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` è `0` (uno dopo `-1`) e `d` è `11` (uno dopo `10`).

`E.from(n)` va nella direzione opposta e restituisce un result, perché non ogni intero
è una variante:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` fallisce con `invalid value` per un numero fuori intervallo.

## `str()` e nomi personalizzati

`str()` restituisce l'identificatore della variante come stringa, e `println` lo usa:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

Definire il tuo metodo `str()` sostituisce quel default:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## Tipi interi sottostanti

Per impostazione predefinita il tipo sottostante è `int`. `as` ne sceglie uno più stretto, il che
riduce la dimensione del valore:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Enum di flag

`@[flag]` rende le varianti bit flag - valori `1`, `2`, `4`, ... - così si
combinano con `|` e si testano con `&` o `.has()`:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

I flag sono ideali per insiemi di opzioni che viaggiano come un unico intero.

## Enum come chiavi di mappe

Gli enum sono hashable, quindi funzionano bene come chiavi di mappe - una tabella di stati, o un'
etichetta per opzione:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## Approfondimento

### I valori devono essere unici

Due varianti con lo stesso valore sono un errore di compilazione:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

Il compilatore suggerisce `@[_allow_multiple_values]` quando i duplicati sono
deliberati - per esempio alias dello stesso stato - ma usalo con parsimonia,
perché `str()` e `from()` possono nominare solo uno dei duplicati.

### È definita solo l'uguaglianza

`==` e `!=` funzionano sugli enum; l'ordinamento no:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

Converti con `int()` quando devi confrontare o fare aritmetica.

### Il cast di un intero a enum è unsafe

`E.from(n)` è controllato; un cast grezzo no, e V ti chiede di dirlo:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### I match sugli enum non sono controllati per esaustività

A differenza di un match su un tipo sum, un match su un enum non deve coprire ogni
variante. Se il valore non colpisce nessun ramo, il risultato è indefinito - spesso il valore
zero, a volte peggio. Copri sempre ogni variante, o aggiungi `else`.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Due varianti con lo stesso valore | `` enum value `1` already exists `` | Dai a ciascuna un valore unico, o attivalo con `@[_allow_multiple_values]` |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | Confronta `int(a) < int(b)` |
| `Color(2)` senza `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | Usa `Color.from(2)` |
| Un `match` non esaustivo su un enum | Compila; i valori non gestiti producono un risultato indefinito | Elenca ogni variante o aggiungi `else` |
| Aspettarsi che `str()` restituisca un'etichetta personalizzata | Restituisce l'identificatore a meno che tu non lo sovrascriva | Definisci `fn (e E) str() string` |

## Riferimento

| Forma | Significato |
|---|---|
| `enum E { a b c }` | Varianti con valori `0`, `1`, `2` |
| `enum E { a = 10 b }` | Valori espliciti e continuati |
| `enum E as u8` | Tipo intero sottostante più stretto |
| `@[flag] enum E` | Bit flag: `1`, `2`, `4`, ... |
| `E.a` / `.a` | Variante qualificata / scorciatoia |
| `int(e)` | L'intero sottostante |
| `e.str()` | Il nome della variante, o la tua sovrascrittura |
| `E.from(n)` | `!E` da un intero |
| `unsafe { E(n) }` | Cast non controllato da un intero |

## Esercizi

1. Modella un semaforo come enum con un metodo `next()` che cicla rosso, verde, giallo.
2. Scrivi un enum per i giorni della settimana con un metodo `is_weekend() bool`.
3. Dai a un enum `@[flag]` di permessi i valori `read`, `write`, `exec`; combina due e testa ciascuno con `has()`.

## Avanti

[Tipi Sum](ch06-02-sum-types.md)
