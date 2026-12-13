# Array

Gli array sono la collezione da lavoro di V. Un array è una sequenza contigua e crescibile
di valori di un tipo, scritta `[]T` - ed è il tipo che userai per quasi ogni lista in un
programma. Questa pagina copre l'array dinamico, l'array a dimensione fissa, le slice,
e i metodi che li rendono piacevoli da usare.

## Le basi

Un letterale di array elenca i suoi elementi tra parentesi quadre. `<<` aggiunge, `.len`
conta, e `[i]` legge un elemento:

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

Il tipo si può sempre scrivere per esteso: `[]int`, `[]string`, `[][]f64` (un array di
array). Il tipo degli elementi viene inferito dal letterale o dai valori che
aggiungi.

### Creare con una dimensione

`[]T{len: n}` crea `n` valori zero, `init:` li riempie, e `cap:` riserva
spazio senza cambiare la lunghezza:

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### Controllo dei limiti

L'indicizzazione è controllata. Leggere o scrivere oltre la fine va in panic invece di toccare
ciò che capita in memoria:

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

Quel panic è il punto: un indice fuori intervallo è un bug rumoroso, non silenzioso.

### Iterare

`for v in a` produce i valori, `for i, v in a` produce anche l'indice, e
`for mut v in a` produce un riferimento mutabile a ogni elemento:

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## Slice

Una slice è una vista sugli elementi di un array, scritta con un intervallo:

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

L'inizio è incluso e la fine esclusa, quindi `data[1..4]` contiene
gli elementi 1, 2 e 3. `a[n]` scarta i primi `n` e `..n` si ferma a `n`.

### Indici negativi e il cancello `#`

L'indicizzazione semplice rifiuta i numeri negativi (`error: negative index -1`). Un `#`
tra l'array e la parentesi abilita la forma dal fondo:

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` è l'ultimo elemento, `a#[-3..]` sono gli ultimi tre, e `a#[..-3]`
scarta gli ultimi tre. Su una slice la forma `#` fa anche clamping: `a#[20..30]` su un
array di 10 elementi è un array vuoto, non un panic.

### Le slice condividono la memoria

Una slice punta nel buffer del genitore. Scrivere attraverso di essa scrive il genitore:

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` ha cambiato `a[1]`. Aggiungere è diverso: `s << 6` fa crescere la slice,
che prima clona lo storage sottostante, quindi `a` resta intatto. Il blocco `unsafe`
c'è solo per tenere tranquillo l'esempio - V stampa un avviso quando una slice è
presa da un array mutabile (o in una variabile mutabile), perché un'aggiunta successiva
clonerà. Usa `.clone()` quando vuoi una copia indipendente fin dall'inizio:

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## Array a dimensione fissa

`[N]T` è un array la cui lunghezza fa parte del suo tipo. Non cresce, ed è
un valore: assegnarlo copia tutto quanto.

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` è rimasto `[1, 1, 1]` mentre `g` è diventato `[9, 1, 1]`. Usa un array fisso per un
buffer la cui dimensione fa parte della specifica - un header di 4 byte, una terna di
colore - e `[]T` per tutto ciò che cresce.

Due dettagli sono facili da inciampare: un array fisso si inizializza con `{}` o
`{init: value}`, non con una lista (`[3]int{1, 2, 3}` è un errore:
`array initializer elements must use square brackets`), e farne una slice dà un
normale array dinamico: `f[1..]` è un `[]int`.

## Metodi da memorizzare

I metodi degli array coprono la maggior parte di ciò che un programma fa a una lista:

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` è l'elemento corrente in `filter`, `map`, `any`, `all` e `count`.
`sort()` ordina in modo crescente e `sort(a > b)` in modo decrescente. `index` restituisce `-1`
quando il valore manca.

Inserire e rimuovere spostano gli elementi:

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` rimuove l'ultimo elemento, `pop_left` il primo, `delete(i)` l'elemento in
`i`. `reverse()` restituisce una copia invertita e `reverse_in_place()` inverte
l'array stesso.

## Il modulo arrays

Il modulo `arrays` della libreria standard contiene gli algoritmi che non appartengono
a ogni array: ricerca, folding, chunking, operazioni insiemistiche.

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

Le funzioni che possono fallire restituiscono un result, quindi si scompattano con `!`; la
lista completa è in `v doc arrays`.

## Approfondimento

- **Una variabile array è un header, non i dati.** Contiene un puntatore, una
  lunghezza e una capacità. `mut b := a` copia l'header, quindi `b[0] = 99` è
  visibile anche attraverso `a`. `.clone()` copia il buffer.
- **I controlli di ownership di V fermano l'aliasing non sicuro.** Copiare un array da una
  variabile immutabile in una `mut` viene rifiutato:
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``.
- **La capacità cresce geometricamente.** Aggiungere raddoppia la capacità quando l'
  array è pieno (2, 4, 8, 16...), ecco perché `<<` costa poco in media:

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **Aggiungere un array aggiunge i suoi elementi.** `a << b` dove entrambi sono `[]int`
  estende `a` con tutto `b`, e `[0, ...a, 5]` spande un array dentro un
  letterale:

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` è per le stringhe.** `['a', 'b'].join('-')` funziona perché il tipo degli elementi
  è `string`; `[1, 2].join('-')` è `unknown function: join`. Converti
  prima con `.map(it.str())`.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Leggere `a[a.len]` | `V panic: array.get: index out of range` | Indicizza solo `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | Usa `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | Converti prima in stringhe |
| Aggiungere a un array immutabile | `a` è immutabile, dichiaralo con `mut` | `mut a := ...` |
| Aspettarsi che `b := a` copi | Entrambi i nomi condividono il buffer | Usa `a.clone()` |
| Aggiungere a una slice e aspettarsi che il genitore cresca | La slice clona il suo buffer | Tieni il genitore, o usa il risultato della slice |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | `[3]int{}` poi assegna, o `{init: 7}` |

## Riferimento

| Forma | Significato |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | Crea un array dinamico |
| `[N]T{}` / `[N]T{init: v}` | Crea un array fisso |
| `a << v` | Aggiunge un elemento (o tutti gli elementi di un array) |
| `a[i]`, `a[i] = v` | Indice controllato |
| `a#[-1]` | Indice dal fondo |
| `a[1..3]`, `a[..3]`, `a[1..]`, `a[..]` | Slice |
| `a#[..-3]`, `a#[-3..]` | Slice dal fondo (con clamping) |
| `a.len`, `a.cap` | Lunghezza e capacità |
| `a.clone()` | Copia indipendente |
| `for v in a`, `for i, v in a`, `for mut v in a` | Itera |
| `a.sort()`, `a.sort(a > b)` | Ordina in modo crescente / con un comparatore |
| `a.filter(it > 0)`, `a.map(it * 2)`, `a.any(...)`, `a.all(...)`, `a.count(...)` | Helper funzionali |
| `a.contains(v)`, `a.index(v)` | Cerca (`index` è `-1` quando manca) |
| `a.insert(i, v)`, `a.delete(i)`, `a.prepend(v)`, `a.pop()`, `a.pop_left()` | Modifica per posizione |

## Esercizi

1. Scrivi una funzione che restituisce l'elemento più grande di `[]int` senza usare
   `sort`.
2. Costruisci una matrice `[][]int` e scrivi una funzione che la traspone.
3. Usando solo `filter` e `map`, trasforma `[1, 2, 3, 4, 5]` in `[4, 8]`.

## Avanti

[Mappe](ch08-02-maps.md)
