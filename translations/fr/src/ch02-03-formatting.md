# Formatage avec v fmt

Le formatage n'est plus une question de style dès qu'un outil l'impose. `v fmt` réécrit un fichier V sous sa forme canonique, et la chaîne d'outils V attend que chaque fichier soit sous cette forme : le compilateur, `v vet` et la bibliothèque standard s'accordent tous dessus.

## L'exécuter

`v fmt` lit un fichier ou un répertoire et écrit la source formatée sur la sortie standard. Pour modifier les fichiers, passez `-w` :

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

Pour vérifier sans rien toucher — la forme que veut une tâche de CI — utilisez `-verify`, ou plus rapide `-c` :

```bash
v fmt -verify .
```

La documentation recommande de configurer votre éditeur pour que `v fmt -w` s'exécute à chaque enregistrement. Une exécution est peu coûteuse, généralement moins de 30 millisecondes, donc il n'y a rien à attendre.

## Ce qu'il corrige

Des tabulations pour l'indentation, des espaces autour des opérateurs binaires, un espace après la virgule, et une ligne vide entre les déclarations. Un fichier qui échoue à la vérification est un fichier que quelqu'un d'autre ne peut pas lire :

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## Le style imposé par V

- L'indentation est une tabulation.
- L'alignement des champs est laissé à `v fmt` : les lignes consécutives d'une même struct s'alignent.
- Une fonction courte peut garder son accolade sur la même ligne, tant que tout le corps tient en une instruction de moins de 100 colonnes :
  `fn add(a int, b int) int { return a + b }`.
- Les chaînes littérales peuvent utiliser des guillemets simples ou doubles ; une chaîne contenant un guillemet simple utilise des guillemets doubles.
- Les imports sont groupés : bibliothèque standard d'abord, puis tiers.

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

Un bloc qui ne doit jamais être touché — un tableau disposé à la main, une chaîne avec des espaces volontaires — s'enveloppe dans des commentaires :

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` est une commande séparée : elle signale les constructions suspectes — une variable masquée, un résultat inutilisé — et concerne la correction plutôt que la forme.

## v vet

`v vet` exécute les vérifications statiques du compilateur sur un fichier ou un répertoire :

```bash
v vet .
```

`v vet` est la vérification à lancer avant `v test`, car elle attrape la classe d'erreurs qu'un compilateur a le droit d'ignorer.

## Intégration à l'éditeur

La plupart des éditeurs formatent à l'enregistrement avec un seul réglage ; le réglage à chercher est `v fmt -w`. La règle qui compte est la même partout : ne formatez jamais à la main, et lancez `v fmt -verify .` avant d'ouvrir une pull request.

## Exercices

1. Prenez un fichier mêlant tabulations et espaces, lancez `v fmt -w` dessus, puis examinez le résultat avec `git diff`.
2. Lancez `v fmt -verify .` dans votre propre projet et notez la sortie.
3. Enveloppez un bloc dans `// vfmt off` et `// vfmt on`, lancez `v fmt -w`, et confirmez que le bloc a gardé sa forme.
4. Lancez `v vet` sur un fichier avec une variable inutilisée et lisez ce qu'il dit.
