# Cross-Compilation e Deployment

Un linguaggio compilato vale il suo costo alla fine della pipeline: un comando
produce un binario senza runtime da installare. Questo capitolo copre il targeting di
altri sistemi operativi, la compilazione di un binario di release, e il packaging di ciò che
esce.

L'unica idea dietro tutto qui: V genera C per il *target*, e una toolchain C lo collega.
`-os` e `-arch` scelgono il target; se ottieni un eseguibile dipende da se è
disponibile un linker corrispondente.

## Le basi

### Compilare per l'host

Senza flag, `v file.v` scrive un eseguibile accanto al sorgente, e `-o`
dice dove:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` che crea `build/` non è una supposizione: V crea il percorso di output.

### Scegliere un target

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

### Lo pseudo-target `cross`

`-os cross` chiede C portabile invece di un binario:

```bash
v -os cross -o app.c main.v
```

Il testo di help è preciso in merito: V non risolve un `$if` dipendente dal target
durante la generazione; tiene ogni ramo ed emette la condizione come guardia del
preprocessore C. Puoi vedere l'effetto nei file generati - una
build `-os linux` contiene solo i letterali del ramo Linux, mentre una
build `-os cross` li contiene tutti. Le guardie hanno questa forma:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

È così che viene prodotto il `vc/v.c` di bootstrap: un unico file C che il
compilatore di qualsiasi piattaforma può completare.

### Codice specifico per piattaforma

`$if` è a tempo di compilazione: per il target viene emesso solo il ramo corrispondente.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

Il blocco è `v no_run` perché il suo output differisce per piattaforma, ma è
esattamente il punto: il ramo per la piattaforma sbagliata non viene mai emesso, quindi una
build incrociata non deve mai compilare la chiamata al registro su Linux o la chiamata
`epoll` su Windows.

## Approfondimento

### Build di produzione

`-prod` abilita le ottimizzazioni di V e trasforma la maggior parte degli avvisi in errori:

```bash
v -prod -o app main.v
```

Quella seconda metà è la parte utile in pratica: una variabile inutilizzata che è
un avviso in una build normale ferma una build di produzione, quindi `-prod` funge anche
da gate di qualità. Correggi l'avviso invece di silenziarlo.

Da sapere prima di contarci:

- Il tempo di compilazione sale.
- `-prod` è un flag di build, non una modalità di esecuzione: compila prima, poi esegui il binario.
- TinyCC non è un compilatore `-prod`; V si ferma con `tcc is not allowed with
  -prod`.
- Il C ottimizzato passa comunque dal tuo compilatore C. Se la toolchain stessa
  è mal configurata, l'errore è un errore C, non un errore V.

### Configurazione a tempo di build

`-d flag=value` definisce un flag a tempo di compilazione, letto con `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

Lo stesso meccanismo guida `$if`, inclusi flag che esistono solo in alcune
build. Il suffisso `?` significa "può essere non definito":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

Eseguito normalmente stampa `trace off`; `v -d trace run trace.v` stampa
`trace on`. Due flag predefiniti vengono dalla modalità di build: `$if prod` è vero
in una build `-prod`, e `$if debug` è vero in una build `-g`.

### Build di debug e profili

`-g` mantiene le informazioni di debug e imposta `$if debug`, che è il posto per i
controlli costosi:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` stampa `checks enabled`; una build normale stampa `checks disabled`. La
stessa divisione con `-profile file.txt` registra i tempi per funzione - vedi
[Capitolo 22](ch22-performance-and-benchmarking.md).

### Backend

Il backend predefinito è `c`. `v help build` elenca gli altri, e la loro
maturità varia:

- `-b native` compila in codice macchina senza C. Su un host amd64 è
  limitato a Linux/amd64: su Windows si ferma con `the amd64 backend currently
  supports only linux/amd64`.
- `-b js` emette JavaScript per un runtime JS come Node. Controlla `v help
  build-js` per ciò che la tua build supporta - il backend è sperimentale e
  non ogni costrutto V sopravvive al viaggio.

Per il deployment, il default sicuro resta il backend C: raggiunge ogni
piattaforma supportata da V, e il binario è un normale eseguibile nativo.

### Distribuire il binario

Una pipeline di release per una piccola CLI:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` fallisce quando un file ha bisogno di formattazione, e `v vet` riporta
costrutti sospetti - entrambi fanno buoni gate. Archivia ogni binario con un
checksum e dai ai file nomi che un utente può installare senza un README.

Un binario V di produzione porta dentro di sé il runtime V; ciò contro cui collega ancora
è la libreria C del sistema operativo. Il linking statico rimuove anche quella
dipendenza ed è un compito per la toolchain C, passato da V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` e `-ldflags` sono passati al compilatore C verbatim. Su un Linux basato su musl
puoi anche fissare la libc con `-musl`, che è ciò che controlla il ramo `$if musl ?`
nel codice di libreria.

### Immagini container

Poiché un binario di release è autocontenuto, lo stage runtime è banale. Una
build multi-stage tiene il compilatore fuori dall'immagine finale:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### Incorporare asset

Un server che ha bisogno di un file CSS e di una favicon è più facile da distribuire
quando vivono dentro il binario. `v bin2v` trasforma i file in sorgente V:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

Il file generato contiene ogni file come costante:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` riporta l'array di byte a `string`. Le costanti generate sono private
al loro modulo, quindi generali nel modulo che le usa - di solito `main`, come
sopra. Il binario non ha poi sorprese di working directory: gli asset sono sempre
lì.

### Aggiornare la toolchain

`v up` aggiorna il compilatore all'ultima versione dal repository V, e
controlla anche il TinyCC incluso nel frattempo:

```bash
v up
```

Eseguilo tra una release e l'altra, non nel mezzo - un nuovo compilatore può aggiungere
avvisi che una build `-prod` trasforma in errori.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Cross-link verso un altro OS senza una toolchain del target | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` e compila con la toolchain del target, o compila sul target |
| `-os linux -arch arm64` da un host Windows | Il sysroot incluso ha solo file runtime x86_64 | Compila per arm64 sul target o in CI |
| Aspettarsi che `-os` esegua il binario | Una build incrociata produce un file che non puoi eseguire sull'host | Eseguilo sul target (o un emulatore) |
| `-prod` con il TinyCC predefinito | `tcc is not allowed with -prod` | Usa gcc o clang |
| Output dipendente dalla piattaforma in un test | L'output atteso differisce per OS | Testa i rami per piattaforma con `$if` e asserisci per ramo |
| Committare prima di formattare | `v fmt -verify` fa fallire la pipeline | Esegui `v fmt -w .` |

## Riferimento

| Flag / comando | Significato |
|---|---|
| `-o path` | Percorso di output; le directory padre vengono create |
| `-os <os>` | Sistema operativo target |
| `-os cross` | C portabile, tutti i rami `$if` tenuti come guardie |
| `-arch <arch>` | Architettura CPU target |
| `-cc <compiler>` | Compilatore C da usare |
| `-prod` | Build ottimizzata; la maggior parte degli avvisi diventa errori |
| `-g` | Build di debug; imposta `$if debug` |
| `-d flag[=value]` | Define a tempo di compilazione, letto con `$d` |
| `-gc <mode>` | Scelta del garbage collector; `-gc none` lo disabilita |
| `-cflags <flag>` | Passa un flag al compilatore C |
| `-ldflags <flag>` | Passa un flag al linker |
| `-musl` / `-glibc` | Fissa la libc del target |
| `-b <backend>` | `c` (predefinito), `native`, `js`, ... |
| `v bin2v` | Incorpora file come sorgente V |
| `v up` | Aggiorna il compilatore V |
| `v fmt -verify .` / `v vet .` | Gate di formattazione e lint |

## Esercizi

1. Compila in modo incrociato un "hello, world" per Windows dalla tua macchina, e controlla
   il tipo di binario con `file app.exe`.
2. Aggiungi un define `-d version=` a un programma e stampalo da `$d`.
3. Scrivi un programma che stampa il sistema operativo per cui è stato *compilato*, compilalo per due
   target in output `.c`, e trova in ogni file generato il ramo selezionato.
