# Capitolo 8: Collezioni

La maggior parte dei programmi è fatta soprattutto di collezioni: una lista di righe, una tabella di ricerca, un pezzo
di testo. V ne ha tre che userai ogni giorno - array, mappe e stringhe - più
i moduli della libreria standard che le estendono. Questo capitolo è il tour; le
tre pagine successive sono il riferimento.

## Le basi

### Array

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Gli array sono ordinati e indicizzabili. `<<` aggiunge, `.len` conta, e `#[-1]`
legge dalla fine. Vedi [Array](ch08-01-arrays.md).

### Mappe

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Le mappe sono tabelle di ricerca per chiave. Una chiave mancante si legge come il valore zero
del tipo dei valori, `in` testa l'appartenenza, e l'ordine di iterazione non è qualcosa su cui
contare. Vedi [Mappe](ch08-02-maps.md).

### Stringhe

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Le stringhe sono testo UTF-8 immutabile. `.len` conta i byte, l'indicizzazione restituisce byte,
e i metodi restituiscono nuove stringhe invece di cambiare l'originale. Vedi
[Stringhe](ch08-03-strings.md).

## Le tre pagine

| Pagina | Tipo | Usalo per |
|---|---|---|
| [Array](ch08-01-arrays.md) | `[]T`, `[N]T` | Sequenze ordinate, stack, buffer |
| [Mappe](ch08-02-maps.md) | `map[K]V` | Ricerca per chiave, conteggio, raggruppamento |
| [Stringhe](ch08-03-strings.md) | `string` | Testo, parsing, costruzione di output |
| [Collezioni](ch08-04-by-example-collections.md) | |

## Approfondimento

- **Tutte e tre usano `.len`.** È un campo sul valore, non una chiamata di metodo.
- **Array e mappe sono simili a riferimenti; le stringhe sono immutabili.** Una variabile array o
  mappa punta a dati condivisi, quindi le copie richiedono attenzione (`.clone()` quando
  vuoi indipendenza). Una stringa si può condividere liberamente perché nessuno può cambiarla
  sul posto.
- **L'indicizzazione fallisce diversamente.** Un indice di array fuori intervallo va in panic; una chiave
  di mappa mancante restituisce il valore zero (o va in panic con `!`); un indice di stringa
  è un byte.
- **`or` è l'idioma per "forse mancante".** `m[k] or { default }` per le mappe,
  `s.index(x) or { -1 }` per i metodi di stringa che restituiscono un option.
- **V recente: `byte` non c'è più.** Usa `u8` - è ciò che restituisce l'indicizzazione di stringa.
- **V recente: l'indicizzazione negativa è `a#[-1]`.** Il semplice `a[-1]` è un errore di
  compilazione.
- **Non dipendere mai dall'ordine delle mappe.** Ordina le chiavi quando l'output deve essere stabile.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Aspettarsi che `b := a` copi un array | Entrambi i nomi condividono il buffer | `a.clone()` |
| `for v in m` su una mappa | Errore di compilazione | `for k, v in m` |
| Stampare una mappa e aspettarsi un ordine | Ordine non specificato | Ordina le chiavi |
| `s[0]` trattato come un carattere | È un byte `u8` | `s.runes()[0]` per una rune |
| Trattare `s.len` come caratteri | Byte, non rune | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Riferimento

| Operazione | Array | Mappa | Stringa |
|---|---|---|---|
| Lunghezza | `a.len` | `m.len` | `s.len` (byte) |
| Lettura | `a[i]` | `m[k]` (zero se manca) | `s[i]` (`u8`) |
| Scrittura | `a[i] = v` | `m[k] = v` | Non permessa |
| Aggiunta | `a << v` | - | `s += t` |
| Appartenenza | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterazione | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Copia | `a.clone()` | `m.clone()` | Condividere è sicuro |

## Esercizi

1. Conta quante volte ogni parola appare in una frase, usando una mappa.
2. Inverti un array sul posto senza usare `reverse_in_place`.
3. Prendi una stringa, dividila in parole, e ricostruiscila con ogni parola
   capitalizzata.

## Avanti

[Capitolo 9: Gestione degli Errori](ch09-error-handling.md)
