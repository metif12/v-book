# Compilare per un target

Senza flag, `v file.v` scrive un eseguibile accanto al sorgente, e `-o`
dice dove:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` che crea `build/` non è una supposizione: V crea il percorso di output.

## Scegliere un target

`-os` seleziona il sistema operativo e `-arch` l'architettura della CPU:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

I target testati continuamente sono `windows`, `linux` e `macos`. `v help
build-c` elenca gli altri - `freebsd`, `openbsd`, `android`, `ios`, `haiku`,
`wasm32` e altri - ma il supporto per essi cambia nel tempo, quindi l'output
di help del tuo `v` è l'autorità.

Le release di V includono binari nativi Windows ARM64, quindi il compilatore gira
nativamente anche su quella piattaforma. Compilare *verso* un'architettura resta
comunque soggetto alle regole della toolchain dell'host descritte sotto.

Cosa avviene davvero dipende dall'host. Un programma che usa solo V puro
non ha bisogno delle librerie del target per *generare* codice, ma il link finale esegue comunque un
compilatore C per il target. Su un host Windows con il compilatore
predefinito, un target Linux si ferma al link:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Il messaggio è l'istruzione. Genera il C e passalo a una toolchain che
conosce il target:

```bash
v -os linux -o app.c main.v
```

Su un host con il cross compiler corrispondente installato, lo stesso comando può
collegare direttamente; `-cc` seleziona il compilatore C, e la
variabile d'ambiente `VCROSS_COMPILER_NAME` sovrascrive il cross compiler
predefinito per una sessione (l'help nota `x86_64-w64-mingw32-gcc` per i target Windows
e `clang` per i target Linux).
