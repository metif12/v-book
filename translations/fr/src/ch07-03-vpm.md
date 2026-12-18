# VPM

VPM est le registre de paquets de V, et les outils qui lui parlent sont livrés avec le compilateur. Il n'y a rien d'autre à installer : `v install`, `v search`, `v update` et le reste sont des sous-commandes de `v`. Un paquet n'est qu'un module, donc en utiliser un ressemble exactement à importer un module de la bibliothèque standard.

## Les bases

### Installer

```bash
v install PACKAGE
```

Le paquet est téléchargé dans VMODULES - le dossier global de modules. Lancez `v env` pour voir exactement où il se trouve ; sous Windows, il est sous votre profil utilisateur (`...\.vmodules`), et la variable d'environnement `VMODULES` le remplace.

Après l'installation, importez le module par son nom :

```v ignore
import mypackage

fn main() {
    println(mypackage.hello())
}
```

Aucun chemin n'apparaît dans la source. V résout le nom via le chemin de recherche des modules : d'abord le dossier du projet, puis `vlib`, puis VMODULES.

### Chercher

```bash
v search json
```

`v search` interroge le registre et affiche les paquets correspondants. Le catalogue change constamment, donc cherchez avant d'installer plutôt que de faire confiance à un nom dont vous vous souvenez.

### Gérer ce qui est installé

```bash
v list                 # everything installed
v outdated             # installed modules that have newer versions
v show PACKAGE         # details of a package on VPM
v update PACKAGE       # update one
v update               # update all
v upgrade              # upgrade all outdated modules
v remove PACKAGE       # uninstall one
```

`v update` et `v remove` réécrivent aussi le `v.mod.lock` du projet quand ils sont lancés dans un projet, pour que le fichier de verrouillage reste cohérent avec ce qui est installé.

### Dépendances dans v.mod

Un projet enregistre ce dont il a besoin dans `v.mod` :

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

Avec des paquets listés là, `v install` sans argument les installe tous :

```bash
v install
```

Une chaîne de dépendance peut être une version ou une plage, et le manifeste peut dire plus que quoi installer :

```v ignore
Module {
    dependencies: ['vsl@^0.1.47', 'nedpals.args@>=0.4.0 <0.6.0']
    dev_dependencies: ['markdown'] // needed by this project, not by its users
    min_v: '0.5.3'                 // refuse to resolve on an older V
}
```

VPM choisit une release étiquetée qui satisfait chaque exigence, et revient à des releases plus anciennes quand elles entrent en conflit. `dependency_overrides` dans le manifeste racine peut forcer la version d'un paquet dans tout le graphe.

Les commits résolus sont enregistrés dans `v.mod.lock`, à côté de `v.mod`. Commitez le fichier de verrouillage quand vous voulez que chaque copie du projet se compile avec les mêmes versions de dépendances.

## Pour aller plus loin

### Installations locales

`v install --local` place le paquet dans le dossier de modules propre au projet - celui qui contient `v.mod` - au lieu de VMODULES :

```bash
v install --local PACKAGE
```

Cela garde un projet autonome et fait de la dépendance une partie de la copie du dépôt. `--locked` refuse de résoudre une dépendance autrement que selon `v.mod.lock`, ce que la CI veut généralement.

Les projets à plages de versions ont des mises à jour plus précises : `v update -p PACKAGE --precise REF` sélectionne une référence exacte tout en vérifiant chaque contrainte, et `v update --latest` élargit les exigences directes en plages caret pour la dernière release stable résoluble. `v install --frozen` utilise le fichier de verrouillage sans l'écrire. Pour voir *pourquoi* une version a été choisie, `v why PACKAGE` montre la contrainte de chaque parent et `v mod graph` affiche les arêtes de dépendance avec leurs versions.

### Lier un module que vous développez

Un module que vous éditez n'est pas installé - il est lié. `v link` crée un lien symbolique du projet courant dans VMODULES, en utilisant le champ `name` de son `v.mod` :

```bash
cd mymodule
v link
# now other projects can `import mymodule`
v unlink
```

C'est le flux de travail pour développer une bibliothèque et un consommateur en même temps : modifiez la bibliothèque, lancez le consommateur, voyez le changement immédiatement.

### Pourquoi ce module est-il là ?

Deux commandes répondent à des questions similaires depuis des sources différentes :

```bash
v mod why mymodule    # the import chain that brings it into the build
v mod graph           # dependency edges declared in v.mod
v why                 # the v.mod dependency graph
```

`v mod why` lit les vraies instructions `import`, donc il explique la compilation. `v why` lit les manifestes `v.mod`, ne touche jamais au réseau, et explique les dépendances déclarées - y compris celles que plus rien n'importe.

### Plages de versions et autres sources

```bash
v install vsl@^0.1.47            # a version range
v install --git https://example.com/foo.git
v install --once PACKAGE        # only if not already installed
```

Les plages sélectionnent les tags qui satisfont chaque exigence, en revenant en arrière entre les versions quand il le faut. Une résolution échouée affiche les chaînes d'exigences avant de modifier quoi que ce soit d'installé.

### Lancer des outils

Un paquet peut être un programme plutôt qu'une bibliothèque :

```bash
v tool            # list the tool modules that can be seen
v tool greet      # build and run the module named greet
```

`v tool NAME` résout le nom comme le ferait un import, donc les mêmes règles de recherche s'appliquent. Il compile et exécute du code depuis le chemin de recherche des modules - la même confiance que vous accordez déjà à un paquet quand vous l'installez.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Importer un module non installé | `cannot import module "nosuchmodule" (not found)` | `v install PACKAGE` |
| Éditer directement les fichiers dans VMODULES | Vos changements disparaissent à la prochaine mise à jour et ne sont pas sous contrôle de version | Développez dans un dossier et faites `v link` |
| Oublier de lister une dépendance dans `v.mod` | Une autre machine ne peut pas reproduire la compilation | Ajoutez-la à `dependencies` et commitez `v.mod.lock` |
| Croire que `v why` lit les imports | Il ne lit que les manifestes `v.mod` | Utilisez `v mod why` |
| Lancer `v update` dans un projet et ignorer le diff du verrou | `v.mod.lock` change avec la mise à jour | Examinez et commitez le changement de verrou |
| Supposer qu'un nom de paquet est libre | Le registre change ; un nom peut être pris | Faites `v search` d'abord |

## Référence

| Commande | But |
|---|---|
| `v install PACKAGE` | Installe un paquet dans VMODULES |
| `v install` | Installe tout ce qui est dans `v.mod` |
| `v install --local PACKAGE` | Installe dans le dossier du projet |
| `v search TERM` | Cherche dans VPM |
| `v list` | Liste les paquets installés |
| `v outdated` | Liste les paquets ayant des mises à jour |
| `v show PACKAGE` | Affiche les détails d'un paquet |
| `v update [PACKAGE]` | Met à jour un ou tous |
| `v upgrade` | Met à niveau tous les modules obsolètes |
| `v remove [PACKAGE]` | Supprime un ou tous |
| `v link` / `v unlink` | Ajoute / retire le projet courant de VMODULES |
| `v mod why MODULE` | Montre la chaîne d'imports d'un module |
| `v why` | Montre le graphe de dépendances de `v.mod` |
| `v tool [NAME]` | Liste ou exécute des modules outils |
| `v env` | Affiche VMODULES, VROOT et les chemins associés |

## Exercices

1. Lancez `v search` sur un sujet qui vous intéresse, installez un paquet, et importez-le dans un projet jetable.
2. Ajoutez une dépendance à `v.mod`, puis lancez `v install` sans argument et vérifiez que `v.mod.lock` apparaît.
3. Créez un petit module, `v link`ez-le dans VMODULES, utilisez-le depuis un second projet, puis `v unlink`ez-le et observez l'échec de l'import.

## Suivant

[Chapitre 8 : Collections](ch08-collections.md)
