# Stringhe

Una stringa V è una sequenza immutabile di byte che si aspetta contenga testo
UTF-8. Immutabile significa che non modifichi mai una stringa sul posto: ne fai una slice,
ne costruisci una nuova, o usi un builder. UTF-8 significa che il numero di byte e il numero
di caratteri non sono la stessa cosa - una distinzione a cui questa pagina torna spesso.

## Le basi

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Tre cose da notare:

- `.len` è il numero di **byte**, non di caratteri.
- `s[0]` è un byte `u8`, non una stringa di un carattere.
- Le slice usano la stessa sintassi di intervallo degli array, con `#` che abilita gli indici
  dal fondo: `s#[-3..]` sono gli ultimi tre byte, `s#[..-3]` scarta gli ultimi tre.

Le stringhe si concatenano con `+`, si confrontano con i soliti operatori, e si interpolano
con `${}`:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` accetta qualsiasi espressione, incluso un altro letterale stringa, ed è
l'alternativa leggibile a incollare pezzi con `+`.

### Byte versus rune

`'héllo'` sembra cinque caratteri, ma `é` è due byte in UTF-8:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` decodifica il testo in `[]rune`, quindi la sua lunghezza è il numero di caratteri.
Anche `to_upper()` è consapevole delle rune. L'indicizzazione e le slice no: lavorano su byte
grezzi e spezzeranno allegramente un carattere multi-byte se dai loro il confine
sbagliato.

### Metodi comuni

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` restituisce un option, quindi si usa con `or` (o si controlla con `if`).
`join` è un metodo su `[]string`, non sulle stringhe. `reverse()` inverte i byte -
va bene per l'ASCII, sbagliato per testo con caratteri multi-byte.

### Escape, stringhe raw, multilinea

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Le stringhe ad apici singoli elaborano gli escape (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). Una `r` iniziale crea una stringa raw dove i backslash sono letterali. Un
letterale stringa può estendersi su più righe; il newline fa parte della stringa.

### Convertire

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

La conversione è un metodo sulla stringa, e una stringa che non si parsa produce
il valore zero (`0`, `false`, `0.0`) invece di un errore. Controlla prima l'input
quando un valore sbagliato deve essere rifiutato.

## Costruire stringhe

`s += pezzo` ripetuto funziona, ma un builder è lo strumento pensato per assemblare
una stringa in un ciclo:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` è un buffer di byte crescibile con `write_string`, `write_u8`,
`write_rune` e simili; `str()` produce la stringa finale. La dimensione iniziale è
solo un suggerimento.

## Approfondimento

- **Le stringhe sono immutabili.** `s[0] = \`x\`` è rifiutato due volte: `s` è immutabile,
  e `cannot assign to s[i] since V strings are immutable`. Per cambiare il testo,
  costruisci una nuova stringa - una slice, `replace`, o un builder.
- **Una slice è una vista dello stesso testo.** `s[1..3]` non cambia `s`, e
  entrambi i valori restano validi: poiché nulla può modificare una stringa sul posto, condividerne
  una tra variabili è sempre sicuro.
- **Le slice non validano l'UTF-8.** `'é'[0..1]` è un byte di un carattere di due byte:
  compila, stampa spazzatura, e ti lascia con una stringa non valida. Fai slice sui confini
  delle rune quando il testo conta.
- **`#` fa clamping anche sulle slice di stringhe.** `s#[..-3]` su una stringa corta restituisce
  una stringa vuota invece di andare in panic, come gli array.
- **I letterali rune usano i backtick.** `` `a` `` è una `rune`; `'a'` è una stringa.
  Confronti come `for c in s.runes() { if c == `x` { ... } }` mescolano entrambi.
- **`byte` non c'è più.** Il codice V più vecchio dice `byte`; il V attuale usa `u8`, che è
  ciò che restituisce `s[i]`.
- **`split` mantiene i campi vuoti.** `'a,,b'.split(',')` ha tre elementi,
  incluso quello vuoto. Usa `split_any` o filtra quando intendi "salta
  i vuoti".

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Trattare `s.len` come numero di caratteri | Conteggio sbagliato per testo non ASCII | `s.runes().len` |
| Trattare `s[i]` come un carattere | Ottieni un `u8` | Usa `s.runes()` o fai una slice dei byte di una rune |
| `s[0] = \`x\`` | `V strings are immutable` | Costruisci una nuova stringa |
| `.reverse()` su testo Unicode | Output UTF-8 rotto | Inverti `s.runes()` e unisci |
| Fare una slice in mezzo a una rune | UTF-8 non valido, output spazzatura | Fai la slice sui confini delle rune |
| Usare `index()` come int | È un option | `s.index(x) or { -1 }` |
| Aggiungere un numero a una stringa | `cannot use int literal as string` | Interpola: `'${n}'` |
| Fare parsing senza controllare | Un input non valido diventa `0` / `false` | Valida, o usa `strconv` |

## Riferimento

| Forma | Significato |
|---|---|
| `'text'`, `r'raw'` | Letterale interpretato / raw |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escape |
| `` `a` `` | Letterale rune |
| `s.len` | Lunghezza in byte |
| `s[i]` | Byte in `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Slice di byte, con forma dal fondo |
| `s + t`, `s += t` | Concatenazione |
| `'${expr}'` | Interpolazione |
| `s.runes()`, `s.bytes()` | Viste `[]rune` / `[]u8` |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Test |
| `s.index(t)`, `s.last_index(t)` | Posizioni opzionali |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Divisione |
| `s.trim_space()`, `s.trim(cutset)` | Rifinitura |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Maiuscole/minuscole |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Sostituzione |
| `s.repeat(n)`, `s.reverse()` | Ripetizione / inversione di byte |
| `s.int()`, `s.f64()`, `s.bool()` | Conversione a zero in caso di fallimento |
| `[]string.join(sep)` | Unisce un array di stringhe |

## Esercizi

1. Stampa il numero di caratteri e il numero di byte del tuo nome, e
   spiega la differenza.
2. Scrivi una funzione che inverte una stringa correttamente per testo Unicode.
3. Usa `strings.Builder` per costruire la stringa separata da virgole `1,2,3,4,5`
   da un ciclo.

## Avanti

[Capitolo 9: Gestione degli Errori](ch09-error-handling.md)
