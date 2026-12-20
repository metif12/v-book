# Das Projekt

```
wordcount/
  v.mod
  main.v
```

Eine Datei reicht für ein Werkzeug dieser Größe. `main.v` enthält die Zähllogik, den Argumentparser und `fn main`; eine Testdatei kommt später daneben.

## Projekt-Setup

`v init` erzeugt die Moduldatei und eine Hello-World-`main.v`:

```bash
mkdir wordcount
cd wordcount
v init
```

Es schreibt eine `v.mod` mit dem Projektnamen und eine `main.v`, die `Hello World!` ausgibt. Von hier an ersetzen wir `main.v` durch unseren eigenen Code und führen ihn mit `v run .` aus.
