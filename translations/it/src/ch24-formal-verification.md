# Capitolo 24: Verifica Formale e V

## In this chapter

- [The Idea](ch24-01-the-idea.md)
- [Types and Exhaustiveness](ch24-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch24-03-guards-and-invariants.md)
- [Designing for Verification](ch24-04-designing-for-verification.md)

## Riferimento

| Vuoi | V ti dà |
|---|---|
| Una proprietà per tutti i valori di un enum | `match` esaustivo |
| Nessun crash da null | `?T` |
| Errori gestiti | `!T` |
| Una precondizione a tempo di compilazione | `$if` + `$compile_error` |
| Un invariante a runtime | `assert` |
| Uno spostamento controllato staticamente | `-ownership` |
| Una race trovata durante i test | `-race` |

## Esercizi

1. Scrivi un `match` su un enum di tre forme e aggiungi una quarta variante - leggi l'errore del compilatore.
2. Scrivi una funzione generica il cui ramo `$else` chiama `$compile_error`, e prova a instanziarla con `bool`.
3. Aggiungi un `assert` a una funzione che calcola un massimo, e spiega quale input lo romperebbe.

## Avanti

[Appendice A: Parole Chiave](appendix-a-keywords.md)
