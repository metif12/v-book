# Capitolo 12: Funzionalità Avanzate

La maggior parte di V è codice ordinario: valori, funzioni, flusso di controllo. Questo capitolo
riguarda lo strato sopra - le parti del linguaggio che girano mentre il programma
viene ancora compilato. Gli attributi dicono qualcosa al compilatore su una
dichiarazione, `$if` e `$for` decidono cosa conterrà il programma, e l'overloading
degli operatori e la reflection a tempo di compilazione lasciano che un tipo si descriva. Usati bene,
rimuovono duplicazione e non costano nulla a runtime.


## In questo capitolo

- [Attributi](ch12-01-attributes.md)
- [Condizioni in fase di compilazione](ch12-02-compile-time-conditions.md)
- [Cicli in fase di compilazione](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `@[if debug]` su una funzione che restituisce un valore | Errore di compilazione: solo le funzioni che NON restituiscono valori possono avere tag `@[if debug]` | Restituisci attraverso un parametro, o sposta `$if` nel corpo |
| `$for x in some_array` | Il corpo non gira mai, silenziosamente - `$for` non è un ciclo a runtime | Usa un normale `for` per gli array |
| `println('${u.$(field.name)}')` | Errore di parsing: unexpected token `${`, expecting name | Leggilo in una locale: `value := u.$(field.name)` |
| Definire `>` o `!=` | Errore di compilazione: sono generati automaticamente da `==` e `<` | Definisci invece `==` e `<` |
| Chiamare una funzione `@[unsafe]` fuori da `unsafe` | Avviso: deve essere chiamata da un blocco `unsafe` | Avvolgi la chiamata in `unsafe { }` |
| `$if sizeof(int) == 1` | Errore di compilazione: impossibile valutare la condizione a tempo di compilazione | Usa un `if` a runtime, o `$compile_error` dentro un `$if` supportato |

## Riferimento

### Attributi

| Attributo | Effetto |
|---|---|
| `@[deprecated]` | Avvisa dove la dichiarazione viene usata |
| `@[deprecated: 'reason']` | Lo stesso, con il motivo nell'avviso |
| `@[inline]` / `@[noinline]` | Chiede al compilatore C di inlineare (o non inlineare) una funzione |
| `@[unsafe]` | Marca una funzione unsafe; i chiamanti sono avvisati fuori da `unsafe` |
| `@[if flag]` | Compila la dichiarazione solo quando `flag` è vera; le funzioni non devono restituire nulla |
| `@[direct_array_access]` | Si fida degli indici di array del programmatore nella funzione, saltando i controlli dei limiti |
| `@[heap]` | Alloca sempre la struct sull'heap (vedi [Capitolo 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Impacchetta i campi della struct senza padding (vedi [Capitolo 4](ch04-ownership-and-memory.md)) |

### Forme a tempo di compilazione

| Forma | Significato |
|---|---|
| `$if cond { } $else { }` | Compila solo il ramo corrispondente |
| `$if flag ? { }` | Ramo su un `-d flag` |
| `$if cond { a } $else { b }` | Lo stesso, come espressione |
| `$for field in T.fields` | Svolge sui campi della struct |
| `$for e in T.values` | Svolge sui valori dell'enum |
| `$for v in T.variants` | Svolge sulle varianti del tipo sum |
| `$for m in T.methods` | Svolge sui metodi |
| `$for a in T.attributes` | Svolge sugli attributi della dichiarazione |
| `$for part in 'a/b'.split('/')` | Svolge su una divisione di stringa a tempo di compilazione |
| `$d('name', default)` | Legge il valore di `-d name=value` |
| `$(field.name)` | Accede a un campo con il suo nome riflesso |
| `$method(args)` | Chiama un metodo con il suo nome riflesso |
| `$embed_file(path)` | Incorpora un file nell'eseguibile a tempo di compilazione |
| `$compile_error('msg')` / `$compile_warn('msg')` | Ferma / avvisa la compilazione |

### Condizioni `$if`

| Condizione | Vera quando |
|---|---|
| `windows`, `linux`, `macos` | Si compila per quel sistema operativo |
| `x64` | Si compila per un target a 64 bit |
| `debug` | Compilato con `-g` |
| `test` | Compilato da `v test` |
| `prealloc` | Compilato con `-prealloc` |
| `autofree` | Compilato con `-autofree` |
| `ownership` | Compilato con `-ownership` |
| `gcboehm` | Usa il collector Boehm |
| `vgc` | Usa il collector di V |
| `myflag ?` | Compilato con `-d myflag` |

### Operatori che puoi sovraccaricare

| Operatore | Forma del metodo | Note |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | L'assegnazione composta è generata |
| `< ==` | `fn (a T) < (b T) bool` | Generano `> <= >=` e `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lettura per indice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Scrittura per indice |

## Esercizi

1. Scrivi un wrapper `@[deprecated: 'use area2']` attorno a una funzione, chiamalo, e leggi l'avviso.
2. Scrivi `fn sum[T](values []T) T` che compila solo per `T` numerici usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Aggiungi un metodo `validate` che usa `$for field in Config.fields` per rifiutare stringhe vuote, e un attributo `@[json: 'name']` su un campo che il ciclo stampa.

## Avanti

[Chapter 13: Formal Verification and V](ch13-formal-verification.md)
