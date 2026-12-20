# Capitolo 17: Tooling

Il comando `v` è una toolchain, non solo un compilatore. Questo capitolo copre i
comandi a cui ricorrerai davvero, cosa fa ognuno, e cosa stampa.


## In questo capitolo

- [Comandi di ogni giorno](ch17-01-everyday-commands.md)
- [Debug e script](ch17-02-debugging-and-scripts.md)
- [Dump di un'espressione](ch17-03-dumping-an-expression.md)
- [Shader GPU](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Pacchetti e strumenti

I moduli si installano da [VPM](https://vpm.url4e.com) in `~/.vmodules`:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Le dipendenze risolte per un progetto sono registrate in `v.mod.lock`, e
`v install --locked` rifiuta di risolverle diversamente.

`v link` crea un symlink del progetto corrente in `~/.vmodules`, ed è così che
sviluppi un modulo e lo usi nello stesso momento. `v unlink` lo annulla.

`v tool NAME` compila ed esegue un modulo strumento per nome, come lo risolverebbe
un'importazione - nessun percorso da ricordare:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Eseguire `v fmt` e aspettarsi che il file cambi | Il sorgente formattato viene stampato | Usa `v fmt -w` |
| Usare `v fmt -c` come unico gate di CI | È più rapido ma meno preciso di `-verify` | Usa `-verify` in CI |
| Un errore di battitura in `-run-only` | Nulla corrisponde, e V riporta successo con 0 test | Controlla il pattern e il totale |
| Aspettarsi che `v -check` intercetti gli errori C | Solo il codice V viene parsato e controllato | Fai anche una build vera |
| `v up` dentro una pipeline CI | Cambia il compilatore sotto la build | Fissa una versione |
| Leggere `v doctor` come opzionale in un bug report | Porta gli avvisi di disallineamento vlib/compilatore | Incollalo intero |
| Eseguire `v watch` in uno script | Continua a girare e riesegue a ogni cambiamento | Eseguilo in un terminale |
| Riusare una directory di copertura | I contatori vengono accodati, quindi il report è vecchio | Eliminala tra un'esecuzione e l'altra |
| Parsare diagnostiche colorate in uno script | Le sequenze ANSI sporcano il testo | `-nocolor`, o `-json-errors` per la struttura |
| Aspettarsi che `v mcp install` richieda un token | La voce nomina il compilatore, nient'altro | Nulla da configurare |

## Riferimento

| Comando | A cosa risponde |
|---|---|
| `v fmt` | Il sorgente è formattato? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Qualcosa sembra sospetto? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | I test passano? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Cosa documenta questo modulo? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Qual è la forma di questo file? (`-p` per JSON su stdout) |
| `v where` | Dove è dichiarato questo simbolo? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Cosa importa questo modulo? |
| `v reduce` | Qual è il sorgente più piccolo che fallisce ancora? |
| `v cover` | Cosa ha eseguito la corsa dei test? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Quali funzioni pubbliche mancano di un commento di documentazione? (`-p`, `--verify`) |
| `v check-md` | I blocchi V in questo Markdown compilano? |
| `v bump` | Sposta avanti la versione in `v.mod` (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Incorpora questi file come costanti V |
| `v time`, `v repeat`, `v retry` | Quanto ci vuole, ed è instabile? |
| `v mcp` | Come parla un agente di coding a questo compilatore? (`serve`, `tools`, `install`) |
| `v skills` | Quali agent skill include questo compilatore? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Il codice V compila ancora? |
| `v -json-errors`, `v -agent-errors` | Uno strumento può leggere le diagnostiche come JSON? (la forma agente implica quella JSON) |
| `v -color`, `v -nocolor` | Le diagnostiche devono mantenere i colori ANSI? |
| `v -profile` | Dove passa il tempo il programma? |
| `v doctor`, `v env` | Cosa sta facendo questa installazione? |
| `v up`, `v clean` | Aggiorna il compilatore, rimuovi residui di build |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Gestione dei pacchetti |
| `v link`, `v unlink` | Usa un checkout locale come modulo installato |
| `v tool` | Esegue un modulo strumento per nome |

## Esercizi

1. Esegui `v fmt -l .` in un progetto, formatta un file elencato con `-w`, e conferma che sparisce dalla lista.
2. Aggiungi due funzioni `test_`, fanne fallire una, ed esegui solo l'altra con `-run-only`.
3. Compila un piccolo programma con `-profile profile.txt`, poi ordina il report per tempo esclusivo e nomina la funzione più lenta.

## Avanti

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
