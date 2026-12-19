# Building for a Target

Ohne Flags schreibt `v file.v` eine ausführbare Datei neben die Quelle, und `-o` sagt, wohin:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

Dass `-o build/app` das Verzeichnis `build/` erzeugt, ist keine Vermutung: V legt den Ausgabepfad an.

## Ein Ziel wählen

`-os` wählt das Betriebssystem und `-arch` die CPU-Architektur:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Die kontinuierlich getesteten Ziele sind `windows`, `linux` und `macos`. `v help build-c` listet den Rest - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` und mehr - aber ihre Unterstützung ändert sich mit der Zeit, die Hilfe-Ausgabe Ihres eigenen `v` ist also maßgeblich.

Vs eigene Releases enthalten native Windows-ARM64-Binaries, sodass der Compiler auch auf dieser Plattform nativ läuft. Das Cross-Kompilieren *zu* einer Architektur unterliegt weiterhin den unten beschriebenen Regeln der Host-Toolchain.

Was tatsächlich passiert, hängt vom Host ab. Ein Programm, das nur reines V verwendet, braucht keine Zielbibliotheken, um Code zu *erzeugen*, aber das abschließende Linken führt trotzdem einen C-Compiler für das Ziel aus. Auf einem Windows-Host mit dem Standard-Compiler stoppt ein Linux-Ziel beim Linken:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Die Meldung ist die Anweisung. Erzeugen Sie C und übergeben Sie es einer Toolchain, die das Ziel kennt:

```bash
v -os linux -o app.c main.v
```

Auf einem Host mit installiertem passendem Cross-Compiler kann derselbe Befehl direkt linken; `-cc` wählt den C-Compiler, und die Umgebungsvariable `VCROSS_COMPILER_NAME` überschreibt für eine Sitzung den Standard-Cross-Compiler (die Hilfe nennt `x86_64-w64-mingw32-gcc` für Windows-Ziele und `clang` für Linux-Ziele).
