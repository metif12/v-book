# The cross Target

`-os cross` verlangt portables C statt einer Binary:

```bash
v -os cross -o app.c main.v
```

Der Hilfetext ist dazu präzise: V löst ein zielabhängiges `$if` beim Erzeugen nicht auf; es behält jeden Zweig und gibt die Bedingung als C-Präprozessor-Guard aus. Sie sehen den Effekt in den erzeugten Dateien - ein `-os linux`-Build enthält nur die Literale des Linux-Zweigs, ein `-os cross`-Build enthält alle. Die Guards haben diese Form:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

So wird das Bootstrap-`vc/v.c` erzeugt: eine C-Datei, die der Compiler jeder Plattform fertigstellen kann.
