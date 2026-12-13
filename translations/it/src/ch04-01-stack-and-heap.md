# Stack e Heap

Ogni valore che un programma crea vive da qualche parte in memoria. V usa due regioni
per questo, e la differenza spiega la maggior parte di ciò che "gestione della memoria" significa:
lo **stack** è veloce, piccolo e automatico; l'**heap** è grande, flessibile e
ha bisogno di una politica per la liberazione.

## Lo stack

Ogni chiamata di funzione ottiene un frame sullo stack che contiene le sue variabili locali e
l'indirizzo di ritorno. Lo stack cresce e si restringe man mano che le chiamate avvengono, e un frame
viene liberato nell'istante in cui la sua funzione ritorna - niente contabilità, niente collector.

Cosa ci vive: valori la cui dimensione è nota a tempo di compilazione - numeri,
booleani, rune, valori struct, array a dimensione fissa, puntatori.

```v
struct Point {
    x int
    y int
}

fn main() {
    n := 42
    p := Point{x: 1, y: 2}
    println('${n} ${p}')
}
```
```output
42 Point{
    x: 1
    y: 2
}
```

## L'heap

L'heap serve per cose la cui dimensione o durata non è nota quando la funzione viene
compilata: un array che cresce, una stringa costruita a runtime, dati restituiti da una
funzione e usati dopo che il suo frame è sparito.

```v
fn main() {
    mut big := []int{}
    for i in 0 .. 1000 {
        big << i
    }
    println(big.len)
}
```
```output
1000
```

L'allocazione sull'heap è più lenta di un bump sullo stack, e - questa è la parte
importante - qualcosa deve decidere quando la memoria viene liberata di nuovo. È il compito
del [garbage collector](ch04-02-garbage-collection.md), dell'[autofree](ch04-03-autofree.md),
o tuo.

## Una variabile non è il dato

Per i tipi dinamici la variabile contiene un piccolo header - puntatore, lunghezza,
capacità - mentre gli elementi vivono in un buffer sull'heap. Copiare la variabile
copia l'header, non il buffer:

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a
    b[0] = 99
    println(a)
}
```
```output
[99, 2, 3]
```

Entrambi i nomi vedono `[99, 2, 3]`. [Riferimenti](ch04-04-references.md) va più a fondo
su cosa è condiviso e cosa è copiato.

## Valori che sfuggono

Un valore che deve sopravvivere alla sua funzione non può restare sul frame di stack di
quella funzione, quindi V lo mette sull'heap:

```v
fn make() []int {
    mut v := []int{}
    v << 1
    v << 2
    return v
}

fn main() {
    println(make())
}
```
```output
[1, 2]
```

## Non collochi i valori da solo

Non c'è `new` o `malloc` nel normale codice V. Il compilatore decide dove va un
valore; tu scegli la *politica* di memoria (modalità GC) e, quando ti serve,
chiedi un indirizzo con `&`.

## Approfondimento

- Lo stack è piccolo (al massimo qualche megabyte) e l'heap è limitato dalla
  macchina. La ricorsione profonda fa crescere lo stack; i dati grandi appartengono all'heap.
- `unsafe { &x }` ti consegna l'indirizzo di un valore sullo stack. Quell'indirizzo è valido
  solo finché il frame vive - non restituirlo mai.
- `v -stats run main.v` riporta le allocazioni, che è il modo onesto di vedere
  se un percorso caldo è pesante sull'heap prima di ottimizzarlo.

## Riferimento

| | Stack | Heap |
|---|---|---|
| Dimensione | Piccola, fissa per frame | Grande, cresce su richiesta |
| Velocità | Molto veloce | Più lento |
| Liberato | Automaticamente al ritorno | Dalla modalità GC, da autofree o da te |
| Contiene | Numeri, bool, rune, struct, array fissi, puntatori | Buffer di array, tabelle di mappe, stringhe, valori che sfuggono |
| Condiviso tra chiamate | No | Sì, tramite header e puntatori |

## Esercizi

1. Prevedi dove vivono `x := 5`, `[2]int{}` e `[1, 2, 3]`, poi spiega ciascuno.
2. Scrivi una funzione che restituisce una stringa costruita localmente, e spiega perché la stringa sopravvive al ritorno.

## Avanti

[Garbage Collection](ch04-02-garbage-collection.md)
