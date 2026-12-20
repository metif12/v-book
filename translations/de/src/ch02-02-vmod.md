# v.mod

Jedes V-Projekt kann eine `v.mod` im Wurzelverzeichnis tragen: ein Manifest, das das Projekt benennt und festhält, wovon es abhängt. Compiler und VPM lesen es - Sie schreiben es.

## Eine minimale Datei

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Es ist gewöhnliche V-Syntax - ein `Module`-Struct-Literal mit Strings in einfachen Anführungszeichen.

## Felder

| Feld | Bedeutung |
|---|---|
| `name` | Der Modulname des Projekts, z. B. `v_book` |
| `description` | Eine Zeile über das Projekt |
| `version` | Semantische Version Ihres Projekts |
| `license` | Lizenzkennung |
| `dependencies` | VPM-Pakete, die dieses Projekt importiert |

Der Name ist die eigene Identität des Projekts: Er muss nicht exakt dem Ordnernamen entsprechen (dieses Buch liegt in `v-book/` und heißt `v_book`).

## Abhängigkeiten

Abhängigkeiten werden von Hand in `dependencies` aufgeführt. Beim Kompilieren löst V Importe gegen drei Orte auf, in dieser Reihenfolge: den Projektordner, `vlib` und die globalen Modulordner. Nichts hält fest, welchen davon ein Build tatsächlich verwendet, daher kann eine Abhängigkeit noch lange in `v.mod` stehen, nachdem der Code sie nicht mehr importiert.

VPM verwaltet die installierten Module:

| Befehl | Wirkung |
|---|---|
| `v install <pkg>` | Ein Modul aus VPM installieren |
| `v remove <pkg>` | Ein installiertes Modul entfernen |
| `v search <term>` | VPM durchsuchen |
| `v update <pkg>` | Ein installiertes Modul aktualisieren |
| `v list` | Installierte Module auflisten |

Die Abhängigkeitsfragen des Projekts selbst beantworten:

| Befehl | Wirkung |
|---|---|
| `v mod why <module>` | Die Importkette ausgeben, die ein Modul in den Build bringt |
| `v mod graph` | Den Abhängigkeitsgraphen anzeigen |

## Ist sie erforderlich?

Ein Ein-Datei-Programm (`v run main.v`) braucht keine. Ein Projekt mit Importen und externen Paketen profitiert von einer: VPM und die Werkzeuge nutzen sie, um zu wissen, was Ihr Projekt ist und was es braucht.

## Tiefer gehen

- `v.mod` ist V-Code, daher liest sich ein Syntaxfehler darin wie ein Syntaxfehler in einem Programm.
- Der Compiler durchsucht zuerst den Projektordner - ein lokales Modul verdeckt ein installiertes Paket mit demselben Namen.
- Halten Sie `dependencies` ehrlich: Führen Sie `v mod why` aus, bevor Sie einen Eintrag löschen, von dem Sie glauben, er sei unbenutzt.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Eine Abhängigkeit vergessen | Importfehler beim Kompilieren | In `dependencies` eintragen und installieren |
| Eine veraltete Abhängigkeit behalten | `v mod why` zeigt, dass nichts sie nutzt | Den Eintrag entfernen |
| Doppelte Anführungszeichen in der Datei | Es ist V-Syntax - einfache Anführungszeichen sind der Stil | `'name'` verwenden |

## Übungen

1. Fügen Sie ein Paket, das Sie mit `v search` finden, einem Wegwerfprojekt hinzu und prüfen Sie das Ergebnis mit `v mod graph`.
2. Führen Sie `v mod why` für ein Modul aus, das dieses Buch importiert, und lesen Sie die Kette.

## Weiter

[Formatierung mit v fmt](ch02-03-formatting.md)
