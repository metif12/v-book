# Installation

V wird installiert, indem man es aus dem Quellcode baut. Das V-Repository enthält das Build-Skript dafür, und das Ergebnis ist eine einzelne ausführbare Datei ohne Runtime, die installiert werden müsste. Dieses Kapitel folgt den offiziellen Anweisungen im [V-Repository](https://github.com/vlang/v#installing-v-from-source).

## Was Sie brauchen

- Eine C-Toolchain: `make` lädt den Tiny C Compiler für Sie herunter, daher reichen meist ein funktionierendes `git` und eine Shell. Unter Ubuntu und Debian brauchen Sie eventuell zuerst die Build-Werkzeuge:

```bash
sudo apt install git build-essential make
```

- Unter Windows führen Sie `makev.bat` statt `make` aus - in CMD, oder `./makev.bat` in PowerShell. `makev.bat -msvc` baut stattdessen mit Visual Studio.
- Unter FreeBSD, OpenBSD, NetBSD, DragonFly und Solaris installieren Sie GNU `make` und rufen es als `gmake` auf.

## V installieren

Die bevorzugte Methode, unter Linux, macOS, Windows, den BSDs und WSL gleichermaßen:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Das dauert ein paar Sekunden. Wenn es fertig ist, ist der Compiler die `v`-Executable in diesem Verzeichnis, und `[path to V repo]` kann überall liegen.

Führen Sie das erste Beispiel aus, und der Compiler hat sich selbst bewiesen:

```bash
./v run examples/hello_world.v
```

Unter Windows `v run examples/hello_world.v` in einer CMD-Shell oder `.\v run examples/hello_world.v` in PowerShell.

> **Hinweis**
> Der Build aus dem Quellcode ist die Methode, die die V-Dokumentation empfiehlt, und die einzige, die immer einen funktionierenden Compiler erzeugt. Ein Distributionspaket - `pkg`, abgesehen von `gmake` - hinkt womöglich hinterher, und die Probleme, auf die Leute stoßen, liegen fast immer an einem veralteten Paket statt am Quellcode-Build.

## V auf den PATH legen

Jedes Mal den vollen Pfad zu tippen wird mühsam, also legen Sie V auf den PATH. V bringt dafür einen Befehl mit: `v symlink`.

Unter Unix erzeugt er einen `v`-Symlink in `/usr/local/bin`:

```bash
sudo ./v symlink
```

Ein anderes Verzeichnis funktioniert auch: `./v symlink ~/.local/bin`.

Unter Windows öffnen Sie eine Shell als Administrator, wechseln mit `cd` in das V-Verzeichnis und führen aus:

```bat
v symlink
```

Starten Sie danach Ihre Shell und Ihren Editor neu, damit beide den neuen PATH übernehmen. Es ist nicht nötig, `v symlink` erneut auszuführen - V bleibt durch `v up` und Neustarts hindurch auf dem PATH. Führen Sie es nur erneut aus, wenn Sie das V-Repository verschieben.

## Prüfen, ob es funktioniert hat

```bash
v version
```

```console
V 0.5.3
```

`v version` gibt die Version aus und beendet sich. Wenn eine Version erscheint, funktionieren Compiler und C-Toolchain beide.

Für eine gründlichere Prüfung kompiliert `v self` den Compiler mit dem Compiler, der gerade gebaut wurde:

```bash
v self
```

## V aktualisieren

V wird oft aktualisiert. `v up` holt die neuesten Quellen und baut an Ort und Stelle neu, und es frischt auch die mitgelieferten TCC-Binaries auf:

```bash
v up
```

Danach ist keine PATH-Änderung nötig - der Symlink zeigt weiterhin auf dieselbe Executable.

## Wenn etwas schiefgeht

Das V-Team betreibt ein Diskussionsforum zu [Installationsproblemen](https://github.com/vlang/v/discussions/categories/installation-issues). Suchen Sie dort nach Ihrem Betriebssystem, bevor Sie einen Thread eröffnen, und fügen Sie die Ausgabe von `v doctor` bei, das die Compilerversion, den Git-Zustand und die Details der C-Toolchain ausgibt, die ein Maintainer braucht.

## Übungen

1. Installieren Sie V aus dem Quellcode, führen Sie `v version` aus, dann `v up` und erneut `v version`.
2. Führen Sie `sudo ./v symlink` (oder `v symlink` unter Windows) aus, starten Sie Ihre Shell neu und prüfen Sie, ob `v` aus Ihrem Home-Verzeichnis funktioniert.
3. Bauen Sie eines der Beispiele, `v examples/word_counter/word_counter.v`, und führen Sie es mit seiner Beispieldatei aus.
