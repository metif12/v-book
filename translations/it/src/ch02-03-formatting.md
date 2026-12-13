# Formattazione con v fmt

La formattazione non è più stile quando uno strumento la impone. `v fmt` riscrive un file V nella forma canonica, e la toolchain di V si aspetta che ogni file sia in quella forma: il compilatore, `v vet` e la libreria standard concordano tutti su di essa.

## Eseguirlo

`v fmt` legge un file o una directory e scrive il sorgente formattato su standard output. Per modificare i file, passa `-w`:

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Per controllare senza toccare nulla — la forma che vuole un job di CI — usa `-verify`, o il più rapido `-c`:

```bash
v fmt -verify .
```

La documentazione raccomanda di configurare l'editor in modo che `v fmt -w` giri a ogni salvataggio. Un'esecuzione costa poco, di solito sotto i 30 millisecondi, quindi non c'è nulla da aspettare.

## Cosa corregge

Tab per l'indentazione, spazi attorno agli operatori binari, uno spazio dopo la virgola, e una riga vuota tra le dichiarazioni. Un file che non passa il controllo è un file che qualcun altro non riesce a leggere:

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## Lo stile che V impone

- L'indentazione è un tab.
- L'allineamento dei campi è lasciato a `v fmt`: le righe consecutive della stessa struct si allineano.
- Una funzione corta può tenere la graffa sulla stessa riga, purché l'intero corpo sia una sola istruzione che sta in 100 colonne:
  `fn add(a int, b int) int { return a + b }`.
- I letterali stringa possono usare apici singoli o doppi; una stringa con un apice singolo dentro usa i doppi apici.
- Le importazioni sono raggruppate: prima la libreria standard, poi le terze parti.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Un blocco che non va mai toccato — una tabella disposta a mano, una stringa con spazi deliberati — si avvolge nei commenti:

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` è un comando separato: segnala costrutti sospetti — una variabile ombreggiata, un risultato inutilizzato — e riguarda la correttezza più che la forma.

## v vet

`v vet` esegue i controlli statici del compilatore su un file o una directory:

```bash
v vet .
```

`v vet` è il controllo da eseguire prima di `v test`, perché intercetta la classe di errori che un compilatore può permettersi di ignorare.

## Integrazione con l'editor

La maggior parte degli editor formatta al salvataggio con una sola impostazione; l'impostazione da cercare è `v fmt -w`. La regola che conta è la stessa ovunque: mai formattare a mano, ed esegui `v fmt -verify .` prima di aprire una pull request.

## Esercizi

1. Prendi un file con tab e spazi misti, esegui `v fmt -w` su di esso, poi `git diff` del risultato.
2. Esegui `v fmt -verify .` nel tuo progetto e annota l'output.
3. Avvolgi un blocco in `// vfmt off` e `// vfmt on`, esegui `v fmt -w`, e conferma che il blocco ha mantenuto la sua forma.
4. Esegui `v vet` su un file con una variabile inutilizzata e leggi cosa dice.
