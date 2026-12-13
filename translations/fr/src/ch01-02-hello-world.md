# Bonjour, le Monde !

Le premier programme par lequel commence chaque livre :

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

Enregistrez-le sous `hello.v`, puis exécutez-le :

```bash
v run hello.v
```

## De quoi le programme est fait

- `fn main()` - le point d'entrée. Chaque exécutable a exactement une fonction `main` ; V démarre là et s'arrête quand elle se termine.
- `println(...)` - une fonction intégrée qui affiche son argument suivi d'un retour à la ligne.
- `'Hello, World!'` - une chaîne de caractères littérale. Les chaînes V s'écrivent entre guillemets simples.

## L'exécuter de différentes façons

| Commande | Effet |
|---|---|
| `v run hello.v` | Compile en mémoire et exécute immédiatement |
| `v hello.v` | Construit `hello.exe` (Windows) ou `hello` |
| `v -o hello.exe hello.v` | Construit avec un nom choisi |
| `v -o hello.c hello.v` | S'arrête au C, écrit la source générée |

La dernière vaut la peine d'être vue une fois : V compile via C. `hello.v` devient du C, et le compilateur C construit l'exécutable. C'est pourquoi V compile vite et produit quand même un petit binaire natif.

## Écrire sur stderr

`println` écrit sur la sortie standard ; `eprintln` écrit sur l'erreur standard, là où vont les diagnostics :

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

Les deux lignes apparaissent dans un terminal, mais un shell peut les rediriger séparément (`program > out.txt 2> err.txt`).

## Commentaires

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## Une petite variante

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` interpole n'importe quelle expression dans une chaîne.

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| `fn main()` manquant | L'éditeur de liens n'a pas de point d'entrée | Ajoutez-le |
| Écrire `main()` sans `fn` | Erreur de syntaxe | `fn main() { ... }` |
| Parenthèses déséquilibrées | Erreur de syntaxe pointant la ligne | Comptez les `(` et `)` |
| Lancer `v run` depuis un autre dossier | Le fichier est introuvable | Passez le chemin, ou faites `cd` d'abord |

## Exercices

1. Changez le message de bienvenue et exécutez-le avec `v run`.
2. Compilez-le avec `v` et exécutez l'exécutable obtenu.
3. Écrivez un programme qui affiche votre nom sur stdout et un avertissement sur stderr.

## Suivant

[Bonjour, V !](ch01-03-hello-v.md)
