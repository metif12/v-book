# Appendice B: Operatori

V ha l'insieme di operatori che ti aspetti da un linguaggio della famiglia C, con alcune regole proprie: le operazioni non convertono i tipi implicitamente, e `&&`/`||` vanno in cortocircuito.

## Aritmetica

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| Operatore | Significato |
|---|---|
| `+` | Addizione (anche concatenazione di stringhe) |
| `-` | Sottrazione |
| `*` | Moltiplicazione |
| `/` | Divisione - tronca per gli interi |
| `%` | Resto (modulo) |
| `**` | Potenza (nuova nella 0.5.x) |

Gli operandi devono avere lo stesso tipo: `1 + 2.0` non compila. Converti esplicitamente (`f64(1) + 2.0`).

## Stringhe

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` concatena le stringhe; `+=` aggiunge. Non esiste un operatore di ripetizione di stringhe.

## Confronto

| Operatore | Significato |
|---|---|
| `==` | Uguale |
| `!=` | Diverso |
| `<` | Minore di |
| `>` | Maggiore di |
| `<=` | Minore o uguale |
| `>=` | Maggiore o uguale |

I confronti restituiscono `bool` e richiedono operandi comparabili dello stesso tipo.

## Logici

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| Operatore | Significato |
|---|---|
| `&&` | AND logico |
| `\|\|` | OR logico |
| `!` | NOT logico |

`boom()` non viene mai eseguita: l'operando sinistro decide già il risultato. Questo è il cortocircuito.

## Bitwise

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| Operatore | Significato |
|---|---|
| `&` | AND bitwise |
| `\|` | OR bitwise |
| `^` | XOR bitwise |
| `~` | NOT bitwise |
| `<<` | Shift a sinistra |
| `>>` | Shift a destra |

Funzionano sui tipi interi.

## Assegnazione

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| Operatore | Significato |
|---|---|
| `=` | Assegna a una variabile esistente |
| `:=` | Dichiara e inizializza |
| `+=` `-=` `*=` `/=` `%=` | Aritmetica e assegna |
| `&=` `\|=` `^=` `<<=` `>>=` | Bitwise e assegna |

## Incremento e decremento

`++` e `--` sono istruzioni, non espressioni:

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## Appartenenza e intervallo

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| Operatore | Significato |
|---|---|
| `in` | Appartenenza a un array o a una mappa |
| `is` | Test di tipo (interfacce e tipi sum) |
| `..` | Intervallo, limite superiore escluso |

## Precedenza in pratica

Nel dubbio, aggiungi le parentesi. Queste espressioni mostrano come V le raggruppa davvero - i valori stampati sono la risposta:

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## Non operatori

V non ha il ternario `? :` - usa invece un'espressione `if`:

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&` (indirizzo) e `*` (dereferenziazione) sono coperti in [Riferimenti](ch04-04-references.md).

## Avanti

[Appendice C: Riferimento Sintassi V](appendix-c-syntax-reference.md)
