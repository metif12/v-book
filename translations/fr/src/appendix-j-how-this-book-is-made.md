# Annexe J : Comment ce livre est réalisé

Cette annexe s'adresse aux lecteurs qui veulent savoir ce qu'il y a derrière le livre - comment les pages que vous lisez sont construites, testées et traduites. Elle n'est pas nécessaire pour apprendre V.

## La source

Le livre est du Markdown, conservé dans un seul dépôt,
[`metif12/v-book`](https://github.com/metif12/v-book) :

| Répertoire | Ce qu'on y trouve |
|---|---|
| `src/` | Le livre anglais : un fichier Markdown par page, plus `SUMMARY.md` |
| `listings/` | Des exemples V plus longs, organisés par chapitre |
| `translations/<code>/src/` | Une arborescence miroir par langue |
| `site/` | Le générateur du site, écrit en V |
| `static/` | CSS, JavaScript, polices, icônes et la coquille hors ligne |
| `tools/` | Le testeur de code et le validateur de structure |

`SUMMARY.md` est la table des matières *et* l'entrée de construction : une page qui n'y figure pas n'est pas publiée. Chaque traduction a son propre `SUMMARY.md`, donc une langue peut prendre du retard sur l'anglais page par page.

## Le générateur du site

Le site est généré par V lui-même - `site/` est un programme V qui utilise le framework web `veb`, sans mdBook, Rust ni Node dans la chaîne d'outils. Il rend le Markdown en HTML, construit la barre latérale gauche et l'index de recherche côté navigateur, écrit le sitemap, la page 404 et le manifeste de l'application web, et copie `static/` dans la sortie. L'anglais est publié à la racine et chaque traduction sous son propre répertoire de langue.

Le générateur exige **V 0.5.3+**, parce qu'il utilise l'API actuelle `$tmpl('file.html', data)` et la compression statique de veb. Construisez tout le livre avec :

```bash
v run site                  # write dist/
v run site serve            # build, then preview at localhost:8090/v-book/
```

Le site se déploie sur GitHub Pages à [metif12.github.io/v-book](https://metif12.github.io/v-book/) via le workflow de `.github/workflows/`.

## Du code testé

Chaque bloc de code `v` du livre est un programme, et la CI le traite comme tel :

- `tools/code_check.vsh` extrait chaque bloc, l'écrit dans son propre `main.v` temporaire et l'exécute avec `v run`. Un bloc qui échoue fait échouer la construction.
- Les blocs `v no_run` sont compilés avec `v -check` mais pas exécutés.
- Les blocs `v ignore` sont ignorés.
- Quand un bloc `output` suit un bloc de code, le texte affiché doit lui correspondre exactement. `tools/show_outputs.v` écrit ces blocs, en ne gardant la sortie que lorsqu'un bloc affiche deux fois la même chose, afin que le temps, l'ordre des maps et les adresses ne finissent jamais dans le livre.
- `tools/validate.vsh` vérifie la structure : chaque lien du SUMMARY existe, chaque page est atteignable, et chaque traduction a les mêmes pages que l'anglais.

Le workflow GitHub Actions exécute le testeur de code, vérifie le générateur du site avec `v -check site`, construit le site et exécute le validateur.

## Traductions

La source anglaise fait foi ; `translations/<code>/src/` la reflète pour chaque langue, et la prose est traduite tandis que chaque bloc de code reste exactement identique à l'anglais - le testeur exécute les mêmes programmes dans chaque langue. Les arborescences `ar`, `fa` et `ur` sont de droite à gauche, ce que la coquille du site gère avec `dir` et les règles RTL de `book.css`.

Consultez [`translations/README.md`](https://github.com/metif12/v-book/blob/main/translations/README.md) pour savoir comment contribuer une traduction.

## Contribuer

Les issues, corrections et pull requests sont les bienvenus sur [`metif12/v-book`](https://github.com/metif12/v-book). Si vous trouvez une erreur dans un exemple, le compilateur fait autorité - exécutez l'exemple et comparez.
