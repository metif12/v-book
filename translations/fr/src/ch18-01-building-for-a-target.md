# Compiler pour une cible

Sans drapeaux, `v file.v` écrit un exécutable à côté de la source, et `-o` dit où :

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` qui crée `build/` n'est pas une supposition : V crée le chemin de sortie.

## Choisir une cible

`-os` sélectionne le système d'exploitation et `-arch` l'architecture du processeur :

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

Les cibles testées en continu sont `windows`, `linux` et `macos`. `v help build-c` liste les autres - `freebsd`, `openbsd`, `android`, `ios`, `haiku`, `wasm32` et davantage - mais leur support change au fil du temps, donc la sortie d'aide de votre propre `v` fait foi.

Les releases de V incluent des binaires Windows ARM64 natifs, donc le compilateur tourne aussi nativement sur cette plateforme. La compilation croisée *vers* une architecture reste soumise aux règles de chaîne d'outils de l'hôte ci-dessous.

Ce qui se passe réellement dépend de l'hôte. Un programme qui n'utilise que du V pur n'a besoin d'aucune bibliothèque cible pour *générer* du code, mais l'édition de liens finale exécute toujours un compilateur C pour la cible. Sur un hôte Windows avec le compilateur par défaut, une cible Linux s'arrête à l'édition de liens :

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

Le message est l'instruction. Générez du C et remettez-le à une chaîne d'outils qui connaît la cible :

```bash
v -os linux -o app.c main.v
```

Sur un hôte avec le compilateur croisé correspondant installé, la même commande peut éditer directement les liens ; `-cc` choisit le compilateur C, et la variable d'environnement `VCROSS_COMPILER_NAME` remplace le compilateur croisé par défaut pour une session (l'aide mentionne `x86_64-w64-mingw32-gcc` pour les cibles Windows et `clang` pour les cibles Linux).
