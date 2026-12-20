# Appendice A: Parole Chiave

Queste 48 parole sono riservate dal compilatore V - non puoi usarle come nomi di variabili, funzioni o tipi. Tutto il resto, incluse parole come `string` e `map`, è un identificatore ordinario o il nome di un tipo builtin.

| Parola chiave | Significato |
|---|---|
| `as` | Alias di importazione: `import os as system` |
| `asm` | Assembly inline |
| `assert` | Controlla una condizione a runtime |
| `atomic` | Dichiara una variabile atomica per accesso concorrente |
| `break` | Esce da un ciclo o `match` |
| `const` | Costante a tempo di compilazione |
| `continue` | Salta alla prossima iterazione del ciclo |
| `defer` | Eseguito quando la funzione ritorna |
| `dump` | Stampa un'espressione insieme al suo valore (debug) |
| `else` | Ramo alternativo |
| `enum` | Dichiarazione di enumerazione |
| `false` | Booleano falso |
| `fn` | Dichiarazione di funzione o metodo |
| `for` | Ciclo |
| `global` | La sezione di campi `__global` / accesso globale |
| `go` | Avvia una funzione in una nuova goroutine |
| `goto` | Salta a un'etichetta |
| `if` | Condizionale |
| `import` | Porta un modulo nel file |
| `in` | Test di appartenenza |
| `interface` | Dichiarazione di interfaccia |
| `is` | Test di tipo: `x is Type` |
| `isreftype` | Controllo `$isreftype(...)` a tempo di compilazione |
| `likely` | Suggerimento di ramo: di solito vero |
| `lock` | Blocca un oggetto `shared` per la scrittura |
| `match` | Pattern matching |
| `module` | Dichiarazione di modulo |
| `mut` | Permette la mutazione |
| `nil` | Il puntatore null |
| `none` | Il valore option assente |
| `offsetof` | `__offsetof(Struct, field)` a tempo di compilazione |
| `or` | Gestisce un fallimento option o result |
| `pub` | Esporta dal modulo |
| `return` | Lascia la funzione, opzionalmente con un valore |
| `rlock` | Blocca un oggetto `shared` per la lettura |
| `select` | Aspetta diverse operazioni su canali |
| `shared` | Dati condivisi tra goroutine |
| `sizeof` | Dimensione di un tipo in byte |
| `spawn` | Avvia lavoro concorrente (forma più vecchia; `go` è quella attuale) |
| `static` | Variabile statica - solo in codice tradotto o `unsafe` |
| `struct` | Dichiarazione di struct |
| `true` | Booleano vero |
| `type` | Dichiarazione o alias di tipo |
| `typeof` | `typeof(x)` - il tipo di un valore a tempo di compilazione |
| `union` | Dichiarazione di union |
| `unlikely` | Suggerimento di ramo: raramente vero |
| `unsafe` | Rinuncia ai controlli di sicurezza |
| `volatile` | Memoria che hardware o altro codice possono cambiare |

## Gruppi da conoscere

- **Mutabilità e visibilità:** `mut`, `pub`, `const`.
- **Flusso di controllo:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Concorrenza:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Tipi:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Via di fuga di basso livello:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **A tempo di compilazione:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Non parole chiave: le forme `$`

I costrutti comptime iniziano con `$` e non sono parole riservate: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. Sono documentati in [Capitolo 12: Funzionalità Avanzate](ch12-advanced-features.md).

## Avanti

[Appendice B: Operatori](appendix-b-operators.md)
