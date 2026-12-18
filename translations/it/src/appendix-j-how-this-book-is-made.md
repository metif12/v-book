# Appendice J: Come è Fatto Questo Libro

Questa appendice è per i lettori che vogliono sapere cosa c'è dietro il libro - come
le pagine che stai leggendo sono costruite, testate e tradotte. Non ti serve per
imparare V.

## Il sorgente

Il libro è Markdown, tenuto in un unico repository,
[`metif12/v-book`](https://github.com/metif12/v-book):

| Directory | Cosa c'è |
|---|---|
| `src/` | Il libro inglese: un file Markdown per pagina, più `SUMMARY.md` |
| `listings/` | Esempi V più lunghi, organizzati per capitolo |
| `translations/<code>/src/` | Un albero speculare per ogni lingua |
| `site/` | Il generatore del sito, scritto in V |
| `static/` | CSS, JavaScript, font, icone e la shell offline |
| `tools/` | Il tester del codice e il validatore della struttura |

`SUMMARY.md` è il sommario *e* l'input della build: una pagina che non è
elencata lì non viene pubblicata. Ogni traduzione ha il suo `SUMMARY.md`, quindi una
lingua può restare indietro rispetto all'inglese pagina per pagina.

## Il generatore del sito

Il sito è generato da V stesso - `site/` è un programma V che usa il framework web
`veb`, senza mdBook, Rust o Node nella toolchain. Trasforma il Markdown in HTML,
costruisce la barra laterale sinistra e l'indice di ricerca nel browser, scrive la
sitemap, la pagina 404 e il manifest della web app, e copia `static/` nell'output.
L'inglese è pubblicato alla radice e ogni traduzione sotto la propria directory di lingua.

Il generatore richiede **V 0.5.3+**, perché usa l'API attuale
`$tmpl('file.html', data)` e la compressione statica di veb. Costruisci l'intero
libro con:

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

Il sito viene distribuito su GitHub Pages a
[metif12.github.io/v-book](https://metif12.github.io/v-book/) tramite il
workflow in `.github/workflows/`.

## Codice che è testato

Ogni blocco di codice `v` nel libro è un programma, e la CI lo tratta come tale:

- `tools/code_check.vsh` estrae ogni blocco, lo scrive in un proprio `main.v`
  temporaneo, e lo esegue con `v run`. Un blocco che fallisce fa fallire la build.
- I blocchi `v no_run` sono compilati con `v -check` ma non eseguiti.
- I blocchi `v ignore` vengono saltati.
- Quando un fence `output` segue un blocco, il testo stampato deve corrispondervi
  esattamente. `tools/show_outputs.v` scrive quei fence, tenendo l'output solo
  quando un blocco stampa la stessa cosa due volte, così tempo, ordine delle mappe e indirizzi
  non finiscono mai nel libro.
- `tools/validate.vsh` controlla la struttura: ogni link del SUMMARY esiste, ogni
  pagina è raggiungibile, e ogni traduzione ha le stesse pagine dell'inglese.

Il workflow di GitHub Actions esegue il tester del codice, controlla il generatore del sito con
`v -check site`, costruisce il sito ed esegue il validatore.

## Traduzioni

Il sorgente inglese è canonico; `translations/<code>/src/` lo rispecchia per ogni
lingua, e la prosa è tradotta mentre ogni blocco di codice resta esattamente come in
inglese - il tester esegue gli stessi programmi in ogni lingua. Gli alberi `ar`, `fa`
e `ur` sono da destra a sinistra, cosa che la shell del sito gestisce con `dir` e
le regole RTL in `book.css`.

Vedi [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md)
per come contribuire a una traduzione.

## Contribuire

Issue, correzioni e pull request sono benvenuti su
[`metif12/v-book`](https://github.com/metif12/v-book). Se trovi un errore in
un esempio, il compilatore è l'autorità finale - esegui l'esempio e confronta.
