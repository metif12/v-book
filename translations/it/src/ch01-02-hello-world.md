# Ciao, Mondo!

Il primo programma con cui inizia ogni libro:

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Salvalo come `hello.v`, poi eseguilo:

```bash
v run hello.v
```

## Di cosa è fatto il programma

- `fn main()` - il punto di ingresso. Ogni eseguibile ha esattamente una funzione `main`;
  V parte da lì e si ferma quando ritorna.
- `println(...)` - una funzione builtin che stampa il suo argomento e un newline.
- `'Hello, World!'` - un letterale stringa. Le stringhe di V si scrivono con gli apici singoli.

## Eseguirlo in modi diversi

| Comando | Cosa fa |
|---|---|
| `v run hello.v` | Compila in memoria ed esegue subito |
| `v hello.v` | Costruisce `hello.exe` (Windows) o `hello` |
| `v -o hello.exe hello.v` | Costruisce con un nome scelto |
| `v -o hello.c hello.v` | Si ferma al C, scrive il sorgente generato |

L'ultimo vale la pena vederlo una volta: V compila attraverso il C. `hello.v` diventa C,
e il compilatore C costruisce l'eseguibile. Ecco perché V è veloce da compilare e
produce comunque un piccolo binario nativo.

## Stampare su stderr

`println` scrive su standard output; `eprintln` scrive su standard error,
dove stanno le diagnostiche:

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Entrambe le righe appaiono in un terminale, ma una shell può reindirizzarle separatamente
(`program > out.txt 2> err.txt`).

## Commenti

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Una piccola variante

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpola qualsiasi espressione in una stringa.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Manca `fn main()` | Il linker non ha un punto di ingresso | Aggiungilo |
| Scrivere `main()` senza `fn` | Errore di parsing | `fn main() { ... }` |
| Parentesi non bilanciate | Errore di parsing che punta alla riga | Conta `(` e `)` |
| Eseguire `v run` da un'altra cartella | Il file non viene trovato | Passa il percorso, o fai prima `cd` |

## Esercizi

1. Cambia il saluto ed eseguilo con `v run`.
2. Compilalo con `v` ed esegui l'eseguibile risultante.
3. Scrivi un programma che stampa il tuo nome su stdout e un avviso su stderr.

## Avanti

[Ciao, V!](ch01-03-hello-v.md)
