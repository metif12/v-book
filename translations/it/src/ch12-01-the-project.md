# Il progetto

```
wordcount/
  v.mod
  main.v
```

Un file basta per uno strumento di questa dimensione. `main.v` contiene la logica di conteggio,
il parser degli argomenti e `fn main`; un file di test gli sta accanto più tardi.

## Setup del progetto

`v init` crea il file del modulo e un `main.v` hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Scrive un `v.mod` con il nome del progetto, e un `main.v` che stampa
`Hello World!`. Da qui in poi sostituiamo `main.v` con il nostro codice e lo eseguiamo
con `v run .`.
