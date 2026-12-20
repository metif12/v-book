# Kapitel 7: Module und Pakete

Programme wachsen, indem man sie teilt. V macht das mit Modulen: Ein Modul ist ein Verzeichnis von `.v`-Dateien mit einem gemeinsamen Namensraum, und `import` ist der einzige Weg, wie ein Modul ein anderes erreicht. Dieses Kapitel behandelt die Layout-Regeln, was ein Modul seinen Importeuren offenlegt und wie Pakete mit VPM zwischen Rechnern reisen.

## Die Grundlagen

Ein Modul ist ein Ordner. `main.v` im Projektwurzelverzeichnis ist das Modul `main`, und jeder Unterordner kann ein eigenes Modul sein:

```
my_project/
├── v.mod
├── main.v
└── math/
    └── math.v
```

```v ignore
// math/math.v
module math

pub fn add(a int, b int) int {
    return a + b
}
```

```v ignore
// main.v
import math

fn main() {
    println(math.add(2, 3))
}
```

Der Importname ist der Ordnername, und `pub` ist es, was `add` von außen aufrufbar macht. Alles ohne `pub` bleibt innerhalb des Moduls.

Derselbe Mechanismus erreicht die Standardbibliothek:

```v
import math

fn main() {
    println(math.sqrt(144))
    println(math.min(3, 5))
}
```
```output
12.0
3
```

Module können auch von VPM kommen, Vs Paketregister. `v install` legt ein Paket in den globalen Modulordner, und der Import sieht identisch aus:

```bash
v install PACKAGE
```

## Die drei Teile

| Seite | Frage, die sie beantwortet |
|---|---|
| [Modulsystem](ch07-01-module-system.md) | Wie sind Dateien und Ordner zu Modulen organisiert, und wie löst `import` auf? |
| [Sichtbarkeit](ch07-02-visibility.md) | Was kann ein anderes Modul sehen und verwenden? |
| [VPM](ch07-03-vpm.md) | Wie werden Pakete installiert, verlinkt, aktualisiert und entfernt? |

## Tiefer gehen

- **Ein Modul ist ein Namensraum, keine Datei.** Jede `.v`-Datei in einem Verzeichnis teilt den Namensraum, ein Modul in mehrere Dateien aufzuteilen ändert für Importeure also nichts.
- **Import ist pro Datei.** Zwei Dateien im selben Modul brauchen jeweils ihren eigenen `import`, bevor sie ein anderes Modul verwenden können.
- **Der Standard ist privat.** Funktionen, Konstanten, Typen und Felder sind verborgen, bis sie `pub` markiert werden, und die Felder eines Structs haben ihre eigene Sichtbarkeit getrennt von der des Structs.
- **Pakete sind Module.** VPM führt keine zweite Art von Abhängigkeit ein; es legt Module einfach dorthin, wo der Import-Suchpfad sie findet.
- **`v.mod` beschreibt das Projekt.** Es benennt das Projekt und listet seine Abhängigkeiten; `v.mod.lock` hält die exakt aufgelösten Versionen fest.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Ordner und `module`-Deklaration widersprechen sich | `bad module definition` | Die Namen passend machen |
| `v run main.v` mit Helfern in einer anderen Datei | `unknown function` | `v run .` |
| `pub` vergessen | `function ... is private` | Es exportieren |
| Ein nicht installiertes Paket importieren | `cannot import module ... (not found)` | `v install PACKAGE` |
| Einen Namen aus der Standardbibliothek wiederverwenden | Ein Typkonflikt auf C-Ebene | Einen eindeutigen Namen wählen |

## Referenz

| Befehl | Zweck |
|---|---|
| `v run .` | Das aktuelle Modul bauen und ausführen |
| `v run file.v` | Eine Datei bauen und ausführen |
| `v doc MODULE` | Die öffentliche API eines Moduls ausgeben |
| `v install PACKAGE` | Ein Paket installieren |
| `v search TERM` | VPM durchsuchen |
| `v mod why MODULE` | Die Importkette für ein Modul anzeigen |

## Übungen

1. Teilen Sie ein kleines Programm in `main.v` plus ein Modul `tools/` mit einer öffentlichen Funktion und einem privaten Helfer auf.
2. Markieren Sie ein Struct als `pub`, lassen Sie seine Felder aber privat. Versuchen Sie aus einem anderen Modul, ein Feld zu lesen, und ergänzen Sie dann eine öffentliche Methode, die das für Sie erledigt.
3. Installieren Sie ein Paket aus VPM und importieren Sie es. Führen Sie dann `v list` und `v why` aus, um zu sehen, wie das Projekt davon weiß.

## Weiter

[Kapitel 8: Collections](ch08-collections.md)
