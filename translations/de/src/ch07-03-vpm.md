# VPM

VPM ist Vs Paketregister, und die Werkzeuge, die damit sprechen, sind beim Compiler dabei. Es ist nichts weiter zu installieren: `v install`, `v search`, `v update` und der Rest sind Unterbefehle von `v`. Ein Paket ist einfach ein Modul, daher sieht seine Verwendung exakt aus wie der Import eines Standardbibliotheksmoduls.

## Die Grundlagen

### Installieren

```bash
v install PACKAGE
```

Das Paket wird nach VMODULES heruntergeladen - den globalen Modulordner. Führen Sie `v env` aus, um genau zu sehen, wo das ist; unter Windows liegt es unter Ihrem Benutzerprofil (`...\.vmodules`), und die Umgebungsvariable `VMODULES` überschreibt es.

Nach der Installation importieren Sie das Modul über seinen Namen:

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Im Quellcode erscheint kein Pfad. V löst den Namen über den Modulsuchpfad auf: zuerst den Projektordner, dann `vlib`, dann VMODULES.

### Suchen

```bash
v search json
```

`v search` fragt das Register ab und gibt passende Pakete aus. Der Katalog ändert sich ständig, suchen Sie also, bevor Sie installieren, statt einem Namen zu vertrauen, an den Sie sich erinnern.

### Verwalten, was installiert ist

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` und `v remove` schreiben auch die `v.mod.lock` des Projekts neu, wenn sie innerhalb eines Projekts ausgeführt werden, damit die Lock-Datei konsistent mit dem Installierten bleibt.

### Abhängigkeiten in v.mod

Ein Projekt hält in `v.mod` fest, was es braucht:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Sind die Pakete dort aufgelistet, installiert `v install` ohne Argumente alle:

```bash
v install
```

Eine Abhängigkeitsangabe kann eine Version oder ein Bereich sein, und das
Manifest kann mehr sagen als nur, was zu installieren ist:

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM wählt ein getaggtes Release, das jede Anforderung erfüllt, und geht bei
Konflikten zu älteren Releases zurück. `dependency_overrides` im Root-Manifest
kann die Version eines Pakets im gesamten Graphen erzwingen.

Aufgelöste Commits werden in `v.mod.lock` neben `v.mod` festgehalten. Committen Sie die Lock-Datei, wenn jeder Checkout des Projekts mit denselben Abhängigkeitsversionen bauen soll.

## Tiefer gehen

### Lokale Installationen

`v install --local` legt das Paket in den eigenen Modulordner des Projekts - den mit `v.mod` - statt nach VMODULES:

```bash
v install --local PACKAGE
```

Das hält ein Projekt in sich geschlossen und macht die Abhängigkeit zu einem Teil des Checkouts. `--locked` weigert sich, eine Abhängigkeit anders als in `v.mod.lock` aufzulösen, was CI üblicherweise will.

Projekte mit Bereichen haben präzisere Updates: `v update -p PACKAGE --precise REF` wählt einen exakten Ref und prüft dabei jede Einschränkung, und `v update --latest` erweitert direkte Anforderungen zu Caret-Bereichen für das neueste auflösbare stabile Release. `v install --frozen` verwendet die Lock-Datei, ohne sie zu schreiben. Um zu sehen, *warum* eine Version gewählt wurde, zeigt `v why PACKAGE` die Einschränkung jedes Elternteils, und `v mod graph` gibt die Abhängigkeitskanten mit ihren Versionen aus.

### Ein Modul verlinken, an dem Sie entwickeln

Ein Modul, das Sie bearbeiten, ist nicht installiert - es ist verlinkt. `v link` erstellt einen Symlink vom aktuellen Projekt in VMODULES, unter Verwendung des Felds `name` seiner `v.mod`:

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

Das ist der Ablauf, um eine Bibliothek und einen Konsumenten gleichzeitig zu entwickeln: die Bibliothek bearbeiten, den Konsumenten ausführen, die Änderung sofort sehen.

### Warum ist dieses Modul hier?

Zwei Befehle beantworten ähnliche Fragen aus verschiedenen Quellen:

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` liest die tatsächlichen `import`-Anweisungen und erklärt damit den Build. `v why` liest `v.mod`-Manifeste, berührt nie das Netzwerk und erklärt die deklarierten Abhängigkeiten - auch solche, die niemand mehr importiert.

### Versionsbereiche und andere Quellen

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Bereiche wählen Tags, die jede Anforderung erfüllen, und gehen bei Bedarf über Releases zurück. Eine fehlgeschlagene Auflösung gibt die Anforderungsketten aus, bevor sie etwas Installiertes ändert.

### Werkzeuge ausführen

Ein Paket kann ein Programm statt einer Bibliothek sein:

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` löst den Namen auf, wie es ein Import täte, es gelten also dieselben Suchregeln. Es baut und führt Code aus dem Modulsuchpfad aus - dasselbe Vertrauen, das Sie einem Paket bereits entgegenbringen, wenn Sie es installieren.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Ein Modul importieren, das nicht installiert ist | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Dateien direkt in VMODULES bearbeiten | Ihre Änderungen verschwinden beim nächsten Update und sind nicht in der Versionskontrolle | In einem Ordner entwickeln und ihn mit `v link` verlinken |
| Eine Abhängigkeit in `v.mod` nicht auflisten | Eine andere Maschine kann den Build nicht reproduzieren | In `dependencies` eintragen und `v.mod.lock` committen |
| Erwarten, dass `v why` Importe liest | Es liest nur `v.mod`-Manifeste | `v mod why` verwenden |
| `v update` in einem Projekt ausführen und den Lock-Diff ignorieren | `v.mod.lock` ändert sich mit dem Update | Die Lock-Änderung prüfen und committen |
| Annehmen, ein Paketname sei frei | Das Register ändert sich; ein Name kann vergeben sein | Zuerst `v search` |

## Referenz

| Befehl | Zweck |
|---|---|
| `v install PACKAGE` | Ein Paket nach VMODULES installieren |
| `v install` | Alles aus `v.mod` installieren |
| `v install --local PACKAGE` | In den Projektordner installieren |
| `v search TERM` | VPM durchsuchen |
| `v list` | Installierte Pakete auflisten |
| `v outdated` | Pakete mit Updates auflisten |
| `v show PACKAGE` | Die Details eines Pakets anzeigen |
| `v update [PACKAGE]` | Eines oder alle aktualisieren |
| `v upgrade` | Alle veralteten Module aktualisieren |
| `v remove [PACKAGE]` | Eines oder alle entfernen |
| `v link` / `v unlink` | Das aktuelle Projekt in VMODULES hinzufügen / entfernen |
| `v mod why MODULE` | Die Importkette für ein Modul anzeigen |
| `v why` | Den Abhängigkeitsgraphen aus `v.mod` anzeigen |
| `v tool [NAME]` | Werkzeugmodule auflisten oder ausführen |
| `v env` | VMODULES, VROOT und verwandte Pfade ausgeben |

## Übungen

1. Führen Sie `v search` für ein Thema aus, das Sie interessiert, installieren Sie ein Paket und importieren Sie es in einem Wegwerfprojekt.
2. Fügen Sie `v.mod` eine Abhängigkeit hinzu, führen Sie dann `v install` ohne Argumente aus und prüfen Sie, ob `v.mod.lock` erscheint.
3. Erstellen Sie ein kleines Modul, verlinken Sie es mit `v link` in VMODULES, verwenden Sie es aus einem zweiten Projekt und entfernen Sie es dann mit `v unlink`, um zu beobachten, wie der Import scheitert.

## Weiter

[Kapitel 8: Collections](ch08-collections.md)
