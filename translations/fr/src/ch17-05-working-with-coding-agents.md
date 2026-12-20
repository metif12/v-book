# Working with Coding Agents

## Parler aux agents de codage : v mcp

V fournit un serveur Model Context Protocol (MCP) qui expose le compilateur lui-même comme outils. MCP est le protocole que parlent les agents de codage et les éditeurs ; le serveur est la façon dont un agent pose une question à V au lieu de deviner.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Les outils répondent à des questions que seul le compilateur peut trancher : quel projet est-ce (`v_project_info`), ce qu'un fichier déclare (`v_symbols`), ce qui se trouve à une position (`v_symbol_at`), où un symbole est utilisé (`v_references`), une signature de la stdlib (`v_stdlib_doc`), si le code passe le contrôle de types (`v_check`), si les tests passent (`v_test_run`), les routes d'une application veb (`v_veb_routes`), plus des outils de formatage, de renommage et d'édition gardée (`v_format`, `v_rename_symbol`, `v_edit_replace`). L'analyseur et le formateur tournent dans le processus, donc ils répondent correctement sur du code qui ne compile pas encore ; `v_check` exécute le compilateur, donc sa réponse est celle que donnerait une compilation.

Enregistrez le serveur auprès d'un client au lieu d'éditer son JSON à la main :

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Les clients qu'il connaît :

| Client | Fichier utilisateur | Fichier de projet | Clé |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | le `settings.json` de Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Une entrée opencode, telle que `v mcp install` l'écrit, ressemble à ceci :

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Les autres clients prennent une chaîne `command` plus un tableau `args` au lieu d'un seul tableau `command`. L'entrée nomme le compilateur qui a lancé l'installeur, par son chemin complet, pour qu'elle continue de fonctionner quand `PATH` change. L'installeur édite le fichier textuellement : les commentaires autour de l'entrée survivent, les autres réglages restent intacts, et un JSON invalide est signalé plutôt que réécrit. Il n'écrit ni jeton ni identifiant - il n'y a rien à authentifier.

Une boucle utile une fois le serveur connecté :

1. `v_project_info` une fois, pour connaître le module, le compilateur et la racine.
2. `v_symbols` avant de lire un fichier ; il porte les commentaires de doc.
3. `v_check` après chaque changement ; il renvoie fichier, ligne et colonne.
4. `v_test_run` pour le comportement - `v_check` ne peut pas attraper un résultat faux.

Le serveur publie aussi des ressources : chaque texte d'aide installé est lisible comme `v://help/<topic>`, et les compétences embarquées sont lisibles comme `skill://<name>/<path>`.

## Compétences d'agent : v skills

Le compilateur porte aussi des compétences d'agent - de courts ensembles d'instructions qu'un agent charge quand une tâche leur correspond. Une compétence est un répertoire avec un point d'entrée `SKILL.md`, la disposition que les agents de codage lisent déjà.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Les compétences de projet vivent dans `.agents/skills/<name>/` et les globales dans `~/.agents/skills/<name>/`. N'installez que ce dont le travail a besoin : un agent peut garder les noms et les descriptions dans son contexte et charger la compétence complète à la demande. L'installation enregistre ce qu'elle a écrit dans `origin.json` à côté des répertoires de compétences, ce qui permet à `update` de distinguer une vieille copie inchangée (`stale`) d'une copie éditée localement (`edited or unrecorded`). `--force` écrase les éditions locales, `--dry-run` fait un aperçu, et `v up -skills` rafraîchit les compétences globales en mettant à jour V.

## Sortie de compilateur adaptée aux agents

Un agent qui lit la sortie du compilateur veut de la structure, pas un extrait de source. Trois drapeaux contrôlent cela :

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` affiche chaque erreur, avertissement et remarque comme un objet JSON par ligne sur stderr, avec `file`, `line`, `col`, `end_line`, `end_col`, `severity` et `message`. Les lignes et colonnes commencent à 1 et les colonnes comptent les octets.

`-agent-errors` implique `-json-errors` et ajoute `error_code` (un code stable comme `E_CHECK_UNDEFINED_VAR`), `context_snippet` (la ligne de source fautive), `explanation`, `suggested_fix`, `doc_url` et `location`. Les codes sont documentés dans `SKILL.md` à la racine du dépôt V. `-ai-diagnostics` et `-agent-diagnostics` sont acceptés comme alias. `v mcp` demande cette forme pour `v_check` et `v_test_run` automatiquement, donc un agent qui utilise le serveur MCP l'obtient sans passer le drapeau.

Pour un fichier contenant `x := y + 1` où `y` n'est pas défini, `-agent-errors` affiche ceci (embelli ici ; le compilateur l'affiche sur une ligne) :

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` et `-nocolor` forcent la coloration ANSI ou la désactivent ; un fichier de log ou un pipe veut `-nocolor`. `-W` transforme les avertissements en erreurs, ce que veut une tâche de CI. Les diagnostics vont sur stderr, donc stdout reste propre pour la sortie du programme lui-même.

## Next

[Chapitre 18 : Compilation croisée et déploiement](ch18-cross-compilation-and-deployment.md)
