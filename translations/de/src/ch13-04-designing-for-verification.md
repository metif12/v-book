# Für Verifikation entwerfen

- **Machen Sie illegale Zustände nicht darstellbar.** Bevorzugen Sie einen Sum Type gegenüber einem Struct voller Flags, die sich widersprechen können.
- **Validieren Sie an der Grenze, dann vertrauen Sie dem Typ.** Parsen Sie Eingabe einmal in Typen, die nicht falsch sein können.
- **Assertieren Sie, was Sie glauben.** Ein `assert`, das nie feuert, ist Dokumentation; eines, das feuert, ist ein früh gefundener Bug.
- **Testen Sie Eigenschaften, nicht nur Beispiele.** „Für jede Liste gilt: zweimal sortieren gleich einmal sortieren" fängt mehr als eine Stichprobe.
- **Schalten Sie die Prüfer ein, die Sie haben** (`-ownership`, `-race` für Nebenläufigkeitstests).

## Was V heute nicht beweisen kann

- Funktionsverträge und Schleifeninvarianten.
- Die Abwesenheit von Ganzzahlüberlauf - Arithmetik läuft stillschweigend über.
- Data-Race-Freiheit - `-race` findet Races zur Laufzeit, es beweist nicht ihre Abwesenheit.
- Terminierung.
