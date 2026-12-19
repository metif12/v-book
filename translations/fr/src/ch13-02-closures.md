# Closures

Une fermeture est une fonction qui utilise des variables de l'extérieur. V exige qu'elles soient listées entre crochets après `fn` :

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La capture est une **copie**. `inc` possède son propre `count` et l'incrémente, c'est pourquoi elle affiche 1 puis 2 - tandis que `count` dans `main` vaut toujours 0. Capturer ne partage pas l'état en retour.

Une fermeture renvoyée garde sa copie capturée en vie :

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
