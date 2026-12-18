# Annexe I : Une histoire de V

On fait plus facilement confiance à un langage quand on sait d'où il vient. Cette annexe suit V depuis un projet secondaire en 2019 jusqu'à la série 0.5, et explique les décisions qui ont façonné le langage que vous apprenez - et les raisons derrière elles.

## Avant V : Volt

V est né de [Volt](https://volt-app.com/), un client de bureau pour des services de messagerie qu'Alexander Medvednikov développait. L'écrire dans les langages disponibles à l'époque signifiait se battre contre leurs systèmes de compilation, leurs runtimes et leur cérémonial, alors il a commencé à concevoir un langage adapté au travail : petit, rapide à compiler, sûr par défaut et capable de parler à C. V était à l'origine destiné à un usage personnel ; après que le projet a été mentionné publiquement et que l'intérêt a grandi, il a été ouvert au public (voir l'[article Wikipédia](https://en.wikipedia.org/wiki/V_(programming_language))).

Les inspirations déclarées du langage sont Go d'abord, puis Oberon, Swift, Rust, Kotlin et Python. Si vous connaissez Go, une grande partie de V vous paraîtra familière - la [comparaison](https://vlang.io/compare) sur le site web porte sur les points où V se distingue délibérément.

## Le lancement public

Le dépôt `vlang/v` a été créé le **8 février 2019**. La première version publique, **v0.0.12**, est parue le **20 juin 2019**, sous licence MIT, avec un compilateur déjà capable de se compiler lui-même.

Les premiers mois ont établi le modèle qui tient encore : un petit langage, un compilateur auto-hébergé et un rythme de versions rapide. Le journal des changements consigne qu'à la **0.1.7** (27 juin 2019), tout le code C du compilateur et de `vlib` avait été remplacé par du V, que le formateur officiel `vfmt` était en cours d'activation, et que la CI vérifiait que V pouvait se compiler lui-même et passer ses tests. La **0.1.9** a apporté le support de Windows via MinGW-w64.

## Une chronologie

| Date | Jalon |
|---|---|
| 2019-02-08 | dépôt `vlang/v` créé |
| 2019-06-20 | première version publique (v0.0.12) |
| 2019-06/07 | 0.1.x - auto-hébergement, `vfmt`, CI, Windows via MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - génériques, options de GC, maps à clés non-chaînes, iOS/Android |
| 2023-07-01 | 0.4 - coroutines, Option comme type de première classe, structs anonymes |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - une version majeure |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - le compilateur V3 est le défaut |

Les dates viennent des releases GitHub ; les notes de fonctionnalités, du `CHANGELOG.md` du dépôt V, qui consigne chaque version depuis la 0.1.7.

## Des décisions et leurs raisons

### Compiler vers C

Le backend principal de V émet du C lisible et laisse le compilateur C du système faire l'optimisation. Cette seule décision apporte la portabilité vers toute plateforme qu'une chaîne d'outils C prend en charge, la réutilisation de décennies de travail sur les compilateurs, l'interop C sans passerelle et un débogage facile - vous pouvez lire le code généré. Des backends natifs (`-b native`, amd64 et arm64) et une voie JavaScript/WASM ont grandi à côté, pas à la place.

### Pas de null, pas d'exceptions

V n'a pas de null en dehors de `unsafe`, et pas d'exceptions. Une valeur manquante est `?T` (Option) et un échec est `!T` (Result), et le compilateur exige que les deux soient traités. La raison est le raisonnement local : une signature de fonction dit ce qui peut échouer, et rien ne déroule la pile derrière votre dos. Le chapitre 9 enseigne le modèle.

### Immuable par défaut

Les variables, les structs et les arguments de fonction sont immuables sauf s'ils sont marqués `mut`. Le coût est un mot-clé ; le bénéfice est que la majeure partie du programme ne peut pas changer sous vos pieds, ce qui rend les grandes bases de code plus faciles à maintenir et la concurrence moins effrayante.

### La gestion mémoire comme un spectre

Plutôt que de choisir un seul modèle mémoire, V vous laisse vous déplacer sur un spectre : le GC à traçage par défaut pour le confort, `-autofree` pour laisser le compilateur insérer les libérations (encore expérimental), `-gc none` pour un contrôle manuel, `-prealloc` pour des arènes, et la vérification optionnelle `-ownership` pour une vérification des déplacements à la Rust. La raison est qu'un outil en ligne de commande, un serveur web et un noyau ont des besoins différents. Le chapitre 18 couvre chaque mode.

### Un petit langage avec un seul style

`vfmt` est le formateur officiel et il existe exactement un style. Un petit langage plus un seul format signifie que le code d'inconnus paraît familier - l'objectif de maintenabilité de la page d'accueil, exprimé sous forme d'outil.

### Le compilateur V3

La plus grande décision récente a été de réécrire le frontal et le vérificateur du compilateur en **V3**. La motivation était la vitesse et la mémoire : les annonces du projet en 2026 rapportaient un AST plat utilisant environ 15 fois moins de RAM, puis un compilateur capable de se construire lui-même, de construire veb, les bibliothèques graphiques et une part croissante de la suite de tests. V3 est devenu le défaut sous Linux et macOS en août 2026, et sur tous les systèmes d'exploitation en septembre 2026. V 0.5.3 l'a livré comme unique compilateur et a retiré le repli de compatibilité 0.5.2 ainsi que le drapeau `-new-compiler`.

### Les outils comme partie du langage

V embarque son formateur, son lanceur de tests, son générateur de documentation, son profileur, son gestionnaire de paquets et son serveur de langage (VLS, écrit en V). La série 0.5 a ajouté de l'outillage pour les agents de codage : le compilateur parle le Model Context Protocol (`v mcp`) et embarque des compétences d'agent (`v skills`). Le chapitre 19 couvre les deux.

## Les personnes

V est créé et dirigé par **Alexander Medvednikov** (`medvednikov` sur GitHub). Ce n'est pas un projet d'une seule personne : GitHub comptait **397 contributeurs** au dépôt principal à la fin de 2026, venus de nombreux pays. En nombre de commits, les plus actifs ont été `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`, `metif12`, `ttytm`, `larpon`, `Delta456` et `kbkpbot` - des mainteneurs du compilateur, de la bibliothèque standard et de l'outillage.

Autour du dépôt gravite une communauté qui écrit de la documentation, traduit le site web et ce livre, signale des bugs et répond aux questions. La mascotte officielle est **Veasel** - une belette en forme de V (le nom est V + weasel).

## La communauté

Le développement, les questions et les discussions de conception se font à ciel ouvert : issues et pull requests GitHub, GitHub Discussions, et le serveur Discord (`discord.gg/vlang`) avec des canaux pour le compilateur, la syntaxe, les idées, le framework web et chaque backend. Des présentations et des articles ont fait découvrir V lors de conférences et dans la presse écrite depuis 2019 ; le projet apparaît dans l'indice TIOBE depuis 2025.

## Sources

- [V (langage de programmation)](https://en.wikipedia.org/wiki/V_(programming_language))
  sur Wikipédia (texte sous CC BY-SA 4.0 ; utilisé ici pour les faits, pas cité)
- Le dépôt [`vlang/v`](https://github.com/vlang/v) : date de création,
  versions, contributeurs et historique des commits
- Les fichiers `CHANGELOG.md`, `ROADMAP.md` et `doc/docs.md` du dépôt V
- Le serveur Discord V Language (`discord.gg/vlang`), `#announcements`
  (lu en décembre 2026 ; résumé ici sans pseudonymes)
- [vlang.io](https://vlang.io) et [docs.vlang.io](https://docs.vlang.io)

Le compilateur fait autorité en dernier ressort sur ce qu'est V ; cette annexe raconte comment il en est arrivé là.
