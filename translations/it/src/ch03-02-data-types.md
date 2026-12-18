# Tipi di Dato

V è tipizzato staticamente: ogni valore ha un tipo che il compilatore conosce prima che il
programma giri. I tipi decidono cosa sta in una variabile, cosa significa un'operazione,
e quali errori vengono intercettati a tempo di compilazione invece che in produzione.

## Tipi primitivi

| Tipo | Dimensione (byte) | Intervallo o significato |
|---|---|---|
| `i8` | 1 | -128 a 127 |
| `i16` | 2 | -32.768 a 32.767 |
| `i32` | 4 | -2^31 a 2^31-1 |
| `i64` | 8 | -2^63 a 2^63-1 |
| `int` | parola della piattaforma | 8 byte su 64-bit, 4 su 32-bit |
| `u8` | 1 | 0 a 255 |
| `u16` | 2 | 0 a 65.535 |
| `u32` | 4 | 0 a 2^32-1 |
| `u64` | 8 | 0 a 2^64-1 |
| `f32` | 4 | virgola mobile a 32-bit |
| `f64` | 8 | virgola mobile a 64-bit |
| `bool` | 1 | `true` o `false` |
| `rune` | 4 | un code point Unicode (`u32`) |
| `string` | header | testo UTF-8 |

`i128` e `u128` esistono anch'essi per gli interi a 128 bit.

Il codice V più vecchio usa `byte`; è stato rimosso. Scrivi `u8`.

`isize` e `usize` sono i vecchi nomi di `int` e `uint`; il V attuale
li depreca. Ricorda che `int` è la larghezza del puntatore del target - usa
`i64`/`i32` (o `u64`/`u32`) quando la dimensione non deve dipendere dal target.

## Interi

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

Un letterale da solo è un `int`. Converti con `T(value)` quando ti serve un'altra
larghezza:

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## Aritmetica degli interi

`/` tra interi butta via il resto; `%` lo restituisce:

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

L'overflow avvolge silenziosamente - non c'è panic:

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

Quello è il minimo di `i64`. Controlla i tuoi intervalli prima di fare aritmetica su valori
che possono crescere.

## Float

`f64` è il tipo float predefinito; `f32` dimezza la memoria per meno precisione.

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

Il floating point è un'approssimazione - non confrontare mai due float con `==`.

## Booleani

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` e `||` vanno in cortocircuito: il lato destro non viene valutato quando il sinistro
decide già il risultato.

## Stringhe

Una `string` è una sequenza di byte UTF-8. È immutabile, e conosce la propria
lunghezza:

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` è un carattere ma due byte, ecco perché `len` è 6 e `runes()` ha
5 voci. Usa `.runes()` quando ti interessano i caratteri.

Costruisci stringhe con `+`, e aggiungi con `+=` quando la variabile è `mut`:

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

L'interpolazione `${...}` funziona dentro le stringhe con apici singoli ed esegue qualsiasi
espressione.

## Rune

Una `rune` è un code point Unicode, scritta con i backtick:

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## La conversione è sempre esplicita

V non converte mai i tipi alle tue spalle:

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

Scrivi la conversione che intendi:

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## Tipi composti

I tipi primitivi sono le foglie; i capitoli successivi aggiungono i contenitori:
[array, mappe e stringhe](ch08-collections.md), [struct](ch05-structs.md),
[enum e tipi sum](ch06-enums-and-sum-types.md).

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## Approfondimento: dimensioni

`sizeof(T)` è una costante a tempo di compilazione. È utile quando la dimensione di un tipo
conta per la memoria o quando parli con il C:

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` segue la parola della piattaforma, quindi qui è 8 e 4 su una build a 32-bit -
non dare mai per scontato 4. `bool` è un byte, e `rune` è 4 perché è un `u32`.

## Errori comuni

| Errore | Perché | Correzione |
|---|---|---|
| Dare per scontato che `int` sia 32-bit | È la parola della piattaforma | Usa `i32` quando ti servono esattamente 4 byte |
| Contare `'é'.len` come 1 | `len` conta i byte | Usa `.runes()` per i caratteri |
| `1 + 2.0` | Nessuna conversione implicita | `f64(1) + 2.0` |
| Confrontare float con `==` | I valori sono approssimazioni | Confronta con una tolleranza |

## Esercizi

1. Stampa la dimensione di ogni tipo intero con `sizeof`.
2. Converti `2.99` in `int` e spiega il risultato.
3. Stampa la lunghezza in byte e il numero di rune di `'naïve'`.

## Avanti

[Funzioni](ch03-03-functions.md)
