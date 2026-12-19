# Test Files and Running Tests

Un file di test di solito dichiara lo stesso modulo del codice che testa, così può
chiamare funzioni private:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Due funzioni girano attorno all'intera suite: `testsuite_begin` prima del primo
test e `testsuite_end` dopo l'ultimo - il posto per aprire un fixture condiviso
e richiuderlo.

Una funzione di test può restituire un errore. Se l'errore si propaga fuori dalla
funzione, il test fallisce, il che rende possibile testare il percorso di fallimento
senza asserire sul tipo dell'errore:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Una cartella chiamata `testdata` accanto ai tuoi file `_test.v` è ignorata dal test
runner, quindi può contenere fixture: file di testo da parsare, sorgenti V
deliberatamente rotti, e qualsiasi altra cosa un test debba leggere. `@VEXE` contiene il
percorso del compilatore, così un test può localizzare la toolchain sotto cui gira:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Eseguire un sottoinsieme

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` accetta una lista separata da virgole di pattern glob. Senza wildcard
un pattern corrisponde esattamente a un nome di test; `test_add*` corrisponde a `test_add` e
`test_add_negative`. Un file `_test.v` senza funzione corrispondente viene saltato
del tutto.

`-stats` riporta ogni test per nome, il suo tempo, e quante asserzioni ha fatto:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
