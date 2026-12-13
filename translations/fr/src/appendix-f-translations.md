# Annexe F : Traductions

Ce livre est disponible en 16 langues. La source anglaise fait foi : chaque autre langue est une arborescence de Markdown qui reflète `src/` et se construit à partir de la même table des matières.

| Code | Langue | Direction | État |
|------|----------|-----------|-------|
| en | English | LTR | Canonique |
| de | Deutsch | LTR | En retard sur l'édition anglaise |
| es | Español | LTR | En retard sur l'édition anglaise |
| fr | Français | LTR | En retard sur l'édition anglaise |
| zh | 简体中文 | LTR | En retard sur l'édition anglaise |
| ru | Русский | LTR | En retard sur l'édition anglaise |
| ja | 日本語 | LTR | En retard sur l'édition anglaise |
| ko | 한국어 | LTR | En retard sur l'édition anglaise |
| pt | Português | LTR | En retard sur l'édition anglaise |
| it | Italiano | LTR | En retard sur l'édition anglaise |
| ar | العربية | RTL | En retard sur l'édition anglaise |
| fa | فارسی | RTL | En retard sur l'édition anglaise |
| hi | हिन्दी | LTR | En retard sur l'édition anglaise |
| bn | বাংলা | LTR | En retard sur l'édition anglaise |
| ur | اردو | RTL | En retard sur l'édition anglaise |
| id | Bahasa Indonesia | LTR | En retard sur l'édition anglaise |
| tr | Türkçe | LTR | En retard sur l'édition anglaise |

Les trois langues de droite à gauche sont celles à surveiller quand on change la coquille du site : `book.css` porte les règles RTL, et l'attribut `dir` de la page est ce qui bascule la barre latérale, le paginateur et la colonne de lecture.

## Ce que signifie « en retard »

Chaque locale a toutes les pages, mais elles ont été traduites depuis une édition antérieure. L'anglais actuel a environ 430 blocs de code V ; chaque traduction en a environ 166. Une traduction qui décrit une édition plus ancienne reste utile, mais sa prose peut contredire le code affiché à côté.

Deux règles rendent une mise à jour sûre :

- **Ne traduisez jamais le code.** Un bloc V est copié de l'anglais sans changement, y compris sa clôture (`v`, `v ignore`, `v no_run`) et toute clôture `output` en dessous.
- **Ne traduisez que la prose autour.** Titres, paragraphes, tableaux et texte des liens - le code porte le sens lui-même.

## Construire une langue

Chaque langue est un répertoire de la même forme :

```
translations/zh/src/SUMMARY.md
translations/zh/src/ch00-introduction.md
translations/zh/src/ch01-getting-started.md
```

`SUMMARY.md` pilote la construction : une page qui n'y figure pas n'est pas dans le site de cette langue. `tools/validate.vsh` vérifie que chaque traduction liste chaque page listée par la source anglaise, et signale celles qui ne le font pas.

```bash
v run tools/validate.vsh             # structure: every translation lists every page
v run tools/code_check.vsh translations/zh/src   # compile every V block in one language
v run site                          # builds every language into dist/
```

## Mettre à jour une page

1. Lisez la page anglaise et la traduction existante côte à côte.
2. Copiez chaque bloc de code de l'anglais exactement tel qu'il est, blocs `output` compris.
3. Traduisez la prose autour.
4. Lancez `v run tools/code_check.vsh translations/<code>/src` pour prouver que le code et la sortie affichée concordent toujours.
5. Compilez avec `v run site` et lisez la page dans votre langue.

## Contribuer

Voir [translations/README.md](https://github.com/metif12/v-book/blob/main/translations/README.md) pour le flux de travail et comment ajouter une nouvelle locale.
