# Appendice F: Traduzioni

Questo libro è disponibile in 16 lingue. Il sorgente inglese è canonico: ogni
altra lingua è un albero di Markdown che rispecchia `src/` ed è costruito dallo
stesso indice.

| Codice | Lingua | Direzione | Stato |
|------|----------|-----------|-------|
| en | English | LTR | Canonico |
| de | Deutsch | LTR | Indietro rispetto all'edizione inglese |
| es | Español | LTR | Indietro rispetto all'edizione inglese |
| fr | Français | LTR | Indietro rispetto all'edizione inglese |
| zh | 简体中文 | LTR | Indietro rispetto all'edizione inglese |
| ru | Русский | LTR | Indietro rispetto all'edizione inglese |
| ja | 日本語 | LTR | Indietro rispetto all'edizione inglese |
| ko | 한국어 | LTR | Indietro rispetto all'edizione inglese |
| pt | Português | LTR | Indietro rispetto all'edizione inglese |
| it | Italiano | LTR | Indietro rispetto all'edizione inglese |
| ar | العربية | RTL | Indietro rispetto all'edizione inglese |
| fa | فارسی | RTL | Indietro rispetto all'edizione inglese |
| hi | हिन्दी | LTR | Indietro rispetto all'edizione inglese |
| bn | বাংলা | LTR | Indietro rispetto all'edizione inglese |
| ur | اردو | RTL | Indietro rispetto all'edizione inglese |
| id | Bahasa Indonesia | LTR | Indietro rispetto all'edizione inglese |
| tr | Türkçe | LTR | Indietro rispetto all'edizione inglese |

Le tre lingue da destra a sinistra sono quelle da tenere d'occhio quando si cambia la
shell del sito: `book.css` contiene le regole RTL, e l'attributo `dir` della pagina
è ciò che commuta la sidebar, il pager e la colonna di lettura.

## Cosa significa "indietro"

Ogni locale ha tutte le pagine, ma sono state tradotte da un'edizione
precedente. L'inglese attuale ha circa 430 blocchi di codice V; ogni traduzione
ne ha circa 166. Una traduzione che descrive un'edizione più vecchia è comunque utile,
ma la sua prosa può non concordare con il codice mostrato accanto.

Due regole rendono sicuro un aggiornamento:

- **Non tradurre mai il codice.** Un blocco V si copia dall'inglese invariato,
  incluso il suo fence (`v`, `v ignore`, `v no_run`) e qualsiasi fence `output`
  sotto di esso.
- **Traduci solo la prosa attorno.** Titoli, paragrafi, tabelle e
  testo dei link - il codice porta il significato da sé.

## Costruire una lingua

Ogni lingua è una directory della stessa forma:

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` guida la build: una pagina che non è in esso non è nel sito di quella
lingua. `tools/validate.vsh` controlla che ogni traduzione elenchi ogni
pagina che il sorgente inglese elenca, e riporta quelle che non lo fanno.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Aggiornare una pagina

1. Leggi la pagina inglese e la traduzione esistente affiancate.
2. Copia ogni fence di codice dall'inglese esattamente com'è, fence `output` inclusi.
3. Traduci la prosa attorno.
4. Esegui `v run tools/code_check.vsh translations/<code>/src` per provare che il codice e il suo output mostrato concordano ancora.
5. Compila con `v run site` e leggi la pagina nella tua lingua.

## Contribuire

Vedi [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) per il flusso di lavoro e
come aggiungere un nuovo locale.
