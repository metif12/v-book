# Designing for Verification

- **Rendi irrappresentabili gli stati illegali.** Preferisci un tipo sum a una struct piena
  di flag che possono contraddirsi.
- **Valida al confine, poi fidati del tipo.** Parsa l'input una volta in
  tipi che non possono essere sbagliati.
- **Asserisci ciò che credi.** Un `assert` che non scatta mai è documentazione;
  uno che scatta è un bug trovato presto.
- **Testa proprietà, non solo esempi.** "Per ogni lista, ordinare due volte equivale a
  ordinare una volta" intercetta più di un campione.
- **Attiva i checker che hai** (`-ownership`, `-race` per i test di concorrenza).

## Cosa V non può dimostrare oggi

- Contratti di funzione e invarianti di ciclo.
- L'assenza di overflow intero - l'aritmetica avvolge silenziosamente.
- L'assenza di data race - `-race` rileva le race a runtime, non dimostra
  la loro assenza.
- La terminazione.
