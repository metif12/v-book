# Fichiers de test et exécution

Un fichier de test déclare généralement le même module que le code testé, pour pouvoir appeler des fonctions privées :

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Deux fonctions s'exécutent autour de toute la suite : `testsuite_begin` avant le premier test et `testsuite_end` après le dernier - l'endroit pour ouvrir une fixture partagée et la refermer.

Une fonction de test peut renvoyer une erreur. Si l'erreur sort de la fonction, le test échoue, ce qui permet de tester le chemin d'échec sans asserter sur le type de l'erreur :

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Un dossier nommé `testdata` à côté de vos fichiers `_test.v` est ignoré par le lanceur de tests, donc il peut contenir des fixtures : des fichiers texte à analyser, des sources V volontairement cassées, et tout ce qu'un test a besoin de lire. `@VEXE` contient le chemin du compilateur, donc un test peut localiser la chaîne d'outils sous laquelle il tourne :

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Lancer un sous-ensemble

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` prend une liste séparée par des virgules de motifs glob. Sans joker, un motif correspond exactement à un nom de test ; `test_add*` correspond à `test_add` et `test_add_negative`. Un fichier `_test.v` sans fonction correspondante est entièrement ignoré.

`-stats` rapporte chaque test par son nom, son temps, et le nombre d'assertions exécutées :

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
