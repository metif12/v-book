# Installation

V s'installe en le compilant depuis les sources. Le dépôt V fournit le script de compilation qui s'en charge, et le résultat est un exécutable unique sans runtime à installer. Ce chapitre suit les instructions officielles de [le dépôt V](https://github.com/vlang/v#installing-v-from-source).

## Ce dont vous avez besoin

- Une chaîne d'outils C : `make` télécharge le compilateur C Tiny pour vous, donc un `git` fonctionnel et un shell suffisent généralement. Sur Ubuntu et Debian, vous aurez peut-être besoin d'abord des outils de compilation :

```bash
sudo apt install git build-essential make
```

- Sous Windows, lancez `makev.bat` au lieu de `make` — dans CMD, ou `./makev.bat` dans PowerShell. `makev.bat -msvc` compile avec Visual Studio à la place.
- Sur FreeBSD, OpenBSD, NetBSD, DragonFly et Solaris, installez le `make` de GNU et lancez-le sous le nom `gmake`.

## Installer V

La méthode préférée, sur Linux, macOS, Windows, les BSD et WSL de la même manière :

```bash
git clone --depth=1 https://github.com/vlang/v
cd v
make
```

Cela prend quelques secondes. Une fois terminé, le compilateur est l'exécutable `v` dans ce répertoire, et `[path to V repo]` peut se trouver n'importe où.

Lancez le premier exemple, et le compilateur aura fait ses preuves :

```bash
./v run examples/hello_world.v
```

Sous Windows, `v run examples/hello_world.v` dans un shell CMD, ou `.\v run examples/hello_world.v` dans PowerShell.

> **Note**
> Compiler depuis les sources est la méthode recommandée par la documentation de V, et celle qui produit toujours un compilateur fonctionnel. Le paquet d'une distribution — `pkg`, `gmake` mis à part — peut être en retard, et les problèmes rencontrés viennent presque toujours d'un paquet obsolète plutôt que de la compilation depuis les sources.

## Mettre V sur votre PATH

Taper le chemin complet à chaque fois devient lassant, alors mettez V sur le PATH. V fournit une commande pour cela : `v symlink`.

Sur Unix, elle crée un lien symbolique `v` dans `/usr/local/bin` :

```bash
sudo ./v symlink
```

Un autre répertoire fonctionne aussi : `./v symlink ~/.local/bin`.

Sous Windows, ouvrez un shell en administrateur, faites `cd` vers le répertoire de V, et lancez :

```bat
v symlink
```

Redémarrez ensuite votre shell et votre éditeur, pour que tous deux prennent en compte le nouveau PATH. Inutile de relancer `v symlink` — V reste sur le PATH à travers `v up` et les redémarrages. Ne le relancez que si vous déplacez le dépôt V.

## Vérifier que cela a fonctionné

```bash
v version
```

```console
V 0.5.3
```

`v version` affiche la version et se termine. S'il affiche une version, le compilateur et la chaîne d'outils C fonctionnent tous deux.

Pour une vérification plus poussée, `v self` compile le compilateur avec le compilateur qu'il vient de construire :

```bash
v self
```

## Mettre V à jour

V est mis à jour souvent. `v up` récupère les dernières sources et recompile sur place, et rafraîchit aussi les binaires TCC fournis :

```bash
v up
```

Aucun changement de PATH n'est nécessaire ensuite — le lien symbolique pointe toujours vers le même exécutable.

## Quand quelque chose ne va pas

L'équipe V tient un forum de discussion [Installation Issues](https://github.com/vlang/v/discussions/categories/installation-issues). Cherchez-y votre système d'exploitation avant d'ouvrir un fil, et incluez la sortie de `v doctor`, qui affiche la version du compilateur, l'état de git et les détails de la chaîne d'outils C dont un mainteneur a besoin.

## Exercices

1. Installez V depuis les sources, lancez `v version`, puis `v up` et relancez-la.
2. Lancez `sudo ./v symlink` (ou `v symlink` sous Windows), redémarrez votre shell, et vérifiez que `v` fonctionne depuis votre répertoire personnel.
3. Compilez l'un des exemples, `v examples/word_counter/word_counter.v`, et exécutez-le sur son fichier d'exemple.
