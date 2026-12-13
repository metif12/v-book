# Kapitel 2: Ein Projekt aufbauen

Ein Programm ist mehr als eine Datei. Ein V-Projekt hat ein Ordnerlayout, ein Manifest, einen Formatierer und Tests - und `v` gibt Ihnen alle vier. Dieses Kapitel richtet den Arbeitsablauf ein, den Sie für jedes weitere Projekt verwenden werden.

## Was Sie lernen werden

- [Projektstruktur](ch02-01-project-structure.md) - Ordner, Module und der Einstiegspunkt.
- [v.mod](ch02-02-vmod.md) - das Projektmanifest und seine Abhängigkeiten.
- [Formatieren mit v fmt](ch02-03-formatting.md) - ein kanonischer Stil, geschrieben vom Werkzeug.
- [Testen mit v test](ch02-04-testing.md) - Tests, die mit einem Befehl laufen.

## Ein Vorgeschmack

`v init` erzeugt das Gerüst eines Projekts im aktuellen Verzeichnis. Seine `main.v` ist das Programm, das Sie bereits kennen:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Dann die vier Befehle des Kapitels:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## Wie Sie dieses Kapitel lesen

- **Neu in V:** folgen Sie den vier Seiten der Reihe nach - sie bauen aufeinander auf.
- **Aus einer anderen Sprache kommend:** die interessanten Unterschiede sind Vs Regel „ein Modul pro Verzeichnis" und das Fehlen einer Paketmanager-Datei über `v.mod` hinaus.
- **Ein neues Projekt aufsetzend:** die Referenztabellen in [Projektstruktur](ch02-01-project-structure.md) und [v.mod](ch02-02-vmod.md) sind alles, was Sie brauchen.

## Zusammenfassung

Sie haben jetzt ein Projekt, das sich ausführen, formatieren und testen lässt. Das nächste Kapitel behandelt die Sprache selbst.

## Weiter

[Kapitel 3: Häufige Konzepte](ch03-common-concepts.md)
