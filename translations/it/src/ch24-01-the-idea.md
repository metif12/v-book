# The Idea

Il testing mostra che una proprietà vale per i casi che hai provato. La verifica
formale mostra che vale per **ogni** esecuzione, ragionando sul programma come
oggetto matematico. Gli ingredienti usuali sono una specifica (precondizioni,
postcondizioni, invarianti), un modello della semantica del programma, e uno
strumento che dimostra che la specifica discende - un type checker, un model
checker, un solver SMT o un proof assistant.

## Dove sta V

V **non ha un verificatore formale**: niente contratti `requires`/`ensures`,
niente invarianti di ciclo, niente integrazione SMT, niente proof assistant. Quello
che ha è un insieme di controlli che eliminano intere classi di bug a tempo di
compilazione - verifica leggera che ottieni senza scrivere una prova:

| Garanzia | Meccanismo |
|---|---|
| Ogni valore ha un tipo | Tipizzazione statica, nessuna conversione implicita |
| Nessun dereference di null | Option `?T` |
| I fallimenti sono gestiti | Result `!T` |
| Gli insiemi chiusi sono gestiti | Tipi sum e `match` esaustivo |
| Nessun use after move (opt-in) | `-ownership` |
| Il codice specifico di un tipo è valido | `$if` con `$compile_error` |
| Invarianti ai confini | `assert` e test |
