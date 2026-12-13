# v.mod

Chaque projet V peut porter un `v.mod` à sa racine : un manifeste qui nomme le projet et enregistre ce dont il dépend. Le compilateur et VPM le lisent - c'est vous qui l'écrivez.

## Un fichier minimal

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

C'est de la syntaxe V ordinaire - un littéral de struct `Module` avec des chaînes entre guillemets simples.

## Champs

| Champ | Signification |
|---|---|
| `name` | Le nom de module du projet, par ex. `v_book` |
| `description` | Une ligne sur le projet |
| `version` | Version sémantique de votre projet |
| `license` | Identifiant de licence |
| `dependencies` | Paquets VPM que ce projet importe |

Le nom est l'identité propre du projet : il n'a pas besoin de correspondre exactement au nom du dossier (ce livre vit dans `v-book/` et s'appelle `v_book`).

## Dépendances

Les dépendances sont listées à la main dans `dependencies`. À la compilation, V résout les imports dans trois endroits, dans l'ordre : le dossier du projet, `vlib`, et les dossiers de modules globaux. Rien n'enregistre lequel de ces endroits une compilation utilise réellement, donc une dépendance peut rester dans `v.mod` longtemps après que le code a cessé de l'importer.

VPM gère les modules installés :

| Commande | Effet |
|---|---|
| `v install <pkg>` | Installe un module depuis VPM |
| `v remove <pkg>` | Supprime un module installé |
| `v search <term>` | Cherche dans VPM |
| `v update <pkg>` | Met à jour un module installé |
| `v list` | Liste les modules installés |

Les questions de dépendances propres au projet trouvent leur réponse avec :

| Commande | Effet |
|---|---|
| `v mod why <module>` | Affiche la chaîne d'imports qui amène un module dans la compilation |
| `v mod graph` | Montre le graphe des dépendances |

## Est-il obligatoire ?

Un programme d'un seul fichier (`v run main.v`) n'en a pas besoin. Un projet avec des imports et des paquets externes y gagne : VPM et l'outillage s'en servent pour savoir ce qu'est votre projet et ce dont il a besoin.

## Pour aller plus loin

- `v.mod` est du code V, donc une erreur de syntaxe dedans se lit comme une erreur de syntaxe dans un programme.
- Le compilateur cherche d'abord dans le dossier du projet - un module local masque un paquet installé portant le même nom.
- Gardez `dependencies` honnête : lancez `v mod why` avant de supprimer une entrée que vous croyez inutilisée.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Oublier une dépendance | Erreur d'import à la compilation | Ajoutez-la à `dependencies` et installez-la |
| Laisser une dépendance obsolète | `v mod why` montre que rien ne l'utilise | Supprimez l'entrée |
| Guillemets doubles dans le fichier | C'est de la syntaxe V - les guillemets simples sont le style | Utilisez `'name'` |

## Exercices

1. Ajoutez un paquet trouvé avec `v search` à un projet jetable et inspectez le résultat avec `v mod graph`.
2. Lancez `v mod why` pour un module importé par ce livre et lisez la chaîne.

## Suivant

[Formatage avec v fmt](ch02-03-formatting.md)
