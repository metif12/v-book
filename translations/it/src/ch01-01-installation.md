# Installazione

V si installa compilandolo dai sorgenti. Il repository di V include lo script di build che lo fa, e il risultato è un singolo eseguibile senza runtime da installare. Questo capitolo segue le istruzioni ufficiali in [il repository di V](https://github.com/vlang/v#installing-v-from-source).

## Cosa ti serve

- Una toolchain C: `make` scarica per te il Tiny C Compiler, quindi di solito bastano un `git` funzionante e una shell. Su Ubuntu e Debian potresti aver bisogno prima degli strumenti di build:

```bash
sudo apt install git build-essential make
```

- Su Windows, esegui `makev.bat` invece di `make` — in CMD, o `./makev.bat` in PowerShell. `makev.bat -msvc` compila con Visual Studio.
- Su FreeBSD, OpenBSD, NetBSD, DragonFly e Solaris, installa GNU `make` ed eseguilo come `gmake`.

## Installare V

Il metodo preferito, su Linux, macOS, Windows, i BSD e WSL allo stesso modo:

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Richiede pochi secondi. Quando finisce, il compilatore è l'eseguibile `v` in quella directory, e `[path to V repo]` può essere ovunque.

Esegui il primo esempio, e il compilatore avrà dimostrato di funzionare:

```bash
./v run examples/hello_world.v
```

Su Windows, `v run examples/hello_world.v` in una shell CMD, o `.\v run examples/hello_world.v` in PowerShell.

> **Nota**
> Compilare dai sorgenti è il metodo raccomandato dalla documentazione di V, e quello che produce sempre un compilatore funzionante. Il pacchetto di una distribuzione — `pkg`, a parte `gmake` — può essere indietro, e i problemi che la gente incontra sono quasi sempre dovuti a un pacchetto obsoleto più che alla build dai sorgenti.

## Mettere V nel PATH

Scrivere ogni volta il percorso completo stanca, quindi metti V nel PATH. V fornisce un comando per farlo: `v symlink`.

Su Unix crea un symlink `v` in `/usr/local/bin`:

```bash
sudo ./v symlink
```

Anche un'altra directory va bene: `./v symlink ~/.local/bin`.

Su Windows, apri una shell come amministratore, `cd` nella directory di V, ed esegui:

```bat
v symlink
```

Riavvia la shell e l'editor dopo, così entrambi vedono il nuovo PATH. Non serve eseguire di nuovo `v symlink` — V resta nel PATH anche con `v up` e dopo i riavvii. Eseguilo di nuovo solo se sposti il repository di V.

## Verificare che abbia funzionato

```bash
v version
```

```console
V 0.5.3
```

`v version` stampa la versione ed esce. Se stampa una versione, sia il compilatore sia la toolchain C funzionano.

Per un controllo più forte, `v self` compila il compilatore con il compilatore appena costruito:

```bash
v self
```

## Aggiornare V

V viene aggiornato spesso. `v up` scarica i sorgenti più recenti e ricompila sul posto, e aggiorna anche i binari TCC inclusi:

```bash
v up
```

Dopo non serve alcuna modifica al PATH — il symlink punta ancora allo stesso eseguibile.

## Quando qualcosa va storto

Il team di V mantiene una bacheca di discussione [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues). Cercala per il tuo sistema operativo prima di aprire un thread, e includi l'output di `v doctor`, che stampa la versione del compilatore, lo stato di git e i dettagli della toolchain C che servono a un maintainer.

## Esercizi

1. Installa V dai sorgenti, esegui `v version`, poi esegui `v up` ed eseguilo di nuovo.
2. Esegui `sudo ./v symlink` (o `v symlink` su Windows), riavvia la shell, e verifica che `v` funzioni dalla tua home directory.
3. Compila uno degli esempi, `v examples/word_counter/word_counter.v`, ed eseguilo sul suo file di esempio.
