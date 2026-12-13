# Chaînes de caractères

Une chaîne V est une séquence immuable d'octets censée contenir du texte UTF-8. Immuable signifie que vous ne modifiez jamais une chaîne sur place : vous la trançonnez, vous en construisez une nouvelle, ou vous utilisez un builder. UTF-8 signifie que le nombre d'octets et le nombre de caractères ne sont pas la même chose - une distinction sur laquelle cette page revient sans cesse.

## Les bases

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Trois choses à noter :

- `.len` est le nombre d'**octets**, pas de caractères.
- `s[0]` est un octet `u8`, pas une chaîne d'un caractère.
- Le trançonnage utilise la même syntaxe de plage que les tableaux, avec `#` qui active les indices depuis la fin : `s#[-3..]` sont les trois derniers octets, `s#[..-3]` laisse tomber les trois derniers.

Les chaînes se concatènent avec `+`, se comparent avec les opérateurs habituels, et s'interpolent avec `${}` :

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` accepte n'importe quelle expression, y compris une autre chaîne littérale, et c'est l'alternative lisible au collage de morceaux avec `+`.

### Octets versus runes

`'héllo'` ressemble à cinq caractères, mais `é` fait deux octets en UTF-8 :

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` décode le texte en `[]rune`, donc sa longueur est le nombre de caractères. `to_upper()` est aussi conscient des runes. L'indexation et le trançonnage non : ils travaillent sur les octets bruts et couperont volontiers un caractère multi-octets si vous leur donnez la mauvaise frontière.

### Méthodes courantes

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` renvoie une option, donc elle s'utilise avec `or` (ou se vérifie avec `if`). `join` est une méthode sur `[]string`, pas sur les chaînes. `reverse()` inverse les octets - bien pour l'ASCII, faux pour du texte avec des caractères multi-octets.

### Échappements, chaînes brutes, multi-lignes

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Les chaînes entre guillemets simples traitent les échappements (`\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN`). Un `r` initial en fait une chaîne brute où les barres obliques inverses sont littérales. Un littéral de chaîne peut s'étendre sur plusieurs lignes ; le retour à la ligne fait partie de la chaîne.

### Convertir

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

La conversion est une méthode sur la chaîne, et une chaîne qui ne s'analyse pas donne la valeur zéro (`0`, `false`, `0.0`) plutôt qu'une erreur. Vérifiez l'entrée d'abord quand une mauvaise valeur doit être rejetée.

## Construire des chaînes

`s += piece` répété fonctionne, mais un builder est l'outil prévu pour assembler une chaîne dans une boucle :

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` est un tampon d'octets extensible avec `write_string`, `write_u8`, `write_rune` et compagnie ; `str()` produit la chaîne finale. La taille initiale n'est qu'une indication.

## Pour aller plus loin

- **Les chaînes sont immuables.** `s[0] = \`x\`` est rejeté deux fois : `s` est immuable, et `cannot assign to s[i] since V strings are immutable`. Pour changer du texte, construisez une nouvelle chaîne - une tranche, `replace`, ou un builder.
- **Une tranche est une vue du même texte.** `s[1..3]` ne change pas `s`, et les deux valeurs restent valides : puisque rien ne peut modifier une chaîne sur place, la partager entre variables est toujours sûr.
- **Le trançonnage ne valide pas l'UTF-8.** `'é'[0..1]` est un octet d'un caractère de deux octets : cela compile, affiche des déchets, et vous laisse avec une chaîne invalide. Trançonnez sur les frontières de runes quand le texte compte.
- **`#` écrête aussi les tranches de chaîne.** `s#[..-3]` sur une chaîne courte renvoie une chaîne vide au lieu de paniquer, comme pour les tableaux.
- **Les littéraux de rune utilisent les accents graves.** `` `a` `` est une `rune` ; `'a'` est une chaîne. Des comparaisons comme `for c in s.runes() { if c == `x` { ... } }` mélangent les deux.
- **`byte` a disparu.** L'ancien code V dit `byte` ; le V actuel utilise `u8`, qui est ce que renvoie `s[i]`.
- **`split` garde les champs vides.** `'a,,b'.split(',')` a trois éléments, dont le vide. Utilisez `split_any` ou filtrez quand vous voulez dire « ignore les vides ».

## Erreurs courantes

| Erreur | Ce qui se passe | Correction |
|---|---|---|
| Traiter `s.len` comme un nombre de caractères | Mauvais compte pour du texte non ASCII | `s.runes().len` |
| Traiter `s[i]` comme un caractère | Vous obtenez un `u8` | Utilisez `s.runes()` ou trançonnez les octets d'une rune |
| `s[0] = \`x\`` | `V strings are immutable` | Construisez une nouvelle chaîne |
| `.reverse()` sur du texte Unicode | Sortie UTF-8 cassée | Inversez `s.runes()` et joignez |
| Trançonner au milieu d'une rune | UTF-8 invalide, sortie déchets | Trançonnez aux frontières de runes |
| Utiliser `index()` comme un int | C'est une option | `s.index(x) or { -1 }` |
| Ajouter un nombre à une chaîne | `cannot use int literal as string` | Interpolez : `'${n}'` |
| Analyser sans vérifier | Une entrée invalide devient `0` / `false` | Validez, ou utilisez `strconv` |

## Référence

| Forme | Signification |
|---|---|
| `'text'`, `r'raw'` | Littéral interprété / brut |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Échappements |
| `` `a` `` | Littéral de rune |
| `s.len` | Longueur en octets |
| `s[i]` | Octet en `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Tranche d'octets, avec forme depuis la fin |
| `s + t`, `s += t` | Concaténation |
| `'${expr}'` | Interpolation |
| `s.runes()`, `s.bytes()` | Vues `[]rune` / `[]u8` |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Tests |
| `s.index(t)`, `s.last_index(t)` | Positions optionnelles |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Découpage |
| `s.trim_space()`, `s.trim(cutset)` | Élagage |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Casse |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Remplacement |
| `s.repeat(n)`, `s.reverse()` | Répétition / inversion d'octets |
| `s.int()`, `s.f64()`, `s.bool()` | Conversion en zéro en cas d'échec |
| `[]string.join(sep)` | Joint un tableau de chaînes |

## Exercices

1. Affichez le nombre de caractères et le nombre d'octets de votre nom, et expliquez la différence.
2. Écrivez une fonction qui inverse correctement une chaîne pour du texte Unicode.
3. Utilisez `strings.Builder` pour construire la chaîne `1,2,3,4,5` séparée par des virgules depuis une boucle.

## Suivant

[Chapitre 9 : Gestion des erreurs](ch09-error-handling.md)
