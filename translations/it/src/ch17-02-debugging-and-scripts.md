# Debug e script

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### Diagnosticare: v doctor e v env

`v doctor` stampa i dettagli che servono a un bug report: la versione del compilatore, lo
stato di git, l'ambiente, e la toolchain C trovata. Segnala anche una `vlib`
che non appartiene all'eseguibile `v`, o un checkout che non è al commit da cui V
è stato compilato.

```bash
v doctor
```

`v env` stampa le impostazioni che il compilatore usa, una per riga, con il valore
a cui V ricadrebbe quando una variabile non è impostata - `VEXE`, `VROOT`, `VOS`,
`VARCH`, `VMODULES`, `VTMP`. Un solo nome dà solo il suo valore, che è ciò che vuole
una sostituzione di shell, e `-json` li dà tutti come un unico oggetto:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## Copertura

La copertura è un processo in due passi: compila con `-coverage`, esegui, poi leggi i
contatori.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Elimina la directory di copertura tra un'esecuzione e l'altra: i contatori vengono
accodati, quindi una vecchia riporta copertura che non esiste più. A volte serve
`-no-skip-unused` perché le funzioni raggiungibili solo via reflection vengano compilate
e contate.

## Ridurre un errore del compilatore

`v reduce` minimizza un programma che fallisce al più piccolo sorgente che
riproduce ancora l'errore:

```bash
v reduce -m 'unknown function' bad.v
```

Senza `-m`, cerca solo un errore di compilazione C, quindi un errore di un checker ha bisogno
che gli si passi il suo testo. Il risultato finisce in `rpdc_<file>.v` nella cartella
corrente. Abbinallo a `v bug`, che apre una issue precompilata su GitHub, così il report
porta un reproducer minimo invece del file che stavi modificando per caso.

## Cronometrare e ripetere

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` è la risposta quando ti chiedi quale di due comandi sia davvero
più economico. `v repeat` esegue un comando più volte e riporta media e dispersione,
con `-w` esecuzioni di warmup, `-s` serie e `-m`/`-f` limiti di regressione per la CI.
`v retry` serve per chiamate di rete instabili o una porta occupata; `-r` e `-t` cambiano i suoi
limiti, e `--` prima del comando tiene i suoi flag fuori dal parser di V.

## Profilazione

La profilazione è un flag di build più che un comando. `-profile` strumenta il
programma, scrive un profilo all'uscita, e `-prof` è la grafia più corta:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Il report ha cinque colonne: numero di chiamate, tempo totale, tempo esclusivo, tempo
medio, e il nome della funzione. La colonna del tempo esclusivo è quella che mostra dove il
programma passa davvero il tempo, ed è quella su cui ordinare:

```bash
sort -n -k3 profile.txt | tail
```

Compagni utili:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Per una misura rapida, un cronometro dentro il programma spesso basta -
[Prestazioni](ch19-performance-and-benchmarking.md) ha il pattern.

